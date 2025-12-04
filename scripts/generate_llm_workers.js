import fs from 'node:fs';
import yaml from 'js-yaml';

const workerTypes = ['response', 'grade']
const workerCount = 10;
const processFile = 'processes-llm-worker.yaml'

async function main() {
  const workers = []
  for (const workerType of workerTypes) {
    for (let i = 1; i <= workerCount; i++) {
      workers.push({
        name: `${workerType}-${i}`,
        file: 'build/llm-inference-worker.lua',
        resetModules: false,
        prerun: 'global-directory.lua',
        scheduler: 'SCHEDULER_PROCESS_ID',
        // module: 'BlucTh6AJQvcbhNPa1t1UpNgHTM7UEmR0czYdAdCxXg', // Old Llama Module
        module: 'yyghqOorzZZxuEaILaBVVt2BHkZoujCTxKj-_atX0SE', // Old Llama Module (Patched memory issue)
        // module: '7eiZkMWDUQmY1SBIpumzYR5_XhVMbnjmA27Xbyt4QxU', // New Llama Module (aos main)
        tags: [
          {
            name: 'Name',
            value: `llm-worker-${workerType}-${i}`
          },
          {
            name: 'Authority',
            value: 'AUTHORITY_WALLET_ADDRESS'
          }
        ]
      })
    }
  }

  fs.writeFileSync(processFile, yaml.dump(workers));
}

main().catch(console.error);
