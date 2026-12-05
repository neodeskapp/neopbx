package import3cx

import (
	"bytes"
	"encoding/json"
	"io"
	"strconv"
	"strings"
	"unicode/utf8"
)

// ReadXAPI reads the saved JSON response from one GET endpoint. The endpoint
// is relative to /xapi/v1 and has no query string. It selects the response
// shape. Source pagination links are recorded for the caller to handle.
func ReadXAPI(r io.Reader, endpoint string, limits Limits) (Model, Report, error) {
	limits, err := limits.defaults()
	if err != nil {
		return Model{}, Report{}, err
	}
	data, err := readDocument(r, limits)
	if err != nil {
		return Model{}, Report{}, err
	}
	if !utf8.Valid(data) || !json.Valid(data) {
		return Model{}, Report{}, ErrInvalidInput
	}
	if len(endpoint) > 512 || strings.ContainsAny(endpoint, "?#") || strings.Contains(endpoint, "://") {
		return Model{}, Report{}, ErrInvalidInput
	}
	endpoint = strings.TrimPrefix(endpoint, "/")
	endpoint = strings.TrimPrefix(endpoint, "xapi/v1/")
	p := xapiReader{remaining: limits.Items}
	loc := Location{Source: endpoint}
	var model Model
	if !p.read(data, loc, &model) {
		p.report.Items = append(p.report.Items, Item{
			Kind: "XAPI response", Location: loc, Status: Unread, Reason: "unsupported endpoint",
			Missed: []Field{{Location: loc, Reason: "unsupported response shape", Raw: Secret{string(data)}}},
		})
	}
	if p.err != nil {
		return Model{}, Report{}, p.err
	}
	return model, p.report, nil
}

type xapiReader struct {
	remaining int
	err       error
	report    Report
	missed    []Field
}

func (p *xapiReader) miss(loc Location, reason string, raw []byte) {
	p.missed = append(p.missed, Field{Location: loc, Reason: reason, Raw: Secret{string(raw)}})
}

func (p *xapiReader) take() bool {
	if p.err != nil {
		return false
	}
	if p.remaining == 0 {
		p.err = ErrLimit
		return false
	}
	p.remaining--
	return true
}

type object struct {
	p      *xapiReader
	loc    Location
	fields map[string]json.RawMessage
	keys   []string
	read   bool
}

var pointerEscape = strings.NewReplacer("~", "~0", "/", "~1")

func (l Location) child(name string) Location {
	l.Pointer += "/" + pointerEscape.Replace(name)
	return l
}

func (p *xapiReader) open(raw []byte, loc Location) *object {
	d := json.NewDecoder(bytes.NewReader(raw))
	start, err := d.Token()
	if err != nil || start != json.Delim('{') {
		p.miss(loc, "expected an object", raw)
		return nil
	}
	o := &object{p: p, loc: loc, fields: make(map[string]json.RawMessage)}
	for d.More() {
		// Check before allocating an unbounded map for one malformed object.
		if len(o.keys) == 1024 {
			p.err = ErrLimit
			return nil
		}
		// The input has already passed json.Valid.
		token, _ := d.Token()
		key := token.(string)
		if _, present := o.fields[key]; present {
			p.miss(loc, "duplicate JSON property makes the object ambiguous", raw)
			return nil
		}
		var value json.RawMessage
		_ = d.Decode(&value)
		o.keys = append(o.keys, key)
		o.fields[key] = value
	}
	return o
}

func field[T any](o *object, key string, target *T) bool {
	raw := o.pop(key)
	if raw == nil || isNull(raw) {
		return false
	}
	var value T
	if err := json.Unmarshal(raw, &value); err != nil {
		o.p.miss(o.loc.child(key), "value has the wrong JSON type or range", raw)
		return false
	}
	*target = value
	o.read = true
	return true
}

func (o *object) secret(key string, target *Secret) {
	var value string
	if field(o, key, &value) {
		*target = Secret{value}
	}
}

func (o *object) pop(key string) json.RawMessage {
	raw := o.fields[key]
	delete(o.fields, key)
	return raw
}

func (o *object) required(key string, present bool) {
	if !present {
		o.p.miss(o.loc.child(key), "required source identity or value is missing", nil)
	}
}

func (o *object) finish() {
	for _, key := range []string{"@odata.context", "@odata.etag", "@odata.id", "@odata.editLink"} {
		raw := o.pop(key)
		var value string
		if raw != nil && (isNull(raw) || json.Unmarshal(raw, &value) != nil) {
			o.p.miss(o.loc.child(key), "invalid OData metadata", raw)
		}
	}
	for _, key := range o.keys {
		if raw := o.pop(key); raw != nil {
			reason := "field is unsupported"
			if key == "@odata.nextLink" || strings.HasSuffix(key, "@odata.nextLink") {
				reason = "response has more pages"
			}
			o.p.miss(o.loc.child(key), reason, raw)
		}
	}
}

func isNull(raw []byte) bool { return bytes.Equal(raw, []byte("null")) }

func decodeObject[T any](p *xapiReader, raw []byte, loc Location, kind string, decode func(*object, *T)) (T, bool) {
	var value T
	if !p.take() {
		return value, false
	}
	index := len(p.report.Items)
	p.report.Items = append(p.report.Items, Item{})
	start := len(p.missed)
	var read bool
	if o := p.open(raw, loc); o != nil {
		decode(o, &value)
		o.finish()
		read = o.read
	}
	missed := p.missed[start:len(p.missed):len(p.missed)]
	p.report.Items[index] = item(kind, loc, read, missed)
	return value, read || len(missed) == 0
}

func child[T any](o *object, key string, decode func(*object, *T)) *T {
	raw := o.pop(key)
	if raw == nil || isNull(raw) {
		return nil
	}
	value, ok := decodeObject(o.p, raw, o.loc.child(key), key, decode)
	if !ok {
		return nil
	}
	o.read = true
	return &value
}

func each(o *object, key string, visit func(json.RawMessage, Location)) (int, bool) {
	raw := o.pop(key)
	if raw == nil || isNull(raw) {
		return 0, false
	}
	loc := o.loc.child(key)
	d := json.NewDecoder(bytes.NewReader(raw))
	start, err := d.Token()
	if err != nil || start != json.Delim('[') {
		o.p.miss(loc, "expected an array", raw)
		return 0, false
	}
	n := 0
	for d.More() && o.p.err == nil {
		var value json.RawMessage
		_ = d.Decode(&value)
		visit(value, loc.child(strconv.Itoa(n)))
		n++
	}
	if n == 0 && o.p.err == nil {
		o.read = true
	}
	return n, true
}

func members[T any](o *object, key, kind string, decode func(*object, *T)) ([]T, int, bool) {
	var result []T
	n, ok := each(o, key, func(raw json.RawMessage, loc Location) {
		if value, ok := decodeObject(o.p, raw, loc, kind, decode); ok {
			result = append(result, value)
			o.read = true
		}
	})
	return result, n, ok
}

func nested[T any](o *object, key string, decode func(*object, *T)) []T {
	list, _, _ := members(o, key, key, decode)
	return list
}

func scalars[T string | int](o *object, key string) []T {
	var result []T
	each(o, key, func(raw json.RawMessage, loc Location) {
		if !o.p.take() {
			return
		}
		var value T
		if isNull(raw) || json.Unmarshal(raw, &value) != nil {
			o.p.miss(loc, "array element has the wrong JSON type or range", raw)
			return
		}
		result = append(result, value)
		o.read = true
	})
	return result
}

func collection[T any](p *xapiReader, raw []byte, loc Location, kind string, decode func(*object, *T)) []T {
	result, _ := decodeObject(p, raw, loc, "XAPI collection", func(o *object, values *[]T) {
		var count *int
		field(o, "@odata.count", &count)
		o.read = false // A row count alone does not read a collection.
		value := o.fields["value"]
		o.required("value", value != nil && !isNull(value))
		var n int
		var ok bool
		*values, n, ok = members(o, "value", kind, decode)
		if count != nil && ok && *count != n {
			p.miss(loc.child("@odata.count"), "OData count differs from the number of rows in this response", []byte(strconv.Itoa(*count)))
		}
	})
	return result
}

func singleton[T any](p *xapiReader, raw []byte, loc Location, kind string, decode func(*object, *T)) T {
	value, _ := decodeObject(p, raw, loc, kind, decode)
	return value
}

// keyed parses the documented navigation URL without accepting a full URL.
func keyed(endpoint, entity string) (int, string, bool) {
	rest, ok := strings.CutPrefix(endpoint, entity+"(")
	if !ok {
		return 0, "", false
	}
	value, suffix, ok := strings.Cut(rest, ")/")
	if !ok || !digits(value) {
		return 0, "", false
	}
	id, err := strconv.ParseInt(value, 10, 32)
	return int(id), suffix, err == nil
}

func (p *xapiReader) read(raw []byte, loc Location, m *Model) bool {
	switch loc.Source {
	case "Users":
		m.Users = collection(p, raw, loc, "user", readUser)
	case "Groups":
		m.Departments = collection(p, raw, loc, "department", readDepartment)
	case "DeviceInfos":
		m.Devices = collection(p, raw, loc, "device", readDeviceInfo)
	case "Trunks":
		m.Trunks = collection(p, raw, loc, "trunk", readTrunk)
	case "TrunkTemplates":
		m.TrunkTemplates = collection(p, raw, loc, "trunk template", readTrunkTemplate)
	case "DidNumbers":
		m.DIDs = collection(p, raw, loc, "DID", readDID)
	case "InboundRules":
		m.InboundRules = collection(p, raw, loc, "inbound rule", readInboundRule)
	case "OutboundRules", "OutboundRules/Pbx.GetEmergencyOutboundRules()":
		m.OutboundRules = collection(p, raw, loc, "outbound rule", readOutboundRule)
	case "RingGroups":
		m.RingGroups = collection(p, raw, loc, "ring group", readRingGroup)
	case "Queues":
		m.Queues = collection(p, raw, loc, "queue", readQueue)
	case "Receptionists":
		m.IVRs = collection(p, raw, loc, "IVR", readIVR)
	case "Holidays":
		m.System.Holidays = collection(p, raw, loc, "holiday", readHoliday)
	case "OfficeHours":
		m.System = singleton(p, raw, loc, "office hours", readOfficeHours)
	case "SystemStatus":
		m.System = singleton(p, raw, loc, "system status", readSystemStatus)
	case "Defs/Pbx.GetSystemParameters()":
		m.System = singleton(p, raw, loc, "system parameters", readSystemParameters)
	case "E164Settings":
		m.System = singleton(p, raw, loc, "numbering settings", readNumberingSettings)
	case "VoicemailSettings":
		value := singleton(p, raw, loc, "voicemail settings", readSystemVoicemail)
		m.System.Voicemail = &value
	case "BlackListNumbers":
		m.BlackList = collection(p, raw, loc, "blocked number", readBlockedNumber)
	case "Contacts":
		m.Phonebook = collection(p, raw, loc, "contact", readContact)
	case "Parameters":
		m.Parameters = collection(p, raw, loc, "parameter", readParameter)
	case "EmergencyGeoLocations":
		m.EmergencySites = collection(p, raw, loc, "emergency location", readEmergencySite)
	case "CustomPrompts":
		m.Media = collection(p, raw, loc, "prompt", readPrompt)
	case "Recordings":
		m.Media = collection(p, raw, loc, "recording", readRecording)
	default:
		return p.readNavigation(raw, loc, m)
	}
	return true
}

func (p *xapiReader) readNavigation(raw []byte, loc Location, m *Model) bool {
	if id, suffix, ok := keyed(loc.Source, "Users"); ok {
		user := User{ID: &id}
		switch suffix {
		case "Groups":
			user.Memberships = collection(p, raw, loc, "membership", readMembership)
		case "ForwardingProfiles":
			user.Forwarding = collection(p, raw, loc, "forwarding profile", readForwardingProfile)
		case "Greetings":
			user.Voicemail.Greetings = collection(p, raw, loc, "greeting", readGreeting)
		default:
			return false
		}
		m.Users = append(m.Users, user)
		return true
	}
	if id, suffix, ok := keyed(loc.Source, "Groups"); ok {
		group := Department{ID: &id}
		switch suffix {
		case "Members":
			group.Members = collection(p, raw, loc, "department member", readMembership)
		case "Rights":
			group.Rights = collection(p, raw, loc, "department rights", readRights)
		default:
			return false
		}
		m.Departments = append(m.Departments, group)
		return true
	}
	if id, suffix, ok := keyed(loc.Source, "Receptionists"); ok && suffix == "Forwards" {
		m.IVRs = append(m.IVRs, IVR{ID: &id, Keys: collection(p, raw, loc, "IVR key", readIVRKey)})
		return true
	}
	return false
}
