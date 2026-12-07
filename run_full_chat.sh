#!/bin/bash
# Full coding benchmark (HumanEval + MBPP) against a chat-completions server
# (e.g. Qwen4 / llama.cpp PolyStrata), using the *_chat tasks in custom_tasks/.
#
# Override via environment variables:
#   LLM_MACHINE_IP (default 10.8.0.3), LLM_PORT (default 8080),
#   STRATA_MODEL (model alias the server reports, default "strata")
set -euo pipefail
set -x

IMG=nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest
IP=${LLM_MACHINE_IP:-10.8.0.3}
PORT=${LLM_PORT:-8080}
MA="model=${STRATA_MODEL:-strata},base_url=http://${IP}:${PORT}/v1/chat/completions,tokenizer_backend=None,max_retries=3"

docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  -v /home/pc3/LLMBenchmarking/custom_tasks:/custom_tasks \
  $IMG /opt/venv/bin/lm_eval \
    --model local-chat-completions \
    --model_args "$MA" \
    --include_path /custom_tasks \
    --tasks humaneval_chat \
    --batch_size 1 \
    --output_path /results/humaneval_results.json \
    --log_samples \
    --apply_chat_template \
    --confirm_run_unsafe_code

docker run --rm \
  -v /home/pc3/LLMBenchmarking/results:/results \
  -v /home/pc3/LLMBenchmarking/custom_tasks:/custom_tasks \
  $IMG /opt/venv/bin/lm_eval \
    --model local-chat-completions \
    --model_args "$MA" \
    --include_path /custom_tasks \
    --tasks mbpp_chat \
    --batch_size 1 \
    --output_path /results/mbpp_results.json \
    --log_samples \
    --apply_chat_template \
    --confirm_run_unsafe_code