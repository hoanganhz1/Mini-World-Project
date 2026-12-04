if not SandboxClass then
  assert(false)
  return
end
local TriggerObjLibMgr = SandboxClass:Class("TriggerObjLibMgr")

function TriggerObjLibMgr:constructor(worldmgr, ismutil)
  local param = CTriggerObjLibManager:create(worldmgr, ismutil)
  self._mgr = TriggerObjLibMgr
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

function TriggerObjLibMgr:onDestructor()
  _G.TriggerObjLibMgr = nil
end
