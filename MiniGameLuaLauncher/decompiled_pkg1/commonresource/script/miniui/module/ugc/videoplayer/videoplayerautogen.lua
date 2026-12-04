local VideoplayerAutoGen = Class("VideoplayerAutoGen", ClassList.MiniUICommonNodeClass)
local VideoplayerCtrl, VideoplayerModel, VideoplayerView = GetInst("MiniUIManager"):GetMVC("VideoplayerAutoGen")

function VideoplayerAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VideoplayerAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function VideoplayerAutoGen:onShow()
  self.ctrl:Refresh()
end

function VideoplayerAutoGen:onHide()
  self.ctrl:Reset()
end

function VideoplayerAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VideoplayerCtrl:RegisterUIEvents()
end

function VideoplayerView:GetHandleNodes()
end
