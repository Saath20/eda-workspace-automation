# EDA Workspace Setup & Validation Automation

## Project Overview

A Bash-based automation utility designed to validate an EDA project workspace in a Linux environment.

The script checks directory and file availability, verifies permissions and ownership, records execution logs, and generates a validation report.

## Objectives

- Automate EDA workspace validation.
- Practise Linux administration and Bash scripting.
- Implement reusable validation functions.
- Generate timestamped execution logs.
- Produce automated validation reports.
- Detect configuration and permission errors.

## Technologies Used

- Ubuntu 26.04 LTS
- Windows Subsystem for Linux 2 (WSL2)
- Bash Shell Scripting
- Linux File Permissions
- Git and GitHub (repository publication)

## Project Structure

```text
project01/
├── README.md
├── config/
│   └── project.env
├── logs/
│   └── validation.log
├── reports/
│   └── validation_report.txt
└── scripts/
    └── eda_workspace.sh
```

## Features

1. **Directory Validation:** Checks the presence of required workspace directories.
2. **File Validation:** Verifies required project files.
3. **Permission Validation:** Checks expected Linux permissions.
4. **Ownership Validation:** Verifies file and directory ownership.
5. **Automated Logging:** Records timestamped validation results.
6. **Report Generation:** Generates a summary of successful and failed checks.
7. **Error Handling:** Returns appropriate exit statuses when validation fails.

## Execution

Clone the repository:

```bash
git clone https://github.com/Saath20/eda-workspace-automation
```

Make the script executable:

```bash
chmod 755 scripts/eda_workspace.sh
```

Run the automation:

```bash
./scripts/eda_workspace.sh
```

View the validation report:

```bash
cat reports/validation_report.txt
```

View the execution log:

```bash
cat logs/validation.log
```

## Testing

The project was tested under two conditions:

- **Positive test:** All 16 validation checks passed.
- **Negative test:** README permissions were deliberately modified. The script correctly detected the mismatch and returned a non-zero exit status.

## Learning Outcomes

- Linux filesystem navigation and management.
- File permissions and ownership.
- Bash functions and positional arguments.
- Conditional statements and exit statuses.
- Command substitution and output redirection.
- Logging and report generation.
- Debugging and testing shell scripts.

## Future Improvements

- Support configurable validation rules.
- Extend ownership checks to all required workspace components.
- Add dependency and environment validation.
- Improve structured reporting and error handling.
- Integrate additional EDA workflow checks.

## Project Status

Core workspace validation and report generation implemented and tested.

**Author:** Saathvik
**Project:** VLSI / EDA Automation Learning Portfolio
