local BirthdayPartyLetterModel = Class("BirthdayPartyLetterModel", ClassList.UIBaseModel)

function BirthdayPartyLetterModel:Create(params)
  return ClassList.BirthdayPartyLetterModel.new(params)
end

function BirthdayPartyLetterModel:Init(param)
  self.super:Init(param)
  print("=======BirthdayPartyLetterModel:Init()=======")
  self.data.letterCfg = {}
  self.data.playerData = {}
  self.data.curModelViewAngle = 0
  self.data.selectResult = {
    month = 0,
    day = 0,
    dress = 1
  }
  self.data.selectResultCallback = nil
  self.data.selectConstellationCallback = nil
  self.data.refreshIconCallback = nil
  self.data.from = nil
end

function BirthdayPartyLetterModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.data.selectResultCallback = param.selectResultCallback or function()
  end
  self.data.selectConstellationCallback = param.selectConstellationCallback or function()
  end
  self.data.refreshIconCallback = param.refreshIconCallback or function()
  end
  self.data.letterCfg = param.cfg or {}
  self.data.from = param.from
  self:RefreshPlayerData(param.result or {})
  self:ResetData()
end

function BirthdayPartyLetterModel:RefreshPlayerData(datas)
  self.data.playerData = datas or {}
  if self.data.playerData.IsJoin and self.data.playerData.birthMon and self.data.playerData.birthMon > 0 and self.data.playerData.birthDay and 0 < self.data.playerData.birthDay then
    self.data.selectResult.month = self.data.playerData.birthMon
    self.data.selectResult.day = self.data.playerData.birthDay
  end
end

function BirthdayPartyLetterModel:ResetData()
  self.data.selectResult = {
    month = 0,
    day = 0,
    dress = 1
  }
end

function BirthdayPartyLetterModel:GetLetterCfg()
  return self.data.letterCfg
end

function BirthdayPartyLetterModel:GetPlayerData()
  return self.data.playerData
end

function BirthdayPartyLetterModel:SetSelectResult(key, value)
  self.data.selectResult[key] = value
end

function BirthdayPartyLetterModel:GetSelectResult()
  return self.data.selectResult
end

function BirthdayPartyLetterModel:GetSelectResultCallback()
  return self.data.selectResultCallback
end

function BirthdayPartyLetterModel:GetSelectConstellationCallback()
  return self.data.selectConstellationCallback
end

function BirthdayPartyLetterModel:GetRefreshIconCallback()
  return self.data.refreshIconCallback
end

function BirthdayPartyLetterModel:GetSelectDressCfg()
  local dressIndex = self.data.selectResult.dress
  local skinCfgs = self.data.letterCfg.show_skin or {}
  if skinCfgs[dressIndex] then
    return skinCfgs[dressIndex]
  end
  return {}
end

function BirthdayPartyLetterModel:CheckSelectValid()
  local bValid = false
  if self.data.selectResult.month > 0 and 0 < self.data.selectResult.day then
    bValid = true
  end
  return bValid
end

function BirthdayPartyLetterModel:SetModleViewAngle(angle)
  self.data.curModelViewAngle = angle
end

function BirthdayPartyLetterModel:GetModleViewAngle()
  return self.data.curModelViewAngle
end

function BirthdayPartyLetterModel:GetFrom()
  return self.data.from
end
