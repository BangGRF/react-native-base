#!/bin/bash
# ────────────────────────────────────────────────────────────────────────────
# Create a new React Native project from rn-base template.
# Place this file next to the rn-base/ folder, then run it.
#
# Structure:
#   workspace/
#   ├── rn-base/        ← template (must be set up first)
#   ├── create-app.sh   ← this file
#   └── myapp/          ← new project will be created here
# ────────────────────────────────────────────────────────────────────────────

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BOLD='\033[1m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TEMPLATE_DIR="$SCRIPT_DIR/rn-base"

clear
echo ""
echo -e "${BLUE}${BOLD}╔══════════════════════════════════╗${NC}"
echo -e "${BLUE}${BOLD}║       🚀  RN App Creator         ║${NC}"
echo -e "${BLUE}${BOLD}╚══════════════════════════════════╝${NC}"
echo ""

# ─── Validate template ─────────────────────────────────────────────────────
if [ ! -d "$TEMPLATE_DIR" ]; then
  echo -e "${RED}❌  rn-base/ not found at: $SCRIPT_DIR${NC}"
  read -p "Press Enter to exit..."; exit 1
fi

if [ ! -d "$TEMPLATE_DIR/android" ] || [ ! -d "$TEMPLATE_DIR/ios" ]; then
  echo -e "${RED}❌  rn-base is not set up (missing android/ or ios/).${NC}"
  echo "    Run setup-native.sh inside rn-base/ first."
  read -p "Press Enter to exit..."; exit 1
fi

# ─── Input ─────────────────────────────────────────────────────────────────
read -p "📱  App display name (e.g. MyApp): " DISPLAY_NAME
if [ -z "$DISPLAY_NAME" ]; then
  echo -e "${RED}❌  Name cannot be empty.${NC}"
  read -p "Press Enter to exit..."; exit 1
fi

# Internal name: lowercase, no spaces or special characters
APP_NAME=$(echo "$DISPLAY_NAME" | tr '[:upper:]' '[:lower:]' | tr -d ' .-_')

read -p "📦  Bundle ID [com.company.${APP_NAME}]: " BUNDLE_ID
BUNDLE_ID=${BUNDLE_ID:-"com.company.${APP_NAME}"}

TARGET_DIR="$SCRIPT_DIR/$APP_NAME"

# ─── Confirm ───────────────────────────────────────────────────────────────
echo ""
echo -e "  ${BOLD}Display name${NC} : ${GREEN}$DISPLAY_NAME${NC}"
echo -e "  ${BOLD}Project name${NC} : ${GREEN}$APP_NAME${NC}"
echo -e "  ${BOLD}Bundle ID${NC}    : ${GREEN}$BUNDLE_ID${NC}"
echo -e "  ${BOLD}Location${NC}     : ${GREEN}$TARGET_DIR${NC}"
echo ""
read -p "▶  Create project? (y/n): " CONFIRM
[[ "$CONFIRM" != "y" && "$CONFIRM" != "Y" ]] && echo "Cancelled." && exit 0

if [ -d "$TARGET_DIR" ]; then
  echo -e "${RED}❌  Folder '${APP_NAME}' already exists. Delete it or choose a different name.${NC}"
  read -p "Press Enter to exit..."; exit 1
fi

# ─── Load nvm ──────────────────────────────────────────────────────────────
export NVM_DIR="$HOME/.nvm"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"

# ─── Step 1: Copy template (skip node_modules and build artifacts) ──────────
echo ""
echo -e "${YELLOW}[1/4] Copying template...${NC}"

mkdir -p "$TARGET_DIR"

COPY_ITEMS=(
  "android"
  "ios"
  "src"
  "scripts"
  "app.config.ts"
  "package.json"
  "package-lock.json"
  "tsconfig.json"
  "babel.config.js"
  "metro.config.js"
  "index.js"
  ".nvmrc"
  ".node-version"
  ".gitignore"
  ".env.example"
)

for item in "${COPY_ITEMS[@]}"; do
  src="$TEMPLATE_DIR/$item"
  if [ -e "$src" ]; then
    cp -r "$src" "$TARGET_DIR/$item"
    echo "  ✓ $item"
  fi
done

# Remove build artifacts from copied template (they contain stale app name)
rm -rf "$TARGET_DIR/android/build"
rm -rf "$TARGET_DIR/android/.gradle"
rm -rf "$TARGET_DIR/ios/build"
rm -rf "$TARGET_DIR/ios/DerivedData"

# ─── Step 2: Update app identity ───────────────────────────────────────────
echo -e "${YELLOW}[2/4] Updating app identity...${NC}"

if [[ "$OSTYPE" == "darwin"* ]]; then
  sed -i '' "s/displayName: '.*'/displayName: '${DISPLAY_NAME}'/" "$TARGET_DIR/app.config.ts"
  sed -i '' "s/  name: '.*'/  name: '${APP_NAME}'/"               "$TARGET_DIR/app.config.ts"
  sed -i '' "s/bundleId: '.*'/bundleId: '${BUNDLE_ID}'/"          "$TARGET_DIR/app.config.ts"
  sed -i '' "s/packageName: '.*'/packageName: '${BUNDLE_ID}'/"    "$TARGET_DIR/app.config.ts"
  sed -i '' "s/\"name\": \"rnbase\"/\"name\": \"${APP_NAME}\"/"   "$TARGET_DIR/package.json"
else
  sed -i "s/displayName: '.*'/displayName: '${DISPLAY_NAME}'/" "$TARGET_DIR/app.config.ts"
  sed -i "s/  name: '.*'/  name: '${APP_NAME}'/"               "$TARGET_DIR/app.config.ts"
  sed -i "s/bundleId: '.*'/bundleId: '${BUNDLE_ID}'/"          "$TARGET_DIR/app.config.ts"
  sed -i "s/packageName: '.*'/packageName: '${BUNDLE_ID}'/"    "$TARGET_DIR/app.config.ts"
  sed -i "s/\"name\": \"rnbase\"/\"name\": \"${APP_NAME}\"/"   "$TARGET_DIR/package.json"
fi

# ─── Step 3: Install dependencies ──────────────────────────────────────────
echo -e "${YELLOW}[3/4] Installing dependencies (npm ci)...${NC}"
cd "$TARGET_DIR"
NODE_VERSION=$(cat .nvmrc 2>/dev/null)
[ -n "$NODE_VERSION" ] && nvm use "$NODE_VERSION" > /dev/null 2>&1 || true
npm ci

# ─── Step 4: Rename project (android, ios, xcode, all files) ───────────────
echo -e "${YELLOW}[4/5] Renaming project...${NC}"
npm run rename

# iOS pod install (Mac only)
if [[ "$OSTYPE" == "darwin"* ]]; then
  echo ""
  echo -e "${YELLOW}Installing iOS pods...${NC}"
  cd ios && pod install && cd ..
fi

# ─── Done ──────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}${BOLD}╔══════════════════════════════════════╗${NC}"
echo -e "${GREEN}${BOLD}║  ✅  Project '${APP_NAME}' is ready!   ${NC}"
echo -e "${GREEN}${BOLD}╚══════════════════════════════════════╝${NC}"
echo ""
echo -e "  ${BOLD}Next steps:${NC}"
echo -e "  cd ${GREEN}${APP_NAME}${NC}"
echo -e "  npm run android   ${BLUE}# or npm run ios${NC}"
echo ""
read -p "Press Enter to close..."
