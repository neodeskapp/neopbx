INSERT INTO role_permissions (role, permission, granted) VALUES
    ('system_admin', 'lookup.search', 1),
    ('manager', 'lookup.search', 1),
    ('group_admin', 'lookup.search', 1),
    ('receptionist', 'lookup.search', 1)
ON CONFLICT (role, permission) DO NOTHING;
