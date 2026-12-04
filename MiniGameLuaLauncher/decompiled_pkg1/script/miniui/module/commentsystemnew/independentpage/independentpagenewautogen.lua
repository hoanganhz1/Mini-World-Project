local IndependentPageNewAutoGen = Class("IndependentPageNewAutoGen", ClassList.MiniUICommonNodeClass)
local IndependentPageNewCtrl, IndependentPageNewModel, IndependentPageNewView = GetInst("MiniUIManager"):GetMVC("IndependentPageNewAutoGen")

function IndependentPageNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("IndependentPageNewAutoGen", {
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

function IndependentPageNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function IndependentPageNewAutoGen:onHide()
  self.ctrl:Reset()
end

function IndependentPageNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function IndependentPageNewCtrl:RegisterUIEvents()
end

function IndependentPageNewView:GetHandleNodes()
  self.widgets = {}
end
