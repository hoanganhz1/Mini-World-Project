if not SandboxClass then
  assert(false)
  return
end
local MapConvertManager = SandboxClass:Class("MapConvertManager")

function MapConvertManager:constructor()
  local param = MapConvertMgr:GetInstancePtr()
  self._mgr = MapConvertManager
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local cmgr = param
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
end

function MapConvertManager:onDestructor()
  _G.MapConvertManager = nil
end
