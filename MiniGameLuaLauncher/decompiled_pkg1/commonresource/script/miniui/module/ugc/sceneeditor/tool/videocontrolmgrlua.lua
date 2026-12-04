if not SandboxClass then
  assert(false)
  return
end
local VideoControlMgrLua = SandboxClass:Class("VideoControlMgrLua")

function VideoControlMgrLua:constructor()
  local param = VideoControlMgr:getSingleton()
  self._mgr = VideoControlMgrLua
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

function VideoControlMgrLua:onDestructor()
  _G.VideoControlMgrLua = nil
end

function VideoControlMgrLua:PlayInGLoader(gloader, filename, objectid, loop)
  if string.sub(filename, 1, 5) ~= "data/" and not DisplayBoard_IsVideoLinkEnable(filename) then
    ShowGameTips(GetS(14554))
    return
  end
  local temploader = tolua.cast(gloader, "fairygui::GLoader")
  if loop == nil then
    loop = true
  end
  if self.PlayVideoInGLoader then
    self:PlayVideoInGLoader(filename, temploader, objectid, loop)
  end
end

_G.VideoControlMgrLua = SandboxClass.VideoControlMgrLua:new()
