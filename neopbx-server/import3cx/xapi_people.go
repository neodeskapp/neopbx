package import3cx

func readUser(o *object, v *User) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	o.required("Number", v.Number != "")
	field(o, "FirstName", &v.FirstName)
	field(o, "LastName", &v.LastName)
	field(o, "DisplayName", &v.DisplayName)
	field(o, "EmailAddress", &v.Email)
	field(o, "Mobile", &v.Mobile)
	field(o, "OutboundCallerID", &v.OutboundCallerID)
	field(o, "Language", &v.Language)
	field(o, "CurrentProfileName", &v.Status)
	field(o, "SIPID", &v.SIPID)
	field(o, "AuthID", &v.AuthID)
	o.secret("AuthPassword", &v.SIPPassword)
	o.secret("AccessPassword", &v.AccessPassword)
	o.secret("DeskphonePassword", &v.DeskphonePassword)
	field(o, "Enabled", &v.Enabled)
	field(o, "HideInPhonebook", &v.HideInPhonebook)
	field(o, "PrimaryGroupId", &v.PrimaryDepartmentID)
	v.Memberships = nested(o, "Groups", readMembership)
	v.Phones = nested(o, "Phones", readPhone)
	v.Hours = child(o, "Hours", readSchedule)
	v.BreakTime = child(o, "BreakTime", readSchedule)
	v.Forwarding = nested(o, "ForwardingProfiles", readForwardingProfile)
	v.ForwardingExceptions = nested(o, "ForwardingExceptions", readForwardingException)
	v.Voicemail.Greetings = nested(o, "Greetings", readGreeting)
	field(o, "VMEnabled", &v.Voicemail.Enabled)
	field(o, "VMDisablePinAuth", &v.Voicemail.PINDisabled)
	enum(o, "VMEmailOptions", &v.Voicemail.EmailMode, "None Notification Attachment AttachmentAndDelete VmailToMembers EmailToExtrasOnly")
	field(o, "VMPlayCallerID", &v.Voicemail.PlayCallerID)
	enum(o, "VMPlayMsgDateTime", &v.Voicemail.PlayDateTime, "None Play12Hr Play24Hr")
	o.secret("VMPIN", &v.Voicemail.PIN)
	var blfs string
	// XAPI declares Blfs as a string. Its encoding is checked against the CSV form.
	raw := o.fields["Blfs"]
	if field(o, "Blfs", &blfs) && blfs != "" {
		loc := o.loc.child("Blfs")
		v.Keys = readKeys(blfs, loc, raw, o.p.take, func(issue Field) {
			o.p.missed = append(o.p.missed, issue)
		})
	}
}

func readDepartment(o *object, v *Department) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	field(o, "Name", &v.Name)
	o.required("Name", v.ID != nil || v.Name != "")
	field(o, "Language", &v.Language)
	field(o, "TimeZoneId", &v.TimeZone)
	field(o, "IsDefault", &v.Default)
	field(o, "GloballyVisible", &v.GloballyVisible)
	v.Members = nested(o, "Members", readMembership)
	v.Rights = nested(o, "Rights", readRights)
	v.Hours = child(o, "Hours", readSchedule)
	v.BreakTime = child(o, "BreakTime", readSchedule)
	v.Holidays = nested(o, "OfficeHolidays", readHoliday)
	v.Office = child(o, "OfficeRoute", readRoute)
	v.OutOfOffice = child(o, "OutOfOfficeRoute", readRoute)
	v.Break = child(o, "BreakRoute", readRoute)
	v.Holiday = child(o, "HolidaysRoute", readRoute)
}

func readMembership(o *object, v *Membership) {
	field(o, "Id", &v.ID)
	field(o, "GroupId", &v.DepartmentID)
	field(o, "Name", &v.Name)
	field(o, "Number", &v.Number)
	field(o, "MemberName", &v.MemberName)
	enum(o, "Type", &v.Type, peerTypes)
	o.required("Id", v.ID != nil || v.DepartmentID != nil || v.Name != "" || v.Number != "")
	v.Rights = child(o, "Rights", readRights)
	v.DepartmentRights = child(o, "GroupRights", readRights)
}

func readRights(o *object, v *Rights) {
	field(o, "RoleName", &v.Role)
	for _, key := range []string{
		"AllowIVR", "AllowParking", "AllowToChangePresence", "AllowToManageCompanyBook", "AssignClearOperations",
		"CanBargeIn", "CanIntercom", "CanSeeGroupCalls", "CanSeeGroupMembers", "CanSeeGroupRecordings",
		"Invalid", "PerformOperations", "ShowMyCalls", "ShowMyPresence", "ShowMyPresenceOutside",
	} {
		var value bool
		if field(o, key, &value) {
			if v.Flags == nil {
				v.Flags = make(map[string]bool)
			}
			v.Flags[key] = value
		}
	}
}

func readPhone(o *object, v *Device) {
	field(o, "Id", &v.ID)
	field(o, "MacAddress", &v.MAC)
	field(o, "Name", &v.Name)
	field(o, "TemplateName", &v.Template)
	o.required("MacAddress", v.ID != nil || v.MAC != "")
	settings := child(o, "Settings", readPhoneSettings)
	if settings != nil {
		v.Language, v.Ringtone, v.QueueTone = settings.Language, settings.Ringtone, settings.QueueTone
		v.PhoneSecret = settings.PhoneSecret
	}
}

func readPhoneSettings(o *object, v *Device) {
	field(o, "PhoneLanguage", &v.Language)
	field(o, "RingTone", &v.Ringtone)
	field(o, "QueueRingTone", &v.QueueTone)
	o.secret("Secret", &v.PhoneSecret)
}

func readDeviceInfo(o *object, v *Device) {
	field(o, "Id", &v.ID)
	field(o, "MAC", &v.MAC)
	field(o, "Vendor", &v.Vendor)
	field(o, "Model", &v.Model)
	field(o, "TemplateName", &v.Template)
	field(o, "Assigned", &v.Assigned)
	field(o, "AssignedUser", &v.AssignedUser)
	o.required("MAC", v.ID != nil || v.MAC != "")
}

func readForwardingProfile(o *object, v *ForwardingProfile) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	o.required("Name", v.ID != nil || v.Name != "")
	field(o, "CustomName", &v.CustomName)
	field(o, "CustomMessage", &v.Message)
	field(o, "RingMyMobile", &v.RingMobile)
	field(o, "AcceptMultipleCalls", &v.AcceptMultipleCalls)
	field(o, "BlockPushCalls", &v.BlockPush)
	field(o, "DisableRingGroupCalls", &v.DisableRingGroups)
	field(o, "OfficeHoursAutoQueueLogOut", &v.AutoQueueLogout)
	field(o, "NoAnswerTimeout", &v.NoAnswerTimeout)
	v.Available = child(o, "AvailableRoute", readAvailableForwarding)
	v.Away = child(o, "AwayRoute", readAwayForwarding)
}

func readAvailableForwarding(o *object, v *AvailableForwarding) {
	field(o, "BusyAllCalls", &v.BusyAll)
	field(o, "NoAnswerAllCalls", &v.NoAnswerAll)
	field(o, "NotRegisteredAllCalls", &v.UnregisteredAll)
	v.BusyInternal = child(o, "BusyInternal", readDestination)
	v.BusyExternal = child(o, "BusyExternal", readDestination)
	v.NoAnswerInternal = child(o, "NoAnswerInternal", readDestination)
	v.NoAnswerExternal = child(o, "NoAnswerExternal", readDestination)
	v.UnregisteredInternal = child(o, "NotRegisteredInternal", readDestination)
	v.UnregisteredExternal = child(o, "NotRegisteredExternal", readDestination)
}

func readAwayForwarding(o *object, v *AwayForwarding) {
	field(o, "AllHoursInternal", &v.AllHoursInternal)
	field(o, "AllHoursExternal", &v.AllHoursExternal)
	v.Internal = child(o, "Internal", readDestination)
	v.External = child(o, "External", readDestination)
}

func readForwardingException(o *object, v *ForwardingException) {
	field(o, "Id", &v.ID)
	field(o, "Enabled", &v.Enabled)
	enum(o, "Condition", &v.Condition, conditions)
	enum(o, "CallType", &v.CallType, callTypes)
	field(o, "Data", &v.Match)
	v.Destination = child(o, "Destination", readDestination)
	v.Hours = child(o, "Hours", readSchedule)
}

func readGreeting(o *object, v *Greeting) {
	field(o, "DisplayName", &v.Name)
	field(o, "Filename", &v.Filename)
	o.required("Filename", v.Filename != "")
	enum(o, "Type", &v.Profile, "Default Available Away OutOfOffice Available2 OutOfOffice2")
}

func readSystemVoicemail(o *object, v *SystemVoicemail) {
	field(o, "Extension", &v.Extension)
	field(o, "AutoDeleteEnabled", &v.AutoDelete)
	field(o, "AutoDeleteDays", &v.AutoDeleteDays)
	field(o, "MinDuration", &v.MinimumDuration)
	field(o, "OperatorEnabled", &v.OperatorEnabled)
	field(o, "Quota", &v.Quota)
}

func readContact(o *object, v *Contact) {
	field(o, "Id", &v.ID)
	field(o, "FirstName", &v.FirstName)
	field(o, "LastName", &v.LastName)
	field(o, "CompanyName", &v.Company)
	field(o, "Department", &v.Department)
	field(o, "Title", &v.Title)
	field(o, "Email", &v.Email)
	field(o, "PhoneNumber", &v.Phone)
	field(o, "Mobile2", &v.Mobile2)
	field(o, "Home", &v.Home)
	field(o, "Business", &v.Business)
	field(o, "Business2", &v.Business2)
	field(o, "BusinessFax", &v.BusinessFax)
	field(o, "Other", &v.Other)
	field(o, "Pager", &v.Pager)
	enum(o, "ContactType", &v.Source, "3CX CRM Google M365")
	field(o, "Tag", &v.Tag)
}

func readSystemStatus(o *object, v *System) {
	field(o, "Version", &v.Version)
	o.required("Version", v.Version != "")
}

func readSystemParameters(o *object, v *System) {
	field(o, "Version", &v.Version)
	field(o, "GlobalLanguage", &v.Language)
	var length *int
	raw := o.fields["ENL"]
	if field(o, "ENL", &length) {
		if *length <= 0 {
			o.p.miss(o.loc.child("ENL"), "extension length must be positive", raw)
		} else {
			v.ExtensionLength = length
		}
	}
}

func readNumberingSettings(o *object, v *System) {
	field(o, "CountryName", &v.Country)
	field(o, "CountryCode", &v.CountryCode)
}

func readParameter(o *object, v *Parameter) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	field(o, "Description", &v.Description)
	o.secret("Value", &v.Value)
	o.required("Name", v.Name != "")
}

func readBlockedNumber(o *object, v *BlockedNumber) {
	field(o, "Id", &v.ID)
	field(o, "CallerId", &v.CallerID)
	field(o, "Description", &v.Description)
	o.required("CallerId", v.CallerID != "")
}

func readEmergencySite(o *object, v *EmergencySite) {
	field(o, "Id", &v.ID)
	field(o, "FriendlyName", &v.Name)
	o.required("Id", v.ID != "")
}

func readPrompt(o *object, v *Media) {
	v.Kind = "prompt"
	field(o, "Filename", &v.Filename)
	field(o, "DisplayName", &v.Name)
	o.secret("FileLink", &v.URL)
	o.required("Filename", v.Filename != "")
}

func readRecording(o *object, v *Media) {
	v.Kind = "recording"
	field(o, "Id", &v.ID)
	o.secret("RecordingUrl", &v.URL)
	o.secret("ArchivedUrl", &v.ArchivedURL)
	o.required("Id", v.ID != nil)
}

func digits(s string) bool {
	if s == "" {
		return false
	}
	for _, ch := range s {
		if ch < '0' || ch > '9' {
			return false
		}
	}
	return true
}
