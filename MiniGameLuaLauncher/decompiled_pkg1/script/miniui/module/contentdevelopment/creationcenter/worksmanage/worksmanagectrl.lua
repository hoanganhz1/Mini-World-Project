local WorksManageCtrl = Class("WorksManageCtrl", ClassList.UIBaseCtrl)

function WorksManageCtrl:Create(param)
  return ClassList.WorksManageCtrl.new(param)
end

function WorksManageCtrl:Init(param)
  self.super:Init(param)
  self.define.SUB_TAB_CLASSIFY = {
    ALL = "ALL",
    NOT_UPLOAD = "NOT_UPLOAD",
    UPLOADED = "UPLOADED",
    ABNORMAL = "ABNORMAL"
  }
  self.define.TAB_CLASSIFY = {
    {key = "ALL", titleId = 3820},
    {key = "NOT_UPLOAD", titleId = 32026},
    {key = "UPLOADED", titleId = 32027},
    {key = "ABNORMAL", titleId = 111201}
  }
  self.eventskey = {}
end

function WorksManageCtrl:ReportEventCallback(compId, eventName, cid, slot, standby1)
  local param = {}
  if cid then
    param.cid = tostring(cid)
  end
  if slot then
    param.slot = tostring(slot)
  end
  if standby1 then
    param.standby1 = tostring(standby1)
  end
  standReportEvent("3", "MINI_WORKSHOP_MYCONTENT", compId, eventName, param)
end

function WorksManageCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:AddEvent()
  self:ReportEventCallback("-", "view")
end

function WorksManageCtrl:AddEvent()
  local pIdx = 1
  self:ShowPage(pIdx)
  self.view.tabBtns[pIdx]:setSelected(true)
  self.curPageIdx = pIdx
  for index, tabBtn in ipairs(self.view.tabBtns) do
    GetInst("MiniUIEventDispatcher"):addEventListener(tabBtn, UIEventType_Click, function(obj, context)
      self:ShowPage(index)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_WORLDLIST_CHANGE", function(comp, idx, obj)
    self:RefreshCurMapList()
  end)
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_WORLD_CHANGE", function(comp, idx, obj)
    local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList")
    if mapDetailInfo then
      mapDetailInfo:Refresh()
    end
  end)
end

function WorksManageCtrl:ShowPage(index)
  self.curPageIdx = index
  self.view.widgets.mapList:setNumItems(0)
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  self.view:HideNoMapUI()
  local key = self.define.TAB_CLASSIFY[index].key
  self.model:SetSubFilterType(key)
  local mapsInfo = self.model:GetArchiveListDataByFilterType(key)
  local filterMapsInfo = self.model:SetCurMapsInfo(mapsInfo)
  local mapNum = #filterMapsInfo
  if mapNum == 0 then
    self.view:ShowNoMapUI(index)
    self:ReportEventCallback("EmptySubmitButton", "view")
  end
  self.view.widgets.mapList:setNumItems(mapNum)
  self:ReportEventCallback("Status", "click", nil, nil, index - 1)
end

function WorksManageCtrl:MapListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local mapInfo = self.model:GetCurMapsInfoByIdx(itemIdx)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderListItem(itemIdx, itemObj, mapInfo)
  local worldid = mapInfo.worldid
  local obj1 = itemObj:getChild("item_btn")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    self:OnMapItemBtnClick(worldid, itemIdx)
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChild("map_btn")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    self:EditModeOpenForArchive(worldid)
  end)
  table.insert(self.eventskey, {obj2, key2})
end

function WorksManageCtrl:RefreshCurMapList()
  HideMapDetailInfo()
  self:ShowPage(self.curPageIdx)
end

function WorksManageCtrl:ExpansionBtnClick()
  if IsStandAloneMode() then
    return
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  GetInst("UIManager"):Open("ArchiveHelp")
  self:ReportEventCallback("ExtendButton", "click")
end

function WorksManageCtrl:UploadBtnClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_miniwork",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("MapUploadDetails", "miniui/miniworld/newMapUpload", "MapUploadDetailsAutoGen", {
    filterType = self.model:GetSubFilterType(),
    getDataFunc = function(fType)
      return self.model:GetArchiveListDataByFilterType(fType, true)
    end
  })
  self:ReportEventCallback("SubmitButton", "click")
end

function WorksManageCtrl:StartCreatBtnClick()
  StartCreatingBtn_OnClick()
  self:ReportEventCallback("EmptySubmitButton", "click")
end

function WorksManageCtrl:RefreshArchiveNum()
  self.view:RefreshArchiveNum()
end

function WorksManageCtrl:GetItemMapStatusEnum(owid)
  if self.define.StatusTextDic and next(self.define.StatusTextDic) and self.define.StatusTextDic[owid] then
    return self.define.StatusTextDic[owid].enum
  end
end

function WorksManageCtrl:GetCurSelectId(worldInfo)
  return GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
end

function WorksManageCtrl:CurMainFilterType()
  return "MY_ALL"
end

function WorksManageCtrl:CurSubType()
  return self.model:GetSubFilterType()
end

function WorksManageCtrl:OnMapItemBtnClick(worldid, itemIdx)
  GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(itemIdx)
  GetInst("lobbyDataManager"):SetCurSelectedArchiveData(worldid)
  self:SaveCurSelectedCellStatus(worldid)
  ArchiveWorldDescWorldId = worldid
  ArchiveWorldDesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
  if not IsUIFrameShown("MapDetailInfo") then
    GetInst("UIManager"):Open("MapDetailInfo")
  else
    GetInst("UIManager"):GetCtrl("MapDetailInfo"):Refresh()
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  local panel = getglobal("MapDetailInfoContentPanel")
  if panel then
    panel:SetPoint("center", "", "center", -6, 20)
    getglobal("MapDetailInfoMask"):Show()
    getglobal("MapDetailInfoContentPanelIntroduceSettingOperatingUI"):Hide()
  end
  self:ReportEventCallback("Content", "click")
end

function WorksManageCtrl:SaveCurSelectedCellStatus(worldid)
  local status = self.define.StatusTextDic[worldid]
  if not status then
    local worldInfo = AccountManager:findWorldDesc(worldid)
    if worldInfo then
      status = self.define.StatusTextDic[worldInfo.fromowid]
      if not status then
        print("====statua is null========")
        status = {}
      end
    end
  end
  GetInst("lobbyDataManager"):SetMapArchiveStatus(status)
end

function WorksManageCtrl:EditModeOpenForArchive(worldid)
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo and worldInfo.openpushtype >= 4 then
    ShowGameTips(GetS(15), 3)
    return
  end
  if worldInfo.openpushtype == 3 then
    DownLoadWorld(worldInfo, -1)
    return
  end
  if AccountManager.setForceOpenWorldType then
    AccountManager:setForceOpenWorldType(worldInfo.worldid, 4)
  end
  SetEnterMainMenuBy("MiniWork")
  EnterMainMenuInfo.WorksManageOpen = true
  EnterMainMenuInfo.FromEndGame = true
  EnterMainMenuInfo.MainFilter = "MY_ALL"
  EnterMainMenuInfo.SubFilter = self.model:GetSubFilterType()
  EnterMainMenuInfo.EnterWorldId = worldInfo.worldid
  EnterMainMenuInfo.NotRefreshSetting = true
  RequestEnterWorld(worldInfo.worldid, false, function(succeed)
    if succeed then
      EnterWorld_ExtraSet("", 1)
      HideLobby()
      ShowLoadingFrame()
      ns_ma.ma_play_map_set_enter({where = "single"})
      statisticsGameEvent(8006, "%d", worldInfo.worldType)
    end
  end)
  self:ReportEventCallback("Edit", "click")
end

function WorksManageCtrl:isShow()
  return self.view:isShow()
end
