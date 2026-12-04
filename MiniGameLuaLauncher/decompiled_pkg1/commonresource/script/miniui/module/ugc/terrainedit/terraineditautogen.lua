local TerrainEditAutoGen = Class("TerrainEditAutoGen", ClassList.MiniUICommonNodeClass)
local TerrainEditCtrl, TerrainEditModel, TerrainEditView = GetInst("MiniUIManager"):GetMVC("TerrainEditAutoGen")

function TerrainEditAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TerrainEditAutoGen", {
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

function TerrainEditAutoGen:onShow()
  self.ctrl:Refresh()
end

function TerrainEditAutoGen:onHide()
  self.ctrl:Reset()
end

function TerrainEditAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TerrainEditCtrl:RegisterUIEvents()
end

function TerrainEditView:GetHandleNodes()
end
