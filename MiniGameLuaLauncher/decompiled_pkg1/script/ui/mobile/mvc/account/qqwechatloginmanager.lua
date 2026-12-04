local QQWeChatLoginManager = Class("QQWeChatLoginManager")
local instance

function QQWeChatLoginManager:GetInst()
  if instance == nil then
    instance = ClassList.QQWeChatLoginManager.instance()
  end
  return instance
end

function QQWeChatLoginManager:Init()
  self.data = {}
  self.define = {}
  self.data.LoginTypeData = {}
  self.data.BindAndLoginData = {}
  self.data.LoginQQWeChatSdkUserData = {
    appid = "",
    from = "Bind",
    isInGame = 0,
    inner_from = 0
  }
  self.define.type = {
    qq = 1,
    wechat = 2,
    kuaishou = 3
  }
  self.define.organizeInfoFun = {
    [self.define.type.kuaishou] = self.OrganizeInfoData_kuaishou
  }
end

function QQWeChatLoginManager:CheckHistoryInSide(uin)
  if not uin then
    return false
  end
  local accountHistories = AccountManager:get_account_history_list()
  if not accountHistories or #accountHistories <= 0 then
    return false
  end
  local length = #accountHistories
  uin = tonumber(uin)
  for i = 1, length do
    if uin == accountHistories[i].Uin then
      return true
    end
  end
  return false
end

function QQWeChatLoginManager:GetAccountHistoryList()
  local datadef = AccountManager:get_account_history_list()
  if not datadef then
    return
  end
  return datadef
end

function QQWeChatLoginManager:GetLoginHistoryData()
  local hasQQ = AccountManager:is_bind_qq()
  local hasWeChat = AccountManager:is_bind_wechat()
  print("======hasQQ,hasWeChat===", hasQQ, hasWeChat)
  if WeChatOptionConfig() and hasWeChat == true then
    self.data.LoginTypeData.wechat_type = 1
  elseif QQOptionConfig() and hasQQ == true then
    self.data.LoginTypeData.qq_type = 1
  end
  return self.data.LoginTypeData
end

function QQWeChatLoginManager:HasLoginHistoryData()
  self:GetLoginHistoryData()
  if not self.data.LoginTypeData.wechat_type and not self.data.LoginTypeData.qq_type and not self.data.LoginTypeData.uin_type then
    return false
  else
    return true
  end
end

function QQWeChatLoginManager:SetBindUinAndLoginData(type, uin, pwd, question)
  self.data.BindAndLoginData = {}
  self.data.BindAndLoginData.Type = type
  self.data.BindAndLoginData.Uin = uin
  self.data.BindAndLoginData.PassWord = pwd
  self.data.BindAndLoginData.Question = question
end

function QQWeChatLoginManager:GetBindUinAndLoginData()
  return self.data.BindAndLoginData
end

function QQWeChatLoginManager:SetLoginQQWeChatSdkUserData(appid, from, isInGame, inner_from)
  self.data.LoginQQWeChatSdkUserData.appid = appid
  self.data.LoginQQWeChatSdkUserData.from = from
  self.data.LoginQQWeChatSdkUserData.isInGame = isInGame
  if not inner_from then
    self.data.LoginQQWeChatSdkUserData.inner_from = 0
  else
    self.data.LoginQQWeChatSdkUserData.inner_from = inner_from
  end
end

function QQWeChatLoginManager:GetLoginQQWeChatSdkUserData()
  return self.data.LoginQQWeChatSdkUserData
end

function QQWeChatLoginManager:OrganizeLoginSdkUserData(type)
  if type == self.define.type.kuaishou and self.data.LoginQQWeChatSdkUserData.from == "Bind" then
    self.data.LoginQQWeChatSdkUserData.from = "Login"
  end
end

function QQWeChatLoginManager:ResetLoginQQWeChatSdkUserData()
  self.data.LoginQQWeChatSdkUserData = {
    appid = "",
    from = "Bind",
    isInGame = 0,
    inner_from = 0
  }
end

function QQWeChatLoginManager:QQWeChatLogin(t_appid, t_code, t_token, t_access_token, callback, srcType)
  local info = {}
  if t_appid and (t_code or t_token or t_access_token) then
    info = {
      appid = t_appid,
      code = t_code,
      token = t_token,
      access_token = t_access_token
    }
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  else
    bind_source = 1
  end
  info.source = bind_source
  self:HideQQWeChatLoginUIs()
  print("=========QQWeChatLoginManager:QQWeChatLogin,info=========", info)
  threadpool:work(function()
    if AccountManager.unionid_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      print("=====11111====info:", info)
      print("=====11111====switch:", switch)
      local ret, msg, code = AccountManager:unionid_login(info, switch)
      print("QQWeChatLoginManager:QQWeChatLogin, ret", ret)
      print("QQWeChatLoginManager:QQWeChatLogin, msg", msg)
      print("QQWeChatLoginManager:QQWeChatLogin, code", code)
      if ret then
        if IsEnableNewBindLogin and IsEnableNewBindLogin() then
          local current = AccountManager:load_from_file("current")
          LoginManager:NotifyCustomEvent(LoginManager.EVENT_CHANNEL_BIND_SERVER_HANDLE, {
            event = LoginChannelBindMgr.EVENT_SVR_SWITCH_START,
            data = {
              account = current,
              qqWechat = srcType,
              enryptPw = true
            }
          })
        else
          local uin = AccountManager:getUin()
          local nickName = AccountManager:getNickName()
          AccountManager:enterGame2New()
          AccountManager:accountDirty()
          if isIOSShouQ() and t_access_token and t_access_token ~= "" then
            getShouQNickName()
            setIsShouQLogin(true)
            gResetFriendFirstShow()
          end
          if self.data.LoginQQWeChatSdkUserData.isInGame == 0 then
            self:FirstLoginProcess(msg, nickName, uin)
          elseif type(msg) == "string" and msg == "first_login" then
            HideMiniLobby()
            self:FirstLoginProcess(msg, nickName, uin)
          end
        end
      else
        if callback then
          if IsEnableNewLogin and IsEnableNewLogin() then
            print("QQWeChatLogin IsEnableNewLogin callback")
            if code == ErrorCode.OPENID_LOGIN_QQ_NOBIND or code == ErrorCode.OPENID_LOGIN_WECHAT_NOBIND then
              callback()
            elseif (code == ErrorCode.OPENID_QQ_CHECK_ERR or code == ErrorCode.OPENID_WECHAT_CHECK_ERR) and srcType and type(srcType) == "number" then
              local destLoginType = ""
              if srcType == 1 then
                destLoginType = "qq"
              elseif srcType == 2 then
                destLoginType = "wechat"
              end
              if destLoginType ~= "" then
                threadpool:delay(2, function()
                  LoginManager:NotifyCustomEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, {loginType = destLoginType})
                end)
              end
            end
          elseif NewAccountSwitchCfg and NewAccountSwitchCfg:IsOpen() then
            NewAccountManager:NotifyEvent(NewAccountManager.DLG_ACCOUNT_MANAGER, {})
          elseif IsEnableNewAccountSystem() then
            OpenAccountManagePanel("MinilobbyAccountManage")
            callback()
          end
        end
        if msg and type(msg) == "string" and msg ~= "" then
          ShowGameTipsWithoutFilter(msg)
        end
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:BindAndLogin(info, callback)
  if not info or not next(info) then
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  info.source = bind_source
  self:HideQQWeChatBindAndLoginUIs()
  threadpool:work(function()
    if AccountManager.unionid_bind_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      local ret, msg = AccountManager:unionid_bind_login(info, switch)
      if ret then
        if callback then
          callback()
        end
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        if isIOSShouQ() and info.access_token and info.access_token ~= "" then
          getShouQNickName()
          setIsShouQLogin(true)
          gResetFriendFirstShow()
        end
        if self.data.LoginQQWeChatSdkUserData.isInGame == 0 then
          self:FirstLoginProcess(msg, nickName, uin)
        elseif type(msg) == "string" and msg == "first_login" then
          HideMiniLobby()
          self:FirstLoginProcess(msg, nickName, uin)
        end
      elseif msg and type(msg) == "string" and msg ~= "" then
        ShowGameTipsWithoutFilter(msg)
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:RegisterAccountAndBindLogin(info, callback)
  if not info or not next(info) then
    return
  end
  self:HideRegisterAccountAndBindLoginUIs()
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  info.source = bind_source
  print("=========QQWeChatLoginManager:RegisterAccountAndBindLogin,info=========", info)
  threadpool:work(function()
    if AccountManager.unionid_reg_bind_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      local ret, msg, s3 = AccountManager:unionid_reg_bind_login(info, switch)
      if ret then
        if callback then
          callback()
        end
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        GetClientInfo():setAccount(uin, nickName)
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        if isIOSShouQ() and info.access_token and info.access_token ~= "" then
          getShouQNickName()
          setIsShouQLogin(true)
          gResetFriendFirstShow()
        end
        HideMiniLobby()
        self:FirstLoginProcess(msg, nickName, uin)
      elseif msg and type(msg) == "string" and msg ~= "" then
        ShowGameTipsWithoutFilter(msg)
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:FirstLoginProcess(msg, nickName, uin)
  if LoginForceRealNameIns then
    LoginForceRealNameIns:CheckRealNameSuccess(true)
  end
  if not AccountManager:getNoviceGuideState("guideagreement") then
    AccountManager:setNoviceGuideState("guideagreement", true)
  end
  if msg == "first_login" or nickName == "" then
    local createtime = GetInst("GuideStatus"):GetAccountCreateTime()
    DebugGuideLog("\229\175\134\231\160\129\230\179\168\229\134\140\229\136\155\232\167\146 msg=", msg, ",nickName=", nickName, ",createtime=", createtime, gDebugTraceback())
    getglobal("LoginScreenFrame"):Hide()
    local CltVersion = LuaInterface and LuaInterface.getCltVersion and LuaInterface:getCltVersion() or 0
    if IsInIosSpecialReview and IsInIosSpecialReview() then
      if CltVersion and 67328 <= CltVersion then
        NewbieGuideManager:InitAbTestFlag(true, function()
          CreateRoleForIosReview()
        end)
      else
        CreateRoleForIosReview()
      end
    elseif not ClassList.MiniUIGuideMgr and NewbieGuideManagerExt then
      if CltVersion and 67328 <= CltVersion then
        NewbieGuideManagerExt:InitAbTestFlag(true, function()
          NewbieGuideManagerExt:InitFirstNoviceFlag()
          NewbieGuideManagerExt:StartCreateRole()
        end)
      else
        NewbieGuideManagerExt:InitAbTestFlag()
        NewbieGuideManagerExt:InitFirstNoviceFlag()
        NewbieGuideManagerExt:StartCreateRole()
      end
    else
      EnterCreateRoleView(function()
        getglobal("LoginScreenFrame"):Hide()
      end)
    end
    if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
      t_autojump_service.play_together.OnRespPlayTogether("frist_login")
    end
  else
    if NewbieGuideManagerExt then
      NewbieGuideManagerExt:InitAbTestFlag()
      NewbieGuideManagerExt:InitPlayerNoviceFlagData()
    end
    if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
      getglobal("LoginScreenFrame"):Hide()
    end
    BuddyManager:getOfflineChat()
    if t_autojump_service == nil or t_autojump_service.play_together.anchorUin == 0 then
      if IsInIosSpecialReview and IsInIosSpecialReview() then
        ShowLobby()
      else
        if NewbieGuideManagerExt and NewbieGuideManagerExt:IsSwitch() and GetGuideStep then
          local guideStep = GetGuideStep()
          if guideStep == nil then
            enterGuideAgain = true
            NewbieGuideManagerExt:StartGoInGame()
          elseif guideStep == 1 then
            enterGuideAgain = true
            NewbieGuideManagerExt:StartGoInGame()
          elseif guideStep and guideStep == 2 then
            local worldInfo = AccountManager:getMyWorldList():getWorldDesc(0)
            if worldInfo then
              AccountManager:requestEnterWorld(worldInfo.worldid, false)
              ShowLoadingFrame()
              GameUIGuideStep = 1
            end
          else
            if guideStep == 3 then
              GameUIGuideStep = 1
            elseif guideStep == 4 then
              GameUIGuideStep = 2
            elseif guideStep == 5 then
              GameUIGuideStep = 3
            elseif guideStep == 6 then
              GameUIGuideStep = 4
            elseif guideStep == 7 then
              CloseMiniLobbyGuide()
            end
            if gIsSingleGame then
              ShowLobby()
            else
              ShowMiniLobby()
            end
          end
        elseif gIsSingleGame then
          ShowLobby()
        else
          ShowMiniLobby(true)
          LoginManager:HideHomePage()
        end
        if OnLoginAccountSvrSuccess and type(OnLoginAccountSvrSuccess) == "function" then
          OnLoginAccountSvrSuccess()
        end
      end
    end
    if 1 < uin and GetClientInfo():GetAppId() == 15 then
      local coinNum = AccountManager:getAccountData():getMiniCoin()
      SdkManager:setSdkRoleInfo(nickName, "createRole", uin, coinNum)
    end
    if t_autojump_service and 0 < t_autojump_service.play_together.anchorUin then
      HideNoTransparentLoadLoop()
      if AccountManager:isLogin() then
        print("kekeke AutoJoinRoom login roomserver")
        if login2JoinRoom then
          login2JoinRoom()
        else
          t_autojump_service.play_together.LoginRoomServer()
        end
      else
        t_autojump_service.play_together.OnRespPlayTogether("login_fail")
      end
    end
  end
  if not GetInst("MainV2Config"):isUseMainV2() and FriendServiceRefreshOnLogin then
    g_DelayedTaskMgr:PushTask(FriendServiceRefreshOnLogin, "FriendServiceRefreshOnLogin", g_DelayedTaskMgr.lowTaskPriority)
  end
  ClearAllDlgAndReturnEvent()
  if NewAccountHelper then
    NewAccountHelper:ClearDlgOrder()
  end
end

function QQWeChatLoginManager:KuaiShouLogin(t_appid, t_code, callback, uin)
  local info = {}
  if t_appid and t_code then
    info = {appid = t_appid, authCode = t_code}
  end
  info = self:OrganizeInfoData(info, self.define.type.kuaishou)
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  else
    bind_source = 1
  end
  info.source = bind_source
  info.Uin = uin
  self:HideQQWeChatLoginUIs()
  print("=========QQWeChatLoginManager:KuaiShouLogin,info=========", info)
  threadpool:work(function()
    if AccountManager.unionid_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      if uin then
        switch = true or switch
      end
      local ret, msg, code = AccountManager:unionid_login_kuaishou(info, switch)
      if ret == true then
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        if self.data.LoginQQWeChatSdkUserData.isInGame == 0 then
          self:FirstLoginProcess(msg, nickName, uin)
        elseif type(msg) == "string" and msg == "first_login" then
          HideMiniLobby()
          self:FirstLoginProcess(msg, nickName, uin)
        end
      else
        if callback then
          callback()
        end
        if msg and type(msg) == "string" and msg ~= "" then
          ShowGameTipsWithoutFilter(msg)
        end
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:BindAndLogin_kuaishou(info, callback)
  info = self:OrganizeInfoData(info, self.define.type.kuaishou)
  if not info or not next(info) then
    return
  end
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  info.source = bind_source
  self:HideQQWeChatBindAndLoginUIs()
  threadpool:work(function()
    if AccountManager.unionid_bind_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      print("=========QQWeChatLoginManager:BindAndLogin_kuaishou,info=========", info)
      local ret, msg = AccountManager:unionid_bind_login_kuaishou(info, switch)
      if ret == true then
        if callback then
          callback()
        end
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        if self.data.LoginQQWeChatSdkUserData.isInGame == 0 then
          self:FirstLoginProcess(msg, nickName, uin)
        elseif type(msg) == "string" and msg == "first_login" then
          HideMiniLobby()
          self:FirstLoginProcess(msg, nickName, uin)
        end
      elseif ret and ret.code == ErrorCode.OPENID_BIND_KUAISHOU_REPEAT then
        ShowGameTipsWithoutFilter(GetS(35391))
      elseif msg and type(msg) == "string" and msg ~= "" then
        ShowGameTipsWithoutFilter(msg)
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:RegisterAccountAndBindLogin_kuaishou(info, callback)
  info = self:OrganizeInfoData(info, self.define.type.kuaishou)
  if not info or not next(info) then
    return
  end
  self:HideRegisterAccountAndBindLoginUIs()
  local bind_source = 0
  if g_open_accountmanagerui_source == 3 then
    bind_source = 3
  elseif g_from_activity_ui_open_account_manager_ui == 1 then
    bind_source = 2
  else
    bind_source = 1
  end
  info.source = bind_source
  print("=========QQWeChatLoginManager:RegisterAccountAndBindLogin_kuaishou,info=========", info)
  threadpool:work(function()
    if AccountManager.unionid_reg_bind_login and AccountManager:requestEnterGame2New() then
      local switch = self.data.LoginQQWeChatSdkUserData.isInGame == 1 or false
      local ret, msg, s3 = AccountManager:unionid_reg_bind_login_kuaishou(info, switch)
      if ret == true then
        if callback then
          callback()
        end
        local uin = AccountManager:getUin()
        local nickName = AccountManager:getNickName()
        GetClientInfo():setAccount(uin, nickName)
        AccountManager:enterGame2New()
        AccountManager:accountDirty()
        HideMiniLobby()
        self:FirstLoginProcess(msg, nickName, uin)
      elseif ret and ret.code == ErrorCode.OPENID_BIND_KUAISHOU_REPEAT then
        ShowGameTipsWithoutFilter(GetS(35391))
      elseif msg and type(msg) == "string" and msg ~= "" then
        ShowGameTipsWithoutFilter(msg)
      end
      ShowLoadLoopFrame(false)
    end
  end)
end

function QQWeChatLoginManager:OrganizeInfoData(info, type)
  if type and self.define.organizeInfoFun[type] then
    return self.define.organizeInfoFun[type](self, info)
  end
  return {}
end

function QQWeChatLoginManager:OrganizeInfoData_kuaishou(info)
  print("QQWeChatLoginManager:OrganizeInfoData_kuaishou", info)
  local tmpinfo = {}
  if info and type(info.authCode) == "string" then
    local authCode = JSON:decode(info.authCode)
    if authCode then
      print("QQWeChatLoginManager:OrganizeInfoData_kuaishou2", authCode)
      info.game_id = authCode.sdkUserId
      info.game_token = authCode.sdkToken
      info.game_name = authCode.sdkUserName
      self.data.kuaishouInfo = info
      tmpinfo = deep_copy_table(info)
      tmpinfo.authCode = nil
      tmpinfo.game_name = nil
    end
  end
  return tmpinfo
end

function QQWeChatLoginManager:GetKuaishouOpenData()
  return self.data.kuaishouInfo
end

function QQWeChatLoginManager:HideQQWeChatLoginUIs()
  if IsUIFrameShown("QQWechatAccessTokenLogin") then
    GetInst("UIManager"):Close("QQWechatAccessTokenLogin")
  end
  if IsUIFrameShown("QQWeChatLoginPC") then
    GetInst("UIManager"):Close("QQWeChatLoginPC")
  end
  if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
      GetInst("UIManager"):Close("AccountManage")
    end
  elseif getglobal("AccountLoginFrame"):IsShown() then
    getglobal("AccountLoginFrame"):Hide()
  end
  ClearAllDlgAndReturnEvent()
  if NewAccountHelper then
    NewAccountHelper:ClearDlgOrder()
  end
end

function QQWeChatLoginManager:HideQQWeChatBindAndLoginUIs()
  if IsUIFrameShown("QQWeChatLoginPC") then
    GetInst("UIManager"):Close("QQWeChatLoginPC")
  end
  if IsUIFrameShown("TextPwdLogin") then
    GetInst("UIManager"):Close("TextPwdLogin")
  end
  if IsUIFrameShown("NumberPwdLogin") then
    GetInst("UIManager"):Close("NumberPwdLogin")
  end
  if IsUIFrameShown("QQWechatLoginEntry") then
    GetInst("UIManager"):Close("QQWechatLoginEntry")
  end
  if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
      GetInst("UIManager"):Close("AccountManage")
    end
  elseif getglobal("AccountLoginFrame"):IsShown() then
    getglobal("AccountLoginFrame"):Hide()
  end
  ClearAllDlgAndReturnEvent()
  if NewAccountHelper then
    NewAccountHelper:ClearDlgOrder()
  end
end

function QQWeChatLoginManager:HideRegisterAccountAndBindLoginUIs()
  if IsUIFrameShown("QQWeChatLoginPC") then
    GetInst("UIManager"):Close("QQWeChatLoginPC")
  end
  if IsUIFrameShown("QQWechatLoginEntry") then
    GetInst("UIManager"):Close("QQWechatLoginEntry")
  end
  if _G.IsEnableNewAccountSystem and IsEnableNewAccountSystem() then
    if _G.IsUIFrameShown and IsUIFrameShown("AccountManage") then
      GetInst("UIManager"):Close("AccountManage")
    end
  elseif getglobal("AccountLoginFrame"):IsShown() then
    getglobal("AccountLoginFrame"):Hide()
  end
  if NewAccountHelper then
    NewAccountHelper:ClearDlgOrder()
  end
end
