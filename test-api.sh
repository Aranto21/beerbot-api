#!/bin/bash

# BeerBot API Test Script
# Usage: ./test-api.sh YOUR_VERCEL_URL
# Example: ./test-api.sh https://username-beerbot.vercel.app

if [ -z "$1" ]; then
    echo "❌ Error: No URL provided"
    echo "Usage: ./test-api.sh YOUR_VERCEL_URL"
    echo "Example: ./test-api.sh https://username-beerbot.vercel.app"
    exit 1
fi

API_URL="$1/api/decision"

echo "════════════════════════════════════════════════════════════════════"
echo "🧪 BeerBot API Test Suite"
echo "════════════════════════════════════════════════════════════════════"
echo "Testing URL: $API_URL"
echo ""

# Test 1: Handshake
echo "────────────────────────────────────────────────────────────────────"
echo "TEST 1: Handshake"
echo "────────────────────────────────────────────────────────────────────"
curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"handshake":true,"ping":"hello","seed":2025}' \
  -w "\n\n✅ Status Code: %{http_code}\n⏱️  Response Time: %{time_total}s\n" \
  -s | jq '.'

echo ""
sleep 1

# Test 2: Week 1 Decision
echo "────────────────────────────────────────────────────────────────────"
echo "TEST 2: Week 1 Decision"
echo "────────────────────────────────────────────────────────────────────"
curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "mode":"blackbox",
    "week":1,
    "weeks_total":36,
    "seed":2025,
    "weeks":[
      {
        "week":1,
        "roles":{
          "retailer":{"inventory":12,"backlog":0,"incoming_orders":14,"arriving_shipments":8},
          "wholesaler":{"inventory":20,"backlog":0,"incoming_orders":10,"arriving_shipments":12},
          "distributor":{"inventory":25,"backlog":0,"incoming_orders":8,"arriving_shipments":10},
          "factory":{"inventory":30,"backlog":0,"incoming_orders":12,"arriving_shipments":15}
        },
        "orders":{"retailer":10,"wholesaler":10,"distributor":10,"factory":10}
      }
    ]
  }' \
  -w "\n\n✅ Status Code: %{http_code}\n⏱️  Response Time: %{time_total}s\n" \
  -s | jq '.'

echo ""
sleep 1

# Test 3: Week 5 Decision (with history)
echo "────────────────────────────────────────────────────────────────────"
echo "TEST 3: Week 5 Decision (with history)"
echo "────────────────────────────────────────────────────────────────────"
curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{
    "mode":"blackbox",
    "week":5,
    "weeks_total":36,
    "seed":2025,
    "weeks":[
      {"week":1,"roles":{"retailer":{"inventory":12,"backlog":0,"incoming_orders":14,"arriving_shipments":8},"wholesaler":{"inventory":20,"backlog":0,"incoming_orders":10,"arriving_shipments":12},"distributor":{"inventory":25,"backlog":0,"incoming_orders":8,"arriving_shipments":10},"factory":{"inventory":30,"backlog":0,"incoming_orders":12,"arriving_shipments":15}},"orders":{"retailer":10,"wholesaler":10,"distributor":10,"factory":10}},
      {"week":2,"roles":{"retailer":{"inventory":10,"backlog":2,"incoming_orders":18,"arriving_shipments":10},"wholesaler":{"inventory":18,"backlog":5,"incoming_orders":20,"arriving_shipments":12},"distributor":{"inventory":25,"backlog":3,"incoming_orders":22,"arriving_shipments":15},"factory":{"inventory":35,"backlog":2,"incoming_orders":28,"arriving_shipments":18}},"orders":{"retailer":18,"wholesaler":22,"distributor":26,"factory":30}},
      {"week":3,"roles":{"retailer":{"inventory":8,"backlog":4,"incoming_orders":16,"arriving_shipments":12},"wholesaler":{"inventory":15,"backlog":7,"incoming_orders":18,"arriving_shipments":14},"distributor":{"inventory":20,"backlog":5,"incoming_orders":24,"arriving_shipments":16},"factory":{"inventory":30,"backlog":4,"incoming_orders":30,"arriving_shipments":20}},"orders":{"retailer":17,"wholesaler":21,"distributor":27,"factory":32}},
      {"week":4,"roles":{"retailer":{"inventory":12,"backlog":1,"incoming_orders":14,"arriving_shipments":14},"wholesaler":{"inventory":20,"backlog":2,"incoming_orders":16,"arriving_shipments":16},"distributor":{"inventory":28,"backlog":1,"incoming_orders":20,"arriving_shipments":18},"factory":{"inventory":38,"backlog":0,"incoming_orders":26,"arriving_shipments":22}},"orders":{"retailer":15,"wholesaler":19,"distributor":23,"factory":28}},
      {"week":5,"roles":{"retailer":{"inventory":14,"backlog":0,"incoming_orders":13,"arriving_shipments":15},"wholesaler":{"inventory":22,"backlog":0,"incoming_orders":15,"arriving_shipments":17},"distributor":{"inventory":30,"backlog":0,"incoming_orders":18,"arriving_shipments":20},"factory":{"inventory":42,"backlog":0,"incoming_orders":24,"arriving_shipments":24}},"orders":{"retailer":14,"wholesaler":17,"distributor":21,"factory":26}}
    ]
  }' \
  -w "\n\n✅ Status Code: %{http_code}\n⏱️  Response Time: %{time_total}s\n" \
  -s | jq '.'

echo ""
sleep 1

# Test 4: Determinism Check
echo "────────────────────────────────────────────────────────────────────"
echo "TEST 4: Determinism Check (running same request twice)"
echo "────────────────────────────────────────────────────────────────────"
echo "📋 First Response:"
RESPONSE1=$(curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"mode":"blackbox","week":1,"weeks_total":36,"seed":2025,"weeks":[{"week":1,"roles":{"retailer":{"inventory":12,"backlog":0,"incoming_orders":14,"arriving_shipments":8},"wholesaler":{"inventory":20,"backlog":0,"incoming_orders":10,"arriving_shipments":12},"distributor":{"inventory":25,"backlog":0,"incoming_orders":8,"arriving_shipments":10},"factory":{"inventory":30,"backlog":0,"incoming_orders":12,"arriving_shipments":15}},"orders":{"retailer":10,"wholesaler":10,"distributor":10,"factory":10}}]}' \
  -s)
echo "$RESPONSE1" | jq '.'

sleep 1

echo ""
echo "📋 Second Response:"
RESPONSE2=$(curl -X POST "$API_URL" \
  -H "Content-Type: application/json" \
  -d '{"mode":"blackbox","week":1,"weeks_total":36,"seed":2025,"weeks":[{"week":1,"roles":{"retailer":{"inventory":12,"backlog":0,"incoming_orders":14,"arriving_shipments":8},"wholesaler":{"inventory":20,"backlog":0,"incoming_orders":10,"arriving_shipments":12},"distributor":{"inventory":25,"backlog":0,"incoming_orders":8,"arriving_shipments":10},"factory":{"inventory":30,"backlog":0,"incoming_orders":12,"arriving_shipments":15}},"orders":{"retailer":10,"wholesaler":10,"distributor":10,"factory":10}}]}' \
  -s)
echo "$RESPONSE2" | jq '.'

echo ""
if [ "$RESPONSE1" = "$RESPONSE2" ]; then
    echo "✅ PASS: Responses are identical (deterministic)"
else
    echo "❌ FAIL: Responses differ (not deterministic)"
fi

echo ""
echo "════════════════════════════════════════════════════════════════════"
echo "✨ All tests completed!"
echo "════════════════════════════════════════════════════════════════════"
