local MailTipsModel = Class("MailTipsModel", ClassList.UIBaseModel)

function MailTipsModel:Create(param)
  return ClassList.MailTipsModel.new(param)
end

function MailTipsModel:Init(param)
  self.super:Init(param)
end
