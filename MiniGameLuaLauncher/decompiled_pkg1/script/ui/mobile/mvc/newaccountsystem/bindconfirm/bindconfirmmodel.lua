local BindConfirmModel = Class("BindConfirmModel", ClassList.UIBaseModel)

function BindConfirmModel:Create(param)
  return ClassList.BindConfirmModel.new(param)
end

function BindConfirmModel:Init(param)
end

function BindConfirmModel:Reset()
end

function BindConfirmModel:SetIncomingParam(param)
  if not param then
    return
  end
  print("BindConfirmModel param", param)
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

function BindConfirmModel:GetShowType()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.ShowType
end

function BindConfirmModel:GetSrcType()
  local incomingData = self:GetIncomingParam() or {}
  return incomingData.SrcType
end

function BindConfirmModel:GetSureCallback()
  local incomingData = self:GetIncomingParam() or {}
  local SureCallback = incomingData.SureCallback
  if SureCallback and type(SureCallback) == "function" then
    return SureCallback
  end
  return nil
end

function BindConfirmModel:GetIncommonCallFunc()
  return self.data.incomingParam.cbFunc
end
