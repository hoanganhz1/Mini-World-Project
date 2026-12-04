local MiniUIAccountBindCtrl = Class("MiniUIAccountBindCtrl", ClassList.UIBaseCtrl)

function MiniUIAccountBindCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountBindCtrl:Init(param)
  self.super.Init(self, param)
  self.bOpenLoginVertify = false
  self.define.UIName = {
    "Mobile",
    "Email",
    "QQ",
    "WeChat",
    "FaceBook",
    "Device",
    "Apple",
    "Google"
  }
  self.bSwitch = false
end

function MiniUIAccountBindCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_back, UIEventType_Click, self.OnBtnBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_bind_tips, UIEventType_Click, self.OnBtnBindTipsClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_verify_switch, UIEventType_Click, self.OnBtnVerifySwitchClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_email_link, UIEventType_Click, self.OnBtnBindEmailClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_email_unlink, UIEventType_Click, self.OnBtnUnBindEmailClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_fb_link, UIEventType_Click, self.OnBtnBindFacebookClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_fb_unlink, UIEventType_Click, self.OnBtnUnBindFacebookClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_device_link, UIEventType_Click, self.OnBtnBindDeviceClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_device_unlink, UIEventType_Click, self.OnBtnUnBindDeviceClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_apple_link, UIEventType_Click, self.OnBtnBindAppleClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_apple_unlink, UIEventType_Click, self.OnBtnUnBindAppleClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_google_link, UIEventType_Click, self.OnBtnBindGoogleClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_google_unlink, UIEventType_Click, self.OnBtnUnBindGoogleClick, self)
end

function MiniUIAccountBindCtrl:RunInThread(func)
  if not func or type(func) ~= "function" then
    return
  end
  if threadpool.running then
    func()
  else
    threadpool:work(function()
      func()
    end)
  end
end

function MiniUIAccountBindCtrl:OnShow()
end

function MiniUIAccountBindCtrl:Refresh()
  self:RunInThread(function()
    self:ShowBindDeviceInfo()
  end)
  local netState = GetClientInfo():getNetworkState()
  if netState == 0 then
    return
  end
  local bindState = self:GetBindState()
  self.view:UpdateUI(bindState)
end

function MiniUIAccountBindCtrl:GetBindState()
  local bindState = {}
  local UIName = self.define.UIName
  if GetChannelConfig():getVersionParamInt("EmailBinding", 1) == 1 then
    bindState[UIName[2]] = AccountManager.hasBindedEmail and AccountManager:hasBindedEmail() == 1
  end
  if IsOverseasVer() or isAbroadEvn() then
    if GetInst("AccountSysConfig"):GetCfgByKey("faceBookBtnCfg") and GetClientInfo():isMobile() then
      bindState[UIName[5]] = AccountManager.hasBindedFacebook and AccountManager:hasBindedFacebook() == 1
    end
    if GetInst("AccountSysConfig"):GetCfgByKey("appleBtnCfg") and GetClientInfo():isApple() then
      bindState[UIName[7]] = AccountManager.hasBindedApple and AccountManager:hasBindedApple() == 1
    end
    if GetInst("AccountSysConfig"):GetCfgByKey("googleBtnCfg") and GetClientInfo():isMobile() then
      bindState[UIName[8]] = AccountManager.hasBindedGoogle and AccountManager:hasBindedGoogle() == 1
    end
  else
    if GetChannelConfig():getVersionParamInt("MobileBinding", 1) == 1 then
      bindState[UIName[1]] = AccountManager.hasBindedPhone and AccountManager:hasBindedPhone() == 1
    end
    local hasBindedQQ, hasBindedWeChat = GetQQAndWeChatBindState()
    if GetInst("AccountSysConfig"):GetCfgByKey("qqBindBtnCfg") then
      bindState[UIName[3]] = hasBindedQQ
    end
    if GetInst("AccountSysConfig"):GetCfgByKey("wxBindBtnCfg") then
      bindState[UIName[4]] = hasBindedWeChat
    end
  end
  local apiId = GetClientInfo():GetAppId()
  if apiId == 5 then
    bindState[UIName[2]] = true
  end
  return bindState
end

function MiniUIAccountBindCtrl:OnRemove()
  _G.gIsShowBindTips = true
end

function MiniUIAccountBindCtrl:GetThirdAccountBindNum()
  local num = 0
  local UIName = self.define.UIName
  local bindstate = self:GetBindState()
  for i = 1, #UIName do
    if bindstate[UIName[i]] ~= nil then
      local state = bindstate[UIName[i]]
      if state == true then
        num = num + 1
      end
    end
  end
  return num
end

function MiniUIAccountBindCtrl:OnBtnBindEmailClick()
  local function callback(result)
    print("MiniUIAccountBindCtrl:OnBtnBindEmailClick result = ", result)
    
    self:Refresh()
  end
  
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "bind"})
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.BindInfo)
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountBindAutoGen")
end

function MiniUIAccountBindCtrl:OnBtnUnBindEmailClick()
  self:UnBindEmail()
end

function MiniUIAccountBindCtrl:UnBindEmail()
  local function callback(result)
    print("MiniUIAccountBindCtrl:OnBtnBindEmailClick result = ", result)
    
    self:Refresh()
  end
  
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "unbind"})
  LoginPopUIMgr:PushReturnEvent(LoginPopUIMgr.ReturnEventName.BindInfo)
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountBindAutoGen")
end

function MiniUIAccountBindCtrl:OnBtnBindFacebookClick()
  if NewLoginSystem_IsProtectMode() then
    ShowLoginTips(GetS(20211), 3)
    return
  end
  ConstructorFacebookAccountInfo(1)
  SdkManager:sdkAccountBinding(1)
  EmailBindingAwardClass.enterBindFaceBookFlag = false
end

function MiniUIAccountBindCtrl:OnBtnUnBindFacebookClick()
end

function MiniUIAccountBindCtrl:OnBtnBindDeviceClick()
end

function MiniUIAccountBindCtrl:OnBtnUnBindDeviceClick()
  local hasPassword = AccountManager:isBindAccount()
  if not hasPassword then
    ShowLoginTips(GetS(55474))
    return
  end
  ShowCustomLoginTips(GetS(55475), nil, nil, nil, function()
    local bBindCurrentDevice
    local showText = self.view.widgets.text_device:getText()
    if showText == GetS(55473) then
      bBindCurrentDevice = true
    elseif showText == GetS(55569) then
      bBindCurrentDevice = false
    end
    self:UnBindDeviceID(bBindCurrentDevice)
  end, nil, false, false)
end

function MiniUIAccountBindCtrl:UnBindDeviceID(bBindCurrentDevice)
  local function callback(bSelf, passwd)
    if (not passwd or passwd == "") and not bSelf then
      return
    end
    threadpool:work(function()
      ShowNoTransparentLoadLoop()
      local result, errorcode = AccountManager:unbind_deviceID_v2(passwd)
      HideNoTransparentLoadLoop()
      if result then
        self:ShowBindDeviceInfo()
        ShowLoginTips(GetS(55476))
        GetInst("MiniUIManager"):CloseUI("MiniUIAccountVerifyAutoGen")
      elseif errorcode then
        if errorcode == ErrorCode.ACCOUNT_PASSWD_NOT_OK then
          ShowLoginTips(GetS(1049))
        else
          ShowLoginTips(GetS(t_ErrorCodeToString[errorcode], errorcode))
        end
      end
    end)
  end
  
  if not bBindCurrentDevice then
    GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "password", callFunc = callback})
  else
    callback(true)
  end
end

function MiniUIAccountBindCtrl:OnBtnBindAppleClick()
  CallMobileMethod("thirdAccountBind", {bindType = "apple"})
end

function MiniUIAccountBindCtrl:OnBtnUnBindAppleClick()
  local num = self:GetThirdAccountBindNum()
  if num == 1 then
    if AccountManager:isBindAccount() then
      local str = GetS(50415, getShortUin(AccountManager:getUin() .. ""))
      
      local function callback()
        self:unbindApple()
      end
      
      ShowCustomLoginTips(str, nil, GetS(50416), GetS(50624), callback, nil, false, true)
    else
      ShowLoginTips(GetS(50414))
    end
  else
    self:unbindApple()
  end
end

function MiniUIAccountBindCtrl:unbindApple()
  threadpool:work(function()
    ShowNoTransparentLoadLoop()
    local result = AccountManager:unbindApple(false)
    HideNoTransparentLoadLoop()
    if result == ErrorCode.OK then
      if AccountManager.data_update then
        AccountManager:data_update()
      end
      ShowLoginTips(GetS(50406))
      local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
      if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
        miniUIAccountBind:Refresh()
      end
    else
      ShowLoginTips(GetS(t_ErrorCodeToString[result]))
    end
  end)
end

function MiniUIAccountBindCtrl:OnBtnBindGoogleClick()
  CallMobileMethod("thirdAccountBind", {bindType = "google"})
end

function MiniUIAccountBindCtrl:OnBtnUnBindGoogleClick()
  local num = self:GetThirdAccountBindNum()
  if num == 1 then
    if AccountManager:isBindAccount() then
      local str = GetS(50415, getShortUin(AccountManager:getUin() .. ""))
      
      local function callback()
        self:unbindGoogle()
      end
      
      ShowCustomLoginTips(str, nil, GetS(50416), GetS(50624), callback, nil, false, true)
    else
      ShowLoginTips(GetS(50414))
    end
  else
    self:unbindGoogle()
  end
end

function MiniUIAccountBindCtrl:unbindGoogle()
  threadpool:work(function()
    ShowNoTransparentLoadLoop()
    local result = AccountManager:unbindGoogle(false)
    HideNoTransparentLoadLoop()
    if result == ErrorCode.OK then
      if AccountManager.data_update then
        AccountManager:data_update()
      end
      ShowLoginTips(GetS(50405))
      local miniUIAccountBind = GetInst("MiniUIManager"):GetCtrl("MiniUIAccountBind")
      if GetInst("MiniUIManager"):IsShown("MiniUIAccountBind") then
        miniUIAccountBind:Refresh()
      end
    else
      ShowLoginTips(GetS(t_ErrorCodeToString[result]))
    end
  end)
end

function MiniUIAccountBindCtrl:OnBtnVerifySwitchClick()
  local time = os.time()
  if time - AccountSafetyUIManage.SwitchLastClickTime > AccountSafetyUIManage.SwitchClickInterval then
    AccountSafetyUIManage.SwitchLastClickTime = time
  else
    ShowLoginTips(GetS(31028))
    return
  end
  if not AccountManager:isBindAccount() then
    ShowLoginTips(GetS(100202))
    return
  end
  if AccountManager:hasBindedPhone() == 0 and AccountManager:hasBindedEmail() == 0 and AccountManager:hasBindedFacebook() == 0 then
    ShowLoginTips(GetS(100203))
    return
  end
  
  local function callback(state)
    if state == nil then
      return
    end
    print("OnBtnVerifySwitchClick callback state = ", state)
    self.view:ShowBtnStatus(state)
  end
  
  GetInst("MiniUIManager"):OpenUI("main_mailbox_verification", "miniui/miniworld/AccountMgr_new", "MiniUIAccountVerifyAutoGen", {ShowType = "verify", callFunc = callback})
end

function MiniUIAccountBindCtrl:OnBtnBackClick()
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountBindAutoGen")
  LoginPopUIMgr:PopEventHandle()
end

function MiniUIAccountBindCtrl:OnBtnBindTipsClick()
  local bShow = self.view.widgets.frame_tips:isVisible()
  self.view.widgets.frame_tips:setVisible(not bShow)
end

function MiniUIAccountBindCtrl:OnBtnCloseClick()
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountBindAutoGen")
  LoginPopUIMgr:ClearReturnEvent()
end

function MiniUIAccountBindCtrl:ShowBindDeviceInfo()
  ShowNoTransparentLoadLoop()
  local bindDeviceId = AccountManager:get_uin_bind_deviceID_v2()
  HideNoTransparentLoadLoop()
  local curDevice = GetClientInfo():getDeviceID()
  if bindDeviceId and bindDeviceId ~= "" then
    if bindDeviceId == curDevice then
      self.view.widgets.text_device:setText(GetS(55473))
    else
      self.view.widgets.text_device:setText(GetS(55569))
    end
    self.view:ShowOrHideUI("Device", true)
    self.view:BindOrUnBindUI("Device", true)
  else
    self.view:ShowOrHideUI("Device", false)
  end
end
