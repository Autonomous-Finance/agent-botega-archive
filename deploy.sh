#/bin/zsh

npm run generate-wallet:main

rm state.yaml
rm state-processes-*.yaml

rm global-directory.lua
cp global-directory.lua.base global-directory.lua

npm run deploy:main
npm run deploy:llm
npm run deploy:main

echo "now, run 'npm run aos:main Agent-Process' and execute 'Init()'"
