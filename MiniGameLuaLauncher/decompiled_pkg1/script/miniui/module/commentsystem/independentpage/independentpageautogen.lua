local IndependentPageAutoGen = Class("IndependentPageAutoGen", ClassList.MiniUICommonNodeClass)
local IndependentPageCtrl, IndependentPageModel, IndependentPageView = GetInst("MiniUIManager"):GetMVC("IndependentPageAutoGen")

function IndependentPageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IndependentPageAutoGen", {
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

function IndependentPageAutoGen:onShow()
  self.ctrl:Refresh()
end

function IndependentPageAutoGen:onHide()
  self.ctrl:Reset()
end

function IndependentPageAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IndependentPageCtrl:RegisterUIEvents()
end

function IndependentPageView:GetHandleNodes()
  self.widgets = {}
end
