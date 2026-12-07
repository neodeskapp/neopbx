import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Permission state for the phone's own address book.
enum ContactsPermission {
  /// The person has not been asked yet.
  unknown,

  /// The phone allows reading and adding contacts on the device.
  granted,

  /// Denied for now; the app may ask again.
  denied,

  /// Denied in the phone's settings; only settings can turn it back on.
  permanentlyDenied,
}

/// One phone number on a contact stored on this phone.
@immutable
class DeviceContactNumber {
  const DeviceContactNumber({required this.number, this.label = ''});

  final String number;
  final String label;
}

/// A contact read from the phone's own address book. Contacts stay on the
/// device and are never uploaded to any server.
@immutable
class DeviceContact {
  const DeviceContact({required this.id, required this.name, required this.numbers});

  final String id;
  final String name;
  final List<DeviceContactNumber> numbers;
}

/// Reads and adds contacts in the phone's own address book, only with the
/// person's permission and never sending them to a server.
abstract interface class DeviceContacts {
  /// Current permission state without prompting the person.
  Future<ContactsPermission> permissionStatus();

  /// Asks the phone for contacts permission and answers the resulting state.
  Future<ContactsPermission> requestPermission();

  /// Reads all contacts with phone numbers on the device. Answers an empty
  /// list when permission is not granted.
  Future<List<DeviceContact>> readAll();

  /// Saves a contact to the phone's own address book. Answers true when saved
  /// (or handed to the phone's contact editor), false when cancelled or
  /// refused.
  Future<bool> addContact({required String name, required String number});
}

/// [DeviceContacts] over the app's platform channel `org.neopbx.app/contacts`
/// (ios/Runner/AppDelegate.swift, android/.../DeviceContacts.kt).
class PlatformDeviceContacts implements DeviceContacts {
  const PlatformDeviceContacts({MethodChannel? channel}) : _channel = channel ?? defaultChannel;

  static const defaultChannel = MethodChannel('org.neopbx.app/contacts');

  final MethodChannel _channel;

  @override
  Future<ContactsPermission> permissionStatus() async {
    try {
      final raw = await _channel.invokeMethod<String>('permissionStatus');
      return _parsePermission(raw);
    } on MissingPluginException {
      return ContactsPermission.denied;
    } on PlatformException {
      return ContactsPermission.denied;
    }
  }

  @override
  Future<ContactsPermission> requestPermission() async {
    try {
      final raw = await _channel.invokeMethod<String>('requestPermission');
      return _parsePermission(raw);
    } on MissingPluginException {
      return ContactsPermission.denied;
    } on PlatformException {
      return ContactsPermission.denied;
    }
  }

  @override
  Future<List<DeviceContact>> readAll() async {
    try {
      final raw = await _channel.invokeMethod<List<Object?>>('readAll');
      if (raw == null) return const [];
      final out = <DeviceContact>[];
      for (final item in raw) {
        if (item is! Map<Object?, Object?>) continue;
        final id = item['id']?.toString() ?? '';
        final name = (item['name']?.toString() ?? '').trim();
        final rawNumbers = item['numbers'];
        if (name.isEmpty || rawNumbers is! List<Object?>) continue;
        final numbers = <DeviceContactNumber>[];
        for (final entry in rawNumbers) {
          if (entry is Map<Object?, Object?>) {
            final num = (entry['number']?.toString() ?? '').trim();
            if (num.isNotEmpty) {
              numbers.add(DeviceContactNumber(number: num, label: entry['label']?.toString() ?? ''));
            }
          } else if (entry is String && entry.trim().isNotEmpty) {
            numbers.add(DeviceContactNumber(number: entry.trim()));
          }
        }
        if (numbers.isNotEmpty) {
          out.add(DeviceContact(id: id.isEmpty ? name : id, name: name, numbers: List.unmodifiable(numbers)));
        }
      }
      return List.unmodifiable(out);
    } on MissingPluginException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<bool> addContact({required String name, required String number}) async {
    try {
      final ok = await _channel.invokeMethod<bool>('addContact', {'name': name, 'number': number});
      return ok ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  static ContactsPermission _parsePermission(String? value) => switch (value) {
    'granted' => ContactsPermission.granted,
    'permanently_denied' => ContactsPermission.permanentlyDenied,
    'denied' => ContactsPermission.denied,
    _ => ContactsPermission.unknown,
  };
}

/// In-memory [DeviceContacts] for tests and the gallery.
class FakeDeviceContacts implements DeviceContacts {
  FakeDeviceContacts({
    this.permission = ContactsPermission.denied,
    this.grantOnRequest = true,
    List<DeviceContact> contacts = const [],
  }) : contacts = [...contacts];

  ContactsPermission permission;
  bool grantOnRequest;
  final List<DeviceContact> contacts;
  final added = <(String, String)>[];
  int readCalls = 0;

  @override
  Future<ContactsPermission> permissionStatus() async => permission;

  @override
  Future<ContactsPermission> requestPermission() async {
    if (permission == ContactsPermission.permanentlyDenied) return permission;
    permission = grantOnRequest ? ContactsPermission.granted : ContactsPermission.denied;
    return permission;
  }

  @override
  Future<List<DeviceContact>> readAll() async {
    readCalls++;
    if (permission != ContactsPermission.granted) return const [];
    return List.unmodifiable(contacts);
  }

  @override
  Future<bool> addContact({required String name, required String number}) async {
    if (permission != ContactsPermission.granted) {
      final result = await requestPermission();
      if (result != ContactsPermission.granted) return false;
    }
    added.add((name, number));
    contacts.add(
      DeviceContact(
        id: 'fake-${contacts.length + 1}',
        name: name,
        numbers: [DeviceContactNumber(number: number)],
      ),
    );
    return true;
  }
}
