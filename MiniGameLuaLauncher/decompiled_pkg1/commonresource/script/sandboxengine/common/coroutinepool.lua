local table = _G.table
local coroutine = _G.coroutine
local type = _G.type
local unpack = _G.unpack
local MAX_CASHE_COUNT = 511
local __private = {}
CoroutinePool = ClassNative("CoroutinePool")

function CoroutinePool:ctor()
  self.m_pool = {}
end

function CoroutinePool:Create(f)
  local co = table.remove(self.m_pool)
  if co == nil then
    co = coroutine.create(function(...)
      local r = __private.pack(self, f(...))
      while true do
        f = nil
        local index = #self.m_pool + 1
        index = index < MAX_CASHE_COUNT and index or MAX_CASHE_COUNT
        self.m_pool[index] = co
        f = coroutine.yield(unpack(r))
        while type(f) ~= "function" do
          print("error:tasker is over")
          f = coroutine.yield()
        end
        r = __private.pack(self, f(coroutine.yield()))
      end
    end)
  else
    coroutine.resume(co, f)
  end
  return co
end

function CoroutinePool:Clear()
  self.m_pool = {}
end

function __private:pack(...)
  return {
    ...
  }
end

gCoroutinePool = CoroutinePool.new()
