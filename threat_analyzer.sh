#!/bin/bash
# =============================================
# threat_analyzer.sh
# Analyzes logs and detects security threats
# CET216 - Linux and Shell Programming
# =============================================

# -- Access Control --
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root!"
    exit 1
fi

# -- Load Config --
source config.sh

LOG=$LOG_FILE
OUTPUT=$THREATS_FILE
HIGH=0
MEDIUM=0
LOW=0

# -- Error Handling --
if [ ! -f "$LOG" ]; then
    echo "ERROR: $LOG not found! Please run log_collector.sh first."
    exit 1
fi

if [ ! -s "$LOG" ]; then
    echo "ERROR: $LOG is empty! No data to analyze."
    exit 1
fi

if [ ! -r "$LOG" ]; then
    echo "ERROR: Cannot read $LOG - permission denied!"
    exit 1
fi

echo "Checks passed - Starting threat analysis..."

# Clear previous output
> $OUTPUT

# =============================================
# HEADER
# =============================================
echo "╔══════════════════════════════════════════╗" >> $OUTPUT
echo "║        THREAT ANALYSIS REPORT            ║" >> $OUTPUT
echo "║  Date : $(date '+%Y-%m-%d %H:%M:%S')              ║" >> $OUTPUT
echo "╚══════════════════════════════════════════╝" >> $OUTPUT
echo "" >> $OUTPUT

# =============================================
# SECTION 1 - BRUTE FORCE DETECTION
# =============================================
echo "┌──────────────────────────────────────────┐" >> $OUTPUT
echo "│         BRUTE FORCE ATTACKS              │" >> $OUTPUT
echo "└──────────────────────────────────────────┘" >> $OUTPUT

grep "FAILED_LOGIN" $LOG | awk -F'|' '{print $3}' | tr -d ' ' | sort | uniq -c | sort -rn | while read count ip; do
    if [ "$count" -ge $HIGH_THRESHOLD ]; then
        echo "  [HIGH]   IP: $ip" >> $OUTPUT
        echo "           Attempts : $count failed logins" >> $OUTPUT
        echo "           Severity : High - Brute Force Attack" >> $OUTPUT
        echo "           Action   : Block this IP immediately" >> $OUTPUT
    elif [ "$count" -ge $MEDIUM_THRESHOLD ]; then
        echo "  [MEDIUM] IP: $ip" >> $OUTPUT
        echo "           Attempts : $count failed logins" >> $OUTPUT
        echo "           Severity : Medium - Suspicious Activity" >> $OUTPUT
        echo "           Action   : Monitor and Investigate" >> $OUTPUT
    else
        echo "  [LOW]    IP: $ip" >> $OUTPUT
        echo "           Attempts : $count failed logins" >> $OUTPUT
        echo "           Severity : Low - Possible Mistake" >> $OUTPUT
        echo "           Action   : Log and Watch" >> $OUTPUT
    fi
    echo "" >> $OUTPUT
done

# =============================================
# SECTION 2 - ODD HOURS DETECTION
# =============================================
echo "┌──────────────────────────────────────────┐" >> $OUTPUT
echo "│         ODD HOURS LOGINS                 │" >> $OUTPUT
echo "└──────────────────────────────────────────┘" >> $OUTPUT

grep "LOGIN" $LOG | awk -F'|' '{
    split($1, dt, " ")
    split(dt[2], t, ":")
    hour = t[1] + 0
    if (hour >= 0 && hour <= 5) {
        printf "  [MEDIUM] IP: %s\n", $3
        printf "           Time     : %s\n", dt[2]
        printf "           Severity : Medium - Login at unusual hour\n"
        printf "           Action   : Monitor and Investigate\n\n"
    }
}' >> $OUTPUT

# =============================================
# SECTION 3 - RECONNAISSANCE DETECTION
# =============================================
echo "┌──────────────────────────────────────────┐" >> $OUTPUT
echo "│         RECONNAISSANCE ACTIVITY          │" >> $OUTPUT
echo "└──────────────────────────────────────────┘" >> $OUTPUT

grep "APP_REQUEST" $LOG | grep -iE "admin|login|config|passwd|etc" | \
awk -F'|' '{print $3}' | tr -d ' ' | sort | uniq -c | sort -rn | \
while read count ip; do
    if [ "$count" -ge $MEDIUM_THRESHOLD ]; then
        echo "  [HIGH]   IP: $ip" >> $OUTPUT
        echo "           Requests : $count requests to sensitive pages" >> $OUTPUT
        echo "           Severity : High - Active Reconnaissance" >> $OUTPUT
        echo "           Action   : Block this IP immediately" >> $OUTPUT
    else
        echo "  [MEDIUM] IP: $ip" >> $OUTPUT
        echo "           Requests : $count requests to sensitive pages" >> $OUTPUT
        echo "           Severity : Medium - Possible Reconnaissance" >> $OUTPUT
        echo "           Action   : Monitor and Investigate" >> $OUTPUT
    fi
    echo "" >> $OUTPUT
done

# =============================================
# FOOTER - Summary
# =============================================
HIGH_COUNT=$(grep -c "\[HIGH\]" $OUTPUT)
MEDIUM_COUNT=$(grep -c "\[MEDIUM\]" $OUTPUT)
LOW_COUNT=$(grep -c "\[LOW\]" $OUTPUT)

echo "" >> $OUTPUT
echo "╔══════════════════════════════════════════╗" >> $OUTPUT
echo "║               SUMMARY                    ║" >> $OUTPUT
echo "╠══════════════════════════════════════════╣" >> $OUTPUT
echo "║  Total Threats Detected                  ║" >> $OUTPUT
echo "║  HIGH   : $HIGH_COUNT                              ║" >> $OUTPUT
echo "║  MEDIUM : $MEDIUM_COUNT                              ║" >> $OUTPUT
echo "║  LOW    : $LOW_COUNT                              ║" >> $OUTPUT
echo "╚══════════════════════════════════════════╝" >> $OUTPUT

echo ""
echo "Done! Threats saved in: $OUTPUT"
echo ""
cat $OUTPUT
