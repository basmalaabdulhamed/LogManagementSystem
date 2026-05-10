#!/bin/bash
# =============================================
# main.sh
# Main entry point for the Log Management System
# CET216 - Linux and Shell Programming
# =============================================

# -- Access Control --
if [ "$EUID" -ne 0 ]; then
    echo "ERROR: This script must be run as root!"
    exit 1
fi

# -- Load Config --
source config.sh

# -- Helper Functions --
print_header() {
    echo "╔══════════════════════════════════════════════╗"
    echo "║   Custom Log Management and Analysis System  ║"
    echo "║   CET216 - Linux and Shell Programming       ║"
    echo "║   Server : $SERVER_NAME                         ║"
    echo "║   Date   : $(date '+%Y-%m-%d %H:%M:%S')               ║"
    echo "╚══════════════════════════════════════════════╝"
}

print_menu() {
    echo ""
    echo "  Please choose an option:"
    echo "  ─────────────────────────────────────────"
    echo "  [1] Run Full System (All Steps)"
    echo "  [2] Run Threat Analyzer Only"
    echo "  [3] Run Report Generator Only"
    echo "  [4] Run Database Queries"
    echo "  [5] Show Dashboard"
    echo "  [6] Exit"
    echo "  ─────────────────────────────────────────"
    echo -n "  Enter your choice [1-6]: "
}

show_dashboard() {
    echo ""
    echo "╔══════════════════════════════════════════════╗"
    echo "║              SYSTEM DASHBOARD                ║"
    echo "╠══════════════════════════════════════════════╣"

    if [ -f "$LOG_FILE" ]; then
        TOTAL_EVENTS=$(wc -l < "$LOG_FILE")
        FAILED=$(grep -c "FAILED_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
        SUCCESS=$(grep -c "SUCCESS_LOGIN" "$LOG_FILE" 2>/dev/null || echo 0)
        SYS_ERR=$(grep -c "SYS_ERROR" "$LOG_FILE" 2>/dev/null || echo 0)
        APP_REQ=$(grep -c "APP_REQUEST" "$LOG_FILE" 2>/dev/null || echo 0)
        echo "║  LOG FILE STATISTICS                         ║"
        echo "║  Total Events  : $TOTAL_EVENTS"
        echo "║  Failed Logins : $FAILED"
        echo "║  Success Login : $SUCCESS"
        echo "║  System Errors : $SYS_ERR"
        echo "║  App Requests  : $APP_REQ"
    else
        echo "║  LOG FILE: Not found                         ║"
    fi

    echo "╠══════════════════════════════════════════════╣"

    if [ -f "$DATABASE" ]; then
        DB_ROWS=$(python3 -c "import sqlite3; c=sqlite3.connect('$DATABASE').cursor(); c.execute('SELECT COUNT(*) FROM logs'); print(c.fetchone()[0])" 2>/dev/null || echo 0)
        echo "║  DATABASE STATISTICS                         ║"
        echo "║  Total Rows in DB : $DB_ROWS"
        echo "║  Database File    : $DATABASE"
    else
        echo "║  DATABASE: Not found                         ║"
    fi

    echo "╠══════════════════════════════════════════════╣"

    if [ -f "$THREATS_FILE" ]; then
        HIGH_C=$(grep -c "\[HIGH\]" "$THREATS_FILE" 2>/dev/null || echo 0)
        MED_C=$(grep -c "\[MEDIUM\]" "$THREATS_FILE" 2>/dev/null || echo 0)
        LOW_C=$(grep -c "\[LOW\]" "$THREATS_FILE" 2>/dev/null || echo 0)
        echo "║  THREAT STATISTICS                           ║"
        echo "║  HIGH Threats   : $HIGH_C"
        echo "║  MEDIUM Threats : $MED_C"
        echo "║  LOW Threats    : $LOW_C"
    else
        echo "║  THREATS: Not analyzed yet                   ║"
    fi

    echo "╚══════════════════════════════════════════════╝"
}

run_full_system() {
    echo ""
    echo "=============================="
    echo " Running Full System..."
    echo "=============================="

    echo "[1/4] Checking $LOG_FILE..."
    if [ -f "$LOG_FILE" ]; then
        LINES=$(wc -l < "$LOG_FILE")
        echo "  Found $LOG_FILE - $LINES events"
    else
        echo "  ERROR: $LOG_FILE missing!"
        exit 1
    fi

    echo "[2/4] Checking $DATABASE..."
    if [ -f "$DATABASE" ]; then
        echo "  Found $DATABASE"
    else
        echo "  ERROR: $DATABASE missing!"
        exit 1
    fi

    echo "[3/4] Running Threat Analyzer..."
    ./threat_analyzer.sh
    if [ -f "$THREATS_FILE" ]; then
        echo "  threats.txt generated successfully"
    else
        echo "  ERROR: threats.txt missing!"
        exit 1
    fi

    echo "[4/4] Running Report Generator..."
    ./report_generator.sh
    if [ -d "$REPORTS_DIR" ]; then
        echo "  Report generated successfully"
    else
        echo "  ERROR: reports folder missing!"
        exit 1
    fi

    echo "=============================="
    echo " System Finished Successfully!"
    echo "=============================="
}

# -- Main Program --
clear
print_header

while true; do
    print_menu
    read choice

    case $choice in
        1) run_full_system ;;
	2) echo ""; ./threat_analyzer.sh; echo ""; echo "Press Enter to continue..."; read ;;
	3) echo ""; ./report_generator.sh; echo ""; echo "Press Enter to continue..."; read ;;
	4) echo ""; ./run_query.sh; echo ""; echo "Press Enter to continue..."; read ;;
        5) show_dashboard ;;
        6) echo ""; echo "Goodbye!"; exit 0 ;;
        *) echo ""; echo "  Invalid choice! Please enter 1-6." ;;
    esac
done
