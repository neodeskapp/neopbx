## my-calls

Your live calls on all your devices, and moving one to another device of yours.

### neopbx my-calls answer

Answer one of your ringing calls on a device of yours that answers by itself.

The engine rings only that device, with a mark the phone app answers by itself, and cancels the other ringing legs once it connects.

```sh
neopbx my-calls answer <id> --device DEVICE [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx my-calls list |

| Flag | What it is |
|---|---|
| `--device DEVICE` | the device that answers the call (required) |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/me/calls/{id}/answer`.

```sh
neopbx my-calls answer 8b77f6ec61610162 --device 14
```

### neopbx my-calls list

List your live calls with the device each is on.

```sh
neopbx my-calls list [flags]
```

| Flag | What it is |
|---|---|
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/me/calls`.

```sh
neopbx my-calls list
```

### neopbx my-calls move

Move one of your calls to another device of yours, or to your mobile.

The device rings; once it answers the call goes on there and leaves the device it was on. Give --device or --to mobile.

```sh
neopbx my-calls move <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx my-calls list |

| Flag | What it is |
|---|---|
| `--device DEVICE` | the device the call goes to, from neopbx my-devices list |
| `--to mobile` | mobile sends it to the mobile number of your forwarding settings |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/me/calls/{id}/move`.

```sh
neopbx my-calls move 8b77f6ec61610162 --device 14
neopbx my-calls move 8b77f6ec61610162 --to mobile
```

### neopbx my-calls reply

Reply to a ringing call with a short message and decline it.

Sends a direct chat message to an internal caller or an SMS to an outside caller, then declines the ringing call.

```sh
neopbx my-calls reply <id> --body BODY [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx my-calls list |

| Flag | What it is |
|---|---|
| `--body BODY` | the short reply message (1 to 500 characters) (required) |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/me/calls/{id}/reply`.

```sh
neopbx my-calls reply 8b77f6ec61610162 --body "I will call you back in a few minutes."
```

### neopbx my-calls take

Take one of your calls on a device of yours that answers by itself.

The engine rings only that device, with a mark the web caller and the apps answer by themselves.

```sh
neopbx my-calls take <id> --device DEVICE [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx my-calls list |

| Flag | What it is |
|---|---|
| `--device DEVICE` | the device that takes the call (required) |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/me/calls/{id}/take`.

```sh
neopbx my-calls take 8b77f6ec61610162 --device 14
```

### neopbx my-calls voicemail

Send a call ringing on your extension straight to your voicemail box.

Stops the call ringing on your devices and sends the caller straight to your enabled voicemail box.

```sh
neopbx my-calls voicemail <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the call's id, from neopbx my-calls list |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/me/calls/{id}/voicemail`.

```sh
neopbx my-calls voicemail 8b77f6ec61610162
```
