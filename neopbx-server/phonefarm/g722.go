package phonefarm

// G.722 at 64 kbit/s, ported from the G.722 code in Asterisk 24.0.0's
// codecs/g722: SpanDSP, written by Steve Underwood, who placed his
// contributions in the public domain; based on a single channel 64 kbit/s
// G.722 codec, copyright (c) CMU 1993, Computer Science, Speech Group,
// Chengxiang Lu and Alex Hauptmann. Only its 8 kHz mode is here:
// the encoder takes 8 kHz samples as the low band and leaves the high band
// at rest, and the decoder returns the low band at 8 kHz. Every tone of the
// farm lies in the low band (0 to 4 kHz), so the phones keep their 8 kHz
// audio path, and a real G.722 peer with the full band filters still hears
// the tone and is heard. UPSTREAM.md in this folder names the source.

// g722Band is the adaptive predictor of one sub-band.
type g722Band struct {
	s, sp, sz int
	r, a, ap  [3]int
	p         [3]int
	d, b, bp  [7]int
	sg        [7]int
	nb, det   int
}

func saturate16(amp int) int {
	if amp > 32767 {
		return 32767
	}
	if amp < -32768 {
		return -32768
	}
	return amp
}

// block4 updates a band's predictor with a quantised difference d
// (blocks RECONS to PREDIC of G.722).
func (b *g722Band) block4(d int) {
	b.d[0] = d
	b.r[0] = saturate16(b.s + d)
	b.p[0] = saturate16(b.sz + d)
	for i := 0; i < 3; i++ {
		b.sg[i] = b.p[i] >> 15
	}
	wd1 := saturate16(b.a[1] << 2)
	wd2 := wd1
	if b.sg[0] == b.sg[1] {
		wd2 = -wd1
	}
	if wd2 > 32767 {
		wd2 = 32767
	}
	wd3 := wd2 >> 7
	if b.sg[0] == b.sg[2] {
		wd3 += 128
	} else {
		wd3 -= 128
	}
	wd3 += (b.a[2] * 32512) >> 15
	wd3 = min(max(wd3, -12288), 12288)
	b.ap[2] = wd3

	b.sg[0] = b.p[0] >> 15
	b.sg[1] = b.p[1] >> 15
	wd1 = -192
	if b.sg[0] == b.sg[1] {
		wd1 = 192
	}
	wd2 = (b.a[1] * 32640) >> 15
	b.ap[1] = saturate16(wd1 + wd2)
	wd3 = saturate16(15360 - b.ap[2])
	b.ap[1] = min(max(b.ap[1], -wd3), wd3)

	wd1 = 128
	if d == 0 {
		wd1 = 0
	}
	b.sg[0] = d >> 15
	for i := 1; i < 7; i++ {
		b.sg[i] = b.d[i] >> 15
		wd2 = -wd1
		if b.sg[i] == b.sg[0] {
			wd2 = wd1
		}
		wd3 = (b.b[i] * 32640) >> 15
		b.bp[i] = saturate16(wd2 + wd3)
	}
	for i := 6; i > 0; i-- {
		b.d[i] = b.d[i-1]
		b.b[i] = b.bp[i]
	}
	for i := 2; i > 0; i-- {
		b.r[i] = b.r[i-1]
		b.p[i] = b.p[i-1]
		b.a[i] = b.ap[i]
	}
	wd1 = saturate16(b.r[1] + b.r[1])
	wd1 = (b.a[1] * wd1) >> 15
	wd2 = saturate16(b.r[2] + b.r[2])
	wd2 = (b.a[2] * wd2) >> 15
	b.sp = saturate16(wd1 + wd2)
	b.sz = 0
	for i := 6; i > 0; i-- {
		wd1 = saturate16(b.d[i] + b.d[i])
		b.sz += (b.b[i] * wd1) >> 15
	}
	b.sz = saturate16(b.sz)
	b.s = saturate16(b.sp + b.sz)
}

var (
	g722q6   = [32]int{0, 35, 72, 110, 150, 190, 233, 276, 323, 370, 422, 473, 530, 587, 650, 714, 786, 858, 940, 1023, 1121, 1219, 1339, 1458, 1612, 1765, 1980, 2195, 2557, 2919, 0, 0}
	g722iln  = [32]int{0, 63, 62, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 0}
	g722ilp  = [32]int{0, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 0}
	g722wl   = [8]int{-60, -30, 58, 172, 334, 538, 1198, 3042}
	g722rl42 = [16]int{0, 7, 6, 5, 4, 3, 2, 1, 7, 6, 5, 4, 3, 2, 1, 0}
	g722ilb  = [32]int{2048, 2093, 2139, 2186, 2233, 2282, 2332, 2383, 2435, 2489, 2543, 2599, 2656, 2714, 2774, 2834, 2896, 2960, 3025, 3091, 3158, 3228, 3298, 3371, 3444, 3520, 3597, 3676, 3756, 3838, 3922, 4008}
	g722qm4  = [16]int{0, -20456, -12896, -8968, -6288, -4240, -2584, -1200, 20456, 12896, 8968, 6288, 4240, 2584, 1200, 0}
	g722qm6  = [64]int{
		-136, -136, -136, -136, -24808, -21904, -19008, -16704,
		-14984, -13512, -12280, -11192, -10232, -9360, -8576, -7856,
		-7192, -6576, -6000, -5456, -4944, -4464, -4008, -3576,
		-3168, -2776, -2400, -2032, -1688, -1360, -1040, -728,
		24808, 21904, 19008, 16704, 14984, 13512, 12280, 11192,
		10232, 9360, 8576, 7856, 7192, 6576, 6000, 5456,
		4944, 4464, 4008, 3576, 3168, 2776, 2400, 2032,
		1688, 1360, 1040, 728, 432, 136, -432, -136,
	}
)

// lowScale is blocks LOGSCL and SCALEL of the low band.
func (b *g722Band) lowScale(il4 int) {
	nb := (b.nb*127)>>7 + g722wl[il4]
	b.nb = min(max(nb, 0), 18432)
	wd1 := (b.nb >> 6) & 31
	wd2 := 8 - (b.nb >> 11)
	var wd3 int
	if wd2 < 0 {
		wd3 = g722ilb[wd1] << -wd2
	} else {
		wd3 = g722ilb[wd1] >> wd2
	}
	b.det = wd3 << 2
}

func newG722Band(det int) g722Band { return g722Band{det: det} }

// g722 is the codec. Each instance keeps the state of one direction: the
// media session makes one to send and one per payload type it receives.
type g722 struct {
	enc g722Band
	dec g722Band
}

func newG722() *g722 { return &g722{enc: newG722Band(32), dec: newG722Band(32)} }

func (g *g722) codec() Codec       { return G722 }
func (g *g722) payloadType() uint8 { return 9 }

// clockRate is 8000: RFC 3551 keeps G.722's RTP clock at 8000 although it
// samples at 16 kHz.
func (g *g722) clockRate() int { return 8000 }

// sampleRate is 8000: the farm uses G.722's 8 kHz mode (see above).
func (g *g722) sampleRate() int { return 8000 }

// encode codes 8 kHz samples, one byte each.
func (g *g722) encode(dst []byte, pcm []int16) []byte {
	b := &g.enc
	for _, sample := range pcm {
		xlow := int(sample) >> 1
		el := saturate16(xlow - b.s)
		wd := el
		if el < 0 {
			wd = -(el + 1)
		}
		i := 1
		for ; i < 30; i++ {
			if wd < (g722q6[i]*b.det)>>12 {
				break
			}
		}
		ilow := g722ilp[i]
		if el < 0 {
			ilow = g722iln[i]
		}
		ril := ilow >> 2
		dlow := (b.det * g722qm4[ril]) >> 15
		b.lowScale(g722rl42[ril])
		b.block4(dlow)
		// The high band stays at rest, as in SpanDSP's 8 kHz mode.
		dst = append(dst, byte(0xC0|ilow))
	}
	return dst
}

// decode returns the low band at 8 kHz, one sample per byte.
func (g *g722) decode(dst []int16, payload []byte) []int16 {
	b := &g.dec
	for _, code := range payload {
		wd1 := int(code) & 0x3F
		wd2 := (b.det * g722qm6[wd1]) >> 15
		rlow := min(max(b.s+wd2, -16384), 16383)
		wd1 >>= 2
		dlowt := (b.det * g722qm4[wd1]) >> 15
		b.lowScale(g722rl42[wd1])
		b.block4(dlowt)
		dst = append(dst, int16(rlow<<1))
	}
	return dst
}
