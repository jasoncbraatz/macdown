#!/bin/bash
#
# DARWIN-SETUP.sh — mdeditor development environment configuration
#
# Sets up the macOS development environment for building mdeditor from our fork.
# Configures environment variables, paths, and aliases for efficient development.
#
# Usage:
#   source DARWIN-SETUP.sh
#   # Or add to ~/.zshrc or ~/.bash_profile:
#   # source ~/Desktop/downloads/strike-zone/1216089018004712/mdeditor/DARWIN-SETUP.sh
#

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}═══ mdeditor Darwin Development Setup ═══${NC}"

# ============================================================================
# 1. REPOSITORY PATH
# ============================================================================

MDEDITOR_REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
echo -e "${GREEN}✓${NC} Repository: $MDEDITOR_REPO"

# ============================================================================
# 2. XCODE TOOLCHAIN PATHS
# ============================================================================

# Verify Xcode Command Line Tools are installed
if ! xcode-select --print-path > /dev/null 2>&1; then
    echo -e "${RED}✗ Xcode Command Line Tools not found${NC}"
    echo "  Install with: xcode-select --install"
    exit 1
fi

XCODE_PATH=$(xcode-select --print-path)
echo -e "${GREEN}✓${NC} Xcode toolchain: $XCODE_PATH"

# Verify FULL Xcode.app — CocoaPods + xcodebuild need it (CLT alone is not enough).
XCODE_APP=""
for candidate in /Applications/Xcode.app /Applications/Xcode-beta.app; do
    [ -d "$candidate" ] && XCODE_APP="$candidate" && break
done
if [ -z "$XCODE_APP" ]; then
    echo -e "${YELLOW}!${NC} Full Xcode.app NOT installed (only CLT detected)."
    echo "    Required for mdeditor-build/test. Install via Mac App Store, then run:"
    echo "      sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer"
    echo "      sudo xcodebuild -license accept"
    echo "      sudo xcodebuild -runFirstLaunch"
    echo "    Re-source this script after install."
else
    echo -e "${GREEN}✓${NC} Xcode.app: $XCODE_APP"
    if [ "$XCODE_PATH" != "$XCODE_APP/Contents/Developer" ]; then
        echo -e "${YELLOW}!${NC} xcode-select points at CLT, not Xcode.app. Switch with:"
        echo "      sudo xcode-select --switch $XCODE_APP/Contents/Developer"
    fi
fi

# ============================================================================
# 3. BUILD OUTPUT PATHS
# ============================================================================

MDEDITOR_BUILD="$MDEDITOR_REPO/build/Release"
MDEDITOR_BUNDLE="$MDEDITOR_BUILD/mdeditor.app"
MDEDITOR_EXECUTABLE="$MDEDITOR_BUNDLE/Contents/MacOS/mdeditor"

# ============================================================================
# 4. COCOAPODS SETUP
# ============================================================================

# Check if Bundler is available
if ! command -v bundle &> /dev/null; then
    echo -e "${RED}✗ Bundler not found${NC}"
    echo "  Install with: sudo gem install bundler"
    exit 1
fi

echo -e "${GREEN}✓${NC} Bundler available"

# Function to run pod via bundler (from repo)
mdeditor_pod() {
    (cd "$MDEDITOR_REPO" && bundle exec pod "$@")
}

# ============================================================================
# 5. ENVIRONMENT VARIABLES
# ============================================================================

# Export for use in subshells
export MDEDITOR_REPO
export XCODE_PATH
export MDEDITOR_BUILD
export MDEDITOR_BUNDLE
export MDEDITOR_EXECUTABLE
export DEVELOPER_DIR="$XCODE_PATH"

echo -e "${GREEN}✓${NC} Environment variables set"

# ============================================================================
# 6. SHELL ALIASES & FUNCTIONS
# ============================================================================

# Build mdeditor
mdeditor-build() {
    echo -e "${YELLOW}Building mdeditor...${NC}"
    cd "$MDEDITOR_REPO"

    # Install pods if needed
    if [ ! -d "Pods" ]; then
        echo -e "${YELLOW}Installing CocoaPods dependencies...${NC}"
        mdeditor_pod install
    fi

    # Build
    xcodebuild \
        -workspace mdeditor.xcworkspace \
        -scheme mdeditor \
        -configuration Release \
        -derivedDataPath build \
        build

    echo -e "${GREEN}✓ Build complete: $MDEDITOR_BUNDLE${NC}"
}

# Clean build
mdeditor-clean() {
    echo -e "${YELLOW}Cleaning build artifacts...${NC}"
    cd "$MDEDITOR_REPO"
    xcodebuild clean
    rm -rf build/
    echo -e "${GREEN}✓ Clean complete${NC}"
}

# Launch built app
mdeditor-run() {
    if [ ! -d "$MDEDITOR_BUNDLE" ]; then
        echo -e "${RED}✗ Build not found at $MDEDITOR_BUNDLE${NC}"
        echo "  Run 'mdeditor-build' first"
        return 1
    fi

    echo -e "${YELLOW}Launching mdeditor...${NC}"
    open -a "$MDEDITOR_BUNDLE"
}

# Run tests
mdeditor-test() {
    echo -e "${YELLOW}Running tests...${NC}"
    cd "$MDEDITOR_REPO"

    xcodebuild \
        -workspace mdeditor.xcworkspace \
        -scheme mdeditorTests \
        -configuration Debug \
        -derivedDataPath build \
        test
}

# Install development dependencies
mdeditor-deps() {
    echo -e "${YELLOW}Installing dependencies...${NC}"
    cd "$MDEDITOR_REPO"
    bundle install --deployment
    mdeditor_pod install
    echo -e "${GREEN}✓ Dependencies installed${NC}"
}

# Print setup summary
mdeditor-info() {
    cat <<EOF

${GREEN}mdeditor Development Environment${NC}

Repository:     $MDEDITOR_REPO
Build Output:   $MDEDITOR_BUILD
Bundle:         $MDEDITOR_BUNDLE
Xcode:          $XCODE_PATH

${YELLOW}Available Commands:${NC}

  mdeditor-deps      Install all dependencies (CocoaPods, Bundler)
  mdeditor-build     Build mdeditor in Release mode
  mdeditor-clean     Clean build artifacts
  mdeditor-run       Launch the built application
  mdeditor-test      Run test suite
  mdeditor-info      Show this information

  mdeditor_pod       Run pod commands (e.g., mdeditor_pod install)

${YELLOW}Example Workflow:${NC}

  mdeditor-deps      # Install dependencies (one-time)
  mdeditor-build     # Build the app
  mdeditor-run       # Launch to test
  mdeditor-test      # Run tests

  # Make changes to source code...
  mdeditor-build     # Rebuild
  mdeditor-run       # Test changes

${YELLOW}Troubleshooting:${NC}

  • CocoaPods install fails:
    Try: mdeditor_pod install --repo-update

  • Build fails with missing framework:
    Try: mdeditor-clean && mdeditor-deps && mdeditor-build

  • Tests fail to find headers:
    Try: xcodebuild -workspace mdeditor.xcworkspace -scheme mdeditor build-for-testing

EOF
}

# ============================================================================
# 7. INITIALIZATION OUTPUT
# ============================================================================

echo -e "${GREEN}✓${NC} Environment configured successfully"
echo ""
echo "Run ${YELLOW}mdeditor-info${NC} to see available commands."

# Export functions for use in subshells
export -f mdeditor-build
export -f mdeditor-clean
export -f mdeditor-run
export -f mdeditor-test
export -f mdeditor-deps
export -f mdeditor-info
export -f mdeditor_pod
