#!/bin/bash
# MaHarmonium — one-time setup

set -e

echo "Setting up MaHarmonium..."

# Create Python venv and install pybooklid for lid sensor support
python3 -m venv .venv
source .venv/bin/activate
pip install pybooklid --quiet

echo ""
echo "Done. To run:"
echo "  swift run MaHarmonium"
echo ""
echo "Note: On first launch macOS may block the app."
echo "Go to System Settings → Privacy & Security → Allow Anyway."
