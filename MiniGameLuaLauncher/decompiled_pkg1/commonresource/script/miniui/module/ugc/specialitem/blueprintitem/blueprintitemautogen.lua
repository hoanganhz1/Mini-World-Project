local BlueprintItemAutoGen = Class("BlueprintItemAutoGen", ClassList.MiniUICommonNodeClass)
local BlueprintItemCtrl, BlueprintItemModel, BlueprintItemView = GetInst("MiniUIManager"):GetMVC("BlueprintItemAutoGen")

function BlueprintItemAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BlueprintItemAutoGen", {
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

function BlueprintItemAutoGen:onShow()
  self.ctrl:Refresh()
end

function BlueprintItemAutoGen:onHide()
  self.ctrl:Reset()
end

function BlueprintItemAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BlueprintItemCtrl:RegisterUIEvents()
end

function BlueprintItemView:GetHandleNodes()
end
