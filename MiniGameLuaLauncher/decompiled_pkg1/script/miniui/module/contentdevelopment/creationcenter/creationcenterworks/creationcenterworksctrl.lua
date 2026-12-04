local CreationCenterWorksCtrl = Class("CreationCenterWorksCtrl", ClassList.UIBaseCtrl)

function CreationCenterWorksCtrl:Create(param)
  return ClassList.CreationCenterWorksCtrl.new(param)
end

function CreationCenterWorksCtrl:Init(param)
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

function CreationCenterWorksCtrl:ReportEventCallback(compId, eventName, cid, slot, standby1)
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
  print("--wzlog--CreationCenterWorksCtrl--compId:", compId)
  print("--wzlog--CreationCenterWorksCtrl--eventName:", eventName)
  print("--wzlog--CreationCenterWorksCtrl--param:", param)
  standReportEvent("5", "MINI_CREATIONCENTER_MANAGEMENT_1", compId, eventName, param)
end

function CreationCenterWorksCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:AddEvent()
  self:ReportEventCallback("-", "view")
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_WORLD_CHANGE", function(comp, idx, obj)
    local event = GameEventQue:getCurEvent()
    self.view:RefreshBtnStatus(event.body.worldchange.owid, event.body.worldchange.fromowid)
    local mapDetailInfo = GetInst("UIManager"):GetCtrl("MapDetailInfo", "uiCtrlOpenList")
    if mapDetailInfo then
      mapDetailInfo:Refresh()
    end
  end)
  threadpool:work(function()
    self.model:GetArchiveListDataByFilterType("ALL")
  end)
  self:InitCreatorWorksInfo()
  self.view.widgets.mapList:setVirtual()
  self.view.widgets.mapList:setNumItems(0)
  self.mapMenuIdx = 1
  self.view.tabBtns[self.mapMenuIdx]:setSelected(true)
  ShowLoadLoopFrame(true, "CreationCenterWorksCtrl-GetWorkListInfo-1")
  self.model:GetWorkListInfo(function()
    ShowLoadLoopFrame(false, "CreationCenterWorksCtrl-GetWorkListInfo-2")
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    self:ShowMapPage(self.mapMenuIdx)
    self:SortMenuChanged()
  end)
end

function CreationCenterWorksCtrl:AddEvent()
  for mapIdx, tabBtn in ipairs(self.view.tabBtns) do
    GetInst("MiniUIEventDispatcher"):addEventListener(tabBtn, UIEventType_Click, function(obj, context)
      self.view.widgets.mapList:setNumItems(0)
      self:ShowMapPage(mapIdx, nil, true)
      self:SortMenuChanged(true)
    end)
  end
  GetInst("MiniUIEventDispatcher"):addGameEventListener(self.view.root, "GE_WORLDLIST_CHANGE", function(comp, idx, obj)
    self:RefreshCurMapList()
    threadpool:work(function()
      local mCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterMain")
      if mCtrl and mCtrl.view then
        local homeCtrl = mCtrl.view:GetPageCodeCtrl(TabIndexEnum.CREATIVE_SERVICES)
        if homeCtrl then
          homeCtrl:InitNewWorksInfo()
          homeCtrl:InitNewCommentsInfo()
        end
      end
    end)
  end)
end

function CreationCenterWorksCtrl:InitCreatorWorksInfo()
  self.model:GetCreatorWorksInfo(function(data)
    if GetInst("CreationCenterInterface"):GetMainUIIsClose() then
      return
    end
    if tolua.isnull(self.view.root) then
      return
    end
    local worksNum = #self.model:GetArchiveListDataByFilterType("ALL")
    self.view:InitCreatorWorksInfo(data, worksNum)
  end)
end

function CreationCenterWorksCtrl:ShowMapPage(index, sortMapsInfo, isClick)
  self.mapMenuIdx = index
  for _, value in ipairs(self.eventskey) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(value[1], value[2])
  end
  self.eventskey = {}
  self.view:HideNoMapUI()
  local key = self.define.TAB_CLASSIFY[index].key
  self.model:SetSubFilterType(key)
  local mapsInfo = self.model:GetArchiveListDataByFilterType(key)
  if sortMapsInfo then
    local tm = {}
    for _, value in ipairs(mapsInfo) do
      tm[value.worldid] = value
    end
    local ts = {}
    for _, value in ipairs(sortMapsInfo) do
      if tm[value.worldid] then
        table.insert(ts, value)
      end
    end
    mapsInfo = ts
  end
  local filterMapsInfo = self.model:SetCurMapsInfo(mapsInfo)
  local mapNum = #filterMapsInfo
  if mapNum == 0 then
    self.view:ShowNoMapUI(index)
    self:ReportEventCallback("Creat", "view")
  end
  self.view.widgets.mapList:setNumItems(mapNum)
  if isClick then
    self:ReportEventCallback("Status", "click", nil, nil, index - 1)
  end
end

function CreationCenterWorksCtrl:MapListItemRenderer(comp, idx, obj)
  local itemIdx = idx + 1
  local mapInfo = self.model:GetCurMapsInfoByIdx(itemIdx)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderListItem(itemIdx, itemObj, mapInfo)
  self:AddItemBtnsEvent(itemIdx, itemObj, mapInfo)
end

function CreationCenterWorksCtrl:RefreshCurMapList()
  HideMapDetailInfo()
  self:ShowMapPage(self.mapMenuIdx, self.curSortMapsInfo)
end

function CreationCenterWorksCtrl:ExpansionBtnClick()
  if IsStandAloneMode() then
    return
  end
  getglobal("MiniWorksMapCommentBoxCommentFunc"):Hide()
  GetInst("UIManager"):Open("ArchiveHelp")
  self:ReportEventCallback("ExtendButton", "click")
end

function CreationCenterWorksCtrl:MoreWorksBtnClick()
  GetInst("CreationCenterInterface"):GotoMainTabPage(TabIndexEnum.DATA_CENTRE)
  self:ReportEventCallback("DataMore", "click")
end

function CreationCenterWorksCtrl:StartCreatBtnClick()
  GetInst("CreationCenterInterface"):OpenCreatorTemplateUI()
  self:ReportEventCallback("CreateButton", "click")
end

function CreationCenterWorksCtrl:WorksStartBtnClick()
  self:StartCreatBtnClick()
  self:ReportEventCallback("Creat", "click")
end

function CreationCenterWorksCtrl:RefreshArchiveNum()
  self.view:RefreshArchiveNum()
end

function CreationCenterWorksCtrl:GetItemMapStatusEnum(owid)
  if self.define.StatusTextDic and next(self.define.StatusTextDic) and self.define.StatusTextDic[owid] then
    return self.define.StatusTextDic[owid].enum
  end
end

function CreationCenterWorksCtrl:GetCurSelectId(worldInfo)
  return GetInst("lobbyDataManager"):GetCurSelectedArchiveData()
end

function CreationCenterWorksCtrl:CurMainFilterType()
  return "MY_ALL"
end

function CreationCenterWorksCtrl:CurSubType()
  return self.model:GetSubFilterType()
end

function CreationCenterWorksCtrl:OnMapItemBtnClickOpenWorksDetail(obj)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getCustomData(), "|")
  local worldid = customData[1]
  local itemIdx = customData[2]
  if not worldid or not itemIdx then
    return
  end
  local mapInfo = self.model:GetCurMapsInfoByIdx(tonumber(itemIdx))
  
  local function RespCb(ret)
    if ret and ret.code == 0 and ret.data then
      GetInst("MiniUIManager"):OpenUI("WorksDetail", "miniui/miniworld/CreationCenter", "WorksDetailAutoGen", {
        worldid = worldid,
        worlddata = ret.data,
        mapInfo = mapInfo,
        isNotUpload = function(worldInfo)
          return self.model:IsNotUpload(worldInfo)
        end
      })
    end
  end
  
  GetInst("CreationCenterHomeService"):ReqWorkInfoById(worldid, RespCb)
end

function CreationCenterWorksCtrl:OnMapItemBtnClick(obj)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getCustomData(), "|")
  local worldid = customData[1]
  local itemIdx = customData[2]
  if not worldid or not itemIdx then
    return
  end
  GetInst("lobbyDataManager"):SetCurSelectedArchiveIndex(tonumber(itemIdx))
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

function CreationCenterWorksCtrl:SaveCurSelectedCellStatus(worldid)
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

function CreationCenterWorksCtrl:EditModeOpenForArchive(obj)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  local worldid = customData[1]
  local itemIdx = customData[2]
  if not worldid or not itemIdx then
    return
  end
  worldid = tonumber(worldid)
  if not worldid then
    return
  end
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
  SetEnterMainMenuBy("CreationCenter")
  EnterMainMenuInfo.CreationCenterWorksOpen = true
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
      if worldInfo then
        GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
      end
    end
  end)
  local cInterface = GetInst("CreationCenterInterface")
  if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
    cInterface:EnterGameCloseCreationCenterFrames()
  end
  self:ReportEventCallback("Edit", "click")
end

function CreationCenterWorksCtrl:isShow()
  return self.view:isShow()
end

function CreationCenterWorksCtrl:DownLoadMapArchive(worldid)
  local worldInfo = AccountManager:findWorldDesc(worldid)
  if worldInfo == nil then
    return
  end
  self:DownLoadWorld(worldInfo, -1)
end

function CreationCenterWorksCtrl:DownLoadWorld(worldInfo, clientId)
  if GetClientInfo():GetClientVersion() < GetClientInfo():clientVersionFromStr(worldInfo.ownerCltVer) then
    ShowGameTips(GetS(426), 3)
    return
  end
  local MessageBoxFrame = getglobal("MessageBoxFrame")
  if isEnableNewLobby and isEnableNewLobby() then
    local netState = GetClientInfo():getNetworkState()
    if netState == 0 then
      ShowGameTips(GetS(19), 3)
    elseif netState == 2 then
      MessageBox(11, GetS(21))
      MessageBoxFrame:SetClientUserDataLL(0, worldInfo.worldid)
      MessageBoxFrame:SetClientString("\230\129\162\229\164\141\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186")
    elseif worldInfo.openpushtype == 3 then
      MessageBoxFrame:SetClientUserDataLL(0, worldInfo.worldid)
      MessageBoxFrame:SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
      if IsStandAloneMode("") then
        MessageBoxFrame:Hide()
        MessageBox(4, GetS(15))
        return
      end
      local owid = MessageBoxFrame:GetClientUserDataLL(0)
      local worldInfo
      if 0 < owid then
        worldInfo = AccountManager:findWorldDesc(owid)
      end
      if isEnableNewLobby and isEnableNewLobby() then
        newlobby_DownMyWorld2Net(worldInfo)
      else
        local n = MessageBoxFrame:GetClientUserData(0)
        if 0 <= n then
          DownMyWorld2Net(n, worldInfo)
        end
      end
    else
      AccountManager:continueDownloadWorld(worldInfo.worldid)
      IsNeedReset = false
    end
  else
    local netState = GetClientInfo():getNetworkState()
    if netState == 0 then
      ShowGameTips(GetS(19), 3)
    elseif netState == 2 then
      if 0 <= clientId then
        MessageBox(11, GetS(21))
        MessageBoxFrame:SetClientUserDataLL(0, worldInfo.worldid)
        MessageBoxFrame:SetClientString("\230\129\162\229\164\141\228\184\139\232\189\189\229\156\176\229\155\190\231\189\145\231\187\156\230\143\144\231\164\186")
      end
    elseif worldInfo.openpushtype == 3 then
      local text = GetS(160)
      MessageBox(5, text)
      MessageBoxFrame:SetClientUserData(0, clientId)
      MessageBoxFrame:SetClientUserDataLL(0, worldInfo.worldid)
      MessageBoxFrame:SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\229\136\134\228\186\171\228\184\139\232\189\189\229\156\176\229\155\190")
    else
      AccountManager:continueDownloadWorld(worldInfo.worldid)
      IsNeedReset = false
    end
  end
end

function CreationCenterWorksCtrl:OnStartDownloadBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    self:DownLoadMapArchive(owidnum)
  end
end

function CreationCenterWorksCtrl:OnDownloadingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    local worldInfo = AccountManager:findWorldDesc(owidnum)
    if worldInfo == nil then
      local maps = mapservice.mapInfoCache
      local map = maps[owidnum]
      if not map then
        return
      end
      StopDownloadMap(map)
    else
      AccountManager:pauseDownloadWorld(owidnum)
    end
  end
end

function CreationCenterWorksCtrl:OnPauseingBtnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local owidnum = tonumber(customData[1])
    self:DownLoadMapArchive(owidnum)
  end
end

function CreationCenterWorksCtrl:UploadBtn_OnClick(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local worldid = tonumber(customData[1])
    local worldDesc = AccountManager:findWorldDesc(worldid)
    if not worldDesc then
      return
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
      ShowGameTips(GetS(10655), 3)
      return
    end
    local isChecking = delegate(function()
      local owid = worldDesc.fromowid
      if owid == 0 then
        owid = worldDesc.worldid
      end
      local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
      if mapIsBreakLaw == 1 then
        return true
      end
      local mapAppealStatus = MapAppealStatus(owid)
      if mapAppealStatus == 0 then
        return true
      end
      local env_ = get_game_env()
      if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
        return true
      end
      return false
    end)
    if isChecking then
      print("=====do uncheck operator=======")
      MessageBox(5, GetS(10654))
      getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
      return
    end
    if ns_data.IsGameFunctionProhibited("m", 10577, 10578) then
      return
    end
    print("worlddesclang", worldDesc.worldid)
    if GetChannelConfig():getVersionParamInt("ShareExsitMod", 1) ~= 1 and worldDesc ~= nil and AccountManager:isExistMod(worldDesc.worldid) then
      ShowGameTips(GetS(3809), 3)
      return
    end
    local owid = worldDesc.fromowid
    if owid == 0 then
      owid = worldDesc.worldid
    end
    local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
    if mapIsBreakLaw == 1 then
      ShowGameTips(GetS(25810), 3)
      return
    elseif mapIsBreakLaw == 2 then
      ShowGameTips(GetS(3634), 3)
      return
    end
    local mapAppealStatus = MapAppealStatus(owid)
    if mapAppealStatus == 2 then
      ShowGameTips(GetS(25814), 3)
      return
    end
    curShareMapInfo.worldid = 0
    curShareMapInfo.multilangname = ""
    curShareMapInfo.multilangdesc = ""
    if worldDesc then
      curShareMapInfo.worldid = worldDesc.worldid
      curShareMapInfo.multilangname = worldDesc.multilangname
      curShareMapInfo.multilangdesc = worldDesc.multilangdesc
    end
    if NewShareArchiveFrame then
      local param = {}
      param.shareType = 1
      param.worldId = worldid
      GetInst("UIManager"):Open("ShareArchive", param)
    else
      getglobal("ShareArchiveInfoFrame"):SetClientUserData(1, 2)
      getglobal("ShareArchiveInfoFrame"):Show()
    end
  end
end

function CreationCenterWorksCtrl:UnReviewMapArchive(obj, context)
  local btnGroup = obj:getParent()
  local customData = utils.split(btnGroup:getParent():getCustomData(), "|")
  if customData[1] then
    local worldid = tonumber(customData[1])
    GetInst("lobbyDataManager"):SetCurSelectedArchiveData(worldid)
    if IsStandAloneMode() then
      return
    end
    local worldDesc = AccountManager:findWorldDesc(worldid)
    if worldDesc == nil then
      return
    end
    if worldDesc.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      return
    end
    if worldDesc.openpushtype == 3 then
      DownLoadWorld(worldDesc, -1)
      return
    end
    local env_ = get_game_env()
    if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 9 then
      ShowGameTips(GetS(10655), 3)
      return
    end
    local isChecking = delegate(function()
      local owid = worldDesc.fromowid
      if owid == 0 then
        owid = worldDesc.worldid
      end
      local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
      if mapIsBreakLaw == 1 then
        return true
      end
      local mapAppealStatus = MapAppealStatus(owid)
      if mapAppealStatus == 0 then
        return true
      end
      local env_ = get_game_env()
      if env_ < 10 and worldDesc.open == 1 and worldDesc.OpenSvr == 0 then
        return true
      end
      return false
    end)
    if isChecking then
      MessageBox(5, GetS(10654))
      getglobal("MessageBoxFrame"):SetClientString("\230\146\164\233\148\128\229\174\161\230\160\184")
      return
    end
  end
end

function CreationCenterWorksCtrl:AddItemBtnsEvent(itemIdx, itemObj, mapInfo)
  itemObj:setCustomData(mapInfo.worldid .. "|" .. itemIdx)
  local obj1 = itemObj:getChild("item_btn")
  local key1 = GetInst("MiniUIEventDispatcher"):addEventListener(obj1, UIEventType_Click, function(obj, context)
    self:OnMapItemBtnClickOpenWorksDetail(obj)
    self:ReportEventCallback("ListContent", "click")
  end)
  table.insert(self.eventskey, {obj1, key1})
  local obj2 = itemObj:getChildByPath("btn_group.button1")
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(obj2, UIEventType_Click, function(obj, context)
    self:OnStartDownloadBtnClick(obj, context)
    self:ReportEventCallback("Download", "click")
  end)
  table.insert(self.eventskey, {obj2, key2})
  local obj3 = itemObj:getChildByPath("btn_group.button2")
  local key3 = GetInst("MiniUIEventDispatcher"):addEventListener(obj3, UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
    self:ReportEventCallback("DownloadPause", "click")
  end)
  table.insert(self.eventskey, {obj3, key3})
  local obj4 = itemObj:getChildByPath("btn_group.button3")
  local key4 = GetInst("MiniUIEventDispatcher"):addEventListener(obj4, UIEventType_Click, function(obj, context)
    self:OnPauseingBtnClick(obj, context)
    self:ReportEventCallback("DownloadContinue", "click")
  end)
  table.insert(self.eventskey, {obj4, key4})
  local obj5 = itemObj:getChildByPath("btn_group.button4")
  local key5 = GetInst("MiniUIEventDispatcher"):addEventListener(obj5, UIEventType_Click, function(obj, context)
    self:EditModeOpenForArchive(obj)
  end)
  table.insert(self.eventskey, {obj5, key5})
  local obj6 = itemObj:getChildByPath("btn_group.button5")
  local key6 = GetInst("MiniUIEventDispatcher"):addEventListener(obj6, UIEventType_Click, function(obj, context)
    self:OnDownloadingBtnClick(obj, context)
  end)
  table.insert(self.eventskey, {obj6, key6})
  local obj7 = itemObj:getChildByPath("ctrl_group.button1")
  local key7 = GetInst("MiniUIEventDispatcher"):addEventListener(obj7, UIEventType_Click, function(obj, context)
    self:UploadBtn_OnClick(obj, context)
    self:ReportEventCallback("Submit", "click")
  end)
  table.insert(self.eventskey, {obj7, key7})
  local obj8 = itemObj:getChildByPath("ctrl_group.button2")
  local key8 = GetInst("MiniUIEventDispatcher"):addEventListener(obj8, UIEventType_Click, function(obj, context)
    self:UploadBtn_OnClick(obj, context)
    self:ReportEventCallback("Update", "click")
  end)
  table.insert(self.eventskey, {obj8, key8})
  local obj9 = itemObj:getChildByPath("ctrl_group.button3")
  local key9 = GetInst("MiniUIEventDispatcher"):addEventListener(obj9, UIEventType_Click, function(obj, context)
    self:UnReviewMapArchive(obj, context)
    self:ReportEventCallback("Cancel", "click")
  end)
  table.insert(self.eventskey, {obj9, key9})
end

function CreationCenterWorksCtrl:SortMenuChanged(isClick)
  local selIdx = self.view.widgets.sortMenu:getSelectedIndex()
  if selIdx == 0 then
    self:Sort0(isClick)
  elseif selIdx == 1 then
    self:Sort1(isClick)
  elseif selIdx == 2 then
    self:Sort2(isClick)
  elseif selIdx == 3 then
    self:Sort3(isClick)
  end
  self.curSortId = selIdx
end

function CreationCenterWorksCtrl:Sort0(isClick)
  local sorMapsInfo = self.model:GetCurMapsInfo()
  table.sort(sorMapsInfo, function(infoa, infob)
    return infoa.edittime > infob.edittime
  end)
  self.curSortMapsInfo = sorMapsInfo
  self:RefreshCurMapList()
  if isClick then
    self:ReportEventCallback("Order", "click", nil, nil, 1)
  end
end

function CreationCenterWorksCtrl:Sort1(isClick)
  local sorMapsInfo = self.model:GetCurMapsInfo()
  table.sort(sorMapsInfo, function(infoa, infob)
    return infoa.createtime > infob.createtime
  end)
  self.curSortMapsInfo = sorMapsInfo
  self:RefreshCurMapList()
  if isClick then
    self:ReportEventCallback("Order", "click", nil, nil, 2)
  end
end

function CreationCenterWorksCtrl:Sort2(isClick)
  local sorMapsInfo = self.model:GetCurMapsInfo()
  table.sort(sorMapsInfo, function(infoa, infob)
    return infoa.createtime < infob.createtime
  end)
  self.curSortMapsInfo = sorMapsInfo
  self:RefreshCurMapList()
  if isClick then
    self:ReportEventCallback("Order", "click", nil, nil, 3)
  end
end

function CreationCenterWorksCtrl:Sort3(isClick)
  local sorMapsInfo = self.model:GetCurMapsInfo()
  table.sort(sorMapsInfo, function(infoa, infob)
    return infoa.playcnt > infob.playcnt
  end)
  self.curSortMapsInfo = sorMapsInfo
  self:RefreshCurMapList()
  if isClick then
    self:ReportEventCallback("Order", "click", nil, nil, 4)
  end
end
