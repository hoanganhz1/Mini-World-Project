local PhoneBindModel = Class("PhoneBindModel", ClassList.UIBaseModel)

function PhoneBindModel:Create(param)
  return ClassList.PhoneBindModel.new(param)
end

function PhoneBindModel:Init(param)
  self.data.ShowType = self.define.ShowType.Phone
  self.data.BindType = self.define.BindType.forget
  self:Reset()
end

function PhoneBindModel:Reset()
  self.data.Uin_Email = 0
  self.data.Uin_Phone = 0
end

function PhoneBindModel:SetIncomingParam(param)
  if not param then
    return
  end
  print("PhoneBindModel param", param)
  local isTb = self.data.incomingParam and type(self.data.incomingParam) == "table"
  if not param.keep or not isTb then
    self.data.incomingParam = param
  else
    for k, v in pairs(param) do
      self.data.incomingParam[k] = v
    end
  end
  print("self.data.incomingParam", param)
end

function PhoneBindModel:GetShowType()
  return self.data.ShowType
end

function PhoneBindModel:SetShowType(showType)
  if showType and self.data.ShowType ~= showType then
    self.data.ShowType = showType
  end
end

function PhoneBindModel:GetBindType()
  return self.data.BindType
end

function PhoneBindModel:SetBindType(bindType)
  if bindType and self.data.BindType ~= bindType then
    self.data.BindType = bindType
  end
end

function PhoneBindModel:SetBindCallback(cb)
  if cb then
    self.data.callback = cb
  end
end

function PhoneBindModel:GetBindCallback()
  return self.data.callback
end

function PhoneBindModel:IsChangeBind()
  return self:GetChangeUnBindCallback() or self:GetChangeBindOldVercode()
end

function PhoneBindModel:GetChangeUnBindCallback()
  local incomingData = self:GetIncomingParam() or {}
  local callback = incomingData.ChangeUnBindCallback
  if callback and type(callback) == "function" then
    return callback
  end
  return nil
end

function PhoneBindModel:GetChangeBindOldVercode()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.ChangeBindOldVercode
end

function PhoneBindModel:GetChangeBindPhoneEmail()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.PhoneEmail
end

function PhoneBindModel:IsBindPhoneEnd()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.End
end

function PhoneBindModel:GetFallbackStep()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.fallbackStep
end
