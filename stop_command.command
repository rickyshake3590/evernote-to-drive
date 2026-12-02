#!/bin/bash
# Double-click to stop the Evernote to Google Docs tool started by start_command.command.

cd "$(dirname "$0")" || exit 1

PORT=5173
PID_FILE=".run/server.pid"
stopped=0

# Stop the server recorded at start-up.
if [ -f "$PID_FILE" ]; then
  pid=$(cat "$PID_FILE")
  if kill -0 "$pid" 2>/dev/null; then
    kill "$pid" && echo "Stopped server (PID $pid)"
    stopped=1
  fi
  rm -f "$PID_FILE"
fi

# Stop any leftover serve.mjs still listening on the port.
for pid in $(lsof -tiTCP:"$PORT" -sTCP:LISTEN 2>/dev/null); do
  if ps -p "$pid" -o command= 2>/dev/null | grep -q "serve.mjs"; then
    kill "$pid" && echo "Stopped leftover server (PID $pid)"
    stopped=1
  fi
done

if [ "$stopped" -eq 0 ]; then
  echo "Nothing was running."
else
  echo "Everything is stopped."
fi

echo
read -r -p "Press Enter to close this window..." _ || true
