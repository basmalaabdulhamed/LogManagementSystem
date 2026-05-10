#!/bin/bash
# =============================================
# run_query.sh
# Runs analysis queries on the logs database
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
if [ ! -f "$DATABASE" ]; then
    echo "ERROR: $DATABASE not found! Please run db_manager.sh first."
    exit 1
fi

echo "=============================="
echo " Running Database Queries..."
echo "=============================="

python3 << PYEOF
import sqlite3

conn = sqlite3.connect('logs.db')
c = conn.cursor()

print("\n=== Query 1: All FAILED_LOGIN Events (sorted by time) ===")
print("-" * 60)
c.execute("SELECT timestamp, ip_address, username FROM logs WHERE event_type = 'FAILED_LOGIN' ORDER BY timestamp ASC")
rows = c.fetchall()
for row in rows:
    print(f"  {row[0]} | {row[1]} | {row[2]}")
print(f"  Total: {len(rows)} failed login events")

print("\n=== Query 2: Failed Attempts Per IP (most suspicious first) ===")
print("-" * 60)
c.execute("SELECT ip_address, COUNT(*) as fail_count FROM logs WHERE event_type = 'FAILED_LOGIN' GROUP BY ip_address ORDER BY fail_count DESC")
for row in c.fetchall():
    print(f"  IP: {row[0]} --> {row[1]} failed attempts")

print("\n=== Query 3: Events Between 12AM and 5AM (suspicious hours) ===")
print("-" * 60)
c.execute("SELECT timestamp, event_type, ip_address, username FROM logs WHERE strftime('%H', timestamp) BETWEEN '00' AND '05' ORDER BY timestamp ASC")
rows = c.fetchall()
for row in rows:
    print(f"  {row[0]} | {row[1]} | {row[2]} | {row[3]}")
print(f"  Total: {len(rows)} suspicious hour events")

print("\n=== Query 4: APP_REQUEST with /admin or /login ===")
print("-" * 60)
c.execute("SELECT timestamp, ip_address, username FROM logs WHERE event_type = 'APP_REQUEST' AND (username LIKE '%/admin%' OR username LIKE '%/login%') ORDER BY timestamp ASC")
rows = c.fetchall()
for row in rows:
    print(f"  {row[0]} | {row[1]} | {row[2]}")
print(f"  Total: {len(rows)} suspicious requests")

conn.close()
print("\n============================")
print(" Queries completed!")
print("============================")
PYEOF
