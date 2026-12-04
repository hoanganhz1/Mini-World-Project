local extraParams
local NewGuideStep = g_OverseaCusEnum.NewGuideStep
Room_Data = {
  password_record = {},
  cur_password = ""
}
t_Province = {
  "\230\156\170\231\159\165",
  "\229\177\177\232\165\191",
  "\232\190\189\229\174\129",
  "\229\144\137\230\158\151",
  "\233\187\145\233\190\153\230\177\159",
  "\230\177\159\232\139\143",
  "\230\181\153\230\177\159",
  "\229\174\137\229\190\189",
  "\231\166\143\229\187\186",
  "\230\177\159\232\165\191",
  "\229\177\177\228\184\156",
  "\230\178\179\229\141\151",
  "\230\185\150\229\140\151",
  "\230\185\150\229\141\151",
  "\229\185\191\228\184\156",
  "\230\181\183\229\141\151",
  "\229\155\155\229\183\157",
  "\232\180\181\229\183\158",
  "\228\186\145\229\141\151",
  "\233\153\149\232\165\191",
  "\231\148\152\232\130\131",
  "\233\157\146\230\181\183",
  "\229\143\176\230\185\190",
  "\229\140\151\228\186\172",
  "\229\164\169\230\180\165",
  "\228\184\138\230\181\183",
  "\233\135\141\229\186\134",
  "\229\185\191\232\165\191",
  "\229\134\133\232\146\153\229\143\164",
  "\232\165\191\232\151\143",
  "\229\174\129\229\164\143",
  "\230\150\176\231\150\134",
  "\233\166\153\230\184\175",
  "\230\190\179\233\151\168",
  "\230\178\179\229\140\151",
  "\228\184\173\229\155\189"
}
t_Isp = {
  "\230\156\170\231\159\165",
  "\231\148\181\228\191\161",
  "\232\129\148\233\128\154",
  "\231\167\187\229\138\168",
  "\231\189\145\233\128\154",
  "\233\147\129\233\128\154",
  "\230\156\137\231\186\191",
  "\233\149\191\230\177\159",
  "\229\185\191\231\148\181",
  "\233\149\191\229\159\142"
}
CurGetRoomNum = 0
local RoomThumbnailDir = "data/http/thumbs/"
local t_RoomCommonConfig = {flash_click = false}
local bPlayerRoomClicked = false
local mABResult = false
local bIsActiveFresh = false
local useSwagger = true
local currentSelectFrame = MultiplePlayFrameColumnEnum.map
local currentScene = CloudEnterGameScene.hall
local mRecentRequestID = -1
local mUIMapCardDict = {}
local mLastCellIdx = 1
local mCardName = {
  "AllContent",
  "AdventureContent",
  "CreativeContent",
  "BattleContent",
  "ParkourContent",
  "PuzzleContent",
  "ElectronicContent",
  "OtherContent"
}
CurChooseRoomIdx = 0
EnterRoomType = 0
local CurRoomListType = "RoomLobby"
local t_SearchRoomCloudServerRoom = {}
local bSearchRoomEmpty = false
LoginRoomClientIp = 0

function SetCurRoomListType(type)
  CurRoomListType = type
end

function GetRoommCardName()
  return mCardName
end

function SetRoommCardName(value)
  mCardName = value
end

local curLeftLabel = 1
local reqMapTime_r, reqMapClickedLabel
local createdRoomCount_r = 0
local report_room_page_load_success, report_room_load_start, report_room_load_success, report_room_load_interrupt, multi_lobby_display_request_id

function GetCurLeftLabel()
  return curLeftLabel
end

function GetCreatedRoomCount_r()
  return createdRoomCount_r
end

function SetCreatedRoomCount_r(count)
  createdRoomCount_r = count
end

function GetMultiLobbyDisplayRequestId()
  return multi_lobby_display_request_id
end

function SetMultiLobbyDisplayRequestId(val)
  multi_lobby_display_request_id = val
end

local mapShieldList = {}
local mapShieldCacheList = {}

function GetMapShieldCacheList()
  return mapShieldCacheList
end

local function GetWorldDesc(index)
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  local worldInfo
  if index <= myArchiveNum then
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(index - 1)
    if IsNewbieWorld(worldInfo.worldid) then
      if index < myArchiveNum then
        worldInfo = AccountManager:getMyWorldList():getWorldDesc(index)
        return worldInfo, 2
      else
        return nil, 1
      end
    elseif worldInfo.worldtype == 2 then
      return nil, 1
    elseif worldInfo.openpushtype >= 3 then
      return nil, 1
    else
      return worldInfo, 1
    end
  else
    return nil, 1
  end
end

function ReOpenRoom()
  print("kekeke ReOpenRoom")
  local info = EnterMainMenuInfo.ReopenRoomInfo
  AccountManager:createRoom(info.WorldType, info.RoomName, info.CreateRoomNum, info.Passworld, info.RoomDescTex, info.Text, info.CreateType, info.CreateRoomLimit, info.IsLanRoom, 0, info.ShareVersion and tonumber(info.ShareVersion) or 0, info.editorSceneSwitch)
  if not AccountManager:requestEnterWorld(info.WorldId, true) then
    ShowGameTips(GetS(146), 3)
    ShowMiniLobby()
    RequestLoginRoomServer()
    return
  end
  WWW_ma_multigame()
  ns_ma.ma_play_map_set_enter({where = "join_room3"})
  SetAllDisableItemPermits(true)
  ShowLoadingFrame()
  if info.WorldType == 0 then
    StatisticsTools:gameEvent("EnterSurviveWNum")
  elseif info.WorldType == 1 or info.WorldType == 3 then
    StatisticsTools:gameEvent("EnterCreateWNum")
  end
  StatisticsTools:gameEvent("CreateRoomNum")
end

mIsLanRoom = false
mComeBackInlineState = 0
local mIsOnekeyFastEnter = false
local mIsStarOnlineEnter = false
local mIsOpenMapFrame = false
local Room_List_Max_Num = 20
local mRoomRoomBoxUI = "RoomRoomBox"
local mRoomMapBoxUI = "RoomMapTypeRoomBox"
local mRoomRecentBoxUI = "RoomRecentBox"
local mMapRoomBoxUI = "MapRoomBox"
local mMapMapRoomUI = "MapMapBox"
local mFilterType = 1
local mRootName = "RoomFrame"

function GetIsOpenMapFrame()
  return mIsOpenMapFrame
end

function SetIsOpenMapFrame(bOpen)
  mIsOpenMapFrame = bOpen
end

function GetFilterType()
  return mFilterType
end

function GetRootName()
  return mRootName
end

function GetTopLeftMapCardCell()
  return getglobal("RoomMapTypeRoomBoxBtn" .. mLastCellIdx)
end

function SetTopLeftMapCardCell(idx)
  mLastCellIdx = idx
end

function SetCurrentSceneForCloudServer(scene)
  currentScene = scene
end

function GetPlayerRoomClickedState()
  return bPlayerRoomClicked
end

function SetPlayerRoomClickedState(bClicked)
  bPlayerRoomClicked = bClicked
end

function GetIsStartOnlineEnter()
  return mIsStarOnlineEnter
end

function SetIsStartOnlineEnter(isStrat)
  mIsStarOnlineEnter = isStrat
end

function SetIsActiveFresh(isActive)
  bIsActiveFresh = isActive
end

function GetIsActiveFresh()
  return bIsActiveFresh
end

local mAllRoomDropVar = {
  CurIndex = 1,
  Btns = {
    {name = 9068, type = 0},
    {name = 9069, type = 1},
    {name = 9070, type = 2}
  }
}
local t_RoomDownThumbnail = {
  beginIndex = 0,
  list = {}
}
local t_RoomTypeInfo = {
  {
    nameId = 427,
    uvname = "icon_adv_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 418,
    uvname = "icon_adv_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 419,
    uvname = "icon_create_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 420,
    uvname = "icon_battle_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 421,
    uvname = "icon_elec_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 422,
    uvname = "icon_puzzle_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 423,
    uvname = "icon_run_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 3027,
    uvname = "icon_other_mini.png",
    w = 24,
    h = 24
  },
  {
    nameId = 7570,
    uvname = "icon_video_mini.png",
    w = 24,
    h = 24
  }
}
local leftframebtnFirstName = "RoomFrameLeftFrameBox"
local mRoomFrameVar = {
  btnW = 128,
  btnH = 63,
  offsetY = 5,
  offsetTop = 0,
  CurLeftBtnIndex = 1,
  LastBtnIndex = 1,
  showLeftBtn = -1,
  leftBtns = {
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
      filterType = 5,
      bHide = false,
      nameID = 423,
      normalIcon = "icon_run_n",
      checkIcon = "icon_run_n",
      iconW = "52",
      iconH = "52"
    }
  }
}

function getRoomFrameVar()
  return mRoomFrameVar
end

local mRoomFrame_NetNameIDs = {9086, 9087}

function UpdateNetDelayUi(room_ui, pingms)
  local delay = getglobal(room_ui:GetName() .. "NetDelay")
  local netIcon = getglobal(room_ui:GetName() .. "NetIcon")
  if 1000 < pingms or pingms <= 0 then
    delay:SetText("N/A")
  end
  if 300 <= pingms or pingms <= 0 then
    delay:SetText(GetS(148))
    delay:SetTextColor(195, 49, 2)
    netIcon:SetTexUV("icon_wifi_red")
  elseif 100 <= pingms then
    delay:SetText(GetS(149))
    delay:SetTextColor(231, 141, 0)
    netIcon:SetTexUV("icon_wifi_orange")
  else
    delay:SetText(GetS(150))
    delay:SetTextColor(1, 194, 16)
    netIcon:SetTexUV("icon_wifi_green")
  end
end

function UpdateNetDelayFui(item, pingms)
  local delay = item:getChild("NetDelay")
  local netIcon = item:getChild("netIcon")
  if 1000 < pingms or pingms <= 0 then
    delay:setText("N/A")
  end
  if 300 <= pingms or pingms <= 0 then
    delay:setText(GetS(148))
    delay:setColor({
      r = 195,
      g = 49,
      b = 2
    })
    netIcon:setURL("ui://multi_game/img/icon_wifi_red")
  elseif 100 <= pingms then
    delay:setText(GetS(149))
    delay:setColor({
      r = 231,
      g = 141,
      b = 0
    })
    netIcon:setURL("ui://multi_game/img/icon_wifi_orange")
  else
    delay:setText(GetS(150))
    delay:setColor({
      r = 1,
      g = 194,
      b = 16
    })
    netIcon:setURL("ui://multi_game/img/icon_wifi_green")
  end
  delay:setText("")
end

function RoomFrameSetRoomTag(icon, font, index)
  if index == nil or index <= 0 or index > #t_RoomTypeInfo then
    if 100 < index then
      index = index - 100
      if index <= 0 or index > #t_RoomTypeInfo then
        return
      end
    else
      return
    end
  end
  icon:SetSize(t_RoomTypeInfo[index].w, t_RoomTypeInfo[index].h)
  icon:SetTexUV(t_RoomTypeInfo[index].uvname)
  font:SetText(GetS(t_RoomTypeInfo[index].nameId))
end

function RoomFrameSetRoomLabel(font, index)
  if index == nil or index <= 0 or index > #t_RoomTypeInfo then
    return
  end
  font:SetText(GetS(t_RoomTypeInfo[index].nameId))
end

function RoomFrameGetRoomLabelName(index)
  if index == nil or index <= 0 or index > #t_RoomTypeInfo then
    return GetS(3027)
  end
  return GetS(t_RoomTypeInfo[index].nameId)
end

function RoomFrame_OnLoad()
  this:setUpdateTime(0.5)
  RoomFrame_AddGameEvent()
  RoomFrame_LeftBtnLayout()
  UITemplateBaseFuncMgr:registerFunc("RoomFrameCloseBtn", RoomFrameBackBtn_OnClick, "\232\129\148\230\156\186\229\164\167\229\142\133\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("RoomFrameTitleName"):SetText(GetS(3443))
  getglobal("RoomFrameNoMapTipsTitleFrameName"):SetText(GetS(3769))
  getglobal("RoomFrameHelpBtn"):Hide()
  getglobal("RoomFrameTitleBkgHelp"):Hide()
  getglobal("RoomFrameTitleName"):SetAnchorOffset(30, 0)
  UITemplateBaseFuncMgr:registerFunc("CreateRoomFrameBodyCloseBtn", CreateRoomFrameTopCloseBtn_OnClick, "\229\136\155\229\187\186\230\136\191\233\151\180\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("CreateRoomFrameBodyTitleName"):SetText(GetS(9072))
  getglobal("RoomFrameWaterMarkFrame"):SetFrameLevel(1510)
  RegisterNormalRoomStatusChangeListener()
end

function GetRoomFrameSubUIDisplayType(component)
  if not component or type(component) ~= "string" then
    return 0
  end
  if component == "map_card" then
    return 3
  end
  if ns_data and ns_data.room_topic and ns_data.room_topic[component] then
    local configs = ns_data.room_topic[component]
    if check_apiid_ver_conditions(configs) and EmailBindingAwardCheckCondition6(configs.register_day) then
      return configs.tap
    else
      return configs.default or 0
    end
  end
  return 0
end

function UpdateMapCardDisplay(infos)
  if not infos then
    DebugRoomPrint("[UpdateMapCardDisplay]infos is nil")
    return
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
    multiGameCtrl:RefreshRoomNum()
  end
end

function UpdateCellDisplayType(cell, displayType, displayInfo)
  if not displayInfo or type(displayInfo) ~= "table" then
    DebugRoomPrint("[UpdateCellDisplayType] not displayInfo or type(displayInfo) ~= table")
    return
  end
  local buttonname = cell:GetName()
  local texCountTag = getglobal(buttonname .. "CountTag")
  local labCount = getglobal(buttonname .. "Count")
  local texCountTag2 = getglobal(buttonname .. "CountTag2")
  texCountTag2:Hide()
  local labCount2 = getglobal(buttonname .. "Count2")
  labCount2:Hide()
  if displayType == 3 then
    texCountTag:Show()
    texCountTag:SetTexUV("icon_home_mini")
    labCount:Show()
    labCount:SetText(displayInfo.totalRoom)
    texCountTag2:Show()
    texCountTag2:SetTexUV("icon_user_grey")
    labCount2:Show()
    labCount2:SetText(displayInfo.totalPlayer)
  elseif displayType == 2 then
    texCountTag:Show()
    texCountTag:SetTexUV("icon_user_grey")
    labCount:Show()
    labCount:SetText(displayInfo.totalPlayer)
  else
    texCountTag:Show()
    texCountTag:SetTexUV("icon_home_mini")
    labCount:Show()
    labCount:SetText(displayInfo.totalRoom)
  end
end

function RegisterNormalRoomStatusChangeListener()
  if AccountManager and type(AccountManager.service) == "table" then
    AccountManager.service:listento("rss.room_state_changed", OnNomalRoomStatusChange)
  end
end

local CacheNormalMapInfos = {}

function AddCacheNormalMapInfo(roomid, info)
  debugRoomLog("\230\143\146\229\133\165\230\153\174\233\128\154\230\136\191\233\151\180\230\142\168\233\128\129\230\182\136\230\129\175 roomID=", roomid, info)
  CacheNormalMapInfos[tostring(roomid)] = info
end

function GetCacheNormalMapInfo(roomid)
  return CacheNormalMapInfos[tostring(roomid)]
end

function OnNomalRoomStatusChange(content)
  if not g_roomFrameNormalRoomState then
    return
  end
  print("====================OnNomalRoomStatusChange====================")
  if not content and not content.content then
    return
  end
  
  local function updateBaseRoomCahce(data)
    local num = AccountManager:getNumRoom()
    for i = 1, num do
      local roomDesc = AccountManager:getIthRoom(i - 1)
      if roomDesc and roomDesc.owneruin == tonumber(data.roomid) then
        if data.state == 0 then
          roomDesc.game_stage = 0
          roomDesc.nplayers = roomDesc.nplayers >= roomDesc.maxplayers and roomDesc.maxplayers - 1 or roomDesc.nplayers
          AccountManager:updateRoomDesc(i - 1, roomDesc)
          break
        end
        if data.state == 1 then
          roomDesc.game_stage = 8
          AccountManager:updateRoomDesc(i - 1, roomDesc)
          break
        end
        if data.state == 2 then
          roomDesc.game_stage = 3
          roomDesc.locked = 1
          AccountManager:updateRoomDesc(i - 1, roomDesc)
          break
        end
        if data.state == 3 then
          roomDesc.game_stage = 3
          roomDesc.locked = 1
          AccountManager:updateRoomDesc(i - 1, roomDesc)
        end
        break
      end
    end
  end
  
  local function urlEncode(s)
    s = string.gsub(s, "%%(%x%x)", function(h)
      return string.char(tonumber(h, 16))
    end)
    return s
  end
  
  content.content = urlEncode(content.content)
  local ret, stateData = pcall(JSON.decode, JSON, content.content)
  if ret and type(stateData) == "table" and not ClientCurGame:isInGame() then
    debugRoomLog("room_state_changed stateData=", stateData)
    AddCacheNormalMapInfo(stateData.roomid, stateData)
    if IsUIFrameShown("RoomFrame") and currentSelectFrame == MultiplePlayFrameColumnEnum.room then
      local num = AccountManager:getNumRoom()
      for j = 1, #AllRoomManager.RoomsCache do
        local i = AllRoomManager.RoomsCache[j].roomid
        local roomDesc = AccountManager:getIthRoom(i - 1)
        if roomDesc and roomDesc.owneruin == tonumber(stateData.roomid) then
          if stateData.state == 0 then
            roomDesc.game_stage = 0
            roomDesc.nplayers = roomDesc.nplayers >= roomDesc.maxplayers and roomDesc.maxplayers - 1 or roomDesc.nplayers
            AccountManager:updateRoomDesc(i - 1, roomDesc)
            do
              local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
              local uiFrame = getglobal(mRoomRoomBoxUI)
              if not uiFrame then
                return
              end
              local listWidth = uiFrame:GetRealWidth2()
              local listHeight = uiFrame:GetRealHeight2()
              uiFrame:initData(listWidth, listHeight, row, 2, false)
              if IsNeedInsertRoomShowList(roomDesc, 1) then
                table.insert(RoomRoomBoxNormalRoomUpdateTaskData, {
                  time = 0,
                  index = i,
                  roomDesc = roomDesc
                })
              end
            end
            break
          end
          if stateData.state == 1 then
            roomDesc.game_stage = 8
            AccountManager:updateRoomDesc(i - 1, roomDesc)
            do
              local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
              local uiFrame = getglobal(mRoomRoomBoxUI)
              if not uiFrame then
                return
              end
              local listWidth = uiFrame:GetRealWidth2()
              local listHeight = uiFrame:GetRealHeight2()
              uiFrame:initData(listWidth, listHeight, row, 2, true)
              if IsNeedInsertRoomShowList(roomDesc, 1) then
                table.insert(RoomRoomBoxNormalRoomUpdateTaskData, {
                  time = 0,
                  index = i,
                  roomDesc = roomDesc
                })
              end
            end
            break
          end
          if stateData.state == 2 then
            roomDesc.game_stage = 3
            roomDesc.locked = 1
            AccountManager:updateRoomDesc(i - 1, roomDesc)
            do
              local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
              local uiFrame = getglobal(mRoomRoomBoxUI)
              if not uiFrame then
                return
              end
              local listWidth = uiFrame:GetRealWidth2()
              local listHeight = uiFrame:GetRealHeight2()
              uiFrame:initData(listWidth, listHeight, row, 2, true)
              if IsNeedInsertRoomShowList(roomDesc, 1) then
                table.insert(RoomRoomBoxNormalRoomUpdateTaskData, {
                  time = 0,
                  index = i,
                  roomDesc = roomDesc
                })
              end
            end
            break
          end
          if stateData.state == 3 then
            roomDesc.nplayers = roomDesc.maxplayers
            AccountManager:updateRoomDesc(i - 1, roomDesc)
            local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
            local uiFrame = getglobal(mRoomRoomBoxUI)
            if not uiFrame then
              return
            end
            local listWidth = uiFrame:GetRealWidth2()
            local listHeight = uiFrame:GetRealHeight2()
            uiFrame:initData(listWidth, listHeight, row, 2, true)
          end
          break
        end
      end
      updateBaseRoomCahce(content.content)
    end
    if GetInst("UIManager"):GetCtrl("MapRoom") and not ClientCurGame:isInGame() then
      GetInst("UIManager"):GetCtrl("MapRoom"):notifyUpdateNormalRoomState(stateData)
    end
  end
end

RoomRoomBoxNormalRoomUpdateTaskData = {}
RoomRoomBoxMapRoomUpdateTaskData = {}
local NorMalRoomRefreshTime = 0
local MapRoomRefreshTime = 0

function RoomRoomBoxNormalRoomItemUpdate(dt)
  if not g_roomFrameNormalRoomState then
    return
  end
  if IsUIFrameShown("RoomFrame") and currentSelectFrame == MultiplePlayFrameColumnEnum.room and not ClientCurGame:isInGame() then
    for k, item in pairs(RoomRoomBoxNormalRoomUpdateTaskData) do
      if item.time >= 5 then
        if item.index and item.roomDesc then
          AccountManager:removeRoomDesc(item.roomDesc)
          for k = #AllRoomManager.NorRoomsList, 1, -1 do
            if AllRoomManager.NorRoomsList[k].roomid == item.index then
              table.remove(AllRoomManager.NorRoomsList, k)
            end
          end
          for k = #AllRoomManager.RoomsCache, 1, -1 do
            if AllRoomManager.RoomsCache[k].roomid == item.index then
              table.remove(AllRoomManager.RoomsCache, k)
            end
          end
          item.roomDesc = nil
          AllRoomManager:ClearAllRooms()
          AllRoomManager:UpdateNormalRooms()
          local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
          local uiFrame = getglobal(mRoomRoomBoxUI)
          if not uiFrame then
            return
          end
          local listWidth = uiFrame:GetRealWidth2()
          local listHeight = uiFrame:GetRealHeight2()
          uiFrame:initData(listWidth, listHeight, row, 2, true)
        end
        table.remove(RoomRoomBoxNormalRoomUpdateTaskData, k)
      else
        item.time = item.time + dt
      end
    end
    NorMalRoomRefreshTime = NorMalRoomRefreshTime + dt
    if #AllRoomManager.RoomsCache < 8 and 120 <= NorMalRoomRefreshTime then
      RoomFrameBottomFlashBtn_OnClick()
      NorMalRoomRefreshTime = 0
    end
  else
    NorMalRoomRefreshTime = 0
  end
  local ctrl = GetInst("UIManager"):GetCtrl("MapRoom")
  if ctrl and ctrl.view and ctrl.view.root and ctrl.view.root:IsShown() and not ClientCurGame:isInGame() then
    for k, item in pairs(RoomRoomBoxMapRoomUpdateTaskData) do
      if item.time >= 5 then
        debugRoomLog("\229\174\154\230\151\182\228\187\187\229\138\161\229\136\183\230\150\176[RoomRoomBoxNormalRoomItemUpdate]item.time >= 5 item.index=", item.index)
        if item.index then
          ctrl.model:RemoveRoomCacheByIndex(item.index)
          local roomList = ctrl.model:GetRoomCaches()
          ctrl.view:UpdateRooms(roomList, item.fbdReport)
        end
        table.remove(RoomRoomBoxMapRoomUpdateTaskData, k)
      else
        item.time = item.time + dt
      end
    end
    MapRoomRefreshTime = MapRoomRefreshTime + dt
    if #ctrl.model:GetRoomCaches() < 3 and 120 <= MapRoomRefreshTime then
      ctrl:RefreshBtnClicked()
      MapRoomRefreshTime = 0
    end
  else
    MapRoomRefreshTime = 0
  end
end

function RoomFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.WorldChange, function(context)
    NewEventBridgeOldEvent(GameEventType.WorldChange, context)
    arg1 = GameEventType.WorldChange
    RoomFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.UpdateRoom, function(context)
    NewEventBridgeOldEvent(GameEventType.UpdateRoom, context)
    arg1 = GameEventType.UpdateRoom
    local ge = GameEventQue:getCurEvent()
    RoomFrame_OnEvent(arg1, ge)
  end)
  SubscribeGameEvent(nil, GameEventType.PingResult, function(context)
    NewEventBridgeOldEvent(GameEventType.PingResult, context)
    arg1 = GameEventType.PingResult
    RoomFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsconnectResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsconnectResult, context)
    arg1 = GameEventType.RsconnectResult
    local ge = GameEventQue:getCurEvent()
    RoomFrame_OnEvent(arg1, ge)
  end)
  SubscribeGameEvent(nil, GameEventType.CustomEvent, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomEvent, context)
    arg1 = GameEventType.CustomEvent
    RoomFrame_OnEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.RsConnectRentResult, function(context)
    NewEventBridgeOldEvent(GameEventType.RsConnectRentResult, context)
    arg1 = GameEventType.RsConnectRentResult
    RoomFrame_OnEvent()
  end)
end

function RoomFrame_OnEvent(_arg1, _ge)
  if GetInst("UIEvtHook"):EventHook(arg1, GameEventQue:getCurEvent()) then
    return
  end
  local RoomFrame = getglobal("RoomFrame")
  if arg1 == "GIE_UPDATE_ROOM" then
    if t_autojump_service.play_together.anchorUin > 0 and 0 >= t_autojump_service.play_together.csroomid then
      if CurRoomListType == "Search" then
        RoomCloseCircleFlag()
        local result = 1
        local failReason = 0
        local genid = 0
        local ge = GameEventQue:getCurEvent()
        if _ge.body and _ge.body.room then
          result = _ge.body.room.result or result
          failReason = _ge.body.room.failreason or failReason
          genid = _ge.genid or genid
        end
        t_autojump_service.play_together.OnRespSeachRoom(result, failReason, genid)
      end
    else
      if _ge and _ge.genid then
        local record_msg = {}
        local error_code = ETechRecordCode.OK
        if _ge.body and _ge.body.room and _ge.body.room.result then
          if _ge.body.room.result == 1 or _ge.body.room.failreason == -1 then
            error_code = ETechRecordCode.OK
            record_msg.result = _ge.body.room.result
            record_msg.failreason = _ge.body.room.failreason or ""
          else
            error_code = ETechRecordCode.Data_ERROR
            record_msg.result = _ge.body.room.result
            record_msg.failreason = _ge.body.room.failreason or ""
          end
        end
        TechRecordUtils.RecordResp(nil, ETechRecordType.Multi_Lobby_RoomList_Data, error_code, record_msg, nil, {
          request_id = tostring(_ge.genid)
        })
      end
      HandleEventRoomFrame_UpdateRoom()
    end
  elseif arg1 == "GIE_PING_RESULT" then
    if RoomFrame:IsShown() and CurRoomListType ~= "Search" then
      Log("GIE_PING_RESULT:")
      local ge = GameEventQue:getCurEvent()
      AllRoomManager:UpdateNetDelayByHostUin(ge.body.pingroom.uin, ge.body.pingroom.pingms, getglobal(mRoomRoomBoxUI))
    end
  elseif arg1 == "GIE_RSCONNECT_RESULT" then
    HandleEventRoomFrame_RsconnectResult(_arg1, _ge)
  elseif arg1 == "GE_WORLD_CHANGE" then
    if IsRoomFrameShown() then
      Log("RoomFrame: GE_WORLD_CHANGE: update download state:")
    end
  elseif "GIE_RSCONNECT_RENT_RESULT" == arg1 then
    local ge = GameEventQue:getCurEvent()
    EnterWorld_ExtraSet(ge.body.rentroomdata.detailreason)
    local result = ge.body.rentroomdata.result
    local detailreason = ge.body.rentroomdata.detailreason
    if getglobal("FriendChatFrame"):IsShown() then
      return HandleShareRoomRSRentConnect(result, detailreason)
    end
    HandleRoomRSRentConnect(result, detailreason)
  elseif arg1 == "GE_LUA_CUSTOM_EVENT" then
    local ge = GameEventQue:getCurEvent()
    local key, data = G_GameEvent_Lua_Custom_Event_Decode(ge.body.luaCustomEventData.data)
    if key == "Act_Concert_St_Sefresh" then
    end
  end
end

function RoomRefreshActivityConcertBtn()
  local objName = "RoomFrameBottomActivityConcert"
  local obj = getglobal(objName)
  if obj then
    obj:Hide()
    if ActivityConcertMgr:IsSwitch() and 1 == GetInst("MiNiMusicFestivalDataMgr"):GetXmyOpenStatus() then
      obj:Show()
      local textUi = getglobal(objName .. "Text")
      if textUi then
        textUi:SetText(ActivityConcertMgr:GetTitleName())
      end
    end
  end
end

function RoomGetLabelIndexByGameLabel(filterType)
  for i, v in ipairs(mRoomFrameVar.leftBtns) do
    if filterType == v.filterType then
      return i
    end
  end
  return 8
end

local MapTypeRoomsReport = {
  locked = false,
  dirty = false,
  reportInfos = {},
  gamelabel = 0,
  tick = 0,
  SetReportInfos = function(self, infos, gamelabel, requestid)
    self.reportInfos = infos or {}
    self.gamelabel = gamelabel or 1
    self.requestid = requestid
  end,
  Mark = function(self, index, shown)
    shown = shown or false
    if index and self.reportInfos[index] then
      local tmp = self.reportInfos[index]
      tmp._shown_ = tmp._shown_ or false
      if tmp._shown_ ~= shown then
        tmp._shown_ = shown
        if not self.locked and shown then
          self.dirty = true
        end
      end
    end
  end,
  Reset = function(self)
    self.reportInfos = {}
    self.gamelabel = 0
    self.locked = false
    self.dirty = false
  end,
  ResetTick = function(self)
    self.tick = 0
  end,
  Update = function(self)
    if self.dirty then
      self.tick = self.tick + 1
      if self.tick >= 3 then
        self:ResetTick()
        self:Report()
      end
    end
  end,
  Report = function(self, force)
    if force or not self.locked and self.dirty then
      local isOk = false
      local rp = {
        cid = {},
        slot = {},
        standby3 = {},
        standby1 = {}
      }
      for index, value in ipairs(self.reportInfos) do
        if value._shown_ then
          isOk = true
          table.insert(rp.cid, value.cid)
          table.insert(rp.slot, value.slot)
          table.insert(rp.standby3, value.standby3)
          table.insert(rp.standby1, value.recommendType or 0)
        end
      end
      if isOk then
        if self.requestid and ReportMgr and ReportMgr.setExpInfo then
          ReportMgr:setExpInfo(nil, nil, self.requestid)
        end
        rp.cid = table.concat(rp.cid, ",")
        rp.slot = table.concat(rp.slot, ",")
        rp.standby3 = table.concat(rp.standby3, ",")
        rp.standby1 = table.concat(rp.standby1, ",")
        standReportEvent("10", ReportGetFilterMutCID(self.gamelabel), "SmallMapCard", "view", rp)
        self.dirty = false
      end
    end
  end,
  ReportOne = function(self, index, oID, event)
    if index and self.reportInfos[index] then
      local rp = {
        cid = self.reportInfos[index].cid,
        slot = self.reportInfos[index].slot,
        standby3 = self.reportInfos[index].standby3,
        standby1 = self.reportInfos[index].recommendType or 0
      }
      if self.requestid and ReportMgr and ReportMgr.setExpInfo then
        ReportMgr:setExpInfo(nil, nil, self.requestid)
      end
      standReportEvent("10", ReportGetFilterMutCID(self.gamelabel), oID or "-", event or "-", rp)
    end
  end
}

function GetMapTypeRoomsReport()
  return MapTypeRoomsReport
end

function RoomFrame_OnUpdate()
  UpdateUI_WaterMark("RoomFrameWaterMarkFrameFont")
  GetMapTypeRoomsReport():Update()
  if regTryReqMapSchedule_universe and IsUIFrameShown("RoomFrameRoomNoRoom") and not bIsActiveFresh and not IsUIFrameShown("MiniWorksFrame") then
    regTryReqMapSchedule_universe()
    bIsActiveFresh = true
  end
  RoomRoomBoxNormalRoomItemUpdate(arg1)
end

function RoomFrame_OnShow()
  MiniLobbyFrameCenterOpeningMultiplayer = false
  LastOpenLobbyBaseUI = "RoomFrame"
  getglobal("RoomFrameRoomNoRoom"):Hide()
  CellDisplayType = GetRoomFrameSubUIDisplayType("map_card")
  local showRoomStartTime = getShowRoomStartTime()
  if showRoomStartTime then
    local showLobbyDuration = os.time() - showRoomStartTime
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "", "page_show", {
      standby1 = {
        sec_dur = showLobbyDuration,
        ping = AccountManager:getSelfPing()
      }
    })
    ReportEventToAppsFlyer("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "", "page_show")
    showRoomStartTime = nil
  end
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", "-", "view", {search_keyword = ""})
  if getglobal("RoomFrame") and getglobal("RoomFrame"):IsReshow() then
    return
  end
  print("tmd\232\176\131\231\148\168 RoomFrame_OnShow onshow")
  is_room_onshow = true
  local request_id = gen_gid()
  TechRecordUtils.RecordReq("10", ETechRecordType.Multi_Lobby_Show, nil, {request_id = request_id})
  local isMapCardGuide = false
  getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
  if GetInst("MiniUIGuideMgr") then
    GetInst("MiniUIGuideMgr"):HidePopupDialog()
    DebugGuideLog("[RoomFrame_OnShow]")
    if not getglobal("LoadingFrame"):IsShown() then
      GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
        SceneId = EGuideScene.Lobby
      })
      local isLockScroll = true
      local isPause = false
      
      local function onGuideFinish(isSkip, data)
        getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
      end
      
      local ret = GetInst("MiniUIGuideMgr"):U1CheckGuide({
        SceneId = EGuideScene.MultiLobby,
        HasMapList = true
      }, true, onGuideFinish)
      if ret then
        GetInst("MiniUIGuideMgr"):AddGuideBlock()
        local curStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
        if curStepData.SceneId == EGuideScene.MultiLobby then
          local guideId = curStepData.GuideId
          if guideId == EGuideId.Multi_Focus_QuickJoin or guideId == EGuideId.Multi_ForceFocus_QuickJoin then
            isLockScroll = false
          elseif guideId == EGuideId.Multi_Popup_All then
            isLockScroll = true
          elseif guideId == EGuideId.Multi_Focus_MapCard then
            isMapCardGuide = true
            isPause = true
          end
        end
        if not isPause then
          GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
          GetInst("MiniUIGuideMgr"):ContinueCurGuide()
          GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
          threadpool:work(function()
            threadpool:wait(0)
            CheckGuideDisplay()
          end)
        end
      end
      if isLockScroll and GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
        getglobal("RoomMapTypeRoomBox"):setSlidingY(false)
      end
    end
  else
    DebugGuideLog("\230\151\160\230\179\149\232\142\183\229\143\150MiniUIGuideMgr")
  end
  RoomRefreshActivityConcertBtn()
  Log("RoomFrame_OnShow: Enter!")
  MapDownloadReportMgr:SetFrameName(ReportDefine.frameDefine.RoomFrame)
  local mapTypeRoomCache = AllRoomManager:GetMapTypeRoomCache(getRoomName())
  mapTypeRoomCache:InstallCallBack({ResponseCallBack = RefreshMapTypeRoomsUI})
  PlayerRoomBtnHandleByABResult(2, true, isMapCardGuide)
  InitRoomList()
  RoomFrameNetModeBtn_Init()
  mAllRoomDropVar.CurIndex = 1
  AccountManager:setNearbySwitch(false)
  AccountManager:needGetRoomPic(true)
  standReportNormalComp()
  if GetClientInfo():isPC() or GetChannelConfig():getVersionParamInt("JoinRoomQREnabled", 0) == 0 then
    getglobal("RoomFrameScanBtn"):Hide()
  else
    getglobal("RoomFrameScanBtn"):Show()
  end
  statisticsGameEventNew(650, "RoomFrame")
  getglobal("RoomFrameLeftFrameMyServer"):Hide()
  AdvertCommonHandle:ShowAdvert(23, ADVERT_PLAYTYPE.AUTOSHOW_DIALOG)
  getglobal("RoomFrameBackBtn"):Hide()
  getglobal("RoomFrameCloseBtn"):Show()
  RoomFrame_BuriedDatapoints()
  if MiniStandInData then
    local data = MiniStandInData()
    data.sceneInfo.scene_id = "10"
    data.eventinfo.comp_id = "-"
    data.eventinfo.event_code = "view"
    if mIsOpenMapFrame then
      data.sceneInfo.card_id = "MINI_MUTIPLAYERLOBBY_SPECCON_1"
    else
      data.sceneInfo.card_id = "MINI_MUTIPLAYERLOBBY_CONTAINER_1"
    end
    ReportMgr:standReport(data)
    Log("~!~!~!~!~!~!~! \232\129\148\230\156\186\229\164\167\229\142\133\230\161\134\230\158\182 \232\129\148\230\156\186\229\164\167\229\142\133\230\161\134\230\158\182\230\160\143\231\155\174 view")
  end
  threadpool:work(function()
    CloudServerRoomAuthorityMgr:LoadCache()
    CSRoomNoticeMgr:LoadCache()
  end)
  threadpool:work(function()
    ResourceCenterInitResLib()
  end)
  if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
    NewbieGuideManager:StartOnlineHallMapGuide()
  end
  RoomFrame_HideOrShowSomeThing(true, "RoomFrameNSearchBtn")
  RoomFrame_HideOrShowSomeThing(false, "RoomFrameSearchBtn")
  if "MiniWork" == EnterMainMenuInfo.EnterMainMenuBy or "PlayerCenter" == EnterMainMenuInfo.EnterMainMenuBy then
  elseif not EnterMainMenuInfo.LobbyOnline then
    SetEnterMainMenuBy("multiplayer")
  end
  TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_Show, ETechRecordCode.OK, nil, nil, {request_id = request_id})
  ShowRoomFrame_NoviceGuideLogic()
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetSceneId(10)
    mgr:SetCardId(mCardName[1])
  end
  if multiGameFeatureMgr and multiGameFeatureMgr.getABTestResult then
    multiGameFeatureMgr:getABTestResult()
  end
  if multiGameFeatureMgr then
    multiGameFeatureMgr:setRoomLeftBTNs()
  end
end

function FastOnline(mapInfo)
  if not mapInfo or not mapInfo.owid then
    return
  end
  local type
  local whiteListResult = GetInst("RoomService"):ReqMapSupportQuickupRentMut({
    mapInfo.owid
  })
  if whiteListResult and whiteListResult.code == 0 then
    local data = whiteListResult.data
    if not data then
      return
    end
    for i = 1, #data do
      if mapInfo.owid == data[i].aid then
        type = data[i].type
        break
      end
    end
  end
  
  function EnterCloudRoom()
    SetMiniWorksOneKeyEnterRoomState(3)
    AccountManager:loginRoomServer()
    CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), mapInfo.owid)
  end
  
  function EnterNormalRoom()
    CurArchiveMap = mapInfo
    SetMiniWorksInfo("MiniWorksMapShare_CurrentMap", mapInfo)
    SetIsStartOnlineEnter(true)
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapInfo.owid, true)
  end
  
  if type == "cloud" or type == "test" and IsEnterFromCloudServer() then
    EnterCloudRoom()
  else
    EnterNormalRoom()
  end
end

function GetRoomFramePlayerRoomABTest()
  do return GetRoomFramePlayerRoomConfig() end
  if ABTestMgr.IsABHitExpAccount then
    local result1 = ABTestMgr.IsABHitExpAccount("work_hall_room_tag_01")
    local result2 = ABTestMgr.IsABHitExpAccount("work_hall_room_tag_02")
    if result1 then
      return 1
    elseif result2 then
      return 2
    end
  end
  return 0
end

function GetMapShieldConfig()
  if ns_version and ns_version.mapShield then
    local configs = ns_version.mapShield
    if configs.open == 1 then
      if check_apiid_ver_conditions(configs) then
        if configs.register_day then
          if EmailBindingAwardCheckCondition6(configs.register_day) then
            return true
          else
            return false
          end
        else
          return true
        end
      else
        return false
      end
    end
  end
  return false
end

function GetRoomFramePlayerRoomConfig()
  if ns_data and ns_data.room_topic and ns_data.room_topic.multiverse_or_player then
    local configs = ns_data.room_topic.multiverse_or_player
    if check_apiid_ver_conditions(configs) and EmailBindingAwardCheckCondition6(configs.register_day) then
      return configs.tap
    else
      return configs.default or 0
    end
  end
  return 0
end

function GetRoomFrameUseRecently()
  local isShow = false
  if ns_data and ns_data.room_topic and ns_data.room_topic.recentmaps then
    local configs = ns_data.room_topic.recentmaps
    if configs.open == 1 then
      if check_apiid_ver_conditions(configs) and EmailBindingAwardCheckCondition6(configs.register_day) then
        print("multiverse_or_player config is", configs)
        isShow = true
      end
    elseif configs.open == 2 then
      isShow = true
    else
      isShow = false
    end
  end
  return isShow
end

function SetRoomFrameRecentlyBtnShow()
  local isShow = GetRoomFrameUseRecently()
  if isShow then
    getglobal("RoomFrameRecentBtn"):Show()
  else
    getglobal("RoomFrameRecentBtn"):Hide()
  end
end

function SetRoomFrameMineBtnTxt()
  if GetRoomFrameUseRecently() then
    getglobal("RoomFrameLeftFrameMyServerName"):SetText(GetS(897))
  else
    getglobal("RoomFrameLeftFrameMyServerName"):SetText(GetS(6031))
  end
end

function GetCreateRoomBtnShowConfig()
  local configs
  if bPlayerRoomClicked then
    if ns_data and ns_data.room_topic and ns_data.room_topic.create_in_player then
      configs = ns_data.room_topic.create_in_player
    end
  elseif ns_data and ns_data.room_topic and ns_data.room_topic.create_in_multiverse then
    configs = ns_data.room_topic.create_in_multiverse
  end
  if configs then
    if configs.open == 1 then
      if check_apiid_ver_conditions(configs) then
        if EmailBindingAwardCheckCondition6 and EmailBindingAwardCheckCondition6(configs.register_day) then
          getglobal("RoomFrameBottomCreateRoom"):Hide()
        end
      else
        getglobal("RoomFrameBottomCreateRoom"):Show()
      end
    elseif configs.open == 2 then
      getglobal("RoomFrameBottomCreateRoom"):Show()
    else
      getglobal("RoomFrameBottomCreateRoom"):Show()
    end
  end
end

function GetFastJoinBtnShowConfig()
  local configs
  if currentSelectFrame == MultiplePlayFrameColumnEnum.room then
    if ns_data and ns_data.room_topic and ns_data.room_topic.create_in_player then
      configs = ns_data.room_topic.fast_join_player
    end
  elseif currentSelectFrame == MultiplePlayFrameColumnEnum.map and ns_data and ns_data.room_topic and ns_data.room_topic.create_in_multiverse then
    configs = ns_data.room_topic.fast_join_multiverse
  end
  local isShow = true
  if configs and configs.open == 1 and check_apiid_ver_conditions(configs) and EmailBindingAwardCheckCondition6(configs.register_day) then
    isShow = false
  end
  return isShow
end

function InitRoomList()
  SetCurRoomListType("RoomLobby")
  local shouldJump = mRoomFrameVar.showLeftBtn
  if shouldJump and 0 < shouldJump and shouldJump <= #mRoomFrameVar.leftBtns then
    RoomFrame_LeftBtnState(shouldJump)
    mRoomFrameVar.showLeftBtn = -1
  else
    RoomFrame_LeftBtnState(1)
  end
end

function RoomFrame_Hide()
  unRegTryReqMapSchedule_universe()
  MapDownloadReportMgr:ClearFrameName()
  AccountManager:needGetRoomPic(false)
  RoomCloseCircleFlag()
  CurGetRoomNum = 0
  getglobal("RoomFrameInfo"):Hide()
  if mComeBackInlineState == 1 then
    mComeBackInlineState = 0
  end
  threadpool:work(function()
    threadpool:wait(0)
    if GetGuideStep() and not getglobal("RoomFrame"):IsShown() then
      getglobal("RoomFrameBottomFastEnterBtnFinger"):Hide()
      SetGuideStep(nil)
    end
  end)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    threadpool:work(function()
      threadpool:wait(0.5)
      if not getglobal("LoadingFrame"):IsShown() and not getglobal("PlayMainFrame"):IsShown() then
        getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
      end
    end)
  end
  local roomCahce = AllRoomManager:GetMapTypeRoomCache("RoomFrame")
  if roomCahce then
    roomCahce:ClearUnusedMapRoomCache("")
  end
  if multiGameFeatureMgr then
    multiGameFeatureMgr:CloseFeatureView()
  end
  if MultiGameNewAndRankServer and MultiGameNewAndRankServer.resetPullDataFlag then
    MultiGameNewAndRankServer:resetPullDataFlag()
  end
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
    multiGameCtrl.view.widgets.roomTable:setNumItems(0)
  end
  miniUIManager:CloseUI("multiGameAutoGen")
  threadpool:work(function()
    threadpool:wait(0.05)
    strongPopQueueSet:AddInfo()
  end)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {pageName = "RoomFrame"})
end

function InFunc_HideRoomFrame()
  if ReportMgr and ReportMgr.setExpInfo then
    ReportMgr:setExpInfo(nil, nil, "")
  end
  CloseRoomFrame()
  if (not ClientCurGame or not ClientCurGame:isInGame()) and not IsLobbyShown() then
    if IsUIStageEnable then
      UIStageDirector:popupStage(true)
      if not UIStageDirector:getTopStage() then
        ShowMiniLobby()
      end
    else
      ShowMiniLobby()
    end
  end
  GetInst("ExternalRecommendMgr"):ClearJumpRoomFrameInfo()
end

local roomMapTypeRoomBoxRoomDatas = {}

function RoomRecentBox_numberOfCellsInTableView(tableView)
  return #roomMapTypeRoomBoxRoomDatas
end

function RoomRecentBox_tableCellSizeForIndex(tableview, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function RoomRecentBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function RoomRecentBox_OnMovieFinished()
end

function RoomRecentBox_OnMouseScrollPosition()
end

function RoomRecentBox_tableCellAtIndex(tableView, index)
  local i = index + 1
  local templateName = "MapTypeRoomTemplate"
  local uiFrame = getglobal(mRoomRecentBoxUI)
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. uiIndex
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  if not cell then
    return
  end
  cell:Hide()
  local buttonname = cell:GetName()
  local roomDesc = RoomMapTypeRoomBox_getCellDataAtIndex(i)
  if roomDesc == nil then
    cell:Hide()
    cell:SetClientUserData(0, 0)
  else
    if roomDesc.map_info and roomDesc.map_info.owid then
      mUIMapCardDict[tostring(roomDesc.map_info.owid)] = cell
    end
    GetMapTypeRoomsReport():ResetTick()
    GetMapTypeRoomsReport():Mark(i, true)
    cell:SetClientString(tostring(roomDesc.map_info and roomDesc.map_info.owid or ""))
    cell:SetClientUserData(0, i)
    if not GetMapShieldConfig() then
      local shieldBtn = getglobal(buttonname .. "MapShieldBtn")
      shieldBtn:Hide()
    else
      local res, reason = IsInShieldList(roomDesc.map_type)
      if res then
        ShowShieldCover(i, reason, buttonname)
      else
        HideShieldCover(i, buttonname)
      end
    end
    local pic = getglobal(buttonname .. "Pic")
    local roomName = getglobal(buttonname .. "RoomName")
    local tag = getglobal(buttonname .. "Tag")
    local tagIcon = getglobal(buttonname .. "TagIcon")
    local count = getglobal(buttonname .. "Count")
    local recommend = getglobal(buttonname .. "Recommend")
    local recommendName = getglobal(buttonname .. "RecommendName")
    recommend:Hide()
    recommendName:Hide()
    local filteredRoomName = DefMgr:filterString(roomDesc.map_name)
    roomName:SetText(filteredRoomName)
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    GetMapThumbnail(roomDesc.map_info, pic:GetName(), nil, nil, true)
    getglobal(buttonname .. "MapShieldBtn"):Hide()
    local CellDisplayType = GetRoomFrameSubUIDisplayType("map_card")
    UpdateCellDisplayType(cell, CellDisplayType, {
      totalPlayer = roomDesc.player_count,
      totalRoom = roomDesc.room_count
    })
    if roomDesc.gamelabel then
      Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
    elseif roomDesc.label then
      Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
    end
  end
  local recentlyList = AccountManager:getMyRecentlyOpenedWorldList()
  if recentlyList then
    local isRecordRecent = false
    local startIndex = index + 1
    local totalCellCnt = recentlyList:GetWorldListRecentlyNum()
    if totalCellCnt and 0 <= totalCellCnt then
      if startIndex == totalCellCnt then
        isRecordRecent = true
      elseif startIndex == 4 then
        isRecordRecent = true
      end
      if isRecordRecent then
        DebugRoomPrint("\230\156\128\232\191\145\233\161\181\231\173\190\230\142\168\232\141\144\229\156\176\229\155\190\229\136\151\232\161\168\230\155\157\229\133\137")
        if mRecentRequestID and 0 < mRecentRequestID then
          local reportRoomCache = AllRoomManager:GetMapTypeRoomCache(GetRootName()):GetReportRoomCache(mRecentRequestID)
          if reportRoomCache then
            reportRoomCache.display = true
            AllRoomManager:GetMapTypeRoomCache(GetRootName()):TryReportRecommandMapInfo(mRecentRequestID)
          end
        end
      end
    end
  end
  cell:Show()
  return cell
end

function RoomFrameBackBtn_OnClick()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_TOP_1", "Close", "click")
  InFunc_HideRoomFrame()
  if WorksArchiveMsgCheck.isWorksInto then
    WorksArchiveMsgCheck.isWorksInto = false
    GoBackInfoFrame()
    if getglobal("ArchiveInfoFrameEx"):IsShown() then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
    return
  end
  local frameName = PEC_GetJumpToFrameName()
  if frameName ~= nil and frameName == "RoomFrame" then
    PEC_ShowHistoricalFrame()
  end
  JsBridge:PopFunction()
  statistics_9500_handler.upData()
  SaveShieldMaps2Local()
  HideRoomFrame_NoviceGuideUI()
end

function SaveShieldMaps2Local()
  local shieldList = getkv("MapShield") or {}
  for i = 1, #mapShieldCacheList do
    table.insert(shieldList, 1, mapShieldCacheList[i])
  end
  mapShieldCacheList = {}
  setkv("MapShield", shieldList)
end

function RoomFrameShowBackBtn(bShow)
  if bShow then
    getglobal("RoomFrameBackBtn"):Show()
    getglobal("RoomFrameCloseBtn"):Hide()
  else
    getglobal("RoomFrameBackBtn"):Hide()
    getglobal("RoomFrameCloseBtn"):Show()
  end
  report_room_load_interrupt()
end

function RoomFrameBackBackBtn_OnClick()
  RoomFrameShowBackBtn(false)
end

function UpdateRoomVersionTips()
  Log("UpdateRoomVersionTips:")
  local versionTips = getglobal("RoomFrameBottomVersionTxt")
  local latestVersion = GetClientInfo():clientVersionToStr(AccountManager:getRSLatestVersion())
  local curVersion = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  local text = GetS(361) .. curVersion .. "\t\t" .. GetS(571) .. latestVersion
  versionTips:SetText(text)
end

function RespRoomSearchMapsByUin()
  Log("RespRoomSearchMapsByUin")
end

local checkdelayroom = true

function RoomFrame_BuriedDatapoints()
  if checkdelayroom == true then
    local playeractive = AccountManager:get_active_days()
    local playermod
    if 2 <= playeractive then
      playermod = 1
    else
      playermod = 0
    end
    statisticsGameEventNew(56102, AccountManager:getUin(), playermod)
    checkdelayroom = false
    threadpool:work(function()
      threadpool:wait(300)
      checkdelayroom = true
    end)
  end
end

function RoomFrameNetModeBtn_Init()
  Log("RoomFrameNetModeBtn_Init: Enter!")
  for i = 1, 2 do
    local btnName = "RoomFrameTopNetBtn" .. i
    getglobal(btnName .. "Name"):SetText(GetS(mRoomFrame_NetNameIDs[i]))
  end
  if mIsLanRoom then
    TemplateSwitchBtn_SetState("RoomFrameTopNetChangeBtn", 2)
  else
    TemplateSwitchBtn_SetState("RoomFrameTopNetChangeBtn", 1)
  end
end

function RoomFrameTopNetSwitchBtn_OnClick()
  ShowNoRoomFrame(false)
  RoomFrameTopNetChangeBtn_OnClick()
end

function LanModeHideSomeFrame()
  Log("LanModeHideSomeFrame:")
  local hotMapBtn = getglobal("RoomFrameOpenmapBtn")
  if mIsLanRoom then
    hotMapBtn:Hide()
  else
    hotMapBtn:Show()
  end
end

function RoomFrameTopNetChangeBtn_OnClick()
  Log("RoomFrameTopNetChangeBtn_OnClick:")
  local id = 1
  if mIsLanRoom then
    id = 1
  else
    id = 2
  end
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_TOP_1", "WiFiSwift", "click", {
    button_state = tostring(id - 1)
  })
  RoomFrameNetModeBtn_OnClick(id, true)
end

function SetNoRoomTitle(titleName)
  local noRoomTitle = getglobal("RoomFrameRoomNoRoomTitle")
  if noRoomTitle then
    noRoomTitle:SetText(titleName)
  end
end

function RoomFrameNetModeBtn_OnClick(id, is_change)
  if id then
  else
    id = this:GetClientID()
  end
  print("RoomFrameNetModeBtn_OnClick: Enter!!! id ", id)
  if id == 1 then
    IsLan = false
    if AccountManager:isFreeze() then
      ShowGameTips(GetS(762), 3)
      return
    end
  else
    IsLan = true
    RoomFrameRoomLeftBtn_OnClick(2)
    RoomFrame_LeftBtnState(1)
  end
  local request_id = lobby_request_id
  if not is_open_optimize then
    request_id = gen_gid()
    TechRecordUtils.RecordReq(10, ETechRecordType.Multi_Lobby_ServerConfig, nil, {request_id = request_id})
  end
  if is_open_optimize or AccountManager:loginRoomServer(false, 0, request_id) then
    if total_cost_time and is_room_onshow then
      DebugCostTimePrint("\232\129\148\230\156\186\229\164\167\229\142\133-RoomFrameNetModeBtn_OnClick-loginRoomServer>step2 \232\176\131\231\148\168loginRoomServer ", ",total=", math.ceil((socket:gettime() - total_cost_time) * 1000))
    end
    if is_change then
      RoomshowCircleFlag(2)
    else
      RoomshowCircleFlag(1)
    end
    mIsLanRoom = IsLan
    RoomFrameNetModeBtn_State(id)
    if mIsLanRoom then
      TemplateSwitchBtn_SetState("RoomFrameTopNetChangeBtn", 2)
    else
      TemplateSwitchBtn_SetState("RoomFrameTopNetChangeBtn", 1)
    end
    LanModeHideSomeFrame()
    if not bPlayerRoomClicked and not IsLan then
      getglobal(mRoomRoomBoxUI):Hide()
      getglobal(mRoomMapBoxUI):Show()
    else
      getglobal(mRoomRoomBoxUI):Show()
      getglobal(mRoomMapBoxUI):Hide()
    end
    OpenRoomFrame()
  else
  end
  print("RoomFrameNetModeBtn_OnClick: End:")
end

function LanRoomDisableTypeBtn(IsLan)
  print("LanRoomDisableTypeBtn:")
  local openMapFrameBtn = getglobal("RoomFrameRoomLeftBtn")
  local openMapFrameBtnBkg = getglobal("RoomFrameRoomLeftBtnBkg")
  local hotMapBtn = getglobal("RoomFrameOpenmapBtn")
  if IsLan then
    openMapFrameBtn:Disable()
    openMapFrameBtnBkg:SetGray(true)
    hotMapBtn:Disable()
  else
    openMapFrameBtn:Enable()
    openMapFrameBtnBkg:SetGray(false)
    hotMapBtn:Enable()
  end
  for i = 1, #mRoomFrameVar.leftBtns do
    local leftFrame = leftframebtnFirstName
    local btnName = leftFrame .. "Btn" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local btnObj = getglobal(btnName)
    local normal = getglobal(btnName .. "Normal")
    local checked = getglobal(btnName .. "Checked")
    if IsLan then
      btnObj:Disable()
      normal:SetGray(true)
      checked:SetGray(true)
    else
      btnObj:Enable()
      normal:SetGray(false)
      checked:SetGray(false)
    end
  end
end

function RoomFrameNetModeBtn_State(id)
  print("RoomFrameNetModeBtn_State: Enter! id = " .. id)
  for i = 1, 2 do
    local btnName = "RoomFrameTopNetBtn" .. i
    local btnBkg = getglobal(btnName .. "Bkg")
    local btnText = getglobal(btnName .. "Name")
    local netChangeBtnTxt = getglobal("RoomFrameTopNetChangeBtnName")
    if i == id then
      btnBkg:Show()
      btnText:SetTextColor(255, 253, 233)
      netChangeBtnTxt:SetText(GetS(mRoomFrame_NetNameIDs[i]))
      netChangeBtnTxt:Show()
    else
      btnBkg:Hide()
      btnText:SetTextColor(178, 151, 107)
    end
  end
end

function RoomFrameRequestLoginRoomServer()
  print("RoomFrameRequestLoginRoomServer:")
  local id = 1
  RoomFrameNetModeBtn_OnClick(id)
end

function RoomFrameBottomFlashBtn_OnClick()
  Log("RoomFrameBottomFlashBtn_OnClick:")
  local cardIndex = 0
  if mIsOpenMapFrame then
    cardIndex = 8
  elseif GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
    cardIndex = 16
  end
  local gamelabel = GetFilterType()
  if gamelabel and 0 < gamelabel and gamelabel < 9 then
    standReportEvent("10", reportCardName[cardIndex + gamelabel], "Refresh", "click")
  else
    standReportEvent("10", reportCardName[cardIndex + 1], "Refresh", "click")
  end
  statistics_9500_handler.upData()
  if t_RoomCommonConfig.flash_click then
    ShowGameTipsWithoutFilter(GetS(31028))
    return
  end
  report_room_load_interrupt()
  UpdateMapOrRoomPage()
  t_RoomCommonConfig.flash_click = true
  threadpool:work(function()
    threadpool:wait(1)
    t_RoomCommonConfig.flash_click = false
  end)
end

function RoomFrame_LeftBtnLayout()
  Log("NewStoreFrame_LeftBtnLayout: Enter!")
  local leftFrame = leftframebtnFirstName
  local planeUI = leftFrame .. "Plane"
  local y = mRoomFrameVar.offsetTop
  TemplateTabBtn_Init("RoomFrameLeftFrameBoxBtn", mRoomFrameVar.leftBtns, planeUI, "topleft", 0)
  RoomFrame_LeftBtnState(1, true)
end

function RoomFrame_LeftBtnState(id, firstLoad)
  Log("RoomFrame_LeftBtnState: id = " .. id)
  local cardIndex = 0
  if mIsOpenMapFrame then
    cardIndex = 8
  elseif GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
    cardIndex = 16
  end
  for i = 1, #mRoomFrameVar.leftBtns do
    local btnName = leftframebtnFirstName .. "Btn" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local name = getglobal(btnName .. "Name")
    local normal = getglobal(btnName .. "Normal")
    local checked = getglobal(btnName .. "Checked")
    local icon = getglobal(btnName .. "Icon")
    if id == i then
      mRoomFrameVar.LastBtnIndex = mRoomFrameVar.CurLeftBtnIndex
      mRoomFrameVar.CurLeftBtnIndex = id
      AllRoomManager.CurLeftBtnIndex = id
      normal:Hide()
      checked:Show()
      name:SetTextColor(255, 153, 63)
      icon:SetTexUV(mRoomFrameVar.leftBtns[i].checkIcon)
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(158, 225, 231)
      icon:SetTexUV(mRoomFrameVar.leftBtns[i].normalIcon)
    end
    if mRoomFrameVar.leftBtns[i].posX and mRoomFrameVar.leftBtns[i].posY then
      icon:SetAnchorOffset(mRoomFrameVar.leftBtns[i].posX, mRoomFrameVar.leftBtns[i].posY)
    else
      icon:SetAnchorOffset(3, 0)
    end
    name:SetAnchorOffset(36, 0)
  end
end

function RoomFrameLeftBtn_OnClick(id)
  SetCreatedRoomCount_r(0)
  report_room_load_interrupt()
  Log("RoomFrameLeftBtn_OnClick: Enter!")
  SetIsRsConnect(false)
  if id then
  else
    id = this:GetClientID()
  end
  if 1 <= id and id <= 8 then
    reqMapClickedLabel = GameEnum.eMultiRoomComId[id]
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", mCardName[id], "click")
    curLeftLabel = id
    local mgr = GetInst("ReportPathMgr")
    if mgr then
      mgr:SetCardId(mCardName[id])
    end
  end
  statistics_9500_handler.upData()
  if id == mRoomFrameVar.CurLeftBtnIndex then
    return
  end
  SetCurRoomListType("RoomLobby")
  RoomFrame_LeftBtnState(id)
  local pageName = multiGameManager:GetLeftTableSelectName(id)
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER", pageName, "click", {slot = id})
  if not IsUIFrameShown("RoomFrame") then
    return
  end
  local miniUIManager = GetInst("MiniUIManager")
  if id == 1 and multiGameFeatureMgr:GetCanUseFeatureTable() then
    multiGameFeatureMgr:OpenFeatureView(true)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "FeaturedContent", "click")
    miniUIManager:CloseUI("multiGameAutoGen")
  else
    multiGameFeatureMgr:CloseFeatureView()
    miniUIManager:OpenUI("multi_game", "miniui/miniworld/multi_game", "multiGameAutoGen", {
      openIndex = id - 1,
      needAdapt = true
    })
  end
  RoomFrameLeftBtn_OnClick_Last_id = id
end

function ShowDiffLabel(id)
  if multiGameFeatureMgr:GetCanUseFeatureTable() then
    id = id - 1
  end
  if GetMoreSurvivalABTest() and (id == 2 or id == 3) then
    RoomPlayerRoom_OnClick()
  else
    PlayerRoomBtnHandleByABResult(2, true, false)
  end
end

function RoomPlayerRoom_OnClick(bInit)
  if not bInit and currentSelectFrame == MultiplePlayFrameColumnEnum.room then
    return
  end
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(MultiplePlayFrameColumnEnum.room + 1)
  end
  bPlayerRoomClicked = true
  SetIsRsConnect(false)
  GetCreateRoomBtnShowConfig()
  SetIsOpenMapFrame(false)
  AccountManager:setNearbySwitch(false)
  getglobal(mRoomRoomBoxUI):Show()
  getglobal(mRoomMapBoxUI):Hide()
  if not bInit then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "PlayerRoom", "click", {button_state = "0"})
  end
  RoomFrame_SetColumClickShow(MultiplePlayFrameColumnEnum.room)
  if GetFastJoinBtnShowConfig() then
    getglobal("RoomFrameBottomFastEnterBtn"):Show()
  else
    getglobal("RoomFrameBottomFastEnterBtn"):Hide()
  end
  UpdateMapOrRoomPage()
  CheckGuideDisplay()
end

function UpdateMapOrRoomPage(isInit, requestId)
  print("\230\181\183\229\164\150\232\129\148\230\156\186\229\156\176\229\155\190 \232\175\183\230\177\130\230\139\137\229\143\150\229\156\176\229\155\190\230\136\150\230\136\191\233\151\180", gDebugTraceback())
  Log("UpdateMapOrRoomPage:")
  local reportFunc = GetReportRoomLoadStart()
  reportFunc()
  unRegTryReqMapSchedule_universe()
  MiniLog("current left index is", mRoomFrameVar.CurLeftBtnIndex)
  if mRoomFrameVar.CurLeftBtnIndex == _G.multiGameMapIndex then
    RoomshowCircleFlag(3)
    threadpool:work(function()
      local miniUIManager = GetInst("MiniUIManager")
      local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
      threadpool:wait(0)
      local extra_data
      extra_data = {
        request_id = requestId or gen_gid(),
        callback = function(record_msg)
          print("record_msg is", record_msg)
          TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_MapList_Data, record_msg.code, record_msg.msg, {
            http_code = record_msg.http_code,
            http_url = record_msg.http_url
          }, {
            request_id = record_msg.request_id
          })
        end
      }
      TechRecordUtils.RecordReq("10", ETechRecordType.Multi_Lobby_MapList_Data, nil, {
        request_id = extra_data.request_id
      })
      if multiGameCtrl then
        multiGameCtrl:StandMapReqInfo("request")
        local refreshIndex = multiGameCtrl.define.mapReqIndex[multiGameCtrl.define.currentSelectIndex]
        AllRoomManager:GetMapTypeRoomCache(GetRootName()):RequestMapRooms(false, refreshIndex, extra_data)
      end
    end)
  end
  if mRoomFrameVar.CurLeftBtnIndex == _G.multiGameRoomIndex then
    local user_data = {
      request_id = tostring(gen_gid())
    }
    local miniUIManager = GetInst("MiniUIManager")
    local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
    if multiGameCtrl then
      multiGameCtrl:StandRoomReqInfo("request")
    end
    ReqRoomByOwId("", nil, nil, user_data)
  end
  if mRoomFrameVar.CurLeftBtnIndex == _G.multiGameRecentIndex then
    local user_data = {
      request_id = tostring(gen_gid())
    }
    ReqRoomByOwId("", nil, nil, user_data)
  end
end

local isRsConnect = false

function SetIsRsConnect(isRsConn)
  isRsConnect = isRsConn
end

function RoomFrameRecent_OnClick(bInit)
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(MultiplePlayFrameColumnEnum.recent + 1)
  end
  RoomFrame_SetColumClickShow(MultiplePlayFrameColumnEnum.recent)
  if isRsConnect then
    SetIsRsConnect(false)
    DelayRefreshRecentMap()
  else
    RoomRecentBox_Refresh()
  end
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_4", "recently", "view")
  CheckGuideDisplay()
end

function RoomMapTypeRoomBox_InitRecentlyData()
  local widTable = {}
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  local roomNum = recentlyOpenedWorldList:GetWorldListRecentlyNum()
  for i = 0, roomNum - 1 do
    local roomData = recentlyOpenedWorldList:GetWorldListRecentlyByIndex(i)
    local wid = tonumber(roomData.m_mapType)
    if wid and not GetInst("CloudArchiveService"):IsMyCloudArchive(wid) and not GetInst("SocialHallDataMgr"):IsSocialMap(wid) then
      table.insert(widTable, wid)
    end
  end
  mRecentRequestID = gen_gid()
  local roomCahce = AllRoomManager:GetMapTypeRoomCache("RoomFrame")
  if roomCahce then
    DebugRoomPrint("\230\156\128\232\191\145\233\161\181\231\173\190\227\128\139\227\128\139request_id=", mRecentRequestID)
    local gamelabel = GetFilterType()
    roomCahce:RecordRecentRoomInfo(mRecentRequestID, widTable, {
      sceneId = "10",
      cardId = GetRoomLeftTabFromType(gamelabel),
      compId = "SmallMapCard"
    })
  end
  return widTable
end

function CommonFunction_GetMapInfoByMapId(mapId, onGetRoomCallBack)
  local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(mapId, nil, true, true) or {}
  local retTable = {}
  for wid, serverInfo in pairs(maps) do
    print("serverInfo is ", serverInfo)
    local data = {
      map_type = serverInfo.worldtype,
      thumbnail_url = serverInfo.download_thumb_url or "",
      thumbnail_md5 = serverInfo.download_thumb_md5 or "",
      thumbnail_ext = "",
      map_name = serverInfo.name,
      gamelabel = serverInfo.label or 1,
      gametype = serverInfo.worldtype,
      room_count = 0,
      player_count = 0,
      map_info = serverInfo,
      wid = wid,
      open = serverInfo.open
    }
    local TAG = "[\231\167\129\230\156\137\229\156\176\229\155\190][CommonFunction_GetMapInfoByMapId]"
    print(TAG, "data=", data)
    if serverInfo.open == 1 then
      table.insert(retTable, data)
    else
      print(TAG, "\228\184\141\230\152\190\231\164\186\229\135\186\230\157\165 mapId=", wid, ",name=", serverInfo.name)
    end
  end
  local normalRoomInfo = {}
  local cloudRoomInfo = {}
  local hasGetNormalRoom = false
  local hasGetCloudRoom = false
  
  local function onGetMsg()
    if hasGetNormalRoom and hasGetCloudRoom then
      for i, v in ipairs(retTable) do
        local serverInfo = v.map_info
        local data = v
        if cloudRoomInfo[tostring(serverInfo.owid)] then
          data.room_count = cloudRoomInfo[tostring(serverInfo.owid)].room_count + data.room_count
          data.player_count = cloudRoomInfo[tostring(serverInfo.owid)].player_count + data.player_count
        end
        if normalRoomInfo[tostring(serverInfo.owid)] then
          data.room_count = normalRoomInfo[tostring(serverInfo.owid)].room_count + data.room_count
          data.player_count = normalRoomInfo[tostring(serverInfo.owid)].player_count + data.player_count
        end
      end
      onGetRoomCallBack(retTable)
    end
  end
  
  local function onGetNormalRoom(tb)
    hasGetNormalRoom = true
    print("get normalRoom tb is", tb)
    normalRoomInfo = tb
    onGetMsg()
  end
  
  local function onGetCloudRoom(tb)
    hasGetCloudRoom = true
    print("get cloudRoom tb is", tb)
    cloudRoomInfo = tb
    onGetMsg()
  end
  
  GetInst("RoomService"):ReqMapNormalRoomInfo(mapId, onGetNormalRoom)
  local _IsReqCloud = false
  if not _IsReqCloud then
    local fakeCloudTb = {}
    for i, v in ipairs({mapId}) do
      fakeCloudTb[tostring(v)] = {
        room_count = 0,
        player_count = 0,
        cid = v
      }
    end
    onGetCloudRoom(fakeCloudTb)
  else
    GetInst("RoomService"):ReqMapCloudRoomInfo(mapId, onGetCloudRoom)
  end
end

function CommonFunction_GetBaseMapInfo(mapId, onGetRoomCallBack)
  local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(mapId, nil, true, true) or {}
  local retTable = {}
  for wid, serverInfo in pairs(maps) do
    print("serverInfo is ", serverInfo)
    local data = {
      map_type = serverInfo.worldtype,
      thumbnail_url = serverInfo.download_thumb_url or "",
      thumbnail_md5 = serverInfo.download_thumb_md5 or "",
      thumbnail_ext = "",
      map_name = serverInfo.name,
      gamelabel = serverInfo.label or 1,
      gametype = serverInfo.worldtype,
      room_count = 0,
      player_count = 0,
      map_info = serverInfo,
      wid = wid,
      open = serverInfo.open
    }
    local TAG = "[\231\167\129\230\156\137\229\156\176\229\155\190][CommonFunction_GetBaseMapInfo]"
    print(TAG, "data=", data)
    if serverInfo.open == 1 then
      table.insert(retTable, data)
    else
      print(TAG, "\228\184\141\230\152\190\231\164\186\229\135\186\230\157\165 mapId=", wid, ",name=", serverInfo.name)
    end
  end
  onGetRoomCallBack(retTable)
end

function RoomRecentBox_Refresh()
  local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
  local ret = recentlyOpenedWorldList:loadRecentlyPlayedMaps()
  local widTable = {}
  if ret then
    recentlyOpenedWorldList:GetWorldListRecentlyNum()
    widTable = RoomMapTypeRoomBox_InitRecentlyData()
    CommonFunction_GetBaseMapInfo(widTable, RoomMapTypeRoomBox_OnGetData)
    CommonFunction_GetMapInfoByMapId(widTable, RoomMapTypeRoomBox_OnGetData)
    local miniUIManager = GetInst("MiniUIManager")
    local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
    if multiGameCtrl then
      multiGameCtrl:RecentSmallMapCardStandbyRequest("success", widTable)
      return
    end
  else
    local miniUIManager = GetInst("MiniUIManager")
    local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
    if multiGameCtrl then
      multiGameCtrl:RecentPageListRender()
      multiGameCtrl:RecentSmallMapCardStandbyRequest("failed")
      return
    end
    local uiFrame = getglobal(mRoomRecentBoxUI)
    local listWidth = uiFrame:GetRealWidth2()
    local listHeight = uiFrame:GetRealHeight2()
    mUIMapCardDict = {}
    uiFrame:initData(listWidth, listHeight, 0, 2, false)
    getglobal("RoomFrameRoomNoRoom"):Show()
  end
end

function RoomMapTypeRoomBox_OnGetData(ret)
  SetTopLeftMapCardCell(1)
  roomMapTypeRoomBoxRoomDatas = ret
  local roomNum = #roomMapTypeRoomBoxRoomDatas
  local rp = {
    cid = {},
    slot = {},
    standBy3 = {}
  }
  for slot, roomInfo in ipairs(roomMapTypeRoomBoxRoomDatas) do
    table.insert(rp.cid, roomInfo.map_info.owid)
    table.insert(rp.slot, slot)
    table.insert(rp.standBy3, roomInfo.room_count)
  end
  rp.cid = table.concat(rp.cid, ",")
  rp.slot = table.concat(rp.slot, ",")
  rp.standBy3 = table.concat(rp.standBy3, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_4", "SmallMapCard", "view", rp)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
  else
    local uiFrame = getglobal(mRoomRecentBoxUI)
    local listWidth = uiFrame:GetRealWidth2()
    local listHeight = uiFrame:GetRealHeight2()
    mUIMapCardDict = {}
    uiFrame:initData(listWidth, listHeight, math.ceil(roomNum / 2), 2, false)
    if roomNum == 0 then
      getglobal("RoomFrameRoomNoRoom"):Show()
    end
  end
end

function RoomMapTypeRoomBox_Refresh()
  if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
    return
  end
  local rooms = AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local uiFrame = getglobal(mRoomMapBoxUI)
  local listWidth = uiFrame:GetRealWidth2()
  local listHeight = uiFrame:GetRealHeight2()
  mUIMapCardDict = {}
  SetTopLeftMapCardCell(1)
  uiFrame:initData(listWidth, listHeight, math.ceil(#rooms / 2), 2, false)
  ShowNoMapTypeRoomFrame(#rooms == 0)
end

function RoomFrame_SetColumClickShow(clickType)
  currentSelectFrame = clickType
  local btns = {
    [MultiplePlayFrameColumnEnum.map] = {
      name = "RoomFrameOpenmapBtn",
      plane = mRoomMapBoxUI,
      haveBottom = true
    },
    [MultiplePlayFrameColumnEnum.room] = {
      name = "RoomFramePlayerRoomBtn",
      plane = mRoomRoomBoxUI,
      haveBottom = true
    },
    [MultiplePlayFrameColumnEnum.recent] = {
      name = "RoomFrameRecentBtn",
      plane = mRoomRecentBoxUI,
      haveBottom = false
    }
  }
  for i, v in pairs(btns) do
    if i ~= clickType then
      RoomFrame_SetColumUp(v)
    else
      RoomFrame_SetColumClick(v)
    end
  end
  bPlayerRoomClicked = false
  SetIsOpenMapFrame(false)
  if currentSelectFrame == MultiplePlayFrameColumnEnum.room then
    bPlayerRoomClicked = true
  end
  getglobal("RoomFrameRoomNoRoom"):Hide()
  if btns[clickType].haveBottom then
    getglobal("RoomFrameBottom"):Show()
  else
    getglobal("RoomFrameBottom"):Hide()
  end
end

function RoomFrame_GetCurrentSelectFrame()
  return currentSelectFrame
end

function RoomFrame_SetColumClick(info)
  local btnName = info.name
  local plane = info.plane
  getglobal(btnName):SetSize(165, 48)
  getglobal(btnName .. "BgPic"):SetTexUV("tab_up_h")
  getglobal(btnName .. "Text"):SetTextColor(76, 76, 76)
  getglobal(plane):Show()
end

function RoomFrame_SetColumUp(info)
  local btnName = info.name
  local plane = info.plane
  getglobal(btnName):SetSize(160, 41)
  getglobal(btnName .. "BgPic"):SetTexUV("tab_up_n")
  getglobal(btnName .. "Text"):SetTextColor(191, 228, 227)
  getglobal(plane):Hide()
end

function ShowDifferentBtnByAB()
  if abRes == 0 then
    getglobal("RoomFrameOpenmapBtn"):SetAnchorOffset(54, 12)
    getglobal("RoomFrameOpenmapBtnBgPic"):Hide()
    getglobal("RoomFrameOpenmapBtnNormal"):Show()
    getglobal("RoomFrameOpenmapBtnChecked"):Show()
    getglobal("RoomFrameOpenmapBtnText"):SetText(GetS(9084))
  else
    getglobal("RoomFrameOpenmapBtnText"):SetText(GetS(21865))
    getglobal("RoomFrameOpenmapBtn"):SetAnchorOffset(54, 16)
    getglobal("RoomFrameOpenmapBtnBgPic"):Show()
    getglobal("RoomFrameOpenmapBtnNormal"):Hide()
    getglobal("RoomFrameOpenmapBtnChecked"):Hide()
    RoomFrame_SetColumClickShow(MultiplePlayFrameColumnEnum.map)
  end
end

function ReportHotMap(isClick)
  if MiniStandInData then
    local state = 0
    if GetIsOpenMapFrame() then
      state = 0
    else
      state = 1
    end
    local eventCode = "view"
    if isClick then
      eventCode = "click"
    end
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "HotMap", eventCode, {
      button_state = tostring(state)
    })
  end
end

function RoomFrameRoomLeftBtn_OnClick(id, bInit)
  MiniLog("RoomFrameRoomLeftBtn_OnClick: Enter!")
  local mgr = GetInst("ReportPathMgr")
  if mgr then
    mgr:SetLabelId(MultiplePlayFrameColumnEnum.map + 1)
  end
  statistics_9500_handler.upData()
  local isClick = false
  if abRes == 0 then
    if id then
      SetIsOpenMapFrame(id == 1)
    else
      local isOpenMap = GetIsOpenMapFrame()
      SetIsOpenMapFrame(not isOpenMap)
      isClick = true
    end
    ReportHotMap(isClick)
  else
    SetIsOpenMapFrame(false)
    if not bInit and MultiplePlayFrameColumnEnum.map == currentSelectFrame then
      return
    end
    if not id then
      isClick = true
      standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "Multiplayer", "click", {button_state = "0"})
    end
  end
  ShowDifferentBtnByAB()
  bPlayerRoomClicked = false
  GetCreateRoomBtnShowConfig()
  if GetFastJoinBtnShowConfig() then
    getglobal("RoomFrameBottomFastEnterBtn"):Show()
  else
    getglobal("RoomFrameBottomFastEnterBtn"):Hide()
  end
  if GetIsOpenMapFrame() then
    if abRes == 0 then
      getglobal("RoomFrameOpenmapBtnChecked"):Hide()
    end
    MapDownloadReportMgr:SetRoomDownloadType(ReportDefine.roomDefine.Popular)
    EnterMainMenuInfo.HotMapClick = true
  else
    if abRes == 0 then
      getglobal("RoomFrameOpenmapBtnChecked"):Show()
    end
    if CurRoomListType == "Collect" then
      MapDownloadReportMgr:SetRoomDownloadType(ReportDefine.roomDefine.Collection)
    elseif CurRoomListType == "RoomLobby" then
      MapDownloadReportMgr:SetRoomDownloadType(ReportDefine.roomDefine.DownLoad)
      MapDownloadReportMgr:SetRoomDownloadSubType(GetFilterType())
    end
    local request_id = gen_gid()
    EnterMainMenuInfo.HotMapClick = nil
  end
  CheckGuideDisplay()
end

function RoomBox_Layout()
  Log("RoomBox_Layout:")
  local maxRoomNum = 20
  local roomBoxUI = mRoomRoomBoxUI
  local planeUI = roomBoxUI .. "Plane"
  local height = 140
  local topOffset = 0
  local y = topOffset
  local bIsShowNoRoomFrame = true
  for i = 1, maxRoomNum do
    local itemName = roomBoxUI .. "Btn" .. i
    if not HasUIFrame(itemName) then
      break
    end
    local item = getglobal(itemName)
    if item:IsShown() then
      local row = math.floor((i + 1) / 2)
      y = (row - 1) * height
      if i % 2 == 1 then
        item:SetPoint("topright", planeUI, "top", -5, y)
      else
        item:SetPoint("topleft", planeUI, "top", 5, y)
      end
      bIsShowNoRoomFrame = false
    else
      break
    end
  end
  ShowNoRoomFrame(bIsShowNoRoomFrame)
  local bottomOffset = 60
  local plane = getglobal(planeUI)
  local planeWidth = plane:GetWidth()
  local boxHeight = getglobal(roomBoxUI):GetRealHeight()
  local scaleY = UIFrameMgr:GetScreenScaleY()
  boxHeight = boxHeight / scaleY
  y = y + height
  if boxHeight > y then
    y = boxHeight
  else
    y = y + bottomOffset
  end
  print("room:boxHeight = ", boxHeight)
  plane:SetSize(planeWidth, y)
end

function RoomFrame_HideOrShowSomeThing(bIsShow, UIName)
  local uiobj = getglobal(UIName)
  if uiobj then
    if bIsShow then
      uiobj:Show()
    else
      uiobj:Hide()
    end
  end
end

function RoomFrameListFreshBtn_OnClick()
  ReqRoomByOwId()
end

function ReqRoomByOwId(owid, bFromHotMap, circleFlag, userData)
  Log("ReqRoomByOwId:")
  AccountManager:clearRoomList()
  AccountManager:clearNearbyRoomList()
  if not owid then
    CancelAllDownloadingThumbnails()
  end
  local mFilterType = 1
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
    mFilterType = multiGameCtrl.model:GetCurrentRoomNeedType()
  end
  if owid then
  else
    owid = GetRoomCurChooseOwId()
  end
  local cardIndex = 0
  if GetIsOpenMapFrame() then
    cardIndex = 8
  elseif bPlayerRoomClicked then
    cardIndex = 16
  end
  if bFromHotMap then
    if SetCurEnteredParams then
      SetCurEnteredParams(owid, "mutiplayer_page", "bottom_button", "fastjoin")
    end
    local external_state, external_t_scheme, external_map = GetInst("ExternalRecommendMgr"):GetJumpRoomFrameInfo()
    if external_state and owid and external_t_scheme and tostring(external_t_scheme.zb_wid) == tostring(owid) then
      GetInst("ExternalRecommendMgr"):SetCurZBInfo(external_map.owid, external_t_scheme, external_map.share_version)
    end
    local connectmode = 2
    local addTb = {
      standby1 = "1" .. tostring(connectmode),
      cid = tostring(owid)
    }
    InsertStandReportGameJoinParamArg({
      sceneid = "10",
      cardid = reportCardName[cardIndex + mFilterType],
      compid = "QuickJoin",
      standby1 = addTb.standby1
    })
    standReportEvent("10", reportCardName[cardIndex + mFilterType], "QuickJoin", "click", addTb)
  end
  local host_type = mAllRoomDropVar.Btns[mAllRoomDropVar.CurIndex].type or 0
  if bPlayerRoomClicked then
    host_type = 1
  end
  statisticsGameEvent(605, "%d", mFilterType)
  local request_id = ""
  if userData and userData.request_id then
    request_id = tostring(userData.request_id)
  end
  if not AccountManager:requestRoomList(mFilterType, 0, owid, host_type, "", request_id) then
    ShowGameTips(GetS(146), 3)
    getglobal("RapidlyOnlineLoadingMask"):Hide()
    return false
  else
    AccountManager:clearRoomList()
    AccountManager:clearNearbyRoomList()
    CurGetRoomNum = 0
    RoomshowCircleFlag(circleFlag)
    return true
  end
end

function GetRoomCurChooseOwId()
  if CurChooseOwData then
    return CurChooseOwData.owid
  elseif mIsOpenMapFrame then
    local hotowid = AllRoomManager:GetHotRoomOwid(AllRoomManager.CurrentHotMapIndex)
    return hotowid == nil and "" or hotowid
  else
    return ""
  end
end

function ShowNoRoomFrame(bIsShow, NoRoomFrameUI, FlashBtnUI)
  if bIsShow then
    regTryReqMapSchedule_universe()
  end
end

function ShowNoMapTypeRoomFrame(bIsShow, NoRoomFrameUI, FlashBtnUI)
  print("ShowNoMapTypeRoomFrame", gDebugTraceback())
  NoRoomFrameUI = NoRoomFrameUI and NoRoomFrameUI or "RoomFrameRoomNoRoom"
  FlashBtnUI = FlashBtnUI and FlashBtnUI or "RoomRoomBoxFreshBtn"
  local frame = getglobal(NoRoomFrameUI)
  if bIsShow and not GetInst("MiniUIManager"):IsShown("RoomArchive") and not GetIsLocalMap() and not IsUIFrameShown("LoadingFrame") and not IsUIFrameShown("NSearchPlatform") then
    ShowGameTips(GetS(152))
  end
  if getglobal(mRoomMapBoxUI):IsShown() then
    if bIsShow then
      if not frame:IsShown() then
        frame:Show()
      end
      if FlashBtnUI then
        local flashBtn = getglobal(FlashBtnUI)
        if flashBtn:IsShown() then
          flashBtn:Hide()
        end
      end
    else
      if frame:IsShown() then
        frame:Hide()
      end
      if FlashBtnUI then
        local flashBtn = getglobal(FlashBtnUI)
        if not flashBtn:IsShown() then
          flashBtn:Hide()
        end
      end
    end
    Log("~!~!~!~!~!~!~! \232\129\148\230\156\186\231\187\188\229\144\136\229\134\133\229\174\185 \229\136\183\230\150\176 view")
    SetNoRoomTitle(GetS(9085))
    local cardIndex = 0
    if GetIsOpenMapFrame() then
      cardIndex = 8
    elseif bPlayerRoomClicked then
      cardIndex = 16
    end
    local gamelabel = GetFilterType()
    if gamelabel and 0 < gamelabel and gamelabel < 9 then
      standReportEvent("10", reportCardName[cardIndex + gamelabel], "Refresh", "view")
      print("Harkey refresh nomap")
    else
      standReportEvent("10", reportCardName[cardIndex + 1], "Refresh", "view")
    end
  end
end

function ReqRoomFilter(flushPos)
  Log("ReqRoomFilter: FilterType = " .. mFilterType)
  local label = mFilterType
  local host_type = mAllRoomDropVar.Btns[mAllRoomDropVar.CurIndex].type or 0
  CancelAllDownloadingThumbnails()
  AllRoomManager:GetMapTypeRoomCache(mRootName):RequestHotMaps(false, label, flushPos, host_type)
end

function RespHotRoomList(ret, flushPos)
end

function RoomBtnCollect_OnClick(id)
  local cid = 0
  if id then
  else
    id = this:GetParentFrame():GetClientID()
  end
  if 0 < id then
    local roomDesc = AccountManager:getIthRoom(id - 1)
    local AccountData = AccountManager:getAccountData()
    if AccountData ~= nil and roomDesc ~= nil then
      if roomDesc then
        if roomDesc.fromowid and 0 < roomDesc.fromowid then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
      end
      if SwitchNormalRoomCollectStatus(roomDesc.owneruin) then
        ShowGameTips(GetS(499), 3)
      else
        ShowGameTips(GetS(498), 3)
      end
      local miniUIManager = GetInst("MiniUIManager")
      local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
      if multiGameCtrl then
        multiGameCtrl:SetRoomCollect(AllRoomManager.CurrentChooseRoomIdx)
      end
    end
  end
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapCollect", "click", {
    cid = tostring(cid)
  })
end

function SwitchNormalRoomCollectStatus(roomOwid, handSwitch)
  local AccountData = AccountManager:getAccountData()
  if AccountData then
    if handSwitch == nil then
      handSwitch = AccountData:isCollectUin(roomOwid)
    else
      handSwitch = not handSwitch
    end
    if handSwitch then
      AccountData:delCollectUin(roomOwid)
    else
      AccountData:addCollectUin(roomOwid)
    end
    return AccountData:isCollectUin(roomOwid)
  end
  return false
end

function EnterMap(maps, enterType, callback, isPvP)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if GetIsRequestingEnterGame() then
    return
  end
  SetIsRequestingEnterGame(true)
  
  local function callback2(num, result, ...)
    if type(result) == "table" and result and result.code and result.code == 0 then
      multiGameManager:SetRoomHasPlayed(result)
    end
    SetIsRequestingEnterGame(false)
    if callback then
      callback(num, result, ...)
    end
  end
  
  SetRoomFrameBottomFastEnterBtnClick(true)
  local mapInfo
  if maps and 0 < #maps then
    mapInfo = maps[1]
  end
  if mapInfo == nil then
    ShowGameTips(GetS(37))
    return
  end
  local canPlay = CheckMapVersionIsValid(mapInfo)
  if canPlay == false then
    return
  end
  local standby1 = ""
  standby1 = tostring(isMapOwner(mapInfo))
  InsertStandReportGameOpenParamArg({
    standby1 = standby1 .. "2" .. getMapWorldType(mapInfo)
  })
  
  function enterCloudRoom(callback2)
    SetMiniWorksOneKeyEnterRoomState(3)
    AccountManager:loginRoomServer()
    CloudRoomEntranceCtrl.ReqCloudServerGetRoom(AccountManager:getUin(), mapInfo.owid, mapInfo, callback2, nil, isPvP)
  end
  
  function enterNormalRoom()
    CurArchiveMap = mapInfo
    SetMiniWorksInfo("MiniWorksMapShare_CurrentMap", mapInfo)
    SetIsStartOnlineEnter(true)
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapInfo.owid, true)
  end
  
  function quickEnter(callback2)
    local worldType = mapInfo.label
    if worldType == 2 or worldType == 3 then
      enterNormalRoom()
    elseif IsEnterFromCloudServer() then
      enterCloudRoom(callback2)
    else
      enterNormalRoom()
    end
  end
  
  if enterType == launchGameEnterType.enterNormalRoom then
    enterNormalRoom()
    return
  end
  if enterType == launchGameEnterType.enterCloudRoom then
    enterCloudRoom()
    return
  end
  quickEnter(callback2)
end

function RoomFrameEnterRoomBtn_OnClick(index, isFastEnter)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.MultiLobby
    })
    getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
  end
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local mapCollect = getglobal("MultiplayerMapCollectList")
  if mapCollect and mapCollect:IsShown() then
    RoomFrameCollectEnter_OnClick()
    return
  end
  if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
    RoomFrameRecentlyEnter_OnClick()
    return
  end
  local mapInfo = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
  if not bPlayerRoomClicked and (not mapInfo or #mapInfo <= 0) then
    SetRoomFrameBottomFastEnterBtnClick(true)
    return
  end
  local cardIndex = 0
  if GetIsOpenMapFrame() then
    cardIndex = 8
  elseif bPlayerRoomClicked then
    cardIndex = 16
  end
  local gamelabel = GetFilterType()
  if index == nil then
    index = this:GetParentFrame():GetClientUserData(0)
  end
  if extraParams and extraParams.isQuicKJoin then
    extraParams = nil
  else
    local idx = EnterSurviveGameInfo.StatisticsData.MultiGameLabel + 1
    local card_id = reportCardName[cardIndex + gamelabel]
    if card_id then
      local tb = {}
      if currentSelectFrame == MultiplePlayFrameColumnEnum.map then
        tb.standby4 = GetCloudServerZone()
      end
      standReportEvent("10", card_id, "JoinButton", "click", tb)
    end
    if setReportParamsCache and card_id then
      setReportParamsCache("10", card_id, "JoinButton", g_stat_game_src.multi_map_quickjoin_to_join)
    end
  end
  InsertStandReportGameJoinParamArg({
    sceneid = "10",
    cardid = reportCardName[cardIndex + gamelabel],
    compid = "JoinButton"
  })
  SetEnterMainMenuBy("multiplayer")
  if not isFastEnter then
    local cid = "0"
    if currentSelectFrame == MultiplePlayFrameColumnEnum.room then
      local roomDesc
      local roomCache = AllRoomManager.RoomsCache[this:GetClientUserData(0)]
      if roomCache and next(roomCache) ~= nil then
        if roomCache.type == AllRoomManager.RoomType.Normal then
          roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
          roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        end
        if roomDesc ~= nil then
          if roomDesc.fromwid then
            cid = tostring(roomDesc.fromwid)
          elseif roomDesc.map_type then
            cid = roomDesc.map_type
          elseif roomDesc.owid then
            cid = tostring(roomDesc.owid)
          elseif roomDesc.wid then
            cid = tostring(roomDesc.wid)
          end
        end
      end
    else
      cid = mapInfo[index].map_type
    end
    local result = NewFastEnterFunc(cid)
    if result then
      return
    end
  end
  if bPlayerRoomClicked then
    SetRoomFrameBottomFastEnterBtnClick(true)
    AllRoomManager:EnterRoom(index, false)
  else
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({
      mapInfo[index].map_type
    }, EnterMap)
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and getglobal("RoomFrame"):IsShown() then
    HideMiniLobby()
    getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
  end
end

function RoomFrameCollectEnter_OnClick()
  local mapwid = this:GetParentFrame():GetClientString()
  if mapwid and mapwid ~= "" then
    local result = NewFastEnterFunc(mapwid)
    if result then
      return
    end
    standReportEvent(10, "MINI_MUTIPLAYERLOBBY_MYFAR_1", "JoinButton", "click", {
      standby4 = GetCloudServerZone()
    })
    InsertStandReportGameJoinParamArg({
      sceneid = 10,
      cardid = "MINI_MUTIPLAYERLOBBY_MYFAR_1",
      compid = "JoinButton"
    })
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({mapwid}, function(maps)
      if setReportParamsCache then
        setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "JoinButton", g_stat_game_src.multi_quickjoin_from_multiPanle_arrow, {
          isCloud = IsEnterFromCloudServer()
        })
      end
      EnterMap(maps)
    end)
  end
end

local bClicked = true
local clickTime = 0

function RoomFrameBottomFastEnterBtn_OnClick()
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if bClicked then
    SetRoomFrameBottomFastEnterBtnClick(false)
  else
    return
  end
  if CheckIsNoviceGuide(NewGuideStep.CLICKFASTENTERBTN) then
    standReportEvent("39", "NEWPLAYER_HOMEPAGE_GUIDE_OVS", "FastJoin", "click")
    NewGuideAddStep()
  end
  SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
  local fastMapID
  if currentSelectFrame == MultiplePlayFrameColumnEnum.map then
    threadpool:work(function()
      fastMapID = GetInst("RoomService"):GetFastEnterMapID(getRoomFrameVar().CurLeftBtnIndex)
    end)
  end
  local cardIndex = 0
  if GetIsOpenMapFrame() then
    cardIndex = 8
  elseif bPlayerRoomClicked then
    cardIndex = 16
  end
  local len = 0
  if bPlayerRoomClicked then
    len = #AllRoomManager.RoomsCache
  elseif fastMapID and tonumber(fastMapID) ~= 0 then
    len = 1
  else
    local mapInfo = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
    len = #mapInfo
  end
  local gamelabel = GetFilterType()
  if 0 < len then
    math.randomseed(tostring(os.time()):reverse():sub(1, 7))
    local index = math.random(len)
    extraParams = {isQuicKJoin = true}
    if bPlayerRoomClicked then
      index = GetNoPasswordRoomIndex(index, len)
      if index == -1 then
        return
      end
    end
    if fastMapID and tonumber(fastMapID) ~= 0 then
      ReqMapInfo({fastMapID}, EnterMap)
    else
      RoomFrameEnterRoomBtn_OnClick(index, true)
    end
    setReportParamsCache("10", reportCardName[cardIndex + gamelabel], "QuickJoin", g_stat_game_src.multi_quickenter_to_join)
    extraParams = nil
    InsertStandReportGameJoinParamArg({
      sceneid = "10",
      cardid = reportCardName[cardIndex + gamelabel],
      compid = "QuickJoin"
    })
  else
    SetRoomFrameBottomFastEnterBtnClick(true)
    ShowGameTips(GetS(152))
  end
  local card_idx = cardIndex + gamelabel
  if reportCardName then
    if card_idx > #reportCardName then
      card_idx = #reportCardName
    end
    local tb = {}
    if not bPlayerRoomClicked then
      tb.standby4 = GetCloudServerZone()
    end
    standReportEvent(10, reportCardName[card_idx], "QuickJoin", "click", tb)
  end
end

function GetNoPasswordRoomIndex(index, len)
  local passwordRoomList = {}
  local roomCacheList = deep_copy_table(AllRoomManager.RoomsCache)
  repeat
    local cache = roomCacheList[index]
    local roomDesc = AccountManager:getIthRoom(cache.roomid - 1)
    if roomDesc ~= nil and roomDesc.password and roomDesc.password ~= "" then
      if not IsInTable(index, passwordRoomList) then
        table.insert(passwordRoomList, 1, index)
        index = index % #roomCacheList + 1
      end
    else
      return index
    end
  until len <= #passwordRoomList
  return -1
end

function SetRoomFrameBottomFastEnterBtnClick(type)
  bClicked = type
end

function RoomFrame_OnekeyFastEnterRoom(aiQuickRooms)
  Log("RoomFrame_OnekeyFastEnterRoom:")
  local fastenterBtn = getglobal("RoomFrameBottomFastEnterBtn")
  if fastenterBtn:IsShown() and mIsOnekeyFastEnter or GetMiniWorksOneKeyEnterRoomState() == 1 or mMapTypeRoomEnterOwid and SafeSetAndGetABTestMapRoom() then
    Log("fastenterBtn Is Show, OK!")
    if GetMiniWorksOneKeyEnterRoomState() == 1 then
      SetMiniWorksOneKeyEnterRoomState(2)
    end
    local num = 0
    local bOk = false
    if not SafeSetAndGetABTestMapRoom() or not mMapTypeRoomEnterOwid then
      num = AccountManager:getNumRoom()
      local descList = {}
      local num_nopsw = 0
      for i = 1, num do
        local roomDesc = AccountManager:getIthRoom(i - 1)
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          local curVersion = GetClientInfo():GetClientVersion()
          local myVer = math.floor(curVersion / 256)
          local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
          if myVer == roomVer then
            if roomDesc.password == nil or roomDesc.password == "" then
              table.insert(descList, {desc = roomDesc, index = i})
              num_nopsw = num_nopsw + 1
            elseif Room_Data.password_record[roomDesc.owneruin] then
              table.insert(descList, {desc = roomDesc, index = i})
              num_nopsw = num_nopsw + 1
            end
          end
        end
      end
      Log("num:" .. tostring(num) .. "  num_nopsw:" .. tostring(num_nopsw))
      if num > num_nopsw then
        num = num_nopsw
      end
      table.sort(descList, function(first, second)
        if first.desc.lastPing < second.desc.lastPing then
          return true
        elseif first.desc.lastPing < second.desc.lastPing then
          return false
        else
          return false
        end
      end)
      for i = 1, num do
        if descList[i].desc.nplayers < descList[i].desc.maxplayers then
          CurChooseRoomIdx = descList[i].index
          Log("RoomFrame_OnekeyFastEnterRoom: i = " .. i .. ", CurChooseRoomIdx = " .. CurChooseRoomIdx .. ", ping = " .. descList[i].desc.lastPing)
          JoinRoom()
          bOk = true
          break
        end
      end
      if getglobal("ArchiveInfoFrameEx"):IsShown() and GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
        if num <= 0 then
          ShowLoadLoopFrame(false)
          local map = GetMiniWorksInfo("MiniWorksMapShare_CurrentMap")
          if type(map) ~= "table" then
            local btnstate = GetMapDownloadBtnState(map)
            if GetClientInfo():getNetworkState() == 2 and btnstate.buttontype ~= DOWNBTN_ENTERWORLD then
              local wdesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
              local size = string.format("%0.2f", wdesc.fileSize / 1048576)
              MessageBox(25, GetS(1000013, size), function(btn)
                if btn == "left" then
                  gb_HideLoadingFrame()
                elseif btn == "right" then
                  StarOnlineCreateRoom()
                end
              end)
            else
              StarOnlineCreateRoom()
            end
          end
        elseif not bOk then
          ShowLoadLoopFrame(false)
        end
      elseif num <= 0 then
        ShowLoadLoopFrame(false)
        local map = GetMiniWorksInfo("MiniWorksMapShare_CurrentMap")
        if type(map) ~= "table" then
          local btnstate = GetMapDownloadBtnState(map)
          if GetClientInfo():getNetworkState() == 2 and btnstate.buttontype ~= DOWNBTN_ENTERWORLD then
            local wdesc = GetCurArchiveMapInfo("ArchiveWorldDesc")
            local size = 0
            if wdesc then
              size = string.format("%0.2f", wdesc.fileSize / 1048576)
            else
              size = string.format("%0.2f", map.size / 1048576)
            end
            MessageBox(25, GetS(1000013, size), function(btn)
              if btn == "left" then
                gb_HideLoadingFrame()
              elseif btn == "right" then
                StarOnlineCreateRoom()
              end
            end)
          else
            StarOnlineCreateRoom()
          end
        end
      else
        print("user number big than one")
        if not bOk then
          StarOnlineCreateRoom()
        end
      end
    elseif SafeSetAndGetABTestMapRoom() and mMapTypeRoomEnterOwid then
      local filterCaches, oriTotalNum = AllRoomManager:GetAutoMatchRoomDescs(aiQuickRooms)
      if 0 < #filterCaches then
        bOk = true
        if not getglobal("LoadingFrame"):IsShown() and not ClientCurGame:isInGame() then
          GetInst("RoomMatchingManager"):StartMatch(filterCaches, mMapTypeRoomEnterOwid, nil, nil, RoomFrame_GetQuickMatchReportInfo())
        end
      end
      if GetInst("UIManager"):GetCtrl("MapRoom") then
        GetInst("UIManager"):GetCtrl("MapRoom"):RefreshUIByAllRoomMananger(true)
      end
      if not getglobal("ArchiveInfoFrameEx"):IsShown() or GetInst("UIManager"):GetCtrl("ArchiveInfoFrameEx") then
        repeat
          do break end -- pseudo-goto
          if oriTotalNum <= 0 then
            RoomCloseCircleFlag()
          elseif not bOk then
            RoomCloseCircleFlag()
          end
        until true
      else
        local tipstr = ""
        local isFailed = false
        if oriTotalNum <= 0 then
          tipstr = GetS(26000)
          isFailed = true
        elseif not bOk then
          tipstr = GetS(26000)
          isFailed = true
        end
        if isFailed then
          if getglobal("MapRoom") and getglobal("MapRoom"):IsShown() then
            ShowOneKeyFailedByMapID(mMapTypeRoomEnterOwid, tipstr)
          else
            ShowOneKeyFailedByMapID(mMapTypeRoomEnterOwid, tipstr)
          end
          RoomCloseCircleFlag()
        end
      end
    end
  end
  mIsOnekeyFastEnter = false
  mMapTypeRoomEnterOwid = nil
end

function RoomFrameRecentlyEnter_OnClick()
  local mapwid = this:GetParentFrame():GetClientString()
  if mapwid and mapwid ~= "" then
    local result = NewFastEnterFunc(mapwid)
    if result then
      return
    end
    standReportEvent(10, "MINI_MUTIPLAYERLOBBY_MYREC_4", "JoinButton", "click", {
      standby4 = GetCloudServerZone()
    })
    InsertStandReportGameJoinParamArg({
      sceneid = 10,
      cardid = "MINI_MUTIPLAYERLOBBY_MYREC_4",
      compid = "JoinButton"
    })
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({mapwid}, function(maps)
      if setReportParamsCache then
        setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_MYREC_4", "JoinButton", g_stat_game_src.multi_quickjoin_from_multiPanle_arrow, {
          isCloud = IsEnterFromCloudServer()
        })
      end
      EnterMap(maps)
    end)
  end
end

function RoomFrameViolationBtn_OnClick()
  pcall(function()
    AllRoomManager:ViolationBtn_OnClick(this:GetParentFrame():GetClientUserData(0), this:GetParentFrame():GetParentFrame())
  end)
end

function RoomFrameMapViolationBtn_OnClick()
end

function JoinRoom()
  Log("JoinRoom:")
  if CurChooseRoomIdx ~= 0 then
    if not mIsLanRoom and CheckUinLogin() == false then
      return
    end
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc ~= nil and roomDesc.password and roomDesc.password ~= "" then
      Log("111:")
      local record = ""
      if Room_Data.password_record[roomDesc.owneruin] then
        record = Room_Data.password_record[roomDesc.owneruin]
      end
      local password = roomDesc.password
      if record == password then
        Log("222:")
        LinkRoomStartGame(Room_Data.password_record[roomDesc.owneruin])
      else
        Log("333:")
        getglobal("LinkRoomPassWordFrame"):Show()
      end
    else
      LinkRoomStartGame("")
    end
  end
  Lite:RestoreFunctionsInOnlineRoom()
end

function RoomUseDataTips(type)
  MessageBox(7, GetS(21))
  if type == 1 then
    getglobal("MessageBoxFrame"):SetClientString("\229\188\128\230\136\191\233\151\180\228\189\191\231\148\168\230\181\129\233\135\143")
  elseif type == 2 then
    getglobal("MessageBoxFrame"):SetClientString("\232\191\155\230\136\191\233\151\180\228\189\191\231\148\168\230\181\129\233\135\143")
  end
end

function standReportLinkRoom(roomDesc)
  local stanby1_1, stanby1_2 = "", ""
  local cid = 0
  if roomDesc then
    if roomDesc.fromowid and 0 < roomDesc.fromowid then
      cid = tostring(roomDesc.fromowid)
    elseif roomDesc.owid and 0 < roomDesc.owid then
      cid = tostring(roomDesc.owid)
    elseif roomDesc.wid and 0 < roomDesc.wid then
      cid = tostring(roomDesc.wid)
    elseif roomDesc.map_type then
      cid = roomDesc.map_type
    end
    if roomDesc.connect_mode then
      stanby1_1 = roomDesc.connect_mode + 1
    end
    if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
      stanby1_2 = 4
    elseif roomDesc.extraData then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra and t_extra.platform then
        if t_extra.platform == 1 then
          stanby1_2 = 3
        else
          stanby1_2 = 2
        end
      end
    end
  end
  EnterMapReport = {
    cid = tostring(cid),
    standby1 = tostring(stanby1_1) .. stanby1_2,
    slot = CurChooseRoomIdx
  }
  local map_type = roomDesc.map_type
  InsertStandReportGameJoinParamArg({
    standby1 = EnterMapReport.standby1,
    slot = CurChooseRoomIdx
  })
  GetInst("ReportGameDataManager"):SetCId(cid)
  GetInst("ReportGameDataManager"):SetJoinSlot(CurChooseRoomIdx)
end

function LinkRoomStartGame(password)
  Log("LinkRoomStartGame:")
  if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_DESC then
    LinkHomeLandRoomStartGame(password)
    return
  end
  local fastenterBtn = getglobal("RoomFrameBottomFastEnterBtn")
  if CurChooseRoomIdx ~= 0 then
    Log("111:")
    local curVersion = GetClientInfo():GetClientVersion()
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc == nil then
      return
    end
    local roomType = roomDesc.isServer and 2 or 3
    statistics_9502_handler.OnEnterRoomStatistics(roomDesc.owneruin, AllRoomManager.CurrentChooseRoomIdx, roomType, roomDesc.map_type, roomDesc.gamelabel, getShortUin(roomDesc.owneruin))
    if roomDesc.isnearby > 100 and roomDesc.password ~= "" and roomDesc.password ~= password then
      ShowGameTips(GetS(567), 3)
      tryReport_JoinByInvite_fail({errorCode = 567})
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 567)
      return
    end
    g_ScreenshotShareRoomDesc = roomDesc
    local t_extra = JSON:decode(roomDesc.extraData)
    if t_extra then
      local myVer = math.floor(curVersion / 256)
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
      if myVer ~= roomVer then
        if myVer < roomVer then
          ShowUploadVersionMsg()
        else
          ShowGameTips(GetS(572), 3)
        end
        tryReport_JoinByInvite_fail({errorCode = 572})
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
        return
      end
    end
    StatisticsTools:joinRoom(mIsLanRoom, roomDesc.gamelabel)
    Room_Data.cur_password = password
    local cantrace = GetIWorldConfig():getGameData("cantrace")
    RoomshowCircleFlag(2)
    if AccountManager:requestConnectWorld(roomDesc.owneruin, password, roomDesc.regionIp, roomDesc.maxplayers, cantrace) then
      AllRoomManager:AddReqConnectRSRoom(roomDesc, roomDesc.owneruin)
      RoomshowCircleFlag()
      MapRewardClass:SetMapsReward(roomDesc.map_type)
      EnterRoomType = roomDesc.gametype
      LoginRoomClientIp = roomDesc.regionIp
      WWW_ma_multigame()
      ns_ma.ma_play_map_set_enter({
        where = "join_room1",
        fromowid = roomDesc.map_type,
        gamelabel = roomDesc.gamelabel
      })
      statistics_9502_handler.OnEnterRoomResultStatistics(true)
      NewBattlePassEventOnTrigger("mulgame")
    else
      ShowGameTips(GetS(573), 3)
      tryReport_JoinByInvite_fail({errorCode = 573})
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 573)
    end
    DeveloperFromOwid = roomDesc.map_type
    if roomDesc.connect_mode == 0 then
      local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
      worldListRecentlyOpened:saveRecentlyPlayedMap(roomDesc.map_type, 0, roomDesc.thumbnail_url, roomDesc.thumbnail_md5, roomDesc.roomname, JOIN_ROOM)
      worldListRecentlyOpened:saveLastJoinRoomInfo(roomDesc.owneruin, roomDesc.map_type, 0)
    end
    OnlineSourceStatistics(roomDesc.map_type, false)
    standReportLinkRoom(roomDesc)
  end
end

function LinkRoomStartGameByDesc(password, reportSlot, roomDesc, ignoreErrorTip, failCallBack)
  Log("LinkRoomStartGame:")
  failCallBack = failCallBack or function()
  end
  if EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_DESC then
    LinkHomeLandRoomStartGame(password)
    failCallBack("", true, true)
    return
  end
  local stanby1_1, stanby1_2 = "", ""
  local cid = 0
  local ShowGameTips = _G.ShowGameTips
  if ignoreErrorTip then
    function ShowGameTips()
    end
  end
  if roomDesc then
    Log("111:")
    local curVersion = GetClientInfo():GetClientVersion()
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        cid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      end
      if roomDesc.connect_mode then
        stanby1_1 = roomDesc.connect_mode + 1
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        stanby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            stanby1_2 = 3
          else
            stanby1_2 = 2
          end
        end
      end
    end
    local roomType = roomDesc.isServer and 2 or 3
    statistics_9502_handler.OnEnterRoomStatistics(roomDesc.owneruin, reportSlot, roomType, roomDesc.map_type, roomDesc.gamelabel, getShortUin(roomDesc.owneruin))
    if roomDesc.isnearby > 100 and roomDesc.password ~= "" and roomDesc.password ~= password then
      ShowGameTips(GetS(567), 3)
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 567)
      failCallBack(roomDesc.owneruin)
      return
    end
    g_ScreenshotShareRoomDesc = roomDesc
    local t_extra = JSON:decode(roomDesc.extraData)
    if t_extra then
      local myVer = math.floor(curVersion / 256)
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
      if myVer ~= roomVer then
        ShowGameTips(GetS(572), 3)
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
        failCallBack(roomDesc.owneruin)
        return
      end
    end
    StatisticsTools:joinRoom(mIsLanRoom, roomDesc.gamelabel)
    Room_Data.cur_password = password
    local cantrace = GetIWorldConfig():getGameData("cantrace")
    if AccountManager:requestConnectWorld(roomDesc.owneruin, password, roomDesc.regionIp, roomDesc.maxplayers, cantrace) then
      AllRoomManager:AddReqConnectRSRoom(roomDesc, roomDesc.owneruin)
      RoomshowCircleFlag()
      MapRewardClass:SetMapsReward(roomDesc.map_type)
      EnterRoomType = roomDesc.gametype
      LoginRoomClientIp = roomDesc.regionIp
      WWW_ma_multigame()
      ns_ma.ma_play_map_set_enter({
        where = "join_room1",
        fromowid = roomDesc.map_type,
        gamelabel = roomDesc.gamelabel
      })
      statistics_9502_handler.OnEnterRoomResultStatistics(true)
      NewBattlePassEventOnTrigger("mulgame")
    else
      ShowGameTips(GetS(573), 3)
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 573)
      failCallBack(roomDesc.owneruin)
    end
    DeveloperFromOwid = roomDesc.map_type
    if roomDesc.connect_mode == 0 then
      local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
      worldListRecentlyOpened:saveRecentlyPlayedMap(roomDesc.map_type, 0, roomDesc.thumbnail_url, roomDesc.thumbnail_md5, roomDesc.roomname, JOIN_ROOM)
      worldListRecentlyOpened:saveLastJoinRoomInfo(roomDesc.owneruin, roomDesc.map_type, 0)
    end
    OnlineSourceStatistics(roomDesc.map_type, false)
    EnterMapReport = {
      cid = tostring(cid),
      standby1 = tostring(stanby1_1) .. stanby1_2,
      slot = reportSlot
    }
    InsertStandReportGameJoinParamArg({
      standby1 = EnterMapReport.standby1,
      slot = chooseRoomIdx
    })
    GetInst("ReportGameDataManager"):SetCId(cid)
    GetInst("ReportGameDataManager"):SetJoinSlot(chooseRoomIdx)
  end
end

function LinkRoomPassWordCloseBtn_OnClick()
  getglobal("LinkRoomPassWordFrame"):Hide()
  if IsInHomeLandMap and IsInHomeLandMap() then
    EnterOwnHomeLand()
  elseif EnterHomeLandInfo and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_DESC then
    EnterHomeLandInfo.step = HomeLandInterativeStep.DONE
    if not IsMiniLobbyShown() then
      EnterOwnHomeLand()
    end
  end
end

function LinkRoomPassWordFramePasswordEdit_OnEnterPressed()
  SetCurEditBox(nil)
  LinkRoomPassWordEnterBtn_OnClick()
end

function LinkRoomPassWordEnterBtn_OnClick()
  local password = getglobal("LinkRoomPassWordFramePasswordEdit"):GetText()
  LinkRoomStartGame(password)
  getglobal("LinkRoomPassWordFrame"):Hide()
end

function LinkRoomPassWord_OnShow()
  getglobal("LinkRoomPassWordFrameTitleFrameName"):SetText(GetS(581))
  SetCurEditBox("LinkRoomPassWordFramePasswordEdit")
end

function LinkRoomPassWord_OnHide()
  getglobal("LinkRoomPassWordFramePasswordEdit"):Clear()
end

local mCreateRoomVar = {
  Type = {
    CurIndex = 0,
    Infos = {
      {
        filterType = 2,
        bHide = false,
        nameID = 418,
        normalIcon = "icon_adv_d",
        checkIcon = "icon_adv_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 3,
        bHide = false,
        nameID = 419,
        normalIcon = "icon_create_d",
        checkIcon = "icon_create_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 4,
        bHide = false,
        nameID = 420,
        normalIcon = "icon_battle_d",
        checkIcon = "icon_battle_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 7,
        bHide = false,
        nameID = 423,
        normalIcon = "icon_run_d",
        checkIcon = "icon_run_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 6,
        bHide = false,
        nameID = 422,
        normalIcon = "icon_puzzle_d",
        checkIcon = "icon_puzzle_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 5,
        bHide = false,
        nameID = 421,
        normalIcon = "icon_elec_d",
        checkIcon = "icon_elec_d",
        iconW = "44",
        iconH = "44"
      },
      {
        filterType = 8,
        bHide = false,
        nameID = 3027,
        normalIcon = "icon_other_d",
        checkIcon = "icon_other_d",
        iconW = "44",
        iconH = "44"
      }
    }
  },
  Map = {
    mapBoxUI = "CreateRoomArchiveBox",
    CurChooseArchiveIdx = 0,
    ArchiveIndexTable = {}
  }
}
local mRoomMapVarStruct = {
  CurMapIndex = 0,
  {
    ID = "Hot",
    nameID = 1063,
    titleIcon = "ljdt_fl_icon01",
    mapList = t_HotOWList,
    boxUI = "MapMapBoxGroup1",
    maxUINum = 20
  },
  {
    ID = "Recomment",
    nameID = 1061,
    titleIcon = "ljdt_fl_icon023",
    mapList = t_RecommentOWList,
    boxUI = "MapMapBoxGroup2",
    maxUINum = 20
  },
  {
    ID = "Select",
    nameID = 9071,
    titleIcon = "ljdt_fl_icon019",
    mapList = {},
    boxUI = "MapMapBoxGroup3",
    maxUINum = 20
  }
}

function RoomFrameBottomEnterTeam_OnClick()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "TeamPlay", "click")
  GetInst("TeamupPreSetService"):openTeamupPreSet()
end

function RoomFrameBottomCreateRoomClickReqHistory(ret_data)
  if 0 < #ret_data then
    return true
  else
    MessageBox(61, GetS(26093), function(click)
      if click == "left" then
        RoomFrameNoMapTipsDownloadBtn_OnClick()
      else
        RoomFrameNoMapTipsOkBtn_OnClick()
      end
    end, nil, nil, nil, true)
  end
  return false
end

function RoomFrameBottomCreateRoom_OnClick(hideReport, from)
  Log("RoomFrameBottomCreateRoom_OnClick:")
  if not hideReport then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "CreatRoom", "click")
  end
  if ns_data.IsGameFunctionProhibited("r", 10572, 10592) then
    return
  end
  SetCreateRoomEntrace(2)
  if GetIsOpeningRoom() then
    SetIsOpeningRoom(false)
  end
  if isEnableNewCreatRoom and isEnableNewCreatRoom() then
    local data = GetInst("lobbyDataManager"):GetArchiveListData()
    if 0 < #data then
      RoomFrameBottomCreateRoomClickHandler(from)
    else
      GetInst("lobbyDataManager"):GetHistoryArchiveMapListData(function(ret_data)
        if RoomFrameBottomCreateRoomClickReqHistory(ret_data) then
          RoomFrameBottomCreateRoomClickHandler(from)
        end
      end, true)
    end
  else
    local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
    if myArchiveNum <= 1 then
      if myArchiveNum == 1 then
        local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
        if IsNewbieWorld(worldInfo.worldid) then
          getglobal("RoomFrameNoMapTips"):Show()
          return
        end
      else
        getglobal("RoomFrameNoMapTips"):Show()
        return
      end
    end
    RoomFrameBottomCreateRoomClickHandler(from)
  end
  setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "CreatRoom", g_stat_game_src.multi_createroom_to_create)
end

function RoomFrameBottomActivityConcert_OnClick()
  if ActivityConcertMgr:ShowActivityPaper() then
    InFunc_HideRoomFrame()
  end
end

function RoomFrameBottomCreateRoomClickHandler(from)
  if Android:IsBlockArt() and if_open_live_omlet() and if_enable_deep_link() then
    getglobal("CreatRoomSetFrameDeepLinkBtn"):Show()
  else
    getglobal("CreatRoomSetFrameDeepLinkBtn"):Hide()
  end
  if isEnableNewCreatRoom and isEnableNewCreatRoom() then
    if ClientCurGame and ClientCurGame:isInGame() then
      local worldInfo = AccountManager:getCurWorldDesc()
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_common_big0"
      })
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoomNew", "NewCreateRoomNewAutoGen", {
          owid = worldInfo.worldid,
          sceneid = 1303
        })
      else
        GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {
          owid = worldInfo.worldid,
          sceneid = 1303
        })
      end
      if RoomManager.setCreateRoomPathType then
        RoomManager:setCreateRoomPathType(1)
      end
    else
      from = from or ""
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/common_comp",
        "miniui/miniworld/common"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_hpm_common",
        "miniui/miniworld/c_hpm_common_big0"
      })
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_miniwork"
      })
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        GetInst("MiniUIManager"):OpenUI("RoomArchive", "miniui/miniworld/createRoomNew", "RoomArchiveNewAutoGen", {from = from})
      else
        GetInst("MiniUIManager"):OpenUI("RoomArchive", "miniui/miniworld/createRoom", "RoomArchiveAutoGen", {from = from})
      end
      if RoomManager.setCreateRoomPathType then
        RoomManager:setCreateRoomPathType(2)
      end
    end
    return
  else
    getglobal(mCreateRoomVar.Map.mapBoxUI):resetOffsetPos()
    getglobal("CreateRoomFrame"):Show()
  end
  local owid
  if ClientCurGame and ClientCurGame:isInGame() then
    worldInfo = AccountManager:getCurWorldDesc()
    owid = worldInfo.worldid
  end
  if owid then
    local index = GetCreateRoomUI2WorldId(owid)
    ShowChooseMapFlag(index)
  end
end

function CreateRoomFrameTopCloseBtn_OnClick()
  standReportEvent("13", "MINI_MAP_CREATE_1", "Close", "click")
  getglobal("CreateRoomFrame"):Hide()
  local frameName = PEC_GetJumpToFrameName()
  if frameName == "RoomFrame" then
    RoomFrameBackBtn_OnClick()
  end
  if ClientCurGame and not ClientCurGame:isInGame() and not IsLobbyShown() and (frameName == "LobbyFrame" or frameName == "lobbyMapArchiveList") then
    if IsRoomFrameShown() then
      CloseRoomFrame()
    end
    ShowLobby()
  end
end

function RoomFrameShortcutCreateBtn_OnClick()
  RoomFrameListCreateRoomBtn_OnClick()
end

function CreateRoomFrame_OnLoad()
end

function CreateRoomFrame_OnShow()
  RoomFrame_LeftBtnLayout()
  standReportEvent("13", "MINI_MAP_CREATE_1", "-", "view")
  standReportEvent("13", "MINI_MAP_CREATE_1", "GameStart", "view")
  standReportEvent("13", "MINI_MAP_CREATE_1", "Close", "view")
  CreateRoomInit()
end

function CreateRoomFrame_OnHide()
  CreateRoomIdle()
end

function CreateRoomInit()
  Log("CreateRoomInit:")
  if ClientCurGame and ClientCurGame:isInGame() and not getglobal("CreateRoomFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
  CreateRoomSetDealMsg(false)
  CreateRoomModeBtn_Layout()
  UpdateCreateRoomArchive()
  local isSelectedArchive = false
  for i, v in ipairs(mCreateRoomVar.Map.ArchiveIndexTable) do
    if v == mCreateRoomVar.Map.CurChooseArchiveIdx then
      isSelectedArchive = true
      CreateRoomArchiveBtn_OnClick(i)
      break
    end
  end
  if mCreateRoomVar.Map.ArchiveIndexTable and #mCreateRoomVar.Map.ArchiveIndexTable >= 1 and isSelectedArchive == false then
    CreateRoomArchiveBtn_OnClick(1)
  end
end

function CreateRoomIdle()
  Log("CreateRoomIdle")
  ChooseRecommendMapId = 0
  if ClientCurGame and ClientCurGame and ClientCurGame:isInGame() and not getglobal("CreateRoomFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  CreateRoomSetDealMsg(true)
  if IsOpeningRoom or getglobal("LoadLoopFrame"):IsShown() then
  else
    mCreateRoomVar.Map.CurChooseArchiveIdx = 0
    if not IsCreatingColloborationModeRoom then
      gCreateRoomWorldID = nil
    end
  end
end

function CreateRoomSetDealMsg(bFlag)
  Log("CreateRoomSetDealMsg:")
  local boxUIs = {mRoomRoomBoxUI}
  for i = 1, #boxUIs do
    if HasUIFrame(boxUIs[i]) then
      getglobal(boxUIs[i]):setDealMsg(bFlag)
    end
  end
end

function CreateRoomModeBtn_Layout()
  Log("CreateRoomModeBtn_Layout: Enter!")
  local frameUI = "CreatRoomTypeFrame"
  local topOffset = 43
  local h = 72
  local y = topOffset
  for i = 1, #mCreateRoomVar.Type.Infos do
    local btnName = frameUI .. "Type" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local btnObj = getglobal(btnName)
    btnObj:SetPoint("top", frameUI, "top", 0, y)
    local nameObj = getglobal(btnName .. "Name")
    local nameText = GetS(mCreateRoomVar.Type.Infos[i].nameID)
    nameObj:SetText(nameText)
    if mCreateRoomVar.Type.Infos[i].bHide then
      btnObj:Hide()
    else
      btnObj:Show()
      y = y + h
    end
  end
  CreatRoomModeBtnTemplate_OnClick(0)
end

function CreatRoomModeBtnTemplate_OnClick(id)
  Log("CreatRoomModeBtnTemplate_OnClick: Enter!")
  if id then
  else
    id = this:GetClientID()
  end
  if id == 0 then
    mCreateRoomVar.Type.CurIndex = 0
  elseif id == mCreateRoomVar.Type.CurIndex then
    return
  end
  for i = 1, #mCreateRoomVar.Type.Infos do
    local btnName = "CreatRoomTypeFrameType" .. i
    if not HasUIFrame(btnName) then
      break
    end
    local name = getglobal(btnName .. "Name")
    local normal = getglobal(btnName .. "Normal")
    local checked = getglobal(btnName .. "Checked")
    local icon = getglobal(btnName .. "Icon")
    icon:SetSize(mCreateRoomVar.Type.Infos[i].iconW, mCreateRoomVar.Type.Infos[i].iconH)
    if id == i then
      mCreateRoomVar.Type.CurIndex = id
      normal:Hide()
      checked:Show()
      name:SetTextColor(55, 54, 49)
      icon:SetTexUV(mCreateRoomVar.Type.Infos[i].normalIcon)
    else
      normal:Show()
      checked:Hide()
      icon:SetTexUV(mCreateRoomVar.Type.Infos[i].checkIcon)
      name:SetTextColor(55, 54, 48)
    end
  end
end

function GetFastCreateWorldInfo()
  local info
  local index = 0
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  if 0 < FastOnlineWID and ClientCurGame:isInGame() then
    for i = 1, myArchiveNum do
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      if worldInfo and worldInfo.worldid == FastOnlineWID then
        info = worldInfo
        index = i
        break
      end
    end
  end
  return info, index
end

function UpdateCreateRoomArchive()
  mCreateRoomVar.Map.ArchiveIndexTable = {}
  mCreateRoomVar.Map.CurChooseArchiveIdx = 1
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  if FastOnlineWID > 0 and ClientCurGame:isInGame() then
    Log("1. FastCreate:")
    local info, index = GetFastCreateWorldInfo()
    if info then
      mCreateRoomVar.Map.CurChooseArchiveIdx = index
      table.insert(mCreateRoomVar.Map.ArchiveIndexTable, index)
    end
  else
    for i = 1, myArchiveNum do
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
      if IsNewbieWorld(worldInfo.worldid) or worldInfo.worldtype == 2 or worldInfo.worldtype == 9 then
      else
        Log("2. NormalCreate:")
        table.insert(mCreateRoomVar.Map.ArchiveIndexTable, i)
        if FastOnlineWID > 0 then
          Log("FastOnlineWID ArchiveIdx = " .. i)
          if FastOnlineWID == worldInfo.worldid then
            mCreateRoomVar.Map.CurChooseArchiveIdx = i
          end
        end
      end
    end
  end
  local list = getglobal(mCreateRoomVar.Map.mapBoxUI)
  list:initData(492, 490, 5, 1)
end

function UpdateOneCreateRoomArchive(worldInfo, archive)
  local name = getglobal(archive:GetName() .. "ArchiveName")
  local time = getglobal(archive:GetName() .. "ArchiveTime")
  local type = getglobal(archive:GetName() .. "ArchiveType")
  local pic = getglobal(archive:GetName() .. "Pic")
  local picExp = getglobal(archive:GetName() .. "PicExplain")
  archive:Show()
  picExp:Hide()
  name:SetText(ReplaceFilterString(worldInfo.worldname))
  local curTime = os.time()
  if curTime - worldInfo.logintime >= 86400 then
    time:SetText(GetS(512))
  else
    time:SetText(GetS(511) .. "\239\188\154" .. os.date("%X", worldInfo.logintime))
  end
  SetGameModelIcon(type, worldInfo.worldtype)
  if worldInfo.worldtype == 0 then
    type:SetTexUV(822, 84, 76, 76)
  elseif worldInfo.worldtype == 1 or worldInfo.worldtype == 3 then
    type:SetTexUV(901, 84, 76, 76)
  end
  local huires = Snapshot:getSnapshotTexture(worldInfo.worldid)
  pic:SetTextureHuires(huires)
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(worldInfo.fromowid)
  if mapIsBreakLaw == 1 or mapIsBreakLaw == 2 then
    pic:SetTexture("ui/snap_jubao.png")
    picExp:Show()
  end
  picExp:SetText(mapIsBreakLaw == 1 and GetS(20309) or mapIsBreakLaw == 2 and GetS(20310) or "")
end

function CreateRoomArchiveBox_OnMouseMove()
end

function CreateRoomArchiveBtn_OnClick(id)
  local index_type
  if id then
    index_type = 1
  else
    id = this:GetClientID() + 1
    index_type = 2
  end
  Log("CreateRoomArchiveBtn_OnClick: id = " .. id)
  if mCreateRoomVar.Map.CurChooseArchiveIdx == 0 then
    id = 1
  end
  CreateRoomChooseArchive(id, index_type)
  RoomSetInit()
end

function CreateRoomChooseArchive(index, index_type)
  Log("CreateRoomChooseArchive: index = " .. index)
  HideArchiveHightlightBox()
  local list = getglobal("CreateRoomArchiveBox")
  if list then
    local archiveUI = list:cellAtIndex(index - 1)
    if archiveUI then
      getglobal(archiveUI:GetName() .. "Check"):Show()
    end
  end
  if not ClientCurGame:isInGame() then
    if index_type == 1 and IsArchiveMapCollaborationMode() then
      mCreateRoomVar.Map.CurChooseArchiveIdx = index
    else
      mCreateRoomVar.Map.CurChooseArchiveIdx = mCreateRoomVar.Map.ArchiveIndexTable[index] or 1
    end
  end
end

function HideArchiveHightlightBox()
  local list = getglobal("CreateRoomArchiveBox")
  if list then
    for i = 1, #mCreateRoomVar.Map.ArchiveIndexTable do
      local archiveUI = list:cellAtIndex(i - 1)
      if archiveUI then
        getglobal(archiveUI:GetName() .. "Check"):Hide()
      end
    end
  end
end

local ChooseRecommendMapId = 0

function SetChooseRecommendMapId(mapid)
  ChooseRecommendMapId = mapId
end

function SetArchiveIdx(index)
  mCreateRoomVar.Map.CurChooseArchiveIdx = index
end

function GetArchiveTable()
  return mCreateRoomVar.Map.ArchiveIndexTable
end

function StarOnlineCreateRoom()
  if mIsStarOnlineEnter then
    DownloadAndEnterWorld()
  end
  mIsStarOnlineEnter = false
end

local isContinue = true

function SetEnterGameLoadingState(bContinue)
  isContinue = bContinue
end

WaitForDownloadAndEnterWorldMap = {map = nil, downloadError = false}

function DownloadAndEnterWorld()
  ShowLoadingFrame()
  local map = GetCurArchiveMapInfo("CurArchiveMap")
  WaitForDownloadAndEnterWorldMap.map = map
  WaitForDownloadAndEnterWorldMap.downloadError = false
  if map then
    local btnstate = GetMapDownloadBtnState(map)
    if btnstate.buttontype == DOWNBTN_CONTINUE_DOWNLOAD then
      CSOWorld:ContinueDownloadMap(map)
    elseif btnstate.buttontype ~= DOWNBTN_DOWNLOAD and btnstate.buttontype ~= DOWNBTN_ENTERWORLD and getglobal("LoadingFrame"):IsShown() then
      gb_HideLoadingFrame()
    end
  end
  threadpool:work(function()
    isContinue = true
    SetContinueCount(0)
    local tipsCount = 0
    while isContinue do
      tipsCount = tipsCount + 1
      if 0 == tipsCount % 3 then
        ShowGameTipsWithoutFilter(GetS(50177))
      end
      if DownloadMap(map) == true then
        local archiveNum = AccountManager:getMyWorldList():getNumWorld()
        local archiveList = GetArchiveData()
        for i = 1, archiveNum do
          if archiveList[i].info and archiveList[i].info.fromowid == map.owid then
            mCreateRoomVar.Map.CurChooseArchiveIdx = archiveList[i].index
            break
          end
        end
        local createExInfo = {
          passward = "",
          name = map.name,
          backup = false,
          maxPeople = 6,
          authority = 6
        }
        setCurInRoomName(map.name)
        print("isContinue:---------------->3", map.name, RoomInteractiveData.curInRoomName)
        RoomNumBtn_OnClick(6)
        local ret = OpenRoom(map.owid, createExInfo)
        isContinue = false
        if not ret then
          HideLoadingFrame()
          MainMenuStage_Enter()
        end
      end
      threadpool:wait(2)
    end
    if WaitForDownloadAndEnterWorldMap.map and WaitForDownloadAndEnterWorldMap.downloadError then
      HideLoadingFrame()
      MainMenuStage_Enter()
    end
    WaitForDownloadAndEnterWorldMap.map = nil
    WaitForDownloadAndEnterWorldMap.downloadError = false
  end)
end

function FastOpenOnLine(worldid, isRecommend, showChoose, hideReport, from)
  local index, btnName = GetCreateRoomUI2WorldId(worldid)
  if index then
    SetArchiveIdx(index)
    if isRecommend then
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(index - 1)
      if worldInfo then
        SetChooseRecommendMapId(worldInfo.worldid)
      end
    end
  end
  if not IsArchiveMapCollaborationMode() then
    RoomFrameBottomCreateRoom_OnClick(hideReport, from)
    if showChoose and index then
      for i, v in ipairs(GetArchiveTable()) do
        if v == index then
          ShowChooseMapFlag(i)
        end
      end
    end
  else
    ShowChooseMapFlag(index)
  end
end

function ShowChooseMapFlag(index)
  if index and 5 <= index then
    local offsetY = 0 - (index - 1) * 110
    getglobal(mCreateRoomVar.Map.mapBoxUI):setCurOffsetY(offsetY)
  end
  CreateRoomArchiveBtn_OnClick(index)
end

function ShowChooseMapWid(wid)
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  for _, index in ipairs(mCreateRoomVar.Map.ArchiveIndexTable) do
    local i = index - 1
    if myArchiveNum > i then
      local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i)
      if worldInfo and (tonumber(worldInfo.wid) == tonumber(worldid) or worldInfo.fromowid == tonumber(wid)) then
        ShowChooseMapFlag(index)
        break
      end
    end
  end
end

function GetCreateRoomUI2WorldId(worldid)
  local myArchiveNum = AccountManager:getMyWorldList():getNumWorld()
  for i = 1, myArchiveNum do
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(i - 1)
    if worldInfo and (tonumber(worldInfo.worldid) == tonumber(worldid) or worldInfo.fromowid == tonumber(worldid)) then
      return i
    end
  end
  return nil
end

function RoomFrameNoMapTipsCloseJump()
  if HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() then
    GetInst("UIManager"):Close("CloudServerLobby")
  end
  if IsRoomFrameShown() then
    CloseRoomFrame()
  end
end

function RoomFrameNoMapTipsCloseBtn_OnClick()
  getglobal("RoomFrameNoMapTips"):Hide()
end

function RoomFrameNoMapTipsDownloadBtn_OnClick()
  MessageBox(31, GetS(4971), function(btn)
    if btn == "right" then
      getglobal("RoomFrameNoMapTips"):Hide()
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MoreGame) then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common",
          "miniui/miniworld/common_comp",
          "miniui/miniworld/c_miniwork",
          "miniui/miniworld/c_hpm_common"
        })
        GetInst("MiniUIManager"):OpenUI("NewMiniWorksFrame", "miniui/miniworld/newMiniWorks", "NewMiniworksAutoGen", {})
      else
        getglobal("MiniWorksFrame"):Show()
      end
      local MiniWorksFrameLevel = getglobal("MiniWorksFrame"):GetFrameLevel()
      getglobal("RoomFrame"):SetFrameLevel(MiniWorksFrameLevel - 1)
      if IsRoomFrameShown() then
        CloseRoomFrame()
      end
    end
  end)
end

function RoomFrameNoMapTipsOkBtn_OnClick()
  getglobal("RoomFrameNoMapTips"):Hide()
  RoomFrameNoMapTipsCloseJump()
  if isEnableNewLobby and isEnableNewLobby() then
    newlobby_LobbyFrameCreateNewWorldBtn_OnClick()
  else
    LobbyFrameCreateNewWorldBtn_OnClick()
  end
end

function CreateRoomArchiveBox_tableCellAtIndex(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "CreateRoomArchiveBoxArchive" .. uiidx, "CreateRoomArchiveTemplate", "CreateRoomArchiveBox")
  else
    cell:Show()
  end
  local index = mCreateRoomVar.Map.ArchiveIndexTable[idx + 1]
  if index then
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(index - 1)
    UpdateOneCreateRoomArchive(worldInfo, cell)
    cell:SetClientUserData(0, index)
  end
  if index == mCreateRoomVar.Map.CurChooseArchiveIdx then
    getglobal(cell:GetName() .. "Check"):Show()
  else
    getglobal(cell:GetName() .. "Check"):Hide()
  end
  return cell
end

function CreateRoomArchiveBox_numberOfCellsInTableView(tableview)
  return #mCreateRoomVar.Map.ArchiveIndexTable
end

function CreateRoomArchiveBox_tableCellSizeForIndex(tableview, idx)
  return 18, 0, 455, 110
end

function CreateRoomArchiveBox_tableCellWillRecycle(tableview, cell)
  if cell then
    cell:Hide()
  end
end

local CreateRoomLimit = 6
local RoomDescTex = ""
local t_SurviveDescText = {
  106,
  107,
  108,
  109,
  110
}
local t_CreateDescText = {
  111,
  112,
  113,
  114,
  115
}

function RoomSetInit()
  local worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
  ArchiveWorldDesc = worldInfo
  ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
  gCreateRoomWorldID = worldInfo and worldInfo.worldid or nil
  if IsArchiveMapCollaborationMode() then
    getglobal("CreatRoomSetFrameStartGameBtnText"):SetText(GetS(25825))
  else
    getglobal("CreatRoomSetFrameStartGameBtnText"):SetText(GetS(3068))
  end
  local language = get_game_lang()
  local worldname = ""
  if worldInfo and worldInfo.multilangname and get_game_env() >= 10 then
    worldname = SignManagerGetInstance():parseTextFromLanguageJson(worldInfo.multilangname, language)
  end
  if worldname == "" then
    worldname = worldInfo.worldname
  end
  getglobal("CreatRoomSetFrameNameEdit"):SetText(worldname)
  RoomNumBtn_Layout(worldInfo)
  RoomLimitBtn_Layout()
  RoomSetDescInit(worldInfo)
  getglobal("CreatRoomSetFramePasswordEdit"):Clear()
  RoomSetLabelInit(worldInfo)
end

function CreateRoomFrameSetRoomNameEdit_OnFocusLost()
end

function CreateRoomFrameSetRoomNameEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
end

function CreateRoomFrameSetRoomNameEdit_OnTabPressed()
  SetCurEditBox("CreatRoomSetFramePasswordEdit")
end

local mRoomLimitSetVar = {
  nCurIndex = 1,
  pointFrameUI = "CreatRoomSetFrameLimit",
  topOffset = 0,
  leftOffset = 61,
  w = 183,
  Btns = {
    {
      nameID = 413,
      descID = 9076,
      limit = 6
    },
    {
      nameID = 414,
      descID = 9077,
      limit = 7
    }
  }
}

function RoomLimitBtn_Layout()
  Log("RoomLimitBtn_Layout:")
  for i = 1, #mRoomLimitSetVar.Btns do
    local btnUI = mRoomLimitSetVar.pointFrameUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local name = getglobal(btnUI .. "Name")
    local desc = getglobal(btnUI .. "Desc")
    local x = mRoomLimitSetVar.leftOffset + (i - 1) * mRoomLimitSetVar.w
    local y = mRoomLimitSetVar.topOffset
    btn:SetPoint("left", "CreatRoomSetFrameLimitTitle", "left", x, y)
    name:SetText("\239\188\136" .. GetS(mRoomLimitSetVar.Btns[i].nameID) .. "\239\188\137")
    desc:SetText("\239\188\136" .. GetS(mRoomLimitSetVar.Btns[i].descID) .. "\239\188\137")
  end
  RoomLimitBtnTempate_OnClick(1)
end

function RoomLimitBtnTempate_OnClick(id)
  Log("RoomLimitBtnTempate_OnClick:")
  if id then
  else
    id = this:GetClientID()
  end
  for i = 1, #mRoomLimitSetVar.Btns do
    local btnUI = mRoomLimitSetVar.pointFrameUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local checked = getglobal(btnUI .. "Checked")
    local name = getglobal(btnUI .. "Name")
    local desc = getglobal(btnUI .. "Desc")
    if id == i then
      checked:Show()
      mRoomLimitSetVar.nCurIndex = i
      CreateRoomLimit = mRoomLimitSetVar.Btns[i].limit
    else
      checked:Hide()
    end
  end
end

local mRoomNumSetVar = {
  nCol = 6,
  nCurIndex = 1,
  pointFrameUI = "CreatRoomSetFrameNum",
  topOffset = 0,
  leftOffset = 61,
  w = 61,
  h = 51,
  Btns = {
    {text = "1", num = 1},
    {text = "2", num = 2},
    {text = "3", num = 3},
    {text = "4", num = 4},
    {text = "5", num = 5},
    {text = "6", num = 6},
    {text = "10", num = 10},
    {text = "20", num = 20},
    {text = "30", num = 30},
    {text = "40", num = 40}
  }
}

function RoomNumBtn_Layout(worldInfo)
  Log("RoomNumBtn_Layout:")
  for i = 1, #mRoomNumSetVar.Btns do
    local btnUI = mRoomNumSetVar.pointFrameUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local btnName = getglobal(btnUI .. "Name")
    local col = (i - 1) % mRoomNumSetVar.nCol
    local row = math.floor((i - 1) / mRoomNumSetVar.nCol)
    local x = mRoomNumSetVar.leftOffset + mRoomNumSetVar.w * col
    local y = mRoomNumSetVar.topOffset + mRoomNumSetVar.h * row
    btn:SetPoint("left", "CreatRoomSetFrameNumTitle", "left", x, y)
    btnName:SetText(mRoomNumSetVar.Btns[i].text)
  end
  RoomNumBtn_OnClick(6)
  RoomNumBtn_Init(worldInfo)
end

function RoomNumBtn_OnClick(id)
  Log("RoomNumBtn_OnClick:")
  if id then
  else
    id = this:GetClientID()
  end
  for i = 1, #mRoomNumSetVar.Btns do
    local btnUI = mRoomNumSetVar.pointFrameUI .. "Btn" .. i
    if not HasUIFrame(btnUI) then
      break
    end
    local btn = getglobal(btnUI)
    local checked = getglobal(btnUI .. "Checked")
    local btnName = getglobal(btnUI .. "Name")
    if id == i then
      btnName:SetTextColor(55, 54, 49)
      checked:Show()
      mRoomNumSetVar.nCurIndex = i
    else
      btnName:SetTextColor(55, 54, 48)
      checked:Hide()
    end
  end
end

function RoomNumBtn_Init(worldInfo)
  Log("RoomNumBtn_Init:")
  if worldInfo then
    local maxPlayerNum = 6
    if GetClientInfo():isPC() then
      maxPlayerNum = 40
      getglobal("CreateRoomTestPCSpeedBtn"):Show()
      if mCreateRoomVar.Map.CurChooseArchiveIdx > 0 and 0 < worldInfo.maxplayers and 6 >= worldInfo.maxplayers and maxPlayerNum > worldInfo.maxplayers then
        maxPlayerNum = worldInfo.maxplayers
      end
    else
      getglobal("CreateRoomTestPCSpeedBtn"):Hide()
      maxPlayerNum = 6
    end
    if 10 <= maxPlayerNum then
      maxPlayerNum = math.floor(maxPlayerNum / 10) * 10
    elseif maxPlayerNum < 10 then
      maxPlayerNum = 6
    end
    for i = 1, #mRoomNumSetVar.Btns do
      local btnUI = mRoomNumSetVar.pointFrameUI .. "Btn" .. i
      if not HasUIFrame(btnUI) then
        break
      end
      local btn = getglobal(btnUI)
      if maxPlayerNum >= mRoomNumSetVar.Btns[i].num then
        btn:Show()
      else
        btn:Hide()
      end
    end
  end
end

local speed = 0
local speedloadtime = 0

function RespDownloadTestSpeedFile(obj, errcode)
  local timediff = GetGameInfo():GetCurTick() - speedloadtime
  speed = 391852 / timediff
  local maxplayers = math.ceil(speed * 10 / 1000 + 0.5)
  if maxplayers < 6 then
    maxplayers = 6
  elseif 40 < maxplayers then
    maxplayers = 40
  end
  local fpsMaxplayers = math.ceil(GameUI:GetFrameRate() * 40 / 950)
  if fpsMaxplayers < 6 then
    fpsMaxplayers = 6
  end
  if maxplayers > fpsMaxplayers then
    maxplayers = fpsMaxplayers
  end
  if 10 <= maxplayers then
    maxplayers = math.floor(maxplayers / 10) * 10
  elseif 6 < maxplayers and maxplayers < 10 then
    maxplayers = 6
  end
  local s = StringDefCsv:get(6092)
  s = string.gsub(s, "@num", maxplayers)
  MessageBox(4, s)
  speedloadtime = 0
  speed = 0
end

function CreateRoomTestPCSpeedBtn_OnClick()
  if 0 < speedloadtime then
    MessageBox(4, GetS(6093))
  else
    MessageBox(4, GetS(6093))
    speedloadtime = GetGameInfo():GetCurTick()
    gFunc_deleteStdioFile("testspeed")
    ns_http.func.downloadFile("http://mdownload.mini1.cn/testspeed/testspeedfile", "testspeed", nil, RespDownloadTestSpeedFile, nil)
  end
end

function CreateRoomFrameSetRoomPasswordEdit_OnEnterPressed()
  UIFrameMgr:setCurEditBox(nil)
end

function CreateRoomFrameSetRoomPasswordEdit_OnTabPressed()
  SetCurEditBox("CreatRoomSetFrameCommentEdit")
end

function CreateRoomFrameSetRoomPasswordCoderBtn_OnClick()
  TemplateEditBoxCoderBtn_OnClick(getglobal("CreatRoomSetFramePasswordEdit"), this)
end

function CreateRoomFrameSetRoomPasswordCoderBtn_OnShow()
  TemplateEditBoxCoderBtn_OnShow(getglobal("CreatRoomSetFramePasswordEdit"), this)
end

function RoomSetDescInit(worldInfo)
  Log("RoomSetDescInit: CurChooseArchiveIdx = " .. mCreateRoomVar.Map.CurChooseArchiveIdx)
  if worldInfo == nil then
    return
  end
  if mCreateRoomVar.Map.CurChooseArchiveIdx > 0 then
    local text = ""
    local gameLabel = worldInfo.gameLabel
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(worldInfo.worldtype)
    end
    if worldInfo.worldtype == 0 then
      local randomNum = math.random(1, #t_SurviveDescText)
      text = GetS(t_SurviveDescText[randomNum])
    elseif worldInfo.worldtype == 1 or worldInfo.worldtype == 3 or worldInfo.worldtype == 4 then
      local randomNum = math.random(1, #t_CreateDescText)
      text = GetS(t_CreateDescText[randomNum])
    else
      local randomNum = math.random(1, #t_CreateDescText)
      text = GetS(t_CreateDescText[randomNum])
    end
    getglobal("CreatRoomSetFrameCommentEdit"):SetText(text, 255, 255, 255)
    RoomDescTex = text
  else
    getglobal("CreatRoomSetFrameCommentEdit"):SetText("", 255, 255, 255)
    RoomDescTex = ""
  end
end

function RoomSetLabelInit(worldInfo)
  Log("RoomSetLabelInit: CurChooseArchiveIdx = " .. mCreateRoomVar.Map.CurChooseArchiveIdx)
  if worldInfo == nil then
    return
  end
  if mCreateRoomVar.Map.CurChooseArchiveIdx > 0 then
    local text = ""
    local gameLabel = worldInfo.gameLabel
    if gameLabel == 0 then
      gameLabel = GetLabel2Owtype(worldInfo.worldtype)
    end
    if worldInfo.owneruin == worldInfo.realowneruin and worldInfo.open == 0 then
      gameLabel = GetLabel2Owtype(worldInfo.worldtype)
    end
    CreatRoomModeBtnTemplate_OnClick(RoomGetCreateLabelIndexByGameLabel(gameLabel))
    for i = 1, 7 do
      getglobal("CreatRoomTypeFrameType" .. i):Disable(true)
    end
    if worldInfo.owneruin == worldInfo.realowneruin and worldInfo.open == 0 then
      local labels = GetOptionalLabels2Owtype(worldInfo.worldtype)
      for i, v in ipairs(labels) do
        getglobal("CreatRoomTypeFrameType" .. RoomGetCreateLabelIndexByGameLabel(v)):Enable(true)
      end
    else
      getglobal("CreatRoomTypeFrameType" .. RoomGetCreateLabelIndexByGameLabel(gameLabel)):Enable(true)
    end
  end
end

function RoomGetCreateLabelIndexByGameLabel(label)
  if type(label) == "number" and 100 < label then
    label = label - 100
  end
  for i, v in ipairs(mCreateRoomVar.Type.Infos) do
    if label == v.filterType then
      return i
    end
  end
  return 7
end

function CreateRoomFrameSetDescEdit_OnFocusLost()
end

function CreateRoomFrameSetDescEdit_OnTabPressed()
  SetCurEditBox("CreatRoomSetFrameNameEdit")
end

local IsOpeningRoom = false
local IsUploadingRooms = {
  Thumb = false,
  Mods = false,
  Intros = false,
  UILibs = false,
  AudioConfig = false,
  Translate = false,
  createArgs = {}
}
local OpeningRoomModUrl, OpeningRoomMatModUuid, OpeningRoomUILibsUrl, OpeningRoomAudioConfigUrl, OpeninfRoomTranslate
local EnableDeepLink = false
CreateRoomBackupTips = true
local CurUploadingIntroUrl = ""

function GetCurUploadingIntroUrl()
  return CurUploadingIntroUrl
end

local createRoomFrameStartGameNum = 0

function CreateRoomSetStartGameNum(num)
  createRoomFrameStartGameNum = num
end

function GetIsOpeningRoom()
  return IsOpeningRoom
end

function SetIsOpeningRoom(open)
  IsOpeningRoom = open
end

function SetOpeningRoomMatModUuid(uuid)
  OpeningRoomMatModUuid = uuid
end

function GetOpeningRoomMatModUuid()
  return OpeningRoomMatModUuid
end

function CreateRoomForAllCloud(mapowid, createExInfo, noReport)
  local worldInfo = AccountManager:findWorldDesc(mapowid)
  if worldInfo ~= nil and IsArchiveMapCollaborationMode(worldInfo.worldid) then
    CreateRoomFrameSetStartGameBtn_OnClick(worldid, createExInfo, noReport)
    return false
  end
  if worldInfo == nil then
    local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo({mapowid}, nil, true, true) or {}
    local mapInfo = maps[1]
    if not mapInfo then
      return false
    end
    worldInfo = CreateWorldDescFromMap(mapInfo)
  end
  local isDown = IsDownloadMap(worldInfo)
  local fromowid = worldInfo.fromowid
  if fromowid == 0 then
    fromowid = worldInfo.worldid
  end
  if not CheckMapOpenOnline(fromowid, worldInfo.open, isDown, fromowid) then
    return false
  end
  local spData = deep_copy_table(createExInfo or {})
  spData.outtime = 30
  if ClientCurGame and ClientCurGame:isInGame() then
    ArchiveWorldDescWorldId = fromowid
    EnterMainMenuInfo.CreateCloudRoom = true
    EnterMainMenuInfo.OpenRoomEx = {worldid = fromowid, createExInfo = createExInfo}
    HideUI2GoMainMenu()
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return false
  else
    local ret, tips = GetInst("RoomService"):ReqCreateQuickupCSRoomByMap(fromowid, spData)
    if not ret then
      ShowGameTips(tips or GetS(35888))
    elseif isEnableNewCreatRoom and isEnableNewCreatRoom() then
      GetInst("MiniUIManager"):HideUI("RoomArchiveAutoGen")
      GetInst("MiniUIManager"):HideUI("NewCreateRoomAutoGen")
    else
      getglobal("CreateRoomFrame"):Hide()
    end
    return ret
  end
  EnterMainMenuInfo.openAllCloudRoom = true
  EnterMainMenuInfo.openAllCloudRoomEx = {
    owid = fromowid,
    call = function()
      if isEnableNewCreatRoom and isEnableNewCreatRoom() then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/common_comp",
          "miniui/miniworld/common"
        })
        GetInst("MiniUIManager"):OpenUI("NewCreateRoom", "miniui/miniworld/createRoom", "NewCreateRoomAutoGen", {owid = fromowid, sceneid = 1302})
        if RoomManager.setCreateRoomPathType then
          RoomManager:setCreateRoomPathType(2)
        end
      end
      threadpool:work(function()
        local ret, tips = GetInst("RoomService"):ReqCreateQuickupCSRoomByMap(fromowid, spData)
        if not ret then
          ShowGameTips(tips or GetS(35888))
        elseif isEnableNewCreatRoom and isEnableNewCreatRoom() then
          GetInst("MiniUIManager"):HideUI("RoomArchiveAutoGen")
          GetInst("MiniUIManager"):HideUI("NewCreateRoomAutoGen")
        else
          getglobal("CreateRoomFrame"):Hide()
        end
      end)
    end
  }
  HideUI2GoMainMenu()
  GetClientGameManagerPtr():gotoGame("MainMenuStage")
  return true
end

function CreateRoomFrameSetStartGameBtn_WithAllCloudAB_OnClick()
  if G_CheckABTestSwitchOfAllCloud() then
    local worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
    if worldInfo then
      CreateRoomForAllCloud(worldInfo.fromowid)
    end
  else
    CreateRoomFrameSetStartGameBtn_OnClick()
  end
end

function CreateRoomFrameSetStartGameBtn_OnClick(worldid, createExInfo, noReport)
  if not noReport then
    standReportEvent("13", "MINI_MAP_CREATE_1", "GameStart", "click")
  end
  local worldInfo
  if worldid then
    worldInfo = AccountManager:findWorldDesc(worldid)
  else
    worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
  end
  if not worldInfo then
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  worldid = worldInfo.worldid
  local networkState = GetNetworkState()
  if 0 < networkState and networkState <= 5 then
    local net_work_power = GetClientInfo():getNetworkSignal() or 0
    if net_work_power <= 1 and IsRoomFrameShown() and createRoomFrameStartGameNum < 2 then
      MessageBox(5, GetS(25841), function(str)
        if str == "left" then
          CreateRoomFrameSetStartGameBtn_OnClick2(worldid, createExInfo)
        else
          createRoomFrameStartGameNum = createRoomFrameStartGameNum + 1
          SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        end
      end)
    else
      CreateRoomFrameSetStartGameBtn_OnClick2(worldid, createExInfo)
    end
  elseif networkState == 0 then
    ShowGameTips(GetS(282))
  else
    MessageBox(5, GetS(25841), function(str)
      if str == "left" then
        CreateRoomFrameSetStartGameBtn_OnClick2(worldid, createExInfo)
      else
        createRoomFrameStartGameNum = createRoomFrameStartGameNum + 1
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      end
    end)
  end
  if not noReport then
    local hundredNum, tenNum, singleNum = 0, 2, 0
    hundredNum = isMapOwner(worldInfo)
    singleNum = getMapWorldType(worldInfo)
    local cid = worldInfo.worldid
    if cid == 0 or cid ~= worldInfo.fromowid then
      cid = worldInfo.fromowid
    end
    local standby1 = hundredNum * 100 + tenNum * 10 + singleNum
    InsertStandReportGameOpenParamArg({
      cid = cid,
      standby1 = standby1,
      sceneid = "13",
      cardid = "MINI_MAP_CREATE_1",
      compid = "GameStart"
    })
    GetInst("ReportGameDataManager"):NewGameLoadParam("13", "MINI_MAP_CREATE_1", "GameStart")
    GetInst("ReportGameDataManager"):SetGameMapOwn(hundredNum)
    GetInst("ReportGameDataManager"):SetGameNetType(GetInst("ReportGameDataManager"):GetGameNetTypeDefine().onlineMode)
    GetInst("ReportGameDataManager"):SetGameMapMode(singleNum)
  end
end

function CreateRoomFrameSetStartGameBtn_OnClick2(worldid, createExInfo)
  local worldInfo
  if worldid then
    worldInfo = AccountManager:findWorldDesc(worldid)
  else
    worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
  end
  if not worldInfo then
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  worldid = worldInfo.worldid
  if not IsArchiveMapCollaborationMode(worldid) then
    if ns_data.IsGameFunctionProhibited("r", 10572, 10592) then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    local isDown = IsDownloadMap(worldInfo)
    if not CheckMapOpenOnline(worldInfo.worldid, worldInfo.open, isDown, worldInfo.worldid) then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if worldInfo.openpushtype == 3 and IsNewbieWorld(worldInfo.worldid) == false then
      if worldInfo.open == 0 then
        local text = GetS(159)
        MessageBox(4, text)
        getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190")
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
      local text = GetS(160)
      
      local function callback(flag, data)
        if flag == "left" then
          DownMyWorld2Net(nil, worldInfo)
        end
      end
      
      MessageBox(5, text, callback, nil)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if worldInfo.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if IsOpeningRoom or getglobal("LoadLoopFrame"):IsShown() then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    elseif mCreateRoomVar.Map.CurChooseArchiveIdx > 0 or worldInfo then
      if GetNetworkState() == 2 then
        MessageBox(7, GetS(21), function(str)
          if str == "left" then
            Log("OpenRoom3")
            OpenRoom(worldid, createExInfo)
          else
            SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
          end
        end)
      elseif GetNetworkState() == 0 then
        ShowGameTips(GetS(282))
      else
        setCurInRoomName(getglobal("CreatRoomSetFrameNameEdit"):GetText())
        if isEnableNewCreatRoom and isEnableNewCreatRoom() and createExInfo and createExInfo.backUp ~= nil then
          if not createExInfo.backUp then
            OpenRoom(worldid, createExInfo)
          else
            OnCreateRoomBackupTips("right", worldid, createExInfo)
          end
        elseif not CheckCreateRoomBackupTips(worldid, createExInfo) then
          Log("OpenRoom1")
          OpenRoom(worldid, createExInfo)
        end
      end
    end
  else
    if CollaborationModeIllegalReportTime and AccountManager:getSvrTime() < CollaborationModeIllegalReportTime then
      ShowGameTipsWithoutFilter(GetS(25824, os.date("%Y-%m-%d %H:%M", CollaborationModeIllegalReportTime)), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if ns_data.IsGameFunctionProhibited("cr", 25824, 25824) then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if worldInfo.openpushtype == 3 and IsNewbieWorld(worldInfo.worldid) == false then
      if worldInfo.open == 0 then
        local text = GetS(159)
        MessageBox(4, text)
        getglobal("MessageBoxFrame"):SetClientString("\229\136\135\230\141\162\229\184\144\229\143\183\230\156\170\229\136\134\228\186\171\229\156\176\229\155\190")
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
      local text = GetS(160)
      
      local function callback(flag, data)
        if flag == "left" then
          DownMyWorld2Net(nil, worldInfo)
        end
      end
      
      MessageBox(5, text, callback, nil)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if worldInfo.openpushtype >= 4 then
      ShowGameTips(GetS(15), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    
    local function callback(flag, data)
      if flag == "right" then
        if IsOpeningRoom or getglobal("LoadLoopFrame"):IsShown() then
          SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        elseif GetClientInfo():getNetworkState() == 2 then
          MessageBox(7, GetS(21), function(str)
            if str == "left" then
              Log("OpenRoom3")
              IsCreatingColloborationModeRoom = true
              OpenRoom(worldid, createExInfo)
            else
              SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
            end
          end)
        else
          setCurInRoomName(getglobal("CreatRoomSetFrameNameEdit"):GetText())
          IsCreatingColloborationModeRoom = true
          OpenRoom(worldid, createExInfo)
        end
      else
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      end
    end
    
    if createExInfo and createExInfo.teamid then
      callback("right")
    else
      MessageBox(31, GetS(25821), callback, nil)
    end
  end
end

local FirstTimeOmletDeeplink = true

function CreateRoomFrameSetDeepLinkBtn_OnClick()
  if Android:IsBlockArt() then
    EnableDeepLink = true
  else
    EnableDeepLink = false
  end
  if FirstTimeOmletDeeplink then
    MessageBox(5, GetS(1120), OnFirstTimeOmletDeeplinkTips)
  end
  if FirstTimeOmletDeeplink ~= true and EnableDeepLink then
    local uin = AccountManager:getUin()
    local passwordEdit = getglobal("CreatRoomSetFramePasswordEdit")
    local password = passwordEdit:GetText()
    if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
      password = passwordEdit:GetPassWord()
    end
    SdkManager:omletDeepLink(uin, password)
    EnableDeepLink = false
    CreateRoomFrameSetStartGameBtn_OnClick()
  end
end

function OnFirstTimeOmletDeeplinkTips(btn)
  if btn == "left" and EnableDeepLink then
    FirstTimeOmletDeeplink = false
    local uin = AccountManager:getUin()
    local passwordEdit = getglobal("CreatRoomSetFramePasswordEdit")
    local password = passwordEdit:GetText()
    if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
      password = passwordEdit:GetPassWord()
    end
    SdkManager:omletDeepLink(uin, password)
    EnableDeepLink = false
  end
end

function CheckCreateRoomBackupTips(worldid, createExInfo)
  if createExInfo ~= nil and createExInfo.directOpenRoom ~= nil and createExInfo.directOpenRoom == true then
    return false
  end
  if CreateRoomLimit == 6 and CreateRoomBackupTips then
    MessageBox(31, GetS(4978), function(str)
      OnCreateRoomBackupTips(str, worldid, createExInfo)
    end)
    return true
  end
  return false
end

function OnCreateRoomBackupTips(btn, worldid, createExInfo)
  if btn == "right" then
    local worldInfo
    if worldid then
      worldInfo = AccountManager:findWorldDesc(worldid)
    else
      worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
    end
    if not worldInfo then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    local id = worldInfo.worldid
    
    local function backupCallBack(backupResult)
      threadpool:delay(3, function()
        if backupResult == 1 then
          ShowGameTips(GetS(4016), 3)
        elseif backupResult == 2 then
          ShowGameTips(GetS(4017), 3)
        end
        HideNoTransparentLoadLoop()
      end)
      OpenRoom(id, createExInfo)
    end
    
    ShowNoTransparentLoadLoop()
    threadpool:work(function()
      OnlineWorldBackup(id, backupCallBack)
    end)
    return
  end
  ShowNoTransparentLoadLoop()
  OpenRoom(worldid, createExInfo)
  threadpool:delay(2, function()
    HideNoTransparentLoadLoop()
  end)
end

function OpenRoom(worldid, createExInfo)
  if createExInfo and next(createExInfo) then
    SetCreateRoomInfo(createExInfo)
  end
  Log("OpenRoom")
  local teamupSer = GetInst("TeamupService")
  if (createExInfo == nil or not createExInfo.teamid) and teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if not mIsLanRoom then
    local havelogin = false
    if _G.check_use_new_server() then
      if AccountManager:isLogin() then
        havelogin = true
      else
        Log("OpenRoom try login...")
        if AccountManager:data_update() == 0 then
          havelogin = true
          AccountManager:tryRoomServerLoginHttp()
          ShowGameTips(GetS(3272), 3)
          SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
          return
        else
          havelogin = false
        end
      end
      if (AccountManager:getUin() or 0) < 1000 then
        havelogin = false
      end
    else
      havelogin = (AccountManager:getUin() or 0) >= 1000
    end
    if not havelogin then
      ShowGameTips(GetS(3272), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
  end
  local isCollaborationMode = IsArchiveMapCollaborationMode()
  if 0 >= mCreateRoomVar.Map.CurChooseArchiveIdx and not isCollaborationMode and worldid == nil then
    Log("OpenRoom mCreateRoomVar.Map.CurChooseArchiveIdx <= 0")
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  local worldInfo
  if worldid then
    worldInfo = AccountManager:findWorldDesc(worldid)
  elseif not isCollaborationMode then
    worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
  elseif ClientCurGame and ClientCurGame:isInGame() then
    worldInfo = AccountManager:getCurWorldDesc()
  else
    worldInfo = AccountManager:findWorldDesc(gCreateRoomWorldID)
  end
  if worldInfo == nil then
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  local verifyId = worldInfo.fromowid
  if not verifyId or verifyId == 0 then
    Log("OpenRoom not verifyId or verifyId == 0")
    verifyId = worldInfo.worldid
  end
  local isDown = IsDownloadMap(worldInfo)
  if not CheckMapOpenOnline(verifyId, worldInfo.open, isDown, worldInfo.worldid) then
    return
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(verifyId)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10562), 3)
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3633), 3)
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  if CheckFilterString(worldInfo.worldname .. ", " .. worldInfo.memo, false) or FilterMgr.GetFilterScore(worldInfo.worldname) or FilterMgr.GetFilterScore(worldInfo.memo) then
    ShowGameTips(GetS(10548), 3)
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  
  local function checkPassPortCallBack(ret)
    if ret == 0 then
      if ClientCurGame and ClientCurGame:isInGame() then
        if worldid then
          ArchiveWorldDesc = AccountManager:findWorldDesc(worldid)
          ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
          EnterMainMenuInfo.OpenRoom = true
          EnterMainMenuInfo.OpenRoomEx = {
            worldid = ArchiveWorldDesc.worldid,
            createExInfo = createExInfo
          }
        else
          ArchiveWorldDesc = AccountManager:getCurWorldDesc()
          ArchiveWorldDescWorldId = ArchiveWorldDesc.worldid
          EnterMainMenuInfo.OpenRoom = true
          EnterMainMenuInfo.OpenRoomEx = {
            worldid = ArchiveWorldDesc.worldid,
            createExInfo = createExInfo
          }
        end
        HideUI2GoMainMenu()
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
      CloudRoomEntranceCtrl:ClearRoomInfo()
      if CheckIsNoviceGuide(NewGuideStep.CREATROOM) then
        statisticsGameEventNew_InLatin(978)
        SetGuideStep(nil)
      end
      AccountManager:tryRoomServerLoginHttp()
      SetOpeningRoomMatModUuid(nil)
      local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
      ModMgr:loadWorldMods(worldInfo.worldid, loadmodflags)
      for i = 0, ModMgr:getMapModCount() - 1 do
        local moddesc = ModMgr:getMapModDescByIndex(i)
        if moddesc.modtype == 1 then
          SetOpeningRoomMatModUuid(moddesc.uuid)
        end
      end
      ModMgr:unLoadCurMods(worldInfo.worldid, false)
      ModMgr:clearDisableWorldMods()
      if GetOpeningRoomMatModUuid() then
        ReqGetMaterialModUnlocked(GetOpeningRoomMatModUuid(), function(unlocked)
          OpenRoomOnPermissionChecked(worldid, createExInfo)
        end)
      else
        OpenRoomOnPermissionChecked(worldid, createExInfo)
      end
      Lite:RestoreFunctionsInOnlineRoom()
      OnlineSourceStatistics(worldInfo.worldid, true)
      if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
        GetInst("ComeBackSysConfig"):RequestEvent(4)
      end
      if ret == 0 then
        EnterGameFromShopSkinDisplay()
      end
    elseif ret == 1 then
      ShowGameTips(GetS(21604), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    else
      ShowGameTipsWithoutFilter(GetS(3893), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    end
    if mComeBackInlineState ~= 0 then
      if ret == 0 then
        StatisticComeBackCreateGame(worldInfo, 9)
      else
        StatisticComeBackCreateGame(worldInfo, 10)
      end
    end
  end
  
  CheckPassPortInfo(worldInfo, checkPassPortCallBack)
  return true
end

local bLobbyCreateRoomFailed = false

function GetIsLobbyCreateRoomFailed()
  return bLobbyCreateRoomFailed
end

function OpenRoomOnPermissionChecked(worldid, createExInfo)
  Log("OpenRoomOnPermissionChecked")
  local worldInfo
  if worldid then
    worldInfo = AccountManager:findWorldDesc(worldid)
  elseif not IsArchiveMapCollaborationMode() then
    if mCreateRoomVar.Map.CurChooseArchiveIdx > 0 then
      worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
      if worldInfo == nil then
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
    else
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
  else
    worldInfo = AccountManager:findWorldDesc(gCreateRoomWorldID)
    if worldInfo == nil then
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
  end
  if worldInfo == nil then
    SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
    return
  end
  SetIsOpeningRoom(true)
  bLobbyCreateRoomFailed = false
  IsUploadingRooms.createArgs = {}
  IsUploadingRooms.createArgs.worldid = worldid
  IsUploadingRooms.createArgs.createExInfo = createExInfo
  for k, v in pairs(IsUploadingRooms) do
    if "table" ~= type(v) then
      IsUploadingRooms[k] = true
    end
  end
  RoomshowCircleFlag()
  if AccountManager:loginRoomServer(false) then
    AccountManager:uploadRoomThumbnail(worldInfo.worldid)
    AccountManager:uploadRoomMods(worldInfo.worldid)
    AccountManager:uploadRoomIntros(worldInfo.worldid)
    AccountManager:uploadRoomUILibs(worldInfo.worldid)
    threadpool:work(function()
      _G.SSMgrAssets:UploadRoomAssetsConfig(worldInfo.worldid, worldInfo.fromowid, worldInfo.realowneruin)
    end)
    if TranslateMgr and TranslateMgr.uploadTranslateForMultiplay then
      TranslateMgr:uploadTranslateForMultiplay(worldInfo.worldid)
    end
  end
  Log("--------gamelabel----" .. worldInfo.gameLabel .. "  worldType:" .. worldInfo.worldtype)
  if 1 < worldInfo.realowneruin and worldInfo.owneruin ~= worldInfo.realowneruin then
    statisticsGameEvent(8007, "%d", worldInfo.worldtype)
    statisticsGameEvent(8008, "%d", worldInfo.gameLabel)
  else
    statisticsGameEvent(8006, "%d", worldInfo.worldtype)
  end
end

function CheckOpenRoomFinish()
  local finish = true
  for _, v in pairs(IsUploadingRooms) do
    if v and "table" ~= type(v) then
      finish = false
    end
  end
  return finish
end

function onRoomThumbnailUploaded(result)
  MiniLog("Harkey openRoom onRoomThumbnailUploaded", result)
  IsUploadingRooms.Thumb = false
  if result ~= 0 then
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  elseif IsOpenRoomAllUpload() then
    SetIsOpeningRoom(false)
  end
end

function onRoomModsUploaded(result, downloadurl)
  MiniLog("Harkey openRoom onRoomModsUploaded: " .. result .. ", '" .. downloadurl .. "'")
  IsUploadingRooms.Mods = false
  OpeningRoomModUrl = downloadurl
  if result ~= 0 then
    ShowGameTips(GetS(4785) .. "(" .. result .. ")", 3)
    OnOpenRoomFailed(IsUploadingRooms.createArgs.createExInfo)
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  elseif IsOpenRoomAllUpload() then
    SetIsOpeningRoom(false)
  end
end

function onRoomIntrosUploaded(result, downloadurl)
  MiniLog("Harkey openRoom onRoomIntrosUploaded", result)
  IsUploadingRooms.Intros = false
  CurUploadingIntroUrl = downloadurl
  if result ~= 0 then
    ShowGameTips(GetS(4785) .. "(" .. result .. ")", 3)
    OnOpenRoomFailed(IsUploadingRooms.createArgs.createExInfo)
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  elseif IsOpenRoomAllUpload() then
    SetIsOpeningRoom(false)
  end
end

function onRoomUILibsUploaded(result, downloadurl)
  MiniLog("Harkey openRoom onRoomUILibsUploaded: " .. result .. ", '" .. downloadurl .. "'")
  IsUploadingRooms.UILibs = false
  OpeningRoomUILibsUrl = downloadurl
  if result ~= 0 then
    ShowGameTips(GetS(4785) .. "(" .. result .. ")", 3)
    OnOpenRoomFailed(IsUploadingRooms.createArgs.createExInfo)
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  elseif IsOpenRoomAllUpload() then
    SetIsOpeningRoom(false)
  end
end

function onRoomAudioConfigUploaded(result, downloadurl)
  MiniLog("Harkey openRoom onRoomAudioConfigUploaded: " .. result .. ", '" .. downloadurl .. "'")
  IsUploadingRooms.AudioConfig = false
  OpeningRoomAudioConfigUrl = downloadurl
  if result ~= 0 then
    ShowGameTips(GetS(16165) .. "(" .. result .. ")", 3)
    OnOpenRoomFailed(IsUploadingRooms.createArgs.createExInfo)
    return
  end
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  elseif IsOpenRoomAllUpload() then
    SetIsOpeningRoom(false)
  end
end

function onRoomTranslateInfoUploaded(result, downloadurl)
  downloadurl = downloadurl or ""
  Log("onRoomTranslateInfoUploaded: " .. downloadurl .. "'")
  IsUploadingRooms.Translate = false
  OpeninfRoomTranslate = downloadurl
  if CheckOpenRoomFinish() then
    OnOpenRoomFinish(IsUploadingRooms.createArgs.worldid, IsUploadingRooms.createArgs.createExInfo)
  end
end

function IsOpenRoomAllUpload()
  if not IsUploadingRooms.Intros and not IsUploadingRooms.Mods and not IsUploadingRooms.Thumb and not IsUploadingRooms.UILibs and not IsUploadingRooms.AudioConfig and not IsUploadingRooms.Translate then
    return true
  end
  return false
end

function OnOpenRoomFinish(worldid, createExInfo)
  MiniLog("Harkey openRoom OnOpenRoomFinish()", IsOpeningRoom)
  if getglobal("LoadLoopFrame") then
    RoomCloseCircleFlag()
  end
  createExInfo = createExInfo or {}
  HideLobby()
  if IsUIFrameShown("RoomFrame") then
    DebugGuideLog("\229\133\179\233\151\173\232\129\148\230\156\186\229\164\167\229\142\133 OnOpenRoomFinish", gDebugTraceback())
    getglobal("RoomFrame"):Hide()
  end
  local isCollaborationMode = IsArchiveMapCollaborationMode()
  if (GetClientInfo():isAppFront() or isCollaborationMode or worldid) and IsOpeningRoom then
    SetIsOpeningRoom(false)
    bLobbyCreateRoomFailed = false
    local CreateRoomNum, CreateType, worldInfo, roomName
    local teamMode = false
    if createExInfo.teamid then
      teamMode = true
    end
    if not isCollaborationMode then
      if worldid then
        worldInfo = AccountManager:findWorldDesc(worldid)
      else
        if mCreateRoomVar.Map.CurChooseArchiveIdx <= 0 then
          SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
          return
        end
        worldInfo = AccountManager:getMyWorldList():getWorldDesc(mCreateRoomVar.Map.CurChooseArchiveIdx - 1)
      end
      if worldInfo == nil then
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
      CreateType = worldInfo.gameLabel
      if CreateType == 0 then
        CreateType = GetLabel2Owtype(worldInfo.worldtype)
      end
      if 0 ~= mCreateRoomVar.Type.CurIndex then
        CreateType = mCreateRoomVar.Type.Infos[mCreateRoomVar.Type.CurIndex].filterType
      end
      CreateRoomNum = mRoomNumSetVar.Btns[mRoomNumSetVar.nCurIndex].num
      roomName = getglobal("CreatRoomSetFrameNameEdit"):GetText()
    else
      if worldid then
        worldInfo = AccountManager:findWorldDesc(worldid)
      else
        worldInfo = AccountManager:findWorldDesc(gCreateRoomWorldID)
      end
      if worldInfo == nil then
        SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
        return
      end
      CreateType = GetLabel2Owtype(worldInfo.worldtype)
      CreateRoomNum = 6
      roomName = worldInfo.worldname
    end
    if CheckFilterString(roomName, false) or FilterMgr.GetFilterScore(roomName) then
      ShowGameTips(GetS(10548), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    if teamMode then
      roomName = createExInfo.roomName or worldInfo.worldname
      CreateRoomNum = createExInfo.playerMax or 6
      CreateType = GetLabel2Owtype(worldInfo.worldtype)
    end
    if roomName == "" then
      roomName = getglobal("CreatRoomSetFrameNameEdit"):GetText()
    end
    local curVersion = GetClientInfo():GetClientVersion()
    local IsLanRoom = mIsLanRoom
    local passwordEdit = getglobal("CreatRoomSetFramePasswordEdit")
    local password = passwordEdit:GetText()
    if passwordEdit.IsCoderEditMethod and passwordEdit:IsCoderEditMethod() then
      password = passwordEdit:GetPassWord()
    end
    local style
    if not isCollaborationMode and not teamMode and isEnableNewCreatRoom and isEnableNewCreatRoom() then
      CreateRoomLimit = createExInfo.authority or 6
      CreateRoomNum = createExInfo.maxPeople
      password = createExInfo.password
      style = createExInfo.style
      roomName = createExInfo.name
      if not CreateType or CreateType <= 0 then
        CreateType = GetLabel2Owtype(worldInfo.worldtype)
      end
    end
    local t_extra = {}
    if t_RoomTypeInfo[CreateType] and t_RoomTypeInfo[CreateType].nameId then
      t_extra.autoTag = GetS(t_RoomTypeInfo[CreateType].nameId)
    else
      t_extra.autoTag = ""
    end
    t_extra.version = GetClientInfo():clientVersionToStr(curVersion)
    t_extra.gender = ns_playercenter.gender or 0
    t_extra.teamid = createExInfo and createExInfo.id
    t_extra.style = style
    local vipinfo = AccountManager:getAccountData():getVipInfo()
    if vipinfo then
      t_extra.vipType = vipinfo.vipType
      t_extra.vipLevel = vipinfo.vipLevel
      t_extra.vipExp = vipinfo.vipExp
    end
    if OpeningRoomMatModUuid then
      t_extra.modUuids = {OpeningRoomMatModUuid}
    else
      t_extra.modUuids = {}
    end
    t_extra.modurl = OpeningRoomModUrl
    t_extra.limit = CreateRoomLimit
    t_extra.uilibsurl = OpeningRoomUILibsUrl
    t_extra.platform = GetClientInfo():isPC() and 1 or 2
    if 0 < worldInfo.translate_supportlang - math.pow(2, get_game_lang()) then
      t_extra.translate_supportlang = worldInfo.translate_supportlang
    end
    t_extra.translate_sourcelang = worldInfo.translate_sourcelang
    t_extra.audioconfigurl = OpeningRoomAudioConfigUrl
    t_extra.translate = OpeninfRoomTranslate
    t_extra.uniqueCode = CalculateUniqueCode()
    t_extra.map_version = worldInfo.shareVersion or ""
    local editorSceneSwitch = worldInfo.editorSceneSwitch or 0
    t_extra.editorSceneSwitch = editorSceneSwitch
    print("t_extra = ", t_extra)
    local text = JSON:encode(t_extra)
    InsertStandReportGameOpenParamArg({
      standby2 = t_extra.uniqueCode
    })
    GetInst("ReportGameDataManager"):SetGameLoadParamStandby3(t_extra.uniqueCode)
    local cantrace = GetIWorldConfig():getGameData("cantrace")
    if teamMode then
      cantrace = 0
    end
    if createExInfo.preinstallShowName then
      roomName = createExInfo.preinstallShowName
    end
    AccountManager:createRoom(worldInfo.worldtype, roomName, CreateRoomNum, password, RoomDescTex, text, CreateType, CreateRoomLimit, IsLanRoom, cantrace, worldInfo.shareVersion, worldInfo.editorSceneSwitch)
    setHostRoomRule(createExInfo)
    if TranslateMgr then
      TranslateMgr:setIsCreateRoom(true)
    end
    if not AccountManager:requestEnterWorld(worldInfo.worldid, true, 0, teamMode) then
      ShowGameTips(GetS(146), 3)
      SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
      return
    end
    NewBattlePassEventOnTrigger("mulgame")
    if worldInfo.worldtype == 5 then
      EnterMainMenuInfo.ReopenRoomInfo = {}
      EnterMainMenuInfo.ReopenRoomInfo.WorldType = worldInfo.worldtype
      EnterMainMenuInfo.ReopenRoomInfo.RoomName = roomName
      EnterMainMenuInfo.ReopenRoomInfo.CreateRoomNum = CreateRoomNum
      EnterMainMenuInfo.ReopenRoomInfo.Passworld = password
      EnterMainMenuInfo.ReopenRoomInfo.RoomDescTex = RoomDescTex
      EnterMainMenuInfo.ReopenRoomInfo.Text = text
      EnterMainMenuInfo.ReopenRoomInfo.CreateType = CreateType
      EnterMainMenuInfo.ReopenRoomInfo.CreateRoomLimit = CreateRoomLimit
      EnterMainMenuInfo.ReopenRoomInfo.IsLanRoom = IsLanRoom
      EnterMainMenuInfo.ReopenRoomInfo.WorldId = worldInfo.worldid
      EnterMainMenuInfo.ReopenRoomInfo.ShareVersion = worldInfo.shareVersion
      EnterMainMenuInfo.ReopenRoomInfo.editorSceneSwitch = worldInfo.editorSceneSwitch
      EnterSurviveGameInfo.PassWorld = password
    end
    if not EnterMainMenuInfo.LobbyOnline then
      EnterMainMenuInfo.RoomCurLabel = mRoomFrameVar.CurLeftBtnIndex
    end
    WWW_ma_multigame()
    ns_ma.ma_play_map_set_enter({
      where = "create_room"
    })
    if worldInfo.worldtype == 4 then
      PermitsCallModuleScript("setIgnorePermit", false)
    end
    SetAllDisableItemPermits(true)
    if worldInfo.worldtype == 0 then
      StatisticsTools:gameEvent("EnterSurviveWNum")
    elseif worldInfo.worldtype == 1 or worldInfo.worldtype == 3 then
      StatisticsTools:gameEvent("EnterCreateWNum")
    end
    StatisticsTools:gameEvent("CreateRoomNum")
    local isPassword = true
    if password == nil or password == "" then
      isPassword = false
    else
      isPassword = true
    end
    local staticsRoomType = 1
    if t_extra.platform == 1 then
      staticsRoomType = 2
    end
    StatisticsTools:createRoom(IsLanRoom, CreateType, isPassword, CreateRoomLimit, SAID_CreateRoomEx, "", tostring(staticsRoomType))
    if 0 < ChooseRecommendMapId and ChooseRecommendMapId == worldInfo.worldid then
      statisticsGameEvent(SAID_CreateRecommendRoom, "%lld", ChooseRecommendMapId)
    end
    RoomInteractiveData.curMapwid = 0
    RoomInteractiveData.connect_mode = nil
    RoomInteractiveData.curInRoomName = roomName
    RoomInteractiveData.curRoomName = roomName
    RoomInteractiveData.curRoomPW = password
    RoomInteractiveData.cur_gameLabel = CreateType
    if teamMode then
      RoomInteractiveData.connect_mode = 2
    end
    RoomInteractiveData.curStyle = style
    if isEnableNewCreatRoom and isEnableNewCreatRoom() then
      if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        GetInst("MiniUIManager"):CloseUI("RoomArchiveAutoGen")
      else
        GetInst("MiniUIManager"):CloseUI("RoomArchiveNewAutoGen")
      end
    else
      getglobal("CreateRoomFrame"):Hide()
    end
    GetInst("UIManager"):Close("MapRoom")
    CloseRoomFrame()
    GetInst("UIManager"):Close("CloudServerLobby")
    if IsUIFrameShown("ArchiveInfoFrameEx") then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
    if getglobal("MiniWorksTopicDetail"):IsShown() then
      GetInst("UIManager"):Close("MiniWorksTopicDetail")
    end
    GetInst("MiniUIManager"):CloseUI("TeamupMainAutoGen")
    if not getglobal("LoadingFrame"):IsShown() then
      ShowLoadingFrame()
    end
    local mapid = 0
    if worldInfo.fromowid == 0 then
      mapid = worldInfo.worldid
    else
      mapid = worldInfo.fromowid
    end
    local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
    worldListRecentlyOpened:saveRecentlyPlayedMap(tostring(mapid), worldInfo.worldid, "", "", worldInfo.worldname, CREAT_ROOM)
    if teamMode then
      local teamupSer = GetInst("TeamupService")
      if teamupSer then
        teamupSer:NotifyMemberTips(GetS(26081), {
          AccountManager:getUin()
        })
      end
    end
    return true
  end
  SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
end

function OnOpenRoomFailed(createExInfo)
  Log("OnOpenRoomFailed()")
  if getglobal("LoadLoopFrame") then
    RoomCloseCircleFlag()
  end
  if CreateRoomInviteFriendMgr then
    CreateRoomInviteFriendMgr:clearAllCacheInfo()
  end
  SetIsOpeningRoom(false)
  bLobbyCreateRoomFailed = true
  IsUploadingRooms.createArgs = {}
  for k, v in pairs(IsUploadingRooms) do
    if "table" ~= type(v) then
      IsUploadingRooms[k] = false
    end
  end
  OpeningRoomMatModUuid = nil
  SafeCallTabMebFuncByKey(createExInfo, "abortCallBack")
  if not getglobal("Roomframe") or not IsRoomFrameShown() then
    ShowLobby()
  end
  EnterMainMenuInfo.LobbyOnline = false
end

function IsCloudLanguage()
  local languages = ns_version.cloud_language
  for i = 1, #languages do
    if get_game_lang() == languages[i] then
      return true
    end
  end
  return false
end

function IsCloudCountry()
  local countries = ns_version.cloud_country
  if countries then
    for i = 1, #countries do
      if get_game_country() == countries[i] then
        return true
      end
    end
  end
  return false
end

function GetCloudAbTestResult()
  if ABTestMgr.IsABHitExpAccount then
    return ABTestMgr.IsABHitExpAccount("work_hall_cloud")
  end
  return false
end

function IsEnterFromCloudServer()
  if IsCloudCountry() then
    return true
  end
  return false
end

function GetCloudServerByLanguage(urlType)
  local serverMaps = ns_version.cloud_map or {}
  for i = 1, #serverMaps do
    if serverMaps[i].url and serverMaps[i].url ~= "" and serverMaps[i].apiUrl and serverMaps[i].apiUrl ~= "" then
      local languages = serverMaps[i].lang or {}
      for j = 1, #languages do
        if get_game_lang() == languages[j] then
          if urlType == "apiUrl" then
            return serverMaps[i].apiUrl
          else
            return serverMaps[i].url
          end
        end
      end
    end
  end
  if urlType == "apiUrl" then
    return ns_version.cloud_apiUrl
  else
    return ns_version.cloud_url
  end
end

local _IsFromSocialMapFlag = false

function SetFromSocialMapFlag(ret)
  _IsFromSocialMapFlag = ret
end

function GetFromSocialMapFlag()
  return _IsFromSocialMapFlag
end

CloudRoomEntranceCtrl = {
  enterCount = 0,
  curUin = nil,
  curAid = nil,
  mapInfo = nil,
  roomName = nil,
  playerNum = 0,
  maxplayers = 0,
  enterTime = nil,
  isEnter = false,
  isShowCircle = false,
  isDoCloudServerProcess = false,
  sID = "10001",
  cID = "CONTENT_PAGE_1",
  oID = "Map_card_start",
  ClearRoomInfo = function(self)
    print("CloudRoomEntranceCtrl ClearRoomInfo")
    self.curUin = nil
    self.curAid = nil
    self.mapInfo = nil
    self.roomName = nil
    self.playerNum = 0
    self.maxplayers = 0
    self.enterTime = nil
    self.isEnter = false
    self.isShowCircle = false
    self.isDoCloudServerProcess = false
    self.sID = "10001"
    self.cID = "CONTENT_PAGE_1"
    self.oID = "Map_card_start"
    self._k_ = nil
    self.auth = nil
    self.friend_interact = nil
    self.isCloudArchive = nil
  end,
  CloudServerReport = function(event)
    local tb = GetInst("blackboardMgr"):read(GameEnum.eBlackboardKey.eCachForGameJoinReport) or {}
    standReportEvent(tb.sceneid, tb.cardid, tb.compid, event, {
      cid = CloudRoomEntranceCtrl.curAid
    })
    if event == "cloud_request" or event == "cloud_receive" or event == "cloud_join" then
      ReportEventToAppsFlyer(CloudRoomEntranceCtrl.sID, CloudRoomEntranceCtrl.cID, CloudRoomEntranceCtrl.oID, event)
    end
  end,
  ReqCloudServerGetRoom = function(uin, aid, info, callbackFunc, callbackFunc2, isPvP)
    MiniLog("ReqCloudServerGetRoom traceback()", debug.traceback())
    local requestId = gen_gid()
    print("[ReqCloudServerGetRoom]\228\186\145\230\156\141-\232\175\183\230\177\130 uin=", uin, ",requestId=", requestId, ",aid=", aid, gDebugTraceback())
    local teamupSer = GetInst("TeamupService")
    if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
      ShowGameTips(GetS(26045))
      return
    end
    local _IsFromSocialHallFlag = false
    _IsFromSocialHallFlag = GetInst("SocialHallDataMgr") and GetInst("SocialHallDataMgr"):IsSocialMap(G_GetFromMapid())
    _IsFromSocialHallFlag = _IsFromSocialHallFlag and GetInst("MiniUIManager"):IsShown("CommonCompetitionAutoGen")
    SetFromSocialMapFlag(_IsFromSocialHallFlag)
    if GetFromSocialMapFlag() then
      print("logSocialHall \228\186\145\230\156\141-\232\175\183\230\177\130 requestId=", requestId, " \229\136\164\230\150\173\230\152\175\231\164\190\228\186\164\229\164\167\229\142\133\231\154\132\229\156\176\229\155\190\239\188\140\229\133\136\232\183\179\232\189\172\233\157\158\230\184\184\230\136\143\229\156\186\230\153\175")
      GoToMainMenu()
      ShowLoadingFrame()
    end
    if ClientCurGame and ClientCurGame:isInGame() and not _IsFromSocialHallFlag then
      ShowGameTips(GetS(1330), 3)
      print("ClientCurGame:isInGame() return")
      return
    end
    CloudRoomEntranceCtrl:ClearRoomInfo()
    if ns_version and ns_version.cloud_url then
      CloudRoomEntranceCtrl.curUin = uin
      CloudRoomEntranceCtrl.curAid = aid
      CloudRoomEntranceCtrl.mapInfo = info
      CloudRoomEntranceCtrl.isEnter = false
      CloudRoomEntranceCtrl.isShowCircle = true
      local reqAddPath = ""
      local postData = ""
      if useSwagger then
        reqAddPath = UrlPath:GetPath(UrlPathConf.CloudUrlGet)
        local params = {
          uin = uin,
          aid = aid,
          apiid = GetClientInfo():getApiId(),
          cltapiid = GetClientInfo():getApiId(),
          clversion = LuaInterface:getCltVersion(),
          country = get_game_country(),
          language = get_game_lang(),
          log_id = get_log_id(),
          session_id = get_session_id(),
          channel = GetClientInfo():getApiId(),
          appid = "1002"
        }
        postData = httpServer:GetParamStrEncode(params)
      else
        reqAddPath = "/v1/room/get"
        postData = "aid=" .. aid .. "&uin=" .. uin .. "&apiid=" .. GetClientInfo():getApiId() .. "&cltapiid=" .. GetClientInfo():getApiId() .. "&clversion=" .. LuaInterface:getCltVersion() .. "&country=" .. get_game_country() .. "&language=" .. get_game_lang() .. "&log_id=" .. get_log_id() .. "&session_id=" .. get_session_id()
      end
      local url = string.format("%s/%s?", GetCloudServerByCountryCode(), reqAddPath)
      
      local function callback(ret)
        GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
        local cFunc = CloudRoomEntranceCtrl.RespCloudServerGetRoom
        cFunc(ret, callbackFunc, callbackFunc2, isPvP)
        print("logSocialHall \228\186\145\230\156\141-\232\175\183\230\177\130 callback requestId=", requestId)
      end
      
      MiniLog("get cloud room url is", url)
      local gameSession_id = get_game_session_id()
      postData = postData .. http_getS2() .. "&version=" .. GetClientInfo():clientVersionToStr(GetCloudServerVersion()) .. "&scene=" .. currentScene
      print("Harkey postData: ", postData)
      print("[ReqCloudServerGetRoom]\228\186\145\230\156\141-\232\175\183\230\177\130 url=", url, "postData=", postData)
      CloudRoomEntranceCtrl.isDoCloudServerProcess = true
      if not getglobal("LoadingFrame"):IsShown() then
        print("[ReqCloudServerGetRoom]\228\186\145\230\156\141-\232\175\183\230\177\130-\229\188\128\229\144\175loading")
        GetInst("MiniUIGuideMgr"):AddGuideBlock(20)
        if IsUIFrameShown("CloudServerLobby") then
          print("[ReqCloudServerGetRoom]\228\186\145\230\156\141-\232\175\183\230\177\130-\233\154\144\232\151\143CloudServerLobby")
          getglobal("CloudServerLobby"):Hide()
        end
      end
      CloudRoomEntranceCtrl.CloudServerReport("cloud_request")
      local eventMgr = GetInst("eventMgr")
      eventMgr:dispatch(EnumGameEvent.MultiGame_OnEnterMap, aid)
      ns_http.func.rpc_do_http_post(url, callback, nil, postData, nil)
    elseif not ns_version then
      print("ns_version is nil")
    elseif not ns_version.cloud_url then
      print("ns_version.cloud_url is nil")
    end
  end,
  RepeatReqCloudRoom = function(callback, callback2, isPvP)
    CloudRoomEntranceCtrl.enterCount = CloudRoomEntranceCtrl.enterCount + 1
    if CloudRoomEntranceCtrl.enterCount < 3 then
      CloudRoomEntranceCtrl.ReqCloudServerGetRoom(CloudRoomEntranceCtrl.curUin, CloudRoomEntranceCtrl.curAid, CloudRoomEntranceCtrl.mapInfo, callback, nil, isPvP)
    elseif GetDownArchiveNum() >= DownArchiveMaxNum() then
      CloudRoomEntranceCtrl.enterCount = 0
      CloudRoomEntranceCtrl.isDoCloudServerProcess = false
      if callback2 then
        callback2(true)
      end
      if getglobal("LoadingFrame"):IsShown() then
        gb_HideLoadingFrame()
      end
      if ShowLobby then
        ShowLobby()
      end
      GetInst("UIManager"):Close("MapRoom")
      if CloudRoomEntranceCtrl.mapInfo.worldtype == 9 then
        ShowGameTips(GetS(28), 3)
      else
        ShowGameTips(GetS(7571), 3)
      end
    else
      if CloudRoomEntranceCtrl.mapInfo then
        CurArchiveMap = CloudRoomEntranceCtrl.mapInfo
        SetMiniWorksInfo("MiniWorksMapShare_CurrentMap", CloudRoomEntranceCtrl.mapInfo)
      end
      SetIsStartOnlineEnter(true)
      SetEnterFromArchiveInfoFrame(true)
      ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, CloudRoomEntranceCtrl.curAid, true)
      CloudRoomEntranceCtrl.enterCount = 0
      CloudRoomEntranceCtrl.isDoCloudServerProcess = false
      if callback2 then
        callback2(true)
      end
    end
  end,
  RespCloudServerGetRoom = function(result, callback, callback2, isPvP)
    DebugGuideLog("[RespCloudServerGetRoom]result= ", result)
    result = JSON:decode(result)
    CloudRoomEntranceCtrl.isShowCircle = false
    CloudRoomEntranceCtrl.CloudServerReport("cloud_receive")
    if type(result) == "table" and result and result.code and result.code == 0 then
      local ok, temp_czb_uuid = pcall(tonumber, result.czb_uuid)
      local cloudServerModInfo = {
        modurl = result.mod_url,
        roomMods = result.room_mods,
        roomUILibs = result.room_ui_libs,
        czb_uuid = temp_czb_uuid,
        fromowid = tonumber(result.aid),
        roomAudioConfig = result.room_audio_config,
        roomTranslate = result.room_translate
      }
      CloudRoomEntranceCtrl.maxplayers = result.room_cap
      CloudRoomEntranceCtrl.roomName = result.room_name
      CloudRoomEntranceCtrl.playerNum = result.player_num
      CloudRoomEntranceCtrl.gameLabel = result.label
      CloudRoomEntranceCtrl.worldType = result.worldtype
      RoomInteractiveData.cur_gameLabel = 0
      RoomInteractiveData.curMapwid = tonumber(result.aid) or 0
      RoomInteractiveData.curRoomName = result.room_name
      SetCloudRoomModInfo(cloudServerModInfo)
      AccountManager:addRentHostAddress(result.roomid, result.ip, result.port)
      newlobby_SaveMapHistory(CloudRoomEntranceCtrl.curAid)
      DeveloperFromOwid = CloudRoomEntranceCtrl.curAid
      if AccountManager:requestConnectRentWorld(1000, "", 0, tonumber(result.room_cap) or 6, 0, result.roomid) then
      end
      MiniLog("\232\191\155\229\133\165\228\186\145\230\156\141\230\136\191\233\151\180 \230\137\167\232\161\140\229\160\134\230\160\136", debug.traceback())
      DebugGuideLog("\232\191\155\229\133\165\228\186\145\230\156\141\230\136\191\233\151\180 \230\172\161\230\149\176=", CloudRoomEntranceCtrl.enterCount)
      if callback then
        callback(1, result)
      else
        DebugGuideLog("callback is nil", gDebugTraceback())
      end
    else
      DebugGuideLog("\233\135\141\232\191\155\228\186\145\230\156\141\230\136\191\233\151\180 \230\172\161\230\149\176=", CloudRoomEntranceCtrl.enterCount)
      GetInst("MiniUIGuideMgr"):CloseGuideRoom()
      if isPvP then
        local flag = GetInst("PvpCompetitionManager"):getEnterFlag()
        if flag and flag == 1 then
          standReportEvent(9813, "MAIN_PAGE", "Map_Inter", "cloud_join_failed", {
            cid = CloudRoomEntranceCtrl.curAid,
            act_id = GetInst("PvpCompetitionManager"):getActId() or "",
            standby1 = result and result.code or -1,
            standby2 = CloudRoomEntranceCtrl.enterCount + 1
          })
        else
          standReportEvent(9813, "MAIN_PAGE", "Map_Cover", "cloud_join_failed", {
            cid = CloudRoomEntranceCtrl.curAid,
            act_id = GetInst("PvpCompetitionManager"):getActId() or "",
            standby1 = result and result.code or -1,
            standby2 = CloudRoomEntranceCtrl.enterCount + 1
          })
        end
      end
      CloudRoomEntranceCtrl.isDoCloudServerProcess = false
      CloudRoomEntranceCtrl.CloudServerReport("cloud_null")
      CloudRoomEntranceCtrl.RepeatReqCloudRoom(callback, callback2, isPvP)
      if callback and CloudRoomEntranceCtrl.enterCount == 4 then
        callback(nil, result)
      end
    end
  end
}

function SearchSelectRoomOWByUin(uin, _owid, _map)
  SearchSelectRoomOwUin = uin
  if _owid then
    CurChooseOwData = {owid = _owid}
    t_SelectOwList = nil
    t_SelectOwList = {}
    m_RoomFrame_CurSelectedMap = _map
    table.insert(t_SelectOwList, {map = _map})
  end
  MultiplayerLobbyFrameRoom()
end

local isWebReqOpenRoomsFuncOpen = true

function WebReqOpenRooms(owid, uins)
  if not isWebReqOpenRoomsFuncOpen then
    if not GetClientInfo():isPC() then
      JsBridge:PopFunction()
    end
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    ShowGameTips(GetS(1330), 3)
    if not GetClientInfo():isPC() then
      JsBridge:PopFunction()
    end
    return
  end
  if not ((type(owid) ~= "string" or owid ~= "") and owid) or type(uins) == "string" and uins == "" or not uins then
    MultiplayerLobbyFrameRoom()
    return
  end
  WebReqOneMapInfo(owid, uins)
end

function WebReqOneMapInfo(owid, uins)
  Log("WebReqOneMapInfo " .. (owid or "nil"))
  local userdata = {uin = uins}
  ReqMapInfo({owid}, WebRespMapInfoByServer, userdata)
end

function WebRespMapInfoByServer(maps, userdata)
  if maps == nil or table.getn(maps) == 0 then
    GetClientInfo():setStartingRoom(false)
    if not GetClientInfo():isPC() then
      JsBridge:PopFunction()
    end
    return
  end
  local _map = maps[1]
  SearchSelectRoomsByUins(userdata.uin, _map.owid, _map)
end

function SearchSelectRoomsByUins(uins, _owid, _map)
  if _owid and uins then
    if _map then
      GetInst("UIManager"):Open("MapRoom", {mapInfo = _map})
    else
      ShowMapRoomByMapID(_owid)
    end
    if IsUIFrameShown("ActivityMainFrame") then
      ActivityMainCtrl:AntiActive()
    end
    if IsUIFrameShown("MailFrame") then
      getglobal("MailFrame"):Hide()
    end
  end
end

function RoomFrameBtn_OnClick()
  Log("RoomFrameBtn_OnClick:")
  local roomDesc
  local roomCache = AllRoomManager.RoomsCache[this:GetClientUserData(0)]
  if roomCache and next(roomCache) ~= nil then
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    if MiniStandInData and roomDesc ~= nil then
      local cid = "0"
      if roomDesc.fromwid then
        cid = tostring(roomDesc.fromwid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      elseif roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid then
        cid = tostring(roomDesc.wid)
      end
      local roomType = "1"
      local uniqueCode
      if roomDesc.isServer then
        roomType = "1"
      elseif roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        roomType = "4"
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          uniqueCode = t_extra.uniqueCode
          if t_extra.platform then
            if t_extra.platform == 1 then
              roomType = "3"
            else
              roomType = "2"
            end
          end
        end
      end
      local roomName = ""
      if roomDesc.owneruin then
        roomName = uniqueCode or getShortUin(roomDesc.owneruin)
      elseif roomDesc._k_ then
        roomName = roomDesc._k_
      end
      local tempTb = {
        cid = cid,
        standby1 = "1" .. roomType,
        standby2 = roomName
      }
      if this:GetClientUserData(0) then
        tempTb.slot = tostring(this:GetClientUserData(0))
      else
        tempTb.slot = "1"
      end
      if mIsOpenMapFrame then
        standReportEvent("10", "MINI_MUTIPLAYERLOBBY_SPECCON_1", "SmallMapCard", "click", tempTb)
      else
        local cardIndex = 0
        if mIsOpenMapFrame then
          cardIndex = 8
        elseif GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
          cardIndex = 16
        end
        local gamelabel = GetFilterType()
        if gamelabel and 0 < gamelabel and gamelabel < 9 then
          standReportEvent("10", reportCardName[cardIndex + gamelabel], "SmallMapCard", "click", tempTb)
        else
          standReportEvent("10", reportCardName[cardIndex + 1], "SmallMapCard", "click", tempTb)
        end
      end
    end
  end
  AllRoomManager:ShowRoomDetail(this:GetClientUserData(0), mIsOpenMapFrame, mRoomFrameVar.CurLeftBtnIndex)
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      scene = "multiplaylobby",
      event = "mapdetail"
    })
    getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
  end
end

function RoomFrameInfoCloseBtn_OnClick()
  local id = this:GetClientID()
  if id and id == 1 then
    standReportEvent("11", "MINI_MLMAP_INTRO_1", "Close", "click")
  else
    standReportEvent("11", "MINI_MLMAP_INTRO_1", "MarginClick", "click")
  end
  getglobal("RoomFrameInfo"):Hide()
end

function RoomFrameInfoIntroduceReportBtn_OnClick()
  local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
  ReportNormalRoom(roomDesc)
end

function ReportNormalRoom(roomDesc)
  local cid = 0
  if roomDesc then
    if roomDesc.fromowid and 0 < roomDesc.fromowid then
      cid = tostring(roomDesc.fromowid)
    elseif roomDesc.owid and 0 < roomDesc.owid then
      cid = tostring(roomDesc.owid)
    elseif roomDesc.wid and 0 < roomDesc.wid then
      cid = tostring(roomDesc.wid)
    elseif roomDesc.map_type then
      cid = roomDesc.map_type
    end
  end
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapReport", "click", {
    cid = tostring(cid)
  })
  if not roomDesc then
    return
  end
  if not roomDesc.isServer then
    local title1 = GetS(10517)
    local title2 = "#c1ec832" .. GetS(10569)
    local title = title1 .. title2
    InformControl:AddInformInfo(106, roomDesc.owneruin, nil, roomDesc.map_type, title):Enqueue()
  end
  InformControl:NewInformInfoBuilder():SetTid(101):SetOpUin(roomDesc.map_type % 4294967296):SetWid(roomDesc.map_type):Enqueue()
end

function RoomFrameInfo_ReportShowEvent()
  local cid = 0
  if CurChooseRoomIdx ~= 0 then
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        cid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      end
    end
  end
  local ReportGroup = {
    RoomFrameInfo = {oID = "-"},
    RoomFrameInfoCloseBtn = {oID = "Close", cid = false},
    CollocBtn = {oID = "MapCollect"},
    GotoMapBtn = {oID = "Maplookup"},
    StartGameBtn = {oID = "JoinButton"}
  }
  local uiname = ""
  local parent = "RoomFrameInfoIntroduce"
  local getglobal = getglobal
  for key, value in pairs(ReportGroup) do
    uiname = (value.oID == "-" or value.oID == "Close") and key or parent .. key
    if getglobal(uiname):IsShown() then
      if value.cid ~= nil and not value.cid then
        standReportEvent("11", "MINI_MLMAP_INTRO_1", value.oID, "view")
      else
        standReportEvent("11", "MINI_MLMAP_INTRO_1", value.oID, "view", {
          cid = tostring(cid)
        })
      end
    end
  end
end

function RoomFrameInfo_OnShow()
  RoomFrameInfo_ReportShowEvent()
  UpdateRoomFrameInfo()
  this:AddLevelRecursive()
end

function RoomFrameInfo_OnHide()
end

local openRoomShowPingNum = 0

function RoomFrameSetOpenRoomShowPingNum(num)
  openRoomShowPingNum = 0
end

function local_SetCurZBInfo(cid)
  local external_state, external_t_scheme, external_map = GetInst("ExternalRecommendMgr"):GetJumpRoomFrameInfo()
  if external_state and external_t_scheme and tostring(external_t_scheme.zb_wid) == tostring(cid) then
    GetInst("ExternalRecommendMgr"):SetCurZBInfo(external_map.owid, external_t_scheme, external_map.share_version)
  end
end

function RoomFrameInfoStartGameBtn_OnClick(fromQuick)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  SetEnterMainMenuBy("multiplayer")
  EnterMainMenuInfo.RoomCurLabel = mRoomFrameVar.CurLeftBtnIndex
  local stanby1_1, stanby1_2 = "", ""
  local cid = 0
  if CurChooseRoomIdx ~= 0 then
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc == nil then
      return
    end
    local roomCache
    multiGameManager:SetRoomHasPlayed(roomDesc)
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        cid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      end
      if roomDesc.connect_mode then
        stanby1_1 = roomDesc.connect_mode + 1
      end
      if roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        stanby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            stanby1_2 = 3
          else
            stanby1_2 = 2
          end
        end
      end
      if AllRoomManager.filterEnterNormalRoom and not AllRoomManager:filterEnterNormalRoom(roomDesc) then
        return
      end
    end
    if roomDesc.lastPing then
      local pingms = roomDesc.lastPing
      if pingms then
        Log("RoomFrameInfoStartGameBtn_OnClick:" .. tostring(pingms) .. ",openRoomShowPingNum:" .. tostring(openRoomShowPingNum))
      else
        Log("RoomFrameInfoStartGameBtn_OnClick:nil,openRoomShowPingNum:" .. tostring(openRoomShowPingNum))
      end
      if fromQuick then
        local miniUIManager = GetInst("MiniUIManager")
        local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
        if multiGameCtrl then
          multiGameCtrl:StandRoomCardJoinStep(roomDesc, "request")
          multiGameCtrl:SetRoomEnterRoom_active()
        end
      end
      if not fromQuick then
        if 400 <= pingms or pingms <= 0 and openRoomShowPingNum < 2 then
          MessageBox(5, GetS(25839), function(str)
            if str == "left" then
              local_SetCurZBInfo(cid)
              AllRoomManager:EnterRoom(nil, false)
              ShowGameTips(GetS(25840))
            else
              openRoomShowPingNum = openRoomShowPingNum + 1
            end
          end)
        else
          local_SetCurZBInfo(cid)
          AllRoomManager:EnterRoom(nil, false)
        end
      else
        local_SetCurZBInfo(cid)
        AllRoomManager:EnterRoom(nil, false)
      end
      if fromQuick then
        local miniUIManager = GetInst("MiniUIManager")
        local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
        if multiGameCtrl then
          multiGameCtrl:StandRoomCardJoinStep(roomDesc, "success")
        end
      end
    end
  end
  setReportParamsCache("11", "MINI_MLMAP_INTRO_1", "JoinButton", g_stat_game_src.multi_room_roomdetail_join)
  EnterMapReport = {
    sceneid = "11",
    cardid = "MINI_MLMAP_INTRO_1",
    compid = "JoinButton",
    slot = CurChooseRoomIdx,
    cid = tostring(cid),
    standby1 = tostring(stanby1_1) .. stanby1_2
  }
  InsertStandReportGameJoinParamArg({
    sceneid = "11",
    cardid = "MINI_MLMAP_INTRO_1",
    compid = "JoinButton",
    standby1 = EnterMapReport.standby1,
    slot = CurChooseRoomIdx
  })
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "JoinButton", "click", {
    cid = tostring(cid)
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("11", "MINI_MLMAP_INTRO_1", "JoinButton")
  GetInst("ReportGameDataManager"):SetCId(cid)
  GetInst("ReportGameDataManager"):SetJoinSlot(CurChooseRoomIdx)
end

function RoomFrameInfoIntroduceCollocBtn_OnClick()
  Log("RoomFrameInfoIntroduceCollocBtn_OnClick:")
  if CurChooseRoomIdx ~= 0 then
    RoomBtnCollect_OnClick(CurChooseRoomIdx)
    RoomFrameInfo_CollocBtnState(CurChooseRoomIdx)
  end
end

function RoomFrameInfo_CollocBtnState(id)
  Log("RoomFrameInfo_CollocBtnState:")
  if 0 < id then
    Log("id = " .. id)
    local roomDesc = AccountManager:getIthRoom(id - 1)
    local AccountData = AccountManager:getAccountData()
    local btnUI = "RoomFrameInfoIntroduceCollocBtn"
    local btnName = getglobal(btnUI .. "Name")
    local icon = getglobal(btnUI .. "Icon")
    if AccountData ~= nil and roomDesc then
      if AccountData:isCollectUin(roomDesc.owneruin) then
        icon:SetTexUV("icon_like_h")
      else
        icon:SetTexUV("icon_like_n")
      end
    end
  end
end

function UpdateRoomFrameInfo()
  local getglobal = getglobal
  if CurChooseRoomIdx ~= 0 then
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc == nil then
      return
    end
    local uin = getglobal("RoomFrameInfoIntroduceUin")
    local icon = getglobal("RoomFrameInfoIntroduceIcon")
    local roleName = getglobal("RoomFrameInfoIntroduceRoleName")
    local roleIcon = getglobal("RoomFrameInfoIntroduceIcon")
    local roleIconFrame = getglobal("RoomFrameInfoIntroduceIconFrame")
    local tagIcon = getglobal("RoomFrameInfoIntroduceTagIcon")
    local tag = getglobal("RoomFrameInfoIntroduceTag")
    local desc = getglobal("RoomFrameInfoIntroduceDesc")
    local pic = getglobal("RoomFrameInfoIntroducePic")
    local uiVipIcon1 = getglobal("RoomFrameInfoIntroduceVipIcon1")
    local uiVipIcon2 = getglobal("RoomFrameInfoIntroduceVipIcon2")
    local quanxian = getglobal("RoomFrameInfoIntroducequanxian")
    local reportBtn = getglobal("RoomFrameInfoIntroduceReportBtn")
    local enterBtn = getglobal("RoomFrameInfoIntroduceStartGameBtn")
    uin:SetText(getShortUin(roomDesc.owneruin))
    roleName:SetText(roomDesc.ownername)
    if g_roomFrameNormalRoomState then
      if NormalRoomFilterRuleFunc(roomDesc) < 6 then
        enterBtn:SetGray(true)
      else
        enterBtn:SetGray(false)
      end
    end
    Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
    HeadCtrl:SetPlayerHeadByUin(roleIcon:GetName(), roomDesc.owneruin, roomDesc.ownericon, nil, roomDesc.hasAvatar)
    HeadFrameCtrl:SetPlayerheadFrameName(roleIconFrame:GetName(), roomDesc.ownericonframe)
    local descStr = roomDesc.desc
    if descStr == "" then
      descStr = GetS(50653)
    end
    local filteredDesc = DefMgr:filterString(descStr)
    desc:SetText(filteredDesc, 224, 220, 202)
    pic:SetTexture(mapservice.thumbnailDefaultTexture)
    if roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
      local url_list = {
        roomDesc.thumbnail_url
      }
      local cache_file_path = RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
      DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5)
    end
    local t_extra = JSON:decode(roomDesc.extraData)
    quanxian:Show()
    getglobal("RoomFrameInfoIntroducequanxiantitle"):Show()
    if t_extra and t_extra.limit ~= nil then
      quanxian:Show()
      getglobal("RoomFrameInfoIntroducequanxian"):Show()
      if t_extra.limit == 6 then
        quanxian:SetText(GetS(413))
      elseif t_extra.limit == 7 then
        quanxian:SetText(GetS(414))
      else
        quanxian:SetText(GetS(413))
      end
    end
    local vipinfo
    if t_extra and t_extra.vipType ~= nil then
      vipinfo = {
        vipType = t_extra.vipType,
        vipLevel = t_extra.vipLevel,
        vipExp = t_extra.vipExp
      }
    end
    local vipDispInfo = UpdateVipIcons(vipinfo, uiVipIcon1, uiVipIcon2)
    getglobal("RoomFrameInfoIntroduceRoleName"):SetPoint("left", "RoomFrameInfoIntroduceNameTitle", "left", 78 + vipDispInfo.nextUiOffsetX, 0)
    RoomFrameInfo_CollocBtnState(CurChooseRoomIdx)
    if roomDesc.isServer then
      reportBtn:Hide()
    else
      reportBtn:Show()
      local cid = 0
      if roomDesc then
        if roomDesc.fromowid and 0 < roomDesc.fromowid then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
      end
      standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapReport", "view", {cid = cid})
    end
  end
end

function NormalRoomFilterRuleFunc(roomDesc)
  local state = 6
  if not g_roomFrameNormalRoomState then
    return state
  end
  if roomDesc then
    if roomDesc.nplayers and roomDesc.maxplayers and roomDesc.nplayers >= roomDesc.maxplayers then
      state = 10
    else
      state = 7
    end
    if roomDesc.game_stage and roomDesc.game_stage == 3 or roomDesc.game_stage == 8 then
      if roomDesc.game_stage == 3 and roomDesc.locked and roomDesc.locked ~= 1 then
        if state == 10 then
          state = 2
        else
          state = 8
        end
      else
        state = 3
      end
    elseif state == 10 then
      state = 2
    else
      state = 9
    end
    if roomDesc.roomDesc and roomDesc.roomDesc.forbid_join and roomDesc.roomDesc.forbid_join == 1 then
      state = 3
    end
  end
  return state
end

function IsNeedInsertRoomShowList(roomDesc, typee)
  local result = true
  if roomDesc and roomDesc.owneruin then
    local foreachList = typee == 1 and RoomRoomBoxNormalRoomUpdateTaskData or RoomRoomBoxMapRoomUpdateTaskData
    for k, item in pairs(foreachList) do
      local RoomDesc = AccountManager:getIthRoom(item.index - 1)
      if item.time and item.time < 5 and RoomDesc and RoomDesc.owneruin == roomDesc.owneruin then
        result = false
        break
      end
    end
  end
  return result
end

function RoomFrameInfoIntroduceGotoMapBtn_OnClick()
  Log("RoomFrameInfoIntroduceGotoMapBtn_OnClick:")
  getglobal("RoomFrameInfo"):Hide()
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "RFIIGMB")
  local cid = 0
  if CurChooseRoomIdx ~= 0 then
    Log("CurChooseRoomIdx = " .. CurChooseRoomIdx)
    local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
    if roomDesc then
      if roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc.wid and 0 < roomDesc.wid then
        cid = tostring(roomDesc.wid)
      elseif roomDesc.map_type then
        cid = roomDesc.map_type
      end
      Log("111:")
      local map_type = roomDesc.map_type
      if map_type then
        Log("map_type = " .. map_type)
        ShowMiniWorksMapDetailByMapID(map_type)
      end
    end
  end
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "Maplookup", "click", {
    cid = tostring(cid)
  })
end

function RoomFrameRoomLeftScanBtn_OnClick()
  if not SdkManager:ShowCameraQRScanner() then
    ShowGameTips(GetS(4751), 3)
  end
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "Scan_1", "click")
end

function NewRoomBtn_OnClick()
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "MyContent", "click")
  local param = {}
  if HasUIFrame("CloudServerLobby") then
    GetInst("UIManager"):Close("CloudServerLobby")
  end
  GetInst("UIManager"):Open("CloudServerLobby", param)
  SetRoomFrameLevel(getglobal("CloudServerLobby"):GetFrameLevel() - 1)
  statistics_9500_handler.upData()
  mComeBackInlineState = 2
end

function NewSearchBtn_OnClick()
  local cardIndex = 0
  if mIsOpenMapFrame then
    cardIndex = 8
  elseif GetPlayerRoomClickedState and GetPlayerRoomClickedState() then
    cardIndex = 16
  end
  local gamelabel = GetFilterType()
  if gamelabel and 0 < gamelabel and gamelabel < 9 then
    standReportEvent("10", reportCardName[cardIndex + gamelabel], "SearchBox", "click")
  else
    standReportEvent("10", reportCardName[cardIndex + 1], "SearchBox", "click")
  end
  GetInst("NSearchPlatformService"):ShowSearchPlatform(NSearchPlatformEntrance.MultiPlayer)
  return
end

function CloudServerPassWordFramePasswordEditOnEnterPressed()
  if HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() then
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):CloudServerPasswordEdit_OnEnterPressed()
  elseif IsRoomFrameShown() then
  end
end

function CloudServerPassWordFrameEnterBtn_OnClick()
  if HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() then
    GetInst("UIManager"):GetCtrl("CloudServerLobby"):CloudServerPassWordFrameEnterBtn_OnClick()
  elseif IsRoomFrameShown() then
    local passwordframe = getglobal("CloudServerPassWordFrame")
    local key = passwordframe:GetClientString()
    local password = getglobal("CloudServerPassWordFramePasswordEdit"):GetText()
    local roomDesc = AllRoomManager:GetCSRoomDescByKey(key)
    print("CloudServerPassWordFrameEnterBtn_OnClick", roomDesc, password)
    ReqRoomCloudServerEnterRoom(roomDesc, password)
    passwordframe:Hide()
  end
end

function SetThumbnailBeginIndex(value)
  t_RoomDownThumbnail.beginIndex = value
end

function AddThumbnaillist(value)
  table.insert(t_RoomDownThumbnail.list, value)
end

function ClearRoomDownThumbnailInfo()
  t_RoomDownThumbnail = {
    beginIndex = 0,
    list = {}
  }
end

function ClearThumbnaillist()
  t_RoomDownThumbnail.list = {}
end

function HandleEventRoomFrame_UpdateRoom()
  if GetMiniWorksOneKeyEnterRoomState() == 1 then
    if SafeSetAndGetABTestMapRoom() and mMapTypeRoomEnterOwid then
      RoomshowCircleFlag()
      AllRoomManager:ClearAllRooms()
      AllRoomManager:UpdateNormalRooms()
      AllRoomManager:ReqCSRoomlistByOwIdNew(mMapTypeRoomEnterOwid)
    else
      RoomFrame_OnekeyFastEnterRoom()
    end
    return
  else
    SetMiniWorksOneKeyEnterRoomState(0)
  end
  local RoomFrame = getglobal("RoomFrame")
  local ComebackFrame = getglobal("ComeBackFrame")
  if RoomFrame:IsShown() or ComebackFrame and ComebackFrame:IsShown() then
    Log("RoomFrame_OnEvent: GIE_UPDATE_ROOM")
    RoomCloseCircleFlag(1)
    if CurRoomListType == "Collect" then
      local ge = GameEventQue:getCurEvent()
      if ge.body.room.result == 1 then
        CurGetRoomNum = 0
      elseif ge.body.room.result == 2 then
        Log("RoomFrame_OnEvent: Room_owners you follow are all on vacation now...")
        SetCurRoomListType("RoomLobby")
        ShowGameTips(GetS(151), 3)
        RoomFrame_LeftBtnState(mRoomFrameVar.LastBtnIndex)
      end
    elseif CurRoomListType == "Search" then
      local ge = GameEventQue:getCurEvent()
      Log("Search_Room: result = " .. ge.body.room.result)
      bSearchRoomEmpty = false
      if ge.body.room.failreason and ge.body.room.failreason == 24 then
        CurRoomListType = "RoomLobby"
        ShowGameTips(GetS(10568), 3)
        if if_can_search_rent_server() then
          local text = getglobal(mRoomFrame_SearchEditUI):GetText()
          AllRoomManager:ClearAllRooms()
          AllRoomManager:RequestCSRoomListByText(text)
        end
        return
      elseif ge.body.room.result == 1 then
        CurGetRoomNum = 0
        RoomFrame_LeftBtnState(0)
        getRoomFrameVar().CurLeftBtnIndex = 0
      elseif ge.body.room.result == 2 then
        CurRoomListType = "RoomLobby"
        bSearchRoomEmpty = true
        if if_can_search_rent_server() then
          local text = getglobal(mRoomFrame_SearchEditUI):GetText()
          AllRoomManager:ClearAllRooms()
          AllRoomManager:RequestCSRoomListByText(text)
        else
          ShowGameTips(GetS(152), 3)
        end
        return
      end
    else
      local ge = GameEventQue:getCurEvent()
      if ge.body.room.result == 2 then
        local reason = ge.body.room.failreason
        if reason == -3 then
          ShowGameTips(GetS(282), 3)
        else
          ShowGameTips(GetS(146) .. "(" .. reason .. ")", 3)
        end
        if GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame") and GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):GetIsTransition() then
          MainMenuStage_Enter()
          GetInst("MiniUIManager"):GetCtrl("MapTransitionInGame"):SetIsTransition(false)
        end
      end
    end
    AllRoomManager:ClearAllRooms()
    AllRoomManager:UpdateNormalRooms()
    if mIsOpenMapFrame then
    else
      AllRoomManager:ReqCSRoomList(AccountManager:getCurGameType(), getglobal(mRoomRoomBoxUI), ShowNoRoomFrame)
      local miniUIManager = GetInst("MiniUIManager")
      local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
      if multiGameCtrl then
        multiGameCtrl:StandRecentRoomReqSuccess()
        multiGameCtrl:StandRoomReqSuccess()
      end
    end
  end
end

function SomeRoomResultErrorTips(result, detailreason)
  local strTip
  if result == 2 or result == 5 then
    strTip = GetS(146)
  elseif result == 10 then
    strTip = GetS(566)
  elseif result == 12 then
    strTip = GetS(568)
  elseif result == 13 then
    if detailreason == -3 then
      strTip = GetS(282)
    else
      strTip = GetS(4034, detailreason)
    end
  elseif result == 14 then
    strTip = GetS(8033)
  elseif result == 15 then
    strTip = GetS(573)
  elseif result == 16 then
    strTip = GetS(573)
  elseif result == 17 then
    strTip = GetS(3630)
  elseif result == 18 then
    strTip = GetS(10549)
  end
  return strTip
end

function HandleEventRoomFrame_RsconnectResult(_arg1, _ge)
  Report_OnReConnect()
  if _ge and _ge.genid and _ge.genid ~= "" then
    local request_id = tostring(_ge.genid)
    TechRecordUtils.RecordResp(nil, ETechRecordType.Unknow_Request, ETechRecordCode.OK, nil, nil, {request_id = request_id})
    if is_open_optimize and request_id == lobby_request_id then
      return
    end
  end
  EnterWorld_ExtraSet("")
  local RoomFrame = getglobal("RoomFrame")
  local ComeBackFrame = getglobal("ComeBackFrame")
  Log("room.lua:GIE_RSCONNECT_RESULT " .. t_autojump_service.play_together.anchorUin .. GameEventQue:getCurEvent().body.roomseverdata.result)
  if t_autojump_service.play_together.anchorUin > 0 then
    return
  end
  if IsArchiveMapCollaborationMode() or RoomFrame:IsShown() or HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() or ComeBackFrame and ComeBackFrame:IsShown() or getglobal("MapRoom") and getglobal("MapRoom"):IsShown() or EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG or EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CONNECT_WORLD or EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CHECK_FOR_ROOM_CLIENT or GetMiniWorksOneKeyEnterRoomState() == 2 or getglobal("MiniLobbyFrame") and getglobal("MiniLobbyFrame"):IsShown() or getglobal("MiniContent") and getglobal("MiniContent"):IsShown() then
    if mIsLanRoom and getglobal("LoadLoopFrame"):IsShown() then
      Log("RoomFrame_OnEvent GIE_RSCONNECT_RESULT")
      RoomCloseCircleFlag()
    end
    local isMiniworksOneKeyEnterRoom = false
    if GetMiniWorksOneKeyEnterRoomState() == 2 then
      SetMiniWorksOneKeyEnterRoomState(0)
      isMiniworksOneKeyEnterRoom = true
    end
    local ge = GameEventQue:getCurEvent()
    local result = ge.body.roomseverdata.result
    local detailreason = ge.body.roomseverdata.detailreason
    if result == 10 or result == 12 or result == 13 and detailreason ~= -3 or result == 14 or result == 17 or result == 18 then
      if CurRoomListType == "Search" then
        SetCurRoomListType("RoomLobby")
        RoomFrame_LeftBtnState(1)
      end
      UpdateMapOrRoomPage()
    end
    local roomDesc
    local roomCache = AllRoomManager.RoomsCache[AllRoomManager.CurrentChooseRoomIdx]
    if roomCache and next(roomCache) ~= nil then
      if roomCache.type == AllRoomManager.RoomType.Normal then
        roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
      end
      if mComeBackInlineState ~= 0 and 9 <= result then
        StatisticComeBackFastIn(roomCache.type, roomDesc, result)
      end
    end
    if result ~= 3 and EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG then
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      HomeLandTestLog("hfg test -- \229\174\182\229\155\173\232\142\183\229\143\150\230\136\191\233\151\180\230\156\141\228\191\161\230\129\175\229\135\186\233\148\153")
    end
    if result ~= 9 and EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CONNECT_WORLD then
      if 11 == result then
        ShowGameTips(GetS(567), 3)
        HomeLandTestLog("hfb test -- \232\129\148\230\156\186\233\156\128\232\166\129\229\175\134\231\160\129")
        EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_DESC
        getglobal("LinkRoomPassWordFrame"):Show()
        HideHomeLandLoading()
        return
      else
        local strTip = SomeRoomResultErrorTips(result, detailreason)
        if strTip then
          ShowGameTips(strTip, 3)
        else
          ShowGameTips("@error at connect garden result:" .. result .. ", detailreason:" .. detailreason, 3)
        end
      end
      HomeLandTestLog("hfg test -- \229\174\182\229\155\173\232\129\148\228\184\187\230\156\186\229\164\177\232\180\165, \229\176\157\232\175\149\229\141\149\230\156\186\230\159\165\231\156\139")
      threadpool:delay(0.5, function()
        RequestEnterOthersHomeLandSingleMode(EnterHomeLandInfo.uin)
      end)
      return
    end
    if result ~= 3 and EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CHECK_FOR_ROOM_CLIENT then
      EnterHomeLandInfo = {}
      HideHomeLandLoading(true)
      HomeLandTestLog("hfg test -- \229\174\182\229\155\173\232\142\183\229\143\150\230\136\191\233\151\180\230\156\141\228\191\161\230\129\175\229\135\186\233\148\153")
    end
    if result == 3 then
      if EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.GET_ROOM_SERVER_CONFIG then
        EnterHomeLandInfo.step = HomeLandInterativeStep.CREATE_ROOM
        if IsInHomeLandMap() then
          ExitHomeLandAndTurnToNextOperate()
        else
          HomeLandCreateRoom()
        end
      elseif EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CHECK_FOR_ROOM_CLIENT then
        EnterHomeLandInfo.step = HomeLandInterativeStep.GET_ROOM_DESC
        AccountManager:requestManorRoomInfoByUin(EnterHomeLandInfo.uin)
      end
      Log("lldo: result = 3")
      RoomCloseCircleFlag()
    elseif result == 2 or result == 5 then
      ShowGameTips(GetS(146), 3)
      GetInst("RoomMatchingManager"):RoomEnterFailed(nil, true, true, result)
    else
      local isAutoMatchingRoomHookTip = false
      local needShowLoadLoop = false
      local roomKey
      if 9 <= result and AccountManager.getCurConnectWorldHostUin then
        roomKey = AccountManager:getCurConnectWorldHostUin()
        if not roomKey and roomKey <= 0 then
          roomKey = nil
        end
      end
      if isMiniworksOneKeyEnterRoom and 9 < result and result <= 18 then
        isAutoMatchingRoomHookTip, needShowLoadLoop = GetInst("RoomMatchingManager"):RoomEnterFailed(roomKey, nil, nil, result)
      elseif not isMiniworksOneKeyEnterRoom and 9 < result and result <= 18 then
        local roomDesc
        if roomKey then
          roomDesc = AllRoomManager:FindReqConnectRoom(roomKey)
        else
          roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
        end
        reportGameJoinCallFailed1(result, roomDesc)
      end
      local ShowGameTips = _G.ShowGameTips
      if isAutoMatchingRoomHookTip then
        function ShowGameTips()
        end
      end
      print("GIE_RSCONNECT_RESULT-from Room result=", result)
      if result == 9 then
        Log("lldo: result = 9")
        if EnterHomeLandInfo and HomeLandInterativeStep and EnterHomeLandInfo.step == HomeLandInterativeStep.CONNECT_WORLD then
          if IsInHomeLandMap() then
            ExitHomeLandAndTurnToNextOperate()
          else
            HomeLandJoinWorld()
          end
          return
        end
        if not AccountManager:requestJoinWorld() then
          ShowGameTips(GetS(146), 3)
          GetInst("RoomMatchingManager"):RoomEnterFailed(nil, true, true, result)
          return
        end
        EnterGameFromShopSkinDisplay()
        getglobal("MiniWorksFrame"):Hide()
        if HasUIFrame("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() then
          GetInst("UIManager"):Close("ArchiveInfoFrameEx")
        end
        if IsUIFrameShown("CreatorFestival") then
          GetInst("UIManager"):Close("CreatorFestival")
        end
        local roomDesc
        if roomKey then
          roomDesc = AllRoomManager:FindReqConnectRoom(roomKey)
        else
          roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
        end
        RoomFrame:Hide()
        GetInst("UIManager"):Close("CloudServerLobby")
        ShowLoadingFrame()
        if EnterRoomType == GTSurviveGame then
          StatisticsTools:gameEvent("EnterSurviveWNum")
        elseif EnterRoomType == GTCreativeGame then
          StatisticsTools:gameEvent("EnterCreateWNum")
        elseif EnterRoomType == GTGameMakerGame then
          StatisticsTools:gameEvent("EnterGameMakerWNum")
        end
        StatisticsTools:gameEvent("EnterRoomNum")
        reportGameJoinCall(1, roomDesc)
        ReportGameJoinLoadCall(2, roomDesc)
        local tb = {}
        if roomDesc and roomDesc.map_type then
          tb.cid = tostring(roomDesc.map_type)
        end
        newlobby_SaveMapHistory(tb.cid)
        if roomDesc then
          local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.gamelabel, roomDesc.worldtype)
          local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
          StatisticsTools:joinRoom(mIsLanRoom, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
          if Room_Data.cur_password ~= "" then
            Room_Data.password_record[roomDesc.owneruin] = Room_Data.cur_password
            Room_Data.cur_password = ""
          end
          RoomInteractiveData.curMapwid = tonumber(roomDesc.map_type) or 0
          RoomInteractiveData.connect_mode = roomDesc.connect_mode
          RoomInteractiveData.curRoomName = roomDesc.roomname
          RoomInteractiveData.curRoomPW = Room_Data.password_record[roomDesc.owneruin] or ""
          RoomInteractiveData.cur_gameLabel = gamelabel
        end
        local networkState = GetNetworkState()
        local delay = AccountManager and AccountManager.get_network_delay and AccountManager:get_network_delay() or 250
        statisticsGameEvent(633, "%d", networkState)
        statisticsGameEvent(634, "%d", delay / 1000)
      elseif result == 10 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(566), 3)
        if IsUIFrameShown("LoadingFrame") then
          StarOnlineCreateRoom()
        end
      elseif result == 11 then
        RoomCloseCircleFlag()
        local roomDesc = AccountManager:getIthRoom(CurChooseRoomIdx - 1)
        if not roomDesc or not Room_Data.password_record[roomDesc.owneruin] then
          ShowGameTips(GetS(567), 3)
        end
        if not isAutoMatchingRoomHookTip then
          getglobal("LinkRoomPassWordFrame"):Show()
        end
      elseif result == 12 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(568), 3)
        if IsUIFrameShown("LoadingFrame") then
          StarOnlineCreateRoom()
        end
      elseif result == 13 then
        RoomCloseCircleFlag()
        if detailreason == -3 then
          ShowGameTips(GetS(282), 3)
        elseif RoomErr_NetReqExecuteFail == detailreason then
          ShowGameTips(GetS(1101), 3)
        else
          ShowGameTips(GetS(4034, detailreason), 3)
          RoomFrame_LeftBtnState(1)
          UpdateMapOrRoomPage()
          if IsUIFrameShown("LoadingFrame") or GetIsStartOnlineEnter() then
            StarOnlineCreateRoom()
          end
        end
      elseif result == 14 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(8033), 3)
        if IsUIFrameShown("LoadingFrame") or GetIsStartOnlineEnter() then
          StarOnlineCreateRoom()
        end
      elseif result == 15 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(573), 3)
      elseif result == 16 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(573), 3)
      elseif result == 17 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(3630), 3)
      elseif result == 18 then
        RoomCloseCircleFlag()
        ShowGameTips(GetS(10549), 3)
      else
        local strTip = "@error room result:" .. result .. ", detailreason:" .. detailreason
        Log(strTip)
      end
    end
    if needShowLoadLoop and result ~= 9 then
      ShowLoadLoopFrame(true, "RoomMatchingManager:needShowLoadLoop")
    end
    if result == 9 then
      statisticsGameEvent(631)
      if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
        GetInst("ComeBackSysConfig"):RequestEvent(4)
      end
      local ComebackFrame = getglobal("ComeBackFrame")
      if ComebackFrame and ComebackFrame:IsShown() then
        local cid = "0"
        if roomDesc then
          if roomDesc.owid and 0 < roomDesc.owid then
            cid = tostring(roomDesc.owid)
          elseif roomDesc.map_type then
            cid = roomDesc.map_type
          end
        end
        GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomSuccess(result, cid)
      end
      local MapRoomFrame = getglobal("MapRoom")
      if MapRoomFrame and MapRoomFrame:IsShown() then
        local cid = "0"
        if roomDesc then
          cid = roomDesc.map_type
        end
        GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomSuccess(result, cid)
      end
    elseif 9 < result then
      statisticsGameEvent(632, "%d", result)
      if getglobal("RapidlyOnlineLoadingMask") then
        getglobal("RapidlyOnlineLoadingMask"):Hide()
      end
      local ComebackFrame = getglobal("ComeBackFrame")
      if ComebackFrame and ComebackFrame:IsShown() then
        local cid = "0"
        if roomDesc then
          if roomDesc.owid and 0 < roomDesc.owid then
            cid = tostring(roomDesc.owid)
          elseif roomDesc.map_type then
            cid = roomDesc.map_type
          end
        end
        GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomFail(result, cid)
      end
      local MapRoomFrame = getglobal("MapRoom")
      if MapRoomFrame and MapRoomFrame:IsShown() then
        local cid = "0"
        if roomDesc then
          cid = roomDesc.map_type
        end
        GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomFail(result, cid)
      end
    end
    if result ~= 9 and getglobal("RapidlyOnlineLoadingMask") then
      getglobal("RapidlyOnlineLoadingMask"):Hide()
    end
  else
    local ge = GameEventQue:getCurEvent()
    if ge.body.roomseverdata.result == 23 then
      RoomCloseCircleFlag()
      local ext_info = ge.body.roomseverdata.detailreason
      if ext_info then
        if ext_info == 0 or ext_info == 1 then
          ShowGameTips(GetS(10567), 3)
        else
          local utimetable = os.date("!*t", ext_info)
          ShowGameTips(GetS(10572, utimetable.year, utimetable.month, utimetable.day + 1))
        end
      else
        ShowGameTips(GetS(10567), 3)
      end
    elseif ge.body.roomseverdata.result == 29 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10641), 3)
    elseif ge.body.roomseverdata.result == 30 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10639), 3)
    elseif ge.body.roomseverdata.result == 31 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10638), 3)
    elseif ge.body.roomseverdata.result == 32 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(3633), 3)
    elseif ge.body.roomseverdata.result == 33 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10640), 3)
    elseif ge.body.roomseverdata.result == 34 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10642), 3)
    elseif ge.body.roomseverdata.result == 35 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(4028), 3)
    elseif ge.body.roomseverdata.result == 36 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(10649), 3)
    elseif ge.body.roomseverdata.result == 37 then
      RoomCloseCircleFlag()
      ShowGameTips(GetS(3641), 3)
    end
    if getglobal("RapidlyOnlineLoadingMask") then
      getglobal("RapidlyOnlineLoadingMask"):Hide()
    end
  end
end

function StatisticComeBackFastIn(roomtype, RoomDesc, Result)
  if RoomDesc then
    local multiGameLabel = EnterSurviveGameInfo.StatisticsData.MultiGameLabel or 0
    local uin, tag, maptype, owid, gamelabel, roomid
    if AllRoomManager.RoomType.CloudServer == roomtype then
      maptype = 1
      uin, roomid = getRoomUinAndRoomID(RoomDesc._k_)
      owid = RoomDesc.wid
      tag = multiGameLabel
      gamelabel = RoomDesc.worldtype
    else
      if AllRoomManager.RoomType.Normal == roomtype then
        if RoomDesc.isserver then
          maptype = 2
        else
          maptype = 3
        end
        uin = RoomDesc.owneruin
        owid = RoomDesc.owid
        tag = multiGameLabel
        roomid = RoomDesc.owneruin
        gamelabel = RoomDesc.gametype
      else
      end
    end
    if uin then
      statisticsGameEventNew(1037, tostring(get_game_lang()), tag, uin, maptype, owid, gamelabel, roomid, Result)
    end
  end
end

function StatisticComeBackCreateGame(worldInfo, result)
  if worldInfo then
    local multiGameLabel = EnterSurviveGameInfo.StatisticsData.MultiGameLabel or 0
    local uin, tag, maptype, owid, gamelabel, roomid
    maptype = 3
    uin = worldInfo.owneruin
    owid = worldInfo.worldid
    tag = multiGameLabel
    roomid = worldInfo.owneruin
    gamelabel = worldInfo.worldtype
    if uin then
      statisticsGameEventNew(1037, tostring(get_game_lang()), tag, uin, maptype, owid, gamelabel, roomid, result)
    end
  end
end

local RoomOpenWaitType = 1

function RoomshowCircleFlag(type)
  ShowLoadLoopFrame(true, "file:room -- func:RoomshowCircleFlag")
  RoomOpenWaitType = type
  RoomOpenWaitTime = ns_data.open_room_wait_time or 2
  getglobal("RoomFrameTimer"):Show()
end

local RoomOpenWaitTime = 2

function RoomFrameTimer_OnLoad()
  this:setUpdateTime(1)
end

function GetRoomOpenWaitTime()
  return RoomOpenWaitTime
end

function SetRoomOpenWaitTime(t)
  RoomOpenWaitTime = t
end

function GetRoomOpenWaitType()
  return RoomOpenWaitType
end

function RoomFrameTimer_OnShow()
  if ns_data.alone_tips_show == false then
    RoomOpenWaitTime = 5
  else
    RoomOpenWaitTime = ns_data.open_room_wait_time or 2
  end
end

function RoomFrameTimer_OnUpdate()
  local RoomOpenWaitTime = GetRoomOpenWaitTime()
  local RoomOpenWaitType = GetRoomOpenWaitType()
  RoomOpenWaitTime = RoomOpenWaitTime - arg1
  SetRoomOpenWaitTime(RoomOpenWaitTime)
  if RoomOpenWaitTime <= 0 and getglobal("RoomFrameTimer"):IsShown() then
    if RoomOpenWaitType == 1 then
      RoomCloseCircleFlag(1)
      if ns_data.alone_tips_show == false then
        if multiGameFeatureMgr:IsShowingFeatureView() or getglobal("RoomFrame"):IsShown() then
        end
      else
        OpenRoomFrameAtOnce()
        ShowNoRoomFrame(true)
      end
    elseif RoomOpenWaitType == 2 then
    elseif RoomOpenWaitType == 3 then
      print("RoomFrameTimer_OnUpdate() CleanCache")
      if not GetInst("RoomService"):GetIsReqRoomMaps() then
        RoomCloseCircleFlag()
        RefreshMapTypeRoomsUI()
      end
    else
      AllRoomManager:ClearAllRooms()
      local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
      AllRoomManager:InitAllRoomUIListViewFrame(row, getglobal(mRoomRoomBoxUI))
      ShowNoRoomFrame(true)
      RoomCloseCircleFlag()
    end
  end
end

function RoomFrameTimer_OnHide()
end

function RoomCloseCircleFlag()
  ShowLoadLoopFrame(false)
  getglobal("RoomFrameTimer"):Hide()
end

function RoomRoomBox_tableCellAtIndex(tableView, index)
  return AllRoomManager:UpdateAllRoomUIPartCell(index, getglobal(mRoomRoomBoxUI))
end

function RoomRoomBox_numberOfCellsInTableView(tableView)
  if not IsLan then
    return getglobal(mRoomRoomBoxUI):IsShown() and #(AllRoomManager.RoomsCache or {}) or 0
  else
    return #(AllRoomManager.RoomsCache or {})
  end
end

function ShowRoomFrame_NoviceGuideLogic()
  local function callback()
    GetInst("MiniUIManager"):CloseUI("LobbyMapArchive_BubbleMain", true)
  end
  
  local configs = ns_ma.playerroom_guide
  if not configs then
    return
  end
  local roomFrameGuideFlag = getkv("NewGuide_PlayersRoom") or 0
  if roomFrameGuideFlag ~= 0 then
    return
  end
  
  local function guideABTestCallback()
    if getglobal("RoomFramePlayerRoomBtn"):IsShown() and ABTestMgr.IsABHitExpAccount("work_hall_playerroom_guide") then
      if getglobal("LoadingFrame"):IsShown() then
        return
      end
      local ret
      if check_apiid_ver_conditions(configs) and (not (GetHasOldGuideDoing() or ret) or GetHasOldGuideDoing() and not GetGuideStep()) then
        local rect = getglobal("RoomFramePlayerRoomBtn"):getAbsRect()
        local offset = UIFrameMgr:GetScreenEdge() or 0
        local xPos = 0 < rect.m_nRight and rect.m_nRight / UIFrameMgr:GetScreenScaleX() + offset - 12 or offset - 12
        local yPos = 0 < rect.m_nBottom and rect.m_nTop / UIFrameMgr:GetScreenScaleY() or 0
        if not GetInst("MiniUIManager"):IsShown("LobbyMapArchive_BubbleMain") then
          if getglobal("PopularRecommend"):IsShown() then
            return
          end
          if gb_delayshowPopularRecommendMap_survival_map and not IsStandAloneMode() then
            print("ShowRoomFrame_NoviceGuideLogic gb_delayshowPopularRecommendMap_survival_map: ", gb_delayshowPopularRecommendMap_survival_map)
            return
          end
          GetInst("MiniUIManager"):OpenUI("GuideBubble_Right", "miniui/miniworld/guideu1", "LobbyMapArchive_BubbleMain")
          local newUI = GetInst("MiniUIManager"):GetUI("LobbyMapArchive_BubbleMain")
          newUI:Display(xPos, yPos, callback)
          if configs.text_config and configs.text_config["title_" .. get_game_lang()] then
            newUI:SetText(configs.text_config["title_" .. get_game_lang()])
          else
            newUI:SetText(GetS(50666))
          end
          setkv("NewGuide_PlayersRoom", 1)
        end
      end
    end
  end
  
  if ABTestMgr.HasABTestDataAccount() then
    guideABTestCallback()
  end
end

function RoomRoomBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function RoomRoomBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function RoomFrameMapTypeRoomEnterBtn_OnClick()
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  local cidx = this:GetParentFrame():GetClientUserData(0)
  if cidx and MapTypeRoomsReport.reportInfos[cidx] then
    RoomFrame_SetQuickMatchReportInfo("10", ReportGetFilterMutCID(MapTypeRoomsReport.gamelabel), "JoinButton", MapTypeRoomsReport.reportInfos[cidx].slot)
  else
    RoomFrame_SetQuickMatchReportInfo("10", ReportGetFilterMutCID(MapTypeRoomsReport.gamelabel), "JoinButton")
  end
  local cardid = ReportGetFilterMutCID(MapTypeRoomsReport.gamelabel)
  InsertStandReportGameJoinParamArg({
    sceneid = "10",
    cardid = cardid,
    compid = "JoinButton",
    standby1 = "12"
  })
  MapTypeRoomsReport:ReportOne(cidx, cardid, "JoinButton")
  GetInst("ReportGameDataManager"):NewGameJoinParam("10", cardid, "JoinButton")
  local mapwid = this:GetParentFrame():GetClientString()
  if mapwid and mapwid ~= "" then
    EnterMainMenuInfo.RoomCurLabel = mRoomFrameVar.CurLeftBtnIndex
    ArchiveInfoFrameTopFasterEnterOWBtn_OnClick(true, mapwid)
  end
end

function RoomFrameMapTypeRoomBtn_OnClick()
  local mapCollect = getglobal("MultiplayerMapCollectList")
  if mapCollect and mapCollect:IsShown() then
    RoomFrameCollectOnClick()
    return
  end
  if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
    RoomFrameRecentlyOnClick()
    return
  end
  local mapwid = this:GetClientString()
  if mapwid and mapwid ~= "" then
    ShowMapRoomByMapID(mapwid)
  end
  local cidx = this:GetClientUserData(0)
  GetMapTypeRoomsReport():ReportOne(cidx, "SmallMapCard", "click")
  local mapTypeRoomReport = GetMapTypeRoomsReport()
  if mapTypeRoomReport.gamelabel == 1 then
    ReportEventToAppsFlyer("10", "MINI_MUTIPLAYERLOBBY_ALLCON_1", "SmallMapCard", "click")
  end
  if GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    GetInst("MiniUIGuideMgr"):FinishCurGuideStep({
      SceneId = EGuideScene.MultiLobby,
      GuideId = EGuideId.Multi_Focus_MapCard
    })
    getglobal("RoomMapTypeRoomBox"):setSlidingY(true)
  end
end

function RoomFrameRecentlyOnClick()
  local mapwid = this:GetClientString()
  if mapwid and mapwid ~= "" then
    local slot = this:GetClientUserData(0)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_4", "SmallMapCard", "click", {cid = mapwid, slot = slot})
    ShowMapRoomByMapID(mapwid)
  end
end

function RoomFrameCollectOnClick()
  local mapwid = this:GetClientString()
  if mapwid and mapwid ~= "" then
    local slot = this:GetClientUserData(0)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "click", {cid = mapwid, slot = slot})
    ShowMapRoomByMapID(mapwid)
  end
end

function RoomListView_OnShow()
  if currentSelectFrame ~= MultiplePlayFrameColumnEnum.room then
    getglobal(mRoomRoomBoxUI):Hide()
  end
end

function RoomMapListView_OnShow()
  if currentSelectFrame ~= MultiplePlayFrameColumnEnum.map then
    getglobal(mRoomMapBoxUI):Hide()
  end
end

function RecentListView_OnShow()
  if currentSelectFrame ~= MultiplePlayFrameColumnEnum.recent then
    getglobal(mRoomRecentBoxUI):Hide()
  end
end

function HideRoomFrame_NoviceGuideUI()
  if GetInst("MiniUIManager"):IsShown("LobbyMapArchive_BubbleMain") then
    GetInst("MiniUIManager"):CloseUI("LobbyMapArchive_BubbleMain", true)
  end
end

local curIndex

function MapShieldBtnClicked(index)
  if index == nil then
    index = this:GetParentFrame():GetClientUserData(0)
  end
  curIndex = index
  local param = {}
  local mapID
  if bPlayerRoomClicked then
    local roomCache = AllRoomManager.RoomsCache[index]
    local roomDesc
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    mapID = roomDesc.map_type
  else
    local mapInfo = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
    mapID = mapInfo[index].map_type
  end
  if mapID then
    ReqMapInfo({mapID}, function(maps)
      if maps and 0 < #maps then
        local map = maps[1]
        param.label = map.label
        param.mapID = mapID
        param.author = map.author_name
        GetInst("MiniUIManager"):OpenUI("shieldFrame", "miniui/miniworld/mapShield", "MapShieldAutoGen", param)
      end
    end)
  else
    print("mapID is nil")
  end
end

function SetCurrentMapIndex(_curIndex)
  curIndex = _curIndex
end

function ShowShieldCover(index, shieldReason, buttonname)
  local miniUIManager = GetInst("MiniUIManager")
  local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
  if multiGameCtrl then
    multiGameCtrl:SetMapShield(index)
  end
end

function HideShieldCover(index, buttonname)
  local uiFrameBox = mRoomMapBoxUI
  if bPlayerRoomClicked then
    uiFrameBox = mRoomRoomBoxUI
  end
  local uiFrame = getglobal(uiFrameBox)
  local cell = uiFrame:cellAtIndex(index - 1)
  if not buttonname and cell then
    buttonname = cell:GetName()
  end
  getglobal(buttonname .. "MapShieldBkg"):Hide()
  getglobal(buttonname .. "MapShieldIcon"):Hide()
  getglobal(buttonname .. "ShieldReason"):Hide()
  getglobal(buttonname .. "ShieldDesc"):Hide()
  getglobal(buttonname .. "CancleBtn"):Hide()
  getglobal(buttonname .. "MapShieldBtn"):Show()
  getglobal(buttonname .. "EnterBtn"):Show()
end

function AddMapShield(type, value, shieldReason)
  MiniLog("AddMapShield invoke")
  local reason
  if type == 1 then
    reason = GetS(55044) .. shieldReason
  elseif type == 2 then
    reason = GetS(55045)
  elseif type == 3 then
    reason = GetS(55046)
  end
  AddMapToShieldList(type, value, reason)
  if IsUIFrameShown("RoomFrame") then
    MiniLog("AddMapShield ShowShieldCover invoke")
    ShowShieldCover(curIndex, reason)
    local cardIndex = 0
    if GetIsOpenMapFrame() then
      cardIndex = 8
    elseif bPlayerRoomClicked then
      cardIndex = 16
    end
    local gamelabel = GetFilterType()
    local card_id = reportCardName[cardIndex + gamelabel]
    standReportEvent(10, card_id, "map_dislike", "click", {cid = value, standby1 = type})
  elseif GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail") and getglobal("MiniWorksCommendDetailList"):IsShown() then
    GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):ShowShieldCover(reason)
    local type = GetInst("UIManager"):GetCtrl("MiniWorksCommendDetail"):GetCommendType()
    standReportEvent("3", reportWorksCardName[3 + type], "map_dislike", "click", {cid = value, standby1 = type})
  elseif GetInst("UIManager"):GetCtrl("MiniWorksMain") then
    GetInst("UIManager"):GetCtrl("MiniWorksMain"):ShowShieldCover(reason)
    local type = GetInst("UIManager"):GetCtrl("MiniWorksMain"):GetCommendType()
    standReportEvent("3", reportWorksCardName[type], "map_dislike", "click", {cid = value, standby1 = type})
  elseif GetInst("MiniUIManager"):GetCtrl("MiniWorksDetails") then
    GetInst("MiniUIManager"):GetCtrl("MiniWorksDetails"):ShowShieldCover(reason)
  elseif GetInst("MiniUIManager"):GetCtrl("NewMiniWorksMain") then
    GetInst("MiniUIManager"):GetCtrl("NewMiniWorksMain"):ShowShieldCover(reason)
  end
end

function AddMapToShieldList(type, value, reason)
  MiniLog("AddMapToShieldList invoke value  is", table2json(value))
  local shieldInfo = {}
  shieldInfo.type = type
  shieldInfo.value = value
  shieldInfo.reason = reason
  table.insert(mapShieldCacheList, 1, shieldInfo)
end

function IsInShieldList(mapID)
  MiniLog("IsInShieldList ", mapID)
  MiniLog("mapShieldCacheList is ", table2json(mapShieldCacheList))
  for i = 1, #mapShieldCacheList do
    if tostring(mapID) == tostring(mapShieldCacheList[i].value) then
      return true, mapShieldCacheList[i].reason
    end
  end
  return false
end

function RoomFrameCancleMapShield_OnClick(index)
  if index == nil then
    index = this:GetParentFrame():GetClientUserData(0)
  end
  local mapID
  if bPlayerRoomClicked then
    local roomCache = AllRoomManager.RoomsCache[index]
    local roomDesc
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
    mapID = roomDesc.map_type
  else
    local mapInfo = AllRoomManager:GetMapTypeRoomCache("RoomFrame"):GetCache()
    mapID = mapInfo[index].map_type
  end
  for i = 1, #mapShieldCacheList do
    if tostring(mapID) == tostring(mapShieldCacheList[i].value) then
      table.remove(mapShieldCacheList, i)
      break
    end
  end
  local cardIndex = 0
  if GetIsOpenMapFrame() then
    cardIndex = 8
  elseif bPlayerRoomClicked then
    cardIndex = 16
  end
  local gamelabel = GetFilterType()
  local card_id = reportCardName[cardIndex + gamelabel]
  standReportEvent(10, card_id, "map_dislike_cancel", "click", {cid = mapID})
  HideShieldCover(index)
end

function RemoveShieldMap(mapID)
  for i = 1, #mapShieldCacheList do
    if tostring(mapID) == tostring(mapShieldCacheList[i].value) then
      table.remove(mapShieldCacheList, i)
      break
    end
  end
end

function RoomMapTypeRoomBox_getCellDataAtIndex(index)
  if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
    return roomMapTypeRoomBoxRoomDatas[index]
  else
    return AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache[index]
  end
end

function GetRoomMapRecentData()
  return roomMapTypeRoomBoxRoomDatas
end

function GetRoomFrameCurMapExtraInfoWithId(cid)
  return AllRoomManager:GetMapTypeRoomCache(GetRootName()):GetCurMapExtraInfoWithId(cid)
end

function RefreshMapTypeRoomsUI()
  ClearThumbnaillist()
  RoomCloseCircleFlag()
  local uiFrame = getglobal(mRoomMapBoxUI)
  if not uiFrame then
    return
  end
  local mRootName = GetRootName()
  local rooms = AllRoomManager:GetMapTypeRoomCache(mRootName).cache
  local cacheLabel = AllRoomManager:GetMapTypeRoomCache(mRootName).cacheLabel
  local requestid = AllRoomManager:GetMapTypeRoomCache(mRootName).requestid
  if requestid and ReportMgr and ReportMgr.setExpInfo then
    ReportMgr:setExpInfo(nil, nil, requestid)
  end
  TechRecordUtils.RecordReq("10", ETechRecordType.Multi_Lobby_MapList_Display, nil, {request_id = requestid})
  if #rooms == 0 then
    regTryReqMapSchedule_universe()
    local report_room_page_load_success = GetReportRoomPageLoadSuccess()
    report_room_page_load_success()
    local report_room_load_success = GetReportRoomLoadSuccess()
    report_room_load_success()
    TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_MapList_Display, ETechRecordCode.OK, {
      detail = "list is empty"
    }, nil, {request_id = requestid})
  end
  local reportInfos = {}
  for i, value in ipairs(rooms) do
    local reportInfo = {
      cid = value.map_type or "",
      slot = i,
      standby3 = value.room_count or 0,
      recommendType = value.recommend_type
    }
    table.insert(reportInfos, reportInfo)
  end
  local MapTypeRoomsReport = GetMapTypeRoomsReport()
  MapTypeRoomsReport:Report()
  MapTypeRoomsReport:Reset()
  MapTypeRoomsReport:SetReportInfos(reportInfos, cacheLabel, requestid)
  local listWidth = uiFrame:GetRealWidth2()
  local listHeight = uiFrame:GetRealHeight2()
  MapTypeRoomsReport.locked = true
  mUIMapCardDict = {}
  SetTopLeftMapCardCell(1)
  uiFrame:initData(listWidth, listHeight, math.ceil(#rooms / 2), 2, false)
  MapTypeRoomsReport:Report(true)
  MapTypeRoomsReport.locked = false
end

function RoomMapTypeRoomBox_tableCellAtIndex(tableView, index)
  local i = index + 1
  SetTopLeftMapCardCell(1)
  local templateName = "MapTypeRoomTemplate"
  local uiFrame = getglobal(mRoomMapBoxUI)
  local cell, uiIndex = uiFrame:dequeueCell(0)
  if not cell then
    local itemName = uiFrame:GetName() .. "Btn" .. uiIndex
    local tableViewName = uiFrame:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, tableViewName)
  end
  cell:Show()
  if not cell then
    return
  end
  local buttonname = cell:GetName()
  local roomDesc = RoomMapTypeRoomBox_getCellDataAtIndex(i)
  if roomDesc == nil then
    cell:Hide()
    cell:SetClientUserData(0, 0)
  else
    mUIMapCardDict[tostring(roomDesc.map_type)] = cell
    GetMapTypeRoomsReport():ResetTick()
    GetMapTypeRoomsReport():Mark(i, true)
    cell:SetClientString(tostring(roomDesc.map_type))
    cell:SetClientUserData(0, i)
    if not GetMapShieldConfig() then
      local shieldBtn = getglobal(buttonname .. "MapShieldBtn")
      shieldBtn:Hide()
    else
      local res, reason = IsInShieldList(roomDesc.map_type)
      if res then
        ShowShieldCover(i, reason, buttonname)
      else
        HideShieldCover(i, buttonname)
      end
    end
    local pic = getglobal(buttonname .. "Pic")
    local roomName = getglobal(buttonname .. "RoomName")
    local tag = getglobal(buttonname .. "Tag")
    local tagIcon = getglobal(buttonname .. "TagIcon")
    local count = getglobal(buttonname .. "Count")
    local recommend = getglobal(buttonname .. "Recommend")
    local recommendName = getglobal(buttonname .. "RecommendName")
    if roomDesc.show_recommend then
      recommend:Show()
      recommendName:Show()
      local info = RoomRecommendInfo[roomDesc.recommend_type]
      recommend:SetTexUV(info.img)
      recommendName:SetText(GetS(info.str))
    else
      recommend:Hide()
      recommendName:Hide()
    end
    local filteredRoomName = DefMgr:filterString(roomDesc.map_name)
    roomName:SetText(filteredRoomName)
    pic:SetTexture(mapservice.thumbnailDefaultTexture, true)
    if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
      GetMapThumbnail(roomDesc.map_info, pic:GetName())
      getglobal(buttonname .. "MapShieldBtn"):Hide()
    elseif roomDesc.thumbnail_url and roomDesc.thumbnail_md5 and roomDesc.thumbnail_url ~= "" and roomDesc.thumbnail_md5 ~= "" then
      local url_list = {
        roomDesc.thumbnail_url
      }
      local cache_file_path = AllRoomManager.RoomThumbnailDir .. roomDesc.thumbnail_md5 .. roomDesc.thumbnail_ext
      DownloadThumbnail(url_list, cache_file_path, pic:GetName(), roomDesc.thumbnail_md5, 0.3)
    elseif roomDesc.thumbnail and roomDesc.thumbnail ~= "" then
      local thumbnail_ = g_download_root .. ns_advert.func.trimUrlFile(roomDesc.thumbnail)
      if getFileExt(thumbnail_) == "png" then
        thumbnail_ = thumbnail_ .. "_"
      end
      ns_http.func.downloadPng(roomDesc.thumbnail, thumbnail_, nil, pic:GetName(), SetCoverPicCallback)
    end
    local reportRoomCache = AllRoomManager:GetMapTypeRoomCache(GetRootName())
    if reportRoomCache then
      local info = GetRoomFrameCurMapExtraInfoWithId(tostring(roomDesc.map_type))
      if not info then
        info = {}
        info.cid = roomDesc.map_type
        info.totalPlayerCnt = roomDesc.player_count
        info.totalRoomCnt = roomDesc.room_count
      end
      UpdateCellDisplayType(cell, CellDisplayType, {
        totalPlayer = info.totalPlayerCnt,
        totalRoom = info.totalRoomCnt
      })
    end
    if roomDesc.gamelabel then
      Update_RoomTagInfo(roomDesc.gamelabel, roomDesc.gametype, tagIcon, tag)
    elseif roomDesc.label then
      Update_RoomTagInfo(roomDesc.label, roomDesc.worldtype, tagIcon, tag)
    end
  end
  if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
    return cell
  end
  local report_room_page_load_success = GetReportRoomPageLoadSuccess()
  report_room_page_load_success()
  local createdRoomCount_r = GetCreatedRoomCount_r()
  SetCreatedRoomCount_r(createdRoomCount_r + 1)
  createdRoomCount_r = GetCreatedRoomCount_r()
  local roomCount = #AllRoomManager:GetMapTypeRoomCache(GetRootName()).cache
  local isRecord = false
  local msg
  if 8 <= roomCount then
    if createdRoomCount_r == 8 then
      isRecord = true
    end
  elseif roomCount == 0 then
    isRecord = true
    msg = {
      detail = "list is empty"
    }
  elseif createdRoomCount_r == roomCount then
    isRecord = true
  end
  if isRecord then
    local request_id = AllRoomManager:GetMapTypeRoomCache(GetRootName()).requestid
    TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_MapList_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id})
    local request_id_2 = GetMultiLobbyDisplayRequestId()
    if request_id_2 and is_room_onshow then
      TechRecordUtils.RecordResp("10", ETechRecordType.Multi_Lobby_Display, ETechRecordCode.OK, msg, nil, {request_id = request_id_2})
      SetMultiLobbyDisplayRequestId(nil)
    end
    local reportRoomCache = AllRoomManager:GetMapTypeRoomCache(GetRootName()):GetReportRoomCache(request_id)
    if reportRoomCache then
      reportRoomCache.display = true
      AllRoomManager:GetMapTypeRoomCache(GetRootName()):TryReportRecommandMapInfo(request_id)
    end
  end
  if roomCount == 0 or createdRoomCount_r >= roomCount then
    local report_room_load_success = GetReportRoomLoadSuccess()
    report_room_load_success()
  end
  if isRecord and total_cost_time and is_room_onshow then
    DebugCostTimePrint("\232\129\148\230\156\186\229\164\167\229\142\133 \230\142\168\232\141\144\229\156\176\229\155\190\229\136\151\232\161\168\233\161\185\229\138\160\232\189\189\229\174\140\230\136\144 ", ",total=", math.ceil((socket:gettime() - total_cost_time) * 1000))
    is_room_onshow = false
    if not GetInst("MiniUIGuideMgr"):IsU1GuideRunning() and GetInst("MiniUIGuideMgr"):HasGuide() then
      GetInst("MiniUIGuideMgr"):ContinueCurGuide()
      GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
      threadpool:work(function()
        threadpool:wait(0)
        CheckGuideDisplay()
        GetInst("MiniUIGuideMgr"):RemoveGuideBlock()
      end)
    end
    total_cost_time = socket:gettime()
  end
  return cell
end

function SetCoverPicCallback(picName, fileName)
  if picName and fileName then
    getglobal(picName):SetTexture(fileName)
  else
    MiniLog("HarkeyM SetCoverPicCallback", picName, fileName)
  end
end

function SetCoverPicCallbackFUI(imgLoader, fileName)
  if imgLoader and not tolua.isnull(imgLoader) and fileName then
    imgLoader:setIcon(fileName)
  else
    MiniLog("HarkeyM SetCoverPicCallbackFUI", fileName)
  end
end

function RoomMapTypeRoomBox_numberOfCellsInTableView(tableView)
  local rooms = AllRoomManager:GetMapTypeRoomCache(mRootName).cache
  return getglobal(mRoomMapBoxUI):IsShown() and #rooms or 0
end

function RoomMapTypeRoomBox_tableCellSizeForIndex(tableView, index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 125
end

function RoomMapTypeRoomBox_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
    local cidx = cell:GetClientUserData(0)
    if 0 < cidx then
      MapTypeRoomsReport:Mark(cidx, false)
    end
  end
end

function standReportNormalComp()
  local tb1 = {"-"}
  for _, value in ipairs(tb1) do
    local tb = {}
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_TOP_1", value, "view", tb)
  end
end

function RoomListView_OnMouseScrollPosition()
end

function RoomListView_OnMovieFinished()
end

function RoomMapListView_OnMouseScrollPosition()
  MapTypeRoomsReport:ResetTick()
end

function RoomMapListView_OnMovieFinished()
end

local mRoomFrameQuickMatchReportInfo

function RoomFrame_SetQuickMatchReportInfo(sID, cID, oID, reportSlot)
  mRoomFrameQuickMatchReportInfo = nil
  if sID and cID and oID then
    mRoomFrameQuickMatchReportInfo = {
      sID = sID,
      cID = cID,
      oID = oID,
      reportSlot = reportSlot
    }
  end
end

function RoomFrame_GetQuickMatchReportInfo()
  return mRoomFrameQuickMatchReportInfo
end

function RoomFrame_SetShowOpenLeftBtn(index)
  mRoomFrameVar.showLeftBtn = index
end

function GetMapTypeRoomsReport()
  return MapTypeRoomsReport
end

function GetFilterType()
  return mFilterType
end

function SetFilterType(value)
  mFilterType = value
end

tryReqMapSchedulerKey = nil

function unRegTryReqMapSchedule_universe()
  if tryReqMapSchedulerKey then
    GetInst("MiniUIScheduler"):unreg(tryReqMapSchedulerKey)
    tryReqMapSchedulerKey = nil
  end
end

function regTryReqMapSchedule_universe()
  if not getglobal("RoomFrame"):IsShown() or IsUIFrameShown("MiniWorksFrame") then
    SetIsActiveFresh(false)
    return
  end
  if tryReqMapSchedulerKey then
    unRegTryReqMapSchedule_universe()
  end
  local cdTime = 5
  local repeatCount = 1
  tryReqMapSchedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    if not getglobal("RoomFrame"):IsShown() or IsUIFrameShown("MiniWorksFrame") or IsUIFrameShown("CloudServerLobby") then
      SetIsActiveFresh(false)
      return
    end
    SetIsActiveFresh(true)
    if CurRoomListType == "Search" then
      SetCurRoomListType("RoomLobby")
      RoomFrame_LeftBtnState(1)
    end
    UpdateMapOrRoomPage()
  end, cdTime, repeatCount, nil, false)
end

function getRoomName()
  return mRootName
end

function CloseRoomFrame()
  DebugGuideLog("\229\133\179\233\151\173\232\129\148\230\156\186\229\164\167\229\142\133 CloseRoomFrame", gDebugTraceback())
  if getglobal("RoomFrame"):IsShown() then
    getglobal("RoomFrame"):Hide()
  end
  GetInst("MiniUIManager"):CloseUI("GameHallMainAutoGen")
  GetInst("MiniUIManager"):CloseUI("RecentlyPlayedAutoGen")
  GetInst("MiniUIManager"):CloseUI("TopicMapsAutoGen")
  GetInst("MiniUIManager"):CloseUI("CreateServer_ManagementAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("CreateServerAutoGen", true)
  GetInst("MiniUIManager"):CloseUI("multiGameAutoGen")
  if GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
    GetInst("MiniUIManager"):CloseUI("RoomArchiveNewAutoGen")
    GetInst("MiniUIManager"):CloseUI("NewCreateRoomNewAutoGen")
    GetInst("MiniUIManager"):CloseUI("NewMiniWorksTopicsAutoGen")
  else
    GetInst("MiniUIManager"):CloseUI("RoomArchiveAutoGen")
    GetInst("MiniUIManager"):CloseUI("NewCreateRoomAutoGen")
  end
end

function OpenRoomFrameAtOnce()
  if GetFromSocialMapFlag() then
    DebugGuideLog("logSocialHall \231\164\190\228\186\164\229\164\167\229\142\133\230\137\147\229\188\128\231\154\132\229\156\176\229\155\190\229\133\179\233\151\173\229\144\142\228\184\141\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133UI")
    return
  end
  print("\230\137\147\229\188\128\232\129\148\230\156\186\229\164\167\229\142\133", gDebugTraceback())
  getglobal("RoomFrame"):Show()
  HideMiniLobby()
end

local isFirstEnter = true
local abRes = -1

function PlayerRoomBtnHandleByABResult(id, isInit, isGuide)
  SetRoomFrameRecentlyBtnShow()
  SetRoomFrameMineBtnTxt()
  if isFirstEnter then
  else
    if currentSelectFrame == MultiplePlayFrameColumnEnum.room then
      RoomPlayerRoom_OnClick(isInit)
    end
    if currentSelectFrame == MultiplePlayFrameColumnEnum.map then
      RoomFrameRoomLeftBtn_OnClick(id, isInit)
    end
    if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
      RoomFrameRecent_OnClick(isInit)
    end
    return
  end
  local showCfg = isGuide and 0 or GetRoomFramePlayerRoomConfig()
  if showCfg == MultiplePlayFrameColumnEnum.map then
    RoomFrameRoomLeftBtn_OnClick(id, isInit)
  elseif showCfg == MultiplePlayFrameColumnEnum.room then
    RoomPlayerRoom_OnClick(isInit)
  elseif showCfg == MultiplePlayFrameColumnEnum.recent then
    local recentlyOpenedWorldList = AccountManager:getMyRecentlyOpenedWorldList()
    local ret = recentlyOpenedWorldList:loadRecentlyPlayedMaps()
    if ret then
      local roomNum = recentlyOpenedWorldList:GetWorldListRecentlyNum()
      if 0 < roomNum then
        RoomFrameRecent_OnClick(isInit)
      else
        RoomFrameRoomLeftBtn_OnClick(id, isInit)
      end
    else
      RoomFrameRoomLeftBtn_OnClick(id, isInit)
    end
  else
    getglobal("RoomFramePlayerRoomBtn"):Hide()
    if bPlayerRoomClicked then
      RoomPlayerRoom_OnClick(isInit)
    else
      RoomFrameRoomLeftBtn_OnClick(id, isInit)
    end
  end
end

function OpenRoomFrame(callback, keepLastShow, force)
  callback = callback or function()
  end
  if IsUIFrameShown("LoadingFrame") and not force then
    return
  end
  if not IsRoomFrameShown() then
    CloseRoomFrame()
    if not GetInst("GameHallDataManager") then
      print("GetInst('GameHallDataManager') is nil")
      return
    end
    local isV2MultiPlayer = GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer)
    
    local function cb()
      RoomCloseCircleFlag()
      callback()
      if isV2MultiPlayer then
        if IsMiniLobbyShown() then
          HideMiniLobby()
        end
        SetEnterMainMenuBy("multiplayer")
        GetInst("GameHallDataManager"):OpenUI(keepLastShow)
      else
        OpenRoomFrameAtOnce()
      end
    end
    
    if isV2MultiPlayer then
      local Inst = GetInst("GameHallDataManager")
      if Inst then
        if Inst:IsCfgPulled() then
          cb()
        else
          Inst:ReqCfg(3, cb)
        end
      end
    else
      cb()
    end
  elseif multiGameFeatureMgr:IsShowingFeatureView() then
    multiGameFeatureMgr:setRoomLeftBTNs()
  end
end

function DelayRefreshRecentMap()
  threadpool:work(function()
    threadpool:wait(1)
    if currentSelectFrame == MultiplePlayFrameColumnEnum.recent then
      print("Harkey RoomRecentBox_Refresh")
      RoomRecentBox_Refresh()
    end
  end)
end

function IsRoomFrameShown()
  return GetInst("MiniUIManager"):IsShown("GameHallMainAutoGen") or getglobal("RoomFrame"):IsShown()
end

function SetRoomFrameLevel(level)
  if getglobal("RoomFrame") then
    getglobal("RoomFrame"):SetFrameLevel(level)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("GameHallMain")
  if ctrl then
    ctrl:SetFrameLevel(level)
  end
end

local showRoomStartTime

function setShowRoomStartTime(time)
  showRoomStartTime = time
end

function getShowRoomStartTime(time)
  return showRoomStartTime
end

local showRoomReqMapTime

function setShowRoomReqMapTime(time)
  showRoomReqMapTime = time
end

function getShowRoomReqMapTime()
  return showRoomReqMapTime
end

function report_room_page_load_success()
  local roomCount = #AllRoomManager:GetMapTypeRoomCache(mRootName).cache
  if roomCount == 0 or roomCount <= createdRoomCount_r then
    local reqMapTime = getShowRoomReqMapTime()
    if reqMapTime then
      local reqMapDuration = os.time() - reqMapTime
      standReportEvent(GameEnum.eTestReprotTag.eMultRoom .. "10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "", "page_load_success", {
        standby1 = {
          sec_dur = reqMapDuration,
          map_count = roomCount,
          ping = AccountManager:getSelfPing()
        }
      })
      setShowRoomReqMapTime(nil)
    end
  end
end

function GetReportRoomPageLoadSuccess()
  return report_room_page_load_success
end

local function getReqMapClickedLabel()
  if reqMapClickedLabel == nil then
    reqMapClickedLabel = GameEnum.eMultiRoomComId[1]
  end
  return reqMapClickedLabel
end

function report_room_load_start()
  reqMapTime_r = os.time()
  createdRoomCount_r = 0
  standReportEvent(GameEnum.eTestReprotTag.eMultRoom .. "10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_start", "active", {
    standby1 = {
      label = getReqMapClickedLabel()
    }
  })
  if ReportEventToAppsFlyer then
    ReportEventToAppsFlyer(GameEnum.eTestReprotTag.eMultRoom .. "10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_start", "active")
  end
end

function GetReportRoomLoadStart()
  return report_room_load_start
end

function report_room_load_success()
  if reqMapTime_r then
    local reqMapDuration = os.time() - reqMapTime_r
    standReportEvent(GameEnum.eTestReprotTag.eMultRoom .. "10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_success", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r,
        label = getReqMapClickedLabel()
      }
    })
    reqMapTime_r = nil
    createdRoomCount_r = 0
  end
end

function GetReportRoomLoadSuccess()
  return report_room_load_success
end

function report_room_load_interrupt()
  if reqMapTime_r then
    local reqMapDuration = os.time() - reqMapTime_r
    standReportEvent(GameEnum.eTestReprotTag.eMultRoom .. "10", "MINI_MUTIPLAYERLOBBY_CONTAINER_1", "load_interrupt", "active", {
      standby1 = {
        game_load_dur = reqMapDuration,
        map_count = createdRoomCount_r,
        label = getReqMapClickedLabel()
      }
    })
    reqMapTime_r = nil
  end
  createdRoomCount_r = 0
end

function GetCloudServerZone()
  local mapIdConfigs = {
    [1] = "Rent_SGP",
    [2] = "Rent_BR",
    [3] = "Rent_MX",
    [4] = "Rent_HK",
    [5] = "Rent_DE",
    [6] = "Rent_CL"
  }
  local cz = gFunc_getCountry()
  local serCountry = ns_version.cloud_service_country or {}
  local czIdx = serCountry[cz] and serCountry[cz] or 1
  return mapIdConfigs[czIdx]
end

local newFastEnterClicked = false

function GetIsFastEnterClicked()
  return newFastEnterClicked
end

function NewFastEnterFunc(mapId)
  return ReqFastEnterRoomId(mapId)
end

function ReqFastEnterRoomId(mapId)
  local data = GetInst("RoomService"):GetFastEnterRoomID(mapId)
  if data and data.room_list then
    local roomCount = #data.room_list
    local curIndex = 1
    repeat
      local roomInfo = data.room_list[curIndex]
      if roomInfo then
        MiniLog("Harkey work_hall_quickmatch curIndex, roomID: ", curIndex, roomInfo.room_id)
        newFastEnterClicked = true
        if EnterGameByRoomId(roomInfo.room_id, roomInfo.section) then
          local roomIdTable = {
            roomId = roomInfo.room_id
          }
          multiGameManager:SetRoomHasPlayed(roomIdTable)
          return true
        else
          curIndex = curIndex + 1
        end
        newFastEnterClicked = false
      else
        local miniUIManager = GetInst("MiniUIManager")
        local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
        if multiGameCtrl then
          multiGameCtrl:StandMapQuickJoin(data, "failed")
        end
        MiniLog("Harkey work_hall_quickmatch roomInfo is nil")
        return false
      end
    until roomCount < curIndex
  end
  return false
end

function EnterGameByRoomId(roomID, section)
  local TAG = "EnterGameByRoomId" .. (roomID or "")
  local checker_uin = AccountManager:getUin()
  if IsUserOuterChecker(checker_uin) and not DeveloperAdCheckerUser(checker_uin) then
    ShowGameTips(GetS(100300), 3)
    return false
  end
  local isCloud = string.find(section, "Rent_")
  if not isCloud then
    ShowLoadLoopFrame3(true, TAG)
    local roomlist, loginSuc = GetInst("RoomService"):ReqRoomListByUinSync(tonumber(roomID), -1, true, {connect_mode = "any"})
    ShowLoadLoopFrame3(false, TAG)
    roomlist = roomlist or {}
    if not loginSuc then
      ShowGameTips(GetS(146), 3)
    end
    local roomDesc = roomlist[1]
    if roomDesc then
      return GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
    else
      MiniLog("Harkey work_hall_quickmatch EnterGameByRoomId roomDesc is nil")
      return false
    end
  else
    ShowLoadLoopFrame3(true, TAG)
    local ret, tips = GetInst("RoomService"):ReqJoinDesQuickupCSRoom(roomID)
    ShowLoadLoopFrame3(false, TAG)
    if not ret and tips then
      MiniLog("Harkey work_hall_quickmatch ReqJoinDesQuickupCSRoom tips: ", tips)
      return false
    else
      return true
    end
  end
end

function CheckGuideDisplay()
  if GetInst("MiniUIGuideMgr") and GetInst("MiniUIGuideMgr"):IsU1GuideRunning() then
    local curStepData = GetInst("MiniUIGuideMgr"):GetCurGuideData()
    if not curStepData then
      return
    end
    GetInst("MiniUIGuideMgr"):DisplayGuide(true, true)
    if curStepData.GuideId ~= EGuideId.Multi_Popup_All and multiGameFeatureMgr and multiGameFeatureMgr:getV2FeatureABTestResult() ~= 0 then
      DebugGuideLog("\231\178\190\233\128\137\230\160\143\230\163\128\230\181\139-\230\156\137\231\178\190\233\128\137\230\160\143AB\239\188\140\233\154\144\232\151\143\232\175\165\229\188\149\229\175\188")
      GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
      local featureState = multiGameFeatureMgr:GetFeatureStatus()
      if featureState then
        if featureState == 1 then
          DebugGuideLog("\231\178\190\233\128\137\230\160\143\230\163\128\230\181\139-\230\152\190\231\164\186\231\178\190\233\128\137\230\160\143\239\188\140\232\183\179\232\191\135\232\175\165\229\188\149\229\175\188")
          GetInst("MiniUIGuideMgr"):SkipCurGuideStep({
            SceneId = EGuideScene.MultiLobby
          })
          return
        else
          DebugGuideLog("\231\178\190\233\128\137\230\160\143\230\163\128\230\181\139-\228\184\141\230\152\190\231\164\186\231\178\190\233\128\137\230\160\143\239\188\140\233\135\141\230\150\176\230\152\190\231\164\186\232\175\165\229\188\149\229\175\188")
          GetInst("MiniUIGuideMgr"):DisplayGuide(true, true)
        end
      else
        DebugGuideLog("\231\178\190\233\128\137\230\160\143\230\163\128\230\181\139-\229\176\154\230\156\170\232\142\183\229\143\150\233\133\141\231\189\174,\229\133\136\233\154\144\232\151\143")
      end
    end
    if curStepData.SceneId == EGuideScene.MultiLobby and (curStepData.GuideId == EGuideId.Multi_Focus_QuickJoin or curStepData.GuideId == EGuideId.Multi_ForceFocus_QuickJoin) then
      if not GetFastJoinBtnShowConfig() then
        DebugGuideLog("\229\191\171\233\128\159\229\138\160\229\133\165\230\140\137\233\146\174\233\133\141\231\189\174\228\184\141\230\152\190\231\164\186\239\188\140\232\183\179\232\191\135\232\175\165\229\188\149\229\175\188")
        GetInst("MiniUIGuideMgr"):SkipCurGuideStep({
          SceneId = EGuideScene.MultiLobby
        })
      elseif not getglobal("RoomFrameBottom"):IsShown() or not getglobal("RoomFrameBottomFastEnterBtn"):IsShown() then
        DebugGuideLog("\229\191\171\233\128\159\229\138\160\229\133\165\230\140\137\233\146\174\232\162\171\233\154\144\232\151\143\228\186\134\239\188\140\233\154\144\232\151\143\229\188\149\229\175\188")
        GetInst("MiniUIGuideMgr"):DisplayGuide(false, true)
      end
    end
  end
end

function debugRoomLog(...)
  print("[\229\136\183\230\150\176\230\136\191\233\151\180\231\138\182\230\128\129]", ...)
end
