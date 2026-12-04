local LoginChannelBindMgr = Class("LoginChannelBindMgr")
_G.LoginChannelBindMgr = nil
LoginChannelBindMgr.EVENT_DLG_SHOW_UINS_SEL = "EVENT_DLG_SHOW_UINS_SEL"
LoginChannelBindMgr.EVENT_DLG_BACK_LOGIN_VIEW = "EVENT_DLG_BACK_LOGIN_VIEW"
LoginChannelBindMgr.EVENT_SVR_LOGIN_START = "EVENT_SVR_LOGIN_START"
LoginChannelBindMgr.EVENT_SVR_SWITCH_START = "EVENT_SVR_SWITCH_START"
LoginChannelBindMgr.EVENT_SVR_BIND_UIN = "EVENT_SVR_BIND_UIN"

function LoginChannelBindMgr:GetInst()
  if not _G.LoginChannelBindMgr then
    _G.LoginChannelBindMgr = ClassList.LoginChannelBindMgr.instance()
  end
  return _G.LoginChannelBindMgr
end

function LoginChannelBindMgr:Log(key, value)
  print("LoginChannelBindMgr " .. key, value)
end

function LoginChannelBindMgr:Init()
  self.data = {}
  self.data.timeout = 10
  self.data.CustomEventList = {}
  self:InitCustomEvents()
  self.data.bindFailMaxTime = 3
  self.data.registInfo = {}
  self.data.queryBindUinsLimit = {MaxTime = 3, CurTime = 0}
  self.data.queryLocalUinInfoLimit = {MaxTime = 3, CurTime = 0}
  self:ResetData()
end

function LoginChannelBindMgr:ResetData()
  self.data.bindUinDatas = {}
  self.data.localUinDatas = {}
  self.data.allUinDatas = {}
  self.data.curStartLoginData = {}
  self:ResetAllUinDatas()
  self.data.bindFailTimes = {}
  self.data.isPrepareRespData = false
end

function LoginChannelBindMgr:SetIsPrepareRespData(bPrepare)
  self.data.isPrepareRespData = bPrepare or false
end

function LoginChannelBindMgr:GetIsPrepareRespData()
  return self.data.isPrepareRespData
end

function LoginChannelBindMgr:SetLocalHistory(data)
  self.data.localUinDatas = data or {}
end

function LoginChannelBindMgr:GetStartLoginUinData()
  return self.data.curStartLoginData
end

function LoginChannelBindMgr:SetStartLoginUinData(data)
  self.data.curStartLoginData = data or {}
end

function LoginChannelBindMgr:ResetAllUinDatas()
  self.data.allUinDatas = {}
end

function LoginChannelBindMgr:GetAllUinDatasForAccuntMgr()
  local allDatas = {}
  local bindOtherDatas = {}
  local bindNotDatas = {}
  for k1, v1 in pairs(self.data.allUinDatas) do
    if v1.bindOther then
      bindOtherDatas[#bindOtherDatas + 1] = v1
    elseif v1.bindCur then
      allDatas[#allDatas + 1] = v1
    else
      bindNotDatas[#bindNotDatas + 1] = v1
    end
  end
  for k, v in pairs(bindOtherDatas) do
    allDatas[#allDatas + 1] = v
  end
  for k, v in pairs(bindNotDatas) do
    allDatas[#allDatas + 1] = v
  end
  return allDatas
end

function LoginChannelBindMgr:SetNickNameForUin(uin, nickName)
  for k, v in pairs(self.data.allUinDatas) do
    if v.Uin == uin then
      v.NickName = nickName or ""
    end
  end
end

function LoginChannelBindMgr:GetUinFromUinDatas(uinDatas)
  local uins = {}
  if uinDatas and next(uinDatas) then
    for i = 1, #uinDatas do
      if uinDatas[i].Uin then
        uins[#uins + 1] = uinDatas[i].Uin
      end
    end
  end
  return uins
end

function LoginChannelBindMgr:HandleSvrEvent(data)
  self:Log("HandleSvrEvent data", data)
  self:DispatchEvent(data)
end

function LoginChannelBindMgr:HandleUiEvent(data)
  self:Log("HandleUiEvent data", data)
  self:DispatchEvent(data)
end

function LoginChannelBindMgr:DispatchEvent(data)
  if not data or not data.event then
    return
  end
  local func = self.data.CustomEventList[data.event]
  if func and type(func) == "function" then
    func(self, data.data)
  end
end

function LoginChannelBindMgr:RegisterCustomEvent(eventName, func)
  if self.data.CustomEventList[eventName] == nil then
    self.data.CustomEventList[eventName] = func
  end
end

function LoginChannelBindMgr:InitCustomEvents()
  self:RegisterCustomEvent(LoginChannelBindMgr.EVENT_DLG_SHOW_UINS_SEL, self.ShowUinSelPage)
  self:RegisterCustomEvent(LoginChannelBindMgr.EVENT_DLG_BACK_LOGIN_VIEW, self.ReturnLoginView)
  self:RegisterCustomEvent(LoginChannelBindMgr.EVENT_SVR_LOGIN_START, self.LoginStart)
  self:RegisterCustomEvent(LoginChannelBindMgr.EVENT_SVR_SWITCH_START, self.SwitchStart)
  self:RegisterCustomEvent(LoginChannelBindMgr.EVENT_SVR_BIND_UIN, self.BindUin)
end

function LoginChannelBindMgr:ShowUinSelPage(data)
  self:Log("ShowUinSelPage data", data)
  self:CheckPopSelUinsDLg(data)
end

function LoginChannelBindMgr:OpenUinSelPage(data)
  self:Log("OpenUinSelPage data", data)
  threadpool:delay(0.01, function()
    local param = {
      uinList = self.data.allUinDatas
    }
    LoginManager:OpneUI("main_bind", "MiniUIChannelBindMain", param)
  end)
end

function LoginChannelBindMgr:CloseUinSelPage()
  self.data.bindFailTimes = {}
  GetInst("MiniUIManager"):CloseUI("MiniUIChannelBindMain")
end

function LoginChannelBindMgr:ReturnLoginView(data)
  self:Log("ReturnLoginView data", data)
  local isLogined = AccountManager:isLogin()
  self:Log("ReturnLoginView isLogined", isLogined)
  if not isLogined then
    return false
  end
  if g_returnToLoginFrame then
    g_returnToLoginFrame()
  end
  return true
end

function LoginChannelBindMgr:CheckBindUinTimeLimit()
  local bLimit = false
  for k, v in pairs(self.data.bindFailTimes) do
    if v >= self.data.bindFailMaxTime then
      ShowGameTipsWithoutFilter(GetS(120167), 3)
      bLimit = true
      break
    end
  end
  self:Log("BindUin bLimit", bLimit)
  if bLimit then
    local bHasBindUin = false
    local bindUinData = {}
    for k, v in pairs(self.data.bindUinDatas) do
      if v.bindCur then
        bHasBindUin = true
        bindUinData = v
        break
      end
    end
    self:Log("BindUin bHasBindUin", bHasBindUin)
    self:Log("BindUin bindUinData", bindUinData)
    if bHasBindUin then
      self:SetStartLoginUinData(bindUinData)
      self:RefreshLoginPageLoginBt()
    else
      self:GoFailOldLoginProcess()
    end
    self:CloseUinSelPage()
  end
end

function LoginChannelBindMgr:BindUin(data)
  self:Log("BindUin data", data)
  if not (data and data.account) or not data.account.Uin then
    self:ReportBindReslutStandDataWithCode(1, data and data.account or {}, 0)
    return
  end
  local needBindAccount = data.account
  local bNeedBind = data.bBind or false
  local bEnryptPw = data.enryptPw or false
  self:AddSecertFlag(needBindAccount, bEnryptPw)
  if not bNeedBind then
  else
    ShowNoTransparentLoadLoop()
    local result, code, bindData = self:SVR_BindUin(needBindAccount)
    if not result then
      self:BindFailMoreTimeHandle(needBindAccount.Uin, code)
      self:CheckCodeFailPopDlg(code, bindData)
      self:ReportBindReslutStandDataWithCode(1, bindData, 0, code)
      HideNoTransparentLoadLoop()
      return
    end
    needBindAccount = bindData
    HideNoTransparentLoadLoop()
  end
  self:InsertBindUinDatas(needBindAccount, true)
  self:ResetAllUinDatas()
  self:IntersectionUinDatas()
  self:CloseUinSelPage()
  self:SetStartLoginUinData(needBindAccount)
  self:RefreshLoginPageLoginBt()
  self:ReportBindReslutStandDataWithCode(1, needBindAccount, 1)
end

function LoginChannelBindMgr:ChannelLoginLogic(data)
  self:Log("ChannelLoginLogic data", data)
  local bDataPrepare = false
  if not data or not data.code then
    return bDataPrepare
  end
  local hasGetChannelInfo = false
  if data.code == 1 or data.code == 2 then
    hasGetChannelInfo, _ = self:CheckChannelInfoValid()
    if not hasGetChannelInfo then
      self:GoFailOldLoginProcess()
      return bDataPrepare
    end
  else
    return bDataPrepare
  end
  self.data.queryBindUinsLimit.CurTime = 0
  local result1, bindUinDatas = self:GetSvrinfoLoopTools(self.data.queryBindUinsLimit, function()
    return self:SVR_GetBindUins()
  end)
  self:Log("result1", result1)
  self.data.bindUinDatas = {}
  if result1 then
    self.data.bindUinDatas = bindUinDatas or {}
  end
  local localUins = self:GetUinFromUinDatas(self.data.localUinDatas)
  self.data.queryLocalUinInfoLimit.CurTime = 0
  local result2, queryUinBindFlags = self:GetSvrinfoLoopTools(self.data.queryLocalUinInfoLimit, function()
    return self:SVR_QueryUins(localUins)
  end)
  self:Log("result2", result2)
  if result2 and next(queryUinBindFlags) then
    local bindFlag = 0
    for k, v in pairs(self.data.localUinDatas) do
      bindFlag = queryUinBindFlags[tonumber(v.Uin)]
      if bindFlag and type(bindFlag) == "number" then
        if bindFlag == 1 then
          v.bindCur = true
        elseif bindFlag == 2 then
          v.bindOther = true
        end
      end
    end
  end
  if not result1 or not result2 then
    self:GoFailOldLoginProcess()
    return bDataPrepare
  end
  self:ResetAllUinDatas()
  self:IntersectionUinDatas()
  self:SetStartLoginUinData({})
  for k, v in pairs(self.data.allUinDatas) do
    if v.bindCur then
      self:Log("SetStartLoginUinData data", v)
      self:SetStartLoginUinData(v)
      break
    end
  end
  bDataPrepare = true
  return bDataPrepare
end

function LoginChannelBindMgr:GetSvrinfoLoopTools(limitTb, func)
  self:Log("GetSvrinfoLoopTools limitTb", limitTb)
  if not limitTb or not func then
    return false, {}
  end
  if limitTb.CurTime >= limitTb.MaxTime then
    return false, {}
  end
  limitTb.CurTime = limitTb.CurTime + 1
  local result, data = func()
  if not result then
    return self:GetSvrinfoLoopTools(limitTb, func)
  end
  limitTb.CurTime = 0
  return result, data
end

function LoginChannelBindMgr:GoFailOldLoginProcess()
  self:Log("GoFailOldLoginProcess")
  LoginSwitchCfg:SetThirdChannelBindLoginSwitch(false)
  local curLoginRecordData = LoginManager:GetCurRecordLoginData()
  self:SetStartLoginUinData(curLoginRecordData)
  self:RefreshLoginPageLoginBt()
end

function LoginChannelBindMgr:RefreshLoginPageLoginBt()
  self:Log("RefreshLoginPageLoginBt")
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH, {bReported = true})
end

function LoginChannelBindMgr:BindFailMoreTimeHandle(uin, code)
  if not uin or code and code == ErrorCode.SDKV2_BIND_OTHER then
    return
  end
  if self.data.bindFailTimes[uin] then
    self.data.bindFailTimes[uin] = self.data.bindFailTimes[uin] + 1
  else
    self.data.bindFailTimes[uin] = 1
  end
  self:CheckBindUinTimeLimit()
end

function LoginChannelBindMgr:CheckPopSelUinsDLg()
  self:Log("CheckPopSelUinsDLg")
  local bPop = false
  local bBindDlgShowSwitch = LoginSwitchCfg:GetThirdChannelBindDlgShowSwitch()
  self:Log("CheckPopSelUinsDLg", bBindDlgShowSwitch)
  if not bBindDlgShowSwitch then
    return bPop
  end
  self:Log("CheckPopSelUinsDLg allUinDatas", self.data.allUinDatas)
  for k1, v1 in pairs(self.data.allUinDatas) do
    if not v1.bindOther and not v1.bindCur then
      self:CloseUinSelPage()
      self:OpenUinSelPage({})
      bPop = true
      break
    end
  end
  return bPop
end

function LoginChannelBindMgr:InsertBindUinDatas(data, bEndIndex)
  self:Log("InsertBindUinDatas, data", data)
  if not (data and next(data)) or not data.Uin then
    return
  end
  for k, v in pairs(self.data.bindUinDatas) do
    if v.Uin == data.Uin then
      self:Log("InsertBindUinDatas uin has exist!, Uin = ", data.Uin)
      table.remove(self.data.bindUinDatas, k)
      break
    end
  end
  table.insert(self.data.bindUinDatas, bEndIndex and #self.data.bindUinDatas + 1 or 1, data)
  print("IntersectionUinDatas bindUinDatas", self.data.bindUinDatas)
end

function LoginChannelBindMgr:IntersectionUinDatas()
  self:Log("IntersectionUinDatas")
  local bindUinDatas = self.data.bindUinDatas
  local localUinDatas = self.data.localUinDatas
  print("IntersectionUinDatas bindUinDatas", bindUinDatas)
  print("IntersectionUinDatas localUinDatas", localUinDatas)
  local allUinDatas = {}
  local bindOtherDatas = {}
  local bFind = false
  for k1, v1 in pairs(localUinDatas) do
    bFind = false
    for k2, v2 in pairs(bindUinDatas) do
      if v1.Uin == v2.Uin then
        bFind = true
        break
      end
    end
    if not bFind then
      if v1.bindOther then
        bindOtherDatas[#bindOtherDatas + 1] = v1
      elseif v1.bindCur then
      else
        allUinDatas[#allUinDatas + 1] = v1
      end
    end
  end
  for k, v in pairs(bindUinDatas) do
    allUinDatas[#allUinDatas + 1] = v
  end
  for k, v in pairs(bindOtherDatas) do
    allUinDatas[#allUinDatas + 1] = v
  end
  self.data.allUinDatas = allUinDatas
  print("IntersectionUinDatas allUinDatas", allUinDatas)
end

function LoginChannelBindMgr:CheckChannelInfoValid()
  local channelInfo
  if GetChannelAuthorInfo then
    channelInfo = GetChannelAuthorInfo()
    if type(channelInfo) == "string" then
      channelInfo = JSON:decode(channelInfo)
    end
  end
  if not channelInfo or not next(channelInfo) then
    return false, nil
  end
  self:Log("channelInfo", channelInfo)
  return true, channelInfo
end

function LoginChannelBindMgr:LoginPreCheck()
  if LoginManager:InterruptPrivatePolicyCheck() then
    return false
  end
  if CheckNetworkErrTipsShow and CheckNetworkErrTipsShow() then
    return false
  end
  if CallJavaChannelLoginStatus and not CallJavaChannelLoginStatus() then
    ShowGameTipsWithoutFilter(GetS(120178), 3)
    return false
  end
  local hasGetChannelInfo, _ = self:CheckChannelInfoValid()
  if not hasGetChannelInfo then
    if CallJavaChannelLoginStatus then
      CallJavaChannelLoginStatus()
    end
    ShowGameTipsWithoutFilter(GetS(120169), 3)
    return false
  end
  local result = _G.g_channelLoginResultFlag
  if result == 0 then
    if JuHeLoginEventCallback then
      JuHeLoginEventCallback(1)
    end
    ShowGameTipsWithoutFilter(GetS(4085), 3)
    return false
  end
  if not self:GetIsPrepareRespData() then
    ShowGameTipsWithoutFilter(GetS(4085), 3)
    return false
  end
  return true
end

function LoginChannelBindMgr:LoginStart(data)
  self:Log("LoginStart data", data)
  if not data then
    return
  end
  if not self:LoginPreCheck() then
    return
  end
  local startLoginLoginData = data
  local bNeedRegister = false
  if not next(startLoginLoginData) then
    if self:CheckPopSelUinsDLg() then
      return
    end
    bNeedRegister = true
  end
  self:Log("LoginStart bNeedRegister", bNeedRegister)
  self:Log("LoginStart registInfo", self.data.registInfo)
  if LoginManager:InnerLoginPreDoing() then
    ShowNoTransparentLoadLoop()
    if bNeedRegister then
      if self.data.registInfo and next(self.data.registInfo) then
      else
        local reslut, _, _, authinfo = self:SVR_BindRegister()
        if not reslut then
          HideNoTransparentLoadLoop()
          return
        end
        self.data.registInfo.Uin = authinfo.Uin
        self.data.registInfo.authinfo = authinfo
      end
      local bindResult, code, bindData = self:SVR_BindUin(self.data.registInfo)
      if not bindResult then
        self:BindFailMoreTimeHandle(self.data.registInfo.Uin, code)
        self:ReportBindReslutStandDataWithCode(2, bindData, 0, code)
        HideNoTransparentLoadLoop()
        return
      end
      self.data.registInfo = {}
      self:ReportBindReslutStandDataWithCode(2, bindData, 1)
      startLoginLoginData = bindData
      self:InsertBindUinDatas(startLoginLoginData, false)
      self:ResetAllUinDatas()
      self:IntersectionUinDatas()
      self:SetStartLoginUinData(startLoginLoginData)
    end
    local reslut, code, data = self:SVR_BindLogin(startLoginLoginData)
    if reslut then
      LoginManager:InnerLoginLogic(bNeedRegister and "first_login" or "not_first_login")
    else
      self:CheckCodeFailPopDlg(code, data)
    end
    HideNoTransparentLoadLoop()
  end
end

function LoginChannelBindMgr:SwitchStart(data)
  self:Log("SwitchStart data", data)
  if not data or not data.account then
    return
  end
  if not self:LoginPreCheck() then
    return
  end
  if AccountManager:isLogin() and AccountManager:getUin() == data.account.Uin then
    ShowGameTipsWithoutFilter(string.format(GetS(120168), tostring(data.account.Uin)))
    return
  end
  if LoginManager:InnerLoginPreDoing() then
    ShowNoTransparentLoadLoop()
    self:AddSecertFlag(data.account, data.enryptPw)
    local reslut, code, respData, bBindFlag, isGoFrameLogin = self:SVR_SwitchLogin(data.account)
    bBindFlag = bBindFlag or -1
    if bBindFlag == 1 then
      self:InsertBindUinDatas(respData, false)
      self:ResetAllUinDatas()
      self:IntersectionUinDatas()
      self:SetStartLoginUinData(respData)
    elseif bBindFlag == 0 then
      self:BindFailMoreTimeHandle(data.account.Uin, code)
    end
    if reslut then
      if isGoFrameLogin then
        LoginManager:InnerLoginLogic()
      else
      end
    else
      self:CheckCodeFailPopDlg(code, respData)
    end
    if bBindFlag ~= -1 then
      local srcType = 5
      if data.qqWechat then
        if data.qqWechat == 1 then
          srcType = 4
        elseif data.qqWechat == 2 then
          srcType = 3
        end
      elseif data.password then
      end
      self:ReportBindReslutStandDataWithCode(srcType, respData, bBindFlag, code)
    end
    HideNoTransparentLoadLoop()
  end
end

function LoginChannelBindMgr:CheckCodeFailPopDlg(code, data)
  self:Log("CheckCodeFailPopDlg data", data)
  if code and code == ErrorCode.SDKV2_TOKEN_INVALID then
    if data and data.loginType and data.loginType == "wecaht" and data.loginType == "qq" then
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_AUTH_AGAIN, {
        loginType = data.loginType
      })
    end
  elseif code and code == ErrorCode.SDKV2_PASSWD_FAILED then
    GetInst("UIManager"):Open("LoginUI", {
      selType = {
        types = {"password"},
        target = "password"
      }
    })
  elseif code and code == ErrorCode.SDKV2_QUESTION_FAILED then
    GetInst("UIManager"):Open("LoginUI", {
      selType = {
        types = {"question"},
        target = "question"
      }
    })
  end
end

function LoginChannelBindMgr:SpecaliCodeToTips(code)
  self:Log("SpecaliCodeToTips code", code)
  local bCheck = false
  if code and code == ErrorCode.SDKV2_BIND_OTHER then
    ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ErrorCode.SDKV2_BIND_OTHER]))
    bCheck = true
  end
  return bCheck
end

function LoginChannelBindMgr:AddSecertFlag(data, bSecert)
  self:Log("AddSecertFlag data", data)
  self:Log("AddSecertFlag bSecert", bSecert)
  if data and next(data) and data.question then
    data.bEnryptPw = bSecert or false
  end
end

function LoginChannelBindMgr:SVR_GetBindUins()
  self:Log("SVR_GetBindUins")
  if AccountManager.sdkv2_query then
    local code, msg, data = AccountManager:sdkv2_query()
    self:Log("SVR_GetBindUins code", code)
    self:Log("SVR_GetBindUins msg", msg)
    self:Log("SVR_GetBindUins data", data)
    if code and code == ErrorCode.OK then
      local respData = data or {}
      for k, v in pairs(respData) do
        v.bindCur = true
        v.bindOther = false
      end
      return true, respData
    elseif LoginSwitchCfg:GetOpenTestTips() then
      if msg and type(msg) == "string" then
        ShowGameTipsWithoutFilter(tostring(msg), 3)
      elseif code and code ~= ErrorCode.OK then
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_query function not exist!")
  end
  return false
end

function LoginChannelBindMgr:SVR_QueryUins(uins)
  self:Log("SVR_QueryUins uins", uins)
  if not uins or not next(uins) then
    return true, {}
  end
  if AccountManager.sdkv2_query_uins then
    local code, msg, data = AccountManager:sdkv2_query_uins(uins)
    self:Log("SVR_QueryUins code", code)
    self:Log("SVR_QueryUins msg", msg)
    self:Log("SVR_QueryUins data", data)
    if code and code == ErrorCode.OK then
      return true, data or {}
    elseif LoginSwitchCfg:GetOpenTestTips() then
      if msg and type(msg) == "string" then
        ShowGameTipsWithoutFilter(tostring(msg), 3)
      elseif code and code ~= ErrorCode.OK then
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      end
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_query_uins function not exist!")
  end
  return false
end

function LoginChannelBindMgr:SVR_BindUin(bindData)
  self:Log("SVR_BindUin bindData", bindData)
  if not bindData or not next(bindData) then
    ShowGameTipsWithoutFilter(GetS(120162), 3)
    return false, ErrorCode.FAILED
  end
  local code, msg, data
  if AccountManager.sdkv2_bind then
    code, msg, data = AccountManager:sdkv2_bind(bindData)
    self:Log("SVR_BindUin code", code)
    self:Log("SVR_BindUin msg", msg)
    self:Log("SVR_BindUin data", data)
    if code and code == ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(120161), 3)
      local respData = data or bindData
      respData.bindCur = true
      respData.bindOther = false
      return true, code, respData
    elseif code and self:SpecaliCodeToTips(code) then
    elseif msg and type(msg) == "string" then
      ShowGameTipsWithoutFilter(tostring(msg), 3)
    elseif code and code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_bind function not exist!")
  end
  return false, code
end

function LoginChannelBindMgr:SVR_BindRegister()
  self:Log("SVR_BindRegister")
  if AccountManager.sdkv2_reg then
    local code, msg, data, baseinfo, authinfo = AccountManager:sdkv2_reg()
    self:Log("SVR_BindRegister code", code)
    self:Log("SVR_BindRegister msg", msg)
    self:Log("SVR_BindRegister data", data)
    self:Log("SVR_BindRegister baseinfo", baseinfo)
    self:Log("SVR_BindRegister authinfo", authinfo)
    if code and code == ErrorCode.OK then
      return true, data or {}, baseinfo, authinfo
    elseif msg and type(msg) == "string" then
      ShowGameTipsWithoutFilter(tostring(msg), 3)
    elseif code and code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_reg function not exist!")
  end
  return false
end

function LoginChannelBindMgr:SVR_BindLogin(loginData)
  self:Log("BindLogin loginData", loginData)
  if not (loginData and next(loginData)) or not loginData.Uin then
    ShowGameTipsWithoutFilter(GetS(4737), 3)
    return false
  end
  local code, msg, data, authinfo
  if AccountManager.sdkv2_login then
    code, msg, data, authinfo = AccountManager:sdkv2_login(loginData.Uin)
    self:Log("SVR_BindLogin code", code)
    self:Log("SVR_BindLogin msg", msg)
    self:Log("SVR_BindLogin data", data)
    self:Log("SVR_BindLogin authinfo", authinfo)
    if code and code == ErrorCode.OK then
      return true, code, data or {}
    elseif code and self:SpecaliCodeToTips(code) then
    elseif msg and type(msg) == "string" then
      ShowGameTipsWithoutFilter(tostring(msg), 3)
    elseif code and code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_login function not exist!")
  end
  return false, code
end

function LoginChannelBindMgr:SVR_SwitchLogin(switchData)
  self:Log("SVR_SwitchLogin switchData", switchData)
  if not (switchData and next(switchData)) or not switchData.Uin then
    ShowGameTipsWithoutFilter(GetS(4737), 3)
    return false, ErrorCode.FAILED
  end
  local code, msg, data, bBindFlag, isGoFrameLogin
  if AccountManager.sdkv2_switch then
    code, msg, data, bBindFlag, isGoFrameLogin = AccountManager:sdkv2_switch(switchData)
    self:Log("SVR_SwitchLogin code", code)
    self:Log("SVR_SwitchLogin msg", msg)
    self:Log("SVR_SwitchLogin data", data)
    self:Log("SVR_SwitchLogin bBindFlag", bBindFlag)
    self:Log("SVR_SwitchLogin isGoFrameLogin", isGoFrameLogin)
    if code and code == ErrorCode.OK then
      local respData = data or switchData
      respData.bindCur = true
      respData.bindOther = false
      return true, code, respData, bBindFlag, isGoFrameLogin
    elseif code and self:SpecaliCodeToTips(code) then
    elseif msg and type(msg) == "string" then
      ShowGameTipsWithoutFilter(tostring(msg), 3)
    elseif code and code ~= ErrorCode.OK then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  else
    ShowGameTipsWithoutFilter(GetS(9924), 3)
    self:Log("sdkv2_switch function not exist!")
  end
  return false, code, {}, bBindFlag
end

function LoginChannelBindMgr:ReportBindPopStandData(oID, evCode, evTable)
  standReportEvent("10000", "TANNEL_BINDMINI_POPUP", oID, evCode, evTable)
end

function LoginChannelBindMgr:ReportBindReslutStandDataWithCode(srcType, data, result, code)
  if code ~= ErrorCode.SDKV2_BIND_OTHER then
    self:ReportBindPopStandData("BindButton", "click", {
      standby1 = srcType or 1,
      standby2 = data and data.Uin or 0,
      standby3 = result or 0
    })
  end
end

LoginChannelBindMgr:GetInst()
