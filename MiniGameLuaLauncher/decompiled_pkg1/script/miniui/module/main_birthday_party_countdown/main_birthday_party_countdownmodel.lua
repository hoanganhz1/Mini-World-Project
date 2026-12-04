local main_birthday_party_countdownModel = Class("main_birthday_party_countdownModel", ClassList.UIBaseModel)

function main_birthday_party_countdownModel:Create(param)
  return ClassList.main_birthday_party_countdownModel.new(param)
end

function main_birthday_party_countdownModel:Init(param)
  self.super:Init(param)
end

function main_birthday_party_countdownModel:GetSubscribeKey()
  return "BIRTHDAY_PARTY_COUNT_DOWN"
end

function main_birthday_party_countdownModel:GetSubscribeStatus()
  return getkv(self:GetSubscribeKey()) or 0
end

function main_birthday_party_countdownModel:SetSubscribeStatus(status)
  setkv(self:GetSubscribeKey(), status)
end

function main_birthday_party_countdownModel:GetSubscribeEndTimeKey()
  return "BIRTHDAY_PARTY_COUNT_DOWN_ENDTIME"
end

function main_birthday_party_countdownModel:GetSubscribeEndTime()
  return getkv(self:GetSubscribeEndTimeKey())
end

function main_birthday_party_countdownModel:SetSubscribeEndTime(endTime)
  setkv(self:GetSubscribeEndTimeKey(), endTime)
end

return main_birthday_party_countdownModel
