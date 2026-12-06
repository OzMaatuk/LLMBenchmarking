#!/bin/bash
# Full benchmark: qwen4-35b-a3b-iq4_xs on strata (chat completions)
set -x
IMG=nvcr.io/nvidia/eval-factory/lm-evaluation-harness:latest
MA="model=strata,base_url=http://10.8.0.3:8080/v1/chat/completions,tokenizer_backend=None,max_retries=3"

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
