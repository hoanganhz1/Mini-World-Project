local MiniUIRetrieveAccountModel = Class("MiniUIRetrieveAccountModel", ClassList.UIBaseModel)

function MiniUIRetrieveAccountModel:Create(param)
  return ClassList.MiniUIRetrieveAccountModel.new(param)
end

function MiniUIRetrieveAccountModel:Init(param)
  self.data.Uin = 0
  self.data.saveData = {}
end

function MiniUIRetrieveAccountModel:SetIncomingParam(param)
  self.super:SetIncomingParam(param)
  self.incommingParam = deep_copy_table(param)
end

function MiniUIRetrieveAccountModel:GetOriginalIncomingParam()
  return self.incommingParam
end

function MiniUIRetrieveAccountModel:GetShowType()
  return self.data.ShowType
end

function MiniUIRetrieveAccountModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function MiniUIRetrieveAccountModel:GetValidateType()
  return self.data.ValidateType
end

function MiniUIRetrieveAccountModel:SetValidateType(validateType)
  if validateType and self.data.ValidateType ~= validateType then
    self.data.ValidateType = validateType
  end
end

function MiniUIRetrieveAccountModel:GetValidateResetUin_Email()
  return self.data.ValidateResetUin_Email
end

function MiniUIRetrieveAccountModel:SetValidateResetUin_Email(uin)
  if uin and self.data.ValidateResetUin_Email ~= uin then
    self.data.ValidateResetUin_Email = uin
  end
end

function MiniUIRetrieveAccountModel:GetValidateResetUin_Phone()
  return self.data.ValidateResetUin_Phone
end

function MiniUIRetrieveAccountModel:SetValidateResetUin_Phone(uin)
  if uin and self.data.ValidateResetUin_Phone ~= uin then
    self.data.ValidateResetUin_Phone = uin
  end
end

function MiniUIRetrieveAccountModel:SetUin(uin)
  self.data.uin = uin
end

function MiniUIRetrieveAccountModel:GetUin(uin)
  if self.data.Uin == 0 then
    self.data.Uin = AccountManager:getUin()
  end
  return self.data.Uin
end

function MiniUIRetrieveAccountModel:SetSaveData(data)
  if data then
    self.data.saveData = data
  end
end

function MiniUIRetrieveAccountModel:GetSaveData()
  return self.data.saveData
end

function MiniUIRetrieveAccountModel:SetPassWord(paswd)
  self.data.password = paswd
end

function MiniUIRetrieveAccountModel:GetPassword()
  return self.data.password
end
