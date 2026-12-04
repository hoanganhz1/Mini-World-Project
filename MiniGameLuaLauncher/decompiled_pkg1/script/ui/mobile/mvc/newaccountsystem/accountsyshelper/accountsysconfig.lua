local AccountSysConfig = Class("AccountSysConfig")
local instance

function AccountSysConfig:GetInst()
  if instance == nil then
    instance = ClassList.AccountSysConfig.instance()
  end
  return instance
end

function AccountSysConfig:Init()
  self.localCfg = {}
  self.serverCfg = {}
  self:InitLocalCfg()
  self:InitServerCfg()
end

function AccountSysConfig:ResetCfg()
  self.localCfg = {}
  self.serverCfg = {}
end

function AccountSysConfig:InitLocalCfg()
  self.localCfg = {}
end

function AccountSysConfig:InitServerCfg()
  self:InitQQLoginBtnOptionConfig()
  self:InitWeChatLoginBtnOptionConfig()
  self:InitFaceBookBtnOptionConfig()
  self:InitAppleBtnOptionConfig()
  self:InitGoogleBtnOptionConfig()
  self:InitQQBindBtnOptionConfig()
  self:InitWeChatBindBtnOptionConfig()
  self:InitEmailFindBackBtnOptionConfig()
  self:InitNewAccountSwtichBtnOptionConfig()
  self:InitNewFindAccountBtnOptionConfig()
  print("AccountSysConfig ns_version", ns_version)
end

function AccountSysConfig:GetCfg()
  if self.serverCfg then
    return self.serverCfg
  else
    return self.localCfg
  end
end

function AccountSysConfig:GetCfgByKey(key)
  local cfg = self:GetCfg()
  return cfg[key]
end

function AccountSysConfig:SetCfgByKey(key, value)
  local cfg = self:GetCfg()
  cfg[key] = value
end

function AccountSysConfig:InitQQLoginBtnOptionConfig()
  local QQLoginBtnCfg = check_apiid_ver_conditions(ns_version.QQ_Entry_Option)
  self:SetCfgByKey("qqLoginBtnCfg", QQLoginBtnCfg)
end

function AccountSysConfig:InitWeChatLoginBtnOptionConfig()
  local WeChatLoginBtnCfg = check_apiid_ver_conditions(ns_version.WeChat_Entry_Option)
  self:SetCfgByKey("wechatLoginBtnCfg", WeChatLoginBtnCfg)
end

function AccountSysConfig:InitQQBindBtnOptionConfig()
  local qqBindBtnCfg = check_apiid_ver_conditions(ns_version.qq_binding)
  self:SetCfgByKey("qqBindBtnCfg", qqBindBtnCfg)
end

function AccountSysConfig:InitWeChatBindBtnOptionConfig()
  local wxBindBtnCfg = check_apiid_ver_conditions(ns_version.wx_binding)
  self:SetCfgByKey("wxBindBtnCfg", wxBindBtnCfg)
end

function AccountSysConfig:InitEmailFindBackBtnOptionConfig()
  local EmailFindBackCfg = check_apiid_ver_conditions(ns_version.email_find_back, true)
  self:SetCfgByKey("emailFindBackCfg", EmailFindBackCfg)
end

function AccountSysConfig:InitFaceBookBtnOptionConfig()
  local faceBookBtnCfg = GetFacebookEntranceConfig()
  self:SetCfgByKey("faceBookBtnCfg", faceBookBtnCfg)
end

function AccountSysConfig:InitAppleBtnOptionConfig()
  local appleBtnCfg = GetAppleEntranceConfig()
  self:SetCfgByKey("appleBtnCfg", appleBtnCfg)
end

function AccountSysConfig:InitGoogleBtnOptionConfig()
  local googleBtnCfg = GetGoogleEntranceConfig()
  self:SetCfgByKey("googleBtnCfg", googleBtnCfg)
end

function AccountSysConfig:InitNewAccountSwtichBtnOptionConfig()
  print("ns_version.Switch_other_accounts", ns_version.Switch_other_accounts)
  local accountNewSwitchCfg = check_apiid_ver_conditions(ns_version.Switch_other_accounts, true)
  print("accountNewSwitchCfg", accountNewSwitchCfg)
  self:SetCfgByKey("accountNewSwitchCfg", accountNewSwitchCfg)
end

function AccountSysConfig:GetNewAccountSwtichStatus()
  print("GetNewAccountSwtichStatus accountNewSwitchCfg", self:GetCfgByKey("accountNewSwitchCfg"))
  return self:GetCfgByKey("accountNewSwitchCfg")
end

function AccountSysConfig:InitNewFindAccountBtnOptionConfig()
  print("ns_version.Account_Retrieval", ns_version.Account_Retrieval)
  local findAccountSwitch = check_apiid_ver_conditions(ns_version.Account_Retrieval, false)
  print("findAccountSwitch", findAccountSwitch)
  self:SetCfgByKey("findAccountSwitch", findAccountSwitch)
end

function AccountSysConfig:GetNewFindAccountStatus()
  print("GetNewFindAccountStatus findAccountSwitch", self:GetCfgByKey("findAccountSwitch"))
  return self:GetCfgByKey("findAccountSwitch")
end

function AccountSysConfig:InitNewFindAccountLinkSwitchConfig()
  print("ns_version.find_account_option_new_apiids", ns_version.find_account_option_new_apiids)
  local findAccountLinkSwitch = check_apiid_ver_conditions(ns_version.find_account_option_new_apiids, false)
  print("findAccountLinkSwitch", findAccountLinkSwitch)
  self:SetCfgByKey("findAccountLinkSwitch", findAccountLinkSwitch)
end

function AccountSysConfig:GetNewFindAccountLinkSwitchStatus()
  print("GetNewFindAccountLinkSwitchStatus findAccountLinkSwitch", self:GetCfgByKey("findAccountLinkSwitch"))
  return self:GetCfgByKey("findAccountLinkSwitch")
end

function AccountSysConfig:GetChangeBindSwitchStatus()
  local apiId = GetClientInfo():getApiId()
  return apiId == 1 or apiId == 999
end

function AccountSysConfig:GetFailLoginUiPopStatus()
  return self:GetCfgByKey("switch_loginui_pop")
end

function AccountSysConfig:GetMobileQuickLoginStatus()
  return self:GetCfgByKey("mobile_quick_login")
end

function AccountSysConfig:InitCommonSwitchConfig()
  local switch_change_bind = check_apiid_ver_conditions(ns_version.account_change_bind_switch, false)
  self:SetCfgByKey("switch_change_bind", switch_change_bind)
  print("switch_change_bind", switch_change_bind)
  local switch_loginui_pop = check_apiid_ver_conditions(ns_version.account_password_input_pop, false)
  self:SetCfgByKey("switch_loginui_pop", switch_loginui_pop)
  print("switch_loginui_pop", switch_loginui_pop)
  local mobile_quick_login = check_apiid_ver_conditions(ns_version.account_mobile_quick_login, false)
  self:SetCfgByKey("mobile_quick_login", mobile_quick_login)
  print("mobile_quick_login", mobile_quick_login)
end
