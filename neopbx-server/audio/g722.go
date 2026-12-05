package audio

// G.722 at 64 kbit/s: sub-band ADPCM of 16 kHz audio, one byte per pair of
// samples, so the byte rate is 8000 per second.
//
// The code follows the public domain implementation Steve Underwood wrote
// for spandsp, which Asterisk carries as main/g722 and which is based on the
// CMU single channel 64 kbit/s codec (Copyright (c) CMU 1993, Computer
// Science, Speech Group, Chengxiang Lu and Alex Hauptmann; free use with the
// notice kept). Only the 64 kbit/s mode without packing is here: it is what
// SIP's G722 payload and Asterisk's .g722 files carry.

var (
	g722q6  = [32]int32{0, 35, 72, 110, 150, 190, 233, 276, 323, 370, 422, 473, 530, 587, 650, 714, 786, 858, 940, 1023, 1121, 1219, 1339, 1458, 1612, 1765, 1980, 2195, 2557, 2919, 0, 0}
	g722iln = [32]int32{0, 63, 62, 31, 30, 29, 28, 27, 26, 25, 24, 23, 22, 21, 20, 19, 18, 17, 16, 15, 14, 13, 12, 11, 10, 9, 8, 7, 6, 5, 4, 0}
	g722ilp = [32]int32{0, 61, 60, 59, 58, 57, 56, 55, 54, 53, 52, 51, 50, 49, 48, 47, 46, 45, 44, 43, 42, 41, 40, 39, 38, 37, 36, 35, 34, 33, 32, 0}
	g722wl  = [8]int32{-60, -30, 58, 172, 334, 538, 1198, 3042}
	g722rl  = [16]int32{0, 7, 6, 5, 4, 3, 2, 1, 7, 6, 5, 4, 3, 2, 1, 0}
	g722ilb = [32]int32{2048, 2093, 2139, 2186, 2233, 2282, 2332, 2383, 2435, 2489, 2543, 2599, 2656, 2714, 2774, 2834, 2896, 2960, 3025, 3091, 3158, 3228, 3298, 3371, 3444, 3520, 3597, 3676, 3756, 3838, 3922, 4008}
	g722qm4 = [16]int32{0, -20456, -12896, -8968, -6288, -4240, -2584, -1200, 20456, 12896, 8968, 6288, 4240, 2584, 1200, 0}
	g722qm2 = [4]int32{-7408, -1616, 7408, 1616}
	g722qm6 = [64]int32{
		-136, -136, -136, -136, -24808, -21904, -19008, -16704, -14984, -13512, -12280, -11192, -10232, -9360, -8576, -7856,
		-7192, -6576, -6000, -5456, -4944, -4464, -4008, -3576, -3168, -2776, -2400, -2032, -1688, -1360, -1040, -728,
		24808, 21904, 19008, 16704, 14984, 13512, 12280, 11192, 10232, 9360, 8576, 7856, 7192, 6576, 6000, 5456,
		4944, 4464, 4008, 3576, 3168, 2776, 2400, 2032, 1688, 1360, 1040, 728, 432, 136, -432, -136,
	}
	g722qmf = [12]int32{3, -11, 12, 32, -210, 951, 3876, -805, 362, -156, 53, -11}
	g722ihn = [3]int32{0, 1, 0}
	g722ihp = [3]int32{0, 3, 2}
	g722wh  = [3]int32{0, -214, 798}
	g722rh2 = [4]int32{2, 1, 2, 1}
)

func sat16(v int32) int32 {
	if v > 32767 {
		return 32767
	}
	if v < -32768 {
		return -32768
	}
	return v
}

// g722Band is the state of one sub-band's predictor.
type g722Band struct {
	s, sp, sz int32
	r, a, ap  [3]int32
	p         [3]int32
	d, b, bp  [7]int32
	sg        [7]int32
	nb, det   int32
}

func (b *g722Band) block4(d int32) {
	// RECONS and PARREC
	b.d[0] = d
	b.r[0] = sat16(b.s + d)
	b.p[0] = sat16(b.sz + d)

	// UPPOL2
	for i := range 3 {
		b.sg[i] = b.p[i] >> 15
	}
	wd1 := sat16(b.a[1] << 2)
	wd2 := wd1
	if b.sg[0] == b.sg[1] {
		wd2 = -wd1
	}
	if wd2 > 32767 {
		wd2 = 32767
	}
	wd3 := int32(-128)
	if b.sg[0] == b.sg[2] {
		wd3 = 128
	}
	wd3 += wd2 >> 7
	wd3 += (b.a[2] * 32512) >> 15
	if wd3 > 12288 {
		wd3 = 12288
	} else if wd3 < -12288 {
		wd3 = -12288
	}
	b.ap[2] = wd3

	// UPPOL1
	b.sg[0] = b.p[0] >> 15
	b.sg[1] = b.p[1] >> 15
	wd1 = -192
	if b.sg[0] == b.sg[1] {
		wd1 = 192
	}
	wd2 = (b.a[1] * 32640) >> 15
	b.ap[1] = sat16(wd1 + wd2)
	wd3 = sat16(15360 - b.ap[2])
	if b.ap[1] > wd3 {
		b.ap[1] = wd3
	} else if b.ap[1] < -wd3 {
		b.ap[1] = -wd3
	}

	// UPZERO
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
		b.bp[i] = sat16(wd2 + wd3)
	}

	// DELAYA
	for i := 6; i > 0; i-- {
		b.d[i] = b.d[i-1]
		b.b[i] = b.bp[i]
	}
	for i := 2; i > 0; i-- {
		b.r[i] = b.r[i-1]
		b.p[i] = b.p[i-1]
		b.a[i] = b.ap[i]
	}

	// FILTEP
	wd1 = sat16(b.r[1] + b.r[1])
	wd1 = (b.a[1] * wd1) >> 15
	wd2 = sat16(b.r[2] + b.r[2])
	wd2 = (b.a[2] * wd2) >> 15
	b.sp = sat16(wd1 + wd2)

	// FILTEZ
	b.sz = 0
	for i := 6; i > 0; i-- {
		wd1 = sat16(b.d[i] + b.d[i])
		b.sz += (b.b[i] * wd1) >> 15
	}
	b.sz = sat16(b.sz)

	// PREDIC
	b.s = sat16(b.sp + b.sz)
}

// scale computes a band's step size from its log scale factor.
func g722scale(nb, shift int32) int32 {
	wd1 := (nb >> 6) & 31
	wd2 := shift - (nb >> 11)
	var wd3 int32
	if wd2 < 0 {
		wd3 = g722ilb[wd1] << -wd2
	} else {
		wd3 = g722ilb[wd1] >> wd2
	}
	return wd3 << 2
}

// G722Encoder encodes 16 kHz signed linear audio to G.722. It keeps its
// state between calls, so a stream can be fed in pieces of an even length.
type G722Encoder struct {
	band [2]g722Band
	x    [24]int32
}

// NewG722Encoder returns an encoder in its start state.
func NewG722Encoder() *G722Encoder {
	e := &G722Encoder{}
	e.band[0].det = 32
	e.band[1].det = 8
	return e
}

// Encode appends the G.722 bytes of pcm to dst: one byte for two samples.
// An odd last sample is dropped.
func (e *G722Encoder) Encode(dst []byte, pcm []int16) []byte {
	for j := 0; j+1 < len(pcm); j += 2 {
		copy(e.x[:22], e.x[2:])
		e.x[22] = int32(pcm[j])
		e.x[23] = int32(pcm[j+1])
		var sumeven, sumodd int32
		for i := range 12 {
			sumodd += e.x[2*i] * g722qmf[i]
			sumeven += e.x[2*i+1] * g722qmf[11-i]
		}
		xlow := (sumeven + sumodd) >> 14
		xhigh := (sumeven - sumodd) >> 14

		// Low band: SUBTRA, QUANTL
		lo := &e.band[0]
		el := sat16(xlow - lo.s)
		wd := el
		if el < 0 {
			wd = -(el + 1)
		}
		i := int32(1)
		for ; i < 30; i++ {
			if wd < (g722q6[i]*lo.det)>>12 {
				break
			}
		}
		ilow := g722ilp[i]
		if el < 0 {
			ilow = g722iln[i]
		}
		// INVQAL, LOGSCL, SCALEL
		ril := ilow >> 2
		dlow := (lo.det * g722qm4[ril]) >> 15
		nb := (lo.nb*127)>>7 + g722wl[g722rl[ril]]
		lo.nb = min(max(nb, 0), 18432)
		lo.det = g722scale(lo.nb, 8)
		lo.block4(dlow)

		// High band: SUBTRA, QUANTH
		hi := &e.band[1]
		eh := sat16(xhigh - hi.s)
		wd = eh
		if eh < 0 {
			wd = -(eh + 1)
		}
		mih := int32(1)
		if wd >= (564*hi.det)>>12 {
			mih = 2
		}
		ihigh := g722ihp[mih]
		if eh < 0 {
			ihigh = g722ihn[mih]
		}
		// INVQAH, LOGSCH, SCALEH
		dhigh := (hi.det * g722qm2[ihigh]) >> 15
		nb = (hi.nb*127)>>7 + g722wh[g722rh2[ihigh]]
		hi.nb = min(max(nb, 0), 22528)
		hi.det = g722scale(hi.nb, 10)
		hi.block4(dhigh)

		dst = append(dst, byte(ihigh<<6|ilow))
	}
	return dst
}

// G722Decoder decodes G.722 to 16 kHz signed linear audio.
type G722Decoder struct {
	band [2]g722Band
	x    [24]int32
}

// NewG722Decoder returns a decoder in its start state.
func NewG722Decoder() *G722Decoder {
	d := &G722Decoder{}
	d.band[0].det = 32
	d.band[1].det = 8
	return d
}

// Decode appends the samples of the G.722 bytes in data to dst: two
// samples per byte.
func (d *G722Decoder) Decode(dst []int16, data []byte) []int16 {
	for _, code := range data {
		c := int32(code)
		ilow := c & 0x3F
		ihigh := (c >> 6) & 0x03

		lo := &d.band[0]
		// INVQBL, RECONS, LIMIT
		rlow := lo.s + (lo.det*g722qm6[ilow])>>15
		rlow = min(max(rlow, -16384), 16383)
		// INVQAL, LOGSCL, SCALEL
		ril := ilow >> 2
		dlow := (lo.det * g722qm4[ril]) >> 15
		nb := (lo.nb*127)>>7 + g722wl[g722rl[ril]]
		lo.nb = min(max(nb, 0), 18432)
		lo.det = g722scale(lo.nb, 8)
		lo.block4(dlow)

		hi := &d.band[1]
		// INVQAH, RECONS, LIMIT
		dhigh := (hi.det * g722qm2[ihigh]) >> 15
		rhigh := min(max(dhigh+hi.s, -16384), 16383)
		// LOGSCH, SCALEH
		nb = (hi.nb*127)>>7 + g722wh[g722rh2[ihigh]]
		hi.nb = min(max(nb, 0), 22528)
		hi.det = g722scale(hi.nb, 10)
		hi.block4(dhigh)

		// The receive QMF
		copy(d.x[:22], d.x[2:])
		d.x[22] = rlow + rhigh
		d.x[23] = rlow - rhigh
		var xout1, xout2 int32
		for i := range 12 {
			xout2 += d.x[2*i] * g722qmf[i]
			xout1 += d.x[2*i+1] * g722qmf[11-i]
		}
		dst = append(dst, int16(sat16(xout1>>11)), int16(sat16(xout2>>11)))
	}
	return dst
}
