#!/bin/bash

# 增大系统资源限制
ulimit -n 65536 2>/dev/null
ulimit -u 65536 2>/dev/null

# 时间戳（供后续日志和 wandb 使用）
DATE=$(date +%m%d_%H%M)

# nccl超时
export TORCH_NCCL_HEARTBEAT_TIMEOUT_SEC=1800

# wandb
wandb login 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
export WANDB_PROJECT="Thinking_V2P_Videos_sft"              # 项目名
export WANDB_RUN_NAME="qwen3vl-4b-longvt-sft-videor1_${DATE}"   # 实验名称
export WANDB_MODE=online  #  # online  offline

# 配置路径
WORK_DIR="/mnt/tidal-alsh01/dataset/zeus/zhaoy/Thinking_V2P_Videos/LlamaFactory"
YAML_CONFIG="examples/train_full/thinking_v2p/qwen3vl_full_sft_non_streaming.yaml"
LOG_DIR="${WORK_DIR}/logs"
LOG_FILE="${LOG_DIR}/train_${DATE}.log"

mkdir -p "${LOG_DIR}"
cd "${WORK_DIR}"

# 启动 CPU/内存/GPU 监控（每 10 秒采样一次，后台运行）， 这个&在发力
bash examples/train_full/thinking_v2p/monitor_cpu.sh 10 &
MONITOR_PID=$!
echo "CPU monitor started (PID: ${MONITOR_PID})"

# 训练结束后自动关闭监控
cleanup() {
    echo "Stopping CPU monitor (PID: ${MONITOR_PID})..."
    kill "${MONITOR_PID}" 2>/dev/null
    wait "${MONITOR_PID}" 2>/dev/null
}
trap cleanup EXIT

# 启动训练
llamafactory-cli train "${YAML_CONFIG}" 2>&1 | tee "${LOG_FILE}"
