local VehicleAssemblyView = Class("VehicleAssemblyView", ClassList.UIBaseView)

function VehicleAssemblyView:Create(param)
  return ClassList.VehicleAssemblyView.new(param)
end

function VehicleAssemblyView:Init(param)
  self.super:Init(param)
  if self.root then
    self.root:makeFullScreen()
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function VehicleAssemblyView:Reset()
end

function VehicleAssemblyView:InitView()
  self.widgets = {}
  self.widgets.editFrame = self.root:getChildByPath("editFrame")
  self.widgets.helpFrameMask = self.root:getChildByPath("mask")
  self.widgets.helpFrame = self.root:getChildByPath("helpFrame")
  self.widgets.confirmBtn = self.widgets.editFrame:getChildByPath("confirmBtn")
  self.widgets.helpBtn = self.widgets.editFrame:getChildByPath("helpBtn")
  self.widgets.editCloseBtn = self.widgets.editFrame:getChildByPath("btn_close")
  self.widgets.editTabList = self.widgets.editFrame:getChildByPath("tabList")
  self.widgets.buildNameInput = self.widgets.editFrame:getChildByPath("buildNameInput")
  setNeedFilterText(self.widgets.buildNameInput)
  self.widgets.buildDescInput = self.widgets.editFrame:getChildByPath("buildDescInput")
  setNeedFilterText(self.widgets.buildDescInput)
  self.widgets.loadItemList = self.widgets.editFrame:getChildByPath("list_top")
  self.widgets.loadItem = self.widgets.editFrame:getChildByPath("loadItem")
  self.widgets.loadItem:setCustomData({grid_index = VEHICLE_START_INDEX})
  self.widgets.loadItemName = self.widgets.editFrame:getChildByPath("loadItemName")
  self.widgets.hpText = self.widgets.editFrame:getChildByPath("hpText")
  self.widgets.elecText = self.widgets.editFrame:getChildByPath("elecText")
  self.widgets.weightText = self.widgets.editFrame:getChildByPath("weightText")
  self.widgets.blockText = self.widgets.editFrame:getChildByPath("blockText")
  self.widgets.warnText = self.widgets.editFrame:getChildByPath("warnText")
  self.widgets.helpCloseBtn = self.widgets.helpFrame:getChildByPath("btn_close")
  self.widgets.helpTipsTex = self.widgets.helpFrame:getChildByPath("tipsTex")
  self.widgets.helpBoxComp = self.widgets.helpFrame:getChildByPath("box")
  self.widgets.helpBoxCompText = self.widgets.helpBoxComp:getChildByPath("n1")
  if self.widgets.helpBoxCompText then
    self.widgets.helpBoxCompText:setText(GenerateUBBStr(GetS(12002)))
  end
  self.panelStateController = self.widgets.editFrame:getController("panelState")
  if self.widgets.editTabList:getNumItems() >= 2 then
    local buildBtn = self.widgets.editTabList:getChildAt(0)
    MiniLog(GetS(12005))
    buildBtn:setText(GetS(12005))
    local loadBtn = self.widgets.editTabList:getChildAt(1)
    MiniLog(GetS(12006))
    loadBtn:setText(GetS(12006))
  end
end

function VehicleAssemblyView:SetVisible(flag)
  self.root:setVisible(flag)
end

function VehicleAssemblyView:Refresh()
  if self.panelStateController then
    self.panelStateController:setSelectedIndex(0)
  end
  self:SetVisible(true)
end

function VehicleAssemblyView:SetHelpFrameVisible(flag)
  self.widgets.helpFrame:setVisible(flag)
  self.widgets.helpFrameMask:setVisible(flag)
end
