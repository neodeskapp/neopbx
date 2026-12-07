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

/// Outcome of opening the phone's own add-contact sheet.
enum AddContactResult {
  /// The person saved the contact in the system contact sheet.
  saved,

  /// The person closed or cancelled the contact sheet without saving.
  cancelled,

  /// The phone denied contacts permission needed by the sheet (iOS).
  denied,

  /// No contacts app or presenter was available on this phone.
  unavailable,
}

/// Reads contacts in the phone's own address book (with the person's
/// permission, never uploaded) and opens the phone's own add-contact sheet.
abstract interface class DeviceContacts {
  /// Current permission state without prompting the person.
  Future<ContactsPermission> permissionStatus();

  /// Asks the phone for contacts permission and answers the resulting state.
  Future<ContactsPermission> requestPermission();

  /// Reads all contacts with phone numbers on the device. Answers an empty
  /// list when permission is not granted.
  Future<List<DeviceContact>> readAll();

  /// Opens the phone's own add-contact sheet pre-filled with [name] and
  /// [number] instead of writing directly to the address book.
  Future<AddContactResult> addContact({required String name, required String number});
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
  Future<AddContactResult> addContact({required String name, required String number}) async {
    try {
      final raw = await _channel.invokeMethod<Object?>('addContact', {'name': name, 'number': number});
      return _parseAddResult(raw);
    } on MissingPluginException {
      return AddContactResult.unavailable;
    } on PlatformException {
      return AddContactResult.unavailable;
    }
  }

  static AddContactResult _parseAddResult(Object? value) => switch (value) {
    'saved' || true => AddContactResult.saved,
    'denied' => AddContactResult.denied,
    'unavailable' => AddContactResult.unavailable,
    _ => AddContactResult.cancelled,
  };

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
    this.nextAddResult,
    List<DeviceContact> contacts = const [],
  }) : contacts = [...contacts];

  ContactsPermission permission;
  bool grantOnRequest;

  /// Explicit outcome for [addContact]. When null, simulates opening the
  /// contact sheet: returns [AddContactResult.denied] if permission is not
  /// granted and [grantOnRequest] is false, otherwise [AddContactResult.saved].
  AddContactResult? nextAddResult;

  final List<DeviceContact> contacts;
  final openedSheets = <(String, String)>[];
  final added = <(String, String)>[];
  int readCalls = 0;
  int requestPermissionCalls = 0;

  @override
  Future<ContactsPermission> permissionStatus() async => permission;

  @override
  Future<ContactsPermission> requestPermission() async {
    requestPermissionCalls++;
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
  Future<AddContactResult> addContact({required String name, required String number}) async {
    openedSheets.add((name, number));
    final outcome = nextAddResult ?? _defaultAddOutcome();
    if (outcome != AddContactResult.saved) {
      return outcome;
    }
    added.add((name, number));
    final normalized = _digitsOnly(number);
    final exists = contacts.any((c) => c.numbers.any((n) => _digitsOnly(n.number) == normalized));
    if (!exists) {
      contacts.add(
        DeviceContact(
          id: 'fake-${contacts.length + 1}',
          name: name,
          numbers: [DeviceContactNumber(number: number)],
        ),
      );
    }
    return AddContactResult.saved;
  }

  AddContactResult _defaultAddOutcome() {
    if (permission == ContactsPermission.granted) return AddContactResult.saved;
    if (permission == ContactsPermission.permanentlyDenied || !grantOnRequest) {
      return AddContactResult.denied;
    }
    permission = ContactsPermission.granted;
    return AddContactResult.saved;
  }

  static String _digitsOnly(String value) => value.replaceAll(RegExp(r'[^0-9+]'), '');
}
