#!/bin/bash
# =============================================
# config.sh
# Central configuration file for the project
# CET216 - Linux and Shell Programming
# =============================================

# -- File Paths --
LOG_FILE="collected_logs.txt"
DATABASE="logs.db"
THREATS_FILE="threats.txt"
REPORTS_DIR="reports"
ACCESS_LOG="access.log"

# -- Server Info --
SERVER_NAME="localhost"
PROJECT_NAME="Custom Log Management and Analysis System"
COURSE="CET216 - Linux and Shell Programming"

# -- Threat Thresholds --
HIGH_THRESHOLD=10
MEDIUM_THRESHOLD=5

# -- Log Sources --
SECURE_LOG="/var/log/messages"
SYSTEM_LOG="/var/log/messages"
APP_LOG=~/project/access.log
