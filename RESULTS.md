# LLM Benchmark Results

| Model | HumanEval | MBPP | Tokens/s | CPU RAM | VRAM | Time (min) |
|-------|-----------------|------|------|---------|--------|----------|
| lordx64-distill-dflash | 0.640 ± 0.038 | 0.718 ± 0.020 | 28 t/s | 17.6GB | 5.3GB | 55.9 |
| Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf | 0.622 ± 0.038 | 0.716 ± 0.020 | 28 t/s | 21GB | 5.2GB | 66.1 |
| lordx64-distill-MTP-IQ4_XS | 0.622 ± 0.038 | 0.704 ± 0.020 | 26 t/s | 18GB | 5.3GB | 59.8 |
| Qwen3.6-35B-A3B-APEX-MTP-I-Compact.gguf | 0.616 ± 0.038 | 0.674 ± 0.021 | 27 t/s | 17.2GB | 5.1GB | 60.3 |
| Qwen3-Coder-30B-A3B-Instruct-UD-Q4_K_XL.gguf | 0.604 ± 0.038 | 0.756 ± 0.019 | 20 t/s | 16.5GB | 5.3GB | 99.2 |
| Qwopus3.6-35B-A3B-v1-MTP-Q4_K_S.gguf | 0.567 ± 0.039 | 0.710 ± 0.020 | 27 t/s | 28GB | 5.3GB | 65.6 |
| Qwopus3.6-35B-A3B-Coder-MTP | 0.549 ± 0.039 | 0.688 ± 0.021 | — | 18GB | 5.3GB | 238 |
