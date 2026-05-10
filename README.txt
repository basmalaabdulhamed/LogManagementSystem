=============================================
  Custom Log Management and Analysis System
  CET216 - Linux and Shell Programming
  Spring 2026
=============================================

TEAM MEMBERS & ROLES:
  - Basmala  : Log Collector
  - Forma    : Database Manager
  - Ahmed    : Threat Analyst
  - Migo     : Report Generator

---------------------------------------------
PROJECT STRUCTURE:
---------------------------------------------
  config.sh            Central configuration file
  main.sh              Main entry point (interactive menu)
  log_collector.sh     Collects logs from 3 sources
  log_generator.sh     Simulates Apache web server logs
  db_manager.sh        Loads logs into SQLite database
  threat_analyzer.sh   Detects security threats
  report_generator.sh  Generates daily security report
  run_query.sh         Runs analysis queries on database
  dashboard.sh         Visual dashboard
  queries.sql          Ready-made SQL queries

---------------------------------------------
HOW TO RUN:
---------------------------------------------
  1. Make sure you are root:
     su -

  2. Go to project folder:
     cd ~/Linuxproject

  3. Give execute permission:
     chmod +x *.sh

  4. Run the full system:
     ./main.sh

  5. Or run individual scripts:
     ./threat_analyzer.sh
     ./report_generator.sh
     ./run_query.sh
     ./dashboard.sh

---------------------------------------------
OUTPUT FILES:
---------------------------------------------
  collected_logs.txt   All collected log events
  logs.db              SQLite database with all events
  threats.txt          Detected security threats
  reports/             Daily security reports folder

---------------------------------------------
LOG SOURCES:
---------------------------------------------
  /var/log/messages    Security + System logs
  ~/project/access.log Application logs (simulated)

---------------------------------------------
OUTPUT FORMAT (collected_logs.txt):
---------------------------------------------
  YYYY-MM-DD HH:MM:SS | EVENT_TYPE | IP | USER
  
  Event Types:
    FAILED_LOGIN  - Failed login attempt
    SUCCESS_LOGIN - Successful login
    SYS_ERROR     - System error or warning
    APP_REQUEST   - Web application request

=============================================
