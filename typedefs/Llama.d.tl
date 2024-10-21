global type LlamaType = record 
  load: function(path: string): boolean
  embed: function(text: string): string
  setPrompt: function(prompt: string): boolean
  add: function(name: string): boolean
  run: function(tokens: number): string
  next: function(): string
end

return LlamaType