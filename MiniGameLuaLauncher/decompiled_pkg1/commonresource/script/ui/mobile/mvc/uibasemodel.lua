local UIBaseModel = Class("UIBaseModel")

function UIBaseModel:Create(param)
  return ClassList.UIBaseModel.new(param)
end

function UIBaseModel:Init(param)
  self.data = {}
  self.define = param.define
  self.operateUI = 0
end

function UIBaseModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function UIBaseModel:GetIncomingParam()
  return self.data.incomingParam
end

function UIBaseModel:Get()
  return self.data
end

function UIBaseModel:GetByKey(key)
  return self.data[key]
end

function UIBaseModel:SetByKey(key, data)
  self.data[key] = data
end

function UIBaseModel:IncreaseOperateUI()
  if self.operateUI == 0 then
    self.operateUI = self.operateUI + 1
  end
end

function UIBaseModel:DecreaseOperateUI()
  if self.operateUI == 1 then
    self.operateUI = self.operateUI - 1
  end
end

function UIBaseModel:GetOperateUI()
  return self.operateUI
end
