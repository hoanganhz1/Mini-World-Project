local ActivityDouluoModel = Class("ActivityDouluoModel")
local instance

function ActivityDouluoModel:GetInst()
  if instance == nil then
    instance = ClassList.ActivityDouluoModel.instance()
  end
  return instance
end

function ActivityDouluoModel:SetMainMsg(msg)
  self.mainMsg = msg
end

function ActivityDouluoModel:GetMainMsg()
  return self.mainMsg
end

function ActivityDouluoModel:SetPhoneNum(phone)
  self.phoneNum = phone
end

function ActivityDouluoModel:GetPhoneNum()
  return self.phoneNum
end
