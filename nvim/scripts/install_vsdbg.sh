#!/bin/bash

# Exit on error
set -e

echo "Installing Visual Studio Debugger (vsdbg) for .NET Core debugging..."

# Create directory for vsdbg
mkdir -p ~/.vsdbg

# Download and install vsdbg with better error handling
echo "Downloading vsdbg..."
if curl -sSL https://aka.ms/getvsdbgsh -o /tmp/getvsdbg.sh; then
    echo "Running vsdbg installer..."
    bash /tmp/getvsdbg.sh -r ~/.vsdbg -v latest
    
    # Verify installation
    if [ -f ~/.vsdbg/vsdbg ]; then
        echo "VS Debugger for .NET Core installed successfully to ~/.vsdbg"
        chmod +x ~/.vsdbg/vsdbg
    else
        echo "Error: vsdbg installation completed but vsdbg executable not found"
        exit 1
    fi
else
    echo "Error: Failed to download vsdbg installer"
    exit 1
fi 