"""Renders prompt texts to WAV files with Piper, for cmd/soundpack.

Run by the Go tool, one process per worker:

    python3 -I render.py --model M.onnx --config M.onnx.json --jobs jobs.json \
        --out DIR --worker 0 --workers 4 --seed 1 --length-scale 1.05 \
        --noise-scale 0.5 --noise-w 0.333 --sentence-silence 0.3

jobs.json is a list of {"id": ..., "text": ...}. A worker renders the jobs
whose position modulo --workers is its number, each to DIR/<id>.wav as 32-bit
float mono at the voice's rate, without normalising: the Go tool sets the
level. Each job gets a new ONNX session seeded with --seed and one thread,
so a job's sound depends only on its text, not on the jobs before it. The
model is optimised once into a temporary file first, so a new session is
cheap.
"""

import argparse
import json
import os
import struct
import sys
import tempfile

import numpy as np
import onnxruntime as ort
from piper import PiperVoice, SynthesisConfig


def wav_float32(path, rate, samples):
    data = samples.astype("<f4").tobytes()
    with open(path + ".tmp", "wb") as f:
        f.write(b"RIFF" + struct.pack("<I", 36 + len(data)) + b"WAVE")
        f.write(b"fmt " + struct.pack("<IHHIIHH", 16, 3, 1, rate, rate * 4, 4, 32))
        f.write(b"data" + struct.pack("<I", len(data)) + data)
    os.replace(path + ".tmp", path)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--model", required=True)
    ap.add_argument("--config", required=True)
    ap.add_argument("--jobs", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--worker", type=int, default=0)
    ap.add_argument("--workers", type=int, default=1)
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--length-scale", type=float, required=True)
    ap.add_argument("--noise-scale", type=float, required=True)
    ap.add_argument("--noise-w", type=float, required=True)
    ap.add_argument("--sentence-silence", type=float, default=0.3)
    a = ap.parse_args()

    with open(a.jobs, encoding="utf-8") as f:
        jobs = json.load(f)
    voice = PiperVoice.load(a.model, config_path=a.config)
    rate = voice.config.sample_rate

    with tempfile.TemporaryDirectory() as tmp:
        optimised = os.path.join(tmp, "model.onnx")
        so = ort.SessionOptions()
        so.intra_op_num_threads = 1
        so.inter_op_num_threads = 1
        so.graph_optimization_level = ort.GraphOptimizationLevel.ORT_ENABLE_EXTENDED
        so.optimized_model_filepath = optimised
        ort.InferenceSession(a.model, sess_options=so, providers=["CPUExecutionProvider"])
        with open(optimised, "rb") as f:
            model = f.read()

    syn = SynthesisConfig(
        length_scale=a.length_scale,
        noise_scale=a.noise_scale,
        noise_w_scale=a.noise_w,
        normalize_audio=False,
    )
    gap = np.zeros(int(rate * a.sentence_silence), dtype=np.float32)
    for i, job in enumerate(jobs):
        if i % a.workers != a.worker:
            continue
        ort.set_seed(a.seed)
        so = ort.SessionOptions()
        so.intra_op_num_threads = 1
        so.inter_op_num_threads = 1
        so.graph_optimization_level = ort.GraphOptimizationLevel.ORT_DISABLE_ALL
        voice.session = ort.InferenceSession(model, sess_options=so, providers=["CPUExecutionProvider"])
        parts = []
        for chunk in voice.synthesize(job["text"], syn):
            if parts:
                parts.append(gap)
            parts.append(chunk.audio_float_array.astype(np.float32))
        if not parts:
            print(f"render.py: {job['id']}: no audio", file=sys.stderr)
            sys.exit(1)
        wav_float32(os.path.join(a.out, job["id"] + ".wav"), rate, np.concatenate(parts))
        print(job["id"], flush=True)


if __name__ == "__main__":
    main()
