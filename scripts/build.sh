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
    utils.worker-pool \
    llama-king.chat llama-king.const llama-king.handlers llama-king.parse llama-king.petition-grade llama-king.petition-response llama-king.petition-uniqueness llama-king.types \

amalg.lua -s text-history/main.lua -o ../build/text-history.lua \
    text-history.const text-history.database text-history.handlers text-history.parse text-history.types

amalg.lua -s llm-embedding/main.lua -o ../build/llm-embedding.lua \
    llm-embedding.const

amalg.lua -s llm-inference-worker/main.lua -o ../build/llm-inference-worker.lua \
    utils.patch-reply \
    llm-inference-worker.const

# FINAL RESULT is build/main.lua