global record WorkerPool
  id: string

  workers: {string}
  workerAvailablility: {string:boolean}
  
  waitAllAvailable: function(self: WorkerPool): nil
  getOrWaitAvailable: function(self: WorkerPool): string

  __index: any
end

local function newmodule(pool_id: string, worker_list: {string}): WorkerPool
  local worker_pool = {} as WorkerPool
  worker_pool.__index = worker_pool

  -- calculate id based on worker_list?
  worker_pool.id = pool_id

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

  local function isWorkerReadyMessage(msg: Message): boolean
    return Handlers.utils.hasMatchingTag("Action", "Worker-Pool.Ready")(msg)
      and isWorker(msg.From)
  end

  function worker_pool.getOrWaitAvailable(self: WorkerPool): string
    for worker, available in pairs(self.workerAvailablility) do
      if available then
        print("Worker-Pool " .. worker_pool.id .. ": GotAvailable " .. worker)
        self.workerAvailablility[worker] = false
        return worker
      end
    end
    print("Worker-Pool " .. worker_pool.id .. ": Waiting...")
    local res = Handlers.receive(isWorkerReadyMessage)
    print("Worker-Pool " .. worker_pool.id .. ": GotReady " .. res.From)
    return res.From
  end

  function worker_pool.waitAllAvailable(self: WorkerPool): nil
    while true do
      local allAvailable = true
      for worker, available in pairs(self.workerAvailablility) do
        if not available then
          allAvailable = false
          break
        end
        print("Worker-Pool " .. worker_pool.id .. ": Available " .. worker)
      end
      if allAvailable then
        break
      end
      print("Worker-Pool " .. worker_pool.id .. ": Waiting...")
      local res = Handlers.receive(isWorkerReadyMessage)
      self.workerAvailablility[res.From] = true
    end
    print("Worker-Pool " .. worker_pool.id .. ": AllAvailable")
  end

  Handlers.add(
    "Worker-Pool.Ready#Catch-" .. worker_pool.id,
    isWorkerReadyMessage,
    function(msg: Message)
      print("Worker-Pool.Ready#Catch-" .. worker_pool.id .. ": resetting " .. msg.From)
      worker_pool.workerAvailablility[msg.From] = true
    end
  )

  return worker_pool
end

return newmodule
