#!/bin/bash
# CPU / 内存 / IO 监控脚本，每 INTERVAL 秒采样一次，写入日志文件
# 用法: bash monitor_cpu.sh [采样间隔秒数，默认5]

INTERVAL="${1:-5}"
LOG_DIR="/mnt/tidal-alsh01/dataset/zeus/zhaoy/Thinking_V2P_Videos/LlamaFactory/logs/cpu"
DATE=$(date +%m%d_%H%M)
LOG_FILE="${LOG_DIR}/cpu_${DATE}.log"

mkdir -p "${LOG_DIR}"

echo "========== CPU Monitor Started at $(date) ==========" | tee "${LOG_FILE}"
echo "Sampling interval: ${INTERVAL}s" | tee -a "${LOG_FILE}"
echo "Log file: ${LOG_FILE}"
echo "" >> "${LOG_FILE}"

while true; do
    TS=$(date '+%Y-%m-%d %H:%M:%S')

    # CPU 使用率（每个核心）
    CPU_LINE=$(top -bn1 | grep '%Cpu(s)' | head -1)
    # 负载
    LOAD=$(cat /proc/loadavg)
    # 内存
    MEM=$(free -h | grep 'Mem:')
    SWAP=$(free -h | grep 'Swap:')
    # 进程数
    NPROC=$(ps -e --no-headers | wc -l)
    # 文件描述符使用
    FD_USED=$(cat /proc/sys/fs/file-nr 2>/dev/null | awk '{print $1}')
    FD_MAX=$(cat /proc/sys/fs/file-nr 2>/dev/null | awk '{print $3}')
    # GPU 显存概览
    GPU_INFO=$(nvidia-smi --query-gpu=index,memory.used,memory.total,utilization.gpu --format=csv,noheader,nounits 2>/dev/null)

    {
        echo "--- ${TS} ---"
        echo "Load:    ${LOAD}"
        echo "CPU:     ${CPU_LINE}"
        echo "Mem:     ${MEM}"
        echo "Swap:    ${SWAP}"
        echo "Procs:   ${NPROC}"
        echo "FD:      ${FD_USED} / ${FD_MAX}"
        if [ -n "${GPU_INFO}" ]; then
            echo "GPU(idx, mem_used_MB, mem_total_MB, util%):"
            echo "${GPU_INFO}" | while read line; do echo "  ${line}"; done
        fi
        echo ""
    } >> "${LOG_FILE}"

    sleep "${INTERVAL}"
done
