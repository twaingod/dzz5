#!/usr/bin/env bash
set -eu
for club in orbit ORBIT; do
    echo "club_id=$club"
    curl -sS -i --max-time 10 http://127.0.0.1:8000/mcp \
        -H 'Content-Type: application/json' \
        -H 'Accept: application/json, text/event-stream' \
        -H 'MCP-Protocol-Version: 2025-11-25' \
        --data "{\"jsonrpc\":\"2.0\",\"id\":4,\"method\":\"tools/call\",\"params\":{\"name\":\"lookup_club_room\",\"arguments\":{\"club_id\":\"$club\"}}}"
    echo
done
