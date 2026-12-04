activity_home_patService = Class("activity_home_patService")
local instance
local getLoginRewardState = "waitMsg"

function activity_home_patService:GetInst()
  if not ClassList.activity_home_patService then
    print("get activity_home_patService is ", gDebugTraceback())
  end
  if instance == nil then
    instance = ClassList.activity_home_patService.instance()
  end
  activity_home_patService = instance
  return instance
end

function activity_home_patService:Init()
  self.getLoginRewardStateEnum = {
    waitMsg = "waitMsg",
    useNewReward = "useNewReward",
    useOldReward = "useOldReward"
  }
  getLoginRewardState = self.getLoginRewardStateEnum.waitMsg
end

function activity_home_patService:ReqMsg()
  self:reqSignMsg()
  self:getABTestResult()
end

function activity_home_patService:getConfig(msg)
  local localconfigName = "ma_config_" .. msg.signLang
  if msg.signLang == 0 then
    localconfigName = "ma_config"
  end
  local signIndex = msg.signIndex
  local localfile_name_, localdownload_ = getLuaConfigFileInfo(localconfigName)
  xpcall(function()
    ns_http.func.downloadLuaConfig(localfile_name_, localdownload_, ns_data.cf_md5s[localconfigName], function(server_data_)
      self:OnGetLoginRewardConfig(server_data_, signIndex)
    end, "cdn")
  end, function(s)
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeConfig", MNSandbox.SandboxContext())
  end)
end

function activity_home_patService:reqSignMsg()
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local reqParam = {
    timezone = self:GetTimeZone(),
    act = "hw_daily_sign_status"
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    self:onGetSignMsg(msg, true)
  end)
end

function activity_home_patService:OnSwitchAccount()
  self.getRewardConfigOk = nil
  self.getABTestOk = nil
  self.getSignMsgOk = nil
  self:reqSignMsg()
  self:getABTestResult()
end

function activity_home_patService:onGetSignMsg(msg, showView)
  local msgTab = safe_string2table(msg)
  print("activity_home_patDataMgr ReqSignMsg", msgTab)
  if msgTab and msgTab.ret == 0 and msgTab.msg then
    self.getSignMsgOk = true
    self:dealLoginRewardMsg(msgTab.msg)
  end
  ActivityMainCtrl:CheckRedTag()
  if showView then
    self:onGetMsg()
  end
end

function activity_home_patService:getABTestResult()
  self.getABTestOk = true
  self:onGetMsg()
end

function activity_home_patService:OnGetLoginRewardConfig(config, signIndex)
  if not config then
    return
  end
  activity_home_patDataMgr:SetConfig(config)
  self.getRewardConfigOk = activity_home_patDataMgr:setConfigDataByIndex(signIndex)
  self:onGetMsg()
end

function activity_home_patService:getCanShowNewUI()
  local msgOK = true
  msgOK = msgOK and self.getRewardConfigOk
  msgOK = msgOK and self.getABTestOk
  msgOK = msgOK and self.getSignMsgOk
  msgOK = msgOK and self.msgOK
  print("getCanShowNewUI", self.getRewardConfigOk, self.getABTestOk, self.getSignMsgOk, self.msgOK)
  return msgOK
end

function activity_home_patService:getMsgComplete()
  local msgComplete = true
  msgComplete = msgComplete and self.getRewardConfigOk ~= nil
  msgComplete = msgComplete and self.getABTestOk ~= nil
  msgComplete = msgComplete and self.getSignMsgOk ~= nil
  print("getMsgComplete getRewardConfigOk=", self.getRewardConfigOk, ",getABTestOk=", self.getABTestOk, ",getSignMsgOk=", self.getSignMsgOk == nil)
  return msgComplete
end

function activity_home_patService:dealLoginRewardMsg(retstr)
  self.msgPopNew = retstr.popNew
  activity_home_patDataMgr:InitSignData(retstr)
  if not self.getRewardConfigOk then
    self:getConfig(retstr)
  else
    local ctrl = GetInst("MiniUIManager"):GetCtrl("activity_home_pat")
    if ctrl and ctrl.Refresh then
      ctrl:Refresh()
    end
    if ClassList.dailyPageSignNodeCtrl then
      local eventCenterSignCtrl = ClassList.dailyPageSignNodeCtrl:GetInst()
      if eventCenterSignCtrl and eventCenterSignCtrl:IsShown() then
        eventCenterSignCtrl:Refresh()
      end
    end
  end
  self.msgOK = true
end

function activity_home_patService:GetCanPop()
  local currentTime = GetInst("activity_home_patDataMgr"):getServerTime()
  local lastUpdateTime = GetIWorldConfig():getGameData("sign_lastUpdateTime")
  local activityIsShow = getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown()
  local canPop = true
  canPop = canPop and (self.msgPopNew or self.msgPopNew == nil)
  canPop = canPop and (lastUpdateTime == 0 or not IsSameDay(lastUpdateTime, currentTime))
  canPop = canPop and not activityIsShow
  return canPop
end

function activity_home_patService:onGetMsg()
  if self:getMsgComplete() then
    if self:GetCanPop() then
      self:showUI()
      self.waitMsg = nil
      return
    end
    local activityIsShow = getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown()
    if activityIsShow and self.waitMsg and ActivityMainCtrl.data.curType == 2 then
      self:showUI(self.waitMsg)
    end
    self.waitMsg = nil
  end
end

function activity_home_patService:TryOpenView(param)
  self.waitMsg = param
  if self:getMsgComplete() then
    self:onGetMsg()
  else
    self:ShowOldUI()
  end
end

function activity_home_patService:showUI(param)
  print("activity_home_patService:showUI", gDebugTraceback())
  if self:getCanShowNewUI() then
    GetIWorldConfig():setGameData("sign_lastUpdateTime", GetInst("activity_home_patDataMgr"):getServerTime())
    local miniUIManager = GetInst("MiniUIManager")
    miniUIManager:AddPackage({
      "miniui/miniworld/daily_check_in"
    })
    miniUIManager:OpenUI("activity_home_pat", "miniui/miniworld/daily_check_in", "activity_home_patAutoGen", param)
  else
    self:ShowOldUI()
  end
end

function activity_home_patService:getCanShowState()
  return getLoginRewardState
end

function activity_home_patService:ReqMapList()
  local function callBack()
    activity_home_patDataMgr:SetMaps(GetInst("RoomService"):GetRoomMaps(1))
  end
  
  if threadpool.running then
    callBack()
  else
    threadpool:work(function()
      callBack()
    end)
  end
end

function activity_home_patService:ShowOldUI()
  local activityIsShow = getglobal("ActivityMainFrame") and getglobal("ActivityMainFrame"):IsShown()
  if activityIsShow then
    getglobal("ActivityFrameLoginReward"):Show()
    GetInst("MiniUIManager"):CloseUI("activity_home_patAutoGen")
  end
end

function activity_home_patService:SetSignIndex(day)
  self.signIndex = day
end

function activity_home_patService:GetSignIndex()
  return self.signIndex
end

function activity_home_patService:DailysignReq(day, callback)
  print("activity_home_patService DailysignReq")
  local web = ClientUrl:GetUrlString("HttpUserTask")
  self:SetSignIndex(day)
  local reqParam = {
    week_day = day,
    timezone = self:GetTimeZone(),
    act = "hw_daily_sign",
    signtime = activity_home_patDataMgr:getServerTime()
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    print("type msg is ", type(msg))
    local msgTab = safe_string2table(msg)
    if msgTab.ret == 0 then
      print("activity_home_patService:DailysignReq  msg.msg is", msgTab)
      if callback ~= nil then
        callback(msgTab)
      end
      self:onGetSignMsg(msg)
    else
      ShowGameTipsWithoutFilter(msgTab.msg)
    end
  end)
end

function activity_home_patService:ReqReset(day)
  print("activity_home_patService DailysignReq")
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local reqParam = {
    timezone = self:GetTimeZone(),
    act = "hw_daily_sign_status",
    week_day = day,
    reset = 1
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    print("type msg is ", type(msg))
    self:onGetSignMsg(msg)
    local obj = safe_string2table(msg)
    if obj and obj.ret and obj.ret == 0 then
      ShowGameTipsWithoutFilter("\233\135\141\231\189\174\231\173\190\229\136\176\231\138\182\230\128\129\230\136\144\229\138\159")
    end
  end)
end

function activity_home_patService:ReqSetTime(signTime)
  print("activity_home_patService DailysignReq")
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local reqParam = {
    timezone = self:GetTimeZone(),
    act = "hw_daily_sign_status",
    signtime = signTime
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    print("\232\174\190\231\189\174\230\151\182\233\151\180\232\142\183\229\143\150\228\191\161\230\129\175\228\184\186", msg)
    print("type msg is ", type(msg))
    local obj = safe_string2table(msg)
    if obj and obj.ret and obj.ret == 0 then
      GetInst("activity_home_patDataMgr"):setServerTime(signTime)
      ShowGameTipsWithoutFilter("\232\174\190\231\189\174\230\151\182\233\151\180\230\136\144\229\138\159")
    end
  end)
end

function activity_home_patService:ReqSetTimeZone(timeZone)
  print("activity_home_patService DailysignReq")
  local web = ClientUrl:GetUrlString("HttpUserTask")
  local reqParam = {
    timezone = timeZone,
    act = "hw_daily_sign_status",
    reset = 1
  }
  httpServer:SendMsg(reqParam, web, httpServer.sendType.normalMsg, function(msg)
    print("\232\174\190\231\189\174\230\151\182\229\140\186\232\142\183\229\143\150\228\191\161\230\129\175\228\184\186", msg)
    print("type msg is ", type(msg))
    local obj = safe_string2table(msg)
    if obj and obj.ret and obj.ret == 0 then
      self:SetTimeZone(timeZone)
      ShowGameTipsWithoutFilter("\232\174\190\231\189\174\230\151\182\229\140\186\230\136\144\229\138\159")
    end
  end)
end

function activity_home_patService:GetTimeZone()
  return self.timeZone or tonumber(GameZoneCsv:getTimeZone(gFunc_getCountry()))
end

function activity_home_patService:SetTimeZone(timeZone)
  self.timeZone = timeZone
end

activity_home_patService:GetInst()
