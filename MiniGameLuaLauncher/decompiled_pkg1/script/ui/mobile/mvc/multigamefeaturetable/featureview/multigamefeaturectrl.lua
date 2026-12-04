local ctrl = Class("multiGameFeatureCtrl", ClassList.UIBaseCtrl)

function ctrl:Create(param)
  return ClassList[self.className].new(param)
end

function ctrl:RegisterUIEvents()
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.pageList, "GList.itemRenderer", self.pageListRender, self)
  self.view.widgets.pageList:setVirtual()
end

function ctrl:OnShow()
  self.view:OnShow()
  self:RegisterEvents()
  self:RegisterUIEvents()
  self:OnGetConfig()
end

function ctrl:Start()
end

function ctrl:Reset()
  self:UnRegisterEvents()
end

function ctrl:OnRemove()
end

function ctrl:RegisterEvents()
  print("has regist MultiGame_GetConfig")
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MultiGame_GetConfig, self.OnGetConfig, self)
  eventMgr:register(EnumGameEvent.MultiGame_ClosePage, self.ClosePlayerInfo, self)
  eventMgr:register(EnumGameEvent.MultiGame_OpenPage, self.OpenPlayerInfo, self)
  eventMgr:register(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:UnRegisterEvents()
  local eventMgr = GetInst("eventMgr")
  eventMgr:unRegister(EnumGameEvent.MultiGame_GetConfig, self.OnGetConfig, self)
  eventMgr:unRegister(EnumGameEvent.MultiGame_ClosePage, self.OpenPlayerInfo, self)
  eventMgr:unRegister(EnumGameEvent.MultiGame_OpenPage, self.ClosePlayerInfo, self)
  eventMgr:unRegister(GameEnum.eEvent.ePageClose, self.onPageClose, self)
end

function ctrl:onPageClose(eventName, param)
  MiniLog("has invoke page close")
  self.view:SetFrameLevelUp()
end

function ctrl:OnEnterMap(eventName, mapId)
  print("upload enter map ", mapId)
  multiGameFeatureServer:ReportEnterMap(mapId)
end

function ctrl:pageListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderTableItem(item, idx)
  item:setName(idx)
end

function ctrl:RenderMapItem(comp, idx, obj, tableItem)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderMapItem(item, idx, tableItem)
  item:setName(idx)
end

function ctrl:MapItemClick(obj, context)
  print("click mapItem ")
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local wid = item:getCustomData()
  ShowMiniWorksMapDetailByMapID(wid)
  getglobal("ArchiveInfoFrameEx"):SetFrameLevel(3000)
  getglobal("ArchiveInfoFrameExCloseBtn"):SetFrameLevel(3010)
end

function ctrl:ClosePlayerInfo()
  self.view:SetFrameLevelUp()
end

function ctrl:OpenPlayerInfo()
  self.view:SetFrameLevelDown()
end

function ctrl:OnGetConfig()
  if multiGameFeatureMgr:GetCanUseFeatureTable() then
    print("multiGameFeatureMgr.cfg.modulesetting is", multiGameFeatureMgr.cfg.modulesetting)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_FEACON_1", "", "view", self:getReportTable())
    self.view:SetTableNum(#multiGameFeatureMgr.cfg.modulesetting)
  end
end

function ctrl:getReportTable()
  local reportTable = {slot = "", standby4 = ""}
  local slotTable = {}
  local standBy4Table = {}
  for i, v in ipairs(multiGameFeatureMgr.cfg.modulesetting) do
    table.insert(slotTable, i)
    table.insert(standBy4Table, v.module_id or 1000)
  end
  reportTable.slot = table.concat(slotTable, ",")
  reportTable.standby4 = table.concat(standBy4Table, ",")
  return reportTable
end
