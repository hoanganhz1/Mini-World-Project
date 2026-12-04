local MiniUIHomepageHonorMain = Class("MiniUIHomepageHonorMain", ClassList.MiniUICommonNodeClass)
F12_RELOAD("MiniUIHomepageHonorMain")

function MiniUIHomepageHonorMain:onLoad()
  if not self.rootNode then
    return
  end
  self.rootNode:makeFullScreen()
  self.rootNode:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.model = ClassList.MiniUIHomepageHonorModel:new()
  self.view = ClassList.MiniUIHomepageHonorView:new()
  self.view.rootNode = self.rootNode
  self.view:onLoad()
  self:registerEventCallbacks()
end

function MiniUIHomepageHonorMain:init(param)
  if not self.rootNode then
    return
  end
  self.model:init(param)
  self.view:init()
  self.view:updateSelectdIndex(1)
end

function MiniUIHomepageHonorMain:onShow()
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "-", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "view")
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Language", "view")
  self:setOperateUI(true)
  CustomerServiceSDK:SetSDKData()
end

function MiniUIHomepageHonorMain:onHide()
  self:setOperateUI(false)
end

function MiniUIHomepageHonorMain:onRemove()
  self:setOperateUI(false)
end

function MiniUIHomepageHonorMain:unRegister()
end

function MiniUIHomepageHonorMain:registerEventCallbacks()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_AccountLogin, UIEventType_Click, function(obj, context)
    self:onClickLogin(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_drop, UIEventType_Changed, function(obj, context)
    self:onCheckButtonChanged(obj, context)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_1, UIEventType_Click, function(obj, context)
    if OpenPage_LicenseAndServiceAgreement then
      OpenPage_LicenseAndServiceAgreement()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_2, UIEventType_Click, function(obj, context)
    if OpenPage_PrivacyPolicy then
      OpenPage_PrivacyPolicy()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_agreement_3, UIEventType_Click, function(obj, context)
    if OpenPage_ChildPrivacyPolicy then
      OpenPage_ChildPrivacyPolicy()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_account, UIEventType_Click, function(obj, context)
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_SHOW, {closeCan = true})
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_update, UIEventType_Click, function(obj, context)
    if LoginScreenFrameUpdateBtn_OnClick then
      LoginScreenFrameUpdateBtn_OnClick()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_language, UIEventType_Click, function(obj, context)
    self:onClickSwitchLang()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.btn_customerService, UIEventType_Click, function(obj, context)
    CustomerServiceSDK:InvokeSDKFunc()
  end)
end

function MiniUIHomepageHonorMain:onClickSwitchLang()
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Language", "click")
  getglobal("SwitchLangFrame"):Show()
end

function MiniUIHomepageHonorMain:isPrivatePolicyCheck()
  return self.view.btn_read:isSelected()
end

function MiniUIHomepageHonorMain:onClickLogin(obj, context)
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "Enter", "click")
  local uin = self.model:getCurrentUin()
  if self.model:isHonorChanelUin(uin) then
    LoginManager:doHonorChannelLogin()
  else
    LoginManager.reportData.clickTime = os.time()
    LoginManager.reportData.loginType = 6
    LoginManager.reportData.accountType = 1
    standReportEvent("10000", "tech_login_page", "", "login_click", {
      standby1 = {login_type = 6}
    })
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_ACCOUNT_PASSWORD_LOGIN, {Uin = uin, fromType = "homeBtn"})
  end
end

function MiniUIHomepageHonorMain:showAgreement()
  self.view:updateSelectdIndex(0)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_login"
  })
  GetInst("MiniUIManager"):OpenUI("main_agreement", "miniui/miniworld/login", "MiniUIAgreementMain")
end

function MiniUIHomepageHonorMain:closeAgreement()
  self.view:updateSelectdIndex(1)
  GetInst("MiniUIManager"):CloseUI("MiniUIAgreementMain")
end

function MiniUIHomepageHonorMain:RefreshLoginBtShow(cfgs)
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
    local currentUin = list[1].Uin or 0
    local nickName = list[1].NickName or ""
    self.model:setCurrentUin(currentUin)
    self.view.btn_drop:setText(currentUin)
    local text = currentUin
    if nickName ~= nil and nickName ~= "" then
      text = text .. "(" .. nickName .. ")"
    end
  end
end

function MiniUIHomepageHonorMain:SetAccountManageBtShow(bShow)
  self.view:EnableAccountManageBtShow(bShow)
end

function MiniUIHomepageHonorMain:SetLanguageBtShow(bShow)
  self.view:EnableLanguageBtShow(bShow)
end

function MiniUIHomepageHonorMain:SetUpdateBtShow(bShow)
  self.view:EnableUpdateBtShow(bShow)
end

function MiniUIHomepageHonorMain:SetAccountDropShow(bShow)
  if bShow then
    standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "UID", "view")
  end
  self.view:EnableAccountDropShow(bShow)
end

function MiniUIHomepageHonorMain:SetAgreementShow(bShow)
end

function MiniUIHomepageHonorMain:SetLoginBtShow(bShow)
  self.view:EnableLoginBtShow(bShow)
end

function MiniUIHomepageHonorMain:SetVisitorLoginBtShow(bShow)
end

function MiniUIHomepageHonorMain:GetCurrentSelectUin()
  return self.model:getCurrentUin()
end

function MiniUIHomepageHonorMain:onCheckButtonChanged(obj, context)
  standReportEvent("10000", "MINI_LANDINGPAGE_START_1", "UID", "click")
  local selected = obj:isSelected()
  if selected then
    local list = self.model:getUinList() or {}
    
    local function callback(obj, context, uin)
      local currentUin = uin
      local text = obj:getText()
      self.model:setCurrentUin(currentUin)
      self.view.btn_drop:setText(currentUin)
    end
    
    self.view:showPopupMenu(obj, context, list, callback)
  end
end
