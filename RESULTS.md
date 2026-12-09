# LLM Benchmark Results

<sub>(Default run uses llama-cpp-turbouant, unless otherwise is noted in the name)</sub>


| Model | HumanEval | MBPP | Tokens/s | CPU RAM | VRAM | Time (min) |
|-------|-----------------|------|------|---------|--------|----------|
| inkling-2-mini-pi-adapted-ud-q4_k_xl (polystrata) | 0.988 ± 0.009 | 0.914 ± 0.013 | 30 t/s | 18GB | 5.5GB | 488.7 |
| qwen4-35b-a3b-q4_k_m (polystrata) | 0.933 ± 0.020 | 0.902 ± 0.013 | 36 t/s | 22GB | 5.6GB | 390.4 |
| qwen4-35b-a3b-iq4_xs (bartowski - polystrata) | 0.866 ± 0.027 | 0.912 ± 0.013 | 39 t/s | 19GB | 5.6GB | 272.7 |
| Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf | 0.622 ± 0.038 | 0.716 ± 0.020 | 28 t/s | 21GB | 5.2GB | 96.1 |
| lordx64-distill-MTP-IQ4_XS | 0.622 ± 0.038 | 0.704 ± 0.020 | 26 t/s | 18GB | 5.3GB | 89.8 |
| Qwen3.6-35B-A3B-APEX-MTP-I-Compact.gguf | 0.616 ± 0.038 | 0.674 ± 0.021 | 27 t/s | 17.2GB | 5.1GB | 90.3 |
| Qwen3-Coder-30B-A3B-Instruct-UD-Q4_K_XL.gguf | 0.604 ± 0.038 | 0.756 ± 0.019 | 20 t/s | 16.5GB | 5.3GB | 99.2 |
| Qwopus3.6-35B-A3B-v1-MTP-Q4_K_S.gguf | 0.567 ± 0.039 | 0.710 ± 0.020 | 27 t/s | 28GB | 5.3GB | 95.6 |
| Qwopus3.6-35B-A3B-Coder-MTP | 0.549 ± 0.039 | 0.688 ± 0.021 | — | 18GB | 5.3GB | 238 |
| nemotron-3.5-lightning (llama.cpp) | 0.2195 | 0.668 | 30 t/s | 18GB | 5.5GB | 66.2 |
| qwen4-35b-a3b-iq4_xs (llama.cpp) | - | - | 30 t/s | 18GB | 5.5GB | - |
