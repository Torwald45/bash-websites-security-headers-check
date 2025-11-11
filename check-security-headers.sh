#!/bin/bash
###############################################################################
# Websites Security Headers Check
#
# Check security headers on multiple websites from a directory structure.
# Alternative to securityheaders.com API (no API key needed).
#
# @author      Torwald45
# @link        https://github.com/Torwald45/bash-websites-security-headers-check
# @license     GPL-2.0-or-later
# @version     1.0.0
###############################################################################

# ============================================================================
# CONFIGURATION
# ============================================================================
# Directory with websites (edit this path for your setup)
WP_DIR="/var/www"

# ============================================================================
# EXPECTED HEADER VALUES (A rating requirements)
# ============================================================================
EXPECTED_X_FRAME="SAMEORIGIN"
EXPECTED_X_XSS="1; mode=block"
EXPECTED_X_CONTENT="nosniff"
EXPECTED_HSTS="max-age=31536000; includeSubDomains"
EXPECTED_REFERRER="strict-origin-when-cross-origin"
EXPECTED_PERMISSIONS="geolocation=(), microphone=(), camera=()"

# ============================================================================
# COLORS
# ============================================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m' # No Color

# ============================================================================
# MAIN SCRIPT
# ============================================================================

# Check if directory exists
if [ ! -d "$WP_DIR" ]; then
    echo "Error: Directory $WP_DIR does not exist"
    exit 1
fi

echo "Checking security headers for all websites..."
echo "=================================================="
echo ""

# Counters
TOTAL=0
PASSED=0
FAILED=0

# Iterate through directories
for site_dir in "$WP_DIR"/*/ ; do
    # Extract domain name from directory name
    domain=$(basename "$site_dir")
    
    # Skip if not a directory
    [ -d "$site_dir" ] || continue
    
    TOTAL=$((TOTAL + 1))
    
    # Fetch headers
    headers=$(curl -s -I -L "https://$domain" 2>/dev/null)
    
    # Check if curl succeeded
    if [ $? -ne 0 ]; then
        echo -e "${RED}$domain: FAIL (curl error)${NC}"
        FAILED=$((FAILED + 1))
        continue
    fi
    
    # Extract header values (case insensitive)
    x_frame=$(echo "$headers" | grep -i "^X-Frame-Options:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    x_xss=$(echo "$headers" | grep -i "^X-XSS-Protection:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    x_content=$(echo "$headers" | grep -i "^X-Content-Type-Options:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    hsts=$(echo "$headers" | grep -i "^Strict-Transport-Security:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    referrer=$(echo "$headers" | grep -i "^Referrer-Policy:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    permissions=$(echo "$headers" | grep -i "^Permissions-Policy:" | cut -d' ' -f2- | tr -d '\r\n' | xargs)
    
    # Compare values (exact match)
    all_match=true
    
    if [ "$x_frame" != "$EXPECTED_X_FRAME" ]; then
        all_match=false
    fi
    
    if [ "$x_xss" != "$EXPECTED_X_XSS" ]; then
        all_match=false
    fi
    
    if [ "$x_content" != "$EXPECTED_X_CONTENT" ]; then
        all_match=false
    fi
    
    if [ "$hsts" != "$EXPECTED_HSTS" ]; then
        all_match=false
    fi
    
    if [ "$referrer" != "$EXPECTED_REFERRER" ]; then
        all_match=false
    fi
    
    if [ "$permissions" != "$EXPECTED_PERMISSIONS" ]; then
        all_match=false
    fi
    
    # Display result
    if [ "$all_match" = true ]; then
        echo -e "${GREEN}$domain: OK${NC}"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}$domain: FAIL${NC}"
        FAILED=$((FAILED + 1))
    fi
done

echo ""
echo "=================================================="
echo "Summary:"
echo "Checked websites: $TOTAL"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
