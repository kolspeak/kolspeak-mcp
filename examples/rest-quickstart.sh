#!/usr/bin/env bash
# Place a Hebrew outbound call with the Kolspeak REST API.
# Requires KOLSPEAK_API_KEY. The destination is a placeholder number.
set -euo pipefail

if [ -z "${KOLSPEAK_API_KEY:-}" ]; then
  echo "Set KOLSPEAK_API_KEY to a ks_live_... key from https://kolspeak.com/app" >&2
  exit 1
fi

curl -sS https://kolspeak.com/v1/calls \
  -H "Authorization: Bearer ${KOLSPEAK_API_KEY}" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "+972500000000",
    "first_message": "שלום, זה דניאל. אני מתקשר לתאם תור לשבוע הבא, מתי יש לכם מקום פנוי?",
    "objective": "Confirm an appointment next week, in Hebrew.",
    "voice": "Daniel",
    "caller_gender": "male",
    "callee_gender": "auto",
    "max_duration_seconds": 180,
    "record": false,
    "disclose_ai": false
  }'
echo
