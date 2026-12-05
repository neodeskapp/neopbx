# ARI event samples

- `asterisk-24.0.0/`: events captured from Asterisk 24.0.0 (the image `neopbx-asterisk`) while a
  test originated Local channels into the application `neopbx`, answered, refused them as busy and
  hung them up. They are kept as Asterisk sent them.
- `events/`: one sample per event type NeoPBX reads, written in the same format for the events the
  capture did not produce (bridges, playback, recording, endpoints, DTMF, hold, device state).
