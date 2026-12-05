package import3cx

import (
	"bytes"
	"encoding/csv"
	"encoding/xml"
	"errors"
	"fmt"
	"io"
	"strconv"
	"strings"
	"unicode/utf8"
)

// ReadExtensionsCSV reads the V20 Users CSV export or bulk import format.
func ReadExtensionsCSV(r io.Reader, limits Limits) (Model, Report, error) {
	return readCSV(r, limits, "extensions CSV", "user", extensionColumns, func(m *Model, row *csvRow) {
		var user User
		readCSVUser(row, &user)
		if row.read {
			m.Users = append(m.Users, user)
		}
	})
}

// ReadPhonebookCSV reads the V20 company phonebook bulk CSV format.
func ReadPhonebookCSV(r io.Reader, limits Limits) (Model, Report, error) {
	return readCSV(r, limits, "phonebook CSV", "contact", contactColumns, func(m *Model, row *csvRow) {
		var contact Contact
		row.text("FirstName", &contact.FirstName)
		row.text("LastName", &contact.LastName)
		row.text("Company", &contact.Company)
		row.text("Department", &contact.Department)
		row.text("Title", &contact.Title)
		row.text("Email", &contact.Email)
		row.text("Mobile", &contact.Phone)
		row.text("Mobile2", &contact.Mobile2)
		row.text("Home", &contact.Home)
		row.text("Business", &contact.Business)
		row.text("Business2", &contact.Business2)
		row.text("BusinessFax", &contact.BusinessFax)
		row.text("Other", &contact.Other)
		row.text("Pager", &contact.Pager)
		if row.read {
			m.Phonebook = append(m.Phonebook, contact)
		}
	})
}

var extensionColumns = strings.Fields("Number FirstName LastName EmailAddress MobileNumber OutboundCallerID DID Role Department MAC Template Model Router Language Ringtone QRingtone VMEnable VMLanguage VMPlayMsgDateTime VMPIN VMEmailOptions VMNoPin VMPlayCallerID Disabled HideInPhonebook SIPID BLF")
var contactColumns = strings.Fields("FirstName LastName Company Mobile Mobile2 Home Title Business Business2 Email Other BusinessFax Department Pager")

type csvRow struct {
	reader    *csv.Reader
	loc       Location
	columns   map[string]int
	header    []string
	values    []string
	missed    []Field
	read      bool
	remaining *int
}

func readCSV(r io.Reader, limits Limits, source, kind string, known []string, read func(*Model, *csvRow)) (Model, Report, error) {
	limits, err := limits.defaults()
	if err != nil {
		return Model{}, Report{}, err
	}
	data, err := readDocument(r, limits)
	if err != nil {
		return Model{}, Report{}, err
	}
	data = bytes.TrimPrefix(data, []byte("\xef\xbb\xbf"))
	if !utf8.Valid(data) {
		return Model{}, Report{}, ErrInvalidInput
	}
	if !boundedCSVRecords(data) {
		return Model{}, Report{}, ErrLimit
	}
	reader := csv.NewReader(bytes.NewReader(data))
	reader.FieldsPerRecord = -1
	header, err := reader.Read()
	if err != nil {
		return Model{}, Report{}, csvError(err)
	}
	allowed := make(map[string]bool, len(known))
	for _, key := range known {
		allowed[key] = true
	}
	columns := make(map[string]int, len(header))
	var missed []Field
	for index, key := range header {
		if _, present := columns[key]; present {
			return Model{}, Report{}, fmt.Errorf("%w: duplicate CSV column at position %d", ErrInvalidInput, index+1)
		}
		columns[key] = index
		if !allowed[key] {
			line, _ := reader.FieldPos(index)
			loc := Location{Source: source, Line: line, Column: index + 1, FieldName: key}
			missed = append(missed, Field{Location: loc, Reason: "column is unsupported", Raw: Secret{key}})
		}
	}
	line, _ := reader.FieldPos(0)
	report := Report{Items: []Item{item("CSV header", Location{Source: source, Line: line}, len(missed) < len(header), missed)}}
	var model Model
	remaining := limits.Items
	for {
		values, err := reader.Read()
		if err == io.EOF {
			return model, report, nil
		}
		if err != nil {
			return Model{}, Report{}, csvError(err)
		}
		if remaining <= 0 {
			return Model{}, Report{}, ErrLimit
		}
		remaining--
		line, _ := reader.FieldPos(0)
		row := csvRow{reader: reader, loc: Location{Source: source, Line: line}, columns: columns, header: header, values: values, remaining: &remaining}
		for index, key := range header {
			switch {
			case index >= len(values):
				row.miss(index, "CSV row is missing a column", "")
			case !allowed[key] && values[index] != "":
				row.miss(index, "column is unsupported", values[index])
			}
		}
		for index := len(header); index < len(values); index++ {
			row.miss(index, "CSV row has a column outside the header", values[index])
		}
		read(&model, &row)
		if !row.read && len(row.missed) == 0 {
			row.miss(-1, "empty CSV row", "")
		}
		if remaining < 0 {
			return Model{}, Report{}, ErrLimit
		}
		report.Items = append(report.Items, item(kind, row.loc, row.read, row.missed))
	}
}

// Bound a logical row before encoding/csv allocates its fields. Quoted cells
// can contain line breaks. The standard reader still checks CSV syntax.
func boundedCSVRecords(data []byte) bool {
	const maxRecord = 64 << 10
	var quoted bool
	start, columns := 0, 1
	for index, b := range data {
		if index-start >= maxRecord {
			return false
		}
		switch {
		case b == '"':
			quoted = !quoted
		case !quoted && b == ',':
			columns++
			if columns > 512 {
				return false
			}
		case !quoted && b == '\n':
			start, columns = index+1, 1
		}
	}
	return true
}

func csvError(err error) error {
	var parse *csv.ParseError
	if errors.As(err, &parse) {
		return fmt.Errorf("%w: malformed CSV at line %d", ErrInvalidInput, parse.Line)
	}
	return ErrInvalidInput
}

func (r *csvRow) get(key string) (int, string) {
	if index, ok := r.columns[key]; ok && index < len(r.values) {
		return index, r.values[index]
	}
	return -1, ""
}

func (r *csvRow) position(index int) Location {
	loc := r.loc
	if index >= 0 {
		loc.Column = index + 1
		if index < len(r.header) {
			loc.FieldName = r.header[index]
		}
		if index < len(r.values) {
			loc.Line, _ = r.reader.FieldPos(index)
		}
	}
	return loc
}

func (r *csvRow) miss(index int, reason, raw string) {
	r.missed = append(r.missed, Field{Location: r.position(index), Reason: reason, Raw: Secret{raw}})
}

func (r *csvRow) take() bool {
	*r.remaining = *r.remaining - 1
	return *r.remaining >= 0
}

func (r *csvRow) text(key string, target *string) {
	if _, value := r.get(key); value != "" {
		*target = value
		r.read = true
	}
}

func (r *csvRow) flag(key string, target **bool, invert bool) {
	index, value := r.get(key)
	switch value {
	case "":
	case "0", "1":
		flag := (value == "1") != invert
		*target = &flag
		r.read = true
	default:
		r.miss(index, "expected 0 or 1", value)
	}
}

func (r *csvRow) option(key string, target *string, options ...string) {
	index, value := r.get(key)
	if value == "" {
		return
	}
	for i, option := range options {
		if value == strconv.Itoa(i) {
			*target = option
			r.read = true
			return
		}
	}
	r.miss(index, "unsupported CSV option", value)
}

func readCSVUser(r *csvRow, u *User) {
	index, number := r.get("Number")
	if digits(number) {
		u.Number = number
		r.read = true
	} else if number != "" {
		r.miss(index, "extension number must contain only digits", number)
	} else {
		r.miss(index, "source does not assign an extension number", "")
	}
	r.text("FirstName", &u.FirstName)
	r.text("LastName", &u.LastName)
	r.text("EmailAddress", &u.Email)
	r.text("MobileNumber", &u.Mobile)
	r.text("OutboundCallerID", &u.OutboundCallerID)
	r.text("SIPID", &u.SIPID)
	if index, value := r.get("DID"); value != "" {
		part := 0
		for number := range strings.SplitSeq(value, ":") {
			if !r.take() {
				break
			}
			if number == "" {
				loc := r.position(index).child(strconv.Itoa(part))
				r.missed = append(r.missed, Field{Location: loc, Reason: "DID is empty", Raw: Secret{value}})
			} else {
				u.DIDs = append(u.DIDs, number)
				r.read = true
			}
			part++
		}
	}
	if _, name := r.get("Department"); name != "" {
		u.Memberships = []Membership{{Name: name}}
		r.read = true
	}
	if index, value := r.get("Role"); value != "" {
		if role := readRole(value); role != "" {
			u.Role = role
			r.read = true
		} else {
			r.miss(index, "unsupported role XML", value)
		}
	}
	r.flag("Disabled", &u.Enabled, true)
	r.flag("HideInPhonebook", &u.HideInPhonebook, false)
	r.flag("VMEnable", &u.Voicemail.Enabled, false)
	r.flag("VMNoPin", &u.Voicemail.PINDisabled, true)
	r.flag("VMPlayCallerID", &u.Voicemail.PlayCallerID, false)
	r.option("VMPlayMsgDateTime", &u.Voicemail.PlayDateTime, "None", "Play12Hr", "Play24Hr")
	r.option("VMEmailOptions", &u.Voicemail.EmailMode, "None", "Notification", "Attachment", "AttachmentAndDelete")
	r.text("VMLanguage", &u.Voicemail.Language)
	if index, pin := r.get("VMPIN"); pin != "" {
		if digits(pin) {
			u.Voicemail.PIN = Secret{pin}
			r.read = true
		} else {
			r.miss(index, "voicemail PIN must contain only digits", pin)
		}
	}
	readCSVPhone(r, u)
	if index, value := r.get("BLF"); value != "" {
		u.Keys = readKeys(value, r.position(index), []byte(value), r.take, func(issue Field) {
			r.missed = append(r.missed, issue)
		})
		r.read = r.read || len(u.Keys) > 0
	}
}

func readCSVPhone(r *csvRow, u *User) {
	var phone Device
	if index, mac := r.get("MAC"); mac != "" {
		if len(mac) == 12 && strings.IndexFunc(mac, func(ch rune) bool {
			return !strings.ContainsRune("0123456789abcdefABCDEF", ch)
		}) == -1 {
			phone.MAC = mac
			r.read = true
		} else {
			r.miss(index, "expected a 12-digit hexadecimal MAC address", mac)
		}
	}
	r.text("Template", &phone.Template)
	r.text("Model", &phone.Model)
	r.text("Router", &phone.Router)
	r.text("Language", &phone.Language)
	r.text("Ringtone", &phone.Ringtone)
	r.text("QRingtone", &phone.QueueTone)
	if phone != (Device{}) {
		u.Phones = []Device{phone}
	}
}

func readRole(value string) string {
	var role struct {
		XMLName xml.Name
		Attrs   []xml.Attr `xml:",any,attr"`
		Text    string     `xml:",chardata"`
		Extra   []extraXML `xml:",any"`
	}
	if !readXML(value, &role) || role.XMLName != (xml.Name{Local: "role"}) || len(role.Attrs) != 1 ||
		role.Attrs[0].Name != (xml.Name{Local: "name"}) || strings.TrimSpace(role.Text) != "" || len(role.Extra) != 0 {
		return ""
	}
	name := role.Attrs[0].Value
	switch name {
	case "users", "receptionists", "managers", "group_admins", "group_owners", "system_admins", "system_owners":
		return name
	default:
		return ""
	}
}
