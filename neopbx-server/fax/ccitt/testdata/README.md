# Test vectors

`bw-gopher.ccitt_group3`, `bw-gopher.ccitt_group4` and `bw-gopher.png` are copied unchanged from
`golang.org/x/image/ccitt/testdata` (v0.48.0), Copyright 2019 The Go Authors, BSD-3-Clause (the
licence is in THIRD_PARTY_NOTICES.md under golang.org/x/image). They are a 153 by 55 pixel image
coded by another encoder than ours, so the decoder's tests do not only check it against our own
encoder.
