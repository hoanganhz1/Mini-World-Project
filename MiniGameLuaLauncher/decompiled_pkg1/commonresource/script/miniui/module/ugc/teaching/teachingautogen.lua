local TeachingAutoGen = Class("TeachingAutoGen", ClassList.MiniUICommonNodeClass)
local TeachingCtrl, TeachingModel, TeachingView = GetInst("MiniUIManager"):GetMVC("TeachingAutoGen")

function TeachingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TeachingAutoGen", {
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

function TeachingAutoGen:onShow()
  self.ctrl:Refresh()
end

function TeachingAutoGen:onHide()
  self.ctrl:Reset()
end

function TeachingAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TeachingCtrl:RegisterUIEvents()
end

function TeachingView:GetHandleNodes()
end
