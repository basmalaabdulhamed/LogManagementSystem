#!/bin/bash
# =============================================
# dashboard.sh
# Visual dashboard for the Log Management System
# CET216 - Linux and Shell Programming
# =============================================

# -- Access Control --
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root!"
    exit 1
fi

# -- Load Config --
source config.sh

clear

echo "╔══════════════════════════════════════════════════╗"
echo "║     Custom Log Management and Analysis System    ║"
echo "║     CET216 - Linux and Shell Programming         ║"
echo "║     Visual Dashboard                             ║"
echo "║     Date: $(date '+%Y-%m-%d %H:%M:%S')               ║"
echo "╚══════════════════════════════════════════════════╝"
echo ""

# ── Log File Stats ──
echo "┌──────────────────────────────────────────────────┐"
echo "│              LOG FILE STATISTICS                  │"
echo "└──────────────────────────────────────────────────┘"

if [ -f "$LOG_FILE" ]; then
    TOTAL=$(wc -l < "$LOG_FILE")
    FAILED=$(grep -c "FAILED_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
    SUCCESS=$(grep -c "SUCCESS_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
    SYS_ERR=$(grep -c "SYS_ERROR" "$LOG_FILE" 2>/dev/null || echo 0)
    APP_REQ=$(grep -c "APP_REQUEST" "$LOG_FILE" 2>/dev/null || echo 0)

    echo "  Total Events    : $TOTAL"
    echo "  Failed Logins   : $FAILED   $(python3 -c "print('█' * min(int($FAILED/2), 30))")"
    echo "  Success Logins  : $SUCCESS   $(python3 -c "print('█' * min(int($SUCCESS/2), 30))")"
    echo "  System Errors   : $SYS_ERR   $(python3 -c "print('█' * min(int($SYS_ERR/50), 30))")"
    echo "  App Requests    : $APP_REQ   $(python3 -c "print('█' * min(int($APP_REQ/10), 30))")"
else
    echo "  LOG FILE: Not found!"
fi

echo ""

# ── Database Stats ──
echo "┌──────────────────────────────────────────────────┐"
echo "│              DATABASE STATISTICS                  │"
echo "└──────────────────────────────────────────────────┘"

if [ -f "$DATABASE" ]; then
    python3 << PYEOF
import sqlite3
conn = sqlite3.connect('logs.db')
c = conn.cursor()
c.execute("SELECT COUNT(*) FROM logs")
total = c.fetchone()[0]
c.execute("SELECT event_type, COUNT(*) FROM logs GROUP BY event_type ORDER BY COUNT(*) DESC")
rows = c.fetchall()
print(f"  Total Rows : {total}")
print("")
print("  Event Breakdown:")
for row in rows:
    bar = "█" * min(int(row[1]/30), 30)
    print(f"  {row[0]:<20} : {row[1]:<6} {bar}")
conn.close()
PYEOF
else
    echo "  DATABASE: Not found!"
fi

echo ""

# ── Threat Stats ──
echo "┌──────────────────────────────────────────────────┐"
echo "│              THREAT STATISTICS                    │"
echo "└──────────────────────────────────────────────────┘"

if [ -f "$THREATS_FILE" ]; then
    HIGH_C=$(grep -c "\[HIGH\]" "$THREATS_FILE" 2>/dev/null || echo 0)
    MED_C=$(grep -c "\[MEDIUM\]" "$THREATS_FILE" 2>/dev/null || echo 0)
    LOW_C=$(grep -c "\[LOW\]" "$THREATS_FILE" 2>/dev/null || echo 0)
    TOTAL_T=$((HIGH_C + MED_C + LOW_C))

    echo "  Total Threats : $TOTAL_T"
    echo ""
    echo "  🔴 HIGH   : $HIGH_C   $(python3 -c "print('█' * min(int($HIGH_C), 20))")"
    echo "  🟡 MEDIUM : $MED_C   $(python3 -c "print('█' * min(int($MED_C), 20))")"
    echo "  🟢 LOW    : $LOW_C   $(python3 -c "print('█' * min(int($LOW_C), 20))")"

    echo ""
    echo "  Top Suspicious IPs:"
    grep "\[HIGH\]" "$THREATS_FILE" | grep "IP:" | head -5 | while read line; do
        echo "  🔴 $line"
    done
else
    echo "  THREATS: Not analyzed yet! Run threat_analyzer.sh first."
fi

echo ""
echo "╔══════════════════════════════════════════════════╗"
echo "║  Run main.sh to start the full system            ║"
echo "╚══════════════════════════════════════════════════╝"
