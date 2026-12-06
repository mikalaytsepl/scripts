#!/bin/bash
set -u

LOGFILE="/var/log/anacron_tasks/anacron_daily.log"

apt-get update -qq >> "$LOGFILE" 2>&1

UPGRADES=$(apt-get upgrade -s | grep -P '^\d+ upgraded')

if echo "$UPGRADES" | grep -q '^0 upgraded'; then
    echo "$(date -I): All packages are up to date. Aborting execution." >> "$LOGFILE"
    exit 0
else
    echo "$(date -I): Updates available ($UPGRADES). Installing..." >> "$LOGFILE"
    
    DEBIAN_FRONTEND=noninteractive apt-get upgrade -y # >> "$LOGFILE" 2>&1 will see how that looks like in logs cause for now it's spamming a bit too much
    if [ $? -eq 0 ]; then
        echo "$(date -I): Package update has been finished successfully." >> "$LOGFILE"
        exit 0
    else
        echo "$(date -I): Package update failed." >> "$LOGFILE"
        exit 1
    fi
fi
