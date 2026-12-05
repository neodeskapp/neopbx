package import3cx

import (
	"encoding/xml"
	"io"
	"strconv"
	"strings"
)

type extraXML struct{ XMLName xml.Name }

type blfDevice struct {
	XMLName xml.Name
	Attrs   []xml.Attr `xml:",any,attr"`
	Text    string     `xml:",chardata"`
	Lists   []blfList  `xml:"BLFS"`
	Extra   []extraXML `xml:",any"`
}

type blfList struct {
	XMLName xml.Name
	Attrs   []xml.Attr `xml:",any,attr"`
	Text    string     `xml:",chardata"`
	Keys    []blfKey   `xml:"BLF"`
	Extra   []extraXML `xml:",any"`
}

type blfKey struct {
	XMLName xml.Name
	Attrs   []xml.Attr `xml:",any,attr"`
	Value   string     `xml:",chardata"`
	Extra   []extraXML `xml:",any"`
}

func readXML(s string, target any) bool {
	// The exchange fields describe small XML fragments without declarations.
	if len(s) > 64<<10 || strings.Contains(s, "<!") || strings.Contains(s, "<?") {
		return false
	}
	decoder := xml.NewDecoder(strings.NewReader(strings.TrimSpace(s)))
	token, err := decoder.Token()
	start, ok := token.(xml.StartElement)
	if err != nil || !ok || decoder.DecodeElement(target, &start) != nil {
		return false
	}
	_, err = decoder.Token()
	return err == io.EOF
}

func readKeys(value string, loc Location, raw []byte, take func() bool, miss func(Field)) []PhoneKey {
	var source blfDevice
	protected := Secret{string(raw)}
	if !readXML(value, &source) || source.XMLName != (xml.Name{Local: "PhoneDevice"}) || len(source.Lists) != 1 {
		miss(Field{Location: loc, Reason: "unsupported BLF XML shape", Raw: protected})
		return nil
	}
	list := source.Lists[0]
	if list.XMLName.Space != "" {
		miss(Field{Location: loc, Reason: "unsupported BLF XML namespace", Raw: protected})
		return nil
	}
	if len(source.Attrs)+len(source.Extra)+len(list.Attrs)+len(list.Extra) != 0 || strings.TrimSpace(source.Text+list.Text) != "" {
		miss(Field{Location: loc, Reason: "BLF XML contains unsupported fields", Raw: protected})
	}
	var keys []PhoneKey
	seen := make(map[int]bool)
	for index, sourceKey := range list.Keys {
		if !take() {
			break
		}
		key, ok := parseKey(sourceKey)
		if !ok || seen[key.Position] {
			keyLoc := loc.child("BLF").child(strconv.Itoa(index))
			miss(Field{Location: keyLoc, Reason: "unsupported BLF key or duplicate position", Raw: protected})
			continue
		}
		seen[key.Position] = true
		keys = append(keys, key)
	}
	return keys
}

var keyTypes = [...]string{"BLF", "SpeedDial", "CustomSpeedDial", "SharedParking", "QueueLogin", "ProfileStatus", "Line"}

func parseKey(source blfKey) (PhoneKey, bool) {
	if source.XMLName.Space != "" || len(source.Extra) != 0 || len(source.Attrs) != 4 {
		return PhoneKey{}, false
	}
	fields := make(map[string]string, 4)
	for _, attr := range source.Attrs {
		if attr.Name.Space != "" {
			return PhoneKey{}, false
		}
		fields[attr.Name.Local] = attr.Value
	}
	id := fields["ID"]
	position, positionErr := strconv.Atoi(fields["BLFNo"])
	kind := fields["BLFType"]
	typeID, typeErr := strconv.Atoi(fields["BLFTypeID"])
	if id == "" || positionErr != nil || position < 0 || typeErr != nil || typeID < 0 || typeID >= len(keyTypes) || keyTypes[typeID] != kind {
		return PhoneKey{}, false
	}
	return PhoneKey{ID: id, Type: kind, Value: source.Value, Position: position, TypeID: typeID}, true
}
