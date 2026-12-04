local commonInputModel = Class("commonInputModel", ClassList.UIBaseModel)

function commonInputModel:Create(param)
  return ClassList.commonInputModel.new(param)
end

function commonInputModel:Init(param)
  self.super:Init(param)
end

function commonInputModel:SetIncomingParam(param)
  param = param or {}
  self.data.prompt = param.prompt or GetS(1030031)
  self.data.oldText = param.oldText
  self.data.callBack = param.callBack
  self.data.notFocus = param.notFocus
  self.data.maxCharLen = param.maxCharLen or 24
  self.data.chineseCount = param.chineseCount or 3
  self.data.isNeedEmpty = param.isNeedEmpty
  self.data.emptyTips = param.emptyTips
end
