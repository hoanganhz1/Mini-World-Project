local ModFileManager = SandboxClass:Class("ModFileManager")

function ModFileManager:constructor(param)
  self._cptr = param
  setmetatable(self, {
    __index = function(t, k)
      local cmgr = self._cptr
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      end
    end
  })
end
