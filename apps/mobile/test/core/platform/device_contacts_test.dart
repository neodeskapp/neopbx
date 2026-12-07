import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/platform/device_contacts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('org.neopbx.app/contacts_test');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test('PlatformDeviceContacts parses permission, reads contacts and adds one over its channel', () async {
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'permissionStatus' => 'unknown',
        'requestPermission' => 'granted',
        'readAll' => [
          {
            'id': 'c1',
            'name': 'Nordlicht Bäckerei',
            'numbers': [
              {'number': '+49 30 23125 417', 'label': 'Work'},
            ],
          },
          {'id': 'c2', 'name': '', 'numbers': <Object?>[]},
        ],
        'addContact' => true,
        _ => null,
      };
    });

    const contacts = PlatformDeviceContacts(channel: channel);
    expect(await contacts.permissionStatus(), ContactsPermission.unknown);
    expect(await contacts.requestPermission(), ContactsPermission.granted);
    final list = await contacts.readAll();
    expect(list, hasLength(1));
    expect(list.single.name, 'Nordlicht Bäckerei');
    expect(list.single.numbers.single.number, '+49 30 23125 417');
    expect(await contacts.addContact(name: 'Praxis Dr. Albrecht', number: '030 23125 234'), isTrue);
    expect(calls.last.arguments, {'name': 'Praxis Dr. Albrecht', 'number': '030 23125 234'});
  });

  test('PlatformDeviceContacts returns safe defaults when the platform channel is absent', () async {
    const contacts = PlatformDeviceContacts(channel: channel);
    expect(await contacts.permissionStatus(), ContactsPermission.denied);
    expect(await contacts.requestPermission(), ContactsPermission.denied);
    expect(await contacts.readAll(), isEmpty);
    expect(await contacts.addContact(name: 'A', number: '201'), isFalse);
  });

  test('FakeDeviceContacts returns nothing without permission and saves once granted', () async {
    final fake = FakeDeviceContacts(
      contacts: const [
        DeviceContact(
          id: '1',
          name: 'Greta Hansen',
          numbers: [DeviceContactNumber(number: '+493023125417')],
        ),
      ],
    );
    expect(await fake.readAll(), isEmpty);
    expect(await fake.requestPermission(), ContactsPermission.granted);
    expect((await fake.readAll()).single.name, 'Greta Hansen');
    expect(await fake.addContact(name: 'Henrik Voss', number: '+493023125682'), isTrue);
    expect(fake.added, [('Henrik Voss', '+493023125682')]);
  });
}
