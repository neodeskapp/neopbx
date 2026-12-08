# People

This page describes Admin > People in the console: the list of people, one person's page and
Add a person. The model behind accounts is in [accounts.md](accounts.md), the one behind
extensions and devices in [extensions.md](extensions.md).

## The API

| Route | Needs | What it answers |
|---|---|---|
| `GET /api/people?q=&department_id=&status=&reach=&limit=&offset=` | account.view | The accounts of the departments account.view reaches, each with its extension, devices, direct numbers, status, voicemail box and reach; `counts` per reach before the reach filter; `engine` says whether registrations are known |
| `GET /api/people/{id}` | account.view | One person as the list shows them; 404 for an account the caller may not see |

The answer joins what the separate routes answer, and each part follows the permission of the
route it comes from, so the People page shows nobody more than the old pages did:

| Part | Shown when the caller has | Same as |
|---|---|---|
| `user` | account.view in one of the person's departments | `GET /api/users/{id}` |
| `extension` | extension.view in the extension's department | `GET /api/extensions?account_id=` |
| `devices` with `state` | device.view there | `GET /api/devices`, `GET /api/devices/registrations` |
| `direct_numbers` | number.view there | `GET /api/dids` |
| `presence` | the extension in the caller's presence directory | `GET /api/presence` |
| `voicemail_box_id` | voicemail.view there | `GET /api/voicemail/boxes` |

A hidden part is `null` (`""` for the box). The reach is:

| Reach | When |
|---|---|
| `reachable` | at least one device of the extension that is on is registered |
| `unreachable` | the extension has devices that are on and none is registered |
| `no_device` | the extension has no device that is on |
| `no_extension` | the caller sees no extension of the person |
| `extension_off` | the extension is switched off |
| `disabled` | the account is disabled |
| `unknown` | the caller may not see the devices, or the server has no connection to the phone engine |

Search matches the name, the username, the mail address, the extension's number and the digits
of a direct number. The command line has `neopbx users reach` and `neopbx users reach-show`.

## Tests

```sh
cd neopbx-server
go test ./console -run TestPeople
```

`TestPeopleShowsADepartmentAdminOnlyTheirDepartment`, `TestPeopleLeavesOutWhatTheCallersPanelAccessHides`
and `TestPeopleKeepsEachCompanyToItself` fail when one of the checks above is removed;
`TestPeopleSaysWhoCanBeReachedFromTheEndpointEvents` follows the reach through the fake
Asterisk's endpoint events.
