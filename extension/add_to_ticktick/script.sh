#!/bin/bash

# https://help.ticktick.com/articles/7055781515422072832#show-command
# Add the selected text as a new TickTick task.
# The title must be percent-encoded before it can go into the URL query.

TITLE=$(python3 -c 'import sys, urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "$*")

open "ticktick://x-callback-url/v1/add_task?title=${TITLE}"
