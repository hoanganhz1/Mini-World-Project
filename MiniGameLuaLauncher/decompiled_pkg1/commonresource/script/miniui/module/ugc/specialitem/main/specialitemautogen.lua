local SpecialItemAutoGen = Class("SpecialItemAutoGen", ClassList.MiniUICommonNodeClass)
local SpecialItemCtrl, SpecialItemModel, SpecialItemView = GetInst("MiniUIManager"):GetMVC("SpecialItemAutoGen")

function SpecialItemAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SpecialItemAutoGen", {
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

function SpecialItemAutoGen:onShow()
  self.ctrl:Refresh()
end

function SpecialItemAutoGen:onHide()
  self.ctrl:Reset()
end

function SpecialItemAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SpecialItemCtrl:RegisterUIEvents()
end

function SpecialItemView:GetHandleNodes()
end
