# Upstream code in the phone farm

The phone farm is NeoPBX's own code, except `g722.go`.

## g722.go

- Source: Asterisk 24.0.0, `codecs/g722/g722_encode.c`, `g722_decode.c` and `g722.h`
  (https://github.com/asterisk/asterisk/tree/24.0.0/codecs/g722).
- Origin and licence: SpanDSP by Steve Underwood, who placed his contributions in the public
  domain, based on the 64 kbit/s G.722 codec of Chengxiang Lu and Alex Hauptmann (CMU Speech
  Group, 1993). The notices are kept in the file header.
- What changed: ported to Go; only the 64 kbit/s rate and the 8 kHz mode
  (`G722_SAMPLE_RATE_8000`) are kept, without the QMF band filters, packing and the ITU test
  mode. `testdata/g722_reference.txt` holds vectors made with the C code, and
  `TestG722MatchesTheReference` checks the port against them byte for byte.
