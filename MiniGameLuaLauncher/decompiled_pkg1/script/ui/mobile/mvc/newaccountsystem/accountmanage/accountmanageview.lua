local AccountManageView = Class("AccountManageView", ClassList.UIBaseView)

function AccountManageView:Create(param)
  return ClassList.AccountManageView.new(param)
end

function AccountManageView:Init()
  self.tipsText = getglobal("AccountManageTipsBtnTipsTxt")
  self.setPasswordBtn = getglobal("AccountManageSetPassword")
  self.bindMailBtn = getglobal("AccountManageBindMail")
  self.miniID = getglobal("AccountManageMini")
  self.switchAccountBtn = getglobal("AccountManageSwitchAccountBtn")
  self.retrieveAccountBtn = getglobal("AccountManageRetrieveAccountBtn")
  self.accountSafeBtn = getglobal("AccountManageAccountSafeBtn")
  self.modifyPasswordBtn = getglobal("AccountManageModifyPassword")
  self.title = getglobal("AccountManageTitleFrameTitle")
  if get_game_lang() ~= gb_enumLang.LANGUAGE_EN then
    getglobal("AccountManageSetPasswordTxt"):SetText(self:stringBlankToLine(GetS(3071)))
    getglobal("AccountManageModifyPasswordTxt"):SetText(self:stringBlankToLine(GetS(32121)))
  end
  getglobal("AccountManageSwitchAccountBtnTxt"):SetText(self:stringBlankToLine(GetS(35558)))
  getglobal("AccountManageRetrieveAccountBtnTxt"):SetText(self:stringBlankToLine(GetS(35559)))
  getglobal("AccountManageAccountSafeBtnTxt"):SetText(self:stringBlankToLine(GetS(35565)))
end

function AccountManageView:SetTitle(text)
  self.title:SetText(text)
end

function AccountManageView:SetAccountID(text)
  self.miniID:SetText(text)
end

function AccountManageView:SetTipsText(text)
  self.tipsText:SetText(text, 61, 69, 70)
end

function AccountManageView:ShowAccountManageUIPlane(showType, isHasPassword)
  local VisibleBts = {}
  local t = GetInst("AccountSysConfig"):GetNewAccountSwtichStatus()
  if GetInst("AccountSysConfig"):GetNewAccountSwtichStatus() then
    self.switchAccountBtn:Show()
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "SwitchAccount", "view")
    VisibleBts[#VisibleBts + 1] = self.switchAccountBtn
  else
    self.switchAccountBtn:Hide()
  end
  if IsEnableNewLogin and IsEnableNewLogin() then
    if GetInst("AccountSysConfig"):GetNewFindAccountStatus() then
      self.retrieveAccountBtn:Show()
      standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "view")
      VisibleBts[#VisibleBts + 1] = self.retrieveAccountBtn
    else
      self.retrieveAccountBtn:Hide()
    end
  elseif GetChannelConfig():getVersionParamInt("AccSwitch", 1) ~= 1 then
    self.retrieveAccountBtn:Hide()
  else
    self.retrieveAccountBtn:Show()
    VisibleBts[#VisibleBts + 1] = self.retrieveAccountBtn
    standReportEvent("10000", "ACCOUNT_MANAGEMENT_POPUP", "RetrieveAccount", "view")
  end
  local showAccountManage = showType == self.define.ShowType.MinilobbyAccountManage
  if showAccountManage then
    standReportEvent("9999", "MINI_HOMEPAGE_ACCMGMT_1", "Accountsafe", "view")
    self.accountSafeBtn:Show()
    VisibleBts[#VisibleBts + 1] = self.accountSafeBtn
    local isBindMail = AccountManager:hasBindedEmail() == 1
    if isHasPassword then
      if isBindMail then
        self.setPasswordBtn:Hide()
        self.modifyPasswordBtn:Show()
        self.bindMailBtn:Hide()
      else
        self.setPasswordBtn:Hide()
        self.modifyPasswordBtn:Hide()
        self.bindMailBtn:Show()
      end
    else
      self.setPasswordBtn:Show()
      self.modifyPasswordBtn:Hide()
      self.bindMailBtn:Hide()
    end
  else
    self.accountSafeBtn:Hide()
    self.setPasswordBtn:Hide()
    self.bindMailBtn:Hide()
    self.modifyPasswordBtn:Hide()
  end
  if LoginManager:IsSupportMergeSDK() then
    self.accountSafeBtn:Hide()
    self.setPasswordBtn:Hide()
    self.bindMailBtn:Hide()
    self.modifyPasswordBtn:Hide()
  end
  self.miniID:SetPoint("top", "AccountManageBkg", "top", showAccountManage and -73 or 0, 59)
  local visibleNum = #VisibleBts
  local startX = 0
  if 0 == visibleNum % 2 then
    startX = startX - 90 - 180 * (math.floor(visibleNum / 2) - 1)
  else
    startX = startX - 180 * math.floor(visibleNum / 2)
  end
  for k, v in pairs(VisibleBts) do
    v:SetPoint("center", "AccountManagecontentBkg", "center", startX, -15)
    startX = startX + 180
  end
end

function AccountManageView:stringBlankToLine(str)
  local txtArray = utils.split(str, " ")
  local tmpTxt = ""
  if 1 < #txtArray then
    for key, var in ipairs(txtArray) do
      if var ~= "" then
        if 1 < key then
          tmpTxt = tmpTxt .. "\n"
        end
        tmpTxt = tmpTxt .. var
      end
    end
  else
    tmpTxt = str
  end
  return tmpTxt
end
