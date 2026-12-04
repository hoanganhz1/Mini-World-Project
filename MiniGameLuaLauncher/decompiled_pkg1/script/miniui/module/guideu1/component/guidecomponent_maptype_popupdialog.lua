local GuideComponent_MapType_PopupDialog = Class("GuideComponent_MapType_PopupDialog")

local function handler(obj, method, params)
  return function(...)
    return method(obj, (...), params)
  end
end

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_MapType_PopupDialog", ...)
end

local MAP_OPERATE_STATUS = {
  UNDOWNLOAD = 1,
  DOWNLOADING = 2,
  DOWNLOADED = 3,
  isMapDownloading = function(self, status)
    return status == self.DOWNLOADING
  end,
  isMapDownloaded = function(self, status)
    return status == self.DOWNLOADED
  end
}

function GuideComponent_MapType_PopupDialog:InitComponent(container, componentNode, content)
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.mapStatus = MAP_OPERATE_STATUS.UNDOWNLOAD
  self.isOver = false
  self.rootNode = container:GetRoot()
  self.rootNode:setClickPass(false)
  self.label_standby = ""
  local btn_close = self.component:getChild("btn_close")
  local dlgCfg = self.stepData.param
  self.bClose = false
  if btn_close then
    _DebugGuideLog("\231\155\145\229\144\172\231\130\185\229\135\187\229\133\179\233\151\173\230\140\137\233\146\174")
    GetInst("MiniUIEventDispatcher"):addEventListener(btn_close, UIEventType_Click, handler(self, self.OnClickClose, true))
    btn_close:setVisible(dlgCfg.can_close)
  else
    _DebugGuideLog("btn_close \230\137\190\228\184\141\229\136\176", componentNode)
  end
  local title = self.component:getChild("r_title_choose")
  title:setText(dlgCfg.title)
  for i = 1, 3 do
    local optionCfg = dlgCfg.options[i]
    if not optionCfg then
      break
    end
    if self.label_standby == "" then
      self.label_standby = tostring(optionCfg.map_type_id)
    else
      self.label_standby = self.label_standby .. "-" .. tostring(optionCfg.map_type_id)
    end
    local btn_option = self.component:getChild("btn_maptype_" .. i)
    if btn_option then
      local t1 = btn_option:getChild("r_title_type")
      t1:setText(optionCfg.map_type)
      local c1 = btn_option:getChild("r_title_word")
      c1:setText(optionCfg.description)
      local loader = btn_option:getChild("loader_pic")
      if type(optionCfg.native_pic_path) == "function" then
        optionCfg.native_pic_path(function()
          return self.bClose
        end, loader)
      elseif type(optionCfg.native_pic_path) == "string" then
        loader:setURL(optionCfg.native_pic_path)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(btn_option, UIEventType_Click, function(...)
        self:OnClickOption(i, optionCfg, ...)
      end)
    else
      _DebugGuideLog("btn_option" .. i .. " \230\137\190\228\184\141\229\136\176")
    end
  end
  standReportEventWithLog(3910, "NEW_PLAYER_CONTENT", "-", "view", {
    standby2 = self.label_standby
  })
end

local function trimUrlFile1(url)
  local ret = url
  local pos = string.find(ret, "?")
  if pos then
    ret = string.sub(ret, 1, pos - 1)
  end
  pos = ns_advert.func.reverseFind(ret, "/")
  if pos then
    ret = string.sub(ret, pos + 1)
  end
  return ret
end

function GuideComponent_MapType_PopupDialog:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_MapType_PopupDialog:OnClickClose(obj, bClick)
  _DebugGuideLog("\229\133\179\233\151\173\233\133\141\231\189\174\229\188\185\231\170\151")
  self.isOver = true
  if self.owner then
    self.owner:Skip()
  end
  self.bClose = true
  if bClick then
    standReportEventWithLog(3910, "NEW_PLAYER_CONTENT", "close", "click", {
      standby2 = self.label_standby
    })
  end
end

function GuideComponent_MapType_PopupDialog:OnClickOption(idx, optionCfg, obj, ...)
  _DebugGuideLog("\231\130\185\229\135\187\233\133\141\231\189\174\229\188\185\231\170\151\233\128\137\233\161\185", string.format("game_type:%s, map_pool:%s", tostring(optionCfg.game_type), tostring(optionCfg.map_pool)), optionCfg)
  local eventTable = {
    standby2 = self.label_standby,
    standby3 = optionCfg.map_type_id,
    standby4 = GetCloudServerZone()
  }
  standReportEventWithLog(3910, "NEW_PLAYER_CONTENT", "prefer_label", "click", eventTable)
  GetInst("ReportGameDataManager"):NewGameLoadParam(3910, "NEW_PLAYER_CONTENT", "prefer_label")
  GetInst("MiniUIGuideMgr"):SetEnterFromV3Maptype(true)
  GetInst("MiniUIGuideMgr"):SetReportTable(eventTable)
  
  local function EnterMapByMapList()
    _DebugGuideLog("\228\189\191\231\148\168\229\156\176\229\155\190\233\133\141\231\189\174map_list")
    local length = optionCfg.map_list and #optionCfg.map_list or 0
    if 0 < length then
      math.randomseed(tostring(os.time()):reverse():sub(1, 7))
      local index = math.random(length)
      local mapId = optionCfg.map_list[index]
      _DebugGuideLog("\229\156\176\229\155\190\233\133\141\231\189\174\229\136\151\232\161\168\233\128\137\230\139\169mapId: ", tostring(mapId))
      ReqMapInfo({mapId}, EnterMap)
    else
      _DebugGuideLog("\229\156\176\229\155\190\233\133\141\231\189\174map_list\228\184\186\231\169\186")
    end
  end
  
  local function EnterMapByMapTag()
    threadpool:work(function()
      _DebugGuideLog("\228\189\191\231\148\168\232\129\148\230\156\186\229\164\167\229\142\133mapTag: ", tostring(optionCfg.map_tag))
      local mapRooms, label, requestid = GetInst("RoomService"):GetRoomMaps(optionCfg.map_tag)
      if mapRooms and 0 < #mapRooms then
        math.randomseed(tostring(os.time()):reverse():sub(1, 7))
        local index = math.random(#mapRooms)
        local mapId = mapRooms[index].map_type
        _DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\229\156\176\229\155\190mapId: ", tostring(mapId))
        ReqMapInfo({mapId}, EnterMap)
      else
        _DebugGuideLog("\232\129\148\230\156\186\229\164\167\229\142\133\230\136\191\233\151\180\229\136\151\232\161\168\228\184\186\231\169\186")
        EnterMapByMapList()
      end
    end)
  end
  
  if optionCfg.game_type == 1 then
    _DebugGuideLog("\229\141\149\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174")
    optionCfg.entrance = EEntrance.Multi_to_SingleGame
    
    function optionCfg.OnFinish(isOK)
      if self.owner then
        self.owner:Finish()
      end
    end
    
    GuideDownloadAndEnterMap(optionCfg.mapId, GuideEnterSingleMap, optionCfg, false)
  elseif optionCfg.game_type == 2 then
    _DebugGuideLog("\232\129\148\230\156\186\230\168\161\229\188\143\233\133\141\231\189\174")
    if optionCfg.map_pool == 1 then
      EnterMapByMapTag()
    else
      EnterMapByMapList()
    end
    self:OnClickClose()
  end
end

function GuideComponent_MapType_PopupDialog:EnterMap(mapInfo)
  if self.isOver then
    return
  end
  if false == self:CheckMapIsValid(mapInfo) then
    _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190 \229\156\176\229\155\190\231\137\136\230\156\172\228\184\141\229\140\185\233\133\141")
    return
  end
  _DebugGuideLog("\232\191\155\229\133\165\229\141\149\230\156\186\229\156\176\229\155\190")
  GetInst("MiniUIGuideMgr"):SetEntrance(EEntrance.Single_to_SingleGame)
  _DebugGuideLog("\232\183\179\232\189\172\229\183\165\229\157\138\229\141\149\230\156\186\229\136\155\233\128\160\229\156\176\229\155\190")
  local worldId = mapInfo.owid
  
  local function RequestEnterWorld_callback()
    local worldInfo = AccountManager:findWorldDesc(worldId)
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        if worldInfo then
          GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
        end
        if getglobal("RoomFrame") and IsRoomFrameShown() then
          CloseRoomFrame()
        end
        ShowLoadLoopFrame2(false)
        EnterWorld_ExtraSet("", 1)
        HideLobby()
        ShowLoadingFrame()
        ns_ma.ma_play_map_set_enter({where = "single"})
      end
    end)
  end
  
  RequestEnterWorld_callback()
  SetEnterMainMenuBy("multiplayer")
  self:OnClickClose()
end

function GuideComponent_MapType_PopupDialog:CheckMapIsValid(mapInfo)
  return CheckMapVersionIsValid(mapInfo)
end
