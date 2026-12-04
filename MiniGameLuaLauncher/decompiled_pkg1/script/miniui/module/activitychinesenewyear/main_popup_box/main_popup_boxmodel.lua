local main_popup_boxModel = Class("main_popup_boxModel", ClassList.UIBaseModel)

function main_popup_boxModel:Create(param)
  return ClassList.main_popup_boxModel.new(param)
end

function main_popup_boxModel:Init(param)
  self.super:Init(param)
end
