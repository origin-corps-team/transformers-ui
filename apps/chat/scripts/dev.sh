#!/bin/bash

# Development script for transformers-ui
#
# This script starts the transformers-ui development servers (Storybook and Vite).
# Note: You need to start transformers-server separately.
#
# Usage:
#   bash scripts/dev.sh
#   npm run dev

cd ../../../

# Ensure node_modules are installed
if [ ! -d "ui/apps/chat/node_modules" ]; then
    echo "📦 Installing npm dependencies..."
    cd ui/apps/chat && npm ci && cd ../../../
fi

# Check and install git hooks if missing
check_and_install_hooks() {
    local hooks_missing=false

    # Check for required hooks
    if [ ! -f ".git/hooks/pre-commit" ] || [ ! -f ".git/hooks/pre-push" ]; then
        hooks_missing=true
    fi

    if [ "$hooks_missing" = true ]; then
        echo "🔧 Git hooks missing, installing them..."
        if bash "$(dirname "$0")/git-hooks/install.sh"; then
            echo "✅ Git hooks installed successfully"
        else
            echo "⚠️  Failed to install git hooks, continuing anyway..."
        fi
    else
        echo "✅ Git hooks already installed"
    fi
}

# Install git hooks if needed
check_and_install_hooks

# Cleanup function
cleanup() {
    echo "🧹 Cleaning up..."
    exit
}

# Set up signal handlers
trap cleanup SIGINT SIGTERM

echo "🚀 Starting development servers..."
echo "📝 Note: Make sure to start transformers-server separately if needed"
cd ui/apps/chat
# Use --insecure-http-parser to handle malformed HTTP responses from transformers-server
# (some responses have both Content-Length and Transfer-Encoding headers)
storybook dev -p 6006 --ci & NODE_OPTIONS="--insecure-http-parser" vite dev --host 0.0.0.0 &

# Wait for all background processes
wait
