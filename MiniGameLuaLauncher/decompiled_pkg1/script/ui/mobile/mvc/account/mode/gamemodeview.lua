local AccountGameModeView = Class("AccountGameModeView", ClassList.UIBaseView)

function AccountGameModeView:Create(param)
  return ClassList.AccountGameModeView.new(param)
end

function AccountGameModeView:Init(param)
  self.AntiAddiction = {
    FrameObj = getglobal("AccountGameModeAntiAddiction"),
    TitleName = getglobal("AccountGameModeAntiAddictionTitleFrameName"),
    CloseBtn = getglobal("AccountGameModeAntiAddictionCloseBtn"),
    Content = getglobal("AccountGameModeAntiAddictionContent"),
    FuntBtn1 = getglobal("AccountGameModeAntiAddictionFuntBtn1"),
    FuntBtn1Name = getglobal("AccountGameModeAntiAddictionFuntBtn1Text"),
    FuntBtn2 = getglobal("AccountGameModeAntiAddictionFuntBtn2"),
    FuntBtn2Name = getglobal("AccountGameModeAntiAddictionFuntBtn2Text"),
    ExitGameBtn = getglobal("AccountGameModeAntiAddictionExitGame"),
    ConfirmBtn = getglobal("AccountGameModeAntiAddictionConfirmBtn"),
    ToMainBtn = getglobal("AccountGameModeAntiAddictionToMainFrameBtn")
  }
end

function AccountGameModeView:Refresh()
end

function AccountGameModeView:Reset()
  self.AntiAddiction.FrameObj:Hide()
  self.AntiAddiction.CloseBtn:Hide()
  self.AntiAddiction.FuntBtn1:Hide()
  self.AntiAddiction.FuntBtn2:Hide()
  self.AntiAddiction.ExitGameBtn:Hide()
  self.AntiAddiction.ToMainBtn:Hide()
  self.AntiAddiction.ConfirmBtn:Hide()
  self.AntiAddiction.ConfirmBtn:SetPoint("bottom", "AccountGameModeAntiAddictionBkg", "bottom", 0, -20)
  self.AntiAddiction.FuntBtn1:SetPoint("BOTTOMLEFT", "AccountGameModeAntiAddictionBkg", "BOTTOMLEFT", 41, -20)
end
