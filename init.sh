#!/bin/bash

echo -n "setting venv "
# use shared environment if it is available, else use local '.venv' 
if [ -f /venv/youdownloader/bin/activate ]; then
    # shellcheck source=/dev/null
    /venv/youdownloader/bin/pip install --upgrade pip > /dev/null 2>&1
    # shellcheck source=/dev/null
	source /venv/youdownloader/bin/activate
    /venv/youdownloader/bin/pip install -U yt-dlp > /dev/null 2>&1
else
    .venv/bin/pip install --upgrade pip > /dev/null 2>&1
	source .venv/bin/activate
    .venv/bin/pip install -U yt-dlp > /dev/null 2>&1
fi
echo "... done"
