Deployment Steps:

1. Create a new wallet `npm run generate-wallet:main` and acquire `./secret/wallet-llm.json` 
2. Delete all `state*.yaml` files
3. Set `global-directory.lua` to the following:
```lua
package.preload["aoform.directory"] = function()
  return {
    ["main-llama-king"] = "placeholder1",
    ["main-petition-history"] = "placeholder2",
  }
end
```
4. `npm run deploy:main && npm run deploy:llm && npm run deploy:llm-worker`
5. `npm run deploy:main` once again to set up the full directory
6. `npm run aos:main` and run `Init()` function
