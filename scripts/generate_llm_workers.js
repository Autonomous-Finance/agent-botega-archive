import fs from 'node:fs';
import yaml from 'js-yaml';

const workerTypes = ['response', 'grade']
const workerCount = 1;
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
        scheduler: '_GQ33BkPtZrqxA84vM8Zk-N2aO0toNNu_C-l-rawrBA',
        // Old Llama Module
        module: 'BlucTh6AJQvcbhNPa1t1UpNgHTM7UEmR0czYdAdCxXg',
        // // New Llama Module
        // module: '7eiZkMWDUQmY1SBIpumzYR5_XhVMbnjmA27Xbyt4QxU',
        tags: [
          {
            name: 'Name',
            value: `llm-worker-${workerType}-${i}`
          },
          {
            name: 'Authority',
            value: 'fcoN_xJeisVsPXA-trzVAuIiqO3ydLQxM-L4XbrQKzY'
          }
        ]
      })
    }
  }

  fs.writeFileSync(processFile, yaml.dump(workers));
}

main().catch(console.error);
