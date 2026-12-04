local TeachingMessageAutoGen = Class("TeachingMessageAutoGen", ClassList.MiniUICommonNodeClass)
local TeachingMessageCtrl, TeachingMessageModel, TeachingMessageView = GetInst("MiniUIManager"):GetMVC("TeachingMessageAutoGen")

function TeachingMessageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeachingMessageAutoGen", {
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

function TeachingMessageAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeachingMessageAutoGen:onHide()
  self.ctrl:Reset()
end

function TeachingMessageAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeachingMessageCtrl:RegisterUIEvents()
end

function TeachingMessageView:GetHandleNodes()
end
