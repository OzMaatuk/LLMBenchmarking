# AGENT.md — LLM Benchmarking Project

## Project purpose

Run coding-quality benchmarks (HumanEval, MBPP) against a remote llama.cpp server using the NVIDIA LM-Evaluation-Harness Docker container. Nothing is installed on the dev machine — everything runs in Docker.

---

## Environment

| Variable | Description | Example |
|----------|-------------|---------|
| `LLM_MACHINE_IP` | IP of the dedicated LLM machine | `10.8.0.3` |
| `LLM_PORT` | llama.cpp server port | `8080` |
| `MODEL_NAME` | Model name as returned by `/v1/models` | `Qwen3.6-35B-A3B-MTP-UD-Q4_K_XL.gguf` |
| `RESULTS_DIR` | Local path for output files | `/home/pc3/LLMBenchmarking/results` |
| `IMAGE` | NVIDIA container image | `nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest` |

Before any benchmark action, resolve these values. If any are unset, stop and ask the user.

---

## Canonical commands

### Check server health
```bash
curl -sf http://${LLM_MACHINE_IP}:${LLM_PORT}/v1/models
```
Exit non-zero = server is down. Do not proceed with benchmarking.

### Discover model name
```bash
curl -s http://${LLM_MACHINE_IP}:${LLM_PORT}/v1/models \
  | python3 -c "import sys,json; print(json.load(sys.stdin)['data'][0]['id'])"
```

### Smoke test (10 problems, HumanEval only)
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  ${IMAGE} \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://${LLM_MACHINE_IP}:${LLM_PORT}/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks humaneval \
    --limit 10 \
    --batch_size 1 \
    --output_path /results/smoke_test.json \
    --log_samples \
    --confirm_run_unsafe_code
```

### Full benchmark — HumanEval
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  ${IMAGE} \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://${LLM_MACHINE_IP}:${LLM_PORT}/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks humaneval \
    --batch_size 1 \
    --output_path /results/humaneval_results.json \
    --log_samples \
    --confirm_run_unsafe_code
```

### Full benchmark — MBPP
```bash
docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  ${IMAGE} \
  /opt/venv/bin/lm_eval \
    --model local-completions \
    --model_args "base_url=http://${LLM_MACHINE_IP}:${LLM_PORT}/v1/completions,tokenizer_backend=None,max_retries=3" \
    --tasks mbpp \
    --batch_size 1 \
    --output_path /results/mbpp_results.json \
    --log_samples
```

### Extract key metrics
```bash
python3 -c "
import json, glob, os
for f in glob.glob('/home/pc3/LLMBenchmarking/results/*.json'):
    data = json.load(open(f))
    print(os.path.basename(f))
    for k, v in data.items():
        if any(x in str(k) for x in ['pass', 'acc', 'score']):
            print(f'  {k}: {v}')
"
```

---

## Agent workflow

Follow this sequence on every run. Do not skip steps.

```
1. Resolve environment variables
        ↓
2. Health check  →  FAIL: report error, stop
        ↓
3. Discover model name (if MODEL_NAME not set)
        ↓
4. Ensure results dir exists  (mkdir -p /home/pc3/LLMBenchmarking/results)
        ↓
5. Pull Docker image
        ↓
6. Smoke test (10 problems)  →  FAIL: diagnose, stop
        ↓
7. Full benchmark — HumanEval
        ↓
8. Full benchmark — MBPP
        ↓
9. Extract and report metrics
        ↓
10. Archive results with timestamp
```

### Step 10 — Archive
```bash
for f in /home/pc3/LLMBenchmarking/results/*.json; do
  cp "$f" "${f%.json}_$(date +%Y%m%d_%H%M%S).json"
done
```

---

## Decision rules

**When smoke test fails:** apply troubleshooting table, do not proceed to full benchmark.

**When a full benchmark fails mid-run:** preserve partial results, retry. After 3 failures, report and stop.

**When results look anomalous (score < 0.01 or > 0.99):** re-run smoke test, verify model name and `--model local-completions`.

**When Docker pull fails on `latest`:** retry with pinned tag `25.07.3`.

---

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|-------------|-----|
| `curl` to `/v1/models` fails | Server down or wrong IP/port | Verify `LLM_MACHINE_IP` and `LLM_PORT`; check firewall |
| `model not found` | Model name mismatch | Re-run model discovery command |
| Connection timeout during eval | Server overloaded | Reduce concurrency; the server may be overloaded |
| `tokenizer not found` | Local tokenizer lookup | Add `tokenizer_backend=None` to `--model_args` |
| Docker image missing | Pull not run | `docker pull nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest` |
| All scores are 0.0 | Model returning empty or malformed output | Add `--verbosity DEBUG`; inspect `samples_*.jsonl` |
| `404 Not Found` | Wrong URL path | Ensure `base_url` points to `/v1/completions`, not `/v1` |
| `unsafe code` error | HumanEval requires confirmation | Add `--confirm_run_unsafe_code` |

---

## Output files

```
/home/pc3/LLMBenchmarking/results/
├── humaneval_results.json       # HumanEval pass@1
├── mbpp_results.json            # MBPP accuracy
├── smoke_test.json              # Latest smoke test output
└── *_YYYYMMDD_HHMMSS.json       # Archived timestamped copies
```

Key metric to report: `humaneval: pass@1` and `mbpp: acc` (or `exact_match`).

---

## Constraints

- Never install anything on the dev machine — use Docker only
- Never increase concurrency above `4` without explicit user approval
- Always run smoke test before full benchmark in a new session or after any server restart
- Never delete files from `/home/pc3/LLMBenchmarking/results` — archive only
