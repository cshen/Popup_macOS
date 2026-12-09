#!/bin/bash

text="${*:-$(cat)}"
# Popup launches this script from a GUI app, where no locale is set and wc -m
# therefore counts BYTES. Force a UTF-8 locale so non-ASCII text (e.g. Chinese)
# is counted in characters.
chars=$(echo -n "$text" | LC_ALL=en_US.UTF-8 wc -m | tr -d ' ')
chars_no_spaces=$(echo -n "$text" | tr -d '[:space:]' | LC_ALL=en_US.UTF-8 wc -m | tr -d ' ')
words=$(echo -n "$text" | wc -w | tr -d ' ')
# grep -c '' counts the last line even without a trailing newline (wc -l does not)
lines=$(printf '%s' "$text" | grep -c '')

osascript -e "
display dialog \"Characters:           $chars
Characters (no spaces): $chars_no_spaces
Words:                 $words
Lines:                 $lines\" with title \"Text Statistics\" buttons {\"OK\"} default button \"OK\"
"
