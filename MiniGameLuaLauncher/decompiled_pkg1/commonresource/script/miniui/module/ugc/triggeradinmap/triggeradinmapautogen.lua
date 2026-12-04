local TriggerAdInMapAutoGen = Class("TriggerAdInMapAutoGen", ClassList.MiniUICommonNodeClass)
local TriggerAdInMapCtrl, TriggerAdInMapModel, TriggerAdInMapView = GetInst("MiniUIManager"):GetMVC("TriggerAdInMapAutoGen")

function TriggerAdInMapAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("TriggerAdInMapAutoGen", {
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

function TriggerAdInMapAutoGen:onShow()
  self.ctrl:Refresh()
end

function TriggerAdInMapAutoGen:onHide()
  self.ctrl:Reset()
end

function TriggerAdInMapAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:onRemove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function TriggerAdInMapCtrl:RegisterUIEvents()
end

function TriggerAdInMapView:GetHandleNodes()
end
