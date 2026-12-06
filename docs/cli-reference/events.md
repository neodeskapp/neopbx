## events

The catalogue of events that webhooks and the API's events socket send.

### neopbx events types

List the event types with a description and an example of their data.

```sh
neopbx events types [flags]
```

Needs a signed-in account; only reads. Calls `GET /api/event-types`.

```sh
neopbx events types
neopbx events types --value type
```
