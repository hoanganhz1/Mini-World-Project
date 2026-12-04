local SwitchAccountUIModel = Class("SwitchAccountUIModel", ClassList.UIBaseModel)

function SwitchAccountUIModel:Create(param)
  return ClassList.SwitchAccountUIModel.new(param)
end

function SwitchAccountUIModel:Init()
  self.data.lastLoginAccountRecord = {}
  self.data.accountHistory = {}
  self.data.curSelectedAccountRecord = {}
  self.data.alreadyLoadUin = nil
end

function SwitchAccountUIModel:_checkSameAccount(uin)
  SrcHistory = AccountManager:uin_history()
  for key1, oreVar in ipairs(SrcHistory.history) do
    if (uin == oreVar.Uin or uin == getLongUin(oreVar.Uin) or uin == getShortUin(oreVar.Uin)) and oreVar.NickName ~= "" then
      return true
    end
  end
  return false
end

function SwitchAccountUIModel:GetAccountHistory(bRefresh)
  if not bRefresh and self.data.alreadyLoadUin and self.data.alreadyLoadUin == AccountManager:getUin() then
    return self.data.accountHistory, self.data.lastLoginAccountRecord
  end
  self.data.lastLoginAccountRecord = {}
  self.data.accountHistory = {}
  if AccountManager and AccountManager.uin_history then
    local SrcHistory = AccountManager:uin_history()
    if SrcHistory and next(SrcHistory) then
      self.data.lastLoginAccountRecord = SrcHistory.last_login
      self.data.lastLoginAccountRecord.Uin = self.data.lastLoginAccountRecord.Uin
      if SrcHistory.history and next(SrcHistory.history) then
        for key, value in pairs(SrcHistory.history) do
          local history_item = {uin = key, data = value}
          if history_item.data and history_item.data.Uin then
            history_item.data.Uin = history_item.data.Uin
          end
          table.insert(self.data.accountHistory, history_item)
        end
      end
    end
  end
  self.data.lastLoginAccountRecord.Uin = self.data.lastLoginAccountRecord.Uin
  self.data.alreadyLoadUin = AccountManager:getUin()
  print("alreadyLoadUin setUin = ", self.data.alreadyLoadUin)
  return self.data.accountHistory, self.data.lastLoginAccountRecord
end

function SwitchAccountUIModel:RemoveAccountHistoryByUin(uin)
  local env = get_game_env()
  if env == 10 then
    if not NewLoginSystem_CheckEmailValid(tostring(uin)) and not NewLoginSystem_CheckMinihaoValid(tostring(uin)) then
      ShowGameTips(GetS(6561), 3)
      return false
    end
  elseif NewLoginSystem_CheckMinihaoValid(tostring(uin)) then
    uin = getLongUin(uin)
  else
    ShowGameTips(GetS(6561), 3)
    return false
  end
  if AccountManager and AccountManager.del_uin_history then
    AccountManager:del_uin_history(uin)
    AccountManager:del_uin_history(getShortUin(uin))
    AccountManager:del_uin_history(getLongUin(uin))
  end
  if Save_NewWgame_deleteAccountRecord then
    Save_NewWgame_deleteAccountRecord(uin)
  end
  return true
end

function SwitchAccountUIModel:SetCurSelectedAccountRecord(selectedRecord)
  self.data.curSelectedAccountRecord = selectedRecord
end

function SwitchAccountUIModel:GetCurSelectedAccountRecord()
  return self.data.curSelectedAccountRecord
end
