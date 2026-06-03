#!/bin/sh
set -e

TEMPLATE="/etc/alertmanager/alertmanager.yml.template"
CONFIG="/tmp/alertmanager.yml"

while IFS= read -r line; do
  eval "printf '%s\n' \"$line\"" || printf '%s\n' "$line"
done < "$TEMPLATE" > "$CONFIG"

exec /bin/alertmanager \
  --config.file="$CONFIG" \
  "$@"
