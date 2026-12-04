local CustomAvatarAutoGen = Class("CustomAvatarAutoGen", ClassList.MiniUICommonNodeClass)
F12_RELOAD("CustomAvatarAutoGen")

local function handler(obj, method)
  return function(...)
    if method then
      return method(obj, ...)
    else
      return function()
        DebugCustomAvatarLog("error CustomAvatarAutoGen handler function is nil")
      end
    end
  end
end

function CustomAvatarAutoGen:init(param)
  DebugCustomAvatarLog("CustomAvatarAutoGen:init")
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CustomAvatarAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = true
end

function CustomAvatarAutoGen:onShow()
  DebugCustomAvatarLog("CustomAvatarAutoGen:onShow")
  self.ctrl:Refresh()
end

function CustomAvatarAutoGen:onHide()
  if self.ctrl then
    self.ctrl:Reset()
  end
end

function CustomAvatarAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CustomAvatarAutoGen:OnUpdate(dt)
  if self.ctrl.OnUpdate then
    self.ctrl:OnUpdate()
  end
end
