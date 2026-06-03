#!/bin/bash

# Arabic Fonts Auto-Setup Script
# This script downloads the required fonts for the Flutter project

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}==================================${NC}"
echo -e "${YELLOW}Arabic Fonts Setup Script${NC}"
echo -e "${YELLOW}==================================${NC}"

FONTS_DIR="assets/fonts"

# Check if fonts directory exists
if [ ! -d "$FONTS_DIR" ]; then
    echo -e "${RED}Error: $FONTS_DIR directory not found!${NC}"
    echo "Please run this script from the Flutter project root directory."
    exit 1
fi

echo -e "${GREEN}Fonts directory found: $FONTS_DIR${NC}"
echo "Downloading fonts from Google Fonts..."

# Create temporary directory
TEMP_DIR=$(mktemp -d)
echo -e "${GREEN}Using temp directory: $TEMP_DIR${NC}"

# Function to download font
download_font() {
    local font_name=$1
    local font_url=$2
    
    echo -e "${YELLOW}Downloading $font_name...${NC}"
    
    cd "$TEMP_DIR"
    
    # Use curl to download
    if command -v curl &> /dev/null; then
        curl -L "$font_url" -o "${font_name}.zip"
    elif command -v wget &> /dev/null; then
        wget "$font_url" -O "${font_name}.zip"
    else
        echo -e "${RED}Error: Neither curl nor wget found. Please install one of them.${NC}"
        exit 1
    fi
    
    # Extract zip
    unzip -q "${font_name}.zip"
    
    # Copy fonts to project
    cp -v *.ttf "../../$FONTS_DIR/" 2>/dev/null || true
    
    # Cleanup
    rm -f *.ttf *.zip
    cd - > /dev/null
}

# Download Cairo font (note: you might need to adjust the URL)
echo -e "${YELLOW}Note: Automated download from Google Fonts API is complex.${NC}"
echo -e "${YELLOW}Please manually download fonts from:${NC}"
echo -e "${GREEN}  Cairo: https://fonts.google.com/download?family=Cairo${NC}"
echo -e "${GREEN}  Poppins: https://fonts.google.com/download?family=Poppins${NC}"
echo ""
echo "After downloading:"
echo "1. Extract the ZIP files"
echo "2. Copy the .ttf files to: $FONTS_DIR/"
echo ""
echo "Expected files:"
echo "  - assets/fonts/Cairo-Regular.ttf"
echo "  - assets/fonts/Cairo-Bold.ttf"
echo "  - assets/fonts/Cairo-SemiBold.ttf"
echo "  - assets/fonts/Poppins-Regular.ttf"
echo "  - assets/fonts/Poppins-Bold.ttf"
echo ""
echo "Then run:"
echo "  flutter pub get"
echo "  flutter run"

# Cleanup temp directory
rm -rf "$TEMP_DIR"

echo -e "${GREEN}Setup instructions displayed!${NC}"
