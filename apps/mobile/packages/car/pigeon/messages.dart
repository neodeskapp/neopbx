import 'package:pigeon/pigeon.dart';

// Pigeon schema for the NeoPBX car plugin.
// Regenerate after edits with:
//   dart run pigeon --input pigeon/messages.dart

@ConfigurePigeon(
  PigeonOptions(
    dartPackageName: 'neopbx_car',
    dartOut: 'lib/src/messages.g.dart',
    kotlinOut: 'android/src/main/kotlin/org/neopbx/neopbx_car/Messages.g.kt',
    kotlinOptions: KotlinOptions(package: 'org.neopbx.neopbx_car'),
    swiftOut: [
      'ios/neopbx_car/Sources/neopbx_car/Messages.g.swift',
    ],
  ),
)
enum WireCallDirection {
  incoming,
  outgoing,
  missed,
}

enum WireCarOrigin {
  carPlay,
  androidAuto,
  siri,
  googleAssistant,
}

enum WireCarPlatform {
  none,
  carPlay,
  androidAuto,
}

class WirePhoneNumber {
  WirePhoneNumber({
    required this.label,
    required this.number,
  });

  String label;
  String number;
}

class WireFavourite {
  WireFavourite({
    required this.id,
    required this.name,
    required this.number,
    required this.additionalNumbers,
    required this.phoneSystemId,
    required this.phoneSystemName,
    this.subtitle,
  });

  String id;
  String name;
  String number;
  List<WirePhoneNumber> additionalNumbers;
  String phoneSystemId;
  String phoneSystemName;
  String? subtitle;
}

class WireRecentCall {
  WireRecentCall({
    required this.id,
    required this.name,
    required this.number,
    required this.time,
    this.duration,
    required this.direction,
    required this.phoneSystemId,
    required this.phoneSystemName,
    this.contactId,
    required this.additionalNumbers,
  });

  String id;
  String name;
  String number;
  String time;
  String? duration;
  WireCallDirection direction;
  String phoneSystemId;
  String phoneSystemName;
  String? contactId;
  List<WirePhoneNumber> additionalNumbers;
}

class WireVoicemail {
  WireVoicemail({
    required this.id,
    required this.name,
    required this.number,
    required this.time,
    required this.duration,
    required this.phoneSystemId,
    required this.phoneSystemName,
    required this.heard,
  });

  String id;
  String name;
  String number;
  String time;
  String duration;
  String phoneSystemId;
  String phoneSystemName;
  bool heard;
}

class WireCarStrings {
  WireCarStrings({
    required this.favouritesTab,
    required this.recentCallsTab,
    required this.voicemailTab,
    required this.emptyFavourites,
    required this.emptyRecentCalls,
    required this.emptyVoicemail,
    required this.signInRequiredTitle,
    required this.signInRequiredBody,
    required this.lockedTitle,
    required this.lockedBody,
    required this.missedLabel,
    required this.incomingLabel,
    required this.outgoingLabel,
    required this.callAction,
    required this.playVoicemailAction,
    required this.newVoicemailLabel,
    required this.numbersSection,
    required this.voiceCallPrompt,
  });

  String favouritesTab;
  String recentCallsTab;
  String voicemailTab;
  String emptyFavourites;
  String emptyRecentCalls;
  String emptyVoicemail;
  String signInRequiredTitle;
  String signInRequiredBody;
  String lockedTitle;
  String lockedBody;
  String missedLabel;
  String incomingLabel;
  String outgoingLabel;
  String callAction;
  String playVoicemailAction;
  String newVoicemailLabel;
  String numbersSection;
  String voiceCallPrompt;
}

class WireCarSnapshot {
  WireCarSnapshot({
    required this.favourites,
    required this.recentCalls,
    required this.voicemails,
    required this.languageCode,
    required this.signedIn,
    required this.locked,
    required this.strings,
  });

  List<WireFavourite> favourites;
  List<WireRecentCall> recentCalls;
  List<WireVoicemail> voicemails;
  String languageCode;
  bool signedIn;
  bool locked;
  WireCarStrings strings;
}

class WireCallRequest {
  WireCallRequest({
    this.number,
    this.personName,
    this.contactId,
    this.phoneSystemId,
    required this.origin,
  });

  String? number;
  String? personName;
  String? contactId;
  String? phoneSystemId;
  WireCarOrigin origin;
}

class WireVoicemailRequest {
  WireVoicemailRequest({
    required this.voicemailId,
    required this.phoneSystemId,
    required this.origin,
  });

  String voicemailId;
  String phoneSystemId;
  WireCarOrigin origin;
}

class WireDrivingState {
  WireDrivingState({
    required this.connected,
    required this.platform,
    required this.driving,
    required this.phoneLocked,
    required this.maxListItems,
  });

  bool connected;
  WireCarPlatform platform;
  bool driving;
  bool phoneLocked;
  int maxListItems;
}

class WireCarCapabilities {
  WireCarCapabilities({
    required this.platform,
    required this.carUiEnabled,
    required this.keypadAllowed,
    required this.voiceCallingSupported,
    required this.maxListItems,
    required this.maxTabs,
  });

  WireCarPlatform platform;
  bool carUiEnabled;
  bool keypadAllowed;
  bool voiceCallingSupported;
  int maxListItems;
  int maxTabs;
}

@HostApi()
abstract class CarHostApi {
  void updateSnapshot(WireCarSnapshot snapshot);
  void updateStrings(WireCarStrings strings);
  void donateContacts(List<WireFavourite> contacts);
  WireCarCapabilities getCapabilities();
  WireDrivingState getDrivingState();
  List<WireCallRequest> takePendingCallRequests();
  List<WireVoicemailRequest> takePendingVoicemailRequests();
}

@FlutterApi()
abstract class CarFlutterApi {
  void onCallRequested(WireCallRequest request);
  void onVoicemailRequested(WireVoicemailRequest request);
  void onDrivingStateChanged(WireDrivingState state);
}
