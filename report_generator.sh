#!/bin/bash
# =============================================
# report_generator.sh
# Generates daily security report
# CET216 - Linux and Shell Programming
# =============================================

# -- Access Control --
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root!"
    exit 1
fi

# -- Load Config --
source config.sh

# -- Error Handling --
if [ ! -f "$THREATS_FILE" ]; then
    echo "ERROR: $THREATS_FILE not found! Please run threat_analyzer.sh first."
    exit 1
fi

if [ ! -s "$THREATS_FILE" ]; then
    echo "ERROR: $THREATS_FILE is empty! No threats to report."
    exit 1
fi

mkdir -p $REPORTS_DIR

DATE=$(date +"%Y-%m-%d")
TIME=$(date +"%I:%M %p")
REPORT="$REPORTS_DIR/report_$DATE.txt"

HIGH_COUNT=$(grep -c "\[HIGH\]" $THREATS_FILE 2>/dev/null || echo 0)
MEDIUM_COUNT=$(grep -c "\[MEDIUM\]" $THREATS_FILE 2>/dev/null || echo 0)
LOW_COUNT=$(grep -c "\[LOW\]" $THREATS_FILE 2>/dev/null || echo 0)
TOTAL=$((HIGH_COUNT + MEDIUM_COUNT + LOW_COUNT))

# -- Generate Report --
echo "══════════════════════════════════════════════" > $REPORT
echo "         DAILY SECURITY REPORT"                >> $REPORT
echo "         $PROJECT_NAME"                        >> $REPORT
echo "         Server  : $SERVER_NAME"               >> $REPORT
echo "         Date    : $DATE  |  $TIME"            >> $REPORT
echo "         Threats : $TOTAL detected"            >> $REPORT
echo "══════════════════════════════════════════════" >> $REPORT
echo "" >> $REPORT

# Log file summary
if [ -f "$LOG_FILE" ]; then
    TOTAL_EVENTS=$(wc -l < "$LOG_FILE")
    FAILED=$(grep -c "FAILED_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
    SUCCESS=$(grep -c "SUCCESS_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
    echo "── LOG SUMMARY ───────────────────────────────" >> $REPORT
    echo "  Total Events Collected : $TOTAL_EVENTS"       >> $REPORT
    echo "  Failed Login Attempts  : $FAILED"             >> $REPORT
    echo "  Successful Logins      : $SUCCESS"            >> $REPORT
    echo "" >> $REPORT
fi

echo "── THREAT DETAILS ────────────────────────────" >> $REPORT
echo "" >> $REPORT

echo "🔴 HIGH THREATS ($HIGH_COUNT):"                >> $REPORT
grep "\[HIGH\]" $THREATS_FILE                        >> $REPORT
echo "→ Recommendation: Block this IP immediately"   >> $REPORT
echo "" >> $REPORT

echo "🟡 MEDIUM THREATS ($MEDIUM_COUNT):"            >> $REPORT
grep "\[MEDIUM\]" $THREATS_FILE                      >> $REPORT
echo "→ Recommendation: Monitor and Investigate"     >> $REPORT
echo "" >> $REPORT

echo "🟢 LOW THREATS ($LOW_COUNT):"                  >> $REPORT
grep "\[LOW\]" $THREATS_FILE                         >> $REPORT
echo "→ Recommendation: Log and Watch"               >> $REPORT
echo "" >> $REPORT

echo "══════════════════════════════════════════════" >> $REPORT
echo "SUMMARY: HIGH: $HIGH_COUNT | MEDIUM: $MEDIUM_COUNT | LOW: $LOW_COUNT" >> $REPORT
echo "══════════════════════════════════════════════" >> $REPORT

echo "Report generated: $REPORT"
cat $REPORT
