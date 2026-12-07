# LLM Benchmarking with NVIDIA lm-evaluation-harness (Dockerized)

Run coding-quality benchmarks (**HumanEval**, **MBPP**) against a remote `llama.cpp` server using the NVIDIA LM-Evaluation-Harness Docker container. Nothing is installed on the dev machine — everything runs in Docker.

---

## Architecture

```
[ Dev Machine ]                        [ LLM Machine ]
  Docker container                       llama.cpp server
  nvcr.io/nvidia/eval-factory  <--->     listening on port 8080
  lm-evaluation-harness                  OpenAI-compatible API
```

- Tests run in Docker on the **dev machine** — nothing installed locally.
- The LLM runs on a **dedicated machine** (IP: `10.8.0.3`, port: `8080`).

---

## Environment Variables

| Variable       | Value                                  |
|----------------|----------------------------------------|
| `LLM_MACHINE_IP` | `10.8.0.3`                             |
| `LLM_PORT`       | `8080`                                 |
| `MODEL_NAME`     | `Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf`   |
| `RESULTS_DIR`    | `/home/pc3/LLMBenchmarking/results`    |
| `IMAGE`          | `nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest` |

---

## Prerequisites

### Dev Machine
- Docker installed and running.
- Network access to the LLM machine on port `8080`.

### LLM Machine
- `llama.cpp` server running and accessible.
- Port `8080` open to the dev machine.

---

## Step 1 — Verify the LLM Server

```bash
curl -sf http://10.8.0.3:8080/v1/models
```
**Expected:** A JSON response listing available models.
If this fails, check firewall rules or the `llama.cpp` server status.

---

## Step 2 — Get the Model Name

```bash
curl -s http://10.8.0.3:8080/v1/models \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['data'][0]['id'])"
```
**Note:** The model name (e.g., `Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf`) is required for the benchmark commands.

---

## Step 3 — Create the Results Directory

```bash
mkdir -p /home/pc3/LLMBenchmarking/results
```

---
## Step 4 — Pull the NVIDIA Container

```bash
docker pull nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest
```
> If `latest` is unavailable, use a pinned tag (e.g., `25.07.3`):
> ```bash
> docker pull nvcr.io/nvidia/eval-factory/lm-evaluation-harness:25.07.3
> ```

---

## Step 5 — Run the Benchmark

Replace placeholders (`LLM_MACHINE_IP`, `YOUR_MODEL_NAME`) if not using the default environment variables.

### Smoke Test (10 Problems, HumanEval Only)
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://10.8.0.3:8080/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks humaneval \
    --limit 10 \
    --batch_size 1 \
    --output_path /results/smoke_test.json \
    --log_samples \
    --confirm_run_unsafe_code
```

### Full Benchmark — HumanEval
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://10.8.0.3:8080/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks humaneval \
    --batch_size 1 \
    --output_path /results/humaneval_results.json \
    --log_samples \
    --confirm_run_unsafe_code
```

### Full Benchmark — MBPP
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://10.8.0.3:8080/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks mbpp \
    --batch_size 1 \
    --output_path /results/mbpp_results.json \
    --log_samples
```

---

## Chat-Completions Servers (PolyStrata / Qwen4)

Some servers (e.g. **Qwen4-35B-A3B-IQ4_XS** on the **PolyStrata** engine) only
expose the OpenAI-compatible **chat completions** endpoint
(`/v1/chat/completions`) and apply a chat template. The built-in `humaneval` /
`mbpp` lm_eval tasks are completion-style (`generate_until`) and **collapse
against such servers** (~0.22 HumanEval observed). Use the chat task variants
in `custom_tasks/` instead:

| File | Purpose |
|------|---------|
| `custom_tasks/humaneval_chat.yaml` | HumanEval as `humaneval_chat` (chat task, `<|DONE|>` stop token) |
| `custom_tasks/mbpp_chat.yaml` | MBPP as `mbpp_chat` (chat task, 3-shot, `[DONE]` stop token) |
| `custom_tasks/*_utils_shim.py` | Re-export lm_eval metric/filter functions used by the YAMLs |

Run the full benchmark with the wrapper script (IP/port/model overridable):

```bash
LLM_MACHINE_IP=10.8.0.3 LLM_PORT=8080 STRATA_MODEL=strata ./run_full_chat.sh
```

Equivalent to (per task, e.g. HumanEval):

```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  -v /home/pc3/LLMBenchmarking/custom_tasks:/custom_tasks \
  nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest \
  /opt/venv/bin/lm_eval \
    --model local-chat-completions \
    --model_args "model=strata,base_url=http://10.8.0.3:8080/v1/chat/completions,tokenizer_backend=None,max_retries=3" \
    --include_path /custom_tasks \
    --tasks humaneval_chat \
    --batch_size 1 \
    --output_path /results/humaneval_results.json \
    --log_samples \
    --apply_chat_template \
    --confirm_run_unsafe_code
```

Key differences vs. the completion flow:
- `--model local-chat-completions` (not `local-completions`)
- `base_url` points at `/v1/chat/completions`
- `--include_path /custom_tasks` loads the `*_chat` task definitions
- `--apply_chat_template` wraps prompts in the model's chat template

> **Note:** `model=strata` is just the alias the server reports in
> `/v1/models`. The alias is what lands in the results JSON, so prefer running
> servers with an explicit model name to keep results traceable.

---
## Key Flags

| Flag | Purpose |
|------|---------|
| `--model local-completions` | Use the OpenAI-compatible completions endpoint. |
| `base_url=...` | Points to the `llama.cpp` server `/v1/completions` endpoint. |
| `tokenizer_backend=None` | Skips tokenizer loading (required for non-standard models). |
| `--tasks humaneval,mbpp` | Coding benchmarks: HumanEval (164 problems) + MBPP (374 problems). |
| `--batch_size 1` | One request at a time; safest for a remote server. |
| `--log_samples` | Saves per-sample outputs alongside the summary. |
| `--confirm_run_unsafe_code` | Required to run HumanEval (code execution tasks). |
| `--limit N` | Limit to N problems (for smoke tests). |
| `--model local-chat-completions` | Use the chat completions endpoint (PolyStrata/Qwen4). |
| `--apply_chat_template` | Wrap prompts in the model's chat template (required for chat servers). |
| `--include_path /custom_tasks` | Load the custom `*_chat` task definitions. |

---
## Step 6 — Check the Results

```bash
ls /home/pc3/LLMBenchmarking/results/
cat /home/pc3/LLMBenchmarking/results/*.json | python3 -m json.tool
```

---
## File Layout After a Successful Run

```
/home/pc3/LLMBenchmarking/
└── results/
    ├── humaneval_results.json     # HumanEval scores
    ├── mbpp_results.json          # MBPP scores
    ├── smoke_test.json            # Smoke test output
    └── *_YYYYMMDD_HHMMSS.json     # Archived timestamped copies
```

---
## Troubleshooting

| Symptom | Fix |
|---------|-----|
| `curl` to `/v1/models` fails | Server not running, or wrong IP/port. |
| `model not found` | Re-check model name from `/v1/models`. |
| Connection timeout during eval | `llama.cpp` may be overloaded; add `--parallelism 1`. |
| Docker pull fails | Try pinned tag `25.07.3` instead of `latest`. |
| Empty results directory | Add `--verbosity debug` to the `lm_eval` command. |
| `404 Not Found` | Ensure `base_url` points to `/v1/completions`, not `/v1`. |
| `unsafe code` error | Add `--confirm_run_unsafe_code` for HumanEval tasks. |
| Tokenizer errors | Add `tokenizer_backend=None` to `--model_args`. |
| Collapsed scores (~0.22 HumanEval) on a chat server | Stock `humaneval`/`mbpp` tasks don't fit chat-template servers — use the `*_chat` tasks from `custom_tasks/` with `--apply_chat_template` (see `run_full_chat.sh`). |
| Results show `model-unrecorded` | Run used an alias/empty model name in `model_args`; set it explicitly for traceability. |
