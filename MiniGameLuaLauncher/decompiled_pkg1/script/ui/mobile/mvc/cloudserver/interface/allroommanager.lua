AllRoomManager = {
  RoomsCache = {},
  RoomType = {
    Normal = 1,
    CloudServer = 2,
    QuickupCloudServer = 3
  },
  HotRoomCache = {},
  CSRoomsList = {},
  NorRoomsList = {},
  RoomThumbnailDir = "data/http/thumbs/",
  CurrentChooseRoomIdx = 1,
  CSExtraRoom = {},
  listViewMaxNum = 20,
  normalShowNum = 20,
  searchShowNum = 51,
  CurLeftBtnIndex = 1,
  CSRoomRequestTimeOut = 5,
  CSRoomRequestSeq = -1,
  TickNormalRoomCacheCount = 0,
  TickCloudRoomCacheCount = 0,
  MapTypeRoomCaches = {}
}

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

AllRoomManager.CONST_INVALID_TICK = -1

function AllRoomManager:TickNormalRoomCache()
  self.TickNormalRoomCacheCount = (self.TickNormalRoomCacheCount + 1) % 1000000
end

function AllRoomManager:TickCloudRoomCache()
  self.TickCloudRoomCacheCount = (self.TickCloudRoomCacheCount + 1) % 1000000
end

function AllRoomManager:GetNormalRoomCacheTick()
  return self.TickNormalRoomCacheCount
end

function AllRoomManager:GetCloudRoomCacheTick()
  return self.TickCloudRoomCacheCount
end

function AllRoomManager:ClearAllRooms()
  AllRoomManager.RoomsCache = {}
  self:TickNormalRoomCache()
  self:TickCloudRoomCache()
end

function AllRoomManager:ClearAllCSRoomsInfo()
  local len = #(AllRoomManager.RoomsCache or {})
  for i = len, 1, -1 do
    if AllRoomManager.RoomsCache[i] and AllRoomManager.RoomsCache[i].type == AllRoomManager.RoomType.CloudServer then
      table.remove(AllRoomManager.RoomsCache, i)
    end
  end
  self:TickCloudRoomCache()
end

function AllRoomManager:UpdateHotRoomCache()
  AllRoomManager.HotRoomCache = {}
  local num = AccountManager:getNumHotRoom()
  local owids = {}
  print("AllRoomManager:UpdateHotRoomCache()", num)
  for i = 1, num do
    local desc = AccountManager:getHotRoomDesc(i - 1)
    if desc then
      local cache = {
        type = AllRoomManager.RoomType.Normal,
        index = i
      }
      table.insert(AllRoomManager.HotRoomCache, cache)
      table.insert(owids, desc.owid)
    end
  end
  ReqMapInfo(owids, RespHotandRecommentMapInfo, nil, {"normal", "select"})
end

function AllRoomManager:GetHotRoomOwid(id)
  local cache = AllRoomManager.HotRoomCache[id]
  if cache and AllRoomManager.RoomType.Normal == cache.type then
    local desc = AccountManager:getHotRoomDesc(cache.index - 1)
    if desc then
      return desc.owid
    end
  end
  return nil
end

function AllRoomManager:UpdateNormalRooms()
  local num = AccountManager:getNumRoom()
  local roomDescCache = {}
  AllRoomManager.NorRoomsList = {}
  for i = 1, num do
    local roomDesc = AccountManager:getIthRoom(i - 1)
    if roomDesc and roomDesc.connect_mode == 0 then
      roomDesc.index = i
      table.insert(roomDescCache, roomDesc)
    end
  end
  for i = 1, #roomDescCache do
    if i > AllRoomManager.listViewMaxNum then
      break
    end
    local roomDesc = roomDescCache[i]
    if roomDesc then
      local cache = {
        type = AllRoomManager.RoomType.Normal,
        roomid = roomDesc.index,
        roomname = roomDesc.roomname,
        sort_nearby = roomDesc.isnearby
      }
      table.insert(AllRoomManager.RoomsCache, cache)
      table.insert(AllRoomManager.NorRoomsList, cache)
    end
  end
  self:TickNormalRoomCache()
end

function AllRoomManager:UpdateCSRooms(roomlist, customLimitMax)
  AllRoomManager.CSRoomsList = {}
  customLimitMax = customLimitMax or AllRoomManager.listViewMaxNum
  local roomnumber = table.getn(roomlist)
  if roomnumber < 1 then
    return
  end
  local cachenumber = table.getn(AllRoomManager.RoomsCache)
  local cacheList = {}
  if customLimitMax >= cachenumber + roomnumber then
    cacheList = roomlist
  elseif customLimitMax <= cachenumber then
    roomnumber = 10 < roomnumber and 10 or roomnumber
    for i = cachenumber - roomnumber + 1, cachenumber do
      table.remove(AllRoomManager.RoomsCache)
    end
    for i = 1, roomnumber do
      local roomDesc = roomlist[i]
      if roomDesc then
        table.insert(cacheList, roomDesc)
      end
    end
  elseif customLimitMax <= cachenumber + roomnumber then
    local random_number = customLimitMax - cachenumber
    for i = 1, random_number do
      local roomDesc = roomlist[i]
      if roomDesc then
        table.insert(cacheList, roomDesc)
      end
    end
  end
  AllRoomManager.CSRoomsList = cacheList
  for i, v in ipairs(AllRoomManager.CSRoomsList) do
    local cache = {
      type = AllRoomManager.RoomType.CloudServer,
      roomid = i,
      roomname = v.room_name,
      sort_nearby = 0
    }
    local randompos = #AllRoomManager.RoomsCache <= 0 and 1 or math.random(1, #AllRoomManager.RoomsCache)
    table.insert(AllRoomManager.RoomsCache, randompos, cache)
  end
  self:TickCloudRoomCache()
end

function AllRoomManager:SortRoomCacheByJoinValueToIndex()
  local sortedIndexs = {}
  for key, value in pairs(AllRoomManager.RoomsCache) do
    local roomCache = AllRoomManager.RoomsCache[key]
    if roomCache and next(roomCache) ~= nil then
      local fixValue = 0
      local roomDesc
      if roomCache.type == AllRoomManager.RoomType.Normal then
        roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        fixValue = 0
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        fixValue = 0
      end
      if roomDesc then
        local sortValue = 0
        local freePlayerCount = 0
        local ping = roomDesc.lastPing or 80
        if roomDesc.nplayers and roomDesc.maxplayers then
          freePlayerCount = roomDesc.maxplayers - roomDesc.nplayers
        elseif roomDesc.player_max then
          local playercount = roomDesc.player_count or 0
          freePlayerCount = roomDesc.player_max - playercount
        end
        sortValue = freePlayerCount * 10 - 0.1 * ping + fixValue
        table.insert(sortedIndexs, {cacheIndex = key, sortValue = sortValue})
      end
    end
  end
  table.sort(sortedIndexs, function(a, b)
    return a.sortValue > b.sortValue
  end)
  return sortedIndexs
end

function AllRoomManager:ReqCSRoomList(roomlabel, roomBoxUI, isNoRoomCallBack)
  if getglobal("MapRoom"):IsShown() then
    return
  end
  AllRoomManager.listViewMaxNum = AllRoomManager.normalShowNum
  local params = ""
  if mIsLanRoom then
    ClearRoomDownThumbnailInfo()
    roomBoxUI:resetOffsetPos()
    local roomlist = {}
    AllRoomManager:RespGetRoomList(roomlist, roomBoxUI, isNoRoomCallBack)
    return
  elseif AllRoomManager.listViewMaxNum - #AllRoomManager.RoomsCache > 4 then
    params = "&limit=" .. AllRoomManager.listViewMaxNum - #AllRoomManager.RoomsCache
  else
    params = "&rand=1"
  end
  Log("ReqCSRoomList")
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getRoomListOnline" .. params
    url = roomlabel == nil and url or url .. "&label=" .. roomlabel
    url = UrlAddAuth(url)
    local isTimeOut = false
    
    local function callback(ret, userdata)
      if isTimeOut then
      else
        ClearRoomDownThumbnailInfo()
        roomBoxUI:resetOffsetPos()
        if userdata then
          threadpool:kick(userdata.timer_seq)
        end
        AllRoomManager:RespGetRoomList(ret, roomBoxUI, isNoRoomCallBack)
      end
    end
    
    local function finish_func()
      isTimeOut = true
      ClearRoomDownThumbnailInfo()
      roomBoxUI:resetOffsetPos()
      AllRoomManager:RespGetRoomList(nil, roomBoxUI, isNoRoomCallBack)
    end
    
    threadpool:kick(AllRoomManager.CSRoomRequestSeq)
    AllRoomManager.CSRoomRequestSeq = threadpool:timer(AllRoomManager.CSRoomRequestTimeOut, AllRoomManager.CSRoomRequestTimeOut, nil, finish_func)
    local userdata = {
      timer_seq = AllRoomManager.CSRoomRequestSeq
    }
    finish_func()
  else
    ClearRoomDownThumbnailInfo()
    roomBoxUI:resetOffsetPos()
    local roomlist = {}
    AllRoomManager:RespGetRoomList(roomlist, roomBoxUI, isNoRoomCallBack)
  end
end

function AllRoomManager:RespGetRoomList(ret, roomBoxUI, isNoRoomCallBack)
  print("RespGetRoomList111", ret)
  local row = math.ceil(AllRoomManager.listViewMaxNum / 2)
  isNoRoomCallBack = type(isNoRoomCallBack) == "function" and isNoRoomCallBack or function()
  end
  if ret == nil or type(ret) ~= "table" or next(ret) == nil then
    AllRoomManager:InitAllRoomUIListViewFrame(row, roomBoxUI, AllRoomManager.RoomsCache)
    local noRoom = false
    if #(AllRoomManager.RoomsCache or {}) <= 0 then
      noRoom = true
    end
    isNoRoomCallBack(noRoom)
    return
  end
  Log("RespGetRoomList222")
  AllRoomManager:UpdateCSRooms(ret)
  AllRoomManager:InitAllRoomUIListViewFrame(row, roomBoxUI, ret)
  local ComebackFrame = getglobal("ComeBackFrame")
  if ComebackFrame and ComebackFrame:IsShown() then
    GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomHandle()
  end
  isNoRoomCallBack(false)
end

function AllRoomManager:RequestCSRoomListByText(text, roomBoxUI, isNoRoomCallBack)
  if text == nil then
    ShowGameTips(GetS(145), 3)
    return
  end
  if text == "" or not roomBoxUI then
    return
  end
  if ns_version and ns_version.rent and ns_version.rent.buy_room_max then
    AllRoomManager.searchShowNum = ns_version.rent.buy_room_max.upper or 50
  end
  AllRoomManager.listViewMaxNum = AllRoomManager.searchShowNum + 1
  local _, _, uin, rtype = string.find(text .. "-0", "(%d+)-(%d+)")
  uin = getLongUin(uin)
  
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      if tonumber(rtype) ~= 0 then
        local i = 1
        while i <= #ret.data do
          if ret.data[i]._k_ ~= uin .. "_" .. rtype then
            table.remove(ret.data, i)
          else
            i = i + 1
          end
        end
      end
      AllRoomManager:RespGetRoomList(ret.data, roomBoxUI, isNoRoomCallBack)
    end
  end
  
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getUinRoomListExt&search=1&op_uin=" .. uin .. "&" .. http_getS1Map()
    ns_http.func.rpc(url, callback, nil, nil, true)
  end
end

function AllRoomManager:EnterRoom(index, ignoreNetState)
  local value = index == nil and AllRoomManager.CurrentChooseRoomIdx or index
  local cache = AllRoomManager.RoomsCache[value]
  if cache == nil then
    return
  end
  AllRoomManager.CurrentChooseRoomIdx = value
  if not ignoreNetState and GetClientInfo():getNetworkState() == 2 then
    RoomUseDataTips(2)
  else
    getglobal("RoomFrameInfo"):Hide()
    setCurInRoomName(cache and cache.roomname or "")
    if AllRoomManager.RoomType.Normal == cache.type then
      CurChooseRoomIdx = cache.roomid
      local roomDesc = AccountManager:getIthRoom(cache.roomid - 1)
      if self.filterEnterNormalRoom and not self:filterEnterNormalRoom(roomDesc) then
        return
      end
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
    elseif AllRoomManager.RoomType.CloudServer == cache.type then
      AllRoomManager:EnterCloudRoom()
    end
  end
end

function AllRoomManager:EnterCloudRoom()
  local cache = AllRoomManager.RoomsCache[AllRoomManager.CurrentChooseRoomIdx]
  if cache == nil or AllRoomManager.RoomType.CloudServer ~= cache.type then
    return
  end
  local roomInfo = AllRoomManager.CSRoomsList[cache.roomid]
  if roomInfo == nil then
    return
  end
  local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
  local roomType = roomInfo.isServer and 2 or 1
  statistics_9502_handler.OnEnterRoomStatistics(roomuin, AllRoomManager.CurrentChooseRoomIdx, roomType, roomInfo.wid, roomInfo.label, roomid)
  if roomInfo.map_passcard_et and roomInfo.map_passcard_et > 0 and roomInfo.map_passcard_et < getServerTime() then
    MessageBox(4, GetS(9800))
    return
  end
  if roomInfo.wid and roomInfo.wid > 0 then
    if IsCSRoomViolation(roomInfo.open_svr) and ns_playercenter.func.IsPlayerRentSup() then
      local lefttime = roomInfo.expire_time - getServerTime()
      if lefttime < 0 then
        ShowGameTips(GetS(9590))
        return
      end
      if roomInfo.password then
        if roomInfo.password == 1 then
          ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo)
        elseif roomInfo.password == "" then
          ReqRoomCloudServerEnterRoom(roomInfo, "")
        else
          ReqRoomCloudServerEnterRoom(roomInfo, roomInfo.password)
        end
      else
        ReqRoomCloudServerEnterRoom(roomInfo, "")
      end
      return
    end
    if roomuin == AccountManager:getUin() and IsCSRoomViolation(roomInfo.open_svr) then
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
            if GetInst("UIManager"):GetCtrl("CloudServerDetail", "uiCtrlOpenList") then
              GetInst("UIManager"):GetCtrl("CloudServerDetail"):RefreshViolationRef()
            end
            local index = AllRoomManager.CurrentChooseRoomIdx
            GetInst("UIManager"):GetCtrl("CloudServerLobby"):RefreshPartCellViolationRef(index)
          end
        end)
        return
      end
    end
    local lefttime = roomInfo.expire_time - getServerTime()
    if roomInfo.stat == 0 then
      if lefttime <= 0 then
        if roomuin ~= AccountManager:getUin() then
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 9590)
          return ShowGameTips(GetS(9590), 3)
        else
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 9591)
          return ShowGameTips(GetS(9591), 3)
        end
      else
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 9546)
        return ShowGameTips(GetS(9546), 3)
      end
    elseif roomInfo.maintain ~= 1 or roomuin ~= AccountManager:getUin() then
    end
    if roomuin ~= AccountManager:getUin() then
      local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomInfo.ver) / 256)
      if myVer ~= roomVer then
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
        if ShowUploadVersionMsg and myVer < roomVer then
          ShowUploadVersionMsg()
        else
          ShowGameTips(GetS(572), 3)
        end
        return
      end
    end
    RentPermitCtrl:SetRentRoomInfo(roomInfo)
    if roomInfo.password then
      if roomInfo.password == 1 then
        ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo)
      elseif roomInfo.password == "" then
        ReqRoomCloudServerEnterRoom(roomInfo, "")
      else
        ReqRoomCloudServerEnterRoom(roomInfo, roomInfo.password)
      end
    else
      ReqRoomCloudServerEnterRoom(roomInfo, "")
    end
  end
end

function AllRoomManager:EnterCloudRoomByInfo(roomInfo, reportSlot, roomType, ignoreErrorTip, failCallBack)
  if roomInfo and AllRoomManager.RoomType.CloudServer == roomType then
    local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
    local reportRoomType = roomInfo.isServer and 2 or 1
    statistics_9502_handler.OnEnterRoomStatistics(roomuin, reportSlot, reportRoomType, roomInfo.wid, roomInfo.label, roomid)
    failCallBack = failCallBack or function()
    end
    
    local function loMessageBox(...)
      _G.MessageBox(...)
      failCallBack(roomInfo._k_)
    end
    
    local function loShowGameTips(...)
      _G.ShowGameTips(...)
      failCallBack(roomInfo._k_)
    end
    
    local function loShowGameTipsWithoutFilter(...)
      _G.ShowGameTipsWithoutFilter(...)
      failCallBack(roomInfo._k_)
    end
    
    if ignoreErrorTip then
      function loMessageBox()
        failCallBack(roomInfo._k_)
      end
      
      function loShowGameTips()
        failCallBack(roomInfo._k_)
      end
      
      function loShowGameTipsWithoutFilter()
        failCallBack(roomInfo._k_)
      end
    end
    if roomInfo.map_passcard_et and roomInfo.map_passcard_et > 0 and roomInfo.map_passcard_et < getServerTime() then
      loMessageBox(4, GetS(9800))
      return
    end
    roomInfo.reportSlot = reportSlot
    if roomInfo.wid and roomInfo.wid > 0 then
      if IsCSRoomViolation(roomInfo.open_svr) and ns_playercenter.func.IsPlayerRentSup() then
        local lefttime = roomInfo.expire_time - getServerTime()
        if lefttime < 0 then
          loShowGameTips(GetS(9590))
          return
        end
        if roomInfo.password then
          if roomInfo.password == 1 then
            ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, ignoreErrorTip, failCallBack)
          elseif roomInfo.password == "" then
            ReqRoomCloudServerEnterRoom(roomInfo, "")
          else
            ReqRoomCloudServerEnterRoom(roomInfo, roomInfo.password, ignoreErrorTip, failCallBack)
          end
        else
          ReqRoomCloudServerEnterRoom(roomInfo, "", ignoreErrorTip, failCallBack)
        end
        return
      end
      if roomuin == AccountManager:getUin() and IsCSRoomViolation(roomInfo.open_svr) then
        if roomInfo.appeal then
          loShowGameTipsWithoutFilter(GetS(9786))
          return
        end
        local key = roomInfo._k_
        local haveChecked = getkv("cshaveChecked_" .. key)
        if not haveChecked then
          loMessageBox(31, GetS(9780), function(btn)
            if btn == "right" then
              setkv("cshaveChecked_" .. key, true)
              if GetInst("UIManager"):GetCtrl("CloudServerDetail", "uiCtrlOpenList") then
                GetInst("UIManager"):GetCtrl("CloudServerDetail"):RefreshViolationRef()
              end
              local index = AllRoomManager.CurrentChooseRoomIdx
              GetInst("UIManager"):GetCtrl("CloudServerLobby"):RefreshPartCellViolationRef(index)
            end
          end)
          return
        end
      end
      local lefttime = roomInfo.expire_time - getServerTime()
      if roomInfo.stat == 0 then
        if lefttime <= 0 then
          if roomuin ~= AccountManager:getUin() then
            statistics_9502_handler.OnEnterRoomResultStatistics(false, 9590)
            loShowGameTips(GetS(9590), 3)
            return
          else
            statistics_9502_handler.OnEnterRoomResultStatistics(false, 9591)
            loShowGameTips(GetS(9591), 3)
            return
          end
        else
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 9546)
          loShowGameTips(GetS(9546), 3)
          return
        end
      elseif roomInfo.maintain ~= 1 or roomuin ~= AccountManager:getUin() then
      end
      if roomuin ~= AccountManager:getUin() then
        local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
        local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomInfo.ver) / 256)
        if myVer ~= roomVer then
          statistics_9502_handler.OnEnterRoomResultStatistics(false, 572)
          if ShowUploadVersionMsg and myVer < roomVer then
            ShowUploadVersionMsg()
          else
            ShowGameTips(GetS(572), 3)
          end
          return
        end
      end
      RentPermitCtrl:SetRentRoomInfo(roomInfo)
      if roomInfo.password then
        if roomInfo.password == 1 then
          ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, ignoreErrorTip, failCallBack)
        elseif roomInfo.password == "" then
          ReqRoomCloudServerEnterRoom(roomInfo, "", ignoreErrorTip, failCallBack)
        else
          ReqRoomCloudServerEnterRoom(roomInfo, roomInfo.password, ignoreErrorTip, failCallBack)
        end
      else
        ReqRoomCloudServerEnterRoom(roomInfo, "", ignoreErrorTip, failCallBack)
      end
      return
    end
  end
  failCallBack(roomInfo._k_)
  return
end

function AllRoomManager:EnterRoomByData(reportSlot, ignoreNetState, roomType, roomDesc, ignoreErrorTip, failCallBack)
  failCallBack = failCallBack or function()
  end
  if roomDesc == nil then
    failCallBack(nil)
    return
  end
  if not ignoreNetState and GetClientInfo():getNetworkState() == 2 and not ignoreErrorTip then
    RoomUseDataTips(2)
  else
    getglobal("RoomFrameInfo"):Hide()
    local roomName = roomDesc.roomname or roomDesc.room_name or ""
    setCurInRoomName(roomName)
    if AllRoomManager.RoomType.Normal == roomType then
      if roomDesc ~= nil and roomDesc.password and roomDesc.password ~= "" then
        Log("111:")
        local record = ""
        if Room_Data.password_record[roomDesc.owneruin] then
          record = Room_Data.password_record[roomDesc.owneruin]
        end
        local password = roomDesc.password
        if record == password then
          Log("222:")
          LinkRoomStartGameByDesc(Room_Data.password_record[roomDesc.owneruin], reportSlot, roomDesc, ignoreErrorTip, failCallBack)
        elseif not ignoreErrorTip then
          Log("333:")
          getglobal("LinkRoomPassWordFrame"):Show()
        else
          failCallBack(roomDesc.owneruin)
        end
      else
        LinkRoomStartGameByDesc("", reportSlot, roomDesc, ignoreErrorTip, failCallBack)
      end
    elseif AllRoomManager.RoomType.CloudServer == roomType then
      AllRoomManager:EnterCloudRoomByInfo(roomDesc, reportSlot, roomType, ignoreErrorTip, failCallBack)
    else
      failCallBack(nil)
    end
  end
end

function AllRoomManager:ViolationBtn_OnClick(index, roomBoxUI)
  index = index or AllRoomManager.CurrentChooseRoomIdx
  local cache = AllRoomManager.RoomsCache[index]
  if cache == nil then
    return
  end
  if AllRoomManager.RoomType.CloudServer ~= cache.type then
    return
  end
  local roomInfo = AllRoomManager.CSRoomsList[cache.roomid]
  self:violationCloudRoom(this:GetParentFrame(), roomInfo)
end

function AllRoomManager:violationCloudRoom(cell, roomInfo)
  if roomInfo == nil or cell == nil then
    return
  end
  local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
  if roomuin ~= AccountManager:getUin() then
    return
  end
  if IsCSRoomViolation(roomInfo.open_svr) then
    if roomInfo.appeal then
      ShowGameTipsWithoutFilter(GetS(9786))
    else
      local function cbRefreshFunc()
        GetInst("UIManager"):GetCtrl("CloudServerLobby"):ShowCloudServer()
      end
      
      local key = roomInfo._k_
      local haveChecked = getkv("cshaveChecked_" .. key)
      if haveChecked then
        local lefttime = roomInfo.expire_time - getServerTime()
        GetInst("UIManager"):Open("CloudServerAppeal", {
          roomId = roomid,
          leftTime = lefttime,
          callbackFunc = cbRefreshFunc
        })
      else
        MessageBox(31, GetS(9780), function(btn)
          if btn == "right" then
            setkv("cshaveChecked_" .. key, true)
            AllRoomManager:RefreshRoomUIViolationBtnRef(cell, roomInfo)
          end
        end)
      end
    end
  end
end

function AllRoomManager:ShowRoomDetail(index, bHotMap, curButtonIndex)
  local cache = AllRoomManager.RoomsCache[index]
  if cache == nil then
    return
  end
  AllRoomManager.CurrentChooseRoomIdx = index
  setCurInRoomName(cache and cache.roomname or "")
  if AllRoomManager.RoomType.Normal == cache.type then
    CurChooseRoomIdx = cache.roomid
    if not getglobal("RoomFrameInfo"):IsShown() then
      getglobal("RoomFrameInfo"):Show()
    else
      UpdateRoomFrameInfo()
    end
  elseif AllRoomManager.RoomType.CloudServer == cache.type then
    local roomDesc = AllRoomManager.CSRoomsList[cache.roomid]
    if roomDesc == nil then
      return
    end
    local uin, roomid = getRoomUinAndRoomID(roomDesc._k_)
    if uin == nil or roomid == nil then
      return
    end
    local params = {
      serverinfo = roomDesc,
      roomid = roomid,
      cacheindex = index,
      roomtype = 3,
      bHotMap = bHotMap,
      CurLeftBtnIndex = curButtonIndex
    }
    GetInst("UIManager"):Open("CloudServerDetail", params)
  end
end

function AllRoomManager:GetCSRoomDescByKey(key)
  for i, v in ipairs(AllRoomManager.CSRoomsList) do
    if key == v._k_ then
      return v
    end
  end
  return nil
end

function AllRoomManager:IsCSExtraRoom(key)
  local uin, roomid = getRoomUinAndRoomID(key)
  if uin == AllRoomManager.CSExtraRoom.authorUin and roomid == AllRoomManager.CSExtraRoom.csroomid then
    return true
  end
  return false
end

function AllRoomManager:ClearCSExtraRoom()
  AllRoomManager.CSExtraRoom = {}
end

function AllRoomManager:ReqCSRoomlistByOwId(owid)
  if owid == nil then
    if GetIsOpenMapFrame() then
    end
    return
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getRoomList&wid=" .. owid .. "&" .. http_getS1Map()
    
    local function callback_(ret)
      print("AllRoomManager:RespCSRoomlistByOwId", ret)
      if ret and ret.ret == 0 then
        AllRoomManager:RespCSRoomlistByOwId(ret)
        if #AllRoomManager.RoomsCache == 0 then
          local gamelabel = GetFilterType()
          standReportEvent("10", reportCardName[8 + gamelabel], "NoResult", "view", {cid = owid})
        end
      else
        ns_error_msg.show(ret, 3)
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function AllRoomManager:ReqCSRoomlistByOwIdNew(owid)
  local rent_server = GetRentServerByCountryCode()
  if owid ~= nil and rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getMapRoomList&wid=" .. owid .. "&" .. http_getS1Map()
    
    local function callback_(ret)
      print("ReqCSRoomlistByOwIdNew", ret)
      AllRoomManager:ClearAllCSRoomsInfo()
      self:RespGetRoomInfoList(ret, 20 + table.getn(AllRoomManager.RoomsCache))
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
    return
  end
end

function AllRoomManager:setReqFlag(flag)
  self.reqFlag = flag
end

function AllRoomManager:getReqFlag()
  return self.reqFlag
end

function AllRoomManager:ReqCSRoomlistByOwIdAndUins(owid, uins)
  self:setReqFlag(true)
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=getRoomList&wid=" .. owid .. "&" .. http_getS1Map() .. "&uin_range=" .. uins
    
    local function callback_(ret)
      print("AllRoomManager:ReqCSRoomlistByOwIdAndUins", ret)
      if ret and ret.ret == 0 then
        AllRoomManager:ClearAllRooms()
        AllRoomManager:RespCSRoomlistByOwId(ret)
      else
        ns_error_msg.show(ret, 3)
        if AllRoomManager:getReqFlag() then
          self:setReqFlag(false)
        end
      end
    end
    
    ns_http.func.rpc(url, callback_, nil, nil, true)
  end
end

function AllRoomManager:RespCSRoomlistByOwId(ret)
  if ret.data == nil or next(ret.data) == nil then
    if GetIsOpenMapFrame() then
    end
    if AllRoomManager:getReqFlag() then
      self:setReqFlag(false)
    end
    return
  end
  local params = ""
  if ret.data then
    for i, v in ipairs(ret.data) do
      local key = v.uin .. "_" .. v.room_id
      if i == 1 then
        params = params .. key
      else
        params = params .. "," .. key
      end
    end
  end
  threadpool:work(function()
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local url = rent_server .. "/miniw/rent_server?act=getRoomByList&online=1&list=" .. params .. "&" .. http_getS1Map()
      
      local function callback(ret)
        AllRoomManager:ClearAllCSRoomsInfo()
        AllRoomManager:RespGetRoomInfoList(ret)
      end
      
      ns_http.func.rpc(url, callback, nil, nil, true)
    end
  end)
end

function AllRoomManager:RespGetRoomInfoList(ret, customLimitMax)
  if ret and ret.ret == 0 then
    if next(ret.list) == nil then
      if AllRoomManager:getReqFlag() then
        self:setReqFlag(false)
      end
      return
    end
    AllRoomManager:UpdateCSRooms(ret.list, customLimitMax)
    if GetIsOpenMapFrame() then
    end
  else
    ns_error_msg.show(ret, 3)
  end
  if AllRoomManager:getReqFlag() then
    self:setReqFlag(false)
  end
end

function AllRoomManager:GetRoomLabel(label, worldtype)
  if label == nil or label == 0 then
    if worldtype then
      label = GetLabel2Owtype(worldtype)
    else
      label = 1
    end
  end
  return label
end

function AllRoomManager:UpdateNetDelayByHostUin(uin, pingms, roomBoxUI)
  MiniLog("AllRoomManager:UpdateNetDelayByHostUin: " .. uin, pingms)
  local len = #(AllRoomManager.RoomsCache or {})
  for i = 1, len do
    local roomCache = AllRoomManager.RoomsCache[i]
    if roomCache and roomCache.type == AllRoomManager.RoomType.Normal then
      local roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
      if roomDesc and roomDesc.owneruin == uin then
        local cell = roomBoxUI:cellAtIndex(i - 1)
        if cell then
          UpdateNetDelayUi(cell, pingms)
        end
        local miniUIManager = GetInst("MiniUIManager")
        local multiGameCtrl = miniUIManager:GetCtrl("multiGame")
        if multiGameCtrl then
          multiGameCtrl:UpdateNetDelayByHostUin(i, pingms)
        end
        break
      end
    end
  end
end

function AllRoomManager:CreateRoomServerRequest(_path)
  local _server = AccountManager:getRoomServerUrl()
  local builder = {
    server = _server,
    path = _path,
    url = _server .. _path,
    authparams = "",
    addparam = function(self, name, value, url_escape)
      if #self.authparams > 0 then
        self.url = self.url .. "&"
        self.authparams = self.authparams .. "&"
      else
        self.url = self.url .. "?"
      end
      if url_escape then
        self.url = self.url .. name .. "=" .. gFunc_urlEscape(value)
      else
        self.url = self.url .. name .. "=" .. value
      end
      self.authparams = self.authparams .. name .. "=" .. value
      return self
    end,
    author = function(self)
      self.authorStr = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
    end,
    finish = function(self)
      local md5 = gFunc_getmd5(self.authparams .. "f5711eb1640712de051e5aedc35329c3")
      self.url = self.url .. "&auth=" .. md5
      print("MapRoomDataCache req = " .. self.url)
      self.url = self.url .. "&ver=" .. GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
      return self.url
    end
  }
  return builder
end

function AllRoomManager:GetAutoMatchRoomDescs(rooms)
  if not rooms then
    return self:GetAutoMatchRoomDescsA()
  else
    return self:GetAutoMatchRoomDescsB(rooms)
  end
end

function AllRoomManager:GetAutoMatchRoomDescsA()
  local cachesIndexs = AllRoomManager:SortRoomCacheByJoinValueToIndex()
  local curVersion = GetClientInfo():GetClientVersion()
  local filterCaches = {}
  local failedCodes = {}
  local num = #cachesIndexs
  for i, one in ipairs(cachesIndexs) do
    local roomCache
    if one.cacheIndex then
      roomCache = AllRoomManager.RoomsCache[one.cacheIndex]
    end
    if roomCache then
      if roomCache.type == AllRoomManager.RoomType.Normal then
        local roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        if roomDesc then
          roomDesc = AllRoomManager:TransNormalRoomToLuaTb(roomDesc)
          local check, failedCode = AllRoomManager:CheckRoomDescCondition(roomDesc, roomCache.type)
          if check then
            roomDesc._hrl_room_type_ = roomCache.type
            table.insert(filterCaches, roomDesc)
          else
            table.insert(failedCodes, failedCode)
          end
        end
      elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
        local roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        if roomDesc then
          local check, failedCode = AllRoomManager:CheckRoomDescCondition(roomDesc, roomCache.type)
          if check then
            roomDesc._hrl_room_type_ = roomCache.type
            table.insert(filterCaches, roomDesc)
          else
            table.insert(failedCodes, failedCode)
          end
        end
      end
    end
  end
  return filterCaches, num, failedCodes
end

function AllRoomManager:GetAutoMatchRoomDescsB(rooms, roomTypeCondition)
  local filterCaches = {}
  local failedCodes = {}
  local num = #rooms
  for _, roomDesc in ipairs(rooms) do
    local room_type = GetInst("RoomService"):GetRoomType(roomDesc)
    if room_type then
      local check, failedCode = AllRoomManager:CheckRoomDescCondition(roomDesc, room_type, nil, roomTypeCondition)
      if check then
        roomDesc._hrl_room_type_ = room_type
        table.insert(filterCaches, roomDesc)
      else
        table.insert(failedCodes, failedCode)
      end
    end
  end
  return filterCaches, num, failedCodes
end

function AllRoomManager:CheckRoomDescCondition(roomDesc, roomType, condition, roomTypeCondition)
  condition = condition or {}
  local keys = {
    "ver",
    "freePlayer",
    "password",
    "locked",
    "connect_mode",
    "public_type"
  }
  if "table" ~= type(roomTypeCondition) or not next(roomTypeCondition) then
    roomTypeCondition = {}
    setmetatable(roomTypeCondition, {
      __index = function()
        return true
      end
    })
  end
  for _, key in ipairs(keys) do
    if condition[key] == nil then
      condition[key] = true
    end
  end
  local failedCode = 0
  if not roomDesc then
  else
    repeat
      local curVersion = GetCloudServerVersion()
      if roomType and not roomTypeCondition[roomType] then
        failedCode = 101
      else
        if roomType == AllRoomManager.RoomType.Normal then
          if condition.ver then
            local ok, t_extra = pcall(function()
              return JSON:decode(roomDesc.extraData)
            end)
            local isOk = true
            if ok and t_extra then
              local myVer = math.floor(curVersion / 256)
              local roomVer = math.floor(GetClientInfo():clientVersionFromStr(t_extra.version) / 256)
              isOk = myVer == roomVer
            end
            failedCode = 20
            if not isOk then
          end
          else
            if condition.freePlayer then
              local isOk = false
              if roomDesc.nplayers and roomDesc.maxplayers then
                isOk = roomDesc.nplayers < roomDesc.maxplayers
              end
              failedCode = 10
              if not isOk then
            end
            else
              if condition.password then
                local isOk = false
                if roomDesc.password == nil or roomDesc.password == "" then
                  isOk = true
                end
                failedCode = 11
                if not isOk then
              end
              else
                if condition.locked then
                  local isOk = false
                  if roomDesc.locked ~= 1 then
                    isOk = true
                  end
                  failedCode = 14
                  if not isOk then
                end
                else
                  if condition.connect_mode then
                    local isOk = false
                    if roomDesc.connect_mode == 0 then
                      isOk = true
                    end
                    failedCode = 19
                    if not isOk then
                  end
                  else
                    if condition.public_type then
                      local isOk = false
                      if (roomDesc.public_type or 0) == 0 then
                        isOk = true
                      end
                      failedCode = 98
                      if not isOk then
                        break -- pseudo-goto
                      end
                    end
                    elseif roomType == AllRoomManager.RoomType.CloudServer then
                      if condition.ver then
                        local isOk = true
                        if roomDesc.ver then
                          local myVer = math.floor(curVersion / 256)
                          local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.ver) / 256)
                          isOk = myVer == roomVer
                          if ns_data.grey_verison then
                            isOk = isOk or false
                          end
                        end
                        failedCode = 20
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                      if condition.freePlayer then
                        local isOk = false
                        if roomDesc.player_count and roomDesc.player_max then
                          isOk = roomDesc.player_count < roomDesc.player_max
                        end
                        failedCode = 10
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                      if condition.password then
                        local isOk = false
                        if roomDesc.password == nil or roomDesc.password == "" then
                          isOk = true
                        end
                        failedCode = 11
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                      if condition.locked then
                        local isOk = false
                        if roomDesc.locked ~= 1 then
                          isOk = true
                        end
                        failedCode = 14
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                      if condition.connect_mode and roomDesc.connect_mode then
                        local isOk = false
                        if roomDesc.connect_mode == 0 then
                          isOk = true
                        end
                        failedCode = 19
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                    elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
                      if condition.ver then
                        local isOk = true
                        if roomDesc.room_ver then
                          local myVer = math.floor(curVersion / 256)
                          local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomDesc.room_ver) / 256)
                          isOk = myVer == roomVer
                          if ns_data.grey_verison then
                            isOk = isOk or false
                          end
                        end
                        failedCode = 20
                        if not isOk then
                          break -- pseudo-goto
                        end
                      end
                      if condition.freePlayer then
                        if true then
                          local isOk = false
                          if roomDesc.player_num and roomDesc.room_cap then
                            isOk = roomDesc.player_num < roomDesc.room_cap
                          end
                          failedCode = 10
                          if not isOk then
                            do break end -- pseudo-goto
                            else
                              break -- pseudo-goto
                            end
                          end
                      end
                      return true
                    end
                  end
                end
              end
            end
          end
      end
    until true
  end
  return false, failedCode
end

function AllRoomManager:GetMapTypeRoomCache(key)
  if self.MapTypeRoomCaches and self.MapTypeRoomCaches[key] == nil and ClassList.MapRoomDataCache then
    self.MapTypeRoomCaches[key] = ClassList.MapRoomDataCache.new()
  end
  return self.MapTypeRoomCaches[key] or {}
end

function ClientShowWaterMark()
  GetInst("UIManager"):Open("WaterMark", {disableOperateUI = true})
end

function AllRoomManager:CalculateReportTb(index)
  local roomDesc
  local roomCache = AllRoomManager.RoomsCache[index]
  if roomCache then
    if roomCache.type == AllRoomManager.RoomType.Normal then
      roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
    elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
      roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
    end
  end
  return self:CalculateRoomDescReportTb(roomDesc)
end

function AllRoomManager:CalculateRoomDescReportTb(roomDesc, index)
  if roomDesc then
    local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
    if AllRoomManager.RoomType.CloudServer == roomType or AllRoomManager.RoomType.Normal == roomType then
      local cid = "0"
      pcall(function()
        if roomDesc.fromowid and roomDesc.fromowid > 0 then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
      end)
      local stanby1_1 = 1
      local stanby1_2 = 1
      if "number" == type(roomDesc.connect_mode) then
        stanby1_1 = roomDesc.connect_mode + 1
      end
      local uniqueCode
      if roomDesc.isServer then
        stanby1_2 = 1
      elseif roomDesc.maxplayers and roomDesc.maxplayers > 6 then
        stanby1_2 = 4
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra then
          uniqueCode = t_extra.uniqueCode
          if t_extra.platform then
            if t_extra.platform == 1 then
              stanby1_2 = 3
            else
              stanby1_2 = 2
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
      local maxplayers = roomDesc.maxplayers or roomDesc.player_max or 6
      local nplayers = roomDesc.nplayers or roomDesc.player_count or 0
      local reportPing = roomDesc.lastPing or 0
      local stb3 = string.format("%s#%s#%s", tostring(reportPing), tostring(maxplayers), tostring(nplayers))
      return {
        slot = index,
        cid = tostring(cid),
        standby1 = stanby1_1 .. stanby1_2,
        standby2 = roomName,
        standby3 = stb3
      }
    elseif AllRoomManager.RoomType.QuickupCloudServer == roomType then
      return {
        slot = index,
        cid = roomDesc.aid,
        standby1 = 15,
        standby2 = roomDesc.roomid,
        standby3 = 1
      }
    end
  end
  return nil
end

AllRoomManager.ReqConnectRSRoomCache = {
  lrulist = {
    fnode = {prekey = nil, nextkey = "enode"},
    enode = {prekey = "fnode", nextkey = nil}
  },
  lrumap = {},
  len = 0
}

function AllRoomManager.ReqConnectRSRoomCache:InsertLru(prekey, curkey, data)
  if prekey and curkey and self.lrulist[prekey] and prekey ~= "enode" and self:RemoveLru(curkey) then
    local lrunode = {
      prekey = prekey,
      nextkey = self.lrulist[prekey].nextkey
    }
    self.lrulist[self.lrulist[prekey].nextkey].prekey = curkey
    self.lrulist[prekey].nextkey = curkey
    self.lrulist[curkey] = lrunode
    self.lrumap[curkey] = data
    self.len = self.len + 1
    return true
  end
  return false
end

function AllRoomManager.ReqConnectRSRoomCache:RemoveLru(curkey)
  if curkey and curkey ~= "fnode" and curkey ~= "enode" then
    if self.lrulist[curkey] then
      local temp = self.lrulist[curkey]
      self.lrulist[temp.prekey].nextkey = temp.nextkey
      self.lrulist[temp.nextkey].prekey = temp.prekey
      self.lrulist[curkey] = nil
      self.lrumap[curkey] = nil
      self.len = self.len - 1
    end
    return true
  end
  return false
end

function AllRoomManager:AddReqConnectRSRoom(roomDesc, key)
  if roomDesc and key then
    local roomDescLua = self:TransNormalRoomToLuaTb(roomDesc)
    local lurcache = self.ReqConnectRSRoomCache
    if lurcache:InsertLru("fnode", key, roomDescLua) and lurcache.len > 10 then
      lurcache:RemoveLru(lurcache.lrulist.enode.prekey)
    end
  end
end

function AllRoomManager:AddReqConnectRSRentRoom(roomDesc, key)
  if roomDesc and key then
    local roomDescLua = roomDesc
    local lurcache = self.ReqConnectRSRoomCache
    if lurcache:InsertLru("fnode", key, roomDescLua) and lurcache.len > 10 then
      lurcache:RemoveLru(lurcache.lrulist.enode.prekey)
    end
  end
end

function AllRoomManager:FindReqConnectRoom(key)
  local lurcache = self.ReqConnectRSRoomCache
  local roomDesc = lurcache.lrumap[key]
  if roomDesc then
    lurcache:InsertLru("fnode", key, roomDesc)
  end
  return roomDesc
end

function AllRoomManager:CleanReqConnectRSRoom()
  local lurcache = self.ReqConnectRSRoomCache
  repeat
  until not lurcache:RemoveLru(lurcache.lrulist.fnode.nextkey)
end

function AllRoomManager:GetJoinRoomType(roomDesc)
  local returnRoomType = 0
  if roomDesc then
    local roomType = GetInst("RoomService"):GetRoomType(roomDesc)
    if AllRoomManager.RoomType.CloudServer == roomType or AllRoomManager.RoomType.Normal == roomType then
      if roomDesc.isServer then
        returnRoomType = 1
      elseif roomDesc.extraData then
        local t_extra = JSON:decode(roomDesc.extraData)
        if t_extra and t_extra.platform then
          if t_extra.platform == 1 then
            returnRoomType = 3
          else
            returnRoomType = 2
          end
        end
      end
    elseif AllRoomManager.RoomType.QuickupCloudServer == roomType then
      returnRoomType = 4
    end
  end
  return returnRoomType
end
