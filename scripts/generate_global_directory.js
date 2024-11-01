import fs from 'node:fs';
import yaml from 'js-yaml';

const stateFiles = {
  'main': 'state.yaml',
  'llm': 'state-processes-llm.yaml',
  'llm-worker': 'state-processes-llm-worker.yaml',
}

async function main() {
  let directoryLuaSrc = `package.preload["aoform.directory"] = function()
  return {
`;
  
  for (const [stateName, stateFile] of Object.entries(stateFiles)) {
    if (!fs.existsSync(`./${stateFile}`)) {
      continue;
    }
    const stateData = yaml.load(fs.readFileSync(`./${stateFile}`, 'utf8'));
    for (const [processName, processData] of Object.entries(stateData)) {
      directoryLuaSrc += `    ['${stateName}-${processName}'] = '${processData.processId}',\n`;
    }
  }

  directoryLuaSrc += `  }
end
`;

  fs.writeFileSync('./global-directory.lua', directoryLuaSrc);
}

main().catch(console.error);