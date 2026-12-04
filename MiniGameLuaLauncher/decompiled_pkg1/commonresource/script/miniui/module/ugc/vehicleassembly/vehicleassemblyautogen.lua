local VehicleAssemblyAutoGen = Class("VehicleAssemblyAutoGen", ClassList.MiniUICommonNodeClass)
local VehicleAssemblyCtrl, VehicleAssemblyModel, VehicleAssemblyView = GetInst("MiniUIManager"):GetMVC("VehicleAssemblyAutoGen")

function VehicleAssemblyAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("VehicleAssemblyAutoGen", {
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

function VehicleAssemblyAutoGen:onShow()
  self.ctrl:Refresh()
end

function VehicleAssemblyAutoGen:onHide()
  self.ctrl:Reset()
end

function VehicleAssemblyAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function VehicleAssemblyCtrl:RegisterUIEvents()
end

function VehicleAssemblyView:GetHandleNodes()
end
