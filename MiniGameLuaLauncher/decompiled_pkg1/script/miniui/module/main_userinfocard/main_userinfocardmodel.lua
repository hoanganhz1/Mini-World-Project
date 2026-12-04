local main_userinfocardModel = Class("main_userinfocardModel", ClassList.UIBaseModel)

function main_userinfocardModel:Create(param)
  return ClassList.main_userinfocardModel.new(param)
end

function main_userinfocardModel:Init(param)
  self.super:Init(param)
end
