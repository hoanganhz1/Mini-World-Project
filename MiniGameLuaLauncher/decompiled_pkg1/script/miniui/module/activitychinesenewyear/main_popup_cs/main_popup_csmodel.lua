local main_popup_csModel = Class("main_popup_csModel", ClassList.UIBaseModel)

function main_popup_csModel:Create(param)
  return ClassList.main_popup_csModel.new(param)
end

function main_popup_csModel:Init(param)
  self.super:Init(param)
end
