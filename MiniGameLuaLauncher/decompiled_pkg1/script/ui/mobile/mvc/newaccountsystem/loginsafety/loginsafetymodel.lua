local LoginSafetyModel = Class("LoginSafetyModel", ClassList.UIBaseModel)

function LoginSafetyModel:Create(param)
  return ClassList.LoginSafetyModel.new(param)
end

function LoginSafetyModel:Init(param)
  self:Reset()
end

function LoginSafetyModel:Reset()
  self.data.Uin_Email = 0
  self.data.Uin_Phone = 0
  self.data.ShowType = self.define.ShowType.Phone
  self.data.SafetyType = self.define.SafetyType.Safety
end

function LoginSafetyModel:GetShowType()
  return self.data.ShowType
end

function LoginSafetyModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function LoginSafetyModel:GetSafetyType()
  return self.data.SafetyType
end

function LoginSafetyModel:SetSafetyType(SafetyType)
  if SafetyType and self.data.SafetyType ~= SafetyType then
    self.data.SafetyType = SafetyType
  end
end

function LoginSafetyModel:GetUin_Email()
  return self.data.Uin_Email
end

function LoginSafetyModel:SetUin_Email(uin)
  if uin and self.data.Uin_Email ~= uin then
    self.data.Uin_Email = uin
  end
end

function LoginSafetyModel:GetUin_Phone()
  return self.data.Uin_Phone
end

function LoginSafetyModel:SetUin_Phone(uin)
  if uin and self.data.Uin_Phone ~= uin then
    self.data.Uin_Phone = uin
  end
end
