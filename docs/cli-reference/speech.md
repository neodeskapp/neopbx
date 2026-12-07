## speech

Transcripts, summaries and the speech engines: the local engine and an OpenAI-compatible service.

### neopbx speech check

Check that the service's address and key work.

Asks the service for its model list and sends nothing else.

```sh
neopbx speech check [flags]
```

Needs the permission server.config; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/check`.

```sh
neopbx speech check
```

### neopbx speech install

Install the local engine and a model in the background.

Fetches the engine when it is missing, then the model, each checked against its pinned checksum. neopbx speech status shows the progress.

```sh
neopbx speech install <name> [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the model, from neopbx speech models |

Needs the permission server.config; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/models/{name}/install`.

```sh
neopbx speech install base
```

### neopbx speech models

List the models of the local engine.

```sh
neopbx speech models [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/speech/models`.

```sh
neopbx speech models
```

### neopbx speech recording

Show the transcript and summary of a recording.

```sh
neopbx speech recording <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; only reads. Calls `GET /api/speech/recordings/{id}`.

```sh
neopbx speech recording 3f2a9c1e0b7d4a55
```

### neopbx speech remove-model

Delete a model of the local engine.

```sh
neopbx speech remove-model <name> [flags]
```

| Argument | What it is |
|---|---|
| `<name>` | the model, from neopbx speech models |

Needs the permission server.config; changes something, so the token needs read and write access; deletes or ends something for good, so it asks first unless --yes is given. Calls `DELETE /api/speech/models/{name}`.

```sh
neopbx speech remove-model small --yes
```

### neopbx speech search

Search the transcripts and summaries you may read.

```sh
neopbx speech search --q Q [flags]
```

| Flag | What it is |
|---|---|
| `--q Q` | the text, 2 to 200 characters (required) |
| `--source voicemail\|recording` | only one kind |
| `--limit N` | how many rows one page holds (the server has a default and a maximum) |
| `--offset N` | how many rows to skip |
| `--all` | read every page from --offset on and show all rows |

Needs a signed-in account; only reads. Calls `GET /api/speech/search`.

```sh
neopbx speech search --q invoice
neopbx speech search --q Rückruf --source voicemail
```

### neopbx speech set

Change the speech settings; settings you leave out stay as they are.

local and service take JSON objects whose members you leave out stay as they are. Setting a role to openai sends audio or text to that service.

```sh
neopbx speech set [flags]
```

| Flag | What it is |
|---|---|
| `--transcription off\|local\|openai` | the engine of transcripts |
| `--transcribe-voicemail` | transcripts of voicemail messages |
| `--transcribe-recordings` | transcripts of call recordings |
| `--language LANGUAGE` | empty for the box's or the server's language, auto to detect, or a code such as de |
| `--text-generation off\|openai` | the engine of summaries |
| `--summarize-voicemail` | summaries of voicemail messages |
| `--summarize-recordings` | summaries of recordings |
| `--summary-departments A,B` | department ids that get summaries |
| `--summary-prompt SUMMARY_PROMPT` | instructions for a summary; empty for the built-in ones |
| `--text-to-speech off\|openai` | the engine that speaks texts |
| `--local JSON` | the local engine: model, threads, nice, max_jobs, time_budget_seconds, max_audio_seconds |
| `--service JSON` | the service: base_url, speech_to_text_model, text_model, text_to_speech_model, voice, allow_private, timeout_seconds, max_upload_bytes, retries |
| `--api-key-stdin` | read the api key from standard input (its first line), so it stays out of the command line |
| `--api-key-fd N` | read the api key from the open file descriptor N, 3 or higher (its first line) |
| `--api-key API_KEY` | the service's key; empty removes it |

Needs the permission server.config; changes something, so the token needs read and write access. Calls `PATCH /api/speech/settings`.

```sh
neopbx speech set --transcribe-recordings true --local '{"model":"small"}'
neopbx speech set --service '{"base_url":"https://api.openai.com/v1","speech_to_text_model":"whisper-1"}' --api-key-stdin --transcription openai
```

### neopbx speech settings

Show the speech settings.

```sh
neopbx speech settings [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/speech/settings`.

```sh
neopbx speech settings
```

### neopbx speech speak

Speak a text with the text-to-speech engine and save it as a WAV file.

Write it to a file with -o.

```sh
neopbx speech speak [flags]
```

| Flag | What it is |
|---|---|
| `--text TEXT` | 1 to 1000 characters |
| `--language LANGUAGE` | a language code such as de |

Needs the permission server.config; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/speak`.

```sh
neopbx speech speak --text "Guten Tag" --language de -o hello.wav
```

### neopbx speech status

Show whether each engine can run, what is installed and the queue.

```sh
neopbx speech status [flags]
```

Needs the permission server.config; only reads. Calls `GET /api/speech/status`.

```sh
neopbx speech status
```

### neopbx speech summarize-recording

Summarise a recording that has a transcript.

```sh
neopbx speech summarize-recording <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/recordings/{id}/summarize`.

```sh
neopbx speech summarize-recording 3f2a9c1e0b7d4a55
```

### neopbx speech summarize-voicemail

Summarise a voicemail message that has a transcript.

```sh
neopbx speech summarize-voicemail <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/voicemail/{id}/summarize`.

```sh
neopbx speech summarize-voicemail 41
```

### neopbx speech transcribe-recording

Make the transcript of a recording.

```sh
neopbx speech transcribe-recording <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the recording's id, from neopbx recordings list |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/recordings/{id}/transcribe`.

```sh
neopbx speech transcribe-recording 3f2a9c1e0b7d4a55
```

### neopbx speech transcribe-voicemail

Make the transcript of a voicemail message again.

```sh
neopbx speech transcribe-voicemail <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; changes something, so the token needs read and write access; runs something on the server or a phone. Calls `POST /api/speech/voicemail/{id}/transcribe`.

```sh
neopbx speech transcribe-voicemail 41
```

### neopbx speech voicemail

Show the transcript and summary of a voicemail message.

```sh
neopbx speech voicemail <id> [flags]
```

| Argument | What it is |
|---|---|
| `<id>` | the message's id, from neopbx voicemail messages |

Needs a signed-in account; only reads. Calls `GET /api/speech/voicemail/{id}`.

```sh
neopbx speech voicemail 41
```
