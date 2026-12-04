local TerrainEditMineralSettingAutoGen = Class("TerrainEditMineralSettingAutoGen", ClassList.MiniUICommonNodeClass)
local TerrainEditMineralSettingCtrl, TerrainEditMineralSettingModel, TerrainEditMineralSettingView = GetInst("MiniUIManager"):GetMVC("TerrainEditMineralSettingAutoGen")

function TerrainEditMineralSettingAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TerrainEditMineralSettingAutoGen", {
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

function TerrainEditMineralSettingAutoGen:onShow()
  self.ctrl:Refresh()
end

function TerrainEditMineralSettingAutoGen:onHide()
  self.ctrl:Reset()
end

function TerrainEditMineralSettingAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TerrainEditMineralSettingCtrl:RegisterUIEvents()
end

function TerrainEditMineralSettingView:GetHandleNodes()
end
