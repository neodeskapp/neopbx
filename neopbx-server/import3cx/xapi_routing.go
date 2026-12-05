package import3cx

func readTrunk(o *object, v *Trunk) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	field(o, "ExternalNumber", &v.ExternalNumber)
	o.required("Id", v.ID != nil || v.Number != "" || v.ExternalNumber != "")
	field(o, "AuthID", &v.AuthID)
	field(o, "SeparateAuthId", &v.SeparateAuthID)
	field(o, "UseSeparateAuthId", &v.UseSeparateAuthID)
	field(o, "OutboundCallerID", &v.OutboundCallerID)
	field(o, "SecondaryRegistrar", &v.SecondaryRegistrar)
	enum(o, "Direction", &v.Direction, "None Inbound Outbound Both")
	field(o, "EnableInboundCalls", &v.InboundEnabled)
	field(o, "EnableOutboundCalls", &v.OutboundEnabled)
	password := child(o, "AuthPassword", readTrunkPassword)
	if password != nil {
		v.Password = password.Password
		v.PasswordConcealed = password.PasswordConcealed
	}
	v.Provider = child(o, "Gateway", readTrunkProvider)
	v.DIDs = scalars[string](o, "DidNumbers")
	v.Rules = nested(o, "RoutingRules", readInboundRule)
}

func readTrunkPassword(o *object, v *Trunk) {
	field(o, "Concealed", &v.PasswordConcealed)
	if v.PasswordConcealed != nil && *v.PasswordConcealed {
		loc := o.loc.child("Value")
		o.p.miss(loc, "source concealed the trunk password", o.pop("Value"))
		return
	}
	o.secret("Value", &v.Password)
}

func readTrunkProvider(o *object, v *TrunkProvider) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	field(o, "TemplateFilename", &v.Template)
	enum(o, "Type", &v.Type, "Unknown Analog Provider BridgeMaster BridgeSlave BridgeSlaveOverTunnel BRI T1 E1")
	field(o, "Host", &v.Registrar)
	field(o, "Port", &v.RegistrarPort)
	field(o, "ProxyHost", &v.Proxy)
	field(o, "ProxyPort", &v.ProxyPort)
	enum(o, "RequireRegistrationFor", &v.Registration, "Nothing IncomingCalls OutgoingCalls InOutCalls")
	v.Codecs = scalars[string](o, "Codecs")
}

func readTrunkTemplate(o *object, v *TrunkTemplate) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	o.required("Id", v.ID != "" || v.Name != "")
	field(o, "Description", &v.Description)
	enum(o, "TemplateType", &v.Type, "Preferred Supported Dedicated ThirdParty Deleted Unknown")
	field(o, "IsCustom", &v.Custom)
	field(o, "DefaultRegistrarPort", &v.DefaultRegistrarPort)
	field(o, "DefaultProxyPort", &v.DefaultProxyPort)
	v.Countries = scalars[string](o, "Countries")
}

func readDID(o *object, v *DID) {
	field(o, "Number", &v.Number)
	o.required("Number", v.Number != "")
	field(o, "TrunkId", &v.TrunkID)
	field(o, "TemplateFileName", &v.Template)
	v.Rule = child(o, "RoutingRule", readInboundRule)
}

func readInboundRule(o *object, v *InboundRule) {
	field(o, "Id", &v.ID)
	field(o, "RuleName", &v.Name)
	enum(o, "Condition", &v.Condition, conditions)
	enum(o, "CallType", &v.CallType, callTypes)
	field(o, "Data", &v.Match)
	field(o, "AlterDestinationDuringHolidays", &v.UseHoliday)
	field(o, "AlterDestinationDuringOutOfOfficeHours", &v.UseOutOfOffice)
	v.Trunk = child(o, "TrunkDN", readPeer)
	v.Hours = child(o, "Hours", readSchedule)
	v.Office = child(o, "OfficeHoursDestination", readDestination)
	v.OutOfOffice = child(o, "OutOfOfficeHoursDestination", readDestination)
	v.Holiday = child(o, "HolidaysDestination", readDestination)
}

func readOutboundRule(o *object, v *OutboundRule) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	o.required("Name", v.ID != nil || v.Name != "")
	field(o, "Prefix", &v.Prefix)
	field(o, "NumberLengthRanges", &v.Lengths)
	field(o, "Priority", &v.Priority)
	field(o, "EmergencyRule", &v.Emergency)
	v.DepartmentIDs = scalars[int](o, "GroupIds")
	v.DepartmentNames = scalars[string](o, "GroupNames")
	v.ExtensionRanges = nested(o, "DNRanges", readNumberRange)
	v.Routes = nested(o, "Routes", readOutboundRoute)
}

func readNumberRange(o *object, v *NumberRange) {
	field(o, "From", &v.From)
	field(o, "To", &v.To)
}

func readOutboundRoute(o *object, v *OutboundRoute) {
	field(o, "TrunkId", &v.TrunkID)
	field(o, "TrunkName", &v.TrunkName)
	field(o, "Append", &v.Append)
	field(o, "Prepend", &v.Prepend)
	field(o, "CallerID", &v.CallerID)
	var strip *uint8
	if field(o, "StripDigits", &strip) {
		value := int(*strip)
		v.StripDigits = &value
	}
}

func readPeer(o *object, v *Peer) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	field(o, "Number", &v.Number)
	enum(o, "Type", &v.Type, peerTypes)
	o.required("Number", v.ID != nil || v.Number != "")
}

func readRingGroup(o *object, v *RingGroup) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	field(o, "Name", &v.Name)
	o.required("Number", v.ID != nil || v.Number != "")
	enum(o, "RingStrategy", &v.Strategy, "Hunt RingAll Paging")
	field(o, "RingTime", &v.RingTime)
	field(o, "GreetingFile", &v.Greeting)
	v.Members = nested(o, "Members", readPeer)
	v.NoAnswer = child(o, "ForwardNoAnswer", readDestination)
	v.OutOfOffice = child(o, "OutOfOfficeRoute", readRoute)
	v.Break = child(o, "BreakRoute", readRoute)
	v.Holiday = child(o, "HolidaysRoute", readRoute)
}

func readQueue(o *object, v *Queue) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	field(o, "Name", &v.Name)
	o.required("Number", v.ID != nil || v.Number != "")
	enum(o, "PollingStrategy", &v.Strategy, "Hunt RingAll HuntRandomStart NextAgent LongestWaiting LeastTalkTime FewestAnswered HuntBy3s First3Available SkillBasedRouting_RingAll SkillBasedRouting_HuntRandomStart SkillBasedRouting_RoundRobin SkillBasedRouting_FewestAnswered")
	field(o, "RingTimeout", &v.RingTimeout)
	field(o, "MaxCallersInQueue", &v.MaxCallers)
	field(o, "MasterTimeout", &v.MaxWait)
	field(o, "WrapUpTime", &v.WrapUpTime)
	field(o, "GreetingFile", &v.Greeting)
	field(o, "IntroFile", &v.Intro)
	field(o, "OnHoldFile", &v.OnHold)
	v.Agents = nested(o, "Agents", readQueueAgent)
	v.Managers = nested(o, "Managers", readPeer)
	v.NoAnswer = child(o, "ForwardNoAnswer", readDestination)
	v.OutOfOffice = child(o, "OutOfOfficeRoute", readRoute)
	v.Break = child(o, "BreakRoute", readRoute)
	v.Holiday = child(o, "HolidaysRoute", readRoute)
}

func readQueueAgent(o *object, v *QueueAgent) {
	readPeer(o, &v.Peer)
	field(o, "SkillGroup", &v.SkillGroup)
}

func readIVR(o *object, v *IVR) {
	field(o, "Id", &v.ID)
	field(o, "Number", &v.Number)
	field(o, "Name", &v.Name)
	o.required("Number", v.ID != nil || v.Number != "")
	enum(o, "IVRType", &v.Type, "Default CodeBased ScriptBased Wakeup")
	field(o, "PromptFilename", &v.Prompt)
	field(o, "Timeout", &v.Timeout)
	field(o, "InvalidKeyForwardDN", &v.InvalidKeyNumber)
	field(o, "TimeoutForwardDN", &v.TimeoutNumber)
	enum(o, "TimeoutForwardType", &v.TimeoutAction, ivrActions)
	enum(o, "TimeoutForwardPeerType", &v.TimeoutPeerType, peerTypes)
	field(o, "TransferEnable", &v.AllowTransfer)
	v.Keys = nested(o, "Forwards", readIVRKey)
	v.OutOfOffice = child(o, "OutOfOfficeRoute", readRoute)
	v.Break = child(o, "BreakRoute", readRoute)
	v.Holiday = child(o, "HolidaysRoute", readRoute)
}

func readIVRKey(o *object, v *IVRKey) {
	field(o, "Id", &v.ID)
	field(o, "Input", &v.Input)
	enum(o, "ForwardType", &v.Action, ivrActions)
	field(o, "ForwardDN", &v.Number)
	enum(o, "PeerType", &v.PeerType, peerTypes)
	o.required("Input", v.ID != nil || v.Input != "")
}

func readOfficeHours(o *object, v *System) {
	field(o, "TimeZoneId", &v.TimeZone)
	field(o, "SystemLanguage", &v.Language)
	v.Hours = child(o, "Hours", readSchedule)
	v.BreakTime = child(o, "BreakTime", readSchedule)
	v.Holidays = nested(o, "OfficeHolidays", readHoliday)
}

func readSchedule(o *object, v *Schedule) {
	enum(o, "Type", &v.Type, "AllHours OfficeHours OutOfOfficeHours SpecificHours SpecificHoursExcludingHolidays OutOfSpecificHours OutOfSpecificHoursIncludingHolidays Never BreakTime")
	field(o, "IgnoreHolidays", &v.IgnoreHolidays)
	v.Periods = nested(o, "Periods", readPeriod)
}

func readPeriod(o *object, v *Period) {
	enum(o, "DayOfWeek", &v.Day, "Sunday Monday Tuesday Wednesday Thursday Friday Saturday")
	field(o, "Start", &v.Start)
	field(o, "Stop", &v.Stop)
}

func readHoliday(o *object, v *Holiday) {
	field(o, "Id", &v.ID)
	field(o, "Name", &v.Name)
	field(o, "Group", &v.Group)
	field(o, "HolidayPrompt", &v.Prompt)
	field(o, "IsRecurrent", &v.Recurring)
	field(o, "TimeOfStartDate", &v.StartTime)
	field(o, "TimeOfEndDate", &v.EndTime)
	field(o, "Year", &v.Year)
	field(o, "YearEnd", &v.EndYear)
	for _, part := range []struct {
		key    string
		target **int
	}{
		{"Day", &v.Day}, {"DayEnd", &v.EndDay},
		{"Month", &v.Month}, {"MonthEnd", &v.EndMonth},
	} {
		var value uint8
		if field(o, part.key, &value) {
			parsed := int(value)
			*part.target = &parsed
		}
	}
}

func readRoute(o *object, v *Route) {
	field(o, "IsPromptEnabled", &v.PromptEnabled)
	field(o, "Prompt", &v.Prompt)
	v.Destination = child(o, "Route", readDestination)
}

func readDestination(o *object, v *Destination) {
	enum(o, "To", &v.Action, "None VoiceMail Extension Queue RingGroup IVR External Fax Boomerang Deflect VoiceMailOfDestination Callback RoutePoint ProceedWithNoExceptions")
	enum(o, "Type", &v.PeerType, peerTypes)
	field(o, "Number", &v.Number)
	field(o, "Name", &v.Name)
	field(o, "External", &v.External)
}
