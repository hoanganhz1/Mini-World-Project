local VehicleAssemblyTipsCtrl = Class("VehicleAssemblyTipsCtrl", ClassList.UIBaseCtrl)

function VehicleAssemblyTipsCtrl:Create(param)
  return ClassList.VehicleAssemblyTipsCtrl.new(param)
end

function VehicleAssemblyTipsCtrl:Init(param)
  self.super:Init(param)
end

function VehicleAssemblyTipsCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.widgets = self.view.widgets
  self:RegisterEvents()
end

function VehicleAssemblyTipsCtrl:Refresh()
  self.super:Refresh()
  self:RefreshTips()
end

function VehicleAssemblyTipsCtrl:Reset()
  self.super:Reset()
end

function VehicleAssemblyTipsCtrl:RefreshTips()
  self.widgets.tipsFrame:setVisible(true)
  if self.tipsFrameController then
    self.tipsFrameController:setSelectedIndex(0)
  end
end

function VehicleAssemblyTipsCtrl:onRemove()
  self:UnRegisterEvents()
end

function VehicleAssemblyTipsCtrl:GetEvents()
  local events = {}
  return events
end

function VehicleAssemblyTipsCtrl:RegisterEvents()
  self.evKeyTipsFrameOpenBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tipsFrameOpenBtn, UIEventType_Click, function(obj, context)
    if self.OnTipsFrameOpenBtnClick then
      self:OnTipsFrameOpenBtnClick()
    end
  end)
  self.evKeyTipsFrameSwitchBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tipsFrameSwitchBtn, UIEventType_Click, function(obj, context)
    if self.OnTipsFrameSwitchBtnClick then
      self:OnTipsFrameSwitchBtnClick()
    end
  end)
end

function VehicleAssemblyTipsCtrl:UnRegisterEvents()
  if self.evKeyTipsFrameSwitchBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tipsFrameSwitchBtn, self.evKeyTipsFrameSwitchBtnClicked)
    self.evKeyTipsFrameSwitchBtnClicked = nil
  end
  if self.evKeyTipsFrameOpenBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tipsFrameOpenBtn, self.evKeyTipsFrameOpenBtnClicked)
    self.evKeyTipsFrameOpenBtnClicked = nil
  end
end

function VehicleAssemblyTipsCtrl:OnEditCloseBtnClicked()
  self.view:SetHelpFrameVisible(false)
  self.view:SetVisible(false)
  GetInst("MiniUIManager"):HideUI("VehicleAssemblyTipsAutoGen")
end

function VehicleAssemblyTipsCtrl:OnTipsFrameOpenBtnClick()
  if self.view.tipsFrameController then
    local state = self.view.tipsFrameController:getSelectedIndex()
    local newState = state == 0 and 1 or 0
    self.view.tipsFrameController:setSelectedIndex(newState)
  end
end

function VehicleAssemblyTipsCtrl:OnTipsFrameSwitchBtnClick()
  if self.widgets.tipsFrameSwitchBtn:isSelected() then
    VehicleMgr:VehicleCentroidDisplay(true)
  else
    VehicleMgr:VehicleCentroidDisplay(false)
  end
end

function VehicleAssemblyTipsCtrl:ShowWorkshopVehicleInfo(attribinfo)
  local attinfolist = split(attribinfo, "|")
  local vBlock = attinfolist[1]
  local vMass = tostring(tonumber(attinfolist[2]) * _G.vehicle_config.mass_display_ratio)
  local vPowerAdd = attinfolist[3]
  local vPowerUse = attinfolist[4]
  local vLife = attinfolist[5]
  local bCentroidShow = tonumber(attinfolist[6])
  if bCentroidShow == 1 then
    self.widgets.tipsFrameSwitchBtn:setSelected(true)
  else
    self.widgets.tipsFrameSwitchBtn:setSelected(false)
  end
  self:OnTipsFrameSwitchBtnClick()
  self.widgets.tipsFrameHpText:setText(vLife)
  self.widgets.tipsFrameElecText:setText(vPowerUse .. "/" .. vPowerAdd)
  self.widgets.tipsFrameWeightText:setText(vMass .. GetS(12016))
  self.widgets.tipsFrameBlockText:setText(vBlock)
end
