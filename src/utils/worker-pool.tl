global record WorkerPool
  workers: {string}
  workerAvailablility: {string:boolean}
  
  waitAllAvailable: function(self: WorkerPool): nil
  getOrWaitAvailable: function(self: WorkerPool): string

  __index: any
end

local function newmodule(worker_list: {string}): WorkerPool
  local worker_pool = {} as WorkerPool
  worker_pool.__index = worker_pool

  worker_pool.workers = worker_list
  worker_pool.workerAvailablility = {}
  for _, worker in ipairs(worker_list) do
    worker_pool.workerAvailablility[worker] = true
  end

  local function isWorker(id: string): boolean
    for _, worker in ipairs(worker_list) do
      if worker == id then
        return true
      end
    end
    return false
  end

  function worker_pool.getOrWaitAvailable(self: WorkerPool): string
    for worker, available in pairs(self.workerAvailablility) do
      if available then
        self.workerAvailablility[worker] = false
        return worker
      end
    end
    local res = Handlers.receive(
      function(msg: Message): boolean
        return isWorker(msg.From)
      end
    )
    return res.From
  end

  function worker_pool.waitAllAvailable(self: WorkerPool): nil
    while true do
      local allAvailable = true
      for _, available in pairs(self.workerAvailablility) do
        allAvailable = allAvailable and available
      end
      if allAvailable then
        return
      end
      local res = Handlers.receive(
        function(msg: Message): boolean
          return isWorker(msg.From)
        end
      )
      self.workerAvailablility[res.From] = true
    end
  end

  Handlers.add(
    "Worker-Pool.Ready",
    function(msg: Message): boolean
      return isWorker(msg.From)
    end,
    function(msg: Message)
      worker_pool.workerAvailablility[msg.From] = true
    end
  )

  return worker_pool
end

return newmodule
