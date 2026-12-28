import requests
import datetime
import os
import sys
import time
from urllib.parse import quote

WEATHER_LOCATION = os.environ.get("WEATHER_LOCATION", "").strip() or "New York"
WEATHER_URL = f"https://wttr.in/{quote(WEATHER_LOCATION, safe='')}?format=3&u"
TIMEOUT_SECONDS = 10  # per attempt, so a stalled connection can't hang the cron job
ATTEMPTS = 2
RETRY_DELAY_SECONDS = 3

def fetch_weather():
    # Fetch weather from wttr.in (lightweight, no API key required)
    # format=3 gives a single line summary: "City: Condition Temperature"
    last_error = None
    for attempt in range(1, ATTEMPTS + 1):
        try:
            response = requests.get(WEATHER_URL, timeout=TIMEOUT_SECONDS)
            response.raise_for_status()
            weather_info = response.text.strip()
            # wttr.in sometimes answers 200 with an error message instead of weather
            if "°" not in weather_info or "\n" in weather_info:
                raise ValueError(f"unexpected response: {weather_info[:200]!r}")
            return weather_info
        except Exception as e:
            last_error = e
            print(f"Attempt {attempt}/{ATTEMPTS} failed: {e}", file=sys.stderr)
            if attempt < ATTEMPTS:
                time.sleep(RETRY_DELAY_SECONDS)
    raise RuntimeError(f"could not fetch weather after {ATTEMPTS} attempts: {last_error}")

def log_weather():
    try:
        weather_info = fetch_weather()
        
        now = datetime.datetime.now()
        timestamp = now.strftime('%Y-%m-%d %H:%M:%S')
        
        # Determine filename for the current month (e.g., weather_log_2026_05.txt)
        log_filename = f"weather_log_{now.strftime('%Y_%m')}.txt"
        
        # The file will be created in the root of the project
        log_path = os.path.join(os.path.dirname(__file__), "..", log_filename)
        
        log_entry = f"{timestamp} - {weather_info}\n"
        
        with open(log_path, "a") as f:
            f.write(log_entry)
            
        print(f"Successfully logged weather to {log_filename}")
    except Exception as e:
        print(f"Error logging weather: {e}", file=sys.stderr)
        sys.exit(1)

if __name__ == "__main__":
    log_weather()
