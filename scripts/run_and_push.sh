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
# Catch up with origin first (commits merged on GitHub, or local commits left
# behind by an earlier failed push), so the push below is a fast-forward.
# --autostash sets aside the uncommitted log change during the rebase.
git pull --rebase --autostash
git add -- 'weather_log_*.txt'
git commit -m "Automated weather log update: $(date)" -- 'weather_log_*.txt'
# If something landed on origin in the meantime, rebase once more and retry once
git push || { git pull --rebase && git push; }
