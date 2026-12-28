# WeatherLogger

A lightweight, automated script to log weather data and sync it to GitHub.

## Features
- Fetches weather from `wttr.in`.
- Creates a new log file for each month (e.g., `weather_log_2026_05.txt`).
- **Automated Sync**: Includes a script to log and push changes to GitHub in one go.

## Setup
1. **Virtual Environment**:
   ```bash
   python3 -m venv .venv
   source .venv/bin/activate
   pip install -r requirements.txt
   ```

2. **Manual Run**:
   ```bash
   ./scripts/run_and_push.sh
   ```

   Weather is logged for `New York` by default (including if `WEATHER_LOCATION` is blank) and uses US customary units. To log a different location, set `WEATHER_LOCATION`, for example:
   ```bash
   WEATHER_LOCATION="Huntington, NY" ./scripts/run_and_push.sh
   ```

3. **Cron Automation**:
   To run every Friday at 10 AM, add this to your `crontab -e` (replace `/path/to/WeatherLogger` with the project folder):
   ```cron
   0 10 * * 5 /path/to/WeatherLogger/scripts/run_and_push.sh >> /path/to/WeatherLogger/cron_log.txt 2>&1
   ```
   To override the location for this cron job, add `WEATHER_LOCATION="Huntington, NY"` before the script path on the same line.

   Output and errors from each run are appended to `cron_log.txt` (gitignored). If fetching the weather fails, the script exits with a non-zero status and nothing is committed or pushed.

   Before fetching the weather, the script runs `git pull --rebase` so commits merged on GitHub (or left behind by an earlier failed push) don't block the push, and it retries the push once if something lands in between. If that retry hits a rebase conflict, it aborts the rebase and exits non-zero rather than pushing conflict markers.

4. **Pushing stranded commits**: Older versions of the script did not pull first, so after a PR was merged on GitHub their pushes were rejected and the log commits stayed only in the cron machine's clone. After updating that clone to this version (`git pull --rebase` in the project folder), run the script once by hand:
   ```bash
   ./scripts/run_and_push.sh
   ```
   It rebases the stranded commits onto `origin/main` and pushes them together with a new log line.
