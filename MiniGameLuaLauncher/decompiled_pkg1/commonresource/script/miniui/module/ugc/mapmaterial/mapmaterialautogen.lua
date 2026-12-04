local MapMaterialAutoGen = Class("MapMaterialAutoGen", ClassList.MiniUICommonNodeClass)
local MapMaterialCtrl, MapMaterialModel, MapMaterialView = GetInst("MiniUIManager"):GetMVC("MapMaterialAutoGen")

function MapMaterialAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapMaterialAutoGen", {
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

function MapMaterialAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapMaterialAutoGen:onHide()
  self.ctrl:Reset()
end

function MapMaterialAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapMaterialCtrl:RegisterUIEvents()
end

function MapMaterialView:GetHandleNodes()
end
