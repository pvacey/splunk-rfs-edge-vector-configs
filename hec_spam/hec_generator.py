import requests
import json
import time
import random
import logging
import urllib3
from datetime import datetime
from urllib3.exceptions import InsecureRequestWarning

# 1. Disable the specific InsecureRequestWarning
urllib3.disable_warnings(InsecureRequestWarning)

# --- Configuration (Update these values) ---
SPLUNK_HEC_URL = "https://localhost:8088/services/collector"
#SPLUNK_HEC_URL = "http://localhost:9099/services/collector"
HEC_TOKEN = "68341452-44ba-4928-bb3f-c9faa672e64d"
INDEX_NAME = "main" # Replace with your target index
SOURCE_TYPE = "not_authlogs" # Replace with your sourcetype
ACTIONS = ["login", "logout"]
BATCH_SIZE = 10000

logging.basicConfig(
    # Format the log message to include timestamp, level, and message
    format='%(asctime)s %(message)s',
    # Set the minimum logging level to INFO. Messages below this (like DEBUG) will be ignored.
    level=logging.INFO,
)
logger = logging.getLogger(__name__)

# --- Sample Log Data (JSON format is ideal for HEC) ---
def generate_log_event():
    event_data = {
        "event": {
            "action": ACTIONS[random.randint(0, len(ACTIONS)-1)],
            "user": f"user_{int(time.time() % 100)}",
            "result": "success",
            "severity": "INFO"
        },
        "sourcetype": SOURCE_TYPE,
        "source": "python",
        "index": INDEX_NAME,
        "host": f"192.168.1.{random.randint(0,255)}",
        "time": time.time() # Unix timestamp
    }
    return event_data

# --- Function to send data to Splunk HEC ---
def send_to_splunk(data):
    headers = {
        "Authorization": f"Splunk {HEC_TOKEN}",
        "Content-Type": "application/json"
    }
    
    try:
        response = requests.post(SPLUNK_HEC_URL, headers=headers, data=data, verify=False)
        if response.status_code == 200:
            logger.info(f"log batch sent successfully. Response: {response.text}")
        else:
            logger.info(f"failed to send log. Status: {response.status_code}, Response: {response.text}")
    except requests.exceptions.ConnectionError:
        logger.info(f"cannot reach {SPLUNK_HEC_URL}")
        time.sleep(2)

# --- Main execution ---
if __name__ == "__main__":
    try:
        start = datetime.now()
        while True:
            if (datetime.now() - start).seconds > 600:
                break
            payload = ""
            for _ in range(BATCH_SIZE):
                payload += json.dumps(generate_log_event()) +"\n"

            send_to_splunk(payload)
            time.sleep(1)

    except KeyboardInterrupt:
        exit()
