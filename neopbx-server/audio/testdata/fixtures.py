# Makes the G.722 reference vectors and a short MP3 for the audio tests.
import sys, math, array, os
import G722, lameenc
out = sys.argv[1]
# 0.4 s at 16 kHz: a sweep from 100 Hz to 7 kHz plus a burst of noise from
# a fixed linear congruential generator, so every quantiser step is used
n = 6400
pcm = array.array('h')
seed = 12345
for i in range(n):
    t = i / 16000
    f = 100 + (7000 - 100) * i / n
    v = 0.6 * math.sin(2 * math.pi * (100 * t + (6900 / 0.4) * t * t / 2))
    seed = (seed * 1103515245 + 12345) & 0x7fffffff
    if 3000 <= i < 3800:
        v += 0.3 * ((seed / 0x7fffffff) * 2 - 1)
    pcm.append(max(-32768, min(32767, int(round(v * 32767)))))
open(os.path.join(out, 'g722-input.sln16'), 'wb').write(pcm.tobytes())
enc = G722.G722(16000, 64000)
data = enc.encode(pcm)
open(os.path.join(out, 'g722-reference.g722'), 'wb').write(bytes(data))
dec = G722.G722(16000, 64000)
back = dec.decode(bytes(data))
open(os.path.join(out, 'g722-reference-decoded.sln16'), 'wb').write(array.array('h', back).tobytes())
# MP3: 0.5 s of 440 Hz at 22.05 kHz, mono, 64 kbit/s
e = lameenc.Encoder()
e.set_bit_rate(64); e.set_in_sample_rate(22050); e.set_channels(1); e.set_quality(2)
tone = array.array('h', [int(0.5 * 32767 * math.sin(2 * math.pi * 440 * i / 22050)) for i in range(11025)])
mp3 = e.encode(tone.tobytes()) + e.flush()
open(os.path.join(out, 'tone-440.mp3'), 'wb').write(mp3)
print(len(data), len(back), len(mp3))
