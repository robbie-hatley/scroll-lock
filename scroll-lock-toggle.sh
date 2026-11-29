#!/usr/bin/bash
# Script for toggling "Scroll Lock" key and LED in conjunction with turning a process on and off.
# Bundled with program "Aleatoric" for playing aleatoric music through abeep and alsa.
# Written by Robbie Hatley in September 2026.
mkdir -p /tmp/scroll-lock
pidfile=/tmp/scroll-lock/process.pid

if [[ -f "$pidfile" ]]; then
    # Process IS running, so turn scroll-lock "off", kill process, and remove process-id file:
    sudo /usr/local/sbin/scroll-lock/scroll-lock.sh off
    pid=$(cat "$pidfile")
    kill "$pid" #2>/dev/null
    rm -f "$pidfile"
else
    # Process is NOT running, so turn scroll-lock "on", launch process, and create process-id file:
    sudo /usr/local/sbin/scroll-lock/scroll-lock.sh on
    #ricercar.pl &
    aleatoric.pl &
    echo $! > "$pidfile"
fi
