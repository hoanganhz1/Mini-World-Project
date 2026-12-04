local PopularRecommendCtrl = Class("PopularRecommendCtrl", ClassList.UIBaseCtrl)

function PopularRecommendCtrl:Create(param)
  return ClassList.PopularRecommendCtrl.new(param)
end

function PopularRecommendCtrl:Init(param)
  self.define.status_uv_name = {
    [1] = {
      name = "TemplateBkg9",
      strid = 3123
    },
    [2] = {
      name = "TemplateBkg21",
      strid = 3840
    },
    [3] = {
      name = "TemplateBkg84",
      strid = 25202
    },
    [4] = {
      name = "TemplateBkg15",
      strid = 520
    },
    [5] = {
      name = "TemplateBkg5",
      strid = 25203
    }
  }
  self.define.DOWNBTN = {DOWNLOAD = 1, ENTER = 4}
  self.define.showType = {
    "survival_map",
    "recommend_quit_map"
  }
  self.define.commendType = 1
  self.define.MaxMapCount = 9
  self.define.downloading = false
  self.enableEscapeClose = true
  self.enableRecordMapListCache = false
  self.enableServer = false
end

function PopularRecommendCtrl:Start()
end

function PopularRecommendCtrl:Refresh()
  self.model:InitConfigList()
  if (not ClientCurGame or not ClientCurGame:isInGame()) and self.model:IsNeedClose() then
    GetInst("UIManager"):Close("PopularRecommend")
    return
  end
  self:Show()
end

function PopularRecommendCtrl:Reset()
end

function PopularRecommendCtrl:CloseBtnClicked()
  local todayHide = self.model:GetByKey("todayHide")
  if todayHide then
    local date = os.date("%Y-%m-%d")
    setkv("PopularRecommend_today_hide_date", date)
  end
  GetInst("UIManager"):Close("PopularRecommend")
end

function PopularRecommendCtrl:Load()
  self:AddGameEvent()
  local file_name_, download_ = getLuaConfigFileInfo("room_topic")
  
  local function resp(ret)
    self:RecommendMapFrameCB(ret)
  end
  
  local status = xpcall(function()
    ns_http.func.downloadLuaConfig(file_name_, download_, ns_data.cf_md5s.room_topic, resp, "cdn")
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeMap", MNSandbox.SandboxContext())
  end)
  print("DownloadMap status: ", status)
end

function PopularRecommendCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    self:Event()
  end)
end

function PopularRecommendCtrl:RecommendMapFrameCB(ret)
  print("Jackie>>>>>PopularRecommendCtrl", "RecommendMapFrameCB", ret)
  if ret then
    for k, v in ipairs(ret) do
      local mapList = v.map_list
      if mapList then
        break
      end
    end
  end
end

function PopularRecommendCtrl:Show()
  local param = self.model:GetIncomingParam()
  if param.type == self.define.showType[1] then
    if self:IsShowRecommend() then
      self.enableServer = false
      self.view:ShowRightFrame(false)
      local multiUrl = self.model:GetMultiUrl()
      local miniworkUrl = self.model:GetMiniUrl()
    else
      GetInst("UIManager"):Close("PopularRecommend")
      return
    end
  else
    self.enableServer = true
    self.view:ShowRightFrame(true)
  end
  if GetInst("MiniWorksService"):CheckIfMainIdsEmpty() then
    GetInst("MiniWorksService"):ReqMainInfo()
    return
  end
  local localConfig = self.model:GetLocalConfig()
  if localConfig.gallery == 1 then
    GetInst("MiniWorksService"):DoMainCommendRandom(self.define.commendType)
    GetInst("MiniWorksService"):ReqMainMaps(self.define.commendType, GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType), {justRefresh = false})
  else
    self.model:SortMapList()
  end
  self:ReportPopularRecommendMapEvent("SHOWUI")
  if self.model then
    local maplist = self.model:GetMapsList()
    if maplist and 0 < #maplist then
      local mapids_str = table.concat(maplist, "_")
      self:ReportPopularRecommendMapEvent("RECORDMAPS", mapids_str)
    else
      self.enableRecordMapListCache = true
    end
  end
end

function PopularRecommendCtrl:UpDateList()
  self.model:SortMapList()
end

function PopularRecommendCtrl:Event()
  if arg1 == "GE_WORLD_CHANGE" then
  end
end

function PopularRecommendCtrl:UpdateListView()
  local maplist = self.model:GetMapsList()
  if 0 < #maplist then
    self.view:ShowErrorFrame(false)
    getglobal("PopularRecommendListView"):initData(866, 800, 0, 3)
    if self.enableRecordMapListCache then
      self.enableRecordMapListCache = false
      local mapids_str = table.concat(maplist, "_")
      self:ReportPopularRecommendMapEvent("RECORDMAPS", mapids_str)
    end
  else
    self.view:ShowErrorFrame(true)
  end
end

function PopularRecommendCtrl:tableCellAtIndex(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "PopularRecommendListViewMap" .. uiidx, "PopularRecommendMap", "PopularRecommendListView")
  else
    cell:Show()
  end
  local index = idx + 1
  local mapList = self.model:GetMapsList()
  local maps = mapservice.mapInfoCache
  local owid = tonumber(mapList[index])
  local map = maps[owid]
  if map then
    cell:SetClientUserData(0, index)
    SetMiniWorksMainListMapItemInfo(self.define.commendType, cell:GetName(), map)
  else
    cell:Hide()
  end
  return cell
end

function PopularRecommendCtrl:numberOfCellsInTableView(tableView)
  local maplist = self.model:GetMapsList()
  local count = #maplist
  if count > self.define.MaxMapCount then
    count = self.define.MaxMapCount
  end
  return count
end

function PopularRecommendCtrl:tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 3)
  local colidy = math.mod(index + 1, 3)
  local width = 1000
  local item_h, offset_x = 230, 4
  return offset_x + 268 * colidx, 5, 258, item_h
end

function PopularRecommendCtrl:tableCellWillRecycle(tableView, cell)
  if not cell or type(cell) == "number" then
    return
  end
  cell:Hide()
end

function PopularRecommendCtrl:DownloadBtnClicked()
  local parentFrame = this:GetParentFrame()
  
  local function checkUI(parentFrame)
    local clientId = parentFrame:GetClientUserData(0)
    local listdata = GetInst("MiniWorksService"):GetMainCommendRandom(self.define.commendType)
    local owid = tonumber(listdata[clientId])
    if not owid then
      return
    end
    local clientId = parentFrame:GetClientUserData(0)
    local listdata = self.model:GetMapsList()
    local owid = tonumber(listdata[clientId])
    if not owid then
      return
    end
    local maps = mapservice.mapInfoCache
    local map = maps[owid]
    if not map then
      return
    end
    if HandleGmMapCommands(map) then
      return
    end
    local state = GetMapDownloadBtnState(map)
    local status = state.isWaiting and 5 or state.buttontype
    if status == self.define.DOWNBTN.DOWNLOAD and CurWorld then
      GoToMainMenu()
    elseif status == self.define.DOWNBTN.ENTER then
      GetInst("UIManager"):Close("PopularRecommend")
    end
    local num = 0
    local archiveNum = 0
    local uin = AccountManager:getUin()
    if map.author_uin == uin then
      archiveNum = GetCreateArchiveNum()
      num = CreateArchiveMaxNum()
    else
      archiveNum = GetDownArchiveNum()
      num = DownArchiveMaxNum()
    end
    local btnstate = GetMapDownloadBtnState(map)
    if archiveNum >= num and btnstate.buttontype == DOWNBTN_DOWNLOAD then
      if map.author_uin == uin and CanShowNotEnoughArchiveWithOperate(function()
        checkUI(parentFrame)
      end) then
        return
      end
      MessageBox(4, GetS(10))
      return
    end
    if status == self.define.DOWNBTN.ENTER and setReportParamsCache then
      print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>[PopularRecommendCtrl:DownloadBtnClicked]")
      setReportParamsCache("1003", "BACK_RECOMEND", "map", g_stat_game_src.archive_popup_to_single)
    end
    MapStatusBtnOnClick(parentFrame:GetName(), map, {
      fromUiLabel = 7,
      fromUiPart = nil,
      enter = 1
    }, self.define.commendType)
    if status == self.define.DOWNBTN.ENTER then
      self:ReportPopularRecommendMapEvent("ENTERMAP", owid)
    else
      self:ReportPopularRecommendMapEvent("READYDOWNLOAD", owid)
    end
  end
  
  checkUI(parentFrame)
end

function PopularRecommendCtrl:MapBtnClicked()
  local curClientId = this:GetClientUserData(0)
  local listdata = self.model:GetMapsList()
  local owid = tonumber(listdata[curClientId])
  if not owid then
    return
  end
  local param = self.model:GetIncomingParam()
  if param.type == "recommend_quit_map" and CurWorld then
    GoToMainMenu()
  end
  ShowMapDetailInfoPanel(self.define.commendType, owid, ArchiveInfo_Entrance.PopularRecommend)
end

function PopularRecommendCtrl:GetChangeInfo()
  local infos = {}
  local listdata = self.model:GetMapsList()
  local listview = getglobal("PopularRecommendListView")
  for i = 1, #listdata do
    local item = listview:cellAtIndex(i - 1)
    if item then
      table.insert(infos, {
        name = item:GetName(),
        owid = tonumber(listdata[i])
      })
    end
  end
  return infos
end

function PopularRecommendCtrl:SetTodayHide()
  local todayHide = self.model:GetByKey("todayHide")
  print("Jackie>>>>>PopularRecommendCtrl", "SetTodayHide>>>>todayHide is ", todayHide)
  self.view:SetTodayHide(not todayHide)
  self.model:SetByKey("todayHide", not todayHide)
end

function PopularRecommendCtrl:MultiPlayerBtn_OnClick()
  standReportEvent("32", "BACK_RECOMEND", "go_multi", "click")
  self:CloseBtnClicked()
  if gIsSingleGame then
    getglobal("SetMenuFrame"):Show()
    return
  end
  HideLobby()
  ShowMiniLobby()
  MiniLobbyFrameCenterMultiplayer_OnClick()
end

function PopularRecommendCtrl:MiniWorksBtn_OnClick()
  standReportEvent("32", "BACK_RECOMEND", "more_map", "click")
  HideLobby()
  self:CloseBtnClicked()
  getglobal("MiniWorksFrame"):Show()
end

function PopularRecommendCtrl:GotoScore()
  GetInst("UIManager"):Close("PopularRecommend")
  UIPackage:addPackage("miniui/miniworld/common")
  UIPackage:addPackage("miniui/miniworld/common_comp")
  UIPackage:addPackage("miniui/miniworld/c_miniwork")
  GetInst("MiniUIManager"):OpenUI("MakeComment", "miniui/miniworld/commentSystem", "MakeCommentAutoGen")
  local commentSvrInt = GetInst("CommentSystemInterface")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    commentSvrInt = GetInst("CommentSystemInterfaceNew")
  end
  commentSvrInt:SetCurInputMode(CommentSystemInterface_TipsMode.Sendmap)
end

function PopularRecommendCtrl:Exit()
  GetInst("UIManager"):Close("PopularRecommend")
  GoToMainMenu()
end

function PopularRecommendCtrl:IsShowRecommend()
  local push_time = self.model:GetByKey("push_time")
  if push_time == 0 then
    return false
  elseif push_time == 1 then
    local oldTime = getkv("recommendpop_map_date")
    local now_ = os.date("%m.%d-%H:%M:%S", getServerTime())
    local showTimes = getkv("recommend_map_time")
    if not oldTime or string.sub(oldTime, 1, 5) ~= string.sub(now_, 1, 5) then
      setkv("recommendpop_map_date", now_)
      return true
    else
      return false
    end
  elseif push_time == 2 then
    local cd = self.model:GetByKey("cd")
    local oldTime = getkv("recommendstrongpop_map_date") or 0
    local now_ = os.time()
    if 0 < cd and cd <= now_ - oldTime then
      setkv("recommendstrongpop_map_date", now_)
      return true
    else
      return false
    end
  else
    return true
  end
end

function PopularRecommendCtrl:ReportPopularRecommendMapEvent(type, data)
  print("[PopularRecommendCtrl:ReportPopularRecommendMapEvent]type:", type, data)
  local scene_id = self.enableServer and "1003" or "32"
  local extraData = {}
  if nil ~= data then
    extraData = {cid = data}
  end
  if type == "SHOWUI" then
    standReportEvent(scene_id, "BACK_RECOMEND", "page", "view")
    return
  end
  local event_code = ""
  if type == "RECORDMAPS" then
    event_code = "view"
  elseif type == "READYDOWNLOAD" then
    event_code = "map_download"
  elseif type == "DOWNLOADFINISH" then
    event_code = "map_downloaded"
  elseif type == "ENTERMAP" then
    event_code = "click"
  end
  local jsonData = JSON:encode(extraData)
  standReportEvent(scene_id, "BACK_RECOMEND", "map", event_code, {cid = data})
end
