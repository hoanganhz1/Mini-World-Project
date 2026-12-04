local DisplaySettingModel = Class("DisplaySettingModel", ClassList.UIBaseModel)

function DisplaySettingModel:Create(param)
  return ClassList.DisplaySettingModel.new(param)
end

function DisplaySettingModel:Init(param)
  self.data = {}
  self.define = param.define
end
