local AccountGameModeCtrl = Class("AccountGameModeCtrl", ClassList.UIBaseCtrl)

function AccountGameModeCtrl:Create(param)
  return ClassList.AccountGameModeCtrl.new(param)
end

function AccountGameModeCtrl:Init(param)
  self.define.AntiAddiction = {
    LimitType = AccountGameModeEnum.LimitType.NONE
  }
end

function AccountGameModeCtrl:Start()
  print("AccountGameModeCtrl:Start()")
end

function AccountGameModeCtrl:Refresh()
  local gameMode = AccountGameModeClass:GetGameMode()
  local svrConfig = self.model.data.svrConfig[gameMode]
  if gameMode == AccountGameModeEnum.GameType.ANTIADDICTION or svrConfig and svrConfig.payLimintType == AccountGameModeEnum.PayHintType.IOSDIPOSvr then
    self.view.AntiAddiction.TitleName:SetText(GetS(22010))
    self.view:Reset()
    local switch = {
      [AccountGameModeEnum.LimitType.NONE] = function()
        self.view.AntiAddiction.FrameObj:Hide()
      end,
      [AccountGameModeEnum.LimitType.INHIBITLOGIN] = function()
        self.view.AntiAddiction.FrameObj:Show()
        self.view.AntiAddiction.CloseBtn:Hide()
        if ClientCurGame and ClientCurGame:isInGame() then
          if svrConfig.inhibitLogin.max and svrConfig.inhibitLogin.min then
            self.view.AntiAddiction.Content:SetText(GetS(22006, svrConfig.inhibitLogin.max, svrConfig.inhibitLogin.min, svrConfig.inhibitLogin.max))
          else
            self.view.AntiAddiction.Content:SetText()
          end
          self.view.AntiAddiction.ToMainBtn:Show()
          self.view.AntiAddiction.ExitGameBtn:Hide()
        else
          if svrConfig.inhibitLogin.max and svrConfig.inhibitLogin.min then
            self.view.AntiAddiction.Content:SetText(GetS(22003, svrConfig.inhibitLogin.max, svrConfig.inhibitLogin.min))
          else
            self.view.AntiAddiction.Content:SetText()
          end
          if svrConfig.inhibitLoginBtn1.name then
            self.view.AntiAddiction.FuntBtn1:Show()
            self.view.AntiAddiction.FuntBtn1Name:SetText(svrConfig.inhibitLoginBtn1.name)
          end
          if svrConfig.inhibitLoginBtn2.name then
            self.view.AntiAddiction.FuntBtn2:Show()
            self.view.AntiAddiction.FuntBtn2Name:SetText(svrConfig.inhibitLoginBtn2.name)
          end
          self.view.AntiAddiction.ExitGameBtn:Show()
        end
      end,
      [AccountGameModeEnum.LimitType.INHIBITLOGINWARN] = function()
        self.view.AntiAddiction.FrameObj:Show()
        self.view.AntiAddiction.CloseBtn:Show()
        if svrConfig.inhibitLogin.max and svrConfig.inhibitLogin.min and svrConfig.inhibitLoginTimeCD then
          self.view.AntiAddiction.Content:SetText(GetS(22005, svrConfig.inhibitLogin.max, svrConfig.inhibitLogin.min, svrConfig.inhibitLogin.max, svrConfig.inhibitLoginTimeCD))
        end
        self.view.AntiAddiction.ConfirmBtn:Show()
      end,
      [AccountGameModeEnum.LimitType.LINEOVERTIMEWARN] = function()
        self.view.AntiAddiction.FrameObj:Show()
        self.view.AntiAddiction.CloseBtn:Show()
        if svrConfig.onLineOvertime then
          self.view.AntiAddiction.Content:SetText(GetS(22001, svrConfig.onLineOvertime, svrConfig.onLineTime, svrConfig.onLineOvertime))
        end
        self.view.AntiAddiction.ConfirmBtn:Show()
      end,
      [AccountGameModeEnum.LimitType.ONLINEOVERTIME] = function()
        self.view.AntiAddiction.FrameObj:Show()
        self.view.AntiAddiction.CloseBtn:Hide()
        if ClientCurGame and ClientCurGame:isInGame() then
          if svrConfig.onLineOvertime then
            self.view.AntiAddiction.Content:SetText(GetS(22007, svrConfig.onLineOvertime, svrConfig.onLineOvertime))
          end
          self.view.AntiAddiction.ToMainBtn:Show()
          self.view.AntiAddiction.ExitGameBtn:Hide()
        else
          if svrConfig.inhibitLogin and svrConfig.inhibitLogin.min and svrConfig.onLineOvertime then
            self.view.AntiAddiction.Content:SetText(GetS(22002, svrConfig.onLineOvertime, svrConfig.onLineOvertime, svrConfig.inhibitLogin.min))
          end
          if svrConfig.inhibitLoginBtn1.name then
            self.view.AntiAddiction.FuntBtn1:Show()
            self.view.AntiAddiction.FuntBtn1Name:SetText(svrConfig.holidayListBtn1.name)
          end
          if svrConfig.inhibitLoginBtn2.name then
            self.view.AntiAddiction.FuntBtn2:Show()
            self.view.AntiAddiction.FuntBtn2Name:SetText(svrConfig.holidayListBtn2.name)
          end
          self.view.AntiAddiction.ToMainBtn:Hide()
          self.view.AntiAddiction.ExitGameBtn:Show()
        end
      end,
      [AccountGameModeEnum.LimitType.PAY] = function()
        self.view.AntiAddiction.FrameObj:Show()
        local text = ""
        if svrConfig.payLimintType == AccountGameModeEnum.PayHintType.ONCE then
          if 0 == svrConfig.payOnce then
            text = GetS(22041)
          else
            text = GetS(22008, svrConfig.payOnce)
          end
        elseif svrConfig.payLimintType == AccountGameModeEnum.PayHintType.AMOUNT then
          if 0 == svrConfig.payOnce then
            text = GetS(22041)
          else
            text = GetS(22009, svrConfig.payAmount)
          end
        elseif svrConfig.payLimintType == AccountGameModeEnum.PayHintType.IOSDIPOSvr then
          text = GetS(9908)
        end
        self.view.AntiAddiction.Content:SetText(text)
        if svrConfig.payBtn1 and svrConfig.payBtn1.name then
          self.view.AntiAddiction.FuntBtn1:Show()
          self.view.AntiAddiction.FuntBtn1Name:SetText(svrConfig.payBtn1.name)
        end
        self.view.AntiAddiction.ConfirmBtn:SetPoint("bottomright", "AccountGameModeAntiAddictionBkg", "bottomright", -110, -20)
        self.view.AntiAddiction.FuntBtn1:SetPoint("bottomleft", "AccountGameModeAntiAddictionBkg", "bottomleft", 110, -20)
        self.view.AntiAddiction.ConfirmBtn:Show()
      end
    }
    switch[self.define.AntiAddiction.LimitType]()
  end
end

function AccountGameModeCtrl:Reset()
end

function AccountGameModeCtrl:ConfirmBtnClicked()
  GetInst("UIManager"):Close("AccountGameMode")
  if AccountGameModeEnum.LimitType.PAY == self:GetHintType() then
    self:SetHintType(AccountGameModeEnum.LimitType.NONE)
    AccountGameModeClass:ResetGameMode()
  end
end

function AccountGameModeCtrl:SetHintType(htype, mode)
  if not htype then
    return
  end
  self.define.AntiAddiction.LimitType = htype
end

function AccountGameModeCtrl:GetHintType(mode)
  return self.define.AntiAddiction.LimitType
end

function AccountGameModeCtrl:FuntBtn1Clicked()
  local url = ""
  if AccountGameModeClass:GetGameMode() == AccountGameModeEnum.GameType.ANTIADDICTION then
    local svrConfig = self.model.data.svrConfig[AccountGameModeEnum.GameType.ANTIADDICTION]
    print("AccountGameModeCtrl:FuntBtn1Clicked", self.define.AntiAddiction.LimitType, svrConfig)
    local switch = {
      [AccountGameModeEnum.LimitType.NONE] = "",
      [AccountGameModeEnum.LimitType.INHIBITLOGIN] = svrConfig.inhibitLoginBtn1.url or "",
      [AccountGameModeEnum.LimitType.LINEOVERTIMEWARN] = svrConfig.holidayListBtn1.url or "",
      [AccountGameModeEnum.LimitType.ONLINEOVERTIME] = svrConfig.holidayListBtn1.url or "",
      [AccountGameModeEnum.LimitType.PAY] = svrConfig.payBtn1.url or ""
    }
    url = switch[self.define.AntiAddiction.LimitType]
    if url ~= "" then
      open_http_link(url)
    end
  end
end

function AccountGameModeCtrl:FuntBtn2Clicked()
  local url = ""
  if AccountGameModeClass:GetGameMode() == AccountGameModeEnum.GameType.ANTIADDICTION then
    local svrConfig = self.model.data.svrConfig[AccountGameModeEnum.GameType.ANTIADDICTION]
    local switch = {
      [AccountGameModeEnum.LimitType.NONE] = "",
      [AccountGameModeEnum.LimitType.INHIBITLOGIN] = svrConfig.inhibitLoginBtn2.url or "",
      [AccountGameModeEnum.LimitType.LINEOVERTIMEWARN] = svrConfig.holidayListBtn2.url or "",
      [AccountGameModeEnum.LimitType.ONLINEOVERTIME] = svrConfig.holidayListBtn2.url or "",
      [AccountGameModeEnum.LimitType.PAY] = svrConfig.payBtn1.url or ""
    }
    url = switch[self.define.AntiAddiction.LimitType]
    if url ~= "" then
      open_http_link(url)
    end
  end
end

function AccountGameModeCtrl:ExitGameClicked()
  GameEndBtn_OnClick()
end

function AccountGameModeCtrl:ToMainFrameBtnClicked()
  MainMenuBtn_OnClick()
  AccountGameModeCtrl:Refresh()
end
