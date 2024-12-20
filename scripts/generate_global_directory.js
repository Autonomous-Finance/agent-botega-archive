import fs from 'node:fs';
import yaml from 'js-yaml';

const stateFiles = {
  'main': 'state.yaml',
  'llm': 'state-processes-llm.yaml',
  'embedding': 'state-processes-embedding.yaml',
  'llm-mock': 'state-processes-llm-mock.yaml',
}

async function main() {
  let directoryLuaSrc = `package.preload["aoform.directory"] = function()
  return {
`;

  const processEntries = new Map();

  for (const [stateName, stateFile] of Object.entries(stateFiles)) {
    if (!fs.existsSync(`./${stateFile}`)) {
      continue;
    }
    const stateData = yaml.load(fs.readFileSync(`./${stateFile}`, 'utf8'));
    for (const [processName, processData] of Object.entries(stateData)) {
      // For llm-mock, use the same key as llm to merge them
      const key = stateName === 'llm-mock' ? `llm-${processName}` : `${stateName}-${processName}`;
      processEntries.set(key, processData.processId);
    }
  }

  // Sort entries for consistent output
  const sortedEntries = Array.from(processEntries.entries()).sort();
  for (const [key, processId] of sortedEntries) {
    directoryLuaSrc += `    ['${key}'] = '${processId}',\n`;
  }

  directoryLuaSrc += `  }
end
`;

  fs.writeFileSync('./global-directory.lua', directoryLuaSrc);
}

main().catch(console.error);