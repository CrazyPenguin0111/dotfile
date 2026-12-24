#!/usr/bin/python

import json
import os
import sys
import time

API_TOKEN = os.environ.get("OPENWEATHER_API_KEY", "").strip()
UNITS = 'metric'
LANG = 'en'
CITY = os.environ.get("WEATHER_CITY", "").strip()
EMPTY_WEATHER = {"icon": "", "temp": "", "desc": ""}

def get_icon(code):
    icons = {
        "01d": "",
        "01n": "",
        "02d": "",
        "02n": "",
        "03d": "󰖐",
        "03n": "󰖐",
        "04d": "",
        "04n": "",
        "09d": "",
        "09n": "",
        "10d": "",
        "10n": "",
        "11d": "",
        "11n": "",
        "13d": "󰖘",
        "13n": "󰖘",
        "50d": "",
        "50n": "" 
    }

    try:
        return icons[code]
    except KeyError:
        return None


def main():
    if not API_TOKEN or not CITY:
        return EMPTY_WEATHER

    import requests

    try:
        response = requests.get(
            "https://api.openweathermap.org/data/2.5/weather",
            params={"q": CITY, "appid": API_TOKEN, "lang": LANG, "units": UNITS},
            timeout=15,
        )
        response.raise_for_status()
        weather = response.json()
        return {
            "icon": get_icon(weather['weather'][0]['icon']),
            "temp": str(round(weather['main']['temp'])) + "°",
            "desc": weather['weather'][0]['description'].capitalize(),
        }
    except (requests.RequestException, ValueError, KeyError, IndexError, TypeError):
        return EMPTY_WEATHER


if __name__ == "__main__":
    if not API_TOKEN or not CITY:
        print(json.dumps(EMPTY_WEATHER))
        sys.exit(0)

    try:
        while True:
            sys.stdout.write(json.dumps(main()) + "\n")
            sys.stdout.flush()
            time.sleep(1800)

    except KeyboardInterrupt:
        exit(0)
