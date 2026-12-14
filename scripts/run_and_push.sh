#!/bin/bash
# Stop at the first failing step, so a failed run never commits or pushes
set -euo pipefail

# Ensure Homebrew and other common paths are available
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Navigate to the project root (the parent of this script's folder), wherever the repo lives
cd "$(dirname "$0")/.."

# Catch up with origin before writing anything (commits merged on GitHub, or
# local commits left behind by an earlier failed push), so the push below is a
# fast-forward and a monthly log file that already exists on origin is pulled
# in rather than created locally as an untracked file. The tree is normally
# clean here, so there's nothing to stash or conflict with.
git pull --rebase

# Run the weather logging script; if it fails, stop before committing or pushing
./.venv/bin/python3 scripts/log_weather.py || exit 1

git add -- 'weather_log_*.txt'
git commit -m "Automated weather log update: $(date)" -- 'weather_log_*.txt'
# If something landed on origin in the meantime, rebase once more and retry
# once; if that rebase conflicts, abort it and fail instead of pushing markers
git push || {
  git pull --rebase || { git rebase --abort; exit 1; }
  git push
}
