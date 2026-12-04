local FriendTraceMgr = Class("FriendTraceMgr")
local G_FriendTable = _G

function FriendTraceMgr:GetInst()
  if not G_FriendTable.FriendTraceMgr then
    G_FriendTable.FriendTraceMgr = ClassList.FriendTraceMgr.instance()
    G_FriendTable.FriendTraceMgr:AfterInit()
  end
  return G_FriendTable.FriendTraceMgr
end

function FriendTraceMgr:AfterInit()
  print("=======FriendTraceMgr:Init()=======")
  self.define = {}
  self.data = {}
  self.data.rptCache = {}
  self.define.traceConfirmReqOutTime = 11
  self.define.traceConfirmHostOpOutTime = 10
  self.define.traceConfirmRspBoxOutTime = 30
  self.define.traceReserveTimeInGame = 5
  self.define.accpetTraceValidTime = 300
  self.define.rejectTraceValidTime = 3600
  self.define.traceConfirmStep = {
    None = 1,
    Req = 2,
    Allow = 3,
    Reject = 4
  }
  self.define.acptValue = {
    Ignore = 0,
    Allow = 1,
    Reject = 2
  }
  self.define.trackType = {
    NotInGame = -1,
    Forbidden = -2,
    InTeamGame = -3,
    SingleGame = -4,
    Direct = 0,
    Confirm = 1
  }
  self.define.msgHandler = {}
  self:InitData()
  self:InitMsgHandler()
end

function FriendTraceMgr:InitData()
  self.localCfg = {}
end

function FriendTraceMgr:CheckInGameCondition()
  if ClientCurGame and ClientCurGame:isInGame() then
    return RoomInteractiveData:IsSocialHallRoom()
  else
    return true
  end
end

function FriendTraceMgr:RegisterServiceListeners()
  if AccountManager and type(AccountManager.service) == "table" then
    print("FriendTraceMgr do register")
    AccountManager.service:listento("FriendTraceMgr.trace_confirm_req", self.define.msgHandler.TraceConfirm_Req)
    AccountManager.service:listento("FriendTraceMgr.trace_confirm_resp", self.define.msgHandler.TraceConfirm_Resp)
    AccountManager.service:listento("FriendTraceMgr.will_join_by_invite", self.define.msgHandler.WillJoinByInvite_Req)
  end
end

function FriendTraceMgr:InitMsgHandler(uin)
  local function pack(funcName)
    local function handler(...)
      local inst = FriendTraceMgr:GetInst()
      
      if inst[funcName] then
        inst[funcName](inst, ...)
      end
    end
    
    return handler
  end
  
  self.define.msgHandler.TraceConfirm_Req = pack("__OnMsg_TraceConfirm_Req")
  self.define.msgHandler.TraceConfirm_Resp = pack("__OnMsg_TraceConfirm_Resp")
  self.define.msgHandler.WillJoinByInvite_Req = pack("__OnMsg_Will_Join_By_Invite")
end

function FriendTraceMgr:__OnMsg_TraceConfirm_Req(uin, param)
  print("FriendTraceMgr __OnMsg_TraceConfirm_Req" .. tostring(uin))
  self:__PopTraceConfirmMsgBox(uin, param)
end

function FriendTraceMgr:__OnMsg_TraceConfirm_Resp(uin, param)
  print("FriendTraceMgr __OnMsg_TraceConfirm_Resp" .. tostring(uin))
  if param then
    if param.acptValue == self.define.acptValue.Reject then
      self:__UpdateTraceInfo(uin, self.define.traceConfirmStep.Reject, param.outTime, param.hostGameTk)
    elseif param.acptValue == self.define.acptValue.Allow then
      self:__UpdateTraceInfo(uin, self.define.traceConfirmStep.Allow, param.outTime, param.hostGameTk)
      self:__PopAllowTraceMsgBox(uin, param)
    elseif param.acptValue == self.define.acptValue.Ignore then
      self:__UpdateTraceInfo(uin, self.define.traceConfirmStep.None, 0, param.hostGameTk)
    end
  end
end

function FriendTraceMgr:__OnMsg_Will_Join_By_Invite(uin, param)
  print("FriendTraceMgr __OnMsg_Will_Join_By_Invite" .. tostring(uin))
end

function FriendTraceMgr:ReqTrace(desUin, rptInfo)
  if not desUin then
    return
  end
  rptInfo = rptInfo or {}
  local fridData = GetFriendDataByUin(desUin, true, true) or {}
  local ingameExdata = fridData.ingame_exdata
  if not ingameExdata then
    return
  end
  self:CommReqTrace(desUin, ingameExdata, rptInfo)
end

function FriendTraceMgr:CommReqTrace(desUin, ingameExdata, rptInfo)
  if not desUin or not ingameExdata then
    return
  end
  rptInfo = rptInfo or {}
  local roomID = ingameExdata.roomID
  local roomType = GetInst("RoomService"):GetRoomTypeByID(roomID)
  if gFunc_GetHomeGardenWorldIDByUin then
    local homeWorldId = gFunc_GetHomeGardenWorldIDByUin(desUin)
    if homeWorldId == roomID then
      if rptInfo.bolReport then
        GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby1(GetInst("ReportGameDataManager"):GetGameJoinBeforeStageDefine().goFriendHomeLandFail)
      end
      EnterFriendHomeMap(desUin)
      return
    end
  end
  if rptInfo.bolReport then
    GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby1(GetInst("ReportGameDataManager"):GetGameJoinBeforeStageDefine().dealRoomInfoFail)
    GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby4(roomType)
    GetInst("ReportGameDataManager"):SetJoinFailedParamStandby4(roomType)
  end
  if GetInst("SocialHallDataMgr") and ingameExdata.isSocialHallRoom then
    GetInst("SocialHallDataMgr"):RecordSocialRoom(ingameExdata.roomtype, ingameExdata.roomID)
    GetInst("SocialHallDataMgr"):ReqjoinDesSocialScene(ingameExdata.roomID, rptInfo)
    return
  end
  if roomType == AllRoomManager.RoomType.Normal then
    self:__TraceNormal(desUin, ingameExdata, rptInfo)
    return
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    if ingameExdata.isCloudArchive then
      local roomUin, rid = getRoomUinAndRoomID(roomID)
      GetInst("CloudArchiveService"):ReqLoadCloudArchiveInfo(roomUin, roomID, function(roomInfo)
        if ClientCurGame and ClientCurGame:isInGame() then
          EnterMainMenuInfo.GotoTraceFrid = {uin = desUin, rptInfo = rptInfo}
          GoToMainMenu()
        else
          GetInst("CloudArchiveService"):EnterCloudArchiveGame(roomInfo)
        end
      end)
    else
      if rptInfo.bolReport then
        GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby3(roomID)
        GetInst("ReportGameDataManager"):SetJoinFailedParamStandby3(roomID)
      end
      local roomUin, rid = getRoomUinAndRoomID(roomID)
      if roomUin and rid then
        local roomlist, loginSuc, returnCode = GetInst("RoomService"):ReqRoomListByUinSync(roomUin, rid, true, {connect_mode = "any"})
        roomlist = roomlist or {}
        if not loginSuc then
          ShowGameTips(GetS(146), 3)
          if rptInfo.bolReport then
            ReportBeforeJoinFailedCall(GetS(146))
          end
          return
        end
        local roomDesc = roomlist[1]
        if roomDesc then
          GetInst("ReportGameDataManager"):SetBefJoinFailedParamByRoomNums(roomDesc.player_max, roomDesc.player_count)
          GetInst("ReportGameDataManager"):SetJoinFailedParamByRoomNums(roomDesc.player_max, roomDesc.player_count)
          local check = self:__BeforeEnterRoom(roomDesc, roomType, rptInfo.bolReport)
          if check then
            if ClientCurGame and ClientCurGame:isInGame() then
              EnterMainMenuInfo.GotoTraceFrid = {uin = desUin, rptInfo = rptInfo}
              GoToMainMenu()
            else
              GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
            end
          end
          return
        elseif rptInfo.bolReport then
          if returnCode ~= nil then
            ReportBeforeJoinFailedCall("get CloudServer room info failed,result:" .. returnCode)
          else
            ReportBeforeJoinFailedCall("get CloudServer room info failed")
          end
        end
      end
    end
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    if rptInfo.bolReport then
      GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby3(roomID)
      GetInst("ReportGameDataManager"):SetJoinFailedParamStandby3(roomID)
    end
    local csroomdesc = GetInst("RoomService"):ReqQueryQuickupCSRoom(roomID)
    if csroomdesc then
      GetInst("ReportGameDataManager"):SetBefJoinFailedParamByRoomNums(csroomdesc.room_cap, csroomdesc.player_num)
      GetInst("ReportGameDataManager"):SetJoinFailedParamByRoomNums(csroomdesc.room_cap, csroomdesc.player_num)
      csroomdesc.lcl_outTime = os.time() + 1
      local check = self:__BeforeEnterRoom(csroomdesc, roomType, rptInfo.bolReport)
      if check then
        if ClientCurGame and ClientCurGame:isInGame() then
          EnterMainMenuInfo.GotoTraceFrid = {uin = desUin, rptInfo = rptInfo}
          GoToMainMenu()
        else
          GetInst("RoomService"):EnterRoomByDesc(0, false, csroomdesc)
        end
      end
      return
    elseif rptInfo.bolReport then
      ReportBeforeJoinFailedCall("get QuickupCloudServer room info failed")
    end
    ShowGameTips(GetS(26014), 3)
    return
  end
  ShowGameTips(GetS(9319), 3)
end

function FriendTraceMgr:SendTraceConfirmResp(desUin, acptValue, outTime, hostGameTk)
  local param = {
    acptValue = acptValue,
    outTime = outTime or 0,
    hostGameTk = hostGameTk
  }
  AccountManager:routemore("FriendTraceMgr.trace_confirm_resp", tostring(desUin), param)
end

function FriendTraceMgr:RefreshTrackBtn(trackBtn, fridUin, ingameExdata)
  if not trackBtn then
    return false
  end
  local bgkAllow = getglobal(trackBtn:GetName() .. "BkgAllow")
  local bgkApply = getglobal(trackBtn:GetName() .. "BkgApply")
  local bgkProcessing = getglobal(trackBtn:GetName() .. "BkgProcessing")
  local bgkReject = getglobal(trackBtn:GetName() .. "BkgReject")
  trackBtn:Hide()
  bgkAllow:Show()
  bgkApply:Hide()
  bgkProcessing:Hide()
  bgkReject:Hide()
  trackBtn:Enable(false)
  trackBtn:SetGray(false)
  if not ingameExdata then
    local fridData = GetFriendDataByUin(fridUin)
    if fridData and fridData.is_online and fridData.is_ingame then
      ingameExdata = fridData.ingame_exdata
    else
      trackBtn:SetGray(true)
      trackBtn:Disable(false)
      return false
    end
  end
  if not ingameExdata then
    return false
  end
  if ingameExdata.canFriendTrace then
    trackBtn:Show()
    bgkAllow:Show()
    if ingameExdata.isP2pSingleRoom then
      self:RptTraceBtnStatus(fridUin, ingameExdata.hostGameTk, self.define.traceConfirmStep.Allow)
    end
    local bolGray = false
    local myVer = math.floor(GetClientInfo():GetClientVersion() / 256)
    if ingameExdata.roomHostClientVer == nil then
      bolGray = true
    elseif myVer ~= ingameExdata.roomHostClientVer then
      bolGray = true
    end
    if ingameExdata.bolSettlement ~= nil and ingameExdata.bolSettlement then
      bolGray = true
    end
    if ingameExdata.bolJoinWhenPlaying ~= nil and ingameExdata.bolJoinWhenPlaying == false then
      bolGray = true
    end
    if not self:CheckInGameCondition() or ingameExdata.curPlayerNum >= ingameExdata.maxPlayerNum then
      bolGray = true
    end
    trackBtn:SetGray(bolGray)
    return true
  end
  if ingameExdata.canConfirmTrace then
    trackBtn:Show()
    bgkAllow:Hide()
    local confirmStep = self:__TraceConfirmStep(fridUin, ingameExdata.hostGameTk)
    if confirmStep == self.define.traceConfirmStep.Allow then
      trackBtn:Show()
      bgkAllow:Show()
    elseif confirmStep == self.define.traceConfirmStep.Reject then
      trackBtn:Show()
      bgkReject:Show()
      trackBtn:SetGray(true)
      trackBtn:Disable(false)
    elseif confirmStep == self.define.traceConfirmStep.Req then
      trackBtn:Show()
      bgkProcessing:Show()
      trackBtn:SetGray(true)
      trackBtn:Disable(false)
    else
      trackBtn:Show()
      bgkApply:Show()
    end
    if ingameExdata.isP2pSingleRoom then
      self:RptTraceBtnStatus(fridUin, ingameExdata.hostGameTk, confirmStep)
    end
    return true
  end
  return false
end

function FriendTraceMgr:GetFridTrackState(fridUin)
  local retCanTrack = self.define.trackType.NotInGame
  local retStep = self.define.traceConfirmStep.None
  local ingameExdata
  if not fridUin then
  else
    repeat
      local fridData = GetFriendDataByUin(fridUin)
      if not fridData then
        retCanTrack = self.define.trackType.NotInGame
      elseif not (fridData.is_online and fridData.is_ingame) or "table" ~= type(fridData.ingame_exdata) then
        retCanTrack = self.define.trackType.NotInGame
      else
        retCanTrack, retStep, ingameExdata = self:GetTrackStatebyInGameExData(fridUin, fridData.ingame_exdata)
        break -- pseudo-goto
      end
    until true
  end
  return retCanTrack, retStep, ingameExdata
end

function FriendTraceMgr:GetTrackStatebyInGameExData(uin, ingameExdata)
  local retCanTrack = self.define.trackType.Forbidden
  local retStep = self.define.traceConfirmStep.None
  if not uin or not ingameExdata then
    retCanTrack = self.define.trackType.NotInGame
  elseif uin == GetMiniCaptainUin() then
    retCanTrack = self.define.trackType.NotInGame
  elseif ingameExdata.teamMode then
    retCanTrack = self.define.trackType.InTeamGame
  elseif ingameExdata.canFriendTrace then
    retCanTrack = self.define.trackType.Direct
  elseif ingameExdata.canConfirmTrace then
    retCanTrack = self.define.trackType.Confirm
    retStep = self:__TraceConfirmStep(uin, ingameExdata.hostGameTk)
  else
    repeat
      if not ingameExdata.maxPlayerNum or not (ingameExdata.maxPlayerNum > 1) then
        retCanTrack = self.define.trackType.SingleGame
      else
      end
      break -- pseudo-goto
    until true
  end
  return retCanTrack, retStep, ingameExdata
end

function FriendTraceMgr:Tick()
  local changed = false
  local traceConfirmInfos = self:__GetTraceConfirmInfos()
  for key, value in pairs(traceConfirmInfos) do
    changed = changed or self:__TickTraceConfirmInfo(key)
  end
  if changed then
    NeedUpdateMyFriendList = true
    self:__SaveLocalCfg()
  end
end

function FriendTraceMgr:RptTraceBtnStatus(fridUin, hostGameTk, confirmStep)
  local cache = self.data.rptCache[fridUin] or {}
  if cache.hostGameTk ~= hostGameTk or cache.confirmStep ~= confirmStep then
    local standby1 = self:__TransStepToStdby1(confirmStep)
    local standby2 = fridUin
    local standby3 = FriendMgr:BolInMapPlay()
    standReportEvent("31", "FRIEND_FRIEND_CONTENT", "FollowRequestButton", "view", {
      standby1 = standby1,
      standby2 = standby2,
      standby3 = standby3
    })
  end
  self.data.rptCache[fridUin] = {confirmStep = confirmStep, hostGameTk = hostGameTk}
end

function FriendTraceMgr:CleanRptCache()
  self.data.rptCache = {}
end

function FriendTraceMgr:__TransStepToStdby1(confirmStep)
  local standby1
  if confirmStep == self.define.traceConfirmStep.None then
    standby1 = 0
  elseif confirmStep == self.define.traceConfirmStep.Req then
    standby1 = 1
  elseif confirmStep == self.define.traceConfirmStep.Reject then
    standby1 = 2
  elseif confirmStep == self.define.traceConfirmStep.Allow then
    standby1 = 3
  end
  return standby1
end

function FriendTraceMgr:__TraceNormal(desUin, ingameExdata, rptInfo)
  local roomID = ingameExdata.roomID
  if ingameExdata.canFriendTrace then
    if threadpool.running then
      self:__DoEnterRoom(roomID, rptInfo, desUin)
    else
      threadpool:work(function()
        self:__DoEnterRoom(roomID, rptInfo, desUin)
      end)
    end
  elseif ingameExdata.canConfirmTrace then
    local confirmStep = self:__TraceConfirmStep(desUin, ingameExdata.hostGameTk)
    if confirmStep == self.define.traceConfirmStep.Allow then
      if threadpool.running then
        self:__DoEnterRoom(roomID, rptInfo, desUin)
      else
        threadpool:work(function()
          self:__DoEnterRoom(roomID, rptInfo, desUin)
        end)
      end
    elseif confirmStep == self.define.traceConfirmStep.Reject then
      ShowGameTips(GetS(28833))
      if rptInfo.bolReport then
        ReportBeforeJoinFailedCall(GetS(28833))
      end
    elseif confirmStep == self.define.traceConfirmStep.Req then
      ShowGameTips(GetS(28832))
      if rptInfo.bolReport then
        ReportBeforeJoinFailedCall(GetS(28832))
      end
    else
      self:__ReqTraceConfirm(desUin, ingameExdata.hostGameTk)
      ShowGameTips(GetS(28835))
    end
  else
    ShowGameTips(GetS(28834))
    if rptInfo.bolReport then
      ReportBeforeJoinFailedCall(GetS(28834))
    end
  end
end

function FriendTraceMgr:__DoEnterRoom(roomID, rptInfo, desUin)
  local roomlist, loginSuc, returnCode = GetInst("RoomService"):ReqRoomListByUinSync(tonumber(roomID), -1, true, {connect_mode = "any", ignoreTimeout = 1})
  roomlist = roomlist or {}
  if not loginSuc then
    ShowGameTips(GetS(146), 3)
  end
  local roomDesc = roomlist[1]
  if roomDesc then
    GetInst("ReportGameDataManager"):SetBefJoinFailedParamByRoomNums(roomDesc.maxplayers, roomDesc.nplayers)
    GetInst("ReportGameDataManager"):SetJoinFailedParamByRoomNums(roomDesc.maxplayers, roomDesc.nplayers)
    if rptInfo and rptInfo.bolReport then
      local rpt = AllRoomManager:CalculateRoomDescReportTb(roomDesc) or {}
      if rpt and rpt.standby2 then
        GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby3(rpt.standby2)
        GetInst("ReportGameDataManager"):SetJoinFailedParamStandby3(rpt.standby2)
      else
        GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby3(roomID)
        GetInst("ReportGameDataManager"):SetJoinFailedParamStandby3(roomID)
      end
    end
    local check = self:__BeforeEnterRoom(roomDesc, AllRoomManager.RoomType.Normal, rptInfo.bolReport)
    if check then
      if ClientCurGame and ClientCurGame:isInGame() then
        EnterMainMenuInfo.GotoTraceFrid = {uin = desUin, rptInfo = rptInfo}
        GoToMainMenu()
      else
        GetInst("RoomService"):EnterRoomByDesc(0, false, roomDesc)
      end
    end
  else
    ShowGameTips(GetS(26008), 3)
    if rptInfo.bolReport then
      GetInst("ReportGameDataManager"):SetBefJoinFailedParamStandby3(roomID)
      GetInst("ReportGameDataManager"):SetJoinFailedParamStandby3(roomID)
      if returnCode ~= nil then
        ReportBeforeJoinFailedCall("enter normal online room:" .. returnCode)
      else
        ReportBeforeJoinFailedCall("enter normal online room:" .. GetS(26008))
      end
    end
  end
end

function FriendTraceMgr:__TickTraceConfirmInfo(desUin)
  local changed = false
  local info = self:__GetTraceInfo(desUin)
  if info and self:__IsTimeOut(info.outTime) then
    info.state = self.define.traceConfirmStep.None
    info.outTime = 0
    changed = true
  end
  return changed
end

function FriendTraceMgr:__TraceConfirmStep(desUin, hostGameTk)
  self:__TickTraceConfirmInfo(desUin)
  local info = self:__GetTraceInfo(desUin)
  if info and hostGameTk == info.hostGameTk then
    return info.state
  end
  return self.define.traceConfirmStep.None
end

function FriendTraceMgr:__ReqTraceConfirm(desUin, hostGameTk)
  local param = {
    playerName = AccountManager:getNickName()
  }
  AccountManager:routemore("FriendTraceMgr.trace_confirm_req", tostring(desUin), param)
  self:__UpdateTraceInfo(desUin, self.define.traceConfirmStep.Req, getServerTime() + self.define.traceConfirmReqOutTime, hostGameTk)
end

function FriendTraceMgr:__GetTraceConfirmInfos()
  local uin = AccountManager:getUin()
  if not self.localCfg or self.localCfg.uin ~= uin then
    self.localCfg = {}
    self.localCfg.uin = uin
    self.localCfg.data = {}
    local cacheStr = getkv("FriendTraceMgr", "FRID_TRA_MGR") or ""
    self.localCfg.data = safe_string2table(cacheStr) or {}
  end
  return self.localCfg.data
end

function FriendTraceMgr:__SaveLocalCfg()
  if self.localCfg and self.localCfg.uin then
    local str = table_tostring(self.localCfg.data or {})
    setkv("FriendTraceMgr", str, "FRID_TRA_MGR", self.localCfg.uin)
  end
end

function FriendTraceMgr:__GetTraceInfo(uin)
  return self:__GetTraceConfirmInfos()[tostring(uin)]
end

function FriendTraceMgr:__UpdateTraceInfo(uin, state, outTime, hostGameTk)
  local preState = self.define.traceConfirmStep.None
  local traceConfirmInfos = self:__GetTraceConfirmInfos()
  if traceConfirmInfos[tostring(uin)] and traceConfirmInfos[tostring(uin)].state then
    preState = traceConfirmInfos[tostring(uin)].state
  end
  traceConfirmInfos[tostring(uin)] = {
    hostGameTk = hostGameTk,
    state = state,
    outTime = outTime
  }
  self:__SaveLocalCfg()
  if preState ~= state then
    _IN_MyFriendsRefreshUpdate()
    if GetInst("MiniUIManager"):GetCtrl("OnlineFriend") then
      GetInst("MiniUIManager"):GetCtrl("OnlineFriend"):RefreshView(true)
    end
  end
end

function FriendTraceMgr:__PopTraceConfirmMsgBox(uin, param)
  if not (AccountManager:getMultiPlayer() > 0) or not IsRoomOwner() then
    return
  end
  
  local function openBoxFunc(canShowMsgBox, canShowFloatingMsgBox, msgToken)
    if AccountManager:getMultiPlayer() > 0 and IsRoomOwner() then
      if not canShowFloatingMsgBox then
        return GetInst("MessageBoxQueueMgr").def_retType.keep
      end
      param = param or {}
      local playerName = param.playerName and DefMgr:filterString(param.playerName) or GetS(6033) .. tostring(uin)
      local content = GetS(28819, "[color=#5AEA0A]" .. playerName .. "[/color]")
      GetInst("FloatingMessageBoxInterface"):NTmdownBox(content, GetS(4994), GetS(4995), self.define.traceConfirmHostOpOutTime, function(userData, btnType, triggerType)
        local shareParam = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam() or {}
        if btnType == 0 then
          self:SendTraceConfirmResp(uin, self.define.acptValue.Reject, getServerTime() + self.define.rejectTraceValidTime, shareParam.hostGameTk)
          standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Refuse", "click")
        elseif btnType == 1 then
          local outTime = RoomInteractiveData:AddAcceptClientUin(uin, uin, self.define.accpetTraceValidTime)
          if outTime then
            self:SendTraceConfirmResp(uin, self.define.acptValue.Allow, outTime, shareParam.hostGameTk)
          end
          standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Pass", "click")
        end
      end, {msgToken = msgToken}, function(userData, triggerType)
        local shareParam = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam() or {}
        self:SendTraceConfirmResp(uin, self.define.acptValue.Ignore, getServerTime(), shareParam.hostGameTk)
        if triggerType == 0 then
          standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Close", "click")
        end
      end, false)
      standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "-", "view")
      standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Close", "view")
      standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Refuse", "view")
      standReportEvent("1003", "FOLLOW_REQUEST_POP_UP", "Pass", "view")
      return GetInst("MessageBoxQueueMgr").def_retType.delete
    else
      return GetInst("MessageBoxQueueMgr").def_retType.delete
    end
  end
  
  GetInst("MessageBoxQueueMgr"):AddOne(openBoxFunc)
end

function FriendTraceMgr:GetNameByUin(uin, callfun)
  local function callBack(ret)
    local name = ""
    
    if ret.ret == 1 then
    else
      t_exhibition.setRetToPoolByUin(ret, uin)
      local profile = ret.profile
      if profile and profile.RoleInfo then
        name = profile.RoleInfo.NickName or ""
      end
    end
    callfun(name)
  end
  
  t_exhibition:GetPlayerProfileByUin(uin, callBack, nil)
end

function FriendTraceMgr:__PopAllowTraceMsgBox(uin, param)
  local function callfun(username)
    local allowGameTk = param and param.hostGameTk or ""
    
    local function openBoxFunc(canShowMsgBox, canShowFloatingMsgBox, msgToken)
      local canTrace, keepTime = self:__CheckCanTrace(uin, allowGameTk)
      if not canTrace then
        return GetInst("MessageBoxQueueMgr").def_retType.delete
      end
      if ClientCurGame and ClientCurGame:isInGame() then
        local teamupSer = GetInst("TeamupService")
        if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
          return GetInst("MessageBoxQueueMgr").def_retType.keep
        end
      end
      if ClientCurGame and ClientCurGame:isInGame() then
        if not canShowFloatingMsgBox then
          return GetInst("MessageBoxQueueMgr").def_retType.keep
        end
      elseif not canShowMsgBox then
        return GetInst("MessageBoxQueueMgr").def_retType.keep
      end
      local fridData = GetFriendDataByUin(uin, false, true) or {}
      local playerName = username and DefMgr:filterString(username) or GetS(6033) .. tostring(uin)
      local _, leftKeepTime = self:__IsTimeOut(keepTime)
      if ClientCurGame and ClientCurGame:isInGame() then
        leftKeepTime = leftKeepTime - self.define.traceReserveTimeInGame
        local boxTime = math.min(self.define.traceConfirmRspBoxOutTime, leftKeepTime)
        if boxTime <= 0 then
          return GetInst("MessageBoxQueueMgr").def_retType.delete
        end
        if ClientCurGame.getHostUin and ClientCurGame:getHostUin() == uin then
          return GetInst("MessageBoxQueueMgr").def_retType.delete
        end
        local content = GetS(28822, playerName)
        GetInst("FloatingMessageBoxInterface"):LTmdownBox(content, GetS(28821), GetS(28820), boxTime, function(userData, btnType, triggerType)
          local shareParam = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam() or {}
          if btnType == 1 then
            threadpool:work(function()
              standReportEvent("9938", "INGAME_FOLLOW_REQUEST_PASS_POP_UP", "JoinRoom", "click", {ctype = 1})
              if self:__CheckCanTrace(uin, allowGameTk) then
                getglobal("SetMenuFrame"):Hide()
                GetInst("MiniUIManager"):CloseUI("ExitGameMenuAutoGen")
                threadpool:work(function()
                  if IsRoomOwner() then
                    AccountManager:sendToClientKickInfo(2)
                    if not PlatformUtility:isPureServer() then
                      SafeCallFunc(GetInst("ArchiveLobbyRecordManager").CacheAddRecord, GetInst("ArchiveLobbyRecordManager"))
                    end
                    ShowLoadLoopFrame(true, "__PopAllowTraceMsgBox")
                    threadpool:wait(0.1)
                  end
                  local rptInfo = {
                    sceneid = "9938",
                    cardid = "INGAME_FOLLOW_REQUEST_PASS_POP_UP",
                    compid = "JoinRoom",
                    ctype = 1
                  }
                  EnterMainMenuInfo.GotoTraceFrid = {uin = uin, rptInfo = rptInfo}
                  GoToMainMenu()
                end)
              else
                ShowGameTipsWithoutFilter(GetS(28814))
              end
            end)
          else
            standReportEvent("9938", "INGAME_FOLLOW_REQUEST_PASS_POP_UP", "Ignore", "click")
          end
        end, {msgToken = msgToken}, nil, false)
        standReportEvent("9938", "INGAME_FOLLOW_REQUEST_PASS_POP_UP", "-", "view")
        standReportEvent("9938", "INGAME_FOLLOW_REQUEST_PASS_POP_UP", "Ignore", "view")
        standReportEvent("9938", "INGAME_FOLLOW_REQUEST_PASS_POP_UP", "JoinRoom", "view", {ctype = 1})
        return GetInst("MessageBoxQueueMgr").def_retType.delete
      else
        local boxTime = math.min(self.define.traceConfirmRspBoxOutTime, leftKeepTime)
        if boxTime <= 0 then
          return GetInst("MessageBoxQueueMgr").def_retType.delete
        end
        local content = GetS(28822, "[color=#5AEA0A]" .. playerName .. "[/color]")
        GetInst("MessageBoxInterface"):dualBtnBox(content, GetS(970), GetS(28820), function(userData, btnType)
          local shareParam = RoomInteractiveData.RoomInfoMgr:GetShareCurRoomParam() or {}
          if btnType == 1 then
            standReportEvent("9938", "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP", "JoinRoom", "click", {ctype = 1})
            threadpool:work(function()
              local roomDesc = self:__GetFriendInRoomDesc(uin)
              if roomDesc and self:__CheckCanTrace(uin, allowGameTk) then
                self:ReqTrace(uin, {
                  sceneid = "9938",
                  cardid = "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP",
                  compid = "JoinRoom",
                  ctype = 1
                })
              else
                ShowGameTipsWithoutFilter(GetS(28814))
              end
            end)
          else
            standReportEvent("9938", "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP", "Cancle", "click")
          end
        end, {msgToken = msgToken})
        standReportEvent("9938", "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP", "-", "view")
        standReportEvent("9938", "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP", "Cancle", "view")
        standReportEvent("9938", "OUTGAME_FOLLOW_REQUEST_PASS_POP_UP", "JoinRoom", "view", {ctype = 1})
        return GetInst("MessageBoxQueueMgr").def_retType.delete
      end
    end
    
    GetInst("MessageBoxQueueMgr"):AddOne(openBoxFunc)
  end
  
  self:GetNameByUin(uin, callfun)
end

function FriendTraceMgr:__CheckCanTrace(uin, hostGameTk)
  local fridData = GetFriendDataByUin(uin, true, true)
  if "table" == type(fridData) and fridData.is_online and "table" == type(fridData.ingame_exdata) then
    if fridData.ingame_exdata.canFriendTrace then
      return true, 0
    end
    local traceInfo = self:__GetTraceInfo(uin)
    if fridData.ingame_exdata.canConfirmTrace and traceInfo then
      local available = traceInfo.hostGameTk == fridData.ingame_exdata.hostGameTk
      available = available and traceInfo.state == self.define.traceConfirmStep.Allow
      available = available and not self:__IsTimeOut(traceInfo.outTime)
      if hostGameTk then
        available = available and hostGameTk == traceInfo.hostGameTk
      end
      if available then
        return true, traceInfo.outTime
      end
    end
  end
  return false, 0
end

function FriendTraceMgr:__IsTimeOut(outTime)
  if not outTime then
    return true, 0
  elseif outTime <= 0 then
    return false, 86400
  else
    local left = outTime - getServerTime()
    return left < 0, math.max(left, 0)
  end
end

function FriendTraceMgr:__GetFriendInRoomDesc(desUin)
  if not desUin then
    return nil
  end
  local fridData = GetFriendDataByUin(desUin, true, true) or {}
  local ingameExdata = fridData.ingame_exdata
  if not ingameExdata then
    return nil
  end
  return self:__GetRoomDescByID(ingameExdata.roomID)
end

function FriendTraceMgr:__GetRoomDescByID(roomID)
  local roomType = GetInst("RoomService"):GetRoomTypeByID(roomID)
  local roomDesc
  if roomType == AllRoomManager.RoomType.Normal then
    local roomlist = GetInst("RoomService"):ReqRoomListByUinSync(tonumber(roomID), -1, true, {connect_mode = "any"}) or {}
    roomDesc = roomlist[1]
  elseif roomType == AllRoomManager.RoomType.CloudServer then
    local roomUin, rid = getRoomUinAndRoomID(roomID)
    if roomUin and rid then
      local roomlist = GetInst("RoomService"):ReqRoomListByUinSync(roomUin, rid, true, {connect_mode = "any"}) or {}
      roomDesc = roomlist[1]
    end
  elseif roomType == AllRoomManager.RoomType.QuickupCloudServer then
    local csroomdesc = GetInst("RoomService"):ReqQueryQuickupCSRoom(roomID)
    if csroomdesc and "table" == type(csroomdesc) and next(csroomdesc) then
      roomDesc = csroomdesc
      roomDesc.lcl_outTime = os.time() + 4
    end
  end
  return roomDesc
end

function FriendTraceMgr:__BeforeEnterRoom(roomDesc, roomType, bolReport)
  local filterCondition = {}
  filterCondition.ver = true
  filterCondition.freePlayer = true
  filterCondition.password = true
  filterCondition.locked = true
  filterCondition.connect_mode = false
  filterCondition.public_type = false
  local check, failedCode = AllRoomManager:CheckRoomDescCondition(roomDesc, roomType, filterCondition)
  if not check then
    local tips
    if failedCode == 20 then
      tips = GetS(572)
    elseif failedCode == 10 then
      tips = GetS(566)
    elseif failedCode == 11 then
      tips = GetS(567)
      return true
    elseif failedCode == 14 then
      tips = GetS(8033)
    end
    if not check then
      ShowGameTips(tips, 3)
    end
    if bolReport then
      ReportBeforeJoinFailedCall(tips)
    end
  end
  return check
end

FriendTraceMgr:GetInst()
