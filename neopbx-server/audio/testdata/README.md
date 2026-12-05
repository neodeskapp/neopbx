# Test files of package audio

`fixtures.py` made them, with the Python packages G722 1.2.8 (the spandsp
G.722 code Asterisk also carries) and lameenc 1.9.0 (LAME):

```sh
python3 -m venv /tmp/fx && /tmp/fx/bin/pip install G722==1.2.8 lameenc==1.9.0
/tmp/fx/bin/python -I fixtures.py .
```

- `g722-input.sln16`: 0.4 s of 16 kHz signed linear audio, a sweep with a
  burst of noise.
- `g722-reference.g722`: that input encoded by spandsp's G.722 encoder.
- `g722-reference-decoded.sln16`: the reference bytes decoded by spandsp.
- `tone-440.mp3`: 0.5 s of 440 Hz, mono, 22.05 kHz, 64 kbit/s.
