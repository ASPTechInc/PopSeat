#!/usr/bin/env bash
# SPDX-FileCopyrightText: 2026-2027 ASPTechnologies Incorporation
# SPDX-License-Identifier: MIT

# Checks a running order server.
# Usage: ADMIN_EMAIL=... ADMIN_PASSWORD=... SEAT=A12-code smoke_test.sh URL
set -euo pipefail

URL="$1"
ORDERS="$URL/api/collections/orders/records"
BODY="$(mktemp)"
trap 'rm -f "$BODY"' EXIT

# expect STATUS DESCRIPTION CURL_ARGUMENTS...
expect() {
  local wanted="$1" description="$2" status
  shift 2
  status="$(curl -sS -m 10 -o "$BODY" -w '%{http_code}' -H 'Content-Type: application/json' "$@")"
  if [[ "$status" != "$wanted" ]]; then
    echo "FAILED: $description: expected $wanted, got $status: $(cat "$BODY")"
    exit 1
  fi
  echo "ok: $description"
}

new_key() { python3 -c 'import secrets; print(secrets.token_hex(16))'; }
field() { python3 -c 'import json,sys; print(json.load(sys.stdin)[sys.argv[1]])' "$1" < "$BODY"; }

for _ in $(seq 30); do
  curl -sf -m 2 "$URL/api/health" > /dev/null && break
  sleep 1
done

NEW="$URL/api/cinema/orders"
expect 200 "serves the menu" "$URL/api/cinema/menu"
[[ "$(field currency)" == "£" ]] || { echo "FAILED: wrong menu"; exit 1; }
KEY="$(new_key)"
ORDER="{\"key\":\"$KEY\",\"seat\":\"$SEAT\",\"items\":[{\"name\":\"Coffee\",\"quantity\":2,\"price\":0.01}]}"
expect 201 "accepts an order" "$NEW" -d "$ORDER"
[[ "$(field total)" == "22.4" ]] || { echo "FAILED: the server must set the price"; exit 1; }
echo "ok: ignores a price sent by the application"
ID="$(field id)"

expect 200 "recognises a repeated order" "$NEW" -d "$ORDER"
[[ "$(field id)" == "$ID" ]] || { echo "FAILED: the order was placed twice"; exit 1; }
SAME="${ORDER/$KEY/$(new_key)}"
IDS="$(for _ in 1 2 3 4; do curl -sS -m 10 "$NEW" -H 'Content-Type: application/json' -d "$SAME" & done; wait)"
[[ "$(grep -o '"id":"[^"]*"' <<< "$IDS" | sort | uniq -c | awk '{print $1}')" == "4" ]] ||
  { echo "FAILED: copies sent together: $IDS"; exit 1; }
echo "ok: saves copies sent at the same moment once"
expect 400 "rejects an order without a key" "$NEW" -d "${ORDER/$KEY/}"

expect 400 "rejects an unknown product" "$NEW" \
  -d "{\"key\":\"$(new_key)\",\"seat\":\"$SEAT\",\"items\":[{\"name\":\"constructor\",\"quantity\":1}]}"
expect 400 "rejects a zero quantity" "$NEW" \
  -d "{\"key\":\"$(new_key)\",\"seat\":\"$SEAT\",\"items\":[{\"name\":\"Coffee\",\"quantity\":0}]}"
expect 400 "rejects more than 20 of a product" "$NEW" \
  -d "{\"key\":\"$(new_key)\",\"seat\":\"$SEAT\",\"items\":[{\"name\":\"Coffee\",\"quantity\":21}]}"
expect 400 "rejects an empty order" "$NEW" -d "{\"key\":\"$(new_key)\",\"seat\":\"$SEAT\",\"items\":[]}"
expect 400 "rejects a wrong seat code" "$NEW" \
  -d "{\"key\":\"$(new_key)\",\"seat\":\"A12-00000000\",\"items\":[{\"name\":\"Coffee\",\"quantity\":1}]}"

expect 200 "strangers can ask for the list" "$ORDERS"
[[ "$(field totalItems)" == "0" ]] || { echo "FAILED: strangers can see orders"; exit 1; }
echo "ok: strangers see an empty list"
expect 403 "strangers cannot create orders directly" "$ORDERS" -d '{"seat":"A12","total":1}'
expect 404 "strangers cannot open an order" "$ORDERS/$ID"
expect 404 "strangers cannot delete an order" -X DELETE "$ORDERS/$ID"

expect 200 "the administrator signs in" "$URL/api/collections/_superusers/auth-with-password" \
  -d "{\"identity\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}"
ADMIN="$(field token)"
STAFF_PASSWORD="$(python3 -c 'import secrets; print(secrets.token_hex(12))')"
STAFF="staff-$RANDOM@example.com"
expect 200 "the administrator adds a staff member" "$URL/api/collections/staff/records" \
  -H "Authorization: $ADMIN" \
  -d "{\"email\":\"$STAFF\",\"password\":\"$STAFF_PASSWORD\",\"passwordConfirm\":\"$STAFF_PASSWORD\"}"
expect 200 "staff sign in" "$URL/api/collections/staff/auth-with-password" \
  -d "{\"identity\":\"$STAFF\",\"password\":\"$STAFF_PASSWORD\"}"
STAFF_TOKEN="$(field token)"
expect 200 "staff can open the order" "$ORDERS/$ID" -H "Authorization: $STAFF_TOKEN"
[[ "$(field seat)" == "${SEAT%%-*}" ]] || { echo "FAILED: wrong seat stored"; exit 1; }

expect 403 "staff cannot change an order" -X PATCH "$ORDERS/$ID" \
  -H "Authorization: $STAFF_TOKEN" -d '{"total":0}'

expect 204 "the clean-up job starts" -X POST "$URL/api/crons/deleteOldOrders" \
  -H "Authorization: $ADMIN"
sleep 1
expect 200 "the clean-up job keeps new orders" "$ORDERS/$ID" -H "Authorization: $STAFF_TOKEN"

# Two orders are saved, so this seat has three left
for _ in 1 2 3; do
  expect 201 "accepts another order from the seat" "$NEW" -d "${ORDER/$KEY/$(new_key)}"
done
expect 429 "limits how many orders a seat can send" "$NEW" -d "${ORDER/$KEY/$(new_key)}"
expect 200 "still recognises a repeated order" "$NEW" -d "$ORDER"

# Last, because it uses up this address's orders for a minute
for _ in $(seq 121); do
  status="$(curl -sS -m 10 -o /dev/null -w '%{http_code}' "$NEW" \
    -H 'Content-Type: application/json' -d '{}')"
  [[ "$status" == "429" ]] && break
done
[[ "$status" == "429" ]] || { echo "FAILED: orders are not limited"; exit 1; }
echo "ok: limits how many orders an address can send"
echo "All order server checks passed."
