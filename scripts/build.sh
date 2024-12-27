#!/bin/bash
set +e

if [[ "$(uname)" == "Linux" ]]; then
    BIN_PATH="$HOME/.luarocks/bin"
else
    BIN_PATH="/opt/homebrew/bin"
fi

# GENERATE LUA in /build-lua
mkdir -p ./build
mkdir -p ./build-lua
cp -r src/embedding-db ./build-lua
cp -r src/message-queue ./build-lua
cp -r src/summarize-watchlist ./build-lua

# build teal
cyan build -u

cd build-lua

amalg.lua -s agent-botega/main.lua -o ../build/agent-botega.lua \
    agent-botega.main agent-botega.workers


amalg.lua -s embedding-db/main.lua -o ../build/embedding-db.lua \
    embedding-db.db.sqlschema embedding-db.db.utils \
    embedding-db.handlers embedding-db.queries

amalg.lua -s message-queue/main.lua -o ../build/message-queue.lua \
    message-queue.db.sqlschema message-queue.db.utils \
    message-queue.handlers


amalg.lua -s summarize-watchlist/main.lua -o ../build/summarize-watchlist.lua \
    summarize-watchlist.handlers

amalg.lua -s llm-embedding/main.lua -o ../build/llm-embedding.lua \
    llm-embedding.const

amalg.lua -s llm-inference-worker/main.lua -o ../build/llm-inference-worker.lua \
    utils.patch-reply

amalg.lua -s llm-inference-mock-worker/main.lua -o ../build/llm-inference-mock-worker.lua \
    utils.patch-reply

# FINAL RESULT is build/main.lua