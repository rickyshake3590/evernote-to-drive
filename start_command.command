#!/bin/bash
# Double-click to start the Evernote to Google Docs tool locally.
# Opens http://localhost:5173 in your browser. Stop it with stop_command.command.

cd "$(dirname "$0")" || exit 1

PORT=5173
URL="http://localhost:$PORT"
RUN_DIR=".run"
PID_FILE="$RUN_DIR/server.pid"
LOG_FILE="$RUN_DIR/server.log"

fail() {
  echo
  echo "$1"
  echo
  read -r -p "Press Enter to close this window..." _
  exit 1
}

if ! command -v node >/dev/null 2>&1; then
  fail "Node.js is required but was not found. Install it from https://nodejs.org and run this again."
fi

if [ ! -f .env ]; then
  if [ -f .env.example ]; then
    cp .env.example .env
    echo "Created .env from .env.example. Edit it to change the app password or Google Client ID."
  fi
fi

mkdir -p "$RUN_DIR"

# Already running from a previous start?
if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
  echo "The app is already running at $URL"
  open "$URL"
  exit 0
fi
rm -f "$PID_FILE"

# Something else is using the port?
if lsof -tiTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  fail "Port $PORT is already in use by another program. Close it, or run stop_command.command, then try again."
fi

# Start the server in the background so it keeps running after this window closes.
nohup node serve.mjs > "$LOG_FILE" 2>&1 &
echo $! > "$PID_FILE"

# Wait until it answers.
for _ in $(seq 1 20); do
  if curl -s -o /dev/null "$URL"; then
    break
  fi
  sleep 0.5
done

if curl -s -o /dev/null "$URL"; then
  echo "Evernote to Google Docs is running at $URL"
  echo "To stop it, double-click stop_command.command"
  open "$URL"
  exit 0
fi

rm -f "$PID_FILE"
fail "The server did not start. Log output:
$(cat "$LOG_FILE")"
