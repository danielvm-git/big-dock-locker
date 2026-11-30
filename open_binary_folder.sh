#!/bin/bash

# Find the debug binary path
BINARY_PATH=$(find .build -name DockLocker -type f -perm +111 | grep "debug/DockLocker" | head -n 1)

if [ -n "$BINARY_PATH" ]; then
    BINARY_DIR=$(dirname "$BINARY_PATH")
    echo "Opening folder: $BINARY_DIR"
    open "$BINARY_DIR"
    echo "--------------------------------------------------------"
    echo "1. In the Finder window that just opened, look for 'DockLocker'."
    echo "2. If you don't see anything, press Cmd + Shift + . (dot) to show hidden files."
    echo "3. Drag the 'DockLocker' file into your Accessibility settings list."
    echo "--------------------------------------------------------"
else
    echo "Binary not found. Please run ./run.sh first to build the project."
fi
