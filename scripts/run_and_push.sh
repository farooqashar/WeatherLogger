#!/bin/bash
# Ensure Homebrew and other common paths are available
export PATH="/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"

# Navigate to project directory
cd /Users/asharfarooq/Desktop/Projects/WeatherLogger

# Run the weather logging script; if it fails, stop before committing or pushing
./.venv/bin/python3 scripts/log_weather.py || exit 1

# Git automation
git add -- 'weather_log_*.txt'
git commit -m "Automated weather log update: $(date)" -- 'weather_log_*.txt'
git push
