#!/bin/bash
# 📡 Trading signals: https://194-242-56-10.sslip.io/m/gh
set -euo pipefail
cd "$(dirname "$0")"
exec python3 workbench/macos/install.py "$@"
