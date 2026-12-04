local CloudServerLobbyCtrl = Class("CloudServerLobbyCtrl", ClassList.UIBaseCtrl)
local CollectMapData = {}

function CloudServerLobbyCtrl:Create(param)
  return ClassList.CloudServerLobbyCtrl.new(param)
end

function CloudServerLobbyCtrl:Init(param)
  self.define.TabBtns = {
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
      bHide = false,
      nameID = 897,
      normalIcon = "icon_like",
      checkIcon = "icon_like",
      iconW = "52",
      iconH = "52"
    }
  }
  multiGameFeatureMgr:setCloudServerLobbyCtrl(self)
  self.define.t_RoomTypeInfo = {
    {
      nameId = 427,
      uvname = "icon_adv_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 418,
      uvname = "icon_adv_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 419,
      uvname = "icon_create_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 420,
      uvname = "icon_battle_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 421,
      uvname = "icon_elec_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 422,
      uvname = "icon_puzzle_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 423,
      uvname = "icon_run_mini.png",
      w = 44,
      h = 44
    },
    {
      nameId = 3027,
      uvname = "icon_other_mini.png",
      w = 44,
      h = 44
    }
  }
  self.define.SubBtns = {
    {
      "OpenmapBtn",
      "ServerChkBtn",
      "CreateRoom",
      "FastEnterBtn",
      "FlashBtn"
    },
    {
      "SubTab1",
      "SubTab2",
      "SubTab3",
      "BuyBtn",
      "Server"
    }
  }
  self.define.FilterBtns = {
    {
      "Filter1",
      "Filter2",
      "Filter3",
      "Filter4"
    },
    {
      GetS(9811),
      GetS(9812),
      GetS(9813),
      GetS(9814)
    }
  }
  self.define.RoomThumbnailDir = "data/http/thumbs/"
  self.define.t_CloudServerSetText = {
    9549,
    9506,
    9507,
    9508,
    9509,
    9510
  }
  self.define.CSRoomType = {
    MyCSRoom = 1,
    CollectCSRoom = 2,
    RecentlyCSRoom = 3
  }
  self.define.MaxRoomBtnNum = 20
  self.define.IsUpload = false
  self.define.refreshRoomTime = 0
  self.define.ListViwMaxNumber = 50
end

function CloudServerLobbyCtrl:Start()
  self.view:InitCloudServerManagerIn()
  getglobal("CloudServerLobby"):setUpdateTime(1)
  self:ReqMaxVersion()
end

function CloudServerLobbyCtrl:Refresh()
  self.isEntering = false
  if GetRoomFrameUseRecently() then
    self.model:SetByKey("SubTab", 1)
    getglobal("CloudServerLobbyLeftFrameMyServerName"):SetText(GetS(897))
    GetInst("lobbyService"):ReqMyFavoritesMapLists({
      callback = function()
        self:RefreshMapCollect()
      end
    })
  else
    self.model:SetByKey("SubTab", 3)
    getglobal("CloudServerLobbyLeftFrameMyServerName"):SetText(GetS(6031))
  end
  self.view:UpdataCloudUI(self.model:GetByKey("SubTab"))
  local createlevel = getCreateLevel()
  if createlevel <= 0 then
    createlevel = "none"
  elseif 7 <= createlevel then
    createlevel = "upper"
  end
  if ns_version and ns_version.rent and ns_version.rent.buy_room_max then
    self.define.ListViwMaxNumber = ns_version.rent.buy_room_max[createlevel]
  end
  self:ShowCloudServer()
  CloseRoomFrame()
  self.view:CloudServerLobbyMyRoom_UI(self.model:GetByKey("SubTab"))
  self.view:InitCloudServerFilter(self.model:GetByKey("currFilterIndex"))
end

function CloudServerLobbyCtrl:Reset()
  self.model:SetByKey("SubTab", 3)
  getglobal("CloudServerManagerIn"):Hide()
  getglobal("RoomFrameInfo"):Hide()
end

function CloudServerLobbyCtrl:CloudServerLobby_OnClick()
  local managerframe = getglobal("CloudServerManagerIn")
  if managerframe:IsShown() then
    managerframe:Hide()
  end
end

function CloudServerLobbyCtrl:CloudServerLobbyTabTemplate_OnClick(index)
  local tabindex = index or this:GetClientID()
  print("CloudServerLobbyTabTemplate_OnClick", tabindex, self.model:GetByKey("SubTab"))
  if tabindex == self.model:GetByKey("SubTab") then
    return
  end
  self.model:SetByKey("SubTab", tabindex)
  self.view:UpdataCloudUI(self.model:GetByKey("SubTab"))
  self:ShowCloudServer()
  self.view:CloudServerLobbyMyRoom_UI(self.model:GetByKey("SubTab"))
  self.view:ShowFilterView(tabindex == 2)
  self:CloudServerLobbyFilterCloseBtn_OnClick()
end

function CloudServerLobbyCtrl:CloudServerLobby_MainTabBtnClicked()
  if this:GetClientID() == #self.define.TabBtns then
    return
  else
    OpenRoomFrame()
    local allTableIndex = 1
    if multiGameFeatureMgr:GetCanUseFeatureTable() then
      allTableIndex = 2
    end
    if this:GetClientID() ~= allTableIndex then
      RoomFrameLeftBtn_OnClick(this:GetClientID())
    else
      RoomFrameBottomFlashBtn_OnClick()
    end
    if mComeBackInlineState == 2 then
      mComeBackInlineState = 1
    end
    GetInst("UIManager"):Close("CloudServerLobby")
  end
end

function CloudServerLobbyCtrl:CloudServerLobby_ReturnClick()
  local openId = RoomFrameLeftBtn_OnClick_Last_id or multiGameFeatureMgr:GetDefaultIndex()
  print("invoke CloudServerLobby_ReturnClick", RoomFrameLeftBtn_OnClick_Last_id)
  if openId == #self.define.TabBtns then
    return
  else
    OpenRoomFrame()
    RoomFrameLeftBtn_OnClick(openId)
    if mComeBackInlineState == 2 then
      mComeBackInlineState = 1
    end
    GetInst("UIManager"):Close("CloudServerLobby")
  end
end

function CloudServerLobbyCtrl:RoomFrameBtn_OnClick()
  print("CloudServerLobbyCtrl:RoomFrameBtn_OnClick()", this:GetClientID(), this:GetClientString())
  local key = this:GetClientString()
  local roomid = this:GetClientUserData(0)
  if key == "CollectNormalRoom" then
    local roomDesc = CSCollectRoom:GetNormalRoomList()[roomid]
    local sName = "MINI_MUTIPLAYERLOBBY_MYREC_1"
    local tb = {
      cid = roomDesc and roomDesc.map_type or "",
      slot = roomid
    }
    if key == "CollectNormalRoom" then
      sName = "MINI_MUTIPLAYERLOBBY_MYFAR_1"
    end
    if roomDesc then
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
      tb.standby1 = "1" .. roomType
      tb.standby2 = roomName
    end
    standReportEvent("10", sName, "SmallMapCard", "click", tb)
    if roomDesc then
      GetInst("RoomService"):OpenRoomDetail(roomDesc, roomid)
    end
  else
    local csroomtype = this:GetClientUserData(1)
    local roomDesc
    if csroomtype == self.define.CSRoomType.MyCSRoom then
      roomDesc = self:getCloudServerInfo(key)
    elseif csroomtype == self.define.CSRoomType.CollectCSRoom then
      roomDesc = CSCollectRoom:GetCSCollectRoomInfo(key)
    elseif csroomtype == self.define.CSRoomType.RecentlyCSRoom then
      roomDesc = self:getRecentlyCSRoomInfo(key)
    else
      return
    end
    print(roomDesc)
    local tb = {
      slot = tostring(i),
      cid = tostring(roomDesc.wid)
    }
    if roomDesc then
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
      tb.standby1 = "1" .. roomType
      tb.standby2 = roomName
    end
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "click", tb)
    if roomDesc and roomDesc.wid and 0 < roomDesc.wid then
      local index = self:GetDataIndexByCellIndex(this:GetClientID())
      local params = {
        serverinfo = roomDesc,
        roomid = roomid,
        roomtype = 2,
        csroomtype = csroomtype,
        cacheindex = index,
        btnindex = this:GetClientUserData(3)
      }
      GetInst("UIManager"):Open("CloudServerDetail", params)
      setCurInRoomName(roomDesc and roomDesc.room_name or "")
    else
      local lefttime = roomDesc.expire_time - getServerTime()
      if lefttime < 0 then
        local info = self:getCloudServerInfo(key)
        if info and if_can_buy_rent_server() then
          local expiretime = info.expire_time
          local roomtype = info.room_type
          local param = {
            roomid = roomid,
            roomtype = roomtype,
            expiretime = expiretime,
            key = key,
            playercount = info.player_count == nil and 0 or info.player_count,
            stat = info.stat == nil and 1 or info.stat,
            wid = info.wid == nil and 0 or info.wid,
            auto_pay = info.auto_pay or 0
          }
          print(param)
          GetInst("UIManager"):Open("CloudServerUpgrade", param)
        end
        return ShowGameTips(GetS(9591))
      end
      local param = {
        roomid = roomid,
        btnName = this:GetName(),
        btnIndex = self:GetDataIndexByCellIndex(this:GetClientID())
      }
      GetInst("UIManager"):Open("CloudServerCreateRoom", param)
      setCurInRoomName("")
    end
  end
end

function CloudServerLobbyCtrl:CloseCloudServerLobby()
  if not IsRoomFrameShown() and not ClientCurGame:isInGame() then
    ShowMiniLobby()
    local param = self.model:GetIncomingParam()
    if param and param.spec then
      JumpToPlayerCenter()
    end
  end
  GetInst("UIManager"):Close("CloudServerLobby")
end

function CloudServerLobbyCtrl:ShowCloudServer()
  local subTabType = self.model:GetByKey("SubTab")
  self.view:ShowCloudServerRoomUI(subTabType)
  local language = get_game_lang()
  if subTabType == 1 then
    EnterSurviveGameInfo.StatisticsData.MultiGameLabel = 9
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "-", "view")
  elseif subTabType == 2 then
    EnterSurviveGameInfo.StatisticsData.MultiGameLabel = 10
  elseif subTabType == 3 then
    EnterSurviveGameInfo.StatisticsData.MultiGameLabel = 8
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "-", "view")
  end
  statisticsGameEventNew(9500, EnterSurviveGameInfo.StatisticsData.MultiGameLabel, 0, language)
  if self.model:GetByKey("SubTab") == 1 then
    self.view:HideCloudServerRoomUI()
    AccountManager:clearRoomList()
    AccountManager:clearNearbyRoomList()
    CancelAllDownloadingThumbnails()
    threadpool:work(function()
      if GetRoomFrameUseRecently() then
        self:RefreshMapCollect()
      else
        self:RefreshRoomCollect()
      end
    end)
  elseif self.model:GetByKey("SubTab") == 2 then
    self:ReqCloudServerRoom(1, 0)
  elseif self.model:GetByKey("SubTab") == 3 then
    self.view:HideCloudServerUI()
    self:RefreshMyRecentlyOpenedWorld()
  end
end

function CloudServerLobbyCtrl:ReqCollectTagInfo()
  if self.model:GetTagIsFinished() then
    return
  end
  local param = {
    page = self.model:GetTagPage(),
    size = self.model:GetTagSize()
  }
  
  local function callback(ret, page)
    if ret and CheckHttpRpcRet(ret) and ret.code == ErrorCode.OK then
      self.model:SetCollectTagsData(ret.data)
      self:ReqTagRoomInfo(ret.data)
      self:ReqCollectTagInfo()
    end
  end
  
  GetInst("MapBindTagsInterface"):ReqGetCollectTagList(param, callback)
end

function CloudServerLobbyCtrl:ReqTagRoomInfo(data)
  local maplist = {}
  for i, v in ipairs(data) do
    table.insert(maplist, v.map_id)
  end
  threadpool:work(function()
    local maps = GetInst("NSearchPlatformService"):SyncReqMapInfo(maplist, nil, true, true) or {}
    self.model:SetTagMapInfo(maps)
    self.view:RefreshTagCollectList(self.model:GetCollectTagsData())
  end)
end

function CloudServerLobbyCtrl:ReqCloudServerRoom(type, uin, refreshBat)
  CancelAllDownloadingThumbnails()
  if type == 1 then
    uin = AccountManager:getUin()
    if uin < 1000 then
      uin = get_default_uin()
    end
  end
  
  local function callback(ret, userdata)
    self:RespCloudServerRoom(ret, userdata, refreshBat)
  end
  
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getUinRoomListExt&op_uin=" .. uin .. "&" .. http_getS1Map()
    local userdata = {reqtype = type}
    ns_http.func.rpc(url, callback, userdata, nil, true)
  end
end

function CloudServerLobbyCtrl:RespCloudServerRoom(result, userdata, refreshBat)
  print("RespCloudServerRoom", result)
  print("RespCloudServerRoom", userdata)
  if result and result.ret and result.ret == 0 then
    local t_roomlist = {}
    if userdata.reqtype == 2 then
      for _, v in pairs(result.data) do
        if v.wid ~= nil and 0 < v.wid then
          table.insert(t_roomlist, v)
        end
      end
    else
      t_roomlist = result.data
    end
    self.model:SetByKey("MyServerList", t_roomlist)
    self.view:ShowMyCloudServerRoom(t_roomlist, self.model:GetByKey("SubTab"))
    self.view:InitListViewFrame(not refreshBat)
    AllRoomManager:ClearAllRooms()
    AllRoomManager:UpdateCSRooms(t_roomlist)
    if refreshBat then
      self:CloudServerBatProBtn_OnClick(true)
    end
  else
    ns_error_msg.show(result, 3)
  end
end

function CloudServerLobbyCtrl:CloudServerLobbySearchOnClick()
  local uin = getLongUin(tonumber(getglobal("CloudServerLobbySearchEdit"):GetText()))
  if uin == nil then
    ShowGameTips(GetS(145), 3)
    return
  end
end

function CloudServerLobbyCtrl:EnterMyRoom(btnid, roomType)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    return
  end
  local parent, key, roomid, index
  if btnid then
    if roomType == 1 then
      local cellindex = self:GetCellIndexByDataIndex(btnid)
      if cellindex == -1 then
        return
      end
      parent = self.view:GetMyPartCellAtIndex(cellindex)
    elseif roomType == 2 then
      parent = getglobal("CloudServerLobbyServerListBtn" .. btnid)
    elseif roomType == 3 then
      parent = getglobal("CloudServerLobbyServerMapBox2Btn" .. btnid)
    end
  else
    parent = this:GetParentFrame()
  end
  key = parent:GetClientString()
  roomid = parent:GetClientUserData(0)
  local curVersion = GetClientInfo():GetClientVersion()
  print("CloudServerLobbyCtrl:EnterMyRoom", key)
  if key == "CollectNormalRoom" then
    for i = 1, #AllRoomManager.RoomsCache do
      if AllRoomManager.RoomsCache[i].roomid == roomid and AllRoomManager.RoomsCache[i].type == AllRoomManager.RoomType.Normal then
        AllRoomManager.CurrentChooseRoomIdx = i
      end
    end
    local roomDesc = CSCollectRoom:GetNormalRoomList()[roomid]
    if roomDesc then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra then
        local myVer = math.floor(curVersion / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
        if myVer ~= roomVer then
          if ShowUploadVersionMsg and myVer < roomVer then
            ShowUploadVersionMsg()
          else
            ShowGameTips(GetS(572), 3)
          end
          return
        end
      end
      local cardName = "MINI_MUTIPLAYERLOBBY_MYREC_1"
      if key == "CollectNormalRoom" then
        cardName = "MINI_MUTIPLAYERLOBBY_MYFAR_1"
      end
      local cid = "0"
      if roomDesc and roomDesc.fromowid and 0 < roomDesc.fromowid then
        cid = tostring(roomDesc.fromowid)
      elseif roomDesc and roomDesc.map_type then
        cid = roomDesc.map_type
      elseif roomDesc and roomDesc.owid and 0 < roomDesc.owid then
        cid = tostring(roomDesc.owid)
      elseif roomDesc and roomDesc.wid and 0 < roomDesc.wid then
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
      local addTb = {
        sceneid = "10",
        cardid = cardName,
        compid = "JoinButton",
        cid = cid,
        standby1 = "1" .. roomType,
        standby2 = roomName,
        slot = roomid
      }
      InsertStandReportGameJoinParamArg(addTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam("10", cardName, "JoinButton")
      GetInst("ReportGameDataManager"):SetCId(cid)
      GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(roomName)
      GetInst("ReportGameDataManager"):SetJoinSlot(roomid)
      standReportEvent("10", cardName, "JoinButton", "click", addTb)
      CurChooseRoomIdx = roomid
      JoinRoom()
      setCurInRoomName(this:GetClientString())
    end
  else
    index = roomid
    for i = 1, #AllRoomManager.RoomsCache do
      if AllRoomManager.RoomsCache[i].roomid == index and AllRoomManager.RoomsCache[i].type == AllRoomManager.RoomType.CloudServer then
        AllRoomManager.CurrentChooseRoomIdx = i
      end
    end
    local cardName = "-"
    local roomtype = parent:GetClientUserData(1)
    local roomInfo
    if roomtype == self.define.CSRoomType.MyCSRoom then
      roomInfo = self:getCloudServerInfo(key)
    elseif roomtype == self.define.CSRoomType.CollectCSRoom then
      roomInfo = CSCollectRoom:GetCSCollectRoomInfo(key)
      cardName = "MINI_MUTIPLAYERLOBBY_MYFAR_1"
    elseif roomtype == self.define.CSRoomType.RecentlyCSRoom then
      roomInfo = self:getRecentlyCSRoomInfo(key)
      cardName = "MINI_MUTIPLAYERLOBBY_MYREC_1"
    else
      return
    end
    if roomInfo == nil then
      return
    end
    local uin, _ = getRoomUinAndRoomID(key)
    if roomInfo.wid and 0 < roomInfo.wid and IsCSRoomViolation(roomInfo.open_svr) and ns_playercenter.func.IsPlayerRentSup() then
      local lefttime = roomInfo.expire_time - getServerTime()
      if lefttime < 0 then
        ShowGameTips(GetS(9590))
        return
      end
      RentPermitCtrl:SetRentRoomInfo(roomInfo)
      if roomInfo.password then
        if roomInfo.password == 1 then
          self:ReqRoomCloudServerAuthority(uin, roomid, roomInfo)
        elseif roomInfo.password == "" then
          self:ReqCloudServerEnterRoom(roomInfo, "")
        else
          self:ReqCloudServerEnterRoom(roomInfo, roomInfo.password)
        end
      else
        self:ReqCloudServerEnterRoom(roomInfo, "")
      end
      setCurInRoomName(this:GetClientString())
      return
    end
    local myVer = math.floor(curVersion / 256)
    local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomInfo.ver) / 256)
    if myVer ~= roomVer then
      ShowGameTips(GetS(572), 3)
      return
    end
    if roomInfo.map_passcard_et and 0 < roomInfo.map_passcard_et and roomInfo.map_passcard_et < getServerTime() then
      MessageBox(4, GetS(9800))
      return
    end
    if roomInfo.wid and 0 < roomInfo.wid then
      if uin == AccountManager:getUin() and IsCSRoomViolation(roomInfo.open_svr) then
        if roomInfo.appeal then
          ShowGameTipsWithoutFilter(GetS(9786))
          return
        end
        local key = roomInfo._k_
        local haveChecked = getkv("cshaveChecked_" .. key)
        if not haveChecked then
          MessageBox(31, GetS(9780), function(btn)
            if btn == "right" then
              setkv("cshaveChecked_" .. key, true)
              local index = AllRoomManager.CurrentChooseRoomIdx
              self:RefreshPartCellViolationRef(index)
            end
          end)
          return
        end
      end
      local lefttime = roomInfo.expire_time - getServerTime()
      if roomInfo.stat == 0 then
        if lefttime <= 0 then
          if uin ~= AccountManager:getUin() then
            return ShowGameTips(GetS(9590), 3)
          else
            return ShowGameTips(GetS(9591), 3)
          end
        else
          return ShowGameTips(GetS(9546), 3)
        end
      elseif roomInfo.maintain == 1 and uin ~= AccountManager:getUin() then
        return ShowGameTips(GetS(9547), 3)
      end
      RentPermitCtrl:SetRentRoomInfo(roomInfo)
      if roomInfo.password then
        if roomInfo.password == 1 then
          self:ReqRoomCloudServerAuthority(uin, roomid, roomInfo)
        elseif roomInfo.password == "" then
          self:ReqCloudServerEnterRoom(roomInfo, "")
        else
          self:ReqCloudServerEnterRoom(roomInfo, roomInfo.password)
        end
      else
        self:ReqCloudServerEnterRoom(roomInfo, "")
      end
      setCurInRoomName(this:GetClientString())
      local addTb = {
        sceneid = "10",
        cardid = cardName,
        compid = "JoinButton"
      }
      InsertStandReportGameJoinParamArg(addTb)
      GetInst("ReportGameDataManager"):NewGameJoinParam("10", cardName, "JoinButton")
      standReportEvent("10", cardName, "JoinButton", "click", addTb)
    else
      local param = {
        roomid = parent:GetClientUserData(0)
      }
      GetInst("UIManager"):Open("CloudServerCreateRoom", param)
      setCurInRoomName("")
    end
  end
end

function CloudServerLobbyCtrl:ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=checkPW&room_uin=" .. roomuin .. "&room_id=" .. roomid .. "&" .. http_getS1Map()
    print("CloudServerLobbyCtrl:ReqRoomCloudServerAuthority", roomuin, url)
    local userdata = {
      roomuin = roomuin,
      roomid = roomid,
      roomInfo = roomInfo
    }
    
    local function callback(ret, userdata)
      RespRoomCloudServerAuthority(ret, userdata)
    end
    
    ns_http.func.rpc(url, callback, userdata, nil, true)
  end
end

function CloudServerLobbyCtrl:RespRoomCloudServerAuthority(ret, userdata)
  if ret and ret.ret then
    if ret.ret == 0 then
      local password = ret.pw == nil and "" or ret.pw
      self:ReqCloudServerEnterRoom(userdata.roomInfo, password)
    elseif ret.ret == 2 then
      getglobal("CloudServerPassWordFramePasswordEdit"):Clear()
      getglobal("CloudServerPassWordFrameTitleFrameName"):SetText(GetS(582))
      getglobal("CloudServerPassWordFrame"):Show()
      getglobal("CloudServerPassWordFrame"):SetClientString(userdata.roomuin .. "_" .. userdata.roomid)
    end
  end
end

function CloudServerLobbyCtrl:ReqCloudServerEnterRoom(roomInfo, password)
  local serverid = roomInfo._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  print("CloudServerLobbyCtrl:ReqCloudServerEnterRoom", roomInfo)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    if self.isEntering == true then
      print("CloudServerLobbyCtrl:ReqCloudServerEnterRoom isEntering")
      return
    end
    local url = rent_server .. "/miniw/rent_server?act=enter_room&room_uin=" .. uin .. "&room_id=" .. roomid .. "&password=" .. password .. "&" .. http_getS1Map()
    local userdata = {
      key = serverid,
      roomDesc = roomInfo,
      password = password
    }
    
    local function callback(ret, userdata)
      self:RespCloudServerEnterRoom(ret, userdata)
    end
    
    self.isEntering = true
    ns_http.func.rpc(url, callback, userdata, nil, true)
  end
end

function CloudServerLobbyCtrl:RespCloudServerEnterRoom(result, userdata)
  print("RespCloudServerEnterRoom result=", result)
  print("RespCloudServerEnterRoom userdata=", userdata)
  if result and result.ret and result.ret == 0 then
    local roomDesc = userdata.roomDesc
    local auth = result.room_auth == nil and "" or result.room_auth
    AccountManager:setCloudServerAuth(auth)
    if roomDesc then
      roomDesc.ip = result.room_info.ip
      roomDesc.port = result.runtime.port or 0
      roomDesc.player_count = result.runtime.player_count
      print("RespCloudServerEnterRoom roomDesc=", roomDesc)
      if roomDesc.port == 0 then
        self.isEntering = false
        return ShowGameTips(GetS(12312))
      end
      if (roomDesc.roomMods == nil or roomDesc.roomMods == "") and result.room_info.roomMods then
        roomDesc.roomMods = result.room_info.roomMods
        print("RespCloudServerEnterRoom roomMods:", roomDesc.roomMods)
      end
      if (roomDesc.roomUILibs == nil or roomDesc.roomUILibs == "") and result.room_info.roomUILibs then
        roomDesc.roomUILibs = result.room_info.roomUILibs
      end
      if (roomDesc.roomAudioConfig == nil or roomDesc.roomAudioConfig == "") and result.room_info.roomAudioConfig then
        roomDesc.roomAudioConfig = result.room_info.roomAudioConfig
      end
      if (roomDesc.roomTranslate == nil or roomDesc.roomTranslate == "") and result.room_info.roomTranslate then
        roomDesc.roomTranslate = result.room_info.roomTranslate
      end
      AccountManager:addRentHostAddress(userdata.key, roomDesc.ip, roomDesc.port)
      SetCloudRoomModInfo(roomDesc)
      local player_max = result.runtime and result.runtime.player_max and result.runtime.player_max or 40
      if AccountManager:requestConnectRentWorld(result.room_info.room_uin, userdata.password, 0, player_max, 0, userdata.key) then
        ShowLoadLoopFrame(true, "file:CloudServerLobbyCtrl -- func:RespCloudServerEnterRoom")
        if mComeBackInlineState ~= 0 then
          StatisticComeBackFastIn(AllRoomManager.RoomType.CloudServer, roomDesc, 9)
        end
      else
        ShowGameTips(GetS(573), 3)
        self.isEntering = false
        return
      end
    end
  elseif result and result.msg == "error_expire_time" then
    ShowGameTips(GetS(9590) .. ":0", 3)
  elseif result and result.msg == "start_interval_limit" then
    ShowGameTips(GetS(9764), 3)
  elseif result and result.msg == "passcard_expire_time" then
    MessageBox(4, GetS(9800))
  elseif result and result.ret and result.ret == 10 then
    ShowGameTips(GetS(9807), 3)
  else
    ns_error_msg.show(result, 3)
  end
  self.isEntering = false
end

function CloudServerLobbyCtrl:CloudServerBuyBtn_OnClick()
  print("CloudServerBuyBtn_OnClick")
  local buyHttp = getCloudBuyHttp()
  if buyHttp then
    open_http_link(buyHttp)
  end
end

function CloudServerLobbyCtrl:RoomSetBtn_OnClick()
  local managerframe = getglobal("CloudServerManagerIn")
  local managerOperate = getglobal("CloudServerManagerInOperate")
  if managerframe:IsShown() then
    managerframe:Hide()
  else
    local parent = this:GetParentFrame()
    local key = parent:GetClientString()
    local uin, roomid = getRoomUinAndRoomID(key)
    if uin == AccountManager:getUin() then
      local roominfo = self:getCloudServerInfo(key)
      if roominfo and IsCSRoomViolation(roominfo.open_svr) then
        if roominfo.appeal then
          ShowGameTipsWithoutFilter(GetS(9786))
          return
        else
          local haveChecked = getkv("cshaveChecked_" .. key)
          if not haveChecked then
            MessageBox(31, GetS(9780), function(btn)
              if btn == "right" then
                setkv("cshaveChecked_" .. key, true)
                local index = self:GetDataIndexByCellIndex(parent:GetClientID())
                self:RefreshPartCellViolationRef(index)
              end
            end)
            return
          end
        end
      end
      managerframe:Show()
      managerOperate:SetPoint("topright", this:GetName(), "topleft", -3, -40)
      managerOperate:SetClientString(key)
      managerOperate:SetClientID(roomid)
      local index = self:GetDataIndexByCellIndex(parent:GetClientID())
      managerOperate:SetClientUserData(0, index)
      self.view:UpdateManagerInOperate(roominfo.wid)
    end
  end
end

function CloudServerLobbyCtrl:RoomAppeal(index, key)
  if not index or not key then
    return
  end
  local uin, roomid = getRoomUinAndRoomID(key)
  if uin ~= AccountManager:getUin() then
    return
  end
  local roomDesc
  if self.model:GetByKey("SubTab") == 1 then
    roomDesc = CSCollectRoom:GetCSCollectRoomInfo(key)
  elseif self.model:GetByKey("SubTab") == 2 then
    local serverlist = self.model:GetByKey("MyServerList")
    for i, v in ipairs(serverlist) do
      if v._k_ == key then
        roomDesc = serverlist[i]
        break
      end
    end
  end
  if not roomDesc then
    return
  end
  if IsCSRoomViolation(roomDesc.open_svr) then
    if roomDesc.appeal then
      ShowGameTipsWithoutFilter(GetS(9786))
    else
      local function cbRefreshFunc()
        self:ShowCloudServer()
      end
      
      local haveChecked = getkv("cshaveChecked_" .. key)
      if haveChecked then
        local lefttime = roomDesc.expire_time - getServerTime()
        GetInst("UIManager"):Open("CloudServerAppeal", {
          roomId = roomid,
          leftTime = lefttime,
          callbackFunc = cbRefreshFunc
        })
      else
        MessageBox(31, GetS(9780), function(btn)
          if btn == "right" then
            setkv("cshaveChecked_" .. key, true)
            self:RefreshPartCellViolationRef(self:GetDataIndexByCellIndex(index))
          end
        end)
      end
    end
  end
end

function CloudServerLobbyCtrl:RoomAppealBtn_OnClick()
  local parent = this:GetParentFrame()
  local key = parent:GetClientString()
  local index = parent:GetClientID()
  self:RoomAppeal(index, key)
end

function CloudServerLobbyCtrl:RoomMapAppealBtn_OnClick()
end

function CloudServerLobbyCtrl:CloudServerManagerInTypeTemplateOnClick()
  local id = this:GetClientID()
  local parent = this:GetParentFrame()
  getglobal("CloudServerManagerIn"):Hide()
  local key = parent:GetClientString()
  local info = self:getCloudServerInfo(key)
  local haveChecked = getkv("cshaveChecked_" .. key)
  if id == 16 then
    if info and if_can_buy_rent_server() then
      local expiretime = info.expire_time
      local roomtype = info.room_type
      local param = {
        roomid = parent:GetClientID(),
        roomtype = roomtype,
        expiretime = expiretime,
        key = key,
        playercount = info.player_count == nil and 0 or info.player_count,
        stat = info.stat == nil and 1 or info.stat,
        wid = info.wid == nil and 0 or info.wid,
        auto_pay = info.auto_pay or 0
      }
      GetInst("UIManager"):Open("CloudServerUpgrade", param)
    end
  elseif id == 15 then
    MessageBox(31, GetS(9597))
    self.model:SetByKey("ResetRoom", key)
    getglobal("MessageBoxFrame"):SetClientString("CloudServerReset")
  else
    local index = parent:GetClientUserData(0)
    CloudServerRoomAuthorityMgr:ShowManagementView(parent:GetClientID(), id, key, false, self:getCloudServerInfo(key), index)
  end
end

function CloudServerLobbyCtrl:getCloudServerInfo(key)
  local serverlist = self.model:GetByKey("MyServerList")
  for _, v in ipairs(serverlist) do
    if v._k_ == key and key ~= "" then
      return v
    end
  end
  return nil
end

function CloudServerLobbyCtrl:setCloudServerInfo(key, data)
  local serverlist = self.model:GetByKey("MyServerList")
  for k, v in ipairs(serverlist) do
    if v._k_ == key and key ~= "" then
      serverlist[k] = data
      self.model:SetByKey("MyServerList", serverlist)
    end
  end
end

function CloudServerLobbyCtrl:getRecentlyCSRoomInfo(key)
  print("getRecentlyCSRoomInfo", key)
  local serverlist = self.model:GetByKey("RecentCSRoomInfo")
  for _, v in ipairs(serverlist) do
    if v._k_ == key and key ~= "" then
      return v
    end
  end
  return nil
end

function CloudServerLobbyCtrl:getAllServerlist()
  return self.model:GetByKey("MyServerList")
end

function CloudServerLobbyCtrl:getCloudServerInfoByRoomid(roomid)
  local serverlist = self.model:GetByKey("MyServerList")
  for _, v in ipairs(serverlist) do
    local key = v._k_
    local endpos = string.find(key, "_")
    local room_id = tonumber(string.sub(key, endpos + 1))
    if room_id == roomid then
      return v
    end
  end
  return nil
end

function CloudServerLobbyCtrl:CloudServerResetCancel()
  print("CloudServerLobbyCtrl:CloudServerResetCancel()")
  self.model:SetByKey("ResetRoom", "")
end

function CloudServerLobbyCtrl:CloudServerResetConfirm()
  print("CloudServerLobbyCtrl:CloudServerResetConfirm()")
  local roomDesc = self:getCloudServerInfo(self.model:GetByKey("ResetRoom"))
  if roomDesc then
    local serverid = roomDesc._k_
    local endpos = string.find(serverid, "_")
    local uin = tonumber(string.sub(serverid, 1, endpos - 1))
    if uin ~= AccountManager:getUin() then
      return ShowGameTips(GetS(9316))
    end
    
    local function resetRoom()
      if not (serverid and endpos) or not roomDesc then
        return
      end
      local roomid = tonumber(string.sub(serverid, endpos + 1))
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=setting_room&op=cleanup_room&room_id=" .. roomid .. "&" .. http_getS1Map()
        
        local function callback_(ret)
          print("cleanup_room", ret)
          if ret and ret.ret == 0 then
            if roomDesc.fromowid and serverid then
              local worldid = "" .. roomDesc.fromowid .. "_" .. serverid
              local mapflage = "ExtremityTipsFrame_Space" .. "_" .. worldid
              setkv(mapflage, false)
            end
            self:ShowCloudServer()
          else
            ns_error_msg.show(ret, 3)
          end
        end
        
        ns_http.func.rpc(url, callback_, nil, nil, true)
      end
    end
    
    local stat = 0
    if GetInst("UIManager"):GetCtrl("CloudServerManagement") then
      stat = GetInst("UIManager"):GetCtrl("CloudServerManagement"):GetCloudServerStat()
    end
    if roomDesc.stat == 2 or stat == 2 then
      if 1 > AccountManager:getSvrTime() - self.define.refreshRoomTime then
        return ShowGameTips(GetS(9749))
      end
      self.define.refreshRoomTime = AccountManager:getSvrTime()
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local function callback(ret)
          if ret and ret.ret == 0 and next(ret.list) ~= nil then
            local roominfo = ret.list[1]
            
            if roominfo and roominfo.op_stat then
              return ShowGameTips(GetS(9749))
            else
              resetRoom()
            end
          end
        end
        
        local url = rent_server .. "/miniw/rent_server?act=getRoomByList&list=" .. serverid .. "&" .. http_getS1Map()
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    else
      resetRoom()
    end
  end
end

function CloudServerLobbyCtrl:uploadRentMap(mapindex, roomid, friendallow, whitelistallow, password, roomname, roomDesc, modUuids, extraData, roomids)
  local worldInfo = AccountManager:getMyWorldList():getWorldDesc(mapindex - 1)
  print("uploadRentMap", worldInfo, roomid, roomids)
  local wid_ = worldInfo.worldid
  local room_id_ = roomid or roomids[1]
  local path_ = "data/w" .. wid_ .. "/wdesc.fb"
  if not gFunc_isStdioFileExist(path_) then
    Log("error file not exist: " .. path_)
    return 1
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=upload_pre_rent&room_id=" .. room_id_ .. "&worldid=" .. wid_ .. "&" .. http_getS1Map()
    
    local function callback_(ret, userdata)
      HideLoadLoopFrame2()
      if type(ret) == "table" then
        if ret.ret == 0 and ret.url then
          threadpool:work(function()
            self:uploadRentMap_uploading(ret.url, userdata)
          end)
        else
          ns_error_msg.show(ret, 3)
        end
      end
    end
    
    local userdata = {
      wid = wid_,
      mapindex = mapindex,
      friendallow = friendallow,
      whitelistallow = whitelistallow,
      password = password,
      roomid = roomid,
      roomname = roomname,
      roomDesc = roomDesc,
      modUuids = modUuids,
      extraData = extraData,
      roomids = roomids
    }
    ns_http.func.rpc(url, callback_, userdata, nil, true)
    ShowLoadLoopFrame2(true, "auto")
  end
end

function CloudServerLobbyCtrl:uploadRentMap_uploading(url_, userdata)
  Log("uploadRentMap_uploading")
  local wid_ = userdata.wid
  local dir_ = "data/w" .. wid_
  local des_file_ = "data/w" .. wid_ .. "/upload.zip"
  if CSOWorld.zipStdioDir2File then
    local ret_ = CSOWorld:zipStdioDir2File(dir_, des_file_)
    if ret_ ~= 0 then
      Log("zipStdioDir2File fail")
      return ret_
    end
  else
    Log("no zipStdioDir")
    return 99
  end
  if not gFunc_isStdioFileExist(des_file_) then
    Log("error zip-file not exist: " .. des_file_)
    return 2
  end
  if userdata.roomid then
    local roomDesc
    
    local function callback_up_(ret1_, ret2_, userdata)
      print("upload_md5_file, callback_up_=", ret1_, ret2_)
      if ret2_ == "progress" then
        self:ShowMyCSRoomByRoomDesc(userdata.extraData.btnIndex, getglobal(userdata.extraData.btnName), roomDesc, true)
        self:UpdateUploadProgressBar(userdata.extraData.btnIndex, ret1_)
      elseif ret1_ == 200 then
        self:ShowMyCSRoomByRoomDesc(userdata.extraData.btnIndex, getglobal(userdata.extraData.btnName), roomDesc, true)
        self:UpdateUploadProgressBar(userdata.extraData.btnIndex, ret1_)
        if roomDesc ~= nil then
          roomDesc.wid = userdata.wid
        end
        if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
          self:uploadRentMap_setUploadRet(userdata.wid, userdata.roomid, ret2_, userdata)
        else
        end
      end
    end
    
    roomDesc = self:getCloudServerInfoByRoomid(userdata.roomid)
    if roomDesc then
      roomDesc.room_name = userdata.roomname
      roomDesc.room_memo = userdata.roomDesc
      roomDesc.wid = userdata.wid
      local extraData = userdata.extraData
      if extraData.createtype and extraData.createtype == 1 then
        extraData.btnIndex = #self.model:GetByKey("MyServerList")
      end
      if extraData.btnIndex then
        self:ShowMyCSRoomByRoomDesc(extraData.btnIndex, getglobal(extraData.btnName), roomDesc, true)
        self:UpdateUploadProgressBar(extraData.btnIndex, 5)
      end
      ns_http.func.upload_md5_file(des_file_, url_, callback_up_, userdata)
    end
  elseif userdata.roomids then
    local function callback_up_(ret1_, ret2_, userdata)
      print("upload_md5_file, callback_up_=", ret1_, ret2_)
      
      if ret2_ == "progress" then
      elseif ret1_ == 200 then
        HideLoadLoopFrame2()
        if type(ret2_) == "string" and string.sub(ret2_, 1, 3) == "ok:" then
          self:uploadRentMapMul_setUploadRet(userdata.wid, userdata.roomids, ret2_, userdata)
        end
      else
        HideLoadLoopFrame2()
      end
    end
    
    ShowLoadLoopFrame2(true, "auto")
    ns_http.func.upload_md5_file(des_file_, url_, callback_up_, userdata)
  end
  return 0
end

function CloudServerLobbyCtrl:uploadRentMapMul_setUploadRet(wid_, roomids, ret_token_, userdata)
  local des_file_ = "data/w" .. wid_ .. "/upload.zip"
  local md5_ = gFunc_getBigFileMd5(des_file_)
  if not md5_ or not (10 < #md5_) then
    print("uploadRentMapMul_setUploadRet md5 error")
    return 1
  end
  local ret_token_ = string_trim(string.sub(ret_token_, 4, #ret_token_))
  local worldInfo = AccountManager:getMyWorldList():getWorldDesc(userdata.mapindex - 1)
  if worldInfo then
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local gameLabel = worldInfo.gameLabel
      if gameLabel == 0 then
        gameLabel = GetLabel2Owtype(worldInfo.worldtype)
      end
      local room_list = ""
      for _, roomid in ipairs(roomids) do
        if room_list == "" then
          room_list = room_list .. roomid
        else
          room_list = room_list .. "," .. roomid
        end
      end
      local url = rent_server .. "/miniw/rent_server?act=multi_upload_rent_ret&room_list=" .. room_list .. "&room_id=" .. roomids[1] .. "&md5=" .. md5_ .. "&worldid=" .. userdata.wid .. "&fromowid=" .. (0 < worldInfo.fromowid and worldInfo.fromowid or wid_) .. "&label=" .. gameLabel .. "&worldtype=" .. worldInfo.worldtype .. "&room_name=" .. userdata.roomname .. "&room_memo=" .. userdata.roomDesc .. "&password=" .. userdata.password .. "&auth_friend=" .. (userdata.friendallow and 1 or 0) .. "&auth_white_list=" .. (userdata.whitelistallow and 1 or 0) .. "&czb_uuid=" .. userdata.modUuids .. "&" .. ret_token_ .. "&" .. http_getS1Map()
      print("uploadRentMapMul_setUploadRet", url)
      
      local function call_back_(ret_, userdata_)
        HideLoadLoopFrame2()
        self:checkBatUploadResult(ret_, userdata_)
      end
      
      local userdata = {
        roomids = roomids,
        room_list = room_list,
        ret_token_ = ret_token_
      }
      ShowLoadLoopFrame2(true, "auto")
      ns_http.func.rpc(url, call_back_, userdata, nil, true)
    end
  end
end

function CloudServerLobbyCtrl:uploadRentMap_setUploadRet(wid_, room_id_, ret_token_, userdata)
  local des_file_ = "data/w" .. wid_ .. "/upload.zip"
  local md5_ = gFunc_getBigFileMd5(des_file_)
  if not md5_ or not (10 < #md5_) then
    print("uploadRentMap_setUploadRet md5 error")
    return 1
  end
  local ret_token_ = string_trim(string.sub(ret_token_, 4, #ret_token_))
  local worldInfo = AccountManager:getMyWorldList():getWorldDesc(userdata.mapindex - 1)
  if worldInfo then
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local gameLabel = worldInfo.gameLabel
      if gameLabel == 0 then
        gameLabel = GetLabel2Owtype(worldInfo.worldtype)
      end
      local url = rent_server .. "/miniw/rent_server?act=upload_rent_ret&room_id=" .. room_id_ .. "&md5=" .. md5_ .. "&worldid=" .. userdata.wid .. "&fromowid=" .. (0 < worldInfo.fromowid and worldInfo.fromowid or wid_) .. "&label=" .. gameLabel .. "&worldtype=" .. worldInfo.worldtype .. "&room_name=" .. userdata.roomname .. "&room_memo=" .. userdata.roomDesc .. "&password=" .. userdata.password .. "&auth_friend=" .. (userdata.friendallow and 1 or 0) .. "&auth_white_list=" .. (userdata.whitelistallow and 1 or 0) .. "&czb_uuid=" .. userdata.modUuids .. "&" .. ret_token_ .. "&" .. http_getS1Map()
      print("uploadRentMap_setUploadRet", url)
      
      local function messagebox_callback(btn, userdata_)
        if btn == "right" and rent_server then
          local url = rent_server .. "/miniw/rent_server?act=setting_room&op=info&room_id=" .. userdata_.roomid .. "&stat=1&start=1" .. "&" .. http_getS1Map()
          
          local function callback_(result)
            print("op=info", result)
            if result and result.ret == 0 then
              self:ShowCloudServer()
            end
          end
          
          ns_http.func.rpc(url, callback_, nil, nil, true)
        end
      end
      
      local function call_back_(ret_, userdata_)
        print("uploadRentMap_setUploadRet: call_back_", ret_)
        if ret_ and ret_.ret and ret_.ret == 0 then
          local info = self:getCloudServerInfoByRoomid(userdata_.roomid)
          if not info or not IsCSRoomViolation(info.open_svr) then
            MessageBox(31, GetS(9548), messagebox_callback, userdata_)
          end
          if self.model:GetByKey("SubTab") == 2 then
            self:ReqCloudServerRoom(1, 0)
          end
        end
      end
      
      local userdata = {roomid = room_id_}
      ns_http.func.rpc(url, call_back_, userdata, nil, true)
    end
  end
end

function CloudServerLobbyCtrl:CloudServerPasswordEdit_OnEnterPressed()
  SetCurEditBox(nil)
  self:CloudServerPassWordFrameEnterBtn_OnClick()
end

function CloudServerLobbyCtrl:CloudServerPassWordFrameEnterBtn_OnClick()
  local key = getglobal("CloudServerPassWordFrame"):GetClientString()
  local roomDesc = self:getCloudServerInfo(key)
  if roomDesc == nil then
    roomDesc = CSCollectRoom:GetCSCollectRoomInfo(key)
  end
  if roomDesc == nil then
    roomDesc = self:getRecentlyCSRoomInfo(key)
  end
  if roomDesc == nil then
    return
  end
  local password = getglobal("CloudServerPassWordFramePasswordEdit"):GetText()
  self:ReqCloudServerEnterRoom(roomDesc, password)
  getglobal("CloudServerPassWordFrame"):Hide()
end

function CloudServerLobbyCtrl:UpdateCollectCSRoom()
  if self.model:GetByKey("SubTab") ~= 1 then
    return
  end
  self.view:UpdateCollectCSRoom()
  self.view:UpdateRoomPlane()
end

function CloudServerLobbyCtrl:CSRoomTimeBtn_OnClick()
  local parent = this:GetParentFrame()
  local key = parent:GetClientString()
  if key ~= "CollectNormalRoom" and key ~= "RecentlyOpendMapNormalRoom" then
    local roomtype = parent:GetClientUserData(1)
    local roomInfo
    if roomtype == self.define.CSRoomType.MyCSRoom then
      roomInfo = self:getCloudServerInfo(key)
    elseif roomtype == self.define.CSRoomType.CollectCSRoom then
      roomInfo = CSCollectRoom:GetCSCollectRoomInfo(key)
    else
      return
    end
    local uin, roomid = getRoomUinAndRoomID(key)
    if roomInfo then
      if roomInfo.expire_time then
        local lefttime = roomInfo.expire_time - getServerTime()
        if lefttime <= 0 then
          if if_can_buy_rent_server() then
            local expiretime = roomInfo.expire_time
            local roomtype = roomInfo.room_type
            local param = {
              roomid = roomid,
              roomtype = roomtype,
              expiretime = expiretime,
              key = key,
              playercount = roomInfo.player_count == nil and 0 or roomInfo.player_count,
              stat = roomInfo.stat == nil and 1 or roomInfo.stat,
              wid = roomInfo.wid == nil and 0 or roomInfo.wid,
              auto_pay = roomInfo.auto_pay or 0
            }
            GetInst("UIManager"):Open("CloudServerUpgrade", param)
          end
          ShowGameTips(GetS(9591))
        else
          ShowGameTips(GetS(9626, ConvertTimeToUnitFormat(lefttime, 5, 2)))
        end
      end
    else
      return
    end
  end
end

function CloudServerLobbyCtrl:RefreshMyRecentlyOpenedWorld()
  local thisSelf = self
  threadpool:work(function()
    thisSelf.view:RefreshRecentlyMapUI(thisSelf.model:SyncRefreshMyRecentlyOpenedWorldList())
  end)
end

function CloudServerLobbyCtrl:CloudServerVersionUpgradeBtn_OnClick()
  if self.model:GetByKey("CSMaxVersion") == "0.0.0" then
    threadpool:work(function()
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=get_ver_now&" .. http_getS1Map()
        
        local function callback(ret)
          self:RespGetCSMaxVersion(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  else
    self:OpenCSVersionUpgradeFrame()
  end
end

function CloudServerLobbyCtrl:RespGetCSMaxVersion(ret)
  if ret and ret.ret == 0 then
    self.model:SetByKey("CSMaxVersion", ret.ver_now)
    self:OpenCSVersionUpgradeFrame()
  else
  end
end

function CloudServerLobbyCtrl:OpenCSVersionUpgradeFrame()
  local curmax_version = self.model:GetByKey("CSMaxVersion")
  local currenttime = getServerTime()
  local rooms = {}
  local myserverlist = self.model:GetByKey("MyServerList")
  for i = 1, #myserverlist do
    local myserver = myserverlist[i]
    print("CloudServerVersionUpgradeBtn_OnClick")
    print(myserver)
    if myserver.wid and myserver.wid > 0 and currenttime < myserver.expire_time and 0 > CompareRoomVersion(myserver.ver, curmax_version, 2) then
      local oneroom = {
        thumbnail = myserver.thumbnail,
        roomname = myserver.room_name,
        version = myserver.ver,
        key = myserver._k_,
        state = myserver.stat == nil and 0 or myserver.stat,
        maintain = myserver.maintain == nil and 0 or myserver.maintain,
        player_count = myserver.player_count == nil and 0 or myserver.player_count,
        player_max = myserver.player_max == nil and 0 or myserver.player_max,
        op_stat = myserver.op_stat == nil and 0 or myserver.op_stat,
        auto_pay = myserver.auto_pay or 0
      }
      table.insert(rooms, oneroom)
    end
  end
  local params = {rooms = rooms, csmaxver = curmax_version}
  GetInst("UIManager"):Open("CSVersionUpgrade", params)
end

function CloudServerLobbyCtrl:CloudServerLobby_OnUpdate()
  self.view:OnUpdate()
end

function CloudServerLobbyCtrl:GetDataByCurrFilterIndex()
  local index = self.model:GetByKey("currFilterIndex")
  local myserverlist = self.model:GetByKey("MyServerList")
  local currenttime = getServerTime()
  local countTab = {
    total = #myserverlist,
    open = 0,
    close = 0,
    expire = 0
  }
  local list, indexTab = {}, {}
  if index == 1 then
    list = myserverlist
    for i, value in ipairs(myserverlist) do
      table.insert(indexTab, i)
    end
  elseif index == 2 then
    for i = 1, #myserverlist do
      local myserver = myserverlist[i]
      if currenttime < myserver.expire_time then
        if myserver.wid and 0 < myserver.wid then
          table.insert(list, myserver)
          table.insert(indexTab, i)
        end
        if myserver.stat == 1 then
          countTab.open = countTab.open + 1
        elseif myserver.stat == 0 then
          countTab.close = countTab.close + 1
        end
      elseif currenttime >= myserver.expire_time then
        countTab.expire = countTab.expire + 1
      end
    end
  elseif index == 3 then
    for i = 1, #myserverlist do
      local myserver = myserverlist[i]
      if currenttime < myserver.expire_time then
        if myserver.wid == nil or myserver.wid == 0 then
          table.insert(list, myserver)
          table.insert(indexTab, i)
        end
        if myserver.stat == 1 then
          countTab.open = countTab.open + 1
        elseif myserver.stat == 0 then
          countTab.close = countTab.close + 1
        end
      elseif currenttime >= myserver.expire_time then
        countTab.expire = countTab.expire + 1
      end
    end
  elseif index == 4 then
    for i = 1, #myserverlist do
      local myserver = myserverlist[i]
      if currenttime >= myserver.expire_time then
        table.insert(list, myserver)
        table.insert(indexTab, i)
        countTab.expire = countTab.expire + 1
      elseif myserver.stat == 1 then
        countTab.open = countTab.open + 1
      elseif myserver.stat == 0 then
        countTab.close = countTab.close + 1
      end
    end
  else
    list = myserverlist
    for i, value in ipairs(myserverlist) do
      table.insert(indexTab, i)
    end
  end
  self.model:SetByKey("indexTab", indexTab)
  return list, indexTab, countTab
end

function CloudServerLobbyCtrl:GetDataIndexByCellIndex(cellIndex)
  local _, indexTab = self:GetDataByCurrFilterIndex()
  for cellIndex_p_1, dataIndex in ipairs(indexTab) do
    if cellIndex_p_1 - 1 == cellIndex then
      return dataIndex
    end
  end
  return 0
end

function CloudServerLobbyCtrl:GetCellIndexByDataIndex(dataIndex)
  local _, indexTab = self:GetDataByCurrFilterIndex()
  for cellIndex_p_1, _dataIndex in ipairs(indexTab) do
    if _dataIndex == dataIndex then
      return cellIndex_p_1 - 1
    end
  end
  return -1
end

function CloudServerLobbyCtrl:UpdatePartCell(index)
  local myserverlist = self:GetDataByCurrFilterIndex()
  local cell = self.view:UpdatePartCell_UI(index, myserverlist, self.model:GetByKey("SubTab"))
  return cell
end

function CloudServerLobbyCtrl:GetPartCellCount()
  local myserverlist = self:GetDataByCurrFilterIndex()
  return #myserverlist
end

function CloudServerLobbyCtrl:GetPartCellSize(index)
  local colidx = math.mod(index, 2)
  return 10 + colidx * 533, 10, 523, 130
end

function CloudServerLobbyCtrl:RefreshPartCellViolationRef(index)
  if not index then
    return
  end
  local subTab = self.model:GetByKey("SubTab")
  if subTab == 1 then
    local roomDesc = CSCollectRoom.RoomInfoList[index]
    return self.view:RefreshViolationBtnRef(index, roomDesc)
  elseif subTab == 2 then
    return self:RefreshMyViolationBtnRef(index)
  end
end

function CloudServerLobbyCtrl:RefreshPartCellName(index)
  if not index then
    return
  end
  local subTab = self.model:GetByKey("SubTab")
  if subTab == 2 then
    return self:RefreshMyPartCellName(index)
  end
end

function CloudServerLobbyCtrl:FarBox_OnMouseMove()
  local button = getglobal("CloudServerLobbyServerListBtn1")
  local box = getglobal("CloudServerLobbyServerList")
  local top = button:GetRealTop()
  local boxtop = box:GetRealTop()
  local offset = top - boxtop
  local interval = 100
  local index = self.model.data.farMapReportIndex or 0
  if offset < -75 and offset < -75 - index * interval then
    self.model.data.farMapReportIndex = index + 2
    for i = 0, 1 do
      local mapIndex = 9 + index + i
      local tempButton = getglobal("CloudServerLobbyServerListBtn" .. mapIndex)
      if tempButton and tempButton:IsShown() then
        local roomDesc = CSCollectRoom:GetNormalRoomList()[roomid]
        if roomDesc then
          local tb = {
            slot = tostring(mapIndex),
            cid = tostring(roomDesc.map_type)
          }
          if self.view.parseRoomInfoForStandBy then
            self.view:parseRoomInfoForStandBy(roomDesc, tb)
          end
          standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "view", tb)
        end
      end
    end
  end
end

function CloudServerLobbyCtrl:CloudServerLobbyFilter_OnClick()
  local show = self.model:GetByKey("showFilterBtns")
  show = not show
  self.view:ShowFilterBtns(show)
  self.model:SetByKey("showFilterBtns", show)
end

function CloudServerLobbyCtrl:CloudServerLobbyFilterCloseBtn_OnClick()
  local show = self.model:GetByKey("showFilterBtns")
  if show == true then
    self.view:ShowFilterBtns(false)
    self.model:SetByKey("showFilterBtns", false)
  end
end

function CloudServerLobbyCtrl:CloudServerLobbyFilterBtn_OnClick()
  local tabindex = this:GetClientID()
  if tabindex == self.model:GetByKey("currFilterIndex") then
    return
  end
  self.model:SetByKey("currFilterIndex", tabindex)
  self.view:OnClickFilter(tabindex)
  self:CloudServerLobbyFilterCloseBtn_OnClick()
  self.view:InitListViewFrame(false)
end

function CloudServerLobbyCtrl:CloudServerBatProBtn_OnClick(refresh)
  local currIndex = self.model:GetByKey("currFilterIndex")
  if currIndex == 1 then
    ShowGameTipsWithoutFilter(GetS(9841))
  elseif currIndex == 4 then
    ShowGameTipsWithoutFilter(GetS(9842))
  elseif currIndex == 2 or currIndex == 3 then
    local data, _, countTab = self:GetDataByCurrFilterIndex()
    self:OpenCSBatProcessFrame(data, currIndex, countTab, refresh)
  end
end

function CloudServerLobbyCtrl:OpenCSBatProcessFrame(myserverlist, currIndex, countTab, refresh)
  local curmax_version = self.model:GetByKey("CSMaxVersion")
  local currenttime = getServerTime()
  local rooms = {}
  if currIndex == 2 then
    for i = 1, #myserverlist do
      local myserver = myserverlist[i]
      local oneroom = {
        thumbnail = myserver.thumbnail,
        roomname = GetCSRoomNameShow(myserver),
        ver = myserver.ver,
        key = myserver._k_,
        state = myserver.stat == nil and 0 or myserver.stat,
        maintain = myserver.maintain == nil and 0 or myserver.maintain,
        player_count = myserver.player_count == nil and 0 or myserver.player_count,
        player_max = myserver.player_max == nil and 0 or myserver.player_max,
        op_stat = myserver.op_stat == nil and 0 or myserver.op_stat,
        auto_pay = myserver.auto_pay or 0,
        curmax_version = curmax_version,
        widblocked = myserver.widblocked,
        violation = IsCSRoomViolation(myserver.open_svr),
        expire_time = myserver.expire_time,
        worldtype = myserver.worldtype,
        label = myserver.label,
        wid = myserver.wid
      }
      table.insert(rooms, oneroom)
    end
  elseif currIndex == 3 then
    for i = 1, #myserverlist do
      local myserver = myserverlist[i]
      local oneroom = {
        thumbnail = myserver.thumbnail,
        roomname = GetCSRoomNameShow(myserver),
        ver = myserver.ver,
        key = myserver._k_,
        state = myserver.stat == nil and 0 or myserver.stat,
        maintain = myserver.maintain == nil and 0 or myserver.maintain,
        player_count = myserver.player_count == nil and 0 or myserver.player_count,
        player_max = myserver.player_max == nil and 0 or myserver.player_max,
        op_stat = myserver.op_stat == nil and 0 or myserver.op_stat,
        auto_pay = myserver.auto_pay or 0,
        curmax_version = curmax_version,
        expire_time = myserver.expire_time
      }
      table.insert(rooms, oneroom)
    end
  end
  if refresh == nil and #rooms <= 0 then
    ShowGameTips(GetS(9822))
    return
  end
  local params = {
    open = countTab.open,
    close = countTab.close,
    expire = countTab.expire,
    total = countTab.total,
    rooms = rooms,
    csmaxver = curmax_version,
    type = currIndex,
    onClose = function()
      self.view.mylistframe:setDealMsg(true)
    end
  }
  GetInst("UIManager"):Close("CSBatProcess")
  GetInst("UIManager"):Open("CSBatProcess", params)
  self.view.mylistframe:setDealMsg(false)
end

function CloudServerLobbyCtrl:ReqMaxVersion()
  if self.model:GetByKey("CSMaxVersion") == "0.0.0" then
    threadpool:work(function()
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=get_ver_now&" .. http_getS1Map()
        
        local function callback(ret)
          if ret and ret.ret == 0 then
            self.model:SetByKey("CSMaxVersion", ret.ver_now)
          end
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  end
end

function CloudServerLobbyCtrl:ShowMyCSRoomByRoomDesc(dataIndex, uiFrame1, roomDesc, isupload)
  local cellindex = self:GetCellIndexByDataIndex(dataIndex)
  if cellindex == -1 then
    return
  end
  return self.view:ShowMyCSRoomByRoomDesc(cellindex, uiFrame1, roomDesc, isupload)
end

function CloudServerLobbyCtrl:UpdateUploadProgressBar(dataIndex, progress)
  local cellindex = self:GetCellIndexByDataIndex(dataIndex)
  if cellindex == -1 then
    return
  end
  return self.view:UpdateUploadProgressBar(cellindex, progress)
end

function CloudServerLobbyCtrl:RefreshMyPartCellName(dataIndex)
  local cellindex = self:GetCellIndexByDataIndex(dataIndex)
  if cellindex == -1 then
    return
  end
  local serverlist = self.model:GetByKey("MyServerList")
  local roomDesc = serverlist[dataIndex]
  return self.view:RefreshMyPartCellName(cellindex, roomDesc)
end

function CloudServerLobbyCtrl:RefreshMyViolationBtnRef(dataIndex)
  local cellindex = self:GetCellIndexByDataIndex(dataIndex)
  if cellindex == -1 then
    return
  end
  local serverlist = self.model:GetByKey("MyServerList")
  local roomDesc = serverlist[dataIndex]
  return self.view:RefreshMyViolationBtnRef(cellindex, roomDesc)
end

function CloudServerLobbyCtrl:checkBatProgress(userdata_)
  ShowLoadLoopFrame2(true, "auto")
  threadpool:work(function()
    local success = false
    local cur = 0
    local max = #userdata_.roomids
    while cur < max do
      threadpool:wait(2)
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=multi_upload_rent_progress&" .. userdata_.ret_token_ .. "&" .. http_getS1Map()
        
        local function call_back_(ret)
          print("checkBatProgress ret:", ret)
          if not ret then
            return
          end
          if ret.ret == 0 and ret.msg == "finished" then
            max = cur
            if success == false then
              success = true
              self:checkBatStart(userdata_)
            end
            return
          elseif ret.ret == 0 and ret.progress then
            cur = ret.progress.cur
            max = ret.progress.max
          else
            max = cur
            return
          end
        end
        
        ns_http.func.rpc(url, call_back_, nil, nil, true)
      else
        break
      end
    end
    HideLoadLoopFrame2()
  end)
end

function CloudServerLobbyCtrl:checkBatUploadResult(ret_, userdata_)
  if type(ret_) ~= "table" or ret_.ret == 1 then
    print("checkBatUploadResult: fail ret_ =", ret_)
    self:checkBatProgress(userdata_)
    return
  end
  print("checkBatUploadResult: call_back_", ret_)
  local success, failed = 0, 0
  for i, data in pairs(ret_) do
    if data.ret == 0 then
      success = success + 1
    else
      failed = failed + 1
    end
  end
  if 0 < success then
    self:checkBatStart(userdata_)
  end
end

function CloudServerLobbyCtrl:checkBatStart(userdata_)
  local function messagebox_callback(btn, userdata)
    if btn == "right" then
      local function call_back_(ret, userdata)
        self:ReqCloudServerRoom(1, 0, true)
      end
      
      GetInst("UIManager"):GetCtrl("CSBatProcess"):batStartServer(userdata.room_list, call_back_)
    else
      self:ReqCloudServerRoom(1, 0, true)
    end
  end
  
  MessageBox(31, GetS(9548), messagebox_callback, userdata_)
end

function CloudServerLobbyCtrl:RecentlyEnter_OnClick()
  local mapwid = this:GetParentFrame():GetClientString()
  if mapwid and mapwid ~= "" then
    standReportEvent(10, "MINI_MUTIPLAYERLOBBY_MYREC_1", "JoinButton", "click")
    InsertStandReportGameJoinParamArg({
      sceneid = 10,
      cardid = "MINI_MUTIPLAYERLOBBY_MYREC_1",
      compid = "JoinButton"
    })
    GetInst("ReportGameDataManager"):NewGameJoinParam("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "JoinButton")
    SetCurrentSceneForCloudServer(CloudEnterGameScene.hall)
    ReqMapInfo({mapwid}, function(maps)
      if setReportParamsCache then
        setReportParamsCache("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "JoinButton", g_stat_game_src.multi_quickjoin_from_multiPanle_arrow, {
          isCloud = IsEnterFromCloudServer()
        })
      end
      EnterMap(maps)
    end)
  end
end

function CloudServerLobbyCtrl:Recently_OnClick()
  local mapwid = this:GetClientString()
  if mapwid and mapwid ~= "" then
    local slot = this:GetClientUserData(0)
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYREC_1", "SmallMapCard", "click", {cid = mapwid, slot = slot})
    ShowMapRoomByMapID(mapwid)
  end
end

function CloudServerLobbyCtrl:RecentlyList_OnMouseScrollPosition()
  if self.view and self.view.RecentReportMgr then
    self.view.RecentReportMgr:ResetTick()
  end
end

function CloudServerLobbyCtrl:TagItem_OnClick()
  local function closeBack(state)
    if state then
      self.model:ResetTagInfo()
      
      self:ReqCollectTagInfo()
    end
  end
  
  local tagid = this:GetClientString()
  if tagid and tagid ~= "" then
    local tagInfo = self.model:GetTagDataByTagID(tagid)
    tagInfo = GetInst("MapBindTagsInterface"):DealwithTagInfo(tagInfo)
    GetInst("MapBindTagsInterface"):AsyncOpenTagMapsUI(tagInfo, nil, closeBack)
  end
end

function CloudServerLobbyCtrl:RefreshRoomCollect()
  getglobal("CloudServerLobbyServerList"):Show()
  local normlCollectRooms = GetInst("RoomService"):GetCollectRooms()
  CSCollectRoom:SetNormalRoomList(normlCollectRooms)
  if self.model:GetByKey("SubTab") == 1 then
    self.model.data.farMapReportIndex = 0
    self.view:UpdateCollectNormalRoom()
    CSCollectRoom:GetCollectRoomIdList()
    self.view:UpdateRoomPlane()
  end
end

function CloudServerLobbyCtrl:RefreshMapCollect()
  local collectMapData = GetInst("lobbyService"):GetMyFavoritesMapLists()
  if self.model:GetByKey("SubTab") == 1 and collectMapData then
    CommonFunction_GetBaseMapInfo(collectMapData, function(ret)
      self:OnGetMapData(ret)
    end)
    CommonFunction_GetMapInfoByMapId(collectMapData, function(ret)
      self:OnGetMapData(ret)
    end)
  end
end

function CloudServerLobbyCtrl:OnGetMapData(retTable)
  local hasData = false
  self.define.CollectMapData = retTable
  if self.define.CollectMapData then
    self.view:CollectMap_RefreshList(#self.define.CollectMapData)
    if #self.define.CollectMapData > 0 then
      hasData = true
    end
  end
  self:ReportCollectRoomDataStandby()
  if not hasData then
    standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "NoResult", "view")
    getglobal("CloudServerLobbyServerListEmptyFrame"):Show()
    getglobal("CloudServerLobbyServerListEmptyFrameTip"):Hide()
  else
    getglobal("CloudServerLobbyServerList"):Hide()
    getglobal("CloudServerLobbyServerListEmptyFrame"):Hide()
    getglobal("CloudServerLobbyServerListEmptyFrameTip"):Show()
  end
end

function CloudServerLobbyCtrl:ReportCollectRoomDataStandby()
  local tb = {
    slot = {},
    cid = {},
    standby3 = {}
  }
  for i, v in ipairs(self.define.CollectMapData) do
    table.insert(tb.slot, i)
    table.insert(tb.cid, v.wid)
    table.insert(tb.standby3, v.room_count)
  end
  tb.slot = table.concat(tb.slot, ",")
  tb.cid = table.concat(tb.cid, ",")
  tb.standby3 = table.concat(tb.standby3, ",")
  standReportEvent("10", "MINI_MUTIPLAYERLOBBY_MYFAR_1", "SmallMapCard", "view", tb)
end
