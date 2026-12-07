import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neopbx/core/platform/device_contacts.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('org.neopbx.app/contacts_test');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(channel, null);
  });

  test(
    'PlatformDeviceContacts parses permission, reads contacts and opens the contact sheet over its channel',
    () async {
      final calls = <MethodCall>[];
      var addReply = 'saved';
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
          'addContact' => addReply,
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

      expect(await contacts.addContact(name: 'Praxis Dr. Albrecht', number: '030 23125 234'), AddContactResult.saved);
      expect(calls.last.arguments, {'name': 'Praxis Dr. Albrecht', 'number': '030 23125 234'});

      addReply = 'cancelled';
      expect(
        await contacts.addContact(name: 'Praxis Dr. Albrecht', number: '030 23125 234'),
        AddContactResult.cancelled,
      );

      addReply = 'denied';
      expect(await contacts.addContact(name: 'Praxis Dr. Albrecht', number: '030 23125 234'), AddContactResult.denied);
    },
  );

  test('PlatformDeviceContacts returns safe defaults when the platform channel is absent', () async {
    const contacts = PlatformDeviceContacts(channel: channel);
    expect(await contacts.permissionStatus(), ContactsPermission.denied);
    expect(await contacts.requestPermission(), ContactsPermission.denied);
    expect(await contacts.readAll(), isEmpty);
    expect(await contacts.addContact(name: 'A', number: '201'), AddContactResult.unavailable);
  });

  test('FakeDeviceContacts opens the sheet, handles cancel and avoids duplicate contacts on repeat saves', () async {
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

    fake.nextAddResult = AddContactResult.cancelled;
    expect(await fake.addContact(name: 'Henrik Voss', number: '+493023125682'), AddContactResult.cancelled);
    expect(fake.openedSheets, [('Henrik Voss', '+493023125682')]);
    expect(fake.added, isEmpty);
    expect(fake.contacts, hasLength(1));

    fake.nextAddResult = AddContactResult.saved;
    expect(await fake.addContact(name: 'Henrik Voss', number: '+493023125682'), AddContactResult.saved);
    expect(await fake.addContact(name: 'Henrik Voss', number: '+49 30 23125 682'), AddContactResult.saved);
    expect(fake.contacts, hasLength(2));
  });

  test('Android manifest does not request WRITE_CONTACTS because Add to contacts uses the system sheet', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, isNot(contains('WRITE_CONTACTS')));
  });
}
