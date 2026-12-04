t_BuyCloudServerCache = {}
t_UpgradeCloudServerCache = {
  upgradelevel = {
    {},
    {},
    {},
    {},
    {},
    {}
  },
  upgradeday = {
    {},
    {},
    {},
    {},
    {},
    {}
  }
}
CSCollectRoom = {
  RoomIdList = {},
  RoomInfoList = {},
  NormalRoomList = {}
}
RecentlyCSRoom = {
  enterroom = false,
  fromwid = "",
  thumbnail_url = mapservice.thumbnailDefaultTexture,
  room_name = "",
  room_uin = 0,
  roomid = 1
}

function CSCollectRoom:SetNormalRoomList(roomList)
  self.NormalRoomList = roomList or {}
end

function CSCollectRoom:GetNormalRoomList()
  return self.NormalRoomList or {}
end

function CSCollectRoom:GetCollectRoomIdList(onlyData, notuse_cache)
  if HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() or onlyData then
    local uin = AccountManager:getUin()
    if g_HttpMergeData.getCollectList and g_HttpMergeData.getCollectList[uin] and g_HttpMergeData.getCollectList[uin].data and not notuse_cache then
      if type(g_HttpMergeData.getCollectList[uin].data) == "string" then
        g_HttpMergeData.getCollectList[uin].data = safe_string2table(g_HttpMergeData.getCollectList[uin].data)
      end
      CSCollectRoom:RespGetCollectRoomIdList(g_HttpMergeData.getCollectList[uin].data, onlyData, true)
    else
      threadpool:work(function()
        if ns_version and ns_version.proxy_url then
          local url = ns_version.proxy_url .. "/miniw/map?act=getCollectList&" .. http_getS1Map()
          
          local function callback(ret)
            CSCollectRoom:RespGetCollectRoomIdList(ret, onlyData)
          end
          
          ns_http.func.rpc(url, callback, nil, nil, true)
        end
      end)
    end
  end
end

function CSCollectRoom:RespGetCollectRoomIdList(ret, onlyData)
  print("RespGetCollectRoomIdList", ret)
  if ret and ret.collect_rent_list then
    local roomlist = {}
    for i, v in ipairs(ret.collect_rent_list) do
      table.insert(roomlist, v.id)
    end
    CSCollectRoom:ResetList(roomlist, onlyData)
    if not onlyData and AccountManager:getAccountData():getCollectUinNum() == 0 and next(roomlist) == nil then
      ShowGameTips(GetS(564), 3)
    end
  else
  end
end

function CSCollectRoom:IsCollectRoom(roomid)
  for _, v in ipairs(CSCollectRoom.RoomIdList) do
    if roomid == v then
      return true
    end
  end
  return false
end

function CSCollectRoom:RequestDelCollecRoom(roomid, callback)
  if roomid then
    local userdata = {
      serverid = roomid,
      callback = callback or function()
      end
    }
    local serverid = roomid
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=delCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("RequestDelCollecRoom deleteCollect", url)
        local callback = function(ret, userdata)
          if ret and ret.ret and ret.ret == 0 then
            CSCollectRoom:DeleteCollectRoom(userdata.serverid)
            callback(userdata.serverid)
          else
            ns_error_msg.show(ret, 3)
          end
        end
        ns_http.func.rpc(url, callback, userdata, nil, true)
      end
    end)
  end
end

function CSCollectRoom:RequestAddCollecRoom(roomid, callback)
  if roomid then
    local userdata = {
      serverid = roomid,
      callback = callback or function()
      end
    }
    local serverid = roomid
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=addCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("RequestAddCollecRoom addCollect", url)
        
        local function callback(ret, userdata)
          if ret and ret.ret and ret.ret == 0 then
            CSCollectRoom:AddCollectRoom(userdata.serverid)
            userdata.callback(userdata.serverid)
          elseif ret and ret.msg and type(ret.msg) == "string" and ret.msg == "list_size_limit" then
            ShowGameTips(GetS(9701), 3)
          else
            ns_error_msg.show(ret, 3)
          end
        end
        
        ns_http.func.rpc(url, callback, userdata, nil, true)
      end
    end)
  end
end

function CSCollectRoom:ResetList(roomlist, onlyData)
  local normalroom_number = AccountManager:getNumRoom()
  if roomlist == nil then
    if not onlyData then
      if normalroom_number == 0 then
        getglobal("CloudServerLobbyServerListEmptyFrame"):Show()
        getglobal("CloudServerLobbyServerListEmptyFrameTip"):SetText(GetS(564))
      else
        getglobal("CloudServerLobbyServerListEmptyFrame"):Hide()
      end
    end
    return
  end
  CSCollectRoom.RoomIdList = {}
  CSCollectRoom.RoomInfoList = {}
  if not onlyData and HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() then
    if #roomlist + normalroom_number == 0 then
      getglobal("CloudServerLobbyServerListEmptyFrame"):Show()
      getglobal("CloudServerLobbyServerListEmptyFrameTip"):SetText(GetS(564))
    else
      getglobal("CloudServerLobbyServerListEmptyFrame"):Hide()
    end
  end
  CSCollectRoom.RoomIdList = roomlist
  print("CSCollectRoom:ResetList", CSCollectRoom.RoomIdList)
  if next(CSCollectRoom.RoomIdList) == nil then
    return
  end
  local params = ""
  for i, v in ipairs(CSCollectRoom.RoomIdList) do
    if i == 1 then
      params = params .. v
    else
      params = params .. "," .. v
    end
  end
  if not onlyData then
    threadpool:work(function()
      local rent_server = GetRentServerByCountryCode()
      if rent_server then
        local url = rent_server .. "/miniw/rent_server?act=getRoomByList&list=" .. params .. "&" .. http_getS1Map()
        print("GetCollectRoomInfoList", url)
        
        local function callback(ret)
          CSCollectRoom:RespGetCollectRoomInfoList(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  end
end

function CSCollectRoom:RespGetCollectRoomInfoList(ret)
  print("RespGetCollectRoomInfoList", ret)
  if ret and ret.ret == 0 then
    CSCollectRoom.RoomInfoList = ret.list
    AllRoomManager:ClearAllRooms()
    AllRoomManager:UpdateNormalRooms()
    AllRoomManager:UpdateCSRooms(ret.list)
    if HasUIFrame("CloudServerLobby") and getglobal("CloudServerLobby"):IsShown() then
      GetInst("UIManager"):GetCtrl("CloudServerLobby"):UpdateCollectCSRoom()
    end
  else
    ns_error_msg.show(ret, 3)
  end
end

function CSCollectRoom:AddCollectRoom(roomid, roomInfo)
  if CSCollectRoom:IsCollectRoom(roomid) then
    return
  end
  table.insert(CSCollectRoom.RoomIdList, roomid)
  table.insert(CSCollectRoom.RoomInfoList, roomInfo)
  ShowGameTips(GetS(499))
end

function CSCollectRoom:DeleteCollectRoom(roomid)
  for i, cache in ipairs(CSCollectRoom.RoomInfoList) do
    if roomid == cache._k_ then
      table.remove(CSCollectRoom.RoomInfoList, i)
    end
  end
  for i, v in ipairs(CSCollectRoom.RoomIdList) do
    if roomid == v then
      table.remove(CSCollectRoom.RoomIdList, i)
    end
  end
  ShowGameTips(GetS(3891))
end

function CSCollectRoom:GetCSCollectRoomInfo(roomid)
  for _, v in ipairs(CSCollectRoom.RoomInfoList) do
    if roomid == v._k_ then
      return v
    end
  end
  return nil
end

function RecentlyCSRoom:AddCSRoomToRecently()
  if not RecentlyCSRoom.enterroom then
    return
  end
  local worldListRecentlyOpened = AccountManager:getMyRecentlyOpenedWorldList()
  if RecentlyCSRoom.fromwid and RecentlyCSRoom.room_name then
    worldListRecentlyOpened:saveRecentlyPlayedMap(tostring(RecentlyCSRoom.fromwid), 0, RecentlyCSRoom.thumbnail_url, "", RecentlyCSRoom.room_name, RECENTLY_CLOUDSERVER_ROOM_TYPE)
    worldListRecentlyOpened:saveLastJoinRoomInfo(RecentlyCSRoom.room_uin, tostring(RecentlyCSRoom.fromwid), tonumber(RecentlyCSRoom.roomid))
  end
  RecentlyCSRoom:ClearRoomInfo()
end

function RecentlyCSRoom:ClearRoomInfo()
  RecentlyCSRoom.enterroom = false
  RecentlyCSRoom.fromwid = ""
  RecentlyCSRoom.thumbnail_url = mapservice.thumbnailDefaultTexture
  RecentlyCSRoom.room_name = ""
  RecentlyCSRoom.room_uin = 0
  RecentlyCSRoom.roomid = 1
end

function RecentlyCSRoom:UpdateRoomInfo(fromowid, thumbnail, roomname, uin, roomid)
  RecentlyCSRoom.enterroom = true
  if fromowid == nil or uin == nil then
    RecentlyCSRoom.enterroom = false
    return
  end
  RecentlyCSRoom.fromwid = fromowid
  RecentlyCSRoom.thumbnail_url = thumbnail == nil and mapservice.thumbnailDefaultTexture or thumbnail
  RecentlyCSRoom.room_name = roomname
  RecentlyCSRoom.room_uin = uin
  RecentlyCSRoom.roomid = roomid
end

function getRoomUinAndRoomID(key)
  if key == nil then
    return
  end
  local endpos = string.find(key, "_")
  if endpos == nil then
    print("getRoomUinAndRoomID", key)
    return nil, nil
  end
  local uin = tonumber(string.sub(key, 1, endpos - 1))
  local roomid = tonumber(string.sub(key, endpos + 1))
  return uin, roomid
end

function RespHotRoomList_Cloud(ret, flushPos)
  Log("RespHotRoomList_Cloud, ret = " .. ret)
  ShowLoadLoopFrame(false)
  local t_HotOWList = {}
  local t_RecommentOWList = {}
  local owids = {}
  if ret == 0 then
    local num = AccountManager:getNumHotRoom()
    for i = 1, num do
      local desc = AccountManager:getHotRoomDesc(i - 1)
      if desc.mark == 1 then
        table.insert(t_RecommentOWList, desc)
        table.insert(t_HotOWList, desc)
        table.insert(owids, desc.owid)
      else
      end
    end
  end
  GetInst("UIManager"):GetCtrl("CloudServerLobby"):SaveMapListByType("Hot", t_HotOWList)
  print("UpdateMapListOw_begin", flushPos)
  GetInst("UIManager"):GetCtrl("CloudServerLobby"):UpdateMapListOw(flushPos)
  print("UpdateMapListOw_end")
  
  local function callback(ret)
    ShowLoadLoopFrame(false)
  end
  
  ReqMapInfo(owids, callback, nil, {"normal", "select"})
end

function ConvertTimeToUnit(second, minuint, number)
  if second <= 0 then
    return "0s"
  end
  local times = {}
  local remainder
  local unitstring = {
    "d",
    "h",
    "m",
    "s"
  }
  times[1] = math.floor(second / 86400)
  remainder = second % 86400
  times[2] = math.floor(remainder / 3600)
  remainder = remainder % 3600
  times[3] = math.floor(remainder / 60)
  times[4] = remainder % 60
  local firstunit = 0
  for i, v in ipairs(times) do
    if 0 < v then
      firstunit = i
      break
    end
  end
  local lastunit = 0
  if minuint < 5 and minuint < firstunit then
    minuint = firstunit
  end
  minuint = minuint < 5 and minuint or firstunit + number - 1 > 4 and 4 or firstunit + number - 1
  for i = minuint, 1, -1 do
    if 0 < times[i] then
      lastunit = i
      break
    end
  end
  if firstunit == 0 or lastunit == 0 then
    return "wrong second"
  end
  local string = ""
  for i, v in ipairs(times) do
    if i <= lastunit and firstunit <= i then
      string = string .. v .. unitstring[i]
    end
  end
  return string
end

function ConvertTimeToUnitFormat(second, minuint, number)
  if second <= 0 then
    return GetS(1057)
  end
  local times = {}
  local remainder
  local unitstring = {
    3118,
    4088,
    4975,
    4976
  }
  times[1] = math.floor(second / 86400)
  remainder = second % 86400
  times[2] = math.floor(remainder / 3600)
  remainder = remainder % 3600
  times[3] = math.floor(remainder / 60)
  times[4] = remainder % 60
  local firstunit = 0
  for i, v in ipairs(times) do
    if 0 < v then
      firstunit = i
      break
    end
  end
  local lastunit = 0
  if minuint < 5 and minuint < firstunit then
    minuint = firstunit
  end
  minuint = minuint < 5 and minuint or firstunit + number - 1 > 4 and 4 or firstunit + number - 1
  for i = minuint, 1, -1 do
    if 0 < times[i] then
      lastunit = i
      break
    end
  end
  if firstunit == 0 or lastunit == 0 then
    return "wrong second"
  end
  local string = ""
  for i, v in ipairs(times) do
    if i <= lastunit and firstunit <= i then
      string = string .. v .. GetS(unitstring[i])
    end
  end
  return string
end

function ShowFrameTitle_UI(ui, stringid)
  if HasUIFrame(ui) then
    getglobal(ui):SetText(GetS(stringid))
  end
end

function CompareRoomVersion(version1, version2, bits)
  local version1bit = split(version1, ".")
  local version2bit = split(version2, ".")
  for i = 1, bits do
    if tonumber(version1bit[i]) > tonumber(version2bit[i]) then
      return 1
    end
    if tonumber(version1bit[i]) < tonumber(version2bit[i]) then
      return -1
    end
  end
  return 0
end

local CloudRoomIndex = 0
local CloudRoomType = 1

function EnterCloudRoom(roomInfo, index, type)
  if roomInfo and roomInfo.wid and roomInfo.wid > 0 then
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
    local roomuin, roomid = getRoomUinAndRoomID(roomInfo._k_)
    if roomuin ~= AccountManager:getUin() then
      local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
      local roomVer = math.floor(GetClientInfo():clientVersionFromStr(roomInfo.ver) / 256)
      if myVer ~= roomVer then
        if ShowUploadVersionMsg and myVer < roomVer then
          ShowUploadVersionMsg()
        else
          ShowGameTips(GetS(572), 3)
        end
        return
      end
    end
    CloudRoomIndex = index
    CloudRoomType = type
    roomInfo.reportSlot = index
    RentPermitCtrl:SetRentRoomInfo(roomInfo)
    setCurInRoomName(roomInfo and roomInfo.room_name or "")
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

function ReqRoomCloudServerAuthority(roomuin, roomid, roomInfo, ignoreErrorTip, failCallBack)
  failCallBack = failCallBack or function()
  end
  local rent_server = GetRentServerByCountryCode()
  if rent_server then
    local url = rent_server .. "/miniw/rent_server?act=checkPW&room_uin=" .. roomuin .. "&room_id=" .. roomid .. "&" .. http_getS1Map()
    print("ReqRoomCloudServerAuthority", roomuin, url)
    local userdata = {
      roomuin = roomuin,
      roomid = roomid,
      roomInfo = roomInfo
    }
    
    local function callback(ret, userdata)
      RespRoomCloudServerAuthority(ret, userdata, ignoreErrorTip, failCallBack)
    end
    
    ns_http.func.rpc(url, callback, userdata, nil, true)
  else
    failCallBack(roomInfo._k_)
  end
end

function RespRoomCloudServerAuthority(ret, userdata, ignoreErrorTip, failCallBack)
  failCallBack = failCallBack or function()
  end
  local ShowGameTips = _G.ShowGameTips
  if ignoreErrorTip then
    function ShowGameTips()
    end
  end
  if ret and ret.ret then
    if ret.ret == 0 then
      local password = ret.pw == nil and "" or ret.pw
      ReqRoomCloudServerEnterRoom(userdata.roomInfo, password, ignoreErrorTip, failCallBack)
    elseif ret.ret == 2 then
      if userdata.roomInfo and userdata.roomInfo.maintain == 1 then
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 9547)
        failCallBack(userdata.roomInfo._k_)
        return ShowGameTips(GetS(9547), 3)
      end
      getglobal("CloudServerPassWordFramePasswordEdit"):Clear()
      getglobal("CloudServerPassWordFrameTitleFrameName"):SetText(GetS(582))
      getglobal("CloudServerPassWordFrame"):Show()
      getglobal("CloudServerPassWordFrame"):SetClientString(userdata.roomuin .. "_" .. userdata.roomid)
      getglobal("CloudServerPassWordFrame"):SetClientUserData(0, CloudRoomType)
      getglobal("CloudServerPassWordFrame"):SetClientUserData(1, CloudRoomIndex)
    end
  end
end

function ReqRoomCloudServerEnterRoom(roomInfo, password, ignoreErrorTip, failCallBack)
  failCallBack = failCallBack or function()
  end
  local serverid = roomInfo._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  threadpool:work(function()
    local rent_server = GetRentServerByCountryCode()
    if rent_server then
      local url = rent_server .. "/miniw/rent_server?act=enter_room&room_uin=" .. uin .. "&room_id=" .. roomid .. "&password=" .. password .. "&" .. http_getS1Map()
      local userdata = {
        key = serverid,
        roomDesc = roomInfo,
        password = password
      }
      
      local function callback(ret, userdata)
        if not getglobal("LoadingFrame"):IsShown() and not ClientCurGame:isInGame() then
          RespRoomCloudServerEnterRoom(ret, userdata, ignoreErrorTip, failCallBack)
        end
      end
      
      ns_http.func.rpc(url, callback, userdata, nil, true)
    else
      failCallBack(userdata.roomInfo._k_)
    end
  end)
end

function standReportCloudServerEnterRoom(roomInfo)
  local stanby1_1, stanby1_2 = "", ""
  local stanby2 = ""
  local cid = 0
  local reportSlot = CurChooseRoomIdx
  if roomInfo then
    cid = roomInfo.wid
    stanby1_1 = "1"
    stanby1_2 = "1"
    local _, roomID = getRoomUinAndRoomID(roomInfo._k_)
    stanby2 = roomID
    reportSlot = roomInfo.reportSlot or CurChooseRoomIdx
  end
  EnterMapReport = {
    cid = tostring(cid),
    standby1 = tostring(stanby1_1) .. stanby1_2,
    slot = reportSlot
  }
  InsertStandReportGameJoinParamArg({
    standby1 = EnterMapReport.standby1,
    stanby2 = stanby2,
    slot = reportSlot
  })
  GetInst("ReportGameDataManager"):SetCId(cid)
  GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(stanby2)
  GetInst("ReportGameDataManager"):SetJoinSlot(reportSlot)
end

function RespRoomCloudServerEnterRoom(result, userdata, ignoreErrorTip, failCallBack)
  failCallBack = failCallBack or function()
  end
  local ShowGameTips = _G.ShowGameTips
  if ignoreErrorTip then
    function ShowGameTips()
    end
  end
  if t_autojump_service and t_autojump_service.play_together and t_autojump_service.play_together.isLoginRoomServer then
    t_autojump_service.play_together.isLoginRoomServer = false
  end
  local roomDesc = userdata.roomDesc
  if result and result.ret and result.ret == 0 then
    local auth = result.room_auth == nil and "" or result.room_auth
    AccountManager:setCloudServerAuth(auth)
    if roomDesc then
      roomDesc.ip = result.room_info.ip
      roomDesc.port = result.runtime.port or 0
      roomDesc.player_count = result.runtime.player_count
      if roomDesc.port == 0 then
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 12312)
        failCallBack(roomDesc._k_)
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
        AllRoomManager:AddReqConnectRSRentRoom(roomDesc, roomDesc._k_)
        statistics_9502_handler.OnEnterRoomResultStatistics(true)
        ShowLoadLoopFrame(true, "file:CloudServerInterface -- func:RespRoomCloudServerEnterRoom")
        if GetInst("ComeBackSysConfig"):IsNeedReportEvent(4) then
          GetInst("ComeBackSysConfig"):RequestEvent(4)
        end
        standReportCloudServerEnterRoom(roomDesc)
        if NewbieGuideManager and NewbieGuideManager:IsSwitch() then
          NewbieGuideManager:CloseRecommendMapAndMark()
        end
        NewBattlePassEventOnTrigger("mulgame")
      else
        statistics_9502_handler.OnEnterRoomResultStatistics(false, 573)
        failCallBack(roomDesc._k_)
        return ShowGameTips(GetS(573), 3)
      end
    end
  elseif result and result.msg == "error_expire_time" then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9590)
    ShowGameTips(GetS(9590) .. ":0", 3)
    failCallBack(roomDesc._k_)
  elseif result and result.msg == "passcard_expire_time" then
    MessageBox(4, GetS(9800))
    failCallBack(roomDesc._k_)
  elseif result and result.ret and result.ret == 10 then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9807)
    ShowGameTips(GetS(9807), 3)
    failCallBack(roomDesc._k_)
  elseif result and result.ret and result.ret == 11 then
    statistics_9502_handler.OnEnterRoomResultStatistics(false, 9844)
    ShowGameTips(GetS(9844), 3)
    failCallBack(roomDesc._k_)
  else
    local str = ns_error_msg.show(result, 3)
    statistics_9502_handler.OnEnterRoomResultStatistics(false, str)
    ShowLoadLoopFrame(false)
    HideLoadingIndicator()
    failCallBack(roomDesc._k_)
  end
end

function HandleRoomRSRentConnect(result, detailreason)
  if AllRoomManager:IsCSExtraRoom(detailreason) then
    HandleShareRoomRSRentConnect(result, detailreason)
    AllRoomManager:ClearCSExtraRoom()
    CloseRoomFrame()
    return
  else
    HandleShareRoomRSRentConnect(result, detailreason)
  end
end

function GetCurrentCSRoomId(isexit)
  local rent_room_id = ""
  if AccountManager:getMultiPlayer() > 0 and ROOM_SERVER_RENT == GetGameInfo():GetRoomHostType() then
    rent_room_id = CloudServerRoomAuthorityMgr.CurrentKey
  end
  if isexit then
    rent_room_id = CloudServerRoomAuthorityMgr.CurrentKey
  end
  print("GetCurrentCSRoomId", rent_room_id)
  return rent_room_id
end

function EnterWorld_ExtraSet(csroomid, type)
  if type == 1 then
    GetGameInfo():SetRoomHostType(ROOM_BY_PLAYER)
  end
  CloudServerRoomAuthorityMgr.CurrentKey = csroomid
end

function GetCurrentCSPlatform()
  local platform = ""
  platform = GetClientInfo():getPlatformStr()
  return platform
end

function HandleShareRoomRSRentConnect(result, detailreason)
  HideLoadingIndicator()
  RoomCloseCircleFlag()
  if result == 9 then
    local cloudRoomInfo = {
      isOneKeyRentRoom = true,
      room_id = detailreason,
      room_uin = 1000,
      room_name = CloudRoomEntranceCtrl.roomName,
      player_count = CloudRoomEntranceCtrl.playerNum,
      player_max = CloudRoomEntranceCtrl.maxplayers,
      ver = GetClientInfo():GetClientVersion(),
      fromowid = CloudRoomEntranceCtrl.curAid,
      _k_ = CloudRoomEntranceCtrl._k_,
      auth = CloudRoomEntranceCtrl.auth,
      friend_interact = CloudRoomEntranceCtrl.friend_interact,
      isCloudArchive = CloudRoomEntranceCtrl.isCloudArchive,
      gameLabel = CloudRoomEntranceCtrl.gameLabel,
      worldType = CloudRoomEntranceCtrl.worldType
    }
    if CloudRoomEntranceCtrl.isCloudArchive and CloudRoomEntranceCtrl._k_ then
      cloudRoomInfo.room_uin = getRoomUinAndRoomID(CloudRoomEntranceCtrl._k_)
    end
    gCacheRoomInfo(cloudRoomInfo)
    print("\230\184\184\230\136\143\232\161\140\228\184\186\229\159\139\231\130\185>>detailreason=", detailreason)
    if AccountManager:requestJoinRentWorld(0, detailreason) then
      local uin, roomid = 1000, 1
      if CloudRoomEntranceCtrl.isDoCloudServerProcess then
        local _worldId = CloudRoomEntranceCtrl.curAid
        if GetInst("MiniUIGuideMgr"):GetEnterFromV3Maptype() then
          local _data = GetInst("MiniUIGuideMgr"):GetReportTable()
          _data.cid = _worldId
          GetInst("ReportGameDataManager"):NewGameJoinParam("3910", "NEW_PLAYER_CONTENT", "prefer_label")
          standReportEvent(3910, "NEW_PLAYER_CONTENT", "prefer_label", "cloud_join", _data)
        elseif GetInst("MiniUIGuideMgr"):GetEnterFromV2Maptype() then
          standReportEvent(3910, "NEW_GUIDE_CREATE_WORLD", "popup", "cloud_join", {cid = _worldId})
        elseif GetInst("MiniUIGuideMgr"):GetEnterFromMapPopup() then
          standReportEvent(3910, "NEW_PLAYER_MAP", "prefer_label", "cloud_join", {cid = _worldId})
        elseif GetInst("MiniUIGuideMgr"):GetEnterFromCreateRole() then
          standReportEvent(3910, "NEW_GUIDE_ROLE_PAGE", "GuideQuestion", "cloud_join", {cid = _worldId})
        else
          CloudRoomEntranceCtrl.CloudServerReport("cloud_join")
        end
        standReportEvent("1003", "MINI_GAMEOPEN_GAME_1", "-", "ping", {
          standby3 = AccountManager:getSelfPing()
        })
        setCurInRoomName(cloudRoomInfo.room_name)
        CloudRoomEntranceCtrl.enterCount = 0
        GetGameInfo():SetCurrentRentRoomId(1)
        GetGameInfo():SetCurrentRentRoomUin(1000)
        if string.len(detailreason) < 36 then
          uin, roomid = getRoomUinAndRoomID(detailreason)
        end
        RecentlyCSRoom:UpdateRoomInfo(cloudRoomInfo.fromowid, "", cloudRoomInfo.room_name, 0, 1)
        RentPermitCtrl:SetRentRoomInfo(cloudRoomInfo)
        ReqMapInfo({
          CloudRoomEntranceCtrl.curAid
        }, function(maps)
          local mapInfo
          if maps and 0 < #maps then
            mapInfo = maps[1]
          end
          if not mapInfo then
            return
          end
          local gamelabel = AllRoomManager:GetRoomLabel(mapInfo.label, mapInfo.worldtype)
          RoomInteractiveData.cur_gameLabel = gamelabel
          print("Harkey151 exdataStr: ", gamelabel)
        end)
        RoomInteractiveData.curRoomName = cloudRoomInfo.room_name
      else
        uin, roomid = getRoomUinAndRoomID(detailreason)
      end
      if roomid then
        GetGameInfo():SetCurrentRentRoomId(roomid)
        GetGameInfo():SetCurrentRentRoomUin(uin)
      end
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason) or GetInst("CloudArchiveService"):GetOtherPlayerArchiveData(detailreason, nil, true)
      if roomDesc then
        RecentlyCSRoom:UpdateRoomInfo(roomDesc.fromowid, roomDesc.thumbnail, roomDesc.room_name, uin, roomid)
        MapRewardClass:SetMapsReward(roomDesc.fromowid)
        if roomDesc.fromowid then
          DeveloperFromOwid = roomDesc.fromowid
        end
        roomDesc.isCloudRoom = true
        local gamelabel = AllRoomManager:GetRoomLabel(roomDesc.label, roomDesc.worldtype)
        RoomInteractiveData.curMapwid = roomDesc.fromowid
        RoomInteractiveData.connect_mode = roomDesc.connect_mode
        RoomInteractiveData.curRoomName = roomDesc.room_name
        RoomInteractiveData.cur_gameLabel = gamelabel
        local statisticsParam = GetRoomParamByRoomDesc(roomDesc)
        StatisticsTools:joinRoom(false, gamelabel, SAID_JoinRoomEx, statisticsParam.roomID, statisticsParam.roomType, statisticsParam.roomOwnner)
        reportGameJoinCall(2, roomDesc, cloudRoomInfo)
        ReportGameJoinLoadCall(2, roomDesc, cloudRoomInfo)
        local cid = "0"
        if roomDesc and roomDesc.fromowid > 0 then
          cid = tostring(roomDesc.fromowid)
        elseif roomDesc.owid and 0 < roomDesc.owid then
          cid = tostring(roomDesc.owid)
        elseif roomDesc.wid and 0 < roomDesc.wid then
          cid = tostring(roomDesc.wid)
        elseif roomDesc.map_type then
          cid = roomDesc.map_type
        end
        newlobby_SaveMapHistory(cid)
      else
        StatisticsTools:joinRoom(false, 0, SAID_JoinRoomEx, "0", "3", "")
        reportGameJoinCall(2, roomDesc, cloudRoomInfo)
        ReportGameJoinLoadCall(2, roomDesc, cloudRoomInfo)
      end
      WWW_ma_multigame()
      NewBattlePassEventOnTrigger("mulgame")
    end
    local isMiniworksOneKeyEnterRoom = false
    if GetMiniWorksOneKeyEnterRoomState() == 2 then
      SetMiniWorksOneKeyEnterRoomState(0)
      isMiniworksOneKeyEnterRoom = true
    end
    EnterGameFromShopSkinDisplay()
    getglobal("MiniWorksFrame"):Hide()
    if HasUIFrame("ArchiveInfoFrameEx") and getglobal("ArchiveInfoFrameEx"):IsShown() then
      GetInst("UIManager"):Close("ArchiveInfoFrameEx")
    end
    getglobal("FriendChatFrame"):Hide()
    showRoomFrameFromCloudServer = true
    getglobal("FriendFrame"):Hide()
    CloseRoomFrame()
    HideLobby()
    local ComebackFrame = getglobal("ComeBackFrame")
    if ComebackFrame and ComebackFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomSuccess(result, cid)
    end
    local MapRoomFrame = getglobal("MapRoom")
    if MapRoomFrame and MapRoomFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomSuccess(result, cid)
    end
    if not getglobal("LoadingFrame"):IsShown() then
      GetInst("UIManager"):HideAll()
      GetInst("MiniUIManager"):removeAllUIExceptKeep()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
    end
  else
    if CloudRoomEntranceCtrl.isDoCloudServerProcess then
      CloudRoomEntranceCtrl.RepeatReqCloudRoom()
      CloudRoomEntranceCtrl.isDoCloudServerProcess = false
    end
    local ComebackFrame = getglobal("ComeBackFrame")
    if ComebackFrame and ComebackFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("ComeBackFrame"):EnterRoomFail(result, cid)
    end
    local _, _, catchFailedCode = GetInst("RoomMatchingManager"):RoomEnterFailed(detailreason or "", nil, nil, result)
    if not catchFailedCode then
      reportGameJoinCallFailed1(result, AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason))
    end
    local MapRoomFrame = getglobal("MapRoom")
    if MapRoomFrame and MapRoomFrame:IsShown() then
      local roomDesc = AllRoomManager:GetCSRoomDescByKey(detailreason) or AllRoomManager:FindReqConnectRoom(detailreason)
      local cid = "0"
      if roomDesc then
        cid = roomDesc.fromowid
      end
      GetInst("UIManager"):GetCtrl("MapRoom"):EnterRoomFail(result, cid)
    end
  end
end

function ShowCloudServerRoomDetail(roomDesc, index, roomtype)
  CloudRoomIndex = index
  CloudRoomType = roomtype
  local serverid = roomDesc._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  if uin == nil or roomid == nil then
    return
  end
  local params = {
    serverinfo = roomDesc,
    roomid = roomid,
    roomtype = roomtype,
    cacheindex = index
  }
  GetInst("UIManager"):Open("CloudServerDetail", params)
end

function EnterShareCloudRoom(roomuin, roomid, password, version)
  if roomuin ~= AccountManager:getUin() then
    local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
    local roomVer = version
    if myVer ~= roomVer then
      if ShowUploadVersionMsg and myVer < roomVer then
        ShowUploadVersionMsg()
      else
        ShowGameTips(GetS(572), 3)
      end
      return false
    end
  end
  threadpool:work(function()
    local roomlist = GetInst("RoomService"):ReqRoomListByUinSync(roomuin, roomid, nil, {outtime = 10}) or {}
    if 0 < #roomlist then
      ReqRoomCloudServerEnterRoom(roomlist[1], password)
    else
      statistics_9502_handler.OnEnterRoomResultStatistics(false, 12312)
      print("hrl cloud invite find room nil")
      ShowGameTips(GetS(12312), 3)
    end
  end)
  return true
end

function SetCloudRoomModInfo(roomDesc)
  local extradata = {}
  if roomDesc.modurl then
    extradata.modurl = roomDesc.modurl
  else
    extradata.modurl = ""
  end
  if roomDesc.roomMods then
    extradata.modurl = roomDesc.roomMods
  else
    extradata.modurl = ""
  end
  if roomDesc.roomUILibs then
    extradata.uilibsurl = roomDesc.roomUILibs
  else
    extradata.uilibsurl = ""
  end
  if roomDesc.czb_uuid and roomDesc.czb_uuid ~= -1 and roomDesc.czb_uuid ~= "" then
    extradata.modUuids = {
      roomDesc.czb_uuid
    }
  else
    extradata.modUuids = {}
  end
  if roomDesc.roomAudioConfig then
    extradata.audioconfigurl = roomDesc.roomAudioConfig
  else
    extradata.audioconfigurl = ""
  end
  if roomDesc.roomTranslate then
    extradata.translate = roomDesc.roomTranslate
  else
    extradata.translate = ""
  end
  CurrentCloudRoomFromowid = roomDesc.fromowid
  AccountManager:setCloudServerRoomExtraData(JSON:encode(extradata))
end

function Update_RoomTagInfo(label, roomtype, tagIcon, tagFont)
  local gameLabel = label == nil and 0 or label
  if gameLabel == 0 then
    gameLabel = GetLabel2Owtype(roomtype)
  end
  tagIcon:Show()
  SetRoomTag(tagIcon, tagFont, gameLabel, nil, roomtype)
  SetRoomSubdivideLabel(tagFont, gameLabel, roomtype)
end

function SetRoomTag(icon, font, index, iconcheck, roomtype)
  GetInst("MapKindMgr"):ShowKind(index, 1, 1, roomtype, font, icon, nil)
end

function SetRoomSubdivideLabel(font, gameLabel, gameType)
  print("SetRoomSubdivideLabel(font,gameLabel,gameType) " .. gameLabel .. " " .. (gameType or "nil"))
  if not font then
    return
  end
  if gameLabel == 2 then
    if gameType == 0 then
      font:SetText(GetS(33000))
    elseif gameType == 3 then
      font:SetText(GetS(33002))
    elseif gameType == 6 then
      font:SetText(GetS(33001))
    end
  elseif gameLabel == 3 then
    if gameType == 1 then
      font:SetText(GetS(33003))
    elseif gameType == 4 then
      font:SetText(GetS(33004))
    end
  end
end

function CloudServerLobbyMyServerList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CloudServerLobby"):UpdatePartCell(index)
end

function CloudServerLobbyMyServerList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("CloudServerLobby"):GetPartCellCount()
end

function CloudServerLobbyMyServerList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("CloudServerLobby"):GetPartCellSize(index)
end

function CloudServerLobbyMyServerList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function setCurInRoomName(room_name)
  if room_name == nil then
    RoomInteractiveData.curInRoomName = ""
  else
    RoomInteractiveData.curInRoomName = room_name
  end
end

function IsCSRoomViolation(open_svr)
  return open_svr == 4 or open_svr == 14
end

function IsCSNoticeInLock(notice_lock_time)
  if not notice_lock_time then
    return false
  end
  if notice_lock_time == 4294967295 or notice_lock_time > getServerTime() then
    return true
  end
  return false
end

function GetCSRoomNameShow(roomDesc)
  if not roomDesc or not roomDesc._k_ then
    return ""
  end
  if roomDesc.room_name_stat == 0 then
    local roomUin, _ = getRoomUinAndRoomID(roomDesc._k_)
    local myUin = AccountManager:getUin()
    if roomUin == myUin then
      if roomDesc.room_name and roomDesc.room_name ~= "" then
        return roomDesc.room_name
      else
        return roomDesc.origin_name or ""
      end
    else
      return roomDesc.origin_name or ""
    end
  elseif roomDesc.room_name_stat == 4 then
    return roomDesc.origin_name or ""
  elseif roomDesc.room_name and roomDesc.room_name ~= "" then
    return roomDesc.room_name
  else
    return roomDesc.origin_name or ""
  end
  return ""
end

function GetCSRoomMemoShow(roomDesc)
  if not roomDesc or not roomDesc._k_ then
    return ""
  end
  if roomDesc.room_memo_stat == 0 then
    local roomUin, _ = getRoomUinAndRoomID(roomDesc._k_)
    local myUin = AccountManager:getUin()
    if roomUin == myUin then
      return roomDesc.room_memo or ""
    else
      return roomDesc.origin_memo or ""
    end
  elseif roomDesc.room_memo_stat == 4 then
    return roomDesc.origin_memo or ""
  else
    return roomDesc.room_memo or ""
  end
  return ""
end

function GetRoomParamByRoomDesc(roomDesc)
  local StatisticsRoomParam = {
    roomId = "",
    roomType = "",
    roomOwnner = ""
  }
  if not roomDesc then
    return StatisticsRoomParam
  end
  if roomDesc._k_ then
    local uin, roomid = getRoomUinAndRoomID(roomDesc._k_)
    StatisticsRoomParam.roomID = tostring(roomid)
    StatisticsRoomParam.roomType = "3"
    StatisticsRoomParam.roomOwnner = tostring(uin)
  else
    StatisticsRoomParam.roomID = ""
    StatisticsRoomParam.roomOwnner = tostring(roomDesc.owneruin)
    if roomDesc.isServer then
      StatisticsRoomParam.roomType = "4"
    elseif roomDesc.extraData then
      local t_extra = JSON:decode(roomDesc.extraData)
      if t_extra then
        if t_extra.platform == 1 then
          StatisticsRoomParam.roomType = "2"
        else
          StatisticsRoomParam.roomType = "1"
        end
      end
    else
      StatisticsRoomParam.roomType = "1"
    end
  end
  return StatisticsRoomParam
end

function ReportCSRoom(roomDesc)
  if roomDesc then
    local serverid = roomDesc._k_
    local uin, roomid = getRoomUinAndRoomID(serverid)
    local wid = 0
    if serverinfo and roomDesc.fromowid then
      wid = roomDesc.fromowid
    end
    GetInst("UIManager"):Open("CloudServerReportingSys", {
      tid = 110,
      opUin = uin,
      nickname = "",
      wid = wid,
      title = GetS(10517) .. "#c1ec832" .. GetS(10569),
      roomId = roomid,
      exitCleaning = true
    })
  end
end

function GetCSCollectRoom()
  return CSCollectRoom
end
