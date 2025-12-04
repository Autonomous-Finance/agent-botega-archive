# 🤖 Agent Botega

![Status: Archived](https://img.shields.io/badge/Status-Archived-red?style=for-the-badge)
![License: MIT](https://img.shields.io/badge/License-MIT-blue?style=for-the-badge)
![Platform: AO](https://img.shields.io/badge/Platform-AO_Computer-black?style=for-the-badge)
![Language: Lua](https://img.shields.io/badge/Language-Lua%20%2F%20Teal-000080?style=for-the-badge)
![Tech: LLM](https://img.shields.io/badge/AI-LLM_Inference-orange?style=for-the-badge)

> ⚠️ **ARCHIVAL NOTICE**
>
> This project is now **archived**. It stands as a testament to early experiments in autonomous AI agents on the AO computer. It is no longer maintained or supported, but the code remains open for educational exploration and historical reference.

---

## ⚡ The Autonomous AI on the Permaweb

**Agent Botega** represents a leap forward in decentralized autonomous agents. Built on the **AO Computer** (Arweave), it is not just a script running on a server—it is a distributed, persistent organism living on the blockchain.

Unlike traditional bots, Botega was designed to think, remember, and act independently by coordinating a fleet of specialized processes. It demonstrates the power of **hyper-parallel computing** to run complex AI workflows entirely on-chain.

## 🚀 Why It's Cool

*   **Distributed Intelligence**: Botega isn't a single program. It's a swarm of processes (Memory, Inference, Core, Queue) communicating asynchronously.
*   **On-Chain LLMs**: Leverages the power of `llama.cpp` running directly inside AO processes to perform inference without centralized APIs.
*   **Semantic Memory**: Uses a vector database (`sqlite-vec`) to generate and query embeddings, giving the agent long-term semantic recall.
*   **Autonomous Monitoring**: Actively watches data streams (like social media or on-chain events), summarizes them, and decides when to react.

## 🧠 The "Brain" Architecture

The agent is composed of several distinct "organs" working in concert:

### 1. The Core (`agent-botega`)
The central nervous system. It makes high-level decisions, orchestrates the other components, and maintains the agent's personality and directives.

### 2. The Memory Bank (`embedding-db`)
A specialized vector database using `sqlite-vec`. It stores semantic embeddings of conversations and events, allowing the agent to "remember" context rather than just keywords.

### 3. The Creative Engine (`llm-inference-worker`)
A scalable pool of workers running Large Language Models. When the Core needs to write a tweet, answer a question, or analyze a sentiment, it dispatches a task to this pool.

### 4. The Sensory Input (`summarize-watchlist`)
A specialized module that ingests high-volume data streams, summarizes the noise, and forwards only relevant signals to the Core.

### 5. The Synapse (`message-queue`)
Ensures reliable, asynchronous communication between all parts of the system, handling the complexities of distributed state.

## 🛠️ Looking Under the Hood

While this project is archived, the architecture serves as a blueprint for building complex applications on AO.

### Technology Stack
*   **Language**: Lua (typed via [Teal](https://github.com/teal-language/tl))
*   **Platform**: [AO Computer](https://ao.arweave.dev/)
*   **AI Engine**: `node-llama-cpp` (custom bindings)
*   **Database**: `lsqlite3` + `sqlite-vec`

### Build & Explore

To explore the code or attempt a build:

```bash
# Install dependencies
npm install

# Compile the Lua/Teal sources
npm run build
```

*Deployment scripts and configuration files (`processes.yaml`) are included but neutralized for safety.*

## 👥 Attribution

Brought to you by **Autonomous Research**.

We build at the bleeding edge of decentralized AI and finance.

---

*Licensed under the [MIT License](LICENSE.md).*
