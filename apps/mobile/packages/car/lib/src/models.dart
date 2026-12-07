import 'package:flutter/foundation.dart';

/// Direction of a call in the recent calls list.
enum CarCallDirection {
  incoming,
  outgoing,
  missed,
}

/// Where a call or voicemail request originated.
enum CarCallOrigin {
  carPlay,
  androidAuto,
  siri,
  googleAssistant,
}

/// Connected car projection platform.
enum CarPlatform {
  none,
  carPlay,
  androidAuto,
}

/// A labelled phone number for a contact.
///
/// Outside numbers are formatted with spaces between groups
/// (`+49 30 23125 417` or `030 23125 417`) and extensions stay plain (`202`).
@immutable
class CarPhoneNumber {
  const CarPhoneNumber({
    required this.label,
    required this.number,
  });

  final String label;
  final String number;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarPhoneNumber &&
            other.label == label &&
            other.number == number);
  }

  @override
  int get hashCode => Object.hash(label, number);

  @override
  String toString() => 'CarPhoneNumber(label: $label, number: $number)';
}

/// A favourite person shown in the car's Favourites tab and donated for voice.
@immutable
class CarFavourite {
  const CarFavourite({
    required this.id,
    required this.name,
    required this.number,
    this.additionalNumbers = const <CarPhoneNumber>[],
    required this.phoneSystemId,
    required this.phoneSystemName,
    this.subtitle,
  });

  final String id;
  final String name;
  final String number;
  final List<CarPhoneNumber> additionalNumbers;
  final String phoneSystemId;
  final String phoneSystemName;
  final String? subtitle;

  /// All numbers for this person, starting with the primary number.
  List<CarPhoneNumber> allNumbers({required String primaryLabel}) {
    return <CarPhoneNumber>[
      CarPhoneNumber(label: primaryLabel, number: number),
      ...additionalNumbers,
    ];
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarFavourite &&
            other.id == id &&
            other.name == name &&
            other.number == number &&
            listEquals(other.additionalNumbers, additionalNumbers) &&
            other.phoneSystemId == phoneSystemId &&
            other.phoneSystemName == phoneSystemName &&
            other.subtitle == subtitle);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    number,
    Object.hashAll(additionalNumbers),
    phoneSystemId,
    phoneSystemName,
    subtitle,
  );

  @override
  String toString() =>
      'CarFavourite(id: $id, name: $name, number: $number, '
      'phoneSystemId: $phoneSystemId)';
}

/// A recent call shown in the car's Recent calls tab.
@immutable
class CarRecentCall {
  const CarRecentCall({
    required this.id,
    required this.name,
    required this.number,
    required this.time,
    this.duration,
    required this.direction,
    required this.phoneSystemId,
    required this.phoneSystemName,
    this.contactId,
    this.additionalNumbers = const <CarPhoneNumber>[],
  });

  final String id;
  final String name;
  final String number;
  final String time;
  final String? duration;
  final CarCallDirection direction;
  final String phoneSystemId;
  final String phoneSystemName;
  final String? contactId;
  final List<CarPhoneNumber> additionalNumbers;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarRecentCall &&
            other.id == id &&
            other.name == name &&
            other.number == number &&
            other.time == time &&
            other.duration == duration &&
            other.direction == direction &&
            other.phoneSystemId == phoneSystemId &&
            other.phoneSystemName == phoneSystemName &&
            other.contactId == contactId &&
            listEquals(other.additionalNumbers, additionalNumbers));
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    number,
    time,
    duration,
    direction,
    phoneSystemId,
    phoneSystemName,
    contactId,
    Object.hashAll(additionalNumbers),
  );

  @override
  String toString() =>
      'CarRecentCall(id: $id, name: $name, number: $number, '
      'direction: $direction, time: $time)';
}

/// A voicemail message shown in the car's Voicemail tab.
@immutable
class CarVoicemail {
  const CarVoicemail({
    required this.id,
    required this.name,
    required this.number,
    required this.time,
    required this.duration,
    required this.phoneSystemId,
    required this.phoneSystemName,
    this.heard = false,
  });

  final String id;
  final String name;
  final String number;
  final String time;
  final String duration;
  final String phoneSystemId;
  final String phoneSystemName;
  final bool heard;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarVoicemail &&
            other.id == id &&
            other.name == name &&
            other.number == number &&
            other.time == time &&
            other.duration == duration &&
            other.phoneSystemId == phoneSystemId &&
            other.phoneSystemName == phoneSystemName &&
            other.heard == heard);
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    number,
    time,
    duration,
    phoneSystemId,
    phoneSystemName,
    heard,
  );

  @override
  String toString() =>
      'CarVoicemail(id: $id, name: $name, number: $number, heard: $heard)';
}

/// Full read-only snapshot of the lists shown in the car.
@immutable
class CarSnapshot {
  const CarSnapshot({
    this.favourites = const <CarFavourite>[],
    this.recentCalls = const <CarRecentCall>[],
    this.voicemails = const <CarVoicemail>[],
    this.languageCode = 'en',
    this.signedIn = true,
    this.locked = false,
  });

  final List<CarFavourite> favourites;
  final List<CarRecentCall> recentCalls;
  final List<CarVoicemail> voicemails;
  final String languageCode;
  final bool signedIn;
  final bool locked;

  CarSnapshot copyWith({
    List<CarFavourite>? favourites,
    List<CarRecentCall>? recentCalls,
    List<CarVoicemail>? voicemails,
    String? languageCode,
    bool? signedIn,
    bool? locked,
  }) {
    return CarSnapshot(
      favourites: favourites ?? this.favourites,
      recentCalls: recentCalls ?? this.recentCalls,
      voicemails: voicemails ?? this.voicemails,
      languageCode: languageCode ?? this.languageCode,
      signedIn: signedIn ?? this.signedIn,
      locked: locked ?? this.locked,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarSnapshot &&
            listEquals(other.favourites, favourites) &&
            listEquals(other.recentCalls, recentCalls) &&
            listEquals(other.voicemails, voicemails) &&
            other.languageCode == languageCode &&
            other.signedIn == signedIn &&
            other.locked == locked);
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAll(favourites),
    Object.hashAll(recentCalls),
    Object.hashAll(voicemails),
    languageCode,
    signedIn,
    locked,
  );
}

/// Intent emitted when the driver starts a call from the car or by voice.
@immutable
class CarCallRequest {
  const CarCallRequest({
    this.number,
    this.personName,
    this.contactId,
    this.phoneSystemId,
    required this.origin,
  });

  final String? number;
  final String? personName;
  final String? contactId;
  final String? phoneSystemId;
  final CarCallOrigin origin;

  bool get hasTarget =>
      (number != null && number!.trim().isNotEmpty) ||
      (personName != null && personName!.trim().isNotEmpty) ||
      (contactId != null && contactId!.trim().isNotEmpty);

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarCallRequest &&
            other.number == number &&
            other.personName == personName &&
            other.contactId == contactId &&
            other.phoneSystemId == phoneSystemId &&
            other.origin == origin);
  }

  @override
  int get hashCode =>
      Object.hash(number, personName, contactId, phoneSystemId, origin);

  @override
  String toString() =>
      'CarCallRequest(number: $number, personName: $personName, '
      'contactId: $contactId, phoneSystemId: $phoneSystemId, origin: $origin)';
}

/// Intent emitted when the driver opens a voicemail message to play it.
@immutable
class CarVoicemailRequest {
  const CarVoicemailRequest({
    required this.voicemailId,
    required this.phoneSystemId,
    required this.origin,
  });

  final String voicemailId;
  final String phoneSystemId;
  final CarCallOrigin origin;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarVoicemailRequest &&
            other.voicemailId == voicemailId &&
            other.phoneSystemId == phoneSystemId &&
            other.origin == origin);
  }

  @override
  int get hashCode => Object.hash(voicemailId, phoneSystemId, origin);

  @override
  String toString() =>
      'CarVoicemailRequest(voicemailId: $voicemailId, '
      'phoneSystemId: $phoneSystemId, origin: $origin)';
}

/// Live connection and driving restriction state reported by the host platform.
@immutable
class CarDrivingState {
  const CarDrivingState({
    required this.connected,
    required this.platform,
    required this.driving,
    this.phoneLocked = false,
    required this.maxListItems,
  });

  static const CarDrivingState disconnected = CarDrivingState(
    connected: false,
    platform: CarPlatform.none,
    driving: false,
    phoneLocked: false,
    maxListItems: 12,
  );

  final bool connected;
  final CarPlatform platform;
  final bool driving;
  final bool phoneLocked;
  final int maxListItems;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarDrivingState &&
            other.connected == connected &&
            other.platform == platform &&
            other.driving == driving &&
            other.phoneLocked == phoneLocked &&
            other.maxListItems == maxListItems);
  }

  @override
  int get hashCode =>
      Object.hash(connected, platform, driving, phoneLocked, maxListItems);
}

/// Static capabilities of the active build and platform.
@immutable
class CarCapabilities {
  const CarCapabilities({
    required this.platform,
    required this.carUiEnabled,
    required this.keypadAllowed,
    required this.voiceCallingSupported,
    required this.maxListItems,
    required this.maxTabs,
  });

  final CarPlatform platform;
  final bool carUiEnabled;
  final bool keypadAllowed;
  final bool voiceCallingSupported;
  final int maxListItems;
  final int maxTabs;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CarCapabilities &&
            other.platform == platform &&
            other.carUiEnabled == carUiEnabled &&
            other.keypadAllowed == keypadAllowed &&
            other.voiceCallingSupported == voiceCallingSupported &&
            other.maxListItems == maxListItems &&
            other.maxTabs == maxTabs);
  }

  @override
  int get hashCode => Object.hash(
    platform,
    carUiEnabled,
    keypadAllowed,
    voiceCallingSupported,
    maxListItems,
    maxTabs,
  );
}
