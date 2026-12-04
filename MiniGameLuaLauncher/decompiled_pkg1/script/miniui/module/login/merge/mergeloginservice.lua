F12_RELOAD("MergeLoginService")
print("\232\129\154\229\144\136\231\153\187\229\189\149 MergeLoginService load start")
local MergeLoginService = Class("MergeLoginService")
MNWCode = {}
MNWCode.CODE_LOGIN_FAIL = 5
MNWCode.CODE_ADDICTION_ANTI_RESULT = 29
MNWCode.CODE_ALIAS_ADD_FAIL = 17
MNWCode.CODE_ALIAS_ADD_SUC = 16
MNWCode.CODE_ALIAS_REMOVE_FAIL = 19
MNWCode.CODE_ALIAS_REMOVE_SUC = 18
MNWCode.CODE_BROADCAST_RECEIVER_ENTRY = 30
MNWCode.CODE_CUSTOM_INTERFACE_BACK_DATA = 31
MNWCode.CODE_DEFALT_FAILD = 404
MNWCode.CODE_DEFALT_SUCCESS = 200
MNWCode.CODE_INIT_FAIL = 2
MNWCode.CODE_INIT_SUCCESS = 1
MNWCode.CODE_LOGIN_SUCCESS = 4
MNWCode.CODE_LOGIN_TIMEOUT = 6
MNWCode.CODE_LOGOUT_FAIL = 9
MNWCode.CODE_LOGOUT_SUCCESS = 8
MNWCode.CODE_MIAO_YAN_PRE_LOGIN_FALIED = 41
MNWCode.CODE_MIAO_YAN_PRE_LOGIN_SUC = 40
MNWCode.CODE_NO_NETWORK = 404
MNWCode.CODE_LOGIN_SUCCESS_FINISH = 0
MNWCode.CODE_OWN_ACCOUNT_LOGIN_FAILED = 39
MNWCode.CODE_OWN_ACCOUNT_LOGIN_SUC = 38
MNWCode.CODE_PARAM_ERROR = 21
MNWCode.CODE_PARAM_NOT_COMPLETE = 22
MNWCode.CODE_PAY_FAIL = 11
MNWCode.CODE_PAY_SUCCESS = 10
MNWCode.CODE_PHONE_VER_CODE_FAILED = 33
MNWCode.CODE_PHONE_VER_CODE_SUC = 32
MNWCode.CODE_PUSH_MSG_RECEIVED = 20
MNWCode.CODE_REAL_NAME_REG_FAILED = 28
MNWCode.CODE_REAL_NAME_REG_SUC = 27
MNWCode.CODE_REGISTER_ACCOUNT_FAILED = 37
MNWCode.CODE_REGISTER_ACCOUNT_SUC = 36
MNWCode.CODE_REST_PASSWORD_FAILED = 35
MNWCode.CODE_REST_PASSWORD_SUC = 34
MNWCode.CODE_SHARE_FAILED = 24
MNWCode.CODE_SHARE_SUCCESS = 23
MNWCode.CODE_TAG_ADD_FAIL = 13
MNWCode.CODE_TAG_ADD_SUC = 12
MNWCode.CODE_TAG_DEL_FAIL = 15
MNWCode.CODE_TAG_DEL_SUC = 14
MNWCode.CODE_UNINIT = 3
MNWCode.CODE_UNLOGIN = 7
MNWCode.CODE_UPDATE_FAILED = 26
MNWCode.CODE_UPDATE_SUCCESS = 25
MNWCode.CODE_SEND_VER_CODE_SUC = 32
MNWCode.CODE_SEND_VER_CODE_FAILED = 33
MNWCode.CODE_REST_PASSWORD_SUC = 34
MNWCode.CODE_REST_PASSWORD_FAILED = 35
MNWCode.CODE_REGISTER_ACCOUNT_SUC = 36
MNWCode.CODE_REGISTER_ACCOUNT_FAILED = 37
MNWCode.CODE_OWN_ACCOUNT_LOGIN_SUC = 38
MNWCode.CODE_OWN_ACCOUNT_LOGIN_FAILED = 39
MNWCode.CODE_MIAO_YAN_PRE_LOGIN_SUC = 40
MNWCode.CODE_MIAO_YAN_PRE_LOGIN_FAILED = 41
MNWCode.CODE_PHONE_BIND_FAILED = 44
MNWCode.CODE_PHONE_BIND_SUC = 45
MNWCode.CODE_PHONE_UNBIND_FAILED = 46
MNWCode.CODE_PHONE_UNBIND_SUC = 47
MNWCode.CODE_EMAIL_BIND_FAILED = 48
MNWCode.CODE_EMAIL_BIND_SUC = 49
MNWCode.CODE_EMAIL_UNBIND_FAILED = 50
MNWCode.CODE_EMAIL_UNBIND_SUC = 51
MNWCode.CODE_BIND_FAILED = 52
MNWCode.CODE_BIND_SUC = 53
MNWCode.CODE_UNBIND_FAILED = 54
MNWCode.CODE_UNBIND_SUC = 55
MNWCode.CODE_QUICK_REG_SET_PW_FAILED = 56
MNWCode.CODE_QUICK_REG_SET_PW_SUC = 57
MNWCode.CODE_QUERY_ACCOUNT_BIND_FAILED = 58
MNWCode.CODE_QUERY_ACCOUNT_BIND_SUC = 59
MNWCode.CODE_VERIFY_CODE_FAILED = 60
MNWCode.CODE_VERIFY_CODE_SUC = 61
MNWCode.CODE_DEFAULT_FAILD = 404
MNWCode.CODE_DEFAULT_SUCCESS = 200
MNWCode.CODE_CANCEL_AUTH = 666
EIdentify_Code_Type = {
  Mobile_Reg_Or_Login = 1,
  Mobile_Or_Email_Reset = 2,
  Email_Reg_Or_Login = 3
}
local ACCOUNT_NOT_EXIST = 1031
local TOKEN_OVERDUE_CODE = 1055
local PRECHECK_COUNTRY_OUT_OF_SERVICE = 4179
EBindOrUnbindType = {
  Bind_Phone = 1,
  UnBind_Phone = 2,
  Bind_Email = 3,
  UnBind_Email = 4,
  Bind_FaceBook = 7606710,
  UnBind_FaceBook = 7606710,
  Bind_Google = 7606712,
  UnBind_Google = 7606712
}
EBindAccountType = {
  Email = "Email",
  Mobile = "Mobile",
  Google = "Google",
  FaceBook = "FaceBook"
}
EBindAccountVerCodeType = {
  Get_Bind_Phone_Vcode = 1,
  Get_UnBind_Phone_Vcode = 2,
  Get_Bind_Email_Vcode = 3,
  Get_UnBind_Email_Vcode = 4
}

function DebugMergePrint(text, ...)
  if GetClientInfo():isPC() then
    print("MNW\232\129\154\229\144\136 " .. text, ...)
  elseif GetClientInfo():isAndroid() then
    g_ASLog("MNW\232\129\154\229\144\136 " .. text, ...)
  elseif GetClientInfo():isApple() then
    print("MNW\232\129\154\229\144\136 " .. text, ...)
  end
end

function ReportMergeRecord(sID, cID, oID, event, eventTb)
  if LoginManager:IsSupportMergeSDK() then
    eventTb = eventTb or {}
    local curApiId = 0
    if LuaInterface.getApiId then
      curApiId = LuaInterface:getApiId()
    end
    eventTb.standby2 = "Merge"
    eventTb.standby3 = tostring(curApiId)
    standReportEvent(sID, cID, oID, event, eventTb)
  else
    standReportEvent(sID, cID, oID, event, eventTb)
  end
end

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function MergeLoginService:Init()
  if LoginManager:IsSupportMergeSDK() then
    LoginManager:SetLoginUIInfo(LoginManager.ELoginUIType.Register, {
      ResName = "main_merge_register",
      UIName = "MiniUIMergeRegister"
    })
    LoginManager:SetLoginUIInfo(LoginManager.ELoginUIType.Channel, {
      ResName = "main_merge_channel",
      UIName = "MiniUIMergeChannel"
    })
    LoginManager:SetLoginUIInfo(LoginManager.ELoginUIType.Mobile_Login, {
      ResName = "main_merge_mobile",
      UIName = "MiniUIMergeMobile"
    })
    LoginManager:SetLoginUIInfo(LoginManager.ELoginUIType.Pwd_Login, {
      ResName = "main_merge_pwdlogin",
      UIName = "MiniUIMergePwdLogin"
    })
  end
  if get_game_env() == 11 then
    Android.LOG_CONFIG[Android.SITUATION.JAVA2LUA].switch = true
  else
  end
  DebugMergePrint("\229\136\157\229\167\139\229\140\150\232\129\154\229\144\136\230\156\141\229\138\161")
  self.mergeSDKIns = nil
  if GetClientInfo():isPC() then
    self.mergeSDKIns = ClassList.PCMergeSDKIns.instance()
  elseif GetClientInfo():isAndroid() then
    self.mergeSDKIns = ClassList.AndroidMergeSDKIns.instance()
  elseif GetClientInfo():isApple() then
    self.mergeSDKIns = ClassList.AppleMergeSDKIns.instance()
  end
  self:ClearData()
end

function MergeLoginService:ClearData()
  self.save_account = {}
  self.account_bingding_dict = {}
  self.isWaitingMsg = false
  self.timerId = nil
  self.waitingMsgDict = {}
  self.scheduler = GetInst("MiniUIScheduler")
  self.account_bingding_dict = {}
  self.bind_operation = {
    isBind = -1,
    bindType = "",
    callFunc = nil
  }
  self.logoutCallbackFn = nil
  if GetInst("MergeAccountMgr") then
    GetInst("MergeAccountMgr"):ClearData()
  end
end

function MergeLoginService:StartWaitingMsg(msg, interval)
  self.waitingMsg = msg or ""
  self:StopWaitingMsg(self.scheduler)
  interval = interval or 16
  local repeatTimes = 1
  self.isWaitingMsg = true
  self.timerId = self.scheduler:regGloabel(function()
    DebugMergePrint("\232\182\133\230\151\182\231\173\137\229\190\133")
    if self.waitingMsg == "MergeRegister" then
      ShowGameTips(GetTextByID(1000108, "\228\189\160\229\183\178\232\182\133\230\151\182\239\188\140\232\175\183\233\135\141\230\150\176\230\179\168\229\134\140"), 3)
    else
      ShowGameTips(GetTextByID(3752, "\232\182\133\230\151\182\239\188\140\232\175\183\230\163\128\230\159\165\231\189\145\231\187\156"), 3)
    end
    self:StopWaitingMsg(self.scheduler)
  end, interval, repeatTimes, nil, false)
  if msg ~= nil then
    self.waitingMsgDict[self.timerId] = msg
  end
  DebugMergePrint("\229\144\175\229\138\168\229\174\154\230\151\182\229\153\168 ", msg, self.timerId)
  getglobal("LoadLoopFrame2"):Show()
end

function MergeLoginService:StopWaitingMsg()
  if self.timerId then
    local msg = self.waitingMsgDict[self.timerId] or "unknow"
    DebugMergePrint("\229\129\156\230\173\162\229\174\154\230\151\182\229\153\168 msg=", msg, self.timerId)
    self.waitingMsgDict[self.timerId] = nil
    self.scheduler:unreg(self.timerId)
    self.timerId = nil
  end
  self.isWaitingMsg = false
  getglobal("LoadLoopFrame2"):Hide()
end

function MergeLoginService:IsWaitingMsg()
  return self.isWaitingMsg
end

function MergeLoginService:MergeRegister(accountInfo)
  if self:IsWaitingMsg() then
    DebugMergePrint("\229\189\147\229\137\141\228\187\141\229\156\168\232\175\183\230\177\130\230\156\170\229\164\132\231\144\134\229\174\140\230\136\144")
    return
  end
  if not accountInfo then
    return
  end
  if IsOffline() then
    EnterStandAloneMode(50282)
    return
  end
  DebugMergePrint("\232\175\183\230\177\130\230\179\168\229\134\140")
  accountInfo.actionType = LoginManager.EAccountActionType.Register
  accountInfo.isHistory = false
  accountInfo.isQuickRegister = false
  self:ClearAccountCache()
  DebugMergePrint("[MergeRegister]\231\188\147\229\173\152accountInfo=", accountInfo)
  self:SetAccountCache(accountInfo)
  self:MarkMergeAction()
  self:StartWaitingMsg("MergeRegister")
  self:InitMergeCommonParams()
  if self.mergeSDKIns then
    return self.mergeSDKIns:MergeRegister(self:GetAccountInfo())
  end
end

function MergeLoginService:MergeLogin(accountInfo)
  if self:IsWaitingMsg() then
    DebugMergePrint("[MergeLogin]\229\189\147\229\137\141\228\187\141\229\156\168\232\175\183\230\177\130\230\156\170\229\164\132\231\144\134\229\174\140\230\136\144")
    return
  end
  if not accountInfo then
    DebugMergePrint("[MergeLogin]accountInfo is nil")
    return
  end
  if IsOffline() then
    DebugMergePrint("[MergeLogin]IsOffline")
    EnterStandAloneMode(50282)
    return
  end
  accountInfo.actionType = LoginManager.EAccountActionType.Login
  accountInfo.isHistory = false
  accountInfo.isQuickRegister = false
  self:ClearAccountCache()
  DebugMergePrint("[MergeLogin]\231\188\147\229\173\152accountInfo=", accountInfo)
  self:SetAccountCache(accountInfo)
  self:StartWaitingMsg("MergeLogin")
  self:InitMergeCommonParams()
  if (accountInfo.token and "" ~= accountInfo.token or accountInfo.unifiedToken and "" ~= accountInfo.unifiedToken) and accountInfo.accountType ~= LoginManager.EAccountType.Third then
    self:SetAccountCache({isLogin = true})
    self:SetAccountCache({isHistory = true})
    self:MarkMergeAction()
    DebugMergePrint("[MergeLogin]\229\142\134\229\143\178\232\174\176\229\189\149\231\153\187\229\189\149")
    self:DoGameLogin(accountInfo.unifiedToken, accountInfo.authinfo)
    return
  end
  self:MarkMergeAction()
  if self.mergeSDKIns then
    DebugMergePrint("[MergeLogin]step=no history")
    return self.mergeSDKIns:MergeLogin(self:GetAccountInfo())
  end
end

function MergeLoginService:MergeLogout(uin)
  if self.save_account.isHistory then
    DebugMergePrint("\229\142\134\229\143\178\232\180\166\229\143\183\231\153\187\229\135\186")
  else
    DebugMergePrint("\230\150\176\232\180\166\229\143\183\231\153\187\229\135\186")
  end
  self:StartWaitingMsg("MergeLogout")
  if self.mergeSDKIns then
    return self.mergeSDKIns:MergeLogout(uin)
  end
end

function MergeLoginService:DoGameLogin(unifiedToken, authorInfo)
  DebugMergePrint("[MergeLoginService:DoGameLogin]unifiedToken=", unifiedToken)
  if IsOffline() then
    EnterStandAloneMode(50282)
    return
  end
  local accountInfo = self:GetAccountInfo()
  if not (authorInfo and authorInfo) or authorInfo.token then
  end
  self:SetAccountCache({unifiedToken = unifiedToken})
  local auth_info = {}
  if self.mergeSDKIns then
    local saving_info = {}
    local native_info = {}
    if accountInfo.isHistory then
      local current = self:GetCurrent()
      DebugMergePrint("[MergeLoginService:DoGameLogin]current=", current)
      local cur_auth_info = current.authinfo
      native_info.mac = cur_auth_info.mac or ""
      native_info.imei = cur_auth_info.imei or ""
      native_info.mmodel = cur_auth_info.mmodel or ""
      native_info.udid = cur_auth_info.udid or ""
      native_info.unifiedToken = cur_auth_info.UnifiedToken or ""
      saving_info.userId = cur_auth_info.userId
      local account_type = cur_auth_info.accountType
      if account_type == LoginManager.EAccountType.Third then
        saving_info.thirdAppInfo = cur_auth_info.thirdAppInfo
      elseif account_type == LoginManager.EAccountType.Mobile then
        saving_info.mobileInfo = cur_auth_info.mobileInfo
      end
      DebugMergePrint("\228\187\142\229\142\134\229\143\178\232\180\166\229\143\183\232\175\187\229\143\150 native_info=", native_info)
    else
      native_info = self.mergeSDKIns:GetNativeAuthorInfo()
      DebugMergePrint("\228\187\142\229\142\159\231\148\159\229\177\130\232\175\187\229\143\150 native_info=", native_info)
      if accountInfo.accountType == LoginManager.EAccountType.Third then
        saving_info.thirdAppInfo = {
          appType = accountInfo.thirdAppInfo.appType,
          appNickName = native_info.thirdUserNick
        }
      end
      saving_info.userId = native_info.userId
    end
    auth_info.mac = native_info.mac or ""
    auth_info.imei = native_info.imei or ""
    auth_info.mmodel = native_info.mmodel or ""
    auth_info.udid = native_info.udid or ""
    saving_info.mac = native_info.mac or ""
    saving_info.imei = native_info.imei or ""
    saving_info.mmodel = native_info.mmodel or ""
    saving_info.udid = native_info.udid or ""
    self:SetAccountCache(saving_info)
  end
  auth_info.unifiedToken = unifiedToken
  if accountInfo then
    auth_info.passwd = accountInfo.password or ""
  end
  if not auth_info.passwd or auth_info.passwd == "" or auth_info.passwd == "0" then
    auth_info.passwd = GetClientInfo():getDeviceID()
  end
  DebugMergePrint("\232\175\183\230\177\130\231\153\187\229\189\149\232\180\166\229\143\183\230\156\141", auth_info)
  if not AccountManager.token_auth_loginsdk or not AccountManager.token_auth_logingame then
    DebugMergePrint("\229\191\133\232\166\129\230\142\165\229\143\163\231\188\186\229\164\177")
    ShowGameTips(GetTextByID(50237, "\231\153\187\229\189\149\229\164\177\232\180\165\239\188\140\232\176\131\231\148\168\230\142\165\229\143\163\229\164\177\232\180\165"))
    self:StopWaitingMsg()
  end
  self:StartWaitingMsg("DoGameLogin")
  DebugMergePrint("\232\176\131\231\148\168 token_auth_loginsdk")
  AccountManager:token_auth_loginsdk(auth_info, "/sdk/auth/", "unifiedToken", handler(self, self.OnLoginAccountFunc))
end

function MergeLoginService:OnLoginAccountFunc(retStr)
  DebugMergePrint("token_auth_loginsdk \232\191\148\229\155\158 retStr=", retStr)
  local isOk, ret = pcall(JSON.decode, JSON, retStr)
  if ret and ret.code == ErrorCode.OK and ret.data and ret.data.authinfo then
    local merge_register_ui = LoginManager:GetLoginUI(LoginManager.ELoginUIType.Register)
    local merge_register_info = LoginManager:GetLoginUIInfo(LoginManager.ELoginUIType.Register)
    if merge_register_info and GetInst("MiniUIManager"):IsShown(merge_register_info.UIName) then
      merge_register_ui:SetSubmitCallback(function(isBySaveBtn)
        DebugMergePrint("\231\161\174\232\174\164\232\191\158\230\142\165\230\184\184\230\136\143")
        self:OnLoginAccountSuccess(ret.data.authinfo)
      end)
      merge_register_ui:onSubmitCallback(ret.data.authinfo.Uin)
    else
      self:OnLoginAccountSuccess(ret.data.authinfo)
    end
  else
    self:OnLoginAccountFailed(ret)
  end
end

function MergeLoginService:OnLoginAccountSuccess(authinfo)
  DebugMergePrint("[OnLoginAccountSuccess]\232\175\183\230\177\130\231\153\187\229\189\149\230\184\184\230\136\143")
  if not authinfo then
    DebugMergePrint("[OnLoginAccountSuccess]authinfo is nil")
    return
  end
  if not LoginManager:InnerLoginPreDoing() then
    local msg = GetTextByID(50238, "\231\153\187\229\189\149\229\164\177\232\180\165\239\188\140\232\175\183\230\163\128\230\159\165\231\189\145\231\187\156\229\144\142\229\134\141\229\176\157\232\175\149")
    ShowGameTips(msg)
    self:StopWaitingMsg()
    self:MarkMergeAction({isSuccess = false, msg = msg})
    return
  end
  local save_account = self:GetAccountInfo()
  local unifiedToken = ""
  self:StartWaitingMsg("OnLoginAccountSuccess")
  local code, msg, author_info = AccountManager:token_auth_logingame(authinfo)
  code = code or ErrorCode.OK
  DebugMergePrint("OnLoginAccountSuccess code=", code)
  if type(code) == "number" and code ~= 0 and t_ErrorCodeToString[code] then
    DebugMergePrint("errorcode =", t_ErrorCodeToString[code], "code msg =", GetS(t_ErrorCodeToString[code]))
  end
  DebugMergePrint("msg=", msg)
  DebugMergePrint("author_info=", author_info)
  self:StopWaitingMsg()
  if code == ErrorCode.OK then
    DebugMergePrint("\231\153\187\229\189\149\230\184\184\230\136\143\230\136\144\229\138\159")
    ShowGameTips(GetTextByID(50239, "\231\153\187\229\189\149\230\136\144\229\138\159"))
    local save_author_info = {}
    save_author_info.Uin = author_info.Uin
    if save_account then
      DebugMergePrint("save_account=", save_account)
      save_author_info.userId = save_account.userId or ""
      save_author_info.account = save_account.accountType
      save_author_info.accountType = save_account.accountType
      if save_author_info.accountType == LoginManager.EAccountType.Third then
        save_author_info.thirdAppInfo = {
          appType = self.save_account.thirdAppInfo.appType,
          appNickName = self.save_account.thirdAppInfo.appNickName
        }
      elseif save_author_info.accountType == LoginManager.EAccountType.Mobile then
        save_author_info.mobileInfo = {
          areaCode = self.save_account.mobileInfo.areaCode,
          mobile = self.save_account.mobileInfo.mobile,
          verifyCode = self.save_account.mobileInfo.verifyCode
        }
      end
      unifiedToken = save_account.unifiedToken
    end
    save_author_info.login_account_type = save_author_info.accountType
    local history = AccountManager:load_from_file("history")
    DebugMergePrint("history=", history)
    if history then
      for i, v in ipairs(history) do
        if v.Uin == save_author_info.Uin then
          DebugMergePrint("v.Uin == save_author_info.Uin =", v.Uin, "v.MergeType=", v.MergeType)
          local author = v.authinfo
          if author and v.MergeType then
            DebugMergePrint("v.login_account_type=", author.login_account_type)
            save_author_info.account = author.account
            if author.login_account_type and 0 < author.login_account_type then
              save_author_info.login_account_type = author.login_account_type
              save_author_info.accountType = author.accountType
              if author.accountType == LoginManager.EAccountType.Mobile then
                save_author_info.mobileInfo = author.mobileInfo
              elseif author.accountType == LoginManager.EAccountType.Third then
                save_author_info.thirdAppInfo = author.thirdAppInfo
              end
            end
          else
            save_author_info.login_account_type = nil
          end
        end
      end
    elseif save_account and save_account.isQuickRegister then
      save_author_info.password = LuaInterface:getPasswd()
    end
    save_author_info.token = authinfo.token
    DebugMergePrint("\229\173\152\229\130\168\232\180\166\229\143\183\230\149\176\230\141\174 save_author_info=", save_author_info)
    AccountManager:save_account_to_file(unifiedToken, save_author_info)
    if GetInst("MergeAccountMgr") then
      GetInst("MergeAccountMgr"):SetInGame(true)
    end
    self:QueryAccountBinding()
  else
    EnterStandAloneMode(50282)
  end
  self:OnLoginGameProcess(code, msg, author_info)
end

function MergeLoginService:OnLoginAccountFailed(ret)
  local isSuccess = false
  local msg = ""
  self:StopWaitingMsg()
  if ret and ret.code then
    DebugMergePrint("\233\170\140\232\175\129\232\180\166\229\143\183\229\164\177\232\180\165 code=" .. ret.code .. ",msg=", ret.msg)
    if TOKEN_OVERDUE_CODE == ret.code then
      msg = GetTextByID(50241, "\230\138\177\230\173\137\239\188\140\231\153\187\229\189\149\228\191\161\230\129\175\229\183\178\232\191\135\230\156\159\239\188\140\232\175\183\233\135\141\230\150\176\231\153\187\229\189\149")
      ShowGameTips(msg)
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
    elseif PRECHECK_COUNTRY_OUT_OF_SERVICE == ret.code then
      MessageBox(4, GetS(t_ErrorCodeToString[ret.code]), function(btn)
        if btn == "center" then
          _G.IgnoreEsc = false
          if GameExit then
            return GameExit()
          else
            return GetClientInfo():gameExit()
          end
        end
      end)
    elseif ACCOUNT_NOT_EXIST == ret.code then
      msg = GetTextByID(525, "\232\180\166\229\143\183\228\184\141\229\173\152\229\156\168")
      ShowGameTips(msg)
      LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
    else
      msg = GetTextByID(1000156, "\231\189\145\231\187\156\233\148\153\232\175\175") .. ",code=" .. ret.code
      EnterStandAloneMode(50282)
    end
  else
    DebugMergePrint("\231\189\145\231\187\156\233\148\153\232\175\175")
    msg = GetTextByID(1000156, "\231\189\145\231\187\156\233\148\153\232\175\175")
    EnterStandAloneMode(50282)
  end
  self:MarkMergeAction({isSuccess = false, msg = msg})
end

function MergeLoginService:OnLoginGameProcess(code, msg, author_info)
  local save_account = self:GetAccountInfo()
  local account_type = save_account.accountType
  local action_type = save_account.actionType
  local is_histroy = save_account.isHistory
  local is_quick_register = save_account.isQuickRegister
  DebugMergePrint("[OnLoginGameProcess]")
  DebugMergePrint("code=", code)
  DebugMergePrint("msg=", msg)
  DebugMergePrint("account_type=", account_type)
  DebugMergePrint("action_type=", action_type)
  DebugMergePrint("is_histroy=", is_histroy)
  DebugMergePrint("is_quick_register=", is_quick_register)
  if is_histroy then
    DebugMergePrint("\229\142\134\229\143\178\232\180\166\229\143\183\231\153\187\229\189\149\229\174\140\230\136\144")
    LoginManager:LoginResultProcess(g_enumLoginMode.HISTORY_LOGIN, code, msg, author_info)
  elseif action_type == LoginManager.EAccountActionType.Login then
    if account_type == LoginManager.EAccountType.MiniUin then
      DebugMergePrint("\232\191\183\228\189\160\229\143\183\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.PASSWORD_LOGIN, code, msg, author_info)
    elseif account_type == LoginManager.EAccountType.Email then
      DebugMergePrint("\233\130\174\231\174\177\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.EMAIL, code, msg, author_info)
    elseif account_type == LoginManager.EAccountType.Merge then
      DebugMergePrint("\232\129\154\229\144\136\232\180\166\229\143\183\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.MERGE, code, msg, author_info)
    elseif account_type == LoginManager.EAccountType.Mobile then
      DebugMergePrint("\230\137\139\230\156\186\229\143\183\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.PHONE, code, msg, author_info)
    elseif account_type == LoginManager.EAccountType.Third then
      if save_account.thirdAppInfo.appType == LoginManager.EThirdType.Google then
        DebugMergePrint("Google\231\153\187\229\189\149\229\174\140\230\136\144")
        LoginManager:LoginResultProcess(g_enumLoginMode.GOOGLE_LOGIN, code, msg, author_info)
      elseif save_account.thirdAppInfo.appType == LoginManager.EThirdType.FaceBook then
        DebugMergePrint("FaceBook\231\153\187\229\189\149\229\174\140\230\136\144")
        LoginManager:LoginResultProcess(g_enumLoginMode.FB_LOGIN, code, msg, author_info)
      end
    end
  elseif action_type == LoginManager.EAccountActionType.Register then
    if is_quick_register then
      DebugMergePrint("\229\191\171\233\128\159\230\179\168\229\134\140\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.GUEST_LOGIN, code, msg, author_info)
    else
      DebugMergePrint("\230\179\168\229\134\140\231\153\187\229\189\149\229\174\140\230\136\144")
      LoginManager:LoginResultProcess(g_enumLoginMode.PASSWORD_REGISTERED_LOGIN, code, msg, author_info)
    end
  end
end

function MergeLoginService:SendIdentifyCode(mobileNumber, areaCode, codeType)
  if self:IsWaitingMsg() then
    DebugMergePrint("\229\189\147\229\137\141\228\187\141\229\156\168\232\175\183\230\177\130\230\156\170\229\164\132\231\144\134\229\174\140\230\136\144")
    return
  end
  DebugMergePrint("\232\175\183\230\177\130\233\170\140\232\175\129\231\160\129 " .. mobileNumber .. "," .. areaCode .. "," .. codeType)
  self:StartWaitingMsg("SendIdentifyCode")
  if self.mergeSDKIns then
    return self.mergeSDKIns:SendIdentifyCode(mobileNumber, areaCode, codeType)
  end
end

function MergeLoginService:MergeQuickRegister()
  if self:IsWaitingMsg() then
    DebugMergePrint("\229\189\147\229\137\141\228\187\141\229\156\168\232\175\183\230\177\130\230\156\170\229\164\132\231\144\134\229\174\140\230\136\144")
    return
  end
  DebugMergePrint("\232\175\183\230\177\130\229\191\171\233\128\159\230\179\168\229\134\140")
  local accountInfo = {}
  accountInfo.isHistory = false
  accountInfo.actionType = LoginManager.EAccountActionType.Register
  accountInfo.isQuickRegister = true
  self:ClearAccountCache()
  DebugMergePrint("[MergeQuickRegister]\231\188\147\229\173\152accountInfo=", accountInfo)
  self:SetAccountCache(accountInfo)
  self:MarkMergeAction()
  self:StartWaitingMsg("MergeQuickRegister")
  self:InitMergeCommonParams()
  if self.mergeSDKIns then
    return self.mergeSDKIns:MergeQuickRegister()
  end
end

function MergeLoginService:OnMergeSDKInitResult(isSuccess, ret)
  if isSuccess then
    DebugMergePrint("\232\129\154\229\144\136SDK\229\136\157\229\167\139\229\140\150\230\136\144\229\138\159")
  else
    DebugMergePrint("\232\129\154\229\144\136SDK\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165")
    ShowGameTips(GetTextByID(50244, "\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165"))
  end
end

function MergeLoginService:InitMergeCommonParams()
end

function MergeLoginService:OnMergeRegisterResult(isSuccess, code, ret)
  if isSuccess then
    DebugMergePrint("\230\179\168\229\134\140\230\136\144\229\138\159")
    self:SetAccountCache({isLogin = false})
  else
    DebugMergePrint("\230\179\168\229\134\140\229\164\177\232\180\165code=" .. code .. "," .. ret)
    if not self:OnErrorCode(code, ret) then
      ShowGameTips(GetTextByID(50243, "\230\138\177\230\173\137\239\188\140\230\179\168\229\134\140\229\164\177\232\180\165"))
    end
    self:MarkMergeAction({isSuccess = false, msg = ret})
    self:StopWaitingMsg()
  end
end

function MergeLoginService:OnMergeLoginResult(isSuccess, code, ret, info)
  if isSuccess then
    DebugMergePrint("SDK\230\160\161\233\170\140\231\153\187\229\189\149\230\136\144\229\138\159 ret=", ret)
    if self.mergeSDKIns and self.mergeSDKIns.SetNativeAuthorInfo then
      self.mergeSDKIns:SetNativeAuthorInfo(info)
    end
    self:DoGameLogin(ret, info)
  else
    if not self:OnErrorCode(code, ret) then
      if MNWCode.CODE_LOGIN_TIMEOUT == code then
        DebugMergePrint("\231\153\187\229\189\149\232\182\133\230\151\182 code=", code, ",ret=", ret)
        ShowGameTips(GetTextByID(50245, "\231\153\187\229\189\149\232\182\133\230\151\182\239\188\140\232\175\183\233\135\141\230\150\176\231\153\187\229\189\149"))
      else
        DebugMergePrint("\231\153\187\229\189\149\229\164\177\232\180\165 code=", code, ",ret=", ret)
      end
      EnterStandAloneMode(50282)
    end
    self:MarkMergeAction({isSuccess = false, msg = ret})
    self:StopWaitingMsg()
  end
end

function MergeLoginService:SetSwitchAccountFlag(flag)
  self.switchAccountFlag = flag
end

function MergeLoginService:GetSwitchAccountFlag()
  return self.switchAccountFlag or false
end

function MergeLoginService:OnAuthResult(code, ret, info)
  local is_stop_waiting = false
  code = tonumber(code)
  DebugMergePrint("\230\142\165\230\148\182SDK\229\155\158\229\140\133 code=", code, "ret=", ret)
  if MNWCode.CODE_INIT_SUCCESS == code then
    self:OnMergeSDKInitResult(true, ret)
  elseif MNWCode.CODE_INIT_FAIL == code then
    self:OnMergeSDKInitResult(false, ret)
  elseif MNWCode.CODE_REGISTER_ACCOUNT_SUC == code then
    self:OnMergeRegisterResult(true, code, ret)
  elseif MNWCode.CODE_REGISTER_ACCOUNT_FAILED == code then
    self:OnMergeRegisterResult(false, code, ret)
  elseif MNWCode.CODE_REST_PASSWORD_SUC == code then
    self:OnMergeResetPasswordResult(true, code, ret)
  elseif MNWCode.CODE_REST_PASSWORD_FAILED == code then
    self:OnMergeResetPasswordResult(false, code, ret)
  elseif MNWCode.CODE_OWN_ACCOUNT_LOGIN_FAILED == code then
    self:OnMergeLoginResult(false, code, ret, info)
  elseif MNWCode.CODE_LOGIN_SUCCESS_FINISH == code then
    self:OnMergeLoginResult(true, code, ret, info)
  elseif MNWCode.CODE_CANCEL_AUTH == code then
    self:OnMergeLoginResult(false, code, ret)
  elseif MNWCode.CODE_LOGIN_SUCCESS == code then
  elseif MNWCode.CODE_OWN_ACCOUNT_LOGIN_SUC == code then
  elseif MNWCode.CODE_LOGIN_TIMEOUT == code then
    self:OnMergeLoginResult(false, code, ret, info)
  elseif MNWCode.CODE_LOGIN_FAIL == code then
    self:OnMergeLoginResult(false, code, ret, info)
  elseif MNWCode.CODE_LOGOUT_SUCCESS == code then
    self:OnMergeLogoutResult(true, code, ret)
  elseif MNWCode.CODE_LOGOUT_FAIL == code then
    self:OnMergeLogoutResult(false, code, ret)
  elseif MNWCode.CODE_PHONE_VER_CODE_SUC == code then
    self:OnSendVerCodeResult(true, code, ret)
  elseif MNWCode.CODE_PHONE_VER_CODE_FAILED == code then
    self:OnSendVerCodeResult(false, code, ret)
  elseif MNWCode.CODE_QUERY_ACCOUNT_BIND_SUC == code then
    self:OnQueryAccountBindingResult(true, ret)
  elseif MNWCode.CODE_QUERY_ACCOUNT_BIND_FAILED == code then
    self:OnQueryAccountBindingResult(false, ret)
  elseif MNWCode.CODE_PHONE_BIND_SUC == code or MNWCode.CODE_PHONE_UNBIND_SUC == code then
    self:OnMergeBindingResult(true, code, ret)
  elseif MNWCode.CODE_PHONE_BIND_FAILED == code or MNWCode.CODE_PHONE_UNBIND_FAILED == code then
    self:OnMergeBindingResult(false, code, ret)
  elseif MNWCode.CODE_EMAIL_BIND_SUC == code or MNWCode.CODE_EMAIL_UNBIND_SUC == code then
    self:OnMergeBindingResult(true, code, ret)
  elseif MNWCode.CODE_EMAIL_BIND_FAILED == code or MNWCode.CODE_EMAIL_UNBIND_FAILED == code then
    self:OnMergeBindingResult(false, code, ret)
  elseif MNWCode.CODE_BIND_SUC == code or MNWCode.CODE_UNBIND_SUC == code then
    self:OnMergeBindingResult(true, code, ret)
  elseif MNWCode.CODE_BIND_FAILED == code or MNWCode.CODE_UNBIND_FAILED == code then
    self:OnMergeBindingResult(false, code, ret)
  elseif MNWCode.CODE_QUICK_REG_SET_PW_SUC == code then
    self:OnMergeResetPasswordResult(true, code, ret)
  elseif MNWCode.CODE_QUICK_REG_SET_PW_FAILED == code then
    DebugMergePrint("\229\191\171\233\128\159\230\179\168\229\134\140\232\174\190\231\189\174\229\175\134\231\160\129\229\164\177\232\180\165")
    self:OnMergeResetPasswordResult(false, code, ret)
  elseif MNWCode.CODE_VERIFY_CODE_SUC == code then
    self:OnConfirmEmailResetPwdResult(true, code, ret)
  elseif MNWCode.CODE_VERIFY_CODE_FAILED == code then
    self:OnConfirmEmailResetPwdResult(false, code, ret)
  else
    DebugMergePrint("code:" .. code, ret)
  end
end

function MergeLoginService:SetAccountCache(accountInfo)
  if not self.save_account then
    self.save_account = {}
  end
  if accountInfo.actionType and not self.save_account.actionType then
    self.save_account.actionType = accountInfo.actionType
  end
  if accountInfo.unifiedToken then
    self.save_account.unifiedToken = accountInfo.unifiedToken
  end
  if accountInfo.token then
    self.save_account.token = accountInfo.token
  end
  if accountInfo.isLogin then
    self.save_account.isLogin = accountInfo.isLogin
  end
  if accountInfo.account then
    self.save_account.account = accountInfo.account
  end
  if accountInfo.accountType then
    self.save_account.accountType = accountInfo.accountType
    if accountInfo.accountType == LoginManager.EAccountType.MiniUin then
    end
  end
  if accountInfo.uin then
    DebugMergePrint("\231\188\147\229\173\152\229\189\147\229\137\141\231\153\187\229\189\149\231\148\168\230\136\183\231\154\132uin=", accountInfo.uin)
    self.save_account.uin = accountInfo.uin
  end
  if accountInfo.password then
    self.save_account.password = accountInfo.password
    self.save_account.question = nil
  elseif accountInfo.question then
    self.save_account.question = {
      questionId = accountInfo.question.questionId,
      answer = accountInfo.question.answer
    }
    self.save_account.password = nil
  end
  if accountInfo.passwordFlag then
    self.save_account.passwordFlag = accountInfo.passwordFlag
  end
  if accountInfo.mobileInfo then
    self.save_account.mobileInfo = {
      mobile = accountInfo.mobileInfo.mobile,
      areaCode = accountInfo.mobileInfo.areaCode,
      verifyCode = accountInfo.mobileInfo.verifyCode
    }
  end
  if accountInfo.thirdAppInfo then
    if not self.save_account.thirdAppInfo then
      self.save_account.thirdAppInfo = {}
    end
    if accountInfo.thirdAppInfo.appType then
      self.save_account.thirdAppInfo.appType = accountInfo.thirdAppInfo.appType
    end
    if accountInfo.thirdAppInfo.appNickName then
      self.save_account.thirdAppInfo.appNickName = accountInfo.thirdAppInfo.appNickName
    end
  end
  if accountInfo.isHistory then
    self.save_account.isHistory = accountInfo.isHistory
  end
  if accountInfo.isQuickRegister then
    self.save_account.isQuickRegister = accountInfo.isQuickRegister
  end
  if accountInfo.bindings then
    self.save_account.bindings = accountInfo.bindings
  end
  if accountInfo.userId then
    self.save_account.userId = accountInfo.userId
  end
  if accountInfo.setPwdFlag then
    self.save_account.setPwdFlag = accountInfo.setPwdFlag
  end
end

function MergeLoginService:ClearAccountCache()
  self.save_account = {}
end

function MergeLoginService:GetAccountInfo()
  return self.save_account
end

function MergeLoginService:MarkMergeAction(finishRet)
  local save_account = self:GetAccountInfo()
  local account_type = save_account.accountType
  local is_histroy = save_account.isHistory
  local action_type = save_account.actionType
  local login_type = 2
  DebugMergePrint("\231\187\159\232\174\161-\231\153\187\229\189\149\228\191\161\230\129\175 action_type =", action_type)
  DebugMergePrint("\231\187\159\232\174\161-\231\153\187\229\189\149\228\191\161\230\129\175 account_type =", account_type)
  DebugMergePrint("\231\187\159\232\174\161-\231\153\187\229\189\149\228\191\161\230\129\175 is_histroy =", is_histroy)
  if is_histroy then
    login_type = 6
  elseif action_type == LoginManager.EAccountActionType.Login then
    if account_type == LoginManager.EAccountType.MiniUin then
      login_type = 2
    elseif account_type == LoginManager.EAccountType.Email then
      login_type = 2
    elseif account_type == LoginManager.EAccountType.Merge then
      login_type = 2
    elseif account_type == LoginManager.EAccountType.Mobile then
      login_type = 8
    elseif account_type == LoginManager.EAccountType.Third then
      if save_account.thirdAppInfo.appType == LoginManager.EThirdType.Google then
        login_type = 7
      elseif save_account.thirdAppInfo.appType == LoginManager.EThirdType.FaceBook then
        login_type = 3
      elseif save_account.thirdAppInfo.appType == LoginManager.EThirdType.Apple then
        login_type = 9
      end
    end
  elseif action_type == LoginManager.EAccountActionType.Register then
    if save_account.isQuickRegister then
      login_type = 4
    else
      login_type = 5
    end
  end
  local standby1_param = {
    login_type = login_type,
    ping = AccountManager:get_account_ping()
  }
  local event_code = "login_active"
  if not finishRet then
    self.enterGameDuration = os.time()
    DebugMergePrint("\231\187\159\232\174\161-\231\153\187\229\189\149\230\191\128\230\180\187\229\159\139\231\130\185", event_code, standby1_param)
  else
    local nickName = AccountManager:getNickName()
    if self.enterGameDuration then
      standby1_param.sec_dur = os.time() - self.enterGameDuration
      self.enterGameDuration = os.time()
    end
    if finishRet.isSuccess then
      event_code = "login_success"
      if finishRet.isFirstLogin then
        standby1_param.login_account_type = 2
      else
        standby1_param.login_account_type = 1
      end
    else
      event_code = "login_failed"
      standby1_param.fail_msg = finishRet.msg or ""
    end
    if login_type == 8 then
      local mobileUI = LoginManager:GetLoginUI(LoginManager.ELoginUIType.Mobile_Login)
      if mobileUI then
        mobileUI:markMobileEvent(finishRet.isSuccess, finishRet.msg)
      end
    end
  end
  local json_str = JSON:encode(standby1_param)
  DebugMergePrint("\231\187\159\232\174\161-\230\156\128\231\187\136\228\184\138\230\138\165\229\159\139\231\130\185 event_code=", event_code, ",json_str=", json_str)
  if finishRet then
    if finishRet.isSuccess then
      if self.save_account.mobileInfo then
        ReportMergeRecord("10000", "tech_popup_phone", "login_click", "success", {standby1 = json_str})
      end
    elseif self.save_account.mobileInfo then
      ReportMergeRecord("10000", "tech_popup_phone", "login_click", "failed", {standby1 = json_str})
    end
  end
  ReportMergeRecord("10000", "tech_login_page", "", event_code, {standby1 = json_str})
  if event_code == "login_success" then
    ReportEventToAppsFlyerEx("10000", "tech_login_page", "", event_code, nil, true)
  end
end

function onAuthResult(code, ret, info)
  local service = LoginManager:GetMergeService()
  if service then
    service:OnAuthResult(code, ret, info)
  end
end

function setJHPassWord(unifiedToken, account, password)
  DebugMergePrint("SDK\232\191\148\229\155\158\229\191\171\233\128\159\230\179\168\229\134\140\232\180\166\229\143\183\228\191\161\230\129\175\239\188\154account=", account, password, unifiedToken)
  local service = LoginManager:GetMergeService()
  if service then
    service:SetAccountCache({
      unifiedToken = unifiedToken,
      account = account,
      password = password,
      accountType = LoginManager.EAccountType.Merge
    })
  end
end

function MergeLoginService:OnMergeLogoutResult(isSuccess, code, ret)
  DebugMergePrint("\231\153\187\229\135\186\231\187\147\230\158\156\232\191\148\229\155\158 isSuccess=", isSuccess, ",code=", code, ",ret=", ret)
  if isSuccess then
  elseif not self:OnErrorCode(code, ret) then
    ShowGameTips(GetTextByID(50240, "\230\138\177\230\173\137\239\188\140\231\153\187\229\135\186\232\180\166\229\143\183\229\164\177\232\180\165"))
  end
end

function onLogoutResult(logutMsg)
  DebugMergePrint("SDK\229\155\158\232\176\131\231\153\187\229\135\186\229\135\189\230\149\176", logutMsg)
  local service = LoginManager:GetMergeService()
  if service then
    service:onLogoutResult("success" == logutMsg)
  end
end

function MergeLoginService:onLogoutResult(isOK)
  self:StopWaitingMsg()
  if isOK then
    DebugMergePrint("\231\153\187\229\135\186\230\136\144\229\138\159")
    GetInst("MergeAccountMgr"):ClearAccountRecord(AccountManager:getUin())
    if self:GetLogoutCallbackFn() then
      self:GetLogoutCallbackFn()(true)
    end
    self:ClearData()
  else
    DebugMergePrint("\231\153\187\229\135\186\229\164\177\232\180\165")
    if self:GetLogoutCallbackFn() then
      self:GetLogoutCallbackFn()(false)
    end
  end
end

function MergeLoginService:SetLogoutCallbackFn(fn)
  self.logoutCallbackFn = fn
end

function MergeLoginService:GetLogoutCallbackFn()
  return self.logoutCallbackFn
end

function MergeLoginService:OnErrorCode(code, ret)
  local retJson = JSON:decode(ret)
  DebugMergePrint("retJson=", retJson)
  if retJson then
    local errorCode = retJson.resultCode or retJson.errorCode or 0
    errorCode = tonumber(errorCode)
    DebugMergePrint("errorCode=", errorCode)
    if errorCode == 1024 then
      ShowGameTips(GetTextByID(1000106, "\230\138\177\230\173\137\239\188\140\229\175\134\231\160\129\230\136\150\232\128\133\232\191\183\228\189\160\229\143\183/\233\130\174\231\174\177\233\148\153\232\175\175"))
    elseif errorCode == 1028 then
      ShowGameTips(GetTextByID(386, "\230\156\141\229\138\161\229\153\168\231\185\129\229\191\153,\232\175\183\233\135\141\229\144\175\230\184\184\230\136\143\229\134\141\232\175\149"))
    elseif errorCode == 1030 then
      ShowGameTips(GetTextByID(1000111, "\230\138\177\230\173\137\239\188\140\232\175\165\231\148\168\230\136\183\229\144\141\228\184\141\229\143\175\231\148\168"))
    elseif errorCode == ACCOUNT_NOT_EXIST then
      ShowGameTips(GetTextByID(525, "\232\180\166\229\143\183\228\184\141\229\173\152\229\156\168"))
    elseif errorCode == 1032 then
      ShowGameTips(GetTextByID(6089, "\233\170\140\232\175\129\231\160\129\233\148\153\232\175\175"))
    elseif errorCode == 1044 then
      ShowGameTips(GetTextByID(1000106, "\230\138\177\230\173\137\239\188\140\229\175\134\231\160\129\230\136\150\232\128\133\232\191\183\228\189\160\229\143\183/\233\130\174\231\174\177\233\148\153\232\175\175"))
    elseif errorCode == 1045 then
      ShowGameTips(GetTextByID(50394, "\233\170\140\232\175\129\229\164\177\232\180\165\239\188\140\232\175\183\230\160\184\229\175\185\230\137\139\230\156\186\229\143\183\228\184\142\233\170\140\232\175\129\231\160\129"))
    elseif errorCode == 1050 then
      ShowGameTips(GetTextByID(1000106, "\230\138\177\230\173\137\239\188\140\229\175\134\231\160\129\230\136\150\232\128\133\232\191\183\228\189\160\229\143\183/\233\130\174\231\174\177\233\148\153\232\175\175"))
    elseif errorCode == 52 then
      ShowGameTips(GetTextByID(50631, "\232\175\165App\229\183\178\231\187\145\229\174\154\229\133\182\228\187\150\232\180\166\229\143\183"))
    elseif errorCode == 1038 then
      ShowGameTips(GetTextByID(50632, "\232\175\165\230\137\139\230\156\186\229\183\178\232\162\171\229\133\182\228\187\150\232\180\166\229\143\183\231\187\145\229\174\154"))
    elseif errorCode == 1039 then
      ShowGameTips(GetTextByID(50633, "\232\175\165\233\130\174\231\174\177\229\183\178\232\162\171\229\133\182\228\187\150\232\180\166\229\143\183\231\187\145\229\174\154"))
    elseif errorCode == 1023 then
      ShowGameTips(GetTextByID(6088, "\232\175\165\233\130\174\231\174\177\230\156\170\231\187\145\229\174\154\232\191\135\232\191\183\228\189\160\229\143\183"))
    elseif errorCode == 10201004 then
      ShowGameTips(GetTextByID(50634, "\233\130\174\231\174\177\229\143\183\228\184\142\232\191\183\228\189\160\229\143\183\228\184\141\229\140\185\233\133\141"))
    elseif errorCode == 666 then
      ShowGameTips(GetTextByID(55049, "\229\143\150\230\182\136\230\142\136\230\157\131"))
    else
      return false
    end
    return true
  else
    return false
  end
end

function MergeLoginService:QueryAccountBinding()
  local uin = AccountManager:getUin()
  local userId = self:GetUserId()
  DebugMergePrint("MergeLoginService \230\159\165\232\175\162\231\187\145\229\174\154\229\133\179\231\179\187 uin=", uin, ",userId=", userId)
  self.mergeSDKIns:QueryAccountBinding(userId)
  self:StartWaitingMsg("QueryAccountBinding")
end

function MergeLoginService:GetAccountBindingDict()
  return self.account_bingding_dict
end

function MergeLoginService:OnQueryAccountBindingResult(isSuccess, ret)
  self:StopWaitingMsg()
  if not isSuccess then
    DebugMergePrint("\230\159\165\232\175\162\231\187\145\229\174\154\229\133\179\231\179\187-\229\164\177\232\180\165", ret)
    return
  end
  DebugMergePrint("\230\159\165\232\175\162\231\187\145\229\174\154\229\133\179\231\179\187-\230\136\144\229\138\159", ret)
  self.account_bingding_dict = {}
  local retJson = JSON:decode(ret)
  if not retJson or not retJson.resultMsg then
    DebugMergePrint("\232\191\148\229\155\158\231\187\145\229\174\154\229\133\179\231\179\187\230\149\176\230\141\174\231\177\187\229\158\139\230\156\137\232\175\175")
    return
  end
  local infoJson = JSON:decode(retJson.resultMsg)
  if not (infoJson and infoJson.thirdInfos) or #infoJson.thirdInfos == 0 then
    DebugMergePrint("\228\184\141\229\173\152\229\156\168\228\187\187\228\189\149\231\187\145\229\174\154\229\133\179\231\179\187")
  else
    self:UpdateAccountBinding(infoJson.thirdInfos)
  end
  DebugMergePrint("account_bingding_dict=", self.account_bingding_dict)
  GetInst("MergeAccountMgr"):RefreshMergeAccountBinding()
end

function MergeLoginService:UpdateAccountBinding(infos)
  for i, v in ipairs(infos) do
    local info = {}
    info.isBind = v.isBind or true
    info.userId = v.accountNum
    info.detail = v.thirdUserName
    if v.mergeChannelId == 7606710 then
      self.account_bingding_dict[EBindAccountType.FaceBook] = info
    elseif v.mergeChannelId == 7606712 then
      self.account_bingding_dict[EBindAccountType.Google] = info
    elseif v.mergeChannelId == -1 then
      self.account_bingding_dict[EBindAccountType.Email] = info
    elseif v.mergeChannelId == -2 then
      self.account_bingding_dict[EBindAccountType.Mobile] = info
    else
      DebugMergePrint("\228\184\141\229\143\175\232\175\134\229\136\171\231\154\132\231\187\145\229\174\154\229\133\179\231\179\187 mergeChannelId=", v.mergeChannelId)
    end
  end
end

function MergeLoginService:MergeBindAccount(bindType, extraInfo)
  local userId = self:GetUserId()
  if bindType == EBindAccountType.FaceBook or bindType == EBindAccountType.Google then
    DebugMergePrint("\231\187\145\229\174\154\231\172\172\228\184\137\230\150\185 userId=", userId, ",bindType=", bindType)
    self.mergeSDKIns:BindThirdAccount(userId, string.upper(bindType))
  else
    local operateType = bindType == EBindAccountType.Email and EBindOrUnbindType.Bind_Email or EBindOrUnbindType.Bind_Phone
    DebugMergePrint("\231\187\145\229\174\154\233\157\158\231\172\172\228\184\137\230\150\185 userId=", userId, ",operateType=", operateType)
    self.mergeSDKIns:BindNonThirdAccount(userId, operateType, extraInfo)
  end
end

function MergeLoginService:MergeUnBindAccount(bindType, extraInfo)
  local userId = self:GetUserId()
  if bindType == EBindAccountType.FaceBook or bindType == EBindAccountType.Google then
    DebugMergePrint("\232\167\163\231\187\145\231\172\172\228\184\137\230\150\185 userId=", userId, ",bindType=", bindType)
    local operateType = bindType == EBindAccountType.FaceBook and EBindOrUnbindType.UnBind_FaceBook or EBindOrUnbindType.UnBind_Google
    self.mergeSDKIns:UnBindThirdAccount(userId, string.upper(bindType))
  else
    local operateType = bindType == EBindAccountType.Email and EBindOrUnbindType.UnBind_Email or EBindOrUnbindType.UnBind_Phone
    DebugMergePrint("\232\167\163\231\187\145\233\157\158\231\172\172\228\184\137\230\150\185 userId=", userId, ",operateType=", operateType)
    self.mergeSDKIns:BindNonThirdAccount(userId, operateType, extraInfo)
  end
end

function MergeLoginService:AddBindOperation(bindType, isBind, callfunc)
  self.bind_operation.bindType = bindType
  self.bind_operation.bindFlag = isBind and 1 or 2
  self.bind_operation.callFunc = callfunc
end

function MergeLoginService:OnMergeBindingResult(isSuccess, code, ret)
  self:StopWaitingMsg()
  DebugMergePrint("bind_operation=", self.bind_operation)
  local bindType = self.bind_operation.bindType
  local bindFlag = self.bind_operation.bindFlag
  if isSuccess then
    local isBind = bindFlag == 1
    DebugMergePrint(is_bind == 1 and "\231\187\145\229\174\154\230\136\144\229\138\159" or "\232\167\163\231\187\145\230\136\144\229\138\159")
    GetInst("MergeAccountMgr"):OnBindAccountSuccess(isBind, bindType)
    self:QueryAccountBinding()
  elseif not self:OnErrorCode(code, ret) then
    DebugMergePrint("\231\187\145\229\174\154\230\136\150\232\167\163\231\187\145\229\164\177\232\180\165")
  end
  if self.bind_operation.callFunc and type(self.bind_operation.callFunc) == "function" then
    self.bind_operation.callFunc(bindFlag, bindType)
  end
  self.bind_operation.bindType = ""
  self.bind_operation.bindFlag = -1
  self.bind_operation.callFunc = nil
end

function MergeLoginService:MergeResetPassword(uin, email, password)
  local account_type = self:GetCurAccountType()
  local has_password = self:HasSetPassword()
  local is_special_account = false
  if account_type == LoginManager.EAccountType.Mobile then
    is_special_account = true
  elseif account_type == LoginManager.EAccountType.Email then
    is_special_account = true
  elseif account_type == LoginManager.EAccountType.Third then
    is_special_account = true
  elseif has_password then
    is_special_account = true
  end
  if is_special_account or email and "" ~= email then
    DebugMergePrint("\233\135\141\232\174\190\229\175\134\231\160\129 uin=", uin, " ,email=", email, ",password=", password)
    self.mergeSDKIns:ResetPasswordByUin(email, password)
  else
    local userId = self:GetUserId()
    DebugMergePrint("\230\184\184\229\174\162\232\180\166\229\143\183\233\166\150\230\172\161\232\174\190\231\189\174\229\175\134\231\160\129\229\175\134\231\160\129 uin=", uin, " ,userId=", userId, ",password=", password)
    self.mergeSDKIns:FirstTimeToSetPassword(userId, password)
  end
end

function MergeLoginService:MergeRecoverPassword(email, password)
  DebugMergePrint("\230\137\190\229\155\158\232\180\166\229\143\183-\233\135\141\232\174\190\229\175\134\231\160\129 email=", email, " ,password=", password)
  self.mergeSDKIns:ResetPasswordByUin(email, password)
end

function MergeLoginService:OnMergeResetPasswordResult(isSuccess, code, ret)
  if isSuccess then
    DebugMergePrint("\232\174\190\231\189\174\229\175\134\231\160\129\230\136\144\229\138\159")
    ShowGameTips(GetTextByID(50611, "\228\191\174\230\148\185\229\175\134\231\160\129\230\136\144\229\138\159"))
    GetInst("MergeAccountMgr"):OnMergeResetPasswordResult(isSuccess, code, ret)
    self:SetAccountCache({setPwdFlag = true})
  else
    DebugMergePrint("\232\174\190\231\189\174\229\175\134\231\160\129\229\164\177\232\180\165")
    if not self:OnErrorCode(code, ret) then
      ShowGameTips(GetTextByID(50247, "\232\174\190\231\189\174\229\175\134\231\160\129\229\164\177\232\180\165"))
    end
    self:MarkMergeAction({isSuccess = false, msg = ret})
  end
  self:StopWaitingMsg()
end

function MergeLoginService:SendMobileBindingVerCode(isBind, mobileNumber, areaCode)
  local userId = self:GetUserId()
  local operateType = isBind and EBindAccountVerCodeType.Get_Bind_Phone_Vcode or EBindAccountVerCodeType.Get_UnBind_Phone_Vcode
  DebugMergePrint("\229\143\145\233\128\129\232\180\166\229\143\183\231\187\145\229\174\154-\230\137\139\230\156\186\233\170\140\232\175\129\231\160\129 isBind=", isBind, ",userId=", userId, ",mobileNumber=", mobileNumber, ",areaCode=", areaCode, ",operateType=", operateType)
  self.mergeSDKIns:SendMobileBindingVerCode(userId, mobileNumber, areaCode, operateType)
end

function MergeLoginService:SendEmailBindingVerCode(isBind, email)
  local userId = self:GetUserId()
  local operateType = isBind and EBindAccountVerCodeType.Get_Bind_Email_Vcode or EBindAccountVerCodeType.Get_UnBind_Email_Vcode
  DebugMergePrint("\229\143\145\233\128\129\232\180\166\229\143\183\231\187\145\229\174\154-\233\130\174\231\174\177\233\170\140\232\175\129\231\160\129 isBind=", isBind, ",userId=", userId, ",email=", email, ",operateType=", operateType)
  self.mergeSDKIns:SendEmailBindingVerCode(userId, email, operateType)
end

function MergeLoginService:SendEmailResetPwdVerCode(email, uin)
  if not uin or uin == 0 then
    uin = ""
  end
  DebugMergePrint("\229\143\145\233\128\129\233\135\141\231\189\174\229\175\134\231\160\129-\233\130\174\231\174\177 email=", email, ",uin=", uin)
  self.mergeSDKIns:SendEmailResetPwdVerCode(email, uin)
end

function MergeLoginService:ConfirmEmailResetPwd(email, verCode)
  DebugMergePrint("\231\161\174\232\174\164\233\135\141\231\189\174\229\175\134\231\160\129-\233\130\174\231\174\177 email=", email, ",verCode=", verCode)
  self.mergeSDKIns:ConfirmEmailResetPwd(email, verCode)
end

function MergeLoginService:OnConfirmEmailResetPwdResult(isSuccess, code, ret)
  if not isSuccess then
    self:OnErrorCode(code, ret)
    return
  end
  GetInst("MergeAccountMgr"):OnConfirmEmailResetPwdResult(isSuccess, code, ret)
end

function MergeLoginService:OnSendVerCodeResult(isSuccess, code, ret)
  if isSuccess then
    DebugMergePrint("\233\170\140\232\175\129\231\160\129\229\143\145\233\128\129\230\136\144\229\138\159")
    ShowGameTips(GetTextByID(3427, "\233\170\140\232\175\129\231\160\129\229\183\178\229\143\145\233\128\129"))
  elseif not self:OnErrorCode(code, ret) then
    ShowGameTips(GetTextByID(50246, "\233\170\140\232\175\129\231\160\129\229\143\145\233\128\129\229\164\177\232\180\165"))
  end
  GetInst("MergeAccountMgr"):OnSendVerCodeResult(isSuccess, code, ret)
  self:StopWaitingMsg()
end

function MergeLoginService:GetCurrent()
  local uin = self.save_account.uin
  local history = AccountManager:load_from_file("history")
  DebugMergePrint("[MergeLoginService:GetCurrent]uin=", uin)
  if uin and history then
    for i, v in ipairs(history) do
      if v.Uin == uin then
        DebugMergePrint("[MergeLoginService:GetCurrent]\232\191\148\229\155\158\229\142\134\229\143\178\229\136\151\232\161\168\230\149\176\230\141\174 v=", v)
        return v
      end
    end
  end
  local current = AccountManager:load_from_file("current")
  DebugMergePrint("[MergeLoginService:GetCurrent]\232\191\148\229\155\158\228\184\138\230\172\161\231\153\187\229\189\149\231\154\132current=", current)
  return current
end

function MergeLoginService:GetUserId()
  if self.save_account and self.save_account.userId and self.save_account.userId ~= "" then
    DebugMergePrint("return save_account.userId=", self.save_account.userId)
    return self.save_account.userId
  end
  local userId = ""
  local current = self:GetCurrent()
  DebugMergePrint("[MergeLoginService:GetUserId]current=", current)
  if current and current.MergeType then
    userId = current.UserId or current.authinfo.userId
  end
  if userId ~= "" then
    DebugMergePrint("return userId=", current)
    return userId
  end
  local nativeAuthorInfo = self.mergeSDKIns:GetNativeAuthorInfo()
  userId = nativeAuthorInfo.userId or ""
  DebugMergePrint("return nativeAuthorInfo.userId=", userId)
  return userId
end

function MergeLoginService:IsMergeAccount()
  local userId = self:GetUserId()
  local hasNumber = false
  local hasChar = false
  for i = 1, #userId do
    local charcode = tonumber(string.byte(userId, i, i))
    if 48 <= charcode and charcode <= 57 then
      hasNumber = true
    elseif 65 <= charcode and charcode <= 90 then
      hasChar = true
    elseif 97 <= charcode and charcode <= 122 then
      hasChar = true
    end
  end
  return hasChar
end

function MergeLoginService:GetCurAccountType()
  local save_account = self:GetAccountInfo()
  if save_account then
    DebugMergePrint("GetCurAccountType use cache accountType=", save_account.accountType)
    return save_account.accountType
  end
  local current = self:GetCurrent()
  if current and current.MergeType and current.authinfo then
    DebugMergePrint("GetCurAccountType use current accountType=", current.authinfo.accountType)
    return current.authinfo.accountType
  end
  DebugMergePrint("GetCurAccountType can not find accountType")
end

function MergeLoginService:IsBindEmail()
  local bindings = self:GetAccountBindingDict()
  if bindings then
    local type = EBindAccountType.Email
    if bindings[type] and bindings[type].isBind then
      return true
    end
  end
  if AccountManager:hasBindedEmail() == 1 then
    return true
  end
  return false
end

function MergeLoginService:HasSetPassword()
  local account = AccountManager.account
  if not account then
    return false
  end
  local const = account.const
  local Account = account.Account
  local bit = account.bit
  local UinFlag = Account.UinFlag
  local ret = bit.band(UinFlag, 1) == 1
  if not ret then
    local account_info = self:GetAccountInfo()
    DebugMergePrint("\229\189\147\229\137\141\230\160\135\232\174\176\228\189\141 setPwdFlag=", account_info.setPwdFlag)
    ret = account_info.setPwdFlag or false
  end
  DebugMergePrint("\229\189\147\229\137\141\230\160\135\232\174\176\228\189\141 UinFlag=", UinFlag, ",ret=", ret)
  return ret
end

print("\232\129\154\229\144\136\231\153\187\229\189\149 MergeLoginService load finish")
