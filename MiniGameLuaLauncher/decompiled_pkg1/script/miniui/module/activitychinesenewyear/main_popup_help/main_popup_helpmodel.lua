local main_popup_helpModel = Class("main_popup_helpModel", ClassList.UIBaseModel)

function main_popup_helpModel:Create(param)
  return ClassList.main_popup_helpModel.new(param)
end

function main_popup_helpModel:Init(param)
  self.super:Init(param)
end
