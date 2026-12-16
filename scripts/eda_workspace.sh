#!/bin/bash

# ==========================================
# EDA Workspace Setup & Validation Automation
# Project 01
# ==========================================

# Locate the project directory automatically
SCRIPT_LOCATION="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_LOCATION/.." && pwd)"

# Load project configuration
CONFIG_FILE="$PROJECT_ROOT/config/project.env"

if [ ! -f "$CONFIG_FILE" ]
then
    echo "[ERROR] Configuration file missing: $CONFIG_FILE" >&2
    exit 1
fi

source "$CONFIG_FILE"

LOG_FILE="$LOG_DIR/validation.log"
REPORT_FILE="$REPORT_DIR/validation_report.txt"

CURRENT_USER=$(id -un)
CURRENT_GROUP=$(id -gn)

# Check whether a directory exists
check_directory() {
    if [ -d "$1" ]
    then
        echo "[PASS] $1 exists"
	return 0
    else
        echo "[FAIL] $1 is missing"
	return 1
    fi
}


# Check whether a file exists
check_file() {
    if [ -f "$1" ]
    then
        echo "[PASS] $1 exists"
	return 0
    else
        echo "[FAIL] $1 is missing"
	return 1
    fi
}


# Check file or directory permissions
check_permissions() {
    if [ "$#" -ne 2 ]
    then
        echo "[ERROR] Usage: check_permissions <path> <expected_permissions>" >&2
        return 2
    fi

    if [ ! -e "$1" ]
    then
        echo "[FAIL] $1 doesn't exist"
        return 1
    fi

    actual=$(stat -c '%a' "$1")
    expected="$2"

    if [ "$actual" = "$expected" ]
    then
        echo "[PASS] $1 permissions: $actual"
    else
        echo "[FAIL] $1 permissions: expected $expected, found $actual"
        return 1
    fi
}


# Check file or directory ownership
check_ownership() {
    if [ "$#" -ne 3 ]
    then
        echo "[ERROR] Usage: check_ownership <path> <owner> <group>" >&2
        return 2
    fi

    if [ ! -e "$1" ]
    then
        echo "[FAIL] $1 doesn't exist"
        return 1
    fi

    actual=$(stat -c '%U:%G' "$1")
    expected="$2:$3"

    if [ "$actual" = "$expected" ]
    then
        echo "[PASS] $1 ownership: $actual"
    else
        echo "[FAIL] $1 ownership: expected $expected, found $actual"
        return 1
    fi
}


# Log messages with timestamps
log_message() {
    if [ "$#" -ne 1 ]
    then
        echo "[ERROR] Usage: log_message <message>" >&2
        return 2
    fi

    if [ ! -d "$LOG_DIR" ]
    then
        echo "[ERROR] Log directory does not exist: $LOG_DIR" >&2
        return 1
    fi

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    message="[$timestamp] $1"

    echo "$message" | tee -a "$LOG_DIR/validation.log"
}

# Validstion counters
PASSED_CHECKS=0
FAILED_CHECKS=0
TOTAL_CHECKS=0

run_check() {
	if [ "$#" -lt 2 ]
	then
		echo "[ERROR] Usage: run_check <description> <function> [arguments...]" >&2

		return 2
	fi

	check_name="$1"
	shift

	output=$("$@" 2>&1)
	status=$?

	timestamp=$(date '+%Y-%m-%d %H:%M:%S')

	TOTAL_CHECKS=$((TOTAL_CHECKS + 1))

	if [ "$status" -eq 0 ]
	then
		result="PASS"
		PASSED_CHECKS=$((PASSED_CHECKS + 1))
	else
		result="FAIL"
		FAILED_CHECKS=$((FAILED_CHECKS + 1))
	fi
	printf '[%s] [%s] %s: %s\n' \
		"$timestamp" "$result" "$check_name" "$output" \
		| tee -a "$LOG_FILE" "$REPORT_FILE"
}

# Main automation workflow
main() {

	#Resetting validation counters
	PASSED_CHECKS=0
	FAILED_CHECKS=0
	TOTAL_CHECKS=0

	# ensuring output directories exist
	mkdir -p "$LOG_DIR" "$REPORT_DIR"

	if [ $? -ne 0 ]
	then
		echo "[ERROR] Unable to create output directories" >&2
		return 1
	fi

	#report initialising
	{
		echo "===EDA WORKSPACE VALIDATION REPORT==="
		echo "Project: $PROJECT_NAME"
		echo "Date: $(date '+%Y-%m-%d %H:%M:%S')"
		echo "User: $CURRENT_USER"
		echo "====================================="
		echo ""
	} > "$REPORT_FILE"

	# Record execution start
	echo "Validation Started: $(date '+%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"

	echo "Starting EDA Workspace Validation..."
	echo ""

	#Directory checks
	run_check "Configuration directory" check_directory "$PROJECT_ROOT/config"
	run_check "Logs directory" check_directory "$LOG_DIR"
	run_check "Reports directory" check_directory "$REPORT_DIR"
	run_check "Scripts directory" check_directory "$SCRIPT_DIR"

	# Files check
	run_check "README file" check_file "$PROJECT_ROOT/README.md"
	run_check "Configuration file" check_file "$PROJECT_ROOT/config/project.env"
	run_check "Automation script" check_file "$SCRIPT_LOCATION/$(basename "${BASH_SOURCE[0]}")"

	# Permissions check
	run_check "README permissions" check_permissions "$PROJECT_ROOT/README.md" 644
	run_check "Configuration permissions" check_permissions "$PROJECT_ROOT/config/project.env" 600
	run_check "Config directory permissions" check_permissions "$PROJECT_ROOT/config" 700
	run_check "Logs directory permissions" check_permissions "$LOG_DIR" 755
	run_check "Reports directory permissions" check_permissions "$REPORT_DIR" 755
	run_check "Scripts directory permissions" check_permissions "$SCRIPT_DIR" 755

	# Ownership checks
	run_check "README ownership" check_ownership "$PROJECT_ROOT/README.md" "$CURRENT_USER" "$CURRENT_GROUP"
	run_check "Config ownership" check_ownership "$PROJECT_ROOT/config" "$CURRENT_USER" "$CURRENT_GROUP"
	run_check "Scripts ownership" check_ownership "$SCRIPT_DIR" "$CURRENT_USER" "$CURRENT_GROUP"

	# Final report summary
	{
		echo ""
		echo "VALIDATION SUMMARY"
		echo "---------------------------"
		echo "Total checks: $TOTAL_CHECKS"
		echo "Passed: $PASSED_CHECKS"
		echo "Failed: $FAILED_CHECKS"
		echo "---------------------------"
	} | tee -a "$REPORT_FILE" "$LOG_FILE"

	echo ""
	echo "Report saved to: $REPORT_FILE"
	echo "Log saved to: $LOG_FILE"

	# Return final status
	if [ "$FAILED_CHECKS" -eq 0 ]
	then
		echo "[SUCCESS] All validation checks passed"
		return 0
	else
		echo "[WARNING] Some validation checks failed"
		return 1
	fi
}

# Exicution of main
main "$@"

