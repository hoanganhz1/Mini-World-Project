local NewAccountManager = Class("NewAccountManager", ClassList.NewAccountBase)
local instance
NewAccountManager.DLG_ACCOUNT_MANAGER = "DLG_ACCOUNT_MANAGER"
NewAccountManager.DLG_ACCOUNT_VERIFY_SEL = "DLG_ACCOUNT_VERIFY_SEL"
NewAccountManager.DLG_ACCOUNT_VERIFY = "DLG_ACCOUNT_VERIFY"
NewAccountManager.DLG_ACCOUNT_SET_PASSWORD = "DLG_ACCOUNT_SET_PASSWORD"
NewAccountManager.DLG_ACCOUNT_SET_SUCCESS = "DLG_ACCOUNT_SET_SUCCESS"
NewAccountManager.DLG_ACCOUNT_BIND_SEL = "DLG_ACCOUNT_BIND_SEL"
NewAccountManager.DLG_ACCOUNT_FIND_SEL = "DLG_ACCOUNT_FIND_SEL"
NewAccountManager.DLG_ACCOUNT_BF = "DLG_ACCOUNT_BF"
NewAccountManager.DLG_ACCOUNT_SAFE = "DLG_ACCOUNT_SAFE"
NewAccountManager.DLG_ACCOUNT_LOGINOFF = "DLG_ACCOUNT_LOGINOFF"
NewAccountManager.DLG_ACCOUNT_SWITCH = "DLG_ACCOUNT_SWITCH"
NewAccountManager.DLG_ACCOUNT_LOGIN_MORE = "DLG_ACCOUNT_LOGIN_MORE"
NewAccountManager.DLG_ACCOUNT_COMMON_TIPS = "DLG_ACCOUNT_COMMON_TIPS"
NewAccountManager.DLG_ACCOUNT_REFRESH = "DLG_ACCOUNT_REFRESH"

function NewAccountManager:GetInst()
  if not instance then
    instance = ClassList.NewAccountManager.instance()
  end
  return instance
end

function NewAccountManager:Init()
  self.data.eventClass = {}
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_MANAGER, self.ShowAccountManagerView, "MiniUINewAccountMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_VERIFY_SEL, self.ShowAccountVerifySelView, "MiniUINewAccountVerifySelMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_VERIFY, self.ShowAccountVerifyView, "MiniUINewAccountVerifyMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_SET_PASSWORD, self.ShowAccountSetPasswordView, "MiniUINewAccountPWMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_SET_SUCCESS, self.ShowAccountSetSuccessView, "MiniUINewAccountPWSucMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_BIND_SEL, self.ShowAccountBindSelView, "MiniUINewAccountBindSelMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_FIND_SEL, self.ShowAccountFindSelView, "MiniUINewAccountFindSelMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_BF, self.ShowAccountBFView, "MiniUINewAccountBFMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_SAFE, self.ShowAccountSafeView, "MiniUINewAccountSafeMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_LOGINOFF, self.ShowAccountLoginOffView, "MiniUINewAccountLoginOffMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_SWITCH, self.ShowAccountSwitchView, "MiniUINewAccountLoginSwitchMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_LOGIN_MORE, self.ShowAccountLoginMoreView, "MiniUINewAccountLoginMoreMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_COMMON_TIPS, self.ShowAccountCommonTipsView, "MiniUINewAccountTipsMain")
  self:RegisterEvent(NewAccountManager.DLG_ACCOUNT_REFRESH, self.ShowRefreshView)
end

function NewAccountManager:RegisterEvent(eventName, func, classLua)
  self.super:RegisterEvent(eventName, func)
  self.data.eventClass[eventName] = classLua
end

function NewAccountManager:GetClassLuaWithEventName(eventName)
  return self.data.eventClass[eventName]
end

function NewAccountManager:OpenUi(view, eventName, params)
  local classlua = self:GetClassLuaWithEventName(eventName)
  self:Log("OpenUi classlua = " .. (classlua or ""), params)
  if not classlua then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp",
    "miniui/miniworld/c_login",
    "miniui/miniworld/c_AccountMgr"
  })
  GetInst("MiniUIManager"):OpenUI(view, "miniui/miniworld/AccountMgr", classlua, params)
  NewAccountHelper:InsertDlg(classlua)
  local code = GetInst("MiniUIManager"):GetUI(classlua)
  if code and code.rootNode then
    code.rootNode:SetFrameStrata(NewAccountHelper:GetDlgStrataBase())
    code.rootNode:SetFrameLevel(NewAccountHelper:GetDlgOrder())
  end
end

function NewAccountManager:IsShown(eventName)
  local classlua = self:GetClassLuaWithEventName(eventName)
  local bShow = NewAccountHelper:IsShownClassLua(classlua)
  return bShow
end

function NewAccountManager:RefreshUi(classlua, params)
  self:Log("RefreshUi classlua = " .. (classlua or ""), params)
  if GetInst("MiniUIManager"):GetUI(classlua) then
    GetInst("MiniUIManager"):GetUI(classlua):Refresh(params)
  end
end

function NewAccountManager:ShowAccountManagerView(eventName, datas)
  local param = datas or {}
  param.curUin = AccountManager:getUin()
  param.switchs = {
    switch = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus(),
    password = GetChannelConfig():getVersionParamInt("AccEncode", 1) == 1 and AccountManager:isLogin(),
    bind = GetChannelConfig():getVersionParamInt("SecurityBinding", 1) == 1,
    find = GetInst("AccountSysConfig"):GetNewFindAccountStatus(),
    safe = NewAccountHelper:GetLoginSafeSwitch()
  }
  self:OpenUi("main_accountmgr", eventName, param)
end

function NewAccountManager:ShowAccountVerifySelView(eventName, datas)
  local param = datas or {}
  if self:CheckFirstSetPassword() then
    if NewAccountSwitchCfg:GetSetJumpSwitch() then
      NewAccountHelper:ClearDlgOrder()
    end
    return
  end
  local result, _, _ = self:CheckBindPhoneAndEmail()
  if not result then
    return
  end
  self:OpenUi("main_attest", eventName, param)
end

function NewAccountManager:CheckFirstSetPassword()
  local bHasSetPassword = NewAccountHelper:IsHasSetPassword()
  self:Log("CheckFirstSetPassword bHasSetPassword", bHasSetPassword)
  if not bHasSetPassword then
    NewAccountHelper:IntergateSetAccountLoginFrame({
      setType = NewAccountHelper.PASSWORD_SET,
      uin = AccountManager:getUin()
    })
    return true
  end
  return false
end

function NewAccountManager:CheckBindPhoneAndEmail()
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  self:Log("CheckFirstSetPassword bBindPhone", bBindPhone)
  self:Log("CheckFirstSetPassword bBindEmail", bBindEmail)
  if not bBindPhone and not bBindEmail then
    NewAccountHelper:ReportNewAccountStandData("NOT_BIND_TIP", "-", "view")
    self:NotifyEvent(NewAccountManager.DLG_ACCOUNT_COMMON_TIPS, {
      title = GetS(15385),
      content = {
        normal = GetS(1112034)
      },
      next = {
        event = NewAccountManager.DLG_ACCOUNT_BIND_SEL,
        title = GetS(1112035),
        params = {},
        additionFunc = function()
          NewAccountHelper:ReportNewAccountStandData("NOT_BIND_TIP", "BeBind", "click")
        end
      },
      cancle = {
        event = nil,
        title = GetS(1112036),
        params = {},
        additionFunc = function()
          NewAccountHelper:PopDlgOrder()
          NewAccountHelper:ReportNewAccountStandData("NOT_BIND_TIP", "NotBind", "click")
        end
      }
    })
    return false, bBindPhone, bBindEmail
  end
  return true, bBindPhone, bBindEmail
end

function NewAccountManager:ShowAccountVerifyView(eventName, datas)
  local param = datas or {}
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  if datas.type == NewAccountHelper.ACCOUNT_TAG_PHONE and not bBindPhone then
    ShowGameTipsWithoutFilter(GetS(1112020))
    NewAccountHelper:PopDlgOrder()
    return
  elseif datas.type == NewAccountHelper.ACCOUNT_TAG_EMAIL and not bBindEmail then
    ShowGameTipsWithoutFilter(GetS(1112021))
    NewAccountHelper:PopDlgOrder()
    return
  end
  local phone, email = NewAccountHelper:GetBindPhoneAndEmail()
  local phoneEncrypt, emailEncrypt = NewAccountHelper:GetBindPhoneAndEmailEncrypt()
  param.type = datas.type
  param.numbers = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = tostring(phone or ""),
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = tostring(email or "")
  }
  param.numberEncrypts = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = tostring(phoneEncrypt or ""),
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = tostring(emailEncrypt or "")
  }
  local title, desc, codeInputHint = NewAccountHelper:GetVerifyViewTitleContentTxt(param.type, param.feature, param.subFeature)
  param.contents = {
    title = title,
    desc = desc,
    codeInputHint = codeInputHint
  }
  param.status = {
    complainStatus = LoginManager:IsOpenNewAccountSwitch()
  }
  self:OpenUi("main_accountverify", eventName, param)
end

function NewAccountManager:ShowAccountSetPasswordView(eventName, datas)
  local param = datas or {}
  param.questionList = GetQuestionIDList and GetQuestionIDList()
  self:OpenUi("main_setpassword", eventName, param)
end

function NewAccountManager:ShowAccountSetSuccessView(eventName, datas)
  local param = datas or {}
  self:OpenUi("main_setsuccess", eventName, param)
end

function NewAccountManager:ShowAccountBindSelView(eventName, datas)
  local param = datas or {}
  g_open_accountmanagerui_source = 0
  if IsUIFrameShown("LoginScreenFrame") then
    g_open_accountmanagerui_source = 3
  else
    g_open_accountmanagerui_source = 1
  end
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  local bChangeBind = GetInst("AccountSysConfig"):GetChangeBindSwitchStatus()
  local bBindQQ, bBindWeChat = NewAccountHelper:IsBindQQAndWeChat()
  param.switchs = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = GetChannelConfig():getVersionParamInt("MobileBinding", 1) == 1,
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = GetChannelConfig():getVersionParamInt("EmailBinding", 1) == 1,
    [NewAccountHelper.ACCOUNT_TAG_QQ] = GetInst("AccountSysConfig"):GetCfgByKey("qqBindBtnCfg"),
    [NewAccountHelper.ACCOUNT_TAG_WECHAT] = GetInst("AccountSysConfig"):GetCfgByKey("wxBindBtnCfg")
  }
  param.subFeature = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = bBindPhone and NewAccountHelper.FEATURE_SUB_UNBIND or NewAccountHelper.FEATURE_SUB_BIND,
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = bBindEmail and NewAccountHelper.FEATURE_SUB_UNBIND or NewAccountHelper.FEATURE_SUB_BIND,
    [NewAccountHelper.ACCOUNT_TAG_QQ] = bBindQQ and NewAccountHelper.FEATURE_SUB_UNBIND or NewAccountHelper.FEATURE_SUB_BIND,
    [NewAccountHelper.ACCOUNT_TAG_WECHAT] = bBindWeChat and NewAccountHelper.FEATURE_SUB_UNBIND or NewAccountHelper.FEATURE_SUB_BIND
  }
  param.cBindSwitch = bChangeBind
  self:OpenUi("main_accountbind", eventName, param)
end

function NewAccountManager:ShowAccountFindSelView(eventName, datas)
  local param = datas or {}
  param.switchs = {
    phone = true,
    email = true,
    complaint = LoginManager:IsOpenNewAccountSwitch()
  }
  self:OpenUi("main_accountreturn", eventName, param)
end

function NewAccountManager:ShowAccountBFView(eventName, datas)
  local param = datas or {}
  local bBindPhone, bBindEmail = NewAccountHelper:IsBindPhoneAndEmail()
  param.status = {
    [NewAccountHelper.ACCOUNT_TAG_PHONE] = bBindPhone,
    [NewAccountHelper.ACCOUNT_TAG_EMAIL] = bBindEmail,
    complainStatus = LoginManager:IsOpenNewAccountSwitch()
  }
  local title, numberInputHint, codeInputHint = NewAccountHelper:GetBFViewTitleInputTxt(param.type, param.feature, param.subFeature)
  param.contents = {
    title = title,
    numberInputHint = numberInputHint,
    codeInputHint = codeInputHint
  }
  self:OpenUi("main_accountback", eventName, param)
end

function NewAccountManager:ShowAccountSafeView(eventName, datas)
  local param = datas or {}
  self:OpenUi("main_accountsafe", eventName, param)
end

function NewAccountManager:ShowAccountLoginOffView(eventName, datas)
  local param = datas or {}
  param.questionList = GetQuestionIDList and GetQuestionIDList()
  param.uin = AccountManager:getUin()
  self:OpenUi("main_logout", eventName, param)
end

function NewAccountManager:ShowAccountSwitchView(eventName, datas)
  local param = datas or {}
  param.current, param.history = NewAccountHelper:GetLocalAccountData()
  self:OpenUi("main_accountswitch", eventName, param)
end

function NewAccountManager:ShowAccountLoginMoreView(eventName, datas)
  local param = datas or {}
  param.questionList = GetQuestionIDList and GetQuestionIDList()
  param.switchs = {
    [NewAccountHelper.ACCOUNT_TAG_QQ] = GetInst("AccountSysConfig"):GetCfgByKey("qqBindBtnCfg"),
    [NewAccountHelper.ACCOUNT_TAG_WECHAT] = GetInst("AccountSysConfig"):GetCfgByKey("wxBindBtnCfg")
  }
  self:OpenUi("main_accountlogin", eventName, param)
end

function NewAccountManager:ShowAccountCommonTipsView(eventName, datas)
  local param = datas or {}
  self:OpenUi("main_popuptips_btn", eventName, param)
end

function NewAccountManager:ShowRefreshView(eventName, datas)
  datas = datas or {}
  local classlua = self:GetClassLuaWithEventName(datas.target)
  self:Log("ShowRefreshView classlua = " .. (classlua or ""), datas)
  if not classlua or not GetInst("MiniUIManager"):IsShown(classlua) then
    return
  end
  if datas.bPart then
    self:RefreshUi(classlua, datas.params or {})
  else
    self:NotifyEvent(datas.target, datas.params or {})
  end
end

_G.NewAccountManager = NewAccountManager:GetInst()
