#!/usr/bin/env bash
# Bangumi_Auto_Rename 启动脚本（macOS 虚拟环境）
set -euo pipefail
cd "$(dirname "$0")"

if [[ ! -d .venv ]]; then
  echo "未找到 .venv，请先执行："
  echo "  /opt/homebrew/bin/python3.12 -m venv .venv"
  echo "  source .venv/bin/activate && pip install -r requirements_docker.txt"
  exit 1
fi

# shellcheck disable=SC1091
source .venv/bin/activate
exec python -m src.start
