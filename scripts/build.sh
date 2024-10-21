#!/bin/bash

if [[ "$(uname)" == "Linux" ]]; then
    BIN_PATH="$HOME/.luarocks/bin"
else
    BIN_PATH="/opt/homebrew/bin"
fi

# GENERATE LUA in /build-lua
mkdir -p ./build
mkdir -p ./build-lua

# build teal
cyan build -u

cd build-lua

amalg.lua -s llama-king/main.lua -o ../build/llama-king.lua \
    llama-king.const llama-king.parse llama-king.index llama-king.subprocess llama-king.handlers \

amalg.lua -s petition-history/main.lua -o ../build/petition-history.lua \
    utils.bint utils.tl-utils \
    subscribable.subscribable \
    petition-history.const petition-history.handlers petition-history.ledger petition-history.parse petition-history.subscription petition-history.tokenconfig petition-history.transfer

# FINAL RESULT is build/main.lua