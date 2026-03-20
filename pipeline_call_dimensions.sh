#!/bin/bash

# ===============================================================
# ETL Executor for Call Predictivo Dimensiones
# Author: Data Engineering Team
# Description: Syncs repository and executes ETL pipeline
# ===============================================================


PROJECT_DIR="/home/servicecloud88/projects/pipelines"
PYTHON_SCRIPT="main_dimension.py"
LOG_DIR="/home/servicecloud88/logs/pipeline_calls"
LOG_FILE="${LOG_DIR}/pipeline_dimensiones_$(date +%Y%m%d).log"
mkdir -p "$LOG_DIR"

log_message() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> "$LOG_FILE"
}

handle_error() {
    local exit_code=$?
    log_message "[ERROR] Script failed with exit code $exit_code at line $1"
    exit $exit_code
}

trap 'handle_error $LINENO' ERR

log_message "[INFO] === ETL Process Started ==="
log_message "[INFO] Host: $(hostname)"

cd "$PROJECT_DIR" || {
    log_message "[ERROR] Cannot change to project directory $PROJECT_DIR"
    exit 1
}

if [ ! -f "$PYTHON_SCRIPT" ]; then
    log_message "[ERROR] $PYTHON_SCRIPT not found in $PROJECT_DIR"
    exit 1
fi


# log_message "[INFO] Installing dependencies..."
# uv sync
# log_message "[INFO] Dependencies installed successfully"

log_message "[INFO] Starting Python ETL process..."
/home/servicecloud88/.local/bin/uv run "$PYTHON_SCRIPT" 2>&1 | tee -a "$LOG_FILE"

if [ ${PIPESTATUS[0]} -eq 0 ]; then
    log_message "[INFO] ETL Process completed successfully"
else
    log_message "[ERROR] Python ETL failed with exit code ${PIPESTATUS[0]}"
    exit 1
fi

log_message "[INFO] === ETL Process Finished ==="
