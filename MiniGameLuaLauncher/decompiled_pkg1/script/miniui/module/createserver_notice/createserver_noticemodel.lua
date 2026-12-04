local CreateServer_noticeModel = Class("CreateServer_noticeModel", ClassList.UIBaseModel)

function CreateServer_noticeModel:Create(param)
  return ClassList.CreateServer_noticeModel.new(param)
end

function CreateServer_noticeModel:Init(param)
  self.super:Init(param)
end
