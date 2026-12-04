local CommonTipsModel = Class("CommonTipsModel", ClassList.UIBaseModel)

function CommonTipsModel:Create(param)
  return ClassList.CommonTipsModel.new(param)
end

function CommonTipsModel:Init(param)
  self.super:Init(param)
end

function CommonTipsModel:SetIncomingParam(param)
  self.titleText = param.titleText
  self.btnText = param.btnText
  self.cb = param.cb
  self.time = param.time or 5
end

function CommonTipsModel:GetTitleText()
  return self.titleText
end

function CommonTipsModel:GetBtnText()
  return self.btnText
end

function CommonTipsModel:GetCallBack()
  return self.cb
end

function CommonTipsModel:GetTime()
  return self.time
end
