local VehicleAssemblyTipsAutoGen = Class("VehicleAssemblyTipsAutoGen", ClassList.MiniUICommonNodeClass)
local VehicleAssemblyTipsCtrl, VehicleAssemblyTipsModel, VehicleAssemblyTipsView = GetInst("MiniUIManager"):GetMVC("VehicleAssemblyTipsAutoGen")

function VehicleAssemblyTipsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VehicleAssemblyTipsAutoGen", {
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

function VehicleAssemblyTipsAutoGen:onShow()
  self.ctrl:Refresh()
end

function VehicleAssemblyTipsAutoGen:onHide()
  self.ctrl:Reset()
end

function VehicleAssemblyTipsAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VehicleAssemblyTipsCtrl:RegisterUIEvents()
end

function VehicleAssemblyTipsView:GetHandleNodes()
end
