if not SandboxClass then
  assert(false)
  return
end
local super = setmetatable({}, {
  __index = function(t, k)
    local v = MNSandbox.Object[k]
    if not v then
      return nil
    end
    if type(v) == "function" then
      return function(u, ...)
        local sandboxobj = u._sandboxobj
        if sandboxobj then
          return v(sandboxobj, ...)
        end
      end
    end
    return v
  end,
  __newindex = function(t, k, v)
  end
})
local SandboxLuaObject = SandboxClass:Class("SandboxLuaObject", super)

function SandboxLuaObject:constructor()
  self._sandboxobj = MNSandbox.Object:new()
  self._sandboxobj:Init()
end

function SandboxLuaObject:destructor()
  if self._sandboxobj then
    self._sandboxobj:Release()
    self._sandboxobj = nil
  end
end
