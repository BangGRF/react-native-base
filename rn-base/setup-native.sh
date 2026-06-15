#!/bin/bash
# ────────────────────────────────────────────────────────────────────────────
# Run once after cloning rn-base for the first time.
# Creates android/ and ios/ from react-native init, then copies them here.
# ────────────────────────────────────────────────────────────────────────────

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Load nvm
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
nvm use 2>/dev/null || true

# Check if already set up
if [ -d "$SCRIPT_DIR/android" ] && [ -d "$SCRIPT_DIR/ios" ]; then
  echo -e "${YELLOW}⚠️  android/ and ios/ already exist. Skipping init.${NC}"
  echo "To reset, delete both folders and run this script again."
else
  echo -e "${YELLOW}[1/3] Creating native scaffold (android/ ios/)...${NC}"

  TMPDIR=$(mktemp -d)
  cd "$TMPDIR"
  npx @react-native-community/cli@latest init rnbase --version 0.86.0 --skip-install

  cp -r rnbase/android "$SCRIPT_DIR/android"
  cp -r rnbase/ios "$SCRIPT_DIR/ios"
  rm -rf "$TMPDIR"
  cd "$SCRIPT_DIR"

  echo -e "${GREEN}✅  Copied android/ and ios/${NC}"
fi

echo -e "${YELLOW}[2/3] Installing dependencies (npm ci)...${NC}"
cd "$SCRIPT_DIR"
npm ci

echo -e "${YELLOW}[3/3] Patching app name...${NC}"
npm run rename

if [[ "$OSTYPE" == "darwin"* ]]; then
  echo -e "${YELLOW}Installing iOS pods...${NC}"
  cd ios && pod install && cd ..
fi

echo ""
echo -e "${GREEN}✅  rn-base is ready!${NC}"
echo -e "    npm run android   # or npm run ios"
echo ""
read -p "Press Enter to close..."
