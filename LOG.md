# LLM Inference Benchmark Notes

A collection of benchmarks, launch configurations, and performance measurements for running modern MoE and dense language models on consumer hardware using **llama.cpp**, **TurboQuant**, **Atomic**, and **BeeLlama**.

---

# Table of Contents

- [Hardware](#hardware)
- [Software Stack](#software-stack)
- [Quick Start](#quick-start)
- [API Test](#api-test)
- [Pi Coding Agent Extensions](#pi-coding-agent-extensions)
- [Research & References](#research--references)
- [Benchmark Results](#benchmark-results)

---

# Hardware

| Component | Specification |
|-----------|---------------|
| Laptop | MSI GL63 |
| CPU | Intel Core i7 (6 physical cores) |
| RAM | 24 GB DDR4 *(planned upgrade to 32 GB)* |
| GPU | NVIDIA GeForce GTX 1660 Ti (6 GB VRAM) |
| Operating System | Ubuntu Server (dedicated single-user machine) |

---

# Software Stack

| Component | Description |
|-----------|-------------|
| Inference Engine | `llama.cpp` |
| TurboQuant | `llama-cpp-turboquant` |
| Atomic | `llama-cpp-atomic` |
| BeeLlama | `beellama.cpp` |
| Coding Agent | Pi (`@mariozechner/pi-coding-agent`) |

## TurboQuant Notes

TurboQuant introduces the native `turbo4` KV cache format.

Compared to the standard `q8_0` KV cache, `turbo4` generally provides:

- Lower memory usage
- Better throughput
- Native optimization for the TurboQuant fork

---

# Quick Start

## Attach to Running Server

```bash
tmux attach -t llama_session
```

---

## Test the OpenAI-Compatible API

```bash
curl http://0.0.0.0:8080/v1/chat/completions \
  -H "Content-Type: application/json" \
  -d '{
    "model":"local",
    "messages":[
      {
        "role":"user",
        "content":"Hello, are you working?"
      }
    ]
  }'
```

---

# Pi Coding Agent Extensions

```bash
pi install npm:pi-subagents
pi install npm:@artale/pi-skills
pi install npm:@feniix/pi-sequential-thinking
pi install npm:@artale/pi-skills
pi install npm:context-mode
pi install npm:pi-lean-ctx
pi install npm:pi-playwright
pi install npm:pi-web-access
pi install npm:@samfp/pi-memory
pi install npm:@juicesharp/rpiv-btw
pi install npm:@plannotator/pi-extension
pi install npm:pi-lens
pi install npm:@juicesharp/rpiv-ask-user-question
pi install npm:@juicesharp/rpiv-todo
pi install npm:pi-simplify
pi install npm:@juicesharp/rpiv-advisor
pi install npm:pi-subagents
```

---

# Research & References

## TurboQuant Research Notes

https://gist.github.com/X-15/a597ff3b84f15fb32d7434117a9ef160

---

# Benchmark Results

# Benchmark Results

## Legend

| Metric | Description |
|---------|-------------|
| t/s | Tokens per second |
| RAM | System memory usage |
| VRAM | GPU memory usage |

---

# 1. Qwen3-Coder-30B-A3B-Instruct-Q4_K_M

**Engine:** llama.cpp

### Command

```bash
~/llama.cpp/build/bin/llama-server \
  -m ~/models/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  --batch-size 1024 \
  --ubatch-size 256 \
  --threads $(nproc) \
  --threads-batch $(nproc) \
  --no-mmap \
  --n-cpu-moe 46 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --host 0.0.0.0 \
  --port 8080 \
  --cache-ram 0
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **~20 t/s** | 16.5 GB | 5.3 GB |

---

# 2. Gemma-4-26B-A4B-it-UD-Q4_K_XL

## TurboQuant

### Command

```bash
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/gemma-4-26B-A4B-it-UD-Q4_K_XL.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 2048 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --host 0.0.0.0 \
  --port 8080
```

| Variant | t/s | RAM | VRAM |
|---------|----:|----:|------:|
| `--no-mmap` | **13** | 15.7 GB | 4 GB |
| `--mlock` | Same performance, warning observed | - | - |

---

## Atomic + MTP

### Command

```bash
~/llama-cpp-atomic/build/bin/llama-server \
  -m ~/models/gemma-4-26B-A4B-it-UD-Q4_K_XL.gguf \
  --mtp-head ~/models/gemma-4-26B-A4B-it-assistant.Q4_K_M.gguf \
  --spec-type mtp \
  --draft-block-size 3 \
  --draft-max 8 \
  --draft-min 0 \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 2048 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --host 0.0.0.0 \
  --port 8080
```

| Variant | t/s | RAM | VRAM |
|---------|----:|----:|------:|
| `--no-mmap` | **15** | 20 GB | 4 GB |
| `--mlock` | Same performance, warning observed | - | - |

---

# 3. Qwen3.6-35B-A3B-UD-Q4_K_XL

## llama.cpp + Draft MTP

### Command

```bash
~/llama.cpp/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k q4_0 \
  --cache-type-v q4_0 \
  -b 2048 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 48 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 2 \
  --host 0.0.0.0 \
  --port 8080
```

| Variant | t/s | RAM | VRAM |
|---------|----:|----:|------:|
| Default | **23** | 1.2 GB | 5.0 GB |
| `--no-mmap` | **23** | 20 GB | 5.2 GB |
| `--mlock` | Not benchmarked |

---

## TurboQuant + Draft MTP

### Command

```bash
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 48 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 2 \
  --host 0.0.0.0 \
  --port 8080
```

| Variant | t/s | RAM | VRAM |
|---------|----:|----:|------:|
| Default | **25** | 2 GB | 4.8 GB |
| `--no-mmap` | **25** | 21 GB | 5 GB |
| `--mlock` | **20** | - | - |

---

# 4. Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --spec-type draft-mtp \
  --spec-draft-n-max 4 \
  --no-mmap \
  --cache-ram 0 \
  --jinja \
  --host 0.0.0.0 \
  --port 8080
```

| t/s | RAM | VRAM |
|----:|----:|------:|
| **28** | 19 GB | 5.5 GB |

---

# 5. Qwen3.6-27B-UD-Q4_K_XL

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-27B-UD-Q4_K_XL.gguf \
  ...
```

| t/s | RAM | VRAM |
|----:|----:|------:|
| **0.4** | 21 GB | 4.8 GB |

---

# 6. Additional Qwen3.6 Variants

| Model | t/s | RAM | VRAM |
|------|----:|----:|------:|
| Qwen3.6-35B-A3B-MTP-UD-IQ4_NL | 18 | 18 GB | 5.2 GB |
| Qwen3.6-35B-A3B-APEX-MTP-I-Compact | 25 | 16 GB | 5 GB |
| Qwen3.6-35B-A3B-MTP-UD-Q4_K_M | **28** | 21 GB | 5.2 GB |

_All use TurboQuant + `turbo4` KV + MTP + `--no-mmap` + `TURBO_AUTO_ASYMMETRIC=0`._

---

# 7. Sampling Configuration Comparison

The following benchmarks compare different sampling parameters while keeping the same
TurboQuant + MTP configuration.

---

## Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL

### Configuration

```text
Engine:      TurboQuant
KV Cache:    turbo4
Speculative: Draft MTP
--spec-draft-n-max 4
--no-mmap
--cache-ram 0
TURBO_AUTO_ASYMMETRIC=0
```

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 20 \
  --top-p 0.95 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 4 \
  --no-mmap \
  --cache-ram 0 \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **25 t/s** | 20 GB | 5.5 GB |

---

# 8. Qwen3.6-35B-A3B-APEX-MTP-I-Compact

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-APEX-MTP-I-Compact.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 20 \
  --top-p 0.95 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 4 \
  --no-mmap \
  --cache-ram 0 \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **~27 t/s** | 17 GB | 5 GB |

---

# 9. Qwen3.6-35B-A3B-MTP-IMAT-IQ4_XS-Q8nextn

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-MTP-IMAT-IQ4_XS-Q8nextn.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 4 \
  --no-mmap \
  --cache-ram 0 \
  --jinja \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **27 t/s** | 19 GB | 4.6 GB |

---

# 10. Claude-4.7 Opus Reasoning Distilled

### Model

```
Qwen3.6-35B-A3B-Claude-4.7-Opus-Reasoning-Distilled.IQ4_XS.gguf
```

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-Claude-4.7-Opus-Reasoning-Distilled.IQ4_XS.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 40 \
  --min-p 0.05 \
  --no-mmap \
  --cache-ram 0 \
  --jinja \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **20 t/s** | 19 GB | 4.6 GB |

---

# 11. LordX64 Distill MTP

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/models/lordx64-distill-MTP-IQ4_XS.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 38 \
  --temp 0.6 \
  --top-k 38 \
  --min-p 0.05 \
  --spec-type draft-mtp \
  --spec-draft-n-max 4 \
  --no-mmap \
  --cache-ram 0 \
  --jinja \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **26 t/s** | 18 GB | 5.3 GB |

---

# 12. BeeLlama + DFlash

## LordX64 Distill + DFlash Draft Model

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/beellama.cpp/build/bin/llama-server \
  -m ~/models/lordx64-distill-MTP-IQ4_XS.gguf \
  --spec-type dflash \
  --spec-draft-model ~/models/qwen36-35b-a3b-dflash-IQ4_XS.gguf \
  --spec-draft-ngl all \
  -cd 256 \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 44 \
  --temp 0.6 \
  --top-k 38 \
  --min-p 0.05 \
  --no-mmap \
  --cache-ram 0 \
  --jinja \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **16 t/s** | 28 GB | 4.4 GB |

---

## Qwen3.6-35B-A3B-UD-Q4_K_XL + DFlash

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/beellama.cpp/build/bin/llama-server \
  -m ~/models/Qwen3.6-35B-A3B-UD-Q4_K_XL.gguf \
  --spec-type dflash \
  --model-draft ~/models/Qwen3.6-35B-A3B-DFlash-Q8_0.gguf \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 40 \
  --temp 0.6 \
  --top-k 20 \
  --top-p 0.95 \
  --min-p 0.05 \
  --no-mmap \
  --cache-ram 0 \
  --host 0.0.0.0 \
  --port 8080
```

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **~10 t/s** | 17 GB | 5 GB |

---

# 13. Jackrong Qwopus3.6-35B-A3B-Coder-MTP-GGUF

## TurboQuant + Draft MTP

### Model

```
Qwopus3.6-35B-A3B-Coder-MTP-GGUF
```

### Engine

```
llama-cpp-turboquant
```

### Command

```bash
TURBO_AUTO_ASYMMETRIC=0 \
~/llama-cpp-turboquant/build/bin/llama-server \
  -m ~/.cache/huggingface/hub/models--Jackrong--Qwopus3.6-35B-A3B-Coder-MTP-GGUF/blobs/d9633b7c5d556478c457d86e0bcaa55afcc0bdcc4a5e59fef5d26c5a2c0cc455 \
  -c 131072 \
  -ngl 99 \
  -fa on \
  --cache-type-k turbo4 \
  --cache-type-v turbo4 \
  -b 1024 \
  -ub 256 \
  --threads 8 \
  --threads-batch 8 \
  --n-cpu-moe 38 \
  --temp 0.6 \
  --top-k 38 \
  --min-p 0.05 \
  --no-mmap \
  --host 0.0.0.0 \
  --port 8080 \
  --jinja \
  --spec-type draft-mtp \
  --spec-draft-n-max 4
```

### Result

| Performance | RAM | VRAM |
|------------:|----:|------:|
| **26 t/s** | 18 GB | 5.3 GB |

---

# 14. Qwen4-35B-A3B-IQ4_XS — PolyStrata

**Engine:** llama.cpp PolyStrata fork (server reports the model under the
alias `strata` at `/v1/models`)

## Throughput

| t/s | RAM | VRAM |
|----:|----:|-----:|
| **39** | 19 GB | 5.6 GB |

Best throughput observed on this hardware to date (previous best: 28 t/s with
Qwen3.6-35B-A3B-MTP-UD-Q4_K_M on TurboQuant).

## Coding-Quality Benchmark (lm-evaluation-harness, Docker)

The PolyStrata server exposes an OpenAI-compatible **chat completions**
endpoint (`/v1/chat/completions`) with a chat template. The stock `humaneval`
/ `mbpp` lm_eval tasks are completion-style (`generate_until`) and collapse
against such servers (~0.22 HumanEval on early runs). Benchmarking requires
the chat task variants in `custom_tasks/` (`humaneval_chat`, `mbpp_chat`) with
`--model local-chat-completions --apply_chat_template --include_path
/custom_tasks`; the wrapper is `run_full_chat.sh`.

| Benchmark | Score |
|-----------|------:|
| HumanEval pass@1 | **0.866 ± 0.027** |
| MBPP pass@1 | **0.912 ± 0.013** |

By far the best coding scores seen so far (previous bests: 0.622 HumanEval /
0.756 MBPP). Full run: ~273 min at ~39 t/s on the GTX 1660 Ti.

## Lessons Learned (2026-12-06/07)

- **Model alias trap:** `model=strata` in lm_eval `model_args` is just the
  server alias; several runs ended up as `*_model-unrecorded` in the results
  tree. Always set an explicit, descriptive model name.
- **Chat vs. completions:** stock HumanEval/MBPP tasks are completion-style;
  against chat-template servers they silently produce collapsed scores
  (~0.22 HE) instead of failing loudly. Always use `*_chat` tasks +
  `--apply_chat_template` for chat servers.
- **Results reorganization (2026-12-07):** the results tree was reorganized
  into per-run folders `<model>_<YYYY-MM-DD_HH-MM-SS>` (UTC, from lm_eval
  metadata) with `results.json` + `samples.jsonl` each; md5-verified duplicate
  copies were quarantined, nothing deleted (see
  `.results_quarantine_20261207/README.md`).

---

# Summary Comparison

## Best Observed Performance

| Rank | Model | Engine | Speculative Method | t/s | RAM | VRAM |
|-----:|-------|--------|-------------------|----:|----:|-----:|
| 🥇 | Qwen4-35B-A3B-IQ4_XS | PolyStrata | — | **39** | 19 GB | 5.6 GB |
| 🥈 | Qwen3.6-35B-A3B-MTP-UD-Q4_K_M | TurboQuant | MTP | **28** | 21 GB | 5.2 GB |
| 🥉 | Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL | TurboQuant | MTP | **28** | 19 GB | 5.5 GB |
| 4 | Qwen3.6-35B-A3B-APEX-MTP-I-Compact | TurboQuant | MTP | **27** | 17 GB | 5 GB |
| 5 | Qwen3.6-35B-A3B-MTP-IMAT-IQ4_XS-Q8nextn | TurboQuant | MTP | **27** | 19 GB | 4.6 GB |
| 6 | LordX64 Distill MTP IQ4_XS | TurboQuant | MTP | **26** | 18 GB | 5.3 GB |
| 7 | Qwopus3.6-35B-A3B-Coder-MTP | TurboQuant | MTP | **26** | 18 GB | 5.3 GB |
| 8 | Qwen3.6-35B-A3B-UD-Q4_K_XL | TurboQuant | Draft MTP | **25** | 2 GB | 4.8 GB |
| 9 | Qwen3.6-35B-A3B-APEX-MTP-I-Compact | TurboQuant | MTP | **25-27** | 16-17 GB | 5 GB |
| 10 | Qwen3.6-35B-A3B-UD-Q4_K_XL | llama.cpp | Draft MTP | **23** | 1.2 GB | 5 GB |
| 11 | Qwen3-Coder-30B-A3B-Instruct | llama.cpp | None | **20** | 16.5 GB | 5.3 GB |
| 12 | Claude-4.7 Opus Distilled | TurboQuant | None | **20** | 19 GB | 4.6 GB |
| 13 | Qwen3.6-35B-A3B-MTP-UD-IQ4_NL | TurboQuant | MTP | **18** | 18 GB | 5.2 GB |
| 14 | LordX64 Distill + DFlash | BeeLlama | DFlash | **16** | 28 GB | 4.4 GB |
| 15 | Gemma-4-26B-A4B-it | TurboQuant | None | **13** | 15.7 GB | 4 GB |
| 16 | Qwen3.6-35B-A3B + DFlash | BeeLlama | DFlash | **10** | 17 GB | 5 GB |
| 17 | Qwen3.6-27B-UD-Q4_K_XL | TurboQuant | MTP | **0.4** | 21 GB | 4.8 GB |

---

# Final Observations

> **Update 2026-12-07:** Qwen4-35B-A3B-IQ4_XS on **PolyStrata** is now the
> overall leader — **39 t/s** and dramatically better coding scores
> (HumanEval 0.866, MBPP 0.912) than any prior model (see section 14).
> Benchmark it with `run_full_chat.sh` (chat task variants, see README).

## Best Configuration Found

```
Model:
Qwen3.6-35B-A3B-MTP-UD-Q4_K_M

Engine:
llama-cpp-turboquant

Configuration:
- turbo4 KV cache
- MTP speculative decoding
- draft max = 4
- GPU layers = 99
- no mmap
- cache RAM disabled

Result:
~28 tokens/sec
~21 GB RAM
~5.2 GB VRAM
```

---

## MTP vs DFlash

Observed results:

| Method | Best Result |
|--------|------------:|
| MTP | ~28 t/s |
| DFlash | ~10-16 t/s |

MTP provided significantly better throughput on this hardware configuration.

---

## Memory Notes

### `--no-mmap`

Pros:
- More predictable memory usage
- Sometimes improved stability

Cons:
- Higher RAM consumption

Example:

```
Without --no-mmap:
~2 GB RAM

With --no-mmap:
~21 GB RAM
```

---

### `--mlock`

Observed behavior:

- Often produced warnings
- Did not improve performance
- Usually slower than `--no-mmap`

---

# Recommended Daily Driver

```text
Model:
Qwen3.6-35B-A3B-MTP-UD-Q4_K_M

Runtime:
llama-cpp-turboquant

Performance:
~28 t/s

Memory:
21 GB RAM
5.2 GB VRAM
```

The benchmark Markdown section is complete based on the unique runs extracted and consolidated.

Remaining cleanup I would normally do for a final repository version:

````markdown
# Appendix

## Common Runtime Parameters

Most benchmarks shared the following baseline:

- Context: `131072`
- GPU layers: `99`
- Flash Attention: enabled (`-fa on`)
- KV cache:
  - `--cache-type-k turbo4`
  - `--cache-type-v turbo4`
- Batch:
  - `-b 1024`
  - `-ub 256`
- Threads:
  - `--threads 8`
  - `--threads-batch 8`
- Sampling:
  - `--temp 0.6`
  - `--min-p 0.05`

---

## Environment Variables

### TurboQuant asymmetric mode

Used in most TurboQuant MTP tests:

```bash
export TURBO_AUTO_ASYMMETRIC=0
````

Purpose:

* Disable automatic asymmetric behavior
* Provide more predictable benchmark results

---

## Speculative Decoding

### MTP

Most successful configuration.

Example:

```bash
--spec-type draft-mtp
--spec-draft-n-max 4
```

Best observed:

```
~28 t/s
```

---

### DFlash

Tested with BeeLlama.

Example:

```bash
--spec-type dflash
--model-draft <draft-model>
```

Observed:

```
10-16 t/s
```

---

## Hardware Limitation Notes

The main bottleneck is the combination of:

* 6GB VRAM limit
* Large MoE models
* CPU offloaded experts
* Long context size (`131072`)

The best results came from:

* Keeping GPU layers at `99`
* Using TurboQuant KV cache
* Using MTP instead of DFlash
* Using Q4_K_M / Q4_K_XL quantizations
* Avoiding excessive draft models on GPU

---

## Current Best Setup

```
Hardware:
GTX 1660 Ti 6GB
24GB RAM
6-core Intel i7

Model:
Qwen3.6-35B-A3B-MTP-UD-Q4_K_M

Runtime:
llama-cpp-turboquant

Configuration:
- turbo4 KV cache
- MTP speculative decoding
- draft max 4
- no mmap
- cache RAM disabled

Performance:
28 tokens/sec
```

```
