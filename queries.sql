-- =============================================
-- queries_for_ahmed.sql
-- Ready-made queries for Ahmed's analysis
-- Usage: sqlite3 logs.db < queries_for_ahmed.sql
-- =============================================

-- Query 1: All FAILED_LOGIN events sorted by time
SELECT timestamp, ip_address, username
FROM logs
WHERE event_type = 'FAILED_LOGIN'
ORDER BY timestamp ASC;

-- Query 2: Each IP and how many times it failed (descending)
SELECT ip_address, COUNT(*) as fail_count
FROM logs
WHERE event_type = 'FAILED_LOGIN'
GROUP BY ip_address
ORDER BY fail_count DESC;

-- Query 3: Events between 12AM and 5AM (suspicious hours)
SELECT timestamp, event_type, ip_address, username
FROM logs
WHERE strftime('%H', timestamp) BETWEEN '00' AND '05'
ORDER BY timestamp ASC;

-- Query 4: APP_REQUEST events with /admin or /login
SELECT timestamp, ip_address, username
FROM logs
WHERE event_type = 'APP_REQUEST'
AND (username LIKE '%/admin%' OR username LIKE '%/login%')
ORDER BY timestamp ASC;
