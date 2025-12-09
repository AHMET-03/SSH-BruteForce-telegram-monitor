#!/bin/bash

TOKEN="YOUR-TOKEN-HERE"
CHAT_ID="YOUR-CHAT-ID-HERE"
URL="https://api.telegram.org/bot$TOKEN/sendMessage"

LOG_FILE="/var/log/auth-custom.log"

echo "Starting SSH Brute Force Monitor"

while true; do
    
    if [ -f "$LOG_FILE" ]; then
	    grep "Failed password" "$LOG_FILE" | awk '{print $(NF-3)}' | sort | uniq -c | sort -nr | \
		 while read count ip; do
		      if [ "$count" -ge "$LIMIT" ]; then
			MESSAGE="SSH Brute-force Alert	      
	    
IP: $ip
Attempts: $count
Time: $(date)"

            curl -s -X POST "$URL" -d chat_id="$CHAT_ID" -d text="$MESSAGE" > /dev/null
            echo "[ALERT SENT] $ip ($count attempts)"
    fi
done
    fi

    sleep 5
done
