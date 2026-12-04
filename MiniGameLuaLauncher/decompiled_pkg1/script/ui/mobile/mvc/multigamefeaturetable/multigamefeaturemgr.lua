local multiGameFeatureMgr = Class("multiGameFeatureMgr")
local localOpenRoomInfo
local lastOpenFeatureTable = false

function multiGameFeatureMgr:Init()
  self:regEvent()
end

function multiGameFeatureMgr:regEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MultiGame_SetRoomLeftBtn, self.setRoomLeftBTNs, self)
  eventMgr:register(EnumGameEvent.MultiGame_OnEnterMap, self.OnEnterMap, self)
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowImmediately, self.onEnterLobby, self)
end

function multiGameFeatureMgr:OnEnterMap(eventName, mapId)
  print("upload enter map ", mapId)
  if localOpenRoomInfo and mapId and tonumber(localOpenRoomInfo.wid) == tonumber(mapId) then
    multiGameFeatureServer:ReportEnterMap(mapId)
    lastOpenFeatureTable = true
  end
end

function multiGameFeatureMgr:onEnterLobby()
end

function multiGameFeatureMgr:getABTestResult()
  local function ReqFeedBack()
    if self:getV2FeatureABTestResult() > 0 then
      self.getABTestOk = true
      
      threadpool:work(function()
        self:ReqMsg()
      end)
    else
      self.getABTestOk = false
    end
  end
  
  ReqFeedBack()
end

function multiGameFeatureMgr:setRoomLeftBTNs()
  self.cfg = self.cfg or {}
  local roomFrameVar = getRoomFrameVar()
  roomFrameVar.leftBtns = {
    {
      filterType = 1,
      bHide = false,
      nameID = 493,
      normalIcon = "icon_feature",
      checkIcon = "icon_feature",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 2,
      bHide = false,
      nameID = 15017,
      normalIcon = "icon_ranking_tab_n",
      checkIcon = "icon_ranking_tab_n",
      iconW = "36",
      iconH = "36",
      posX = 9,
      posY = -1
    },
    {
      filterType = 3,
      bHide = false,
      nameID = 20524,
      normalIcon = "icon_sort_tab_h",
      checkIcon = "icon_sort_tab_h",
      iconW = "36",
      iconH = "36",
      posX = 8,
      posY = -3
    },
    {
      filterType = 4,
      bHide = false,
      nameID = 41199,
      normalIcon = "icon_create_n",
      checkIcon = "icon_create_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 5,
      bHide = false,
      nameID = 55264,
      normalIcon = "icon_home_tab_n",
      checkIcon = "icon_home_tab_n",
      iconW = "36",
      iconH = "36",
      posX = 12,
      posY = -3
    }
  }
  GameEnum.eMultiRoomComId = {
    [1] = "New",
    [2] = "Leaderboard",
    [3] = "Maps",
    [4] = "Rooms",
    [5] = "Recent"
  }
  local mCardName = {
    "New",
    "Leaderboard",
    "Maps",
    "Rooms",
    "Recent"
  }
  if not self:GetCanUseFeatureTable() then
    SetRoommCardName(mCardName)
    RoomFrame_LeftBtnLayout()
    return
  else
    local featureLeft = {
      filterType = 1,
      bHide = false,
      nameID = 55059,
      normalIcon = "icon_all_n",
      checkIcon = "icon_all_n",
      iconW = "52",
      iconH = "52",
      posX = 8,
      posY = -3
    }
    table.insert(roomFrameVar.leftBtns, 1, featureLeft)
    table.insert(GameEnum.eMultiRoomComId, 1, "Feature")
    table.insert(mCardName, 1, "FeatureContent")
  end
  if self.tableName then
    roomFrameVar.leftBtns[1].cfgName = self.tableName
  end
  if self.tableNameStringId then
    roomFrameVar.leftBtns[1].nameID = self.tableNameStringId
  end
  SetRoommCardName(mCardName)
  RoomFrame_LeftBtnLayout()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "FeaturedContent", "view")
  local clickIndex = RoomFrameLeftBtn_OnClick_Last_id
  if clickIndex == nil then
    clickIndex = self:GetDefaultIndex()
  end
  RoomFrameLeftBtn_OnClick(clickIndex)
  if clickIndex <= 1 and IsRoomFrameShown() then
    multiGameFeatureMgr:OpenFeatureView()
  end
  lastOpenFeatureTable = false
end

function multiGameFeatureMgr:setCloudServerLobbyCtrl(cloudLobbyCtrl)
  local define = cloudLobbyCtrl.define
  define.TabBtns = {
    {
      filterType = 1,
      bHide = false,
      nameID = 3864,
      normalIcon = "icon_all_n",
      checkIcon = "icon_all_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 2,
      bHide = false,
      nameID = 418,
      normalIcon = "icon_adv_n",
      checkIcon = "icon_adv_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 3,
      bHide = false,
      nameID = 419,
      normalIcon = "icon_create_n",
      checkIcon = "icon_create_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 4,
      bHide = false,
      nameID = 420,
      normalIcon = "icon_battle_n",
      checkIcon = "icon_battle_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 7,
      bHide = false,
      nameID = 423,
      normalIcon = "icon_run_n",
      checkIcon = "icon_run_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 6,
      bHide = false,
      nameID = 422,
      normalIcon = "icon_puzzle_n",
      checkIcon = "icon_puzzle_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 5,
      bHide = false,
      nameID = 421,
      normalIcon = "icon_elec_n",
      checkIcon = "icon_elec_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 8,
      bHide = false,
      nameID = 3027,
      normalIcon = "icon_other_n",
      checkIcon = "icon_other_n",
      iconW = "52",
      iconH = "52"
    },
    {
      filterType = 9,
      bHide = true,
      nameID = 897,
      normalIcon = "icon_like",
      checkIcon = "icon_like",
      iconW = "52",
      iconH = "52"
    }
  }
  if not self:GetCanUseFeatureTable() then
    return
  end
  local featureTable = {
    filterType = 1,
    bHide = false,
    nameID = 1061,
    normalIcon = "icon_feature",
    checkIcon = "icon_feature",
    iconW = "52",
    iconH = "52"
  }
  table.insert(define.TabBtns, 1, featureTable)
  if self.tableName then
    define.TabBtns[1].cfgName = self.tableName
  end
  if self.tableNameStringId then
    define.TabBtns[1].nameID = self.tableNameStringId
  end
end

function multiGameFeatureMgr:changeIds(id)
  local ret = id - 1
  if id < 0 then
    return 11
  else
    return ret
  end
end

function multiGameFeatureMgr:OpenFeatureView(isClick)
  SetRoomFrameLevel(1500)
  getglobal("RoomFrameRightFrame"):Hide()
  getglobal("RoomFrameNSearchBtn"):Hide()
  getglobal("RoomFrameBottom"):Hide()
  local miniUIManager = GetInst("MiniUIManager")
  MiniLog("getV2FeatureABTestResult is", self:getV2FeatureABTestResult())
  if isClick then
    self:ReqMsg()
    self.isImmediatelyOpenFeatureView = true
  else
    MiniLog("multiGameFeatureMgr:OpenFeatureView", gDebugTraceback())
    if self:getV2FeatureABTestResult() == 1 then
      miniUIManager:OpenUI("featurePage", "miniui/miniworld/multi_game_feature", "multiGameFeatureAutoGen", {needAdapt = true})
    elseif self:getV2FeatureABTestResult() == 2 then
      miniUIManager:OpenUI("featurePage2", "miniui/miniworld/multi_game_feature", "v2GameFeatureAutoGen", {needAdapt = true})
    elseif self:getV2FeatureABTestResult() == 3 then
      miniUIManager:OpenUI("featurePage3", "miniui/miniworld/multi_game_feature", "v2GameFeatureAutoGen", {needAdapt = true})
    end
    self.isImmediatelyOpenFeatureView = false
  end
end

function multiGameFeatureMgr:IsShowingFeatureView()
  if not self:GetCanUseFeatureTable() then
    return
  end
  local clickIndex = RoomFrameLeftBtn_OnClick_Last_id
  if clickIndex == nil then
    clickIndex = self:GetDefaultIndex()
  end
  if clickIndex <= 1 and IsRoomFrameShown() then
    return true
  end
end

function multiGameFeatureMgr:CloseFeatureView()
  MiniLog("RoomFrame_Hide invoke", debug.traceback())
  local miniUIManager = GetInst("MiniUIManager")
  if self:getV2FeatureABTestResult() == 1 then
    miniUIManager:CloseUI("multiGameFeatureAutoGen")
  else
    miniUIManager:CloseUI("v2GameFeatureAutoGen")
  end
  multiGameFeatureServer:setRefreshData(nil)
end

function multiGameFeatureMgr:ReqMsg()
  print("invoke OnOepnLobby")
  multiGameFeatureServer:ReqConfig()
end

function multiGameFeatureMgr:GetCanUseFeatureTable()
  return true
end

function multiGameFeatureMgr:GetFeatureStatus()
  return self.featureStatus
end

function multiGameFeatureMgr:SetFeatureTableConfig(_cfg)
  self.cfg = _cfg
  if not self.cfg then
    self.featureStatus = 0
  else
    self.featureStatus = 1
  end
  CheckGuideDisplay()
end

function multiGameFeatureMgr:SetFeatureRoomInfos(_roomInfos)
  self.cfg.roomInfos = _roomInfos
end

function multiGameFeatureMgr:IsShowRoomAndPlayer()
  if self:getV2FeatureABTestResult() ~= 3 then
    return false
  end
  if self.cfg.basesetting and self.cfg.basesetting[1] and self.cfg.basesetting[1].show_roomplayer then
    return self.cfg.basesetting[1].show_roomplayer == 1
  end
  return false
end

function multiGameFeatureMgr:SetTableName(tableName)
  if tableName then
    if tonumber(tableName) then
      self.tableNameStringId = tonumber(tableName)
    else
      self.tableName = tableName
    end
  end
end

function multiGameFeatureMgr:SetCurrentOpenRoomInfo(roomInfo)
  self.currentOpenRoomInfo = roomInfo
  localOpenRoomInfo = roomInfo
end

function multiGameFeatureMgr:CheckMapUseCurrent(wid)
  local currentOpenRoomInfo = self.currentOpenRoomInfo
  if not currentOpenRoomInfo then
    return false
  end
  local ret = true
  ret = ret and tonumber(wid) == tonumber(currentOpenRoomInfo.wid)
  ret = ret and self:IsShowingFeatureView()
  ret = ret and self.currentOpenRoomInfo.map_cover and self.currentOpenRoomInfo.map_cover ~= ""
  return ret
end

function multiGameFeatureMgr:CheckMapNotShowDownLoadInfo(wid)
  local currentOpenRoomInfo = self.currentOpenRoomInfo
  if not currentOpenRoomInfo then
    return false
  end
  local isFeatureMap = tonumber(wid) == tonumber(currentOpenRoomInfo.wid)
  local isFeatureOpen = self:IsShowingFeatureView()
  local canNotCreateByFeature = self.currentOpenRoomInfo.mapsize == 1
  MiniLog("CheckMapNotShowDownLoadInfo", isFeatureMap, isFeatureOpen, canNotCreateByFeature)
  return canNotCreateByFeature and isFeatureOpen and isFeatureMap
end

function multiGameFeatureMgr:GetDefaultIndex()
  if not (self:GetCanUseFeatureTable() and self.cfg) or not self.cfg.basesetting then
    return 1
  end
  local ret = true
  for i, v in ipairs(self.cfg.basesetting) do
    ret = ret and check_apiid_ver_conditions(v)
    if v.register_day then
      local createTime = AccountManager:get_account_create_time() or 0
      local curTime = AccountManager:getSvrTime() or 0
      ret = ret and tonumber(v.register_day) * 86400 >= curTime - createTime
    end
    if v.playmap_num then
      ret = ret and #self.cfg.recent <= tonumber(v.playmap_num)
    end
  end
  if ret then
    return 1
  else
    return 2
  end
end

function multiGameFeatureMgr:SetFeatureCustomImg(mapImg, mapData)
  local url_list = {
    mapData.map_cover
  }
  local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(mapData.map_cover)
  if mapImg then
    mapImg:setIcon(mapservice.thumbnailDefaultTexture)
  end
  LoadDownloadThumbnail(url_list, cache_file_path, mapImg, mapData.cover_md5)
end

function multiGameFeatureMgr:SetFeatureCustomOldImg(ui_obj_name, mapData)
  local url_list = {
    mapData.map_cover
  }
  local cache_file_path = mapservice.downloadThumbnailRoot .. ns_advert.func.trimUrlFile(mapData.map_cover)
  print("download_thumb_url path=" .. cache_file_path)
  getglobal(ui_obj_name):SetTexture(mapservice.thumbnailDefaultTexture)
  DownloadThumbnail(url_list, cache_file_path, ui_obj_name)
end

function multiGameFeatureMgr:SetHasShowTip()
  GetIWorldConfig():setGameDataPath("GameData.FeatureTable", "mapTable", 1)
end

function multiGameFeatureMgr:GetCanShowTip()
  if GetIWorldConfig():getGameDataPath("GameData.FeatureTable", "mapTable") == 0 then
    return true
  end
  return false
end

function multiGameFeatureMgr:getV2FeatureABTestResult()
  local abResult = 3
  return abResult
end

function multiGameFeatureMgr:getV2HashTagNeedShow()
  if self.cfg and self.cfg.basesetting and next(self.cfg.basesetting) then
    for i, v in ipairs(self.cfg.basesetting) do
      if tonumber(v.hashtag_show) == 1 then
        return true
      end
    end
    return false
  else
    return false
  end
end

function multiGameFeatureMgr:getImmediatelyOpenFlag()
  return self.isImmediatelyOpenFeatureView
end

if not _G.multiGameFeatureMgr then
  _G.multiGameFeatureMgr = multiGameFeatureMgr:new()
end
