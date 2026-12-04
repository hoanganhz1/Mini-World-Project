local CommonAccountPlaneView = Class("CommonAccountPlaneView", ClassList.UIBaseView)

function CommonAccountPlaneView:Create(param)
  return ClassList.CommonAccountPlaneView.new(param)
end

function CommonAccountPlaneView:Init()
  self.title = getglobal("CommonAccountPlaneTitleFrameName")
  self.mobilePhoneRrtrieveBtn = getglobal("CommonAccountPlaneMobilePhoneRrtrieveBtn")
  self.emailRetrieveBtn = getglobal("CommonAccountPlaneEmailRetrieveBtn")
  self.mobilePhoneVerificationBtn = getglobal("CommonAccountPlaneMobilePhoneVerificationBtn")
  self.emailVerificationBtn = getglobal("CommonAccountPlaneEmailVerificationBtn")
  self.accountBindBtn = getglobal("CommonAccountPlaneAccountBindBtn")
  self.accountLogoutBtn = getglobal("CommonAccountPlaneAccountLogoutBtn")
  self.accountModifyPasswordBtn = getglobal("CommonAccountPlaneAccountMidifyPassword")
end

function CommonAccountPlaneView:ShowCommonAccountPlaneUIPlane(showType)
  if showType == self.define.ShowType.RrtrieveAccount then
    self.title:SetText(GetS(35564))
    self.mobilePhoneRrtrieveBtn:Show()
    self.emailRetrieveBtn:Show()
    self.mobilePhoneVerificationBtn:Hide()
    self.emailVerificationBtn:Hide()
    self.accountBindBtn:Hide()
    self.accountLogoutBtn:Hide()
    self.accountModifyPasswordBtn:Hide()
    if GetInst("AccountSysConfig"):GetCfgByKey("emailFindBackCfg") then
      self.mobilePhoneRrtrieveBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", -100, -15)
    else
      self.emailRetrieveBtn:Hide()
      self.mobilePhoneRrtrieveBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", 0, -15)
    end
    if isAbroadEvn() then
      self.mobilePhoneRrtrieveBtn:Hide()
      self.emailRetrieveBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", 0, -15)
    end
  elseif showType == self.define.ShowType.VerificationMode then
    self.title:SetText(GetS(35566))
    self.mobilePhoneVerificationBtn:Show()
    self.emailVerificationBtn:Show()
    self.mobilePhoneRrtrieveBtn:Hide()
    self.emailRetrieveBtn:Hide()
    self.accountBindBtn:Hide()
    self.accountLogoutBtn:Hide()
    self.accountModifyPasswordBtn:Hide()
  elseif showType == self.define.ShowType.AccountSafe then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountlink", "view")
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountdelete", "view")
    self.title:SetText(GetS(35565))
    if GetChannelConfig():getVersionParamInt("SecurityBinding", 1) ~= 1 then
      self.accountBindBtn:Hide()
    else
      self.accountBindBtn:Show()
    end
    local env = get_game_env()
    if self:isOpen() then
      self.accountLogoutBtn:Show()
      self.accountModifyPasswordBtn:Show()
      self.accountBindBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", -150, -15)
      self.accountModifyPasswordBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", 0, -15)
      self.accountLogoutBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", 149, -15)
    else
      self.accountLogoutBtn:Hide()
      self.accountModifyPasswordBtn:Show()
      self.accountBindBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", -92, -15)
      self.accountModifyPasswordBtn:SetPoint("center", "CommonAccountPlanecontentBkg", "center", 86, -15)
    end
    self.mobilePhoneRrtrieveBtn:Hide()
    self.emailRetrieveBtn:Hide()
    self.mobilePhoneVerificationBtn:Hide()
    self.emailVerificationBtn:Hide()
  end
  local env = get_game_env()
  if env == 10 then
    self.mobilePhoneRrtrieveBtn:Hide()
    self.mobilePhoneVerificationBtn:Hide()
  end
end

function CommonAccountPlaneView:isOpen()
  if ns_version and ns_version.account_deleted then
    if ns_version.account_deleted.open == 0 then
      return false
    end
    if ns_version.account_deleted.open == 2 then
      return true
    end
    
    function checkVersion()
      local minV = ns_version.account_deleted.version_min
      local maxV = ns_version.account_deleted.version_max
      if not ns_version.account_deleted.version_min then
        minV = 0
      end
      if not ns_version.account_deleted.version_max then
        maxV = 999999999999
      end
      if GetClientInfo():GetClientVersion() >= GetClientInfo():clientVersionFromStr(ns_version.account_deleted.version_min) and GetClientInfo():GetClientVersion() <= GetClientInfo():clientVersionFromStr(ns_version.account_deleted.version_max) then
        return true
      end
    end
    
    function checkApiId()
      if not ns_version.account_deleted.apiids then
        return true
      end
      local tab = utils.split(ns_version.account_deleted.apiids, ",")
      for key, var in ipairs(tab) do
        if tonumber(var) == GetClientInfo():getApiId() then
          return true
        end
      end
      return false
    end
    
    function checkLang()
      if not ns_version.account_deleted.langs then
        return true
      end
      local tab = utils.split(ns_version.account_deleted.langs, ",")
      for key, var in ipairs(tab) do
        if tonumber(var) == get_game_lang() then
          return true
        end
      end
      return false
    end
    
    if checkVersion() and checkApiId() and checkLang() then
      return true
    end
    return false
  end
  return false
end
