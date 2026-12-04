local AccountGameModeModel = Class("AccountGameModeModel", ClassList.UIBaseModel)

function AccountGameModeModel:Create(param)
  return ClassList.AccountGameModeModel.new(param)
end

function AccountGameModeModel:Init()
  self.data = {
    IsShowCloseBtn = true,
    svrConfig = {
      [AccountGameModeEnum.GameType.ANTIADDICTION] = {
        inhibitLogin = {},
        inhibitLoginBtn1 = {},
        inhibitLoginBtn2 = {},
        onLineOvertimeBtn1 = {},
        onLineOvertimeBtn2 = {},
        payBtn1 = {},
        onlineLimit = 10800,
        payLimintType = AccountGameModeEnum.PayHintType.NONE,
        payOnce = 100,
        payAmount = 400,
        onLineOvertime = 90,
        onLineTime = 0,
        inhibitLoginTimeCD = 0
      }
    }
  }
end

function AccountGameModeModel:SetSvrConfig(key, value, gameMode)
  if not key or not value then
    return
  end
  gameMode = gameMode or AccountGameModeClass:GetGameMode()
  if not self.data.svrConfig[gameMode] then
    self.data.svrConfig[gameMode] = {}
  end
  self.data.svrConfig[gameMode][key] = value
end

function AccountGameModeModel:SetShowCloseBtn(state)
  self.data.IsShowCloseBtn = state
end
