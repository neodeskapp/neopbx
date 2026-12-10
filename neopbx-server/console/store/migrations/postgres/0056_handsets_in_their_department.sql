-- A DECT handset shares its base's department (#1118). Since this
-- migration an extension that moves takes its handsets off the bases of
-- the department it left; this drops the rows a move left behind before,
-- which gave the handset no line and kept its device from other phones.
DELETE FROM phone_handsets WHERE
    (SELECT x.department_id FROM devices d JOIN extensions x ON x.id = d.extension_id WHERE d.id = phone_handsets.device_id)
    <> (SELECT x.department_id FROM phones p JOIN devices d ON d.id = p.device_id JOIN extensions x ON x.id = d.extension_id
        WHERE p.id = phone_handsets.phone_id);
