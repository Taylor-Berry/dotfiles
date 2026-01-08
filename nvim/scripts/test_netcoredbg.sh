#!/bin/bash

# Make sure the executable is executable
echo "Making netcoredbg executable..."
chmod +x ~/.local/share/nvim/mason/packages/netcoredbg/netcoredbg

# Check if netcoredbg can run properly
echo "Testing netcoredbg directly..."
~/.local/share/nvim/mason/packages/netcoredbg/netcoredbg --version

# Check if running with VSCode args works
echo "Testing netcoredbg with VSCode args..."
~/.local/share/nvim/mason/packages/netcoredbg/netcoredbg --interpreter=vscode

echo "Testing netcoredbg environment..."
which dotnet
dotnet --list-sdks
dotnet --list-runtimes

echo "Done testing netcoredbg" 