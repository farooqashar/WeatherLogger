#!/bin/bash
# Stop at the first failing step, so a failed run never commits or pushes
set -euo pipefail

# Ensure Homebrew and other common paths are available
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Navigate to the project root (the parent of this script's folder), wherever the repo lives
cd "$(dirname "$0")/.."

# Run the weather logging script; if it fails, stop before committing or pushing
./.venv/bin/python3 scripts/log_weather.py || exit 1

# Git automation
git add -- 'weather_log_*.txt'
git commit -m "Automated weather log update: $(date)" -- 'weather_log_*.txt'
git push
