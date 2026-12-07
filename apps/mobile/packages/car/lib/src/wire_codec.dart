import 'car_strings.dart';
import 'models.dart';
import 'messages.g.dart';

WireCallDirection toWireDirection(CarCallDirection direction) {
  switch (direction) {
    case CarCallDirection.incoming:
      return WireCallDirection.incoming;
    case CarCallDirection.outgoing:
      return WireCallDirection.outgoing;
    case CarCallDirection.missed:
      return WireCallDirection.missed;
  }
}

CarCallOrigin fromWireOrigin(WireCarOrigin origin) {
  switch (origin) {
    case WireCarOrigin.carPlay:
      return CarCallOrigin.carPlay;
    case WireCarOrigin.androidAuto:
      return CarCallOrigin.androidAuto;
    case WireCarOrigin.siri:
      return CarCallOrigin.siri;
    case WireCarOrigin.googleAssistant:
      return CarCallOrigin.googleAssistant;
  }
}

CarPlatform fromWirePlatform(WireCarPlatform platform) {
  switch (platform) {
    case WireCarPlatform.none:
      return CarPlatform.none;
    case WireCarPlatform.carPlay:
      return CarPlatform.carPlay;
    case WireCarPlatform.androidAuto:
      return CarPlatform.androidAuto;
  }
}

WirePhoneNumber toWirePhoneNumber(CarPhoneNumber number) {
  return WirePhoneNumber(label: number.label, number: number.number);
}

WireFavourite toWireFavourite(CarFavourite favourite) {
  return WireFavourite(
    id: favourite.id,
    name: favourite.name,
    number: favourite.number,
    additionalNumbers: favourite.additionalNumbers
        .map(toWirePhoneNumber)
        .toList(growable: false),
    phoneSystemId: favourite.phoneSystemId,
    phoneSystemName: favourite.phoneSystemName,
    subtitle: favourite.subtitle,
  );
}

WireRecentCall toWireRecentCall(CarRecentCall call) {
  return WireRecentCall(
    id: call.id,
    name: call.name,
    number: call.number,
    time: call.time,
    duration: call.duration,
    direction: toWireDirection(call.direction),
    phoneSystemId: call.phoneSystemId,
    phoneSystemName: call.phoneSystemName,
    contactId: call.contactId,
    additionalNumbers: call.additionalNumbers
        .map(toWirePhoneNumber)
        .toList(growable: false),
  );
}

WireVoicemail toWireVoicemail(CarVoicemail voicemail) {
  return WireVoicemail(
    id: voicemail.id,
    name: voicemail.name,
    number: voicemail.number,
    time: voicemail.time,
    duration: voicemail.duration,
    phoneSystemId: voicemail.phoneSystemId,
    phoneSystemName: voicemail.phoneSystemName,
    heard: voicemail.heard,
  );
}

WireCarStrings toWireStrings(CarStrings strings) {
  return WireCarStrings(
    favouritesTab: strings.favouritesTab,
    recentCallsTab: strings.recentCallsTab,
    voicemailTab: strings.voicemailTab,
    emptyFavourites: strings.emptyFavourites,
    emptyRecentCalls: strings.emptyRecentCalls,
    emptyVoicemail: strings.emptyVoicemail,
    signInRequiredTitle: strings.signInRequiredTitle,
    signInRequiredBody: strings.signInRequiredBody,
    lockedTitle: strings.lockedTitle,
    lockedBody: strings.lockedBody,
    missedLabel: strings.missedLabel,
    incomingLabel: strings.incomingLabel,
    outgoingLabel: strings.outgoingLabel,
    callAction: strings.callAction,
    playVoicemailAction: strings.playVoicemailAction,
    newVoicemailLabel: strings.newVoicemailLabel,
    numbersSection: strings.numbersSection,
    voiceCallPrompt: strings.voiceCallPrompt,
  );
}

WireCarSnapshot toWireSnapshot(CarSnapshot snapshot, CarStrings strings) {
  return WireCarSnapshot(
    favourites: snapshot.favourites
        .map(toWireFavourite)
        .toList(growable: false),
    recentCalls: snapshot.recentCalls
        .map(toWireRecentCall)
        .toList(growable: false),
    voicemails: snapshot.voicemails
        .map(toWireVoicemail)
        .toList(growable: false),
    languageCode: snapshot.languageCode,
    signedIn: snapshot.signedIn,
    locked: snapshot.locked,
    strings: toWireStrings(strings),
  );
}

CarCallRequest fromWireCallRequest(WireCallRequest request) {
  return CarCallRequest(
    number: request.number,
    personName: request.personName,
    contactId: request.contactId,
    phoneSystemId: request.phoneSystemId,
    origin: fromWireOrigin(request.origin),
  );
}

CarVoicemailRequest fromWireVoicemailRequest(WireVoicemailRequest request) {
  return CarVoicemailRequest(
    voicemailId: request.voicemailId,
    phoneSystemId: request.phoneSystemId,
    origin: fromWireOrigin(request.origin),
  );
}

CarDrivingState fromWireDrivingState(WireDrivingState state) {
  return CarDrivingState(
    connected: state.connected,
    platform: fromWirePlatform(state.platform),
    driving: state.driving,
    phoneLocked: state.phoneLocked,
    maxListItems: state.maxListItems,
  );
}

CarCapabilities fromWireCapabilities(WireCarCapabilities capabilities) {
  return CarCapabilities(
    platform: fromWirePlatform(capabilities.platform),
    carUiEnabled: capabilities.carUiEnabled,
    keypadAllowed: capabilities.keypadAllowed,
    voiceCallingSupported: capabilities.voiceCallingSupported,
    maxListItems: capabilities.maxListItems,
    maxTabs: capabilities.maxTabs,
  );
}
