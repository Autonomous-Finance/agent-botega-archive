# Agent Botega

![Archived](https://img.shields.io/badge/status-archived-red)
![License](https://img.shields.io/badge/license-MIT-blue)

> **ARCHIVAL NOTICE**: This project is no longer maintained, supported, or updated. It is provided as-is for educational and historical purposes.

## Overview

Agent Botega is an autonomous AI agent built on the **AO** computer (Arweave). It leverages a distributed architecture to perform tasks such as:
- Monitoring and summarizing watchlists (e.g., social media or on-chain activity).
- Generating embeddings for semantic search.
- Running LLM inference via a worker pool.
- Managing state and interactions through a message queue.

## Architecture

The system is composed of several specialized processes:

- **Agent Core (`agent-botega`)**: The main orchestration logic.
- **Embedding DB (`embedding-db`)**: A vector database using `sqlite-vec` for storing and retrieving semantic data.
- **LLM Embedding (`llm-embedding`)**: Generates vector embeddings for text inputs.
- **LLM Inference (`llm-inference-worker`)**: A pool of workers running Llama models to generate text responses.
- **Message Queue (`message-queue`)**: Manages asynchronous communication between components.
- **Watchlist Summarizer (`summarize-watchlist`)**: Tracks and summarizes content from specific sources.

## Deployment & Usage

**Note**: This repository is archived. The following instructions are for reference purposes.

### Prerequisites
- Node.js
- Lua (with Teal)
- AO tools (`aoform`, etc.)

### Build

```bash
npm install
npm run build
```

### Configuration

1. Generate a wallet: `npm run generate-wallet:main` (creates `.secret/wallet.json`)
2. Update `global-directory.lua` with appropriate process IDs if deploying to an existing network, or leave as placeholders for a fresh deployment.

### Deployment

Deployment is managed via `aoform`. See `package.json` for specific scripts:

```bash
# Deploy main components
npm run deploy:main

# Deploy LLM components
npm run deploy:llm
```

## Attribution

Developed by **Autonomous Research**.

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE.md) file for details.
