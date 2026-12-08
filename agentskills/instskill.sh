#!/bin/bash

# Install specified agent skill
# Usage: ./instskill.sh <skill_name> <install_path> [--backup]
# Specification: ../docs/agentskills/instskill-spec.md

SKILL_NAME="$1"
INSTALL_PATH="$2"
BACKUP_OPTION="${3-}"
BACKUP_MODE=false

if [ "$#" -gt 3 ]; then
    echo "Error: Too many arguments."
    echo "Usage: ./instskill.sh <skill_name> <install_path> [--backup]"
    exit 1
fi

if [ "$BACKUP_OPTION" = "--backup" ]; then
    BACKUP_MODE=true
elif [ -n "$BACKUP_OPTION" ]; then
    echo "Error: Invalid option '$BACKUP_OPTION'."
    echo "Usage: ./instskill.sh <skill_name> <install_path> [--backup]"
    exit 1
fi

if [ -z "$SKILL_NAME" ]; then
    echo "Error: Skill name not provided."
    echo "Usage: ./instskill.sh <skill_name> <install_path> [--backup]"
    exit 1
fi

if [ -z "$INSTALL_PATH" ]; then
    echo "Error: Install path not provided."
    echo "Usage: ./instskill.sh <skill_name> <install_path> [--backup]"
    exit 1
fi

if [ ! -d "$INSTALL_PATH" ]; then
    echo "Error: Install path '$INSTALL_PATH' does not exist."
    exit 1
fi

AGENT_SKILL_ROOT=""
if [ -d "$INSTALL_PATH/.agents" ]; then
    AGENT_SKILL_ROOT="$INSTALL_PATH/.agents/skills"
elif [ -d "$INSTALL_PATH/.github" ]; then
    AGENT_SKILL_ROOT="$INSTALL_PATH/.github/skills"
elif [ -d "$INSTALL_PATH/.claude" ]; then
    AGENT_SKILL_ROOT="$INSTALL_PATH/.claude/skills"
fi

if [ -z "$AGENT_SKILL_ROOT" ]; then
    echo "Error: Neither '.agents', '.github', nor '.claude' folder found in '$INSTALL_PATH'."
    exit 1
fi

# Create the skills directory if it doesn't exist
mkdir -p "$AGENT_SKILL_ROOT"

SCRIPT_DIR=$(dirname "$0")
SOURCE_SKILL_PATH="$SCRIPT_DIR/$SKILL_NAME"
DEST_SKILL_PATH="$AGENT_SKILL_ROOT/$SKILL_NAME"

if [ ! -d "$SOURCE_SKILL_PATH" ]; then
    echo "Error: Skill '$SKILL_NAME' not found at '$SCRIPT_DIR'."
    exit 1
fi

echo "Installing skill '$SKILL_NAME' to '$AGENT_SKILL_ROOT'..."

# Prepare matching skills in every possible destination folder
for root in .agents .github .claude; do
    existing="$INSTALL_PATH/$root/skills/$SKILL_NAME"
    if [ -d "$existing" ]; then
        if [ "$BACKUP_MODE" = true ]; then
            if [ -e "$existing.bak" ] || [ -L "$existing.bak" ]; then
                echo "Removing existing backup: $existing.bak"
                if ! rm -rf -- "$existing.bak"; then
                    echo "Error: Could not remove existing backup '$existing.bak'."
                    exit 1
                fi
            fi
            echo "Backing up existing skill folder to $existing.bak"
            if ! mv -- "$existing" "$existing.bak"; then
                echo "Error: Could not back up skill folder '$existing'."
                exit 1
            fi
        else
            echo "Removing existing skill folder: $existing"
            if ! rm -rf -- "$existing"; then
                echo "Error: Could not remove existing skill folder '$existing'."
                exit 1
            fi
        fi
    fi
done

# Copy the skill folder to the install path
echo "Copying skill folder..."
if cp -r "$SOURCE_SKILL_PATH" "$DEST_SKILL_PATH"; then
    echo "Skill '$SKILL_NAME' installed successfully."
else
    echo "An error occurred during installation."
    exit 1
fi