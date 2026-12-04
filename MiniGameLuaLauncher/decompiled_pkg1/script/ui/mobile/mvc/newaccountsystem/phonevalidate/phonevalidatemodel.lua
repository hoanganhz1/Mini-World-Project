local PhoneValidateModel = Class("PhoneValidateModel", ClassList.UIBaseModel)

function PhoneValidateModel:Create(param)
  return ClassList.PhoneValidateModel.new(param)
end

function PhoneValidateModel:Init(param)
  self.data.ShowType = self.define.ShowType.Phone
  self.data.ValidateType = self.define.ValidateType.Forget
  self:Reset()
end

function PhoneValidateModel:Reset()
  self.data.ValidateResetUin_Email = 0
  self.data.ValidateResetUin_Phone = 0
end

function PhoneValidateModel:GetShowType()
  return self.data.ShowType
end

function PhoneValidateModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function PhoneValidateModel:GetValidateType()
  return self.data.ValidateType
end

function PhoneValidateModel:SetValidateType(validateType)
  if validateType and self.data.ValidateType ~= validateType then
    self.data.ValidateType = validateType
  end
end

function PhoneValidateModel:GetValidateResetUin_Email()
  return self.data.ValidateResetUin_Email
end

function PhoneValidateModel:SetValidateResetUin_Email(uin)
  if uin and self.data.ValidateResetUin_Email ~= uin then
    self.data.ValidateResetUin_Email = uin
  end
end

function PhoneValidateModel:GetValidateResetUin_Phone()
  return self.data.ValidateResetUin_Phone
end

function PhoneValidateModel:SetValidateResetUin_Phone(uin)
  if uin and self.data.ValidateResetUin_Phone ~= uin then
    self.data.ValidateResetUin_Phone = uin
  end
end
