if not SandboxClass then
  assert(false)
  return
end
local GraphicsManager = SandboxClass:Class("GraphicsManager")

function GraphicsManager:constructor()
  local param = GraphicsMgr:create()
  self._mgr = GraphicsManager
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

function GraphicsManager:onDestructor()
  _G.GraphicsManager = nil
end
