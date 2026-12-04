local MiniUIAccountManageCtrl = Class("MiniUIAccountManageCtrl", ClassList.UIBaseCtrl)
local INPUT_TYPE = {
  UNAME = 1,
  PASWD = 2,
  CONFIRMPASWD = 3
}
local PASSWD_TYPE = {
  NONE = 0,
  VERIFY = 1,
  SET = 2
}
local setUnameResultInfo

function MiniUIAccountManageCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function MiniUIAccountManageCtrl:Init(param)
  self.super.Init(self, param)
  self.define.ShowType = {
    LoginAccountManage = "LoginAccountManage",
    MinilobbyAccountManage = "MinilobbyAccountManage",
    EmailBindingAward = "EmailBindingAward"
  }
  self.passwdType = PASSWD_TYPE.NONE
end

function MiniUIAccountManageCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_close, UIEventType_Click, self.OnBtnCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_bindMail, UIEventType_Click, self.OnBtnBindMailClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_modifyPasswd, UIEventType_Click, self.OnBtnModifyPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_setPasswd, UIEventType_Click, self.OnBtnSetPasswdClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_setUname, UIEventType_Click, self.OnBtnSetUnameClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_safe, UIEventType_Click, self.OnBtnSafeClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_retrieve, UIEventType_Click, self.OnBtnRetrieveClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_switch, UIEventType_Click, self.OnBtnSwitchClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_tips_back, UIEventType_Click, self.OnBtnTipsBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_tips_close, UIEventType_Click, self.OnBtnTipsBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_tips_agree, UIEventType_Click, self.OnBtnTipsAgreeClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_uname_back, UIEventType_Click, self.OnBtnUnameBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_uname_close, UIEventType_Click, self.OnBtnUnameBackClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_uname_submit, UIEventType_Click, self.OnBtnUnameSubmitClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_result_bind, UIEventType_Click, self.OnBtnResultBindClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_result_save, UIEventType_Click, self.OnBtnResultSaveClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_result_back, UIEventType_Click, self.OnBtnResultCloseClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.btn_result_close, UIEventType_Click, self.OnBtnResultCloseClick, self)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_name_uname, UIEventType_LostFocus, function(obj, context)
    threadpool:work(function()
      local text = obj:getText()
      if text and text ~= "" then
        local filterTxt = ChangeLegalUserName(text)
        obj:setText(filterTxt)
        local result, tips
        result, tips = CheckUserNameInput(filterTxt)
        if not result then
          self:ShowInputTips(INPUT_TYPE.UNAME, true, tips)
          return
        else
          self:ShowInputTips(INPUT_TYPE.UNAME, false, "")
        end
        result, tips = self:CheckUserNameOnly(filterTxt)
        if not result then
          self:ShowInputTips(INPUT_TYPE.UNAME, true, tips)
          self.model:SetUserName("")
          return
        else
          self:ShowInputTips(INPUT_TYPE.UNAME, false, "")
          self.model:SetUserName(filterTxt)
        end
      end
    end)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_name_uname, UIEventType_GainFocus, function(obj, context)
    self:ShowInputTips(INPUT_TYPE.UNAME, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname_passwd, UIEventType_LostFocus, function(obj, context)
    if obj then
      local text = obj:getText()
      if self.passwdType == PASSWD_TYPE.VERIFY then
        if text == "" then
          self:ShowInputTips(INPUT_TYPE.PASWD, true, GetS(55485))
          return
        end
      elseif self.passwdType == PASSWD_TYPE.SET and text ~= "" then
        local result, tips = self:CheckPasswordInput(text)
        if result then
          self:ShowInputTips(INPUT_TYPE.PASWD, true, tips)
        else
          self:ShowInputTips(INPUT_TYPE.PASWD, false, "")
        end
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname_passwd, UIEventType_GainFocus, function(obj, context)
    self:ShowInputTips(INPUT_TYPE.PASWD, false)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname_passwd2, UIEventType_LostFocus, function(obj, context)
    if obj:isVisible() and obj:getText() ~= "" then
      if obj:getText() ~= self.view.widgets.input_uname_passwd:getText() then
        self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, true, GetS(1000105))
      else
        self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, false, "")
      end
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.input_uname_passwd2, UIEventType_GainFocus, function(obj, context)
    if obj:isVisible() then
      self:ShowInputTips(INPUT_TYPE.CONFIRMPASWD, false)
    end
  end)
end

function MiniUIAccountManageCtrl:CheckPasswordInput(text)
  if #text < 8 or 16 < #text then
    return true, GetS(1000090)
  end
  return CheckPasswordStandardV2(text)
end

function MiniUIAccountManageCtrl:OnBtnResultCloseClick()
  self:DealCloseFrame(0)
end

function MiniUIAccountManageCtrl:OnBtnResultBindClick()
  local function callback(type)
    print("OnBtnResultBindClick = result = ", type)
    
    self:DealCloseFrame(0)
    self:UpdateUI()
    self:SetMiniUname()
  end
  
  OpenNewAlertPhoneBindPanel("Email", "Bind", 2, nil, callback)
end

function MiniUIAccountManageCtrl:OnBtnResultSaveClick()
  standReportEvent("10000", "REGISTER_PAGE", "Save", "click")
  if self.setUnameResultInfo then
    self:SaveUserName2File(self.setUnameResultInfo.uin, self.setUnameResultInfo.uname, self.setUnameResultInfo.passwd)
    if GetClientInfo():isAndroid() or GetClientInfo():isApple() then
      threadpool:delay(3, function()
        self:DealCloseFrame(0)
      end)
    else
      self:DealCloseFrame(0)
    end
  end
end

function MiniUIAccountManageCtrl:SaveUserName2File(uin, uname, passwd)
  local uin = uin or GetMyUin()
  local nickName = bindNickName or AccountManager:getNickName() or ""
  local password = passwd or self.model:getPassWord()
  local username = uname
  local digital_pw = GetS(3073)
  local str_uname = GetS(55479)
  if nickName ~= "" then
    nickName = nickName .. " "
  end
  if GetClientInfo():isPC() then
    local prefix = GetClientInfo():GetPCDesktopDir()
    if prefix then
      local fileName = "MiniPassword"
      local title = nickName .. GetS(9167)
      local path = prefix .. "/" .. fileName .. ".txt"
      local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. " " .. username .. "\n"
      print("MiniUIActivateAccountMain:title = ", title)
      print("MiniUIActivateAccountMain:content = ", content)
      print("MiniUIActivateAccountMain:path = ", path)
      Log("path = " .. path .. ", content = " .. content)
      local ff = io.open(path, "w+")
      if ff then
        Log("OK")
        ff:write(content)
        ff:close()
        MessageBox(4, GetS(9165))
      end
    end
    local save_profile_dir = GetClientInfo():getDataDir() .. "data/account"
    if save_profile_dir then
      local fileName = "micro_account"
      local content = uin .. "\n"
      local path = save_profile_dir .. "/" .. fileName .. ".txt"
      Log("path = " .. path .. ", content = " .. content)
      local mf = io.open(path, "a")
      if mf then
        Log("----OK----")
        mf:write(content)
        mf:close()
      end
    end
  elseif not MINIW__CheckHasPermission(DevicePermission_WriteExternalStorage) then
    local title = nickName .. GetS(9167)
    local content = title .. "\n" .. GetS(4484) .. ": " .. uin .. "\n" .. digital_pw .. ": " .. password .. "\n" .. str_uname .. ": " .. username .. "\n"
    GetClientInfo():clickCopy(content)
    ShowGameTips(GetS(50626))
  else
    SetSnapshottypeValue(100)
    SnapshotForShare:requestSaveSnapshot()
  end
end

function MiniUIAccountManageCtrl:ShowInputTips(inputType, bShow, tips)
  if tips and type(tips) == "number" then
    tips = GetS(tips)
  end
  if inputType == INPUT_TYPE.UNAME then
    self.view.widgets.txt_uname_nameTips:setText(tips or "")
    self.view.widgets.txt_uname_nameTips:setVisible(bShow or false)
    self.view.widgets.img_uname_nameBkg:setVisible(bShow or false)
  elseif inputType == INPUT_TYPE.PASWD then
    self.view.widgets.img_uname_paswdBkg:setVisible(bShow or false)
    self.view.widgets.txt_uname_paswdTips:setVisible(bShow or false)
    self.view.widgets.txt_uname_paswdTips:setText(tips or "")
  elseif inputType == INPUT_TYPE.CONFIRMPASWD then
    self.view.widgets.img_uname_confirmPaswdBkg:setVisible(bShow or false)
    self.view.widgets.txt_uname_confirmPaswdTips:setVisible(bShow or false)
    self.view.widgets.txt_uname_confirmPaswdTips:setText(tips or "")
  end
end

function MiniUIAccountManageCtrl:CheckUserNameOnly(uname)
  local result = LoginService:CheckUserNameLegal(uname)
  if result == false then
    return false, GetS(1000111)
  end
  return true
end

function MiniUIAccountManageCtrl:OnBtnUnameBackClick()
  self:DealCloseFrame(0)
end

function MiniUIAccountManageCtrl:OnBtnUnameSubmitClick()
  local userName = self.view.widgets.input_name_uname:getText()
  local password = self.view.widgets.input_uname_passwd:getText()
  local confirmPassword = self.view.widgets.input_uname_passwd2:getText()
  local hasPasswd = AccountManager:isBindAccount()
  if hasPasswd then
    if not self:CheckSubmitStatus(userName, password) then
      return
    end
  elseif not self:CheckSubmitStatus(userName, password, confirmPassword) then
    return
  end
  local saveUname = self.model:GetUserName()
  if saveUname == "" then
    return
  end
  print("OnBtnUnameSubmitClick userName,password = ", userName, password)
  threadpool:work(function()
    local code = AccountManager:bindUname(userName, password)
    if code == ErrorCode.OK then
      local uin = AccountManager:getUin()
      AccountManager:save_to_file("currentv2", {
        Uin = uin,
        Passwd = password,
        Uname = userName
      })
      local reqParam = {}
      reqParam.attach = g_uNameLoginCommonParam()
      reqParam.mode = "uin"
      reqParam.data = {uin = uin, passwd = password}
      local result, code = LoginService:loginV2(reqParam, nil, true)
      print("setPassword LoginV2 = ", result, code)
      if result and code == ErrorCode.OK then
        self:UpdateUI()
        AccountManager:setUserName(userName)
        self.view:SetControllerIndex(3)
        self:UpdateUserInfoLayer({
          uin = AccountManager:getUin(),
          uname = userName,
          passwd = password
        })
      end
    elseif ShowGameTipsWithoutFilter then
      ShowGameTipsWithoutFilter(GetS(50242), 3)
    else
      ShowGameTips(GetS(50242), 3)
    end
  end)
end

function MiniUIAccountManageCtrl:UpdateUserInfoLayer(info)
  self.setUnameResultInfo = info
  self.view.widgets.txt_result_uid:setText(getShortUin(info.uin or 0))
  self.view.widgets.txt_result_uname:setText(info.uname)
  self.view.widgets.txt_result_passwd:setText(info.passwd)
  local isBindMail = AccountManager:hasBindedEmail() == 1
  if isBindMail then
    self.view.widgets.btn_result_bind:setVisible(false)
    self.view.widgets.txt_result_bindTips:setVisible(false)
  end
end

function MiniUIAccountManageCtrl:CheckSubmitStatus(uname, passwd, confirmPasswd)
  local result = true
  if uname and uname == "" then
    self.view.widgets.img_uname_nameBkg:setVisible(true)
    result = false
  end
  if passwd and passwd == "" then
    self.view.widgets.img_uname_paswdBkg:setVisible(true)
    result = false
  end
  if self.passwdType == PASSWD_TYPE.SET and confirmPasswd and confirmPasswd == "" then
    self.view.widgets.img_uname_confirmPaswdBkg:setVisible(true)
    result = false
  end
  if uname and not NewLoginSystem_CheckUserNameValid(uname) then
    result = false
  end
  if self.passwdType == PASSWD_TYPE.SET then
    if passwd then
      local code, tips = CheckPasswordStandard(passwd)
      if code ~= 0 then
        result = false
      end
    end
    if passwd ~= confirmPasswd then
      result = false
    end
  end
  return result
end

function MiniUIAccountManageCtrl:ResetInputView()
  self.view.widgets.img_uname_nameBkg:setVisible(false)
  self.view.widgets.img_uname_paswdBkg:setVisible(false)
  self.view.widgets.img_uname_confirmPaswdBkg:setVisible(false)
  self.view.widgets.input_name_uname:setText("")
  self.view.widgets.input_uname_passwd:setText("")
  self.view.widgets.input_uname_passwd2:setText("")
  self.view.widgets.txt_uname_nameTips:setText("")
  self.view.widgets.txt_uname_paswdTips:setText("")
  self.view.widgets.txt_uname_confirmPaswdTips:setText("")
end

function MiniUIAccountManageCtrl:OnBtnBindMailClick()
  OpenNewAlertPhoneBindPanel("Email", "Bind", 2)
  self:OnBtnCloseClick()
end

function MiniUIAccountManageCtrl:OnBtnSetPasswdClick()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  
  local function closecb(bRefresh)
    if bRefresh then
      self:UpdateUI()
    end
  end
  
  OpenActivateAccountPanel("Activate", nil, nil, closecb)
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
end

function MiniUIAccountManageCtrl:OnBtnSetUnameClick()
  self.view:SetControllerIndex(1)
end

function MiniUIAccountManageCtrl:OnBtnTipsBackClick()
  self:DealCloseFrame(0)
end

function MiniUIAccountManageCtrl:DealCloseFrame(controllerIdx)
  local showType = self.model:GetShowType()
  if showType == self.define.ShowType.EmailBindingAward then
    GetInst("MiniUIManager"):CloseUI("MiniUIAccountManageAutoGen")
    ClearReturnEvent()
    getglobal("EmailBindingAward"):Show()
    GetInst("UIManager"):GetCtrl("EmailBindingAward"):ShowCreateUserName()
  else
    self.view:SetControllerIndex(controllerIdx or 0)
    if controllerIdx == 0 then
      self:UpdateUI()
    end
  end
end

function MiniUIAccountManageCtrl:OnBtnTipsAgreeClick()
  self.view:SetControllerIndex(2)
  self:ResetInputView()
  local hasPasswd = AccountManager:isBindAccount()
  print("OnBtnTipsAgreeClick-hasPasswd = ", hasPasswd)
  if not hasPasswd then
    self.passwdType = PASSWD_TYPE.SET
    self.view.widgets.txt_uname_passwd:setText(GetS(1000087))
    self.view.widgets.txt_uname_passwd2:setVisible(true)
    self.view.widgets.input_uname_passwd2:setVisible(true)
    self.view.widgets.img_uname_passwd2:setVisible(true)
  else
    self.passwdType = PASSWD_TYPE.VERIFY
    self.view.widgets.txt_uname_passwd:setText(GetS(55484))
    self.view.widgets.txt_uname_passwd2:setVisible(false)
    self.view.widgets.input_uname_passwd2:setVisible(false)
    self.view.widgets.img_uname_passwd2:setVisible(false)
  end
end

function MiniUIAccountManageCtrl:OnShow()
  self.view.widgets.btn_result_back:setVisible(false)
  local showType = self.model:GetShowType()
  self:ShowUI(showType)
  self.view:OnShow()
  self.view.widgets.txt_tips:setText(GetS(32112))
  self.view.widgets.txt_title:setText(GetS(35557))
  self:SetMiniAccount()
end

function MiniUIAccountManageCtrl:ShowUI(showType)
  self.view:ShowController(showType)
  self.view:ShowAccountManageUIPlane(showType, AccountManager:isBindAccount())
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "-", "view")
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "view")
end

function MiniUIAccountManageCtrl:UpdateUI()
  local showType = self.model:GetShowType()
  print("MiniUIAccountManageCtrl UpdateUI showType ,isBindAccount = ", showType, AccountManager:isBindAccount())
  self.view:ShowAccountManageUIPlane(showType, AccountManager:isBindAccount())
  self:SetMiniUname()
end

function MiniUIAccountManageCtrl:Refresh()
  local showType = self.model:GetShowType()
  self:ShowUI(showType)
  self:SetMiniAccount()
  self:SetMiniUname()
  g_open_accountmanagerui_source = 0
  if IsUIFrameShown("LoginScreenFrame") then
    g_open_accountmanagerui_source = 3
  else
    g_open_accountmanagerui_source = 1
  end
  print("=======MiniUIAccountManageCtrl:Refresh g_open_accountmanagerui_source======", g_open_accountmanagerui_source)
end

function MiniUIAccountManageCtrl:SetMiniUname()
  local uname = AccountManager:getUserName()
  if uname and uname ~= "" then
    self.view.widgets.txt_uname:setText(uname)
    self.view.widgets.txt_unameTitle:setText(GetS(55479))
    self.view.widgets.txt_uname:setVisible(true)
    self.view.widgets.txt_unameTitle:setVisible(true)
    self.view.widgets.txt_uname:getGroup():setVisible(true)
  else
    self.view.widgets.txt_uname:getGroup():setVisible(false)
  end
end

function MiniUIAccountManageCtrl:SetMiniAccount()
  local Uin = AccountManager:getDisplayUin() or 0
  local current = AccountManager:load_from_file("current")
  currentUin = current and current.Uin or 0
  if IsUIFrameShown("LoginScreenFrame") then
    if current then
      Uin = current.Uin or Uin
    end
  else
    Uin = Uin or current and current.Uin
  end
  if Uin == 0 then
    self.view.widgets.txt_uin:setVisible(false)
  else
    Uin = getShortUin(Uin)
    self.view.widgets.txt_uin:setText(Uin)
    self.view.widgets.txt_uinTips:setText(GetS(32127) .. "\239\188\154")
    self.view.widgets.txt_uin:setVisible(true)
  end
end

function MiniUIAccountManageCtrl:OnBtnSwitchClick()
  if LoginManager:IsSupportMergeSDK() then
    G_MergeLogout({
      isOldUI = true,
      uiName = self.define.uiName
    })
  else
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "click")
    if IsEnableNewLogin and IsEnableNewLogin() then
      if not GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
        ShowGameTips(GetS(778), 3)
        return
      end
    elseif GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
      ShowGameTips(GetS(778), 3)
      return
    end
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "-", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Close", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "Return", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "MoreLogInType", "view")
    standReportEvent("10000", "SWITCH_ACCOUNT_POPUP", "LogIn", "view")
    GetInst("UIManager"):Open("SwitchAccountUI")
    PushReturnEvent(ReturnEventName.AccountManage, {
      showType = self.model:GetShowType()
    })
    GetInst("UIManager"):Close(self.define.uiName)
  end
end

function MiniUIAccountManageCtrl:OnBtnRetrieveClick()
  repeat
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "click")
    LoginManager:NotifyCustomEvent(LoginManager.EVENT_FLOATLOGIN_DLG_RECOVER, {})
    do return end
    do break end -- pseudo-goto
    if GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
      ShowGameTips(GetS(35577), 3)
      return
    end
  until true
  OpenCommonAccountPanel("RrtrieveAccount")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function MiniUIAccountManageCtrl:OnBtnSafeClick()
  standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountsafe", "click")
  OpenCommonAccountPanel("AccountSafe")
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  GetInst("UIManager"):Close(self.define.uiName)
end

function MiniUIAccountManageCtrl:OnBtnModifyPasswdClick()
  if GetChannelConfig():getVersionParamInt("AccEncode", 1) ~= 1 then
    ShowGameTips(GetS(779), 3)
    return
  end
  local hasBindPhone = AccountManager:hasBindedPhone() == 1
  local hasBindEmail = AccountManager:hasBindedEmail() == 1
  if IsOverseasVer() or isAbroadEvn() then
    if hasBindEmail then
      OpenPhoneValidatePanel("Email", "Modify")
    else
      ShowGameTipsWithoutFilter(GetS(32113))
      return
    end
  elseif hasBindPhone and hasBindEmail then
    OpenCommonAccountPanel("RrtrieveAccount")
  elseif hasBindEmail then
    OpenPhoneValidatePanel("Email", "Modify")
  elseif hasBindPhone then
    OpenPhoneValidatePanel("Phone", "Modify")
  else
    ShowGameTipsWithoutFilter(GetS(32113))
    return
  end
  PushReturnEvent(ReturnEventName.AccountManage, {
    showType = self.model:GetShowType()
  })
  print("ModifyPasswordBtnOnClick self.define.uiName = ", self.define.uiName)
  GetInst("UIManager"):Close(self.define.uiName)
end

function MiniUIAccountManageCtrl:OnRemove()
end

function MiniUIAccountManageCtrl:OnBtnCloseClick()
  standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "Close", "click")
  GetInst("MiniUIManager"):CloseUI("MiniUIAccountManageAutoGen")
  ClearReturnEvent()
end
