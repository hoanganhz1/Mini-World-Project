local InGameCastModel = Class("InGameCastModel", ClassList.UIBaseModel)

function InGameCastModel:Create(param)
  return ClassList.InGameCastModel.new(param)
end

function InGameCastModel:Init(param)
  self.super:Init(param)
  self.userInfo = nil
end

function InGameCastModel:SetuserInfo(data)
  self.userInfo = data
end

function InGameCastModel:GetuserInfo()
  return self.userInfo
end
