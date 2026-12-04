local MailDetailModel = Class("MailDetailModel", ClassList.UIBaseModel)

function MailDetailModel:Create(param)
  return ClassList.MailDetailModel.new(param)
end

function MailDetailModel:Init(param)
  self.super:Init(param)
end
