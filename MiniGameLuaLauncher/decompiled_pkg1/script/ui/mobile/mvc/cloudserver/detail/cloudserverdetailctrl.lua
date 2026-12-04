local CloudServerDetailCtrl = Class("CloudServerDetailCtrl", ClassList.UIBaseCtrl)

function CloudServerDetailCtrl:Create(param)
  return ClassList.CloudServerDetailCtrl.new(param)
end

function CloudServerDetailCtrl:Init(param)
end

function CloudServerDetailCtrl:Start()
end

function CloudServerDetailCtrl:Refresh()
  getglobal("CloudServerDetail"):AddLevelRecursive()
  local info = self.model:GetIncomingParam()
  self.define.Fromowid = tostring(info.serverinfo.fromowid or 0)
  local serverid = info.serverinfo._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  if uin then
    local userdata = {uin = uin}
    
    local function callback(ret, userdata)
      self:RespPlayerProfile(ret, userdata)
      ShowLoadLoopFrame(false)
    end
    
    self:ReqPlayerProfile(uin, callback, userdata)
  end
  self.view:Refresh()
end

function CloudServerDetailCtrl:Reset()
  self.view:Reset()
end

function CloudServerDetailCtrl:CloseBtn_OnClick()
  local id = this:GetClientID()
  if id and id == 1 then
    standReportEvent("11", "MINI_MLMAP_INTRO_1", "Close", "click")
  else
    standReportEvent("11", "MINI_MLMAP_INTRO_1", "MarginClick", "click")
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function CloudServerDetailCtrl:CopyServerID()
  local info = self.model:GetIncomingParam()
  local txt_ = info.serverinfo._k_
  local copytext = string.gsub(txt_, "_", "-")
  GetClientInfo():clickCopy(copytext)
  ShowGameTipsWithoutFilter(copytext .. " " .. GetS(739), 3)
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "CloudIdDuplicate", "click", {
    cid = self.define.Fromowid
  })
end

function CloudServerDetailCtrl:LookGameBtn_OnClick()
  print("CloudServerDetailCtrl:LookGameBtn_OnClick()")
  GetInst("UIManager"):Close(self.define.uiName)
  statisticsGameEvent(701, "%s", "OnClick", "%lls", "RFIIGMB")
  local info = self.model:GetIncomingParam()
  local roomDesc = info.serverinfo
  if roomDesc.fromowid then
    standReportEvent("11", "MINI_MLMAP_INTRO_1", "Maplookup", "click", {
      cid = self.define.Fromowid
    })
    ReqMapInfo({
      roomDesc.fromowid
    }, RespShowMiniWorksMapDetailByMapID)
  else
  end
end

function CloudServerDetailCtrl:EnterMapBtn_OnClick()
  print("CloudServerDetailCtrl:EnterMapBtn_OnClick()")
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  if GetClientInfo():getNetworkState() == 2 then
    RoomUseDataTips(2)
  else
    GetInst("UIManager"):Close(self.define.uiName)
    local info = self.model:GetIncomingParam()
    if info.roomtype == 3 or info.roomtype == 4 then
      local roomDesc
      local roomCache = AllRoomManager.RoomsCache[info.cacheindex]
      if roomCache and next(roomCache) ~= nil then
        if roomCache.type == AllRoomManager.RoomType.Normal then
          roomDesc = AccountManager:getIthRoom(roomCache.roomid - 1)
        elseif roomCache.type == AllRoomManager.RoomType.CloudServer then
          roomDesc = AllRoomManager.CSRoomsList[roomCache.roomid]
        end
      end
      local external_state, external_t_scheme, external_map = GetInst("ExternalRecommendMgr"):GetJumpRoomFrameInfo()
      if external_state and roomDesc and external_t_scheme and tostring(external_t_scheme.zb_wid) == tostring(roomDesc.fromowid) then
        GetInst("ExternalRecommendMgr"):SetCurZBInfo(external_map.owid, external_t_scheme, external_map.share_version)
      end
      AllRoomManager:EnterCloudRoom()
    else
      GetInst("UIManager"):GetCtrl("CloudServerLobby"):EnterMyRoom(info.cacheindex > 0 and info.cacheindex or info.btnindex, info.csroomtype)
    end
  end
  local reportTb = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
  EnterMapReport = {
    sceneid = "11",
    cardid = "MINI_MLMAP_INTRO_1",
    compid = "JoinButton",
    standby2 = reportTb.roomName,
    cid = self.define.Fromowid,
    standby1 = "11"
  }
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "JoinButton", "click", {
    cid = self.define.Fromowid
  })
  InsertStandReportGameJoinParamArg({
    sceneid = "11",
    cardid = "MINI_MLMAP_INTRO_1",
    compid = "JoinButton",
    standby1 = "11",
    standby2 = reportTb.roomName
  })
  GetInst("ReportGameDataManager"):NewGameJoinParam("11", "MINI_MLMAP_INTRO_1", "JoinButton")
  GetInst("ReportGameDataManager"):SetGameJoinParamStandby3(reportTb.roomName)
end

function CloudServerDetailCtrl:ReqPlayerProfile(uin, callback, userdata)
  if uin == nil then
    return
  end
  local myuin = AccountManager:getUin()
  local url = g_http_root_map .. "miniw/profile/?act=getProfile&op_uin=" .. uin .. "&fast=10&" .. http_getS1Map(myuin)
  ShowLoadLoopFrame(true, "file:CloudServerDetailCtrl -- func:ReqPlayerProfile")
  ns_http.func.rpc(url, callback, userdata, nil, true)
end

function CloudServerDetailCtrl:RespPlayerProfile(ret, userdata)
  print("CloudServerDetailCtrl:RespPlayerProfile", ret)
  if ret and ret.ret == 0 and ret.profile and ret.profile.RoleInfo and userdata and userdata.uin then
    local params = {
      uin = userdata.uin,
      skinId = ret.profile.RoleInfo.SkinID,
      model = ret.profile.RoleInfo.Model,
      nickname = ret.profile.RoleInfo.NickName
    }
    self.view:ShowHeadIcon(params)
    local info = self.model:GetIncomingParam()
    self.view:RefreshDetailUI(info.serverinfo, params.nickname)
  end
end

function CloudServerDetailCtrl:RefreshViolationRef()
  local info = self.model:GetIncomingParam()
  self.view:UpdateReportBtnAndViolationBtn(info.serverinfo)
end

function CloudServerDetailCtrl:ViolationBtn_OnClick()
  local info = self.model:GetIncomingParam()
  local key = info.serverinfo._k_
  local uin, roomid = getRoomUinAndRoomID(key)
  if uin ~= AccountManager:getUin() then
    return
  end
  local roomDesc = info.serverinfo or {}
  if IsCSRoomViolation(roomDesc.open_svr) then
    if roomDesc.appeal then
      ShowGameTipsWithoutFilter(GetS(9786))
    else
      local function cbRefreshFunc()
        GetInst("UIManager"):GetCtrl("CloudServerLobby"):ShowCloudServer()
        
        GetInst("UIManager"):Close("CloudServerDetail")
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
            self:RefreshViolationRef()
            GetInst("UIManager"):GetCtrl("CloudServerLobby"):RefreshPartCellViolationRef(info.cacheindex)
          end
        end)
      end
    end
  end
end

function CloudServerDetailCtrl:ReportBtn_OnClick()
  local info = self.model:GetIncomingParam()
  local serverid = info.serverinfo._k_
  local uin, roomid = getRoomUinAndRoomID(serverid)
  local roomDesc = info.serverinfo
  local wid = 0
  if serverinfo and roomDesc.fromowid then
    wid = roomDesc.fromowid
  end
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapReport", "click", {
    cid = self.define.Fromowid
  })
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

function CloudServerDetailCtrl:CollocBtn_OnClick()
  local info = self.model:GetIncomingParam()
  local serverid = info.serverinfo._k_
  standReportEvent("11", "MINI_MLMAP_INTRO_1", "MapCollect", "click", {
    cid = self.define.Fromowid
  })
  print("CollocBtn_OnClick", CSCollectRoom:IsCollectRoom(serverid))
  if CSCollectRoom:IsCollectRoom(serverid) then
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=delCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("CollocBtn_OnClick deleteCollect", url)
        
        local function callback(ret)
          self:RespCollectRoomDelete(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  else
    threadpool:work(function()
      if ns_version and ns_version.proxy_url then
        local url = ns_version.proxy_url .. "/miniw/map?act=addCollect&uin_room_id=" .. serverid .. "&" .. http_getS1Map()
        print("CollocBtn_OnClick addCollect", url)
        
        local function callback(ret)
          self:RespCollectRoomAdd(ret)
        end
        
        ns_http.func.rpc(url, callback, nil, nil, true)
      end
    end)
  end
end

function CloudServerDetailCtrl:RespCollectRoomDelete(ret)
  print("RespCollectRoomDelete", ret)
  if ret and ret.ret and ret.ret == 0 then
    local info = self.model:GetIncomingParam()
    CSCollectRoom:DeleteCollectRoom(info.serverinfo._k_)
    self.view:UpCollocBtnIcon(false)
    local cacaheInfo = self.view:ReduceCollocNum(info)
    self.model:SetIncomingParam(cacaheInfo)
  else
    ns_error_msg.show(ret, 3)
  end
end

function CloudServerDetailCtrl:RespCollectRoomAdd(ret)
  print("RespCollectRoomAdd", ret)
  if ret and ret.ret and ret.ret == 0 then
    local info = self.model:GetIncomingParam()
    print(info, info.collect_num)
    CSCollectRoom:AddCollectRoom(info.serverinfo._k_, info.serverinfo)
    self.view:UpCollocBtnIcon(true)
    local cacaheInfo = self.view:AddCollocNum(info)
    self.model:SetIncomingParam(cacaheInfo)
  elseif ret and ret.msg and type(ret.msg) == "string" and ret.msg == "list_size_limit" then
    ShowGameTips(GetS(9701), 3)
  else
    ns_error_msg.show(ret, 3)
  end
end
