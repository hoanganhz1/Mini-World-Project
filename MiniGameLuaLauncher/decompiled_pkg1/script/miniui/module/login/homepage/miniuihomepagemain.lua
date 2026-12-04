local MiniUIHomepageMain = Class("MiniUIHomepageMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIHomepageMain")

function MiniUIHomepageMain:IsAllowClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 1 then
    print("\233\152\178\230\173\162\231\153\187\229\189\149\232\191\158\231\130\185")
    return false
  end
  self.clickTime = current
  return true
end

function MiniUIHomepageMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIHomepageModel:new()
  self.view = ClassList.MiniUIHomepageView:new()
  self.view.rootNode = self.rootNode
  self.view.owner = self
  self.view:onLoad()
  self:registerEventCallbacks()
  self.loginProtectDeley = 10
  self.clickTime = nil
end

function MiniUIHomepageMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init()
  local findAccountSwitch = GetInst("AccountSysConfig"):GetNewFindAccountStatus()
  print("MiniUIHomepageMain findAccountSwitch", findAccountSwitch)
  self.view:updateSelectdIndex(1)
  threadpool:work(function()
    while not self._bClosed do
      local isOpened, configStatus = GetInst("CleanCacheService"):checkIsOpened()
      if configStatus then
        self.view:setCleanupBtnVisible(isOpened)
        break
      end
      threadpool:wait(0)
    end
  end)
end

function MiniUIHomepageMain:onShow()
  threadpool:work(function()
    threadpool:wait(0)
    if GetInst("MiniUIManager"):IsShown("MiniUIHomepageMain") then
      LoginManager:ResetMergeSwitchCache(ns_version)
    end
  end)
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "-", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Language", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "offlinemode", "view")
  if StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
    StatisticsTools:reportFirebaseAnalytic("miniworld_enter_show", nil)
  end
  self:setOperateUI(true)
  CustomerServiceSDK:SetSDKData()
  self.is_display_delete = false
  local jsonstr = GetClientInfo():getSchemeJson()
  local link = JSON:decode(jsonstr)
  GetInst("jumpMgr"):reportReferrer(link)
end

function MiniUIHomepageMain:onHide()
  self:setOperateUI(false)
  self.view:clearAccountItems()
end

function MiniUIHomepageMain:onRemove()
  self._bClosed = true
  self:setOperateUI(false)
end

function MiniUIHomepageMain:unRegister()
end

function MiniUIHomepageMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_clean_cache, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") or IsUIFrameShown("LoadLoopFrame2") then
      return
    end
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "CachepageButton", "click")
    GetInst("CleanCacheService"):PopupCleanCacheDlg({standby2 = 1})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_more_channel, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    self:onCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_AccountLogin, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    pcall(gFunc_LogTimeStamp, "btn_AccountLogin Click Start")
    self:onClickLogin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_VisitorLogin, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    pcall(gFunc_LogTimeStamp, "btn_VisitorLogin Click Start")
    self:onClickVisitorLogin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_drop, UIEventType_Changed, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    self:onCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_1, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    if OpenPage_LicenseAndServiceAgreement then
      OpenPage_LicenseAndServiceAgreement()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_2, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    if OpenPage_PrivacyPolicy then
      OpenPage_PrivacyPolicy()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_3, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    if OpenPage_ChildPrivacyPolicy then
      OpenPage_ChildPrivacyPolicy()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_account, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") or IsUIFrameShown("LoadLoopFrame2") then
      return
    end
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_net_analyze, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    self:onClickNetAnalyze()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_update, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    if LoginScreenFrameUpdateBtn_OnClick then
      LoginScreenFrameUpdateBtn_OnClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_language, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("LoadLoopFrame2") then
      return
    end
    self:onClickSwitchLang()
  end)
  print("btn_customerService is ", self.view.btn_customerService)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_customerService, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") or IsUIFrameShown("LoadLoopFrame2") then
      return
    end
    CustomerServiceSDK:InvokeSDKFunc()
    standReportEvent("10000", "tech_login_page", "contact", "click")
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_standmode, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") or IsUIFrameShown("LoadLoopFrame2") then
      return
    end
    GetInst("GuideConfig"):ChooseConfig()
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "offlinemode", "click")
    TechRecordUtils.RecordResp("10000", ETechRecordType.Single_Mode_Dlg_Show_Click, ETechRecordCode.OK)
    EnterStandAloneMode(50211, true, ETechRecordCode.OK)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.richtext_privacy, UIEventType_ClickLink, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    StatisticsTools:reportFirebaseAnalytic("privc_popup_click", nil)
    standReportEvent("10000", "tech_login_page", "", "click")
    local param = {}
    local view = "main_agreement_v2"
    local classlua = "GoogleAgreementMain"
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/login"
    })
    GetInst("MiniUIManager"):OpenUI(view, "miniui/miniworld/login", classlua, param)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_official_website, UIEventType_Click, function(obj, context)
    if IsUIFrameShown("GameNoticeFrame") then
      return
    end
    self:onClickOfficialWebsite()
  end)
end

function MiniUIHomepageMain:onClickSwitchLang()
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Language", "click")
  getglobal("SwitchLangFrame"):Show()
end

function MiniUIHomepageMain:onClickOfficialWebsite()
  open_http_link("https://www.miniworldgame.com/")
end

function MiniUIHomepageMain:isPrivatePolicyCheck()
  return self.view.btn_read:isSelected()
end

function MiniUIHomepageMain:onClickLogin(obj, context)
  if not self:IsAllowClick() then
    return
  end
  if LoginService:IsLoginStatus() then
    print("onClickLogin return already login")
    return
  end
  ShowNoTransparentLoadLoop()
  if StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
    StatisticsTools:reportFirebaseAnalytic("miniworld_enter_click", nil)
  end
  print("tring to login")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "click")
  if LoginManager and LoginManager.ChannelAgreementState and not LoginManager:ChannelAgreementState() then
    return
  end
  local uin = self.model:getCurrentUin()
  if LoginManager:GetMultiAccountStatus() then
    LoginManager.reportData.clickTime = os.time()
    LoginManager.reportData.loginType = 6
    LoginManager.reportData.accountType = 1
    ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
      standby1 = {login_type = 6}
    })
    local accountInfo = self:GetCurrentAccountFromFile()
    while true do
      if LoginManager:IsSupportMergeSDK() and accountInfo then
        DebugMergePrint("\231\142\176\230\156\137\232\180\166\229\143\183\231\153\187\229\189\149", accountInfo)
        local merge_service = LoginManager:GetMergeService()
        merge_service:MergeLogin(accountInfo)
        break
      end
      local logintype, eventtype = LoginManager:CheckChannelLoginWay()
      LoginManager:NotifyCustomEvent(eventtype, {
        Uin = uin,
        fromType = "homeBtn",
        loginType = logintype
      })
      break
    end
  else
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_THIRD_PLATFORM_LOGIN, {
      loginType = GameEnum.eLoginType.eChannel
    })
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function MiniUIHomepageMain:GetCurrentAccountFromFile()
  local currentUin = self.model:getCurrentUin()
  local current
  local historyName = AccountManager:getHistoryFileName()
  local accountList = AccountManager:load_from_file(historyName)
  local sameAccountArr = {}
  local lastAccount
  if accountList then
    for i, v in ipairs(accountList) do
      if v.Uin == currentUin or getShortUin(v.Uin) == currentUin then
        if current and current.Uin and current.Uin == v.Uin then
          table.insert(sameAccountArr, current)
        end
        current = v
      end
    end
  end
  if current then
    if not current.MergeType then
      local info = {
        accountType = LoginManager.EAccountType.MiniUin,
        account = current.Uin,
        uin = current.Uin
      }
      if sameAccountArr and 1 <= #sameAccountArr then
        for i, account in ipairs(sameAccountArr) do
          if account.question and #account.question == 2 then
            current = account
            break
          end
        end
      end
      DebugMergePrint("\230\151\167\232\180\166\229\143\183\229\173\152\229\130\168\229\142\187\233\135\141 current=", current)
      if current.question and #current.question == 2 then
        info.password = nil
        info.question = {}
        info.question.questionId = current.question[1]
        info.question.answer = current.question[2]
      elseif current.Passwd and "" ~= current.Passwd then
        info.password = current.Passwd
      else
        info = nil
      end
      DebugMergePrint("\232\191\148\229\155\158\231\153\187\229\189\149\228\191\161\230\129\175 info=", info)
      return info
    end
    if current.authinfo and current.UnifiedToken and "" ~= current.UnifiedToken then
      DebugMergePrint("\232\175\165\232\180\166\229\143\183\229\183\178\233\128\154\232\191\135\232\129\154\229\144\136SDK\231\153\187\233\153\134\232\191\135 current.authinfo=", current.authinfo)
      local info = {
        accountType = current.authinfo.accountType,
        account = current.Uin,
        unifiedToken = current.UnifiedToken
      }
      if info.accountType == LoginManager.EAccountType.Third then
        info.thirdAppInfo = {
          appType = current.authinfo.thirdAppInfo.appType
        }
      end
      return info
    end
    if current.authinfo then
      if current.authinfo.token and "" ~= current.authinfo.token then
        DebugMergePrint("\232\175\165\232\180\166\229\143\183\229\183\178\233\128\154\232\191\135\232\129\154\229\144\136SDK v2\231\153\187\233\153\134\232\191\135 current.authinfo=", current.authinfo)
        local info = {
          uin = current.Uin,
          accountType = current.authinfo.accountType,
          account = current.Uin,
          token = current.authinfo.token
        }
        if info.accountType == LoginManager.EAccountType.Third then
          info.thirdAppInfo = {
            appType = current.authinfo.thirdAppInfo.appType,
            appNickName = current.authinfo.thirdAppInfo.appNickName
          }
        end
        info.authinfo = current.authinfo
        if current.UnifiedToken and "" ~= current.UnifiedToken then
          info.unifiedToken = current.UnifiedToken
        end
        return info
      elseif current.UnifiedToken and "" ~= current.UnifiedToken then
        DebugMergePrint("\232\175\165\232\180\166\229\143\183\229\183\178\233\128\154\232\191\135\232\129\154\229\144\136SDK\231\153\187\233\153\134\232\191\135 current.authinfo=", current.authinfo)
        local info = {
          uin = current.Uin,
          accountType = current.authinfo.accountType,
          account = current.Uin,
          unifiedToken = current.UnifiedToken
        }
        if info.accountType == LoginManager.EAccountType.Third then
          info.thirdAppInfo = {
            appType = current.authinfo.thirdAppInfo.appType,
            appNickName = current.authinfo.thirdAppInfo.appNickName
          }
        end
        return info
      end
    end
  end
  return nil
end

function MiniUIHomepageMain:onClickVisitorLogin(obj, context)
  if not self:IsAllowClick() then
    return
  end
  if LoginService:IsLoginStatus() then
    print("onClickVisitorLogin return already login")
    return
  end
  if StatisticsTools and StatisticsTools.reportFirebaseAnalytic then
    StatisticsTools:reportFirebaseAnalytic("miniworld_enter_click", nil)
  end
  if LoginManager and LoginManager.ChannelAgreementState and not LoginManager:ChannelAgreementState() then
    return
  end
  print("tring to login")
  LoginManager.reportData.clickTime = os.time()
  LoginManager.reportData.loginType = 4
  local uin = self.model:getCurrentUin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 4},
    standby2 = getLongUin(uin)
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "Guest", "click")
  while true do
    if LoginManager:IsSupportMergeSDK() then
      local merge_service = LoginManager:GetMergeService()
      merge_service:MergeQuickRegister()
      break
    end
    LoginManager:doLogin()
    break
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function MiniUIHomepageMain:CheckEmailValid(email)
  return string.match(email, "[A-Za-z0-9%_%.%%%+%-]+@[A-Za-z0-9%.%%%+%-]+%.%w%w%w?%w?") == email
end

function MiniUIHomepageMain:CheckMinihaoValid(minihao)
  return tonumber(string.match(minihao, "[0-9]+")) == minihao
end

function MiniUIHomepageMain:showAgreement()
  self.view:updateSelectdIndex(0)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_login"
  })
  GetInst("MiniUIManager"):OpenUI("main_agreement", "miniui/miniworld/login", "MiniUIAgreementMain")
end

function MiniUIHomepageMain:closeAgreement()
  self.view:updateSelectdIndex(1)
  GetInst("MiniUIManager"):CloseUI("MiniUIAgreementMain")
end

function MiniUIHomepageMain:RefreshLoginBtShow(cfgs)
  if cfgs == nil then
    return
  end
  local t_Uin
  for _, value in ipairs(cfgs) do
    t_Uin = value.Uin
    value.Uin = getShortUin(t_Uin)
  end
  self.model:setUinList(cfgs)
  local list = self.model:getUinList() or {}
  if 0 < #list then
    self.model:setCurrentUin(list[1].Uin or 0)
    self.view:displayDefaultAccount(list[1], self)
    if self.cache_delete_uin and self.is_display_delete then
      self.view:updateDisplay({
        delete_account_mode = {
          is_account_delete = self.is_display_delete,
          target_uin = self.cache_delete_uin
        }
      })
    end
  end
end

function MiniUIHomepageMain:SetAccountManageBtShow(bShow)
  self.view:EnableAccountManageBtShow(bShow)
end

function MiniUIHomepageMain:SetLanguageBtShow(bShow)
  self.view:EnableLanguageBtShow(bShow)
end

function MiniUIHomepageMain:SetUpdateBtShow(bShow)
  self.view:EnableUpdateBtShow(bShow)
end

function MiniUIHomepageMain:SetAccountDropShow(bShow)
  if bShow then
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "UID", "view")
  end
  self.view:EnableAccountDropShow(bShow)
end

function MiniUIHomepageMain:SetAgreementShow(bShow)
end

function MiniUIHomepageMain:SetLoginBtShow(bShow)
  self.view:EnableLoginBtShow(bShow)
end

function MiniUIHomepageMain:SetVisitorLoginBtShow(bShow)
  self.view:EnableVisitorLoginBtShow(bShow)
end

function MiniUIHomepageMain:GetCurrentSelectUin()
  return self.model:getCurrentUin()
end

function MiniUIHomepageMain:onCheckButtonChanged(obj, context)
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "UID", "click")
  if LoginService:IsLoginStatus() then
    print("onCheckButtonChanged return already login")
    return
  end
  local selected = obj:isSelected()
  if selected then
    local list = self.model:getUinList() or {}
    
    local function callback(obj, context, uin)
      local currentUin = uin
      local text = obj:getText()
      self.model:setCurrentUin(currentUin)
      self.view.btn_drop:setText(currentUin)
      for i, v in ipairs(list) do
        if v.Uin == currentUin then
          self.view:displayDefaultAccount(v)
          break
        end
      end
    end
    
    self.view:showPopupMenu(obj, context, list, callback)
  end
end

function MiniUIHomepageMain:onClickNetAnalyze()
  SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeLogin", MNSandbox.SandboxContext())
end

function MiniUIHomepageMain:updateNetAnalyzeProgress(progress)
  self.view.btn_net_analyze_title:setText(progress)
end

function MiniUIHomepageMain:onClickFBLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 3}
  })
  standReportEvent("10000", "SIGN_IN_PAGE", "FacebookLogin", "click")
  LoginManager:RunnInThread(function()
    if LoginManager:IsSupportMergeSDK() then
      local accountInfo = {
        accountType = LoginManager.EAccountType.Third,
        thirdAppInfo = {
          appType = LoginManager.EThirdType.FaceBook
        }
      }
      local merge_service = LoginManager:GetMergeService()
      merge_service:MergeLogin(accountInfo)
    end
  end)
end

function MiniUIHomepageMain:onClickGoogleLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 7}
  })
  LoginManager:RunnInThread(function()
    if LoginManager:IsSupportMergeSDK() then
      local accountInfo = {
        accountType = LoginManager.EAccountType.Third,
        thirdAppInfo = {
          appType = LoginManager.EThirdType.Google
        }
      }
      local merge_service = LoginManager:GetMergeService()
      merge_service:MergeLogin(accountInfo)
    end
  end)
end

function MiniUIHomepageMain:onClickAppleLogin()
  ReportMergeRecord("10000", "tech_login_page", "", "login_click", {
    standby1 = {login_type = 9}
  })
  LoginManager:RunnInThread(function()
    if LoginManager:IsSupportMergeSDK() then
      local merge_service = LoginManager:GetMergeService()
      local accountInfo = {
        accountType = LoginManager.EAccountType.Third,
        thirdAppInfo = {
          appType = LoginManager.EThirdType.Apple
        }
      }
      merge_service:MergeLogin(accountInfo)
    end
  end)
end

function MiniUIHomepageMain:onReadyDeleteMode()
  DebugMergePrint("[MiniUIHomepageMain:onReadyDeleteMode]")
  self.is_display_delete = not self.is_display_delete
  self.view:updateDisplay({
    delete_account_mode = {
      is_account_delete = self.is_display_delete
    }
  })
end

function MiniUIHomepageMain:onReadyDeleteAccount(uin)
  DebugMergePrint("[MiniUIHomepageMain:onReadyDeleteAccount]\229\135\134\229\164\135\229\136\160\233\153\164 uin=", uin)
  self.cache_delete_uin = uin
  if AccountManager and AccountManager.get_local_account then
    local account = AccountManager:get_local_account(uin)
    if account and account.mysql and account.mysql.Account and account.mysql.Account.AccountBindTime == 0 then
      ShowGameTipsWithoutFilter(GetS(35574))
      return
    end
  end
  if currentRecord and uin == currentRecord.Uin then
    MessageBox(1, GetS(35563))
    getglobal("MessageBoxFrame"):SetClientString("\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\230\173\164\232\180\166\229\143\183\231\154\132\231\153\187\229\189\149\232\174\176\229\189\149")
  else
    MessageBox(1, GetS(35563))
    getglobal("MessageBoxFrame"):SetClientString("\231\161\174\229\174\154\232\166\129\229\136\160\233\153\164\230\173\164\232\180\166\229\143\183\231\154\132\231\153\187\229\189\149\232\174\176\229\189\149")
  end
end

function MiniUIHomepageMain:onDeleteAccount()
  local uin = self.cache_delete_uin
  if not uin or "" == uin then
    DebugMergePrint("[MiniUIHomepageMain:onDeleteAccount]invalid uin")
    return
  end
  DebugMergePrint("[MiniUIHomepageMain:onDeleteAccount]\229\136\160\233\153\164 uin=", uin)
  if AccountManager and AccountManager.del_uin_history then
    AccountManager:del_uin_history(uin)
    AccountManager:del_uin_history(getShortUin(uin))
    AccountManager:del_uin_history(getLongUin(uin))
  end
  LoginManager:ClearRecordByUin(uin)
  LoginManager:NotifyCustomEvent(LoginManager.EVENT_HOMEPAGE_LOGINBT_REFRESH)
  self.cache_delete_uin = nil
end
