package import3cx

import (
	"encoding/json"
	"strings"
)

// The enum spellings are part of the XAPI contract. Keep their source meaning
// for a later mapping step. Report unsupported values with the original JSON.
func enum(o *object, key string, target *string, allowed string) {
	raw := o.pop(key)
	if raw == nil || isNull(raw) {
		return
	}
	var value string
	if err := json.Unmarshal(raw, &value); err == nil {
		for member := range strings.FieldsSeq(allowed) {
			if value == member {
				*target = value
				o.read = true
				return
			}
		}
	}
	o.p.miss(o.loc.child(key), "unsupported enum value", raw)
}

const (
	peerTypes  = "None Extension Queue RingGroup IVR Fax Conference SpecialMenu Parking ExternalLine Group RoutePoint"
	callTypes  = "AllCalls InternalCallsOnly ExternalCallsOnly"
	conditions = "NoAnswer PhoneBusy PhoneNotRegistered ForwardAll BasedOnCallerID BasedOnDID"
	ivrActions = "EndCall Extension RingGroup Queue IVR VoiceMail CallByName RepeatPrompt CustomInput"
)
