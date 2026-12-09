#!/bin/bash
# Usage: ./iterm_run.sh "<command>" "<text payload>"
# Example: ./iterm_run.sh "opencode run" "Summarize this text: …"

# Fires up iTerm2 and runs <command> with <text payload> passed as a single,
# shell-safe argument in a new tab.
#
# The payload cannot simply be interpolated into the command text: it would
# pass through two more parsing layers (AppleScript string literal → the
# interactive shell inside iTerm), and arbitrary text (quotes, $, backticks,
# newlines) cannot be quoted safely through both — embedded double quotes
# break the command and metacharacters would be executed by the shell.
# Instead the payload travels base64-encoded: base64 output contains only
# [A-Za-z0-9+/=], which no shell treats specially, and the typed command
# decodes it at run time.

if [ $# -lt 2 ]; then
    echo "Usage: $0 <command> <text payload>"
    exit 1
fi

COMMAND="$1"
PAYLOAD="$2"

# Single-line base64 — base64 wraps output at 76 columns and write text is
# line-oriented, so a multi-line command would execute as several commands.
B64=$(printf %s "$PAYLOAD" | base64 | tr -d '\n')

# The payload reaches this string only in base64 form; everything else is
# fixed, trusted text. Command substitution inside double quotes keeps the
# decoded payload together as one argument.
FULL_COMMAND="$COMMAND \"\$(printf %s '$B64' | base64 -d)\""

# Escape double quotes and backslashes for the AppleScript string layer
ESCAPED_COMMAND=$(printf "%s" "$FULL_COMMAND" | sed 's/\\/\\\\/g; s/"/\\"/g')

osascript <<EOF
tell application "iTerm2"
    -- Ensure iTerm2 is running
    if not application "iTerm2" is running then
        launch
        delay 1 -- Give it a moment to start
    end if

    -- Create a new window/tab (or use 'create tab' for current window)
    -- create window with default profile
    create tab with default profile

    -- Get the current session of the new window
    tell current session of current window
        -- Write the command followed by newline (implicitly executes it)
        write text "$ESCAPED_COMMAND"
    end tell
end tell
EOF
