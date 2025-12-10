#!/bin/bash

# Add flutterfire to PATH
export PATH="$PATH:$HOME/.pub-cache/bin"

# Run flutterfire configure interactively
echo "Running flutterfire configure..."
echo "You'll be prompted to select a Firebase project from your 11 available projects."
echo "Or you can create a new one."
echo ""

flutterfire configure

echo ""
echo "Firebase configuration complete!"
echo "Check if firebase_options.dart was created in lib/"

