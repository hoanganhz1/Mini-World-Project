local CreateMonsterFramePageModel = Class("CreateMonsterFramePageModel", ClassList.UIBaseModel)

function CreateMonsterFramePageModel:Create(param)
  return ClassList.CreateMonsterFramePageModel.new(param)
end

function CreateMonsterFramePageModel:Init(param)
  self.super:Init(param)
end
