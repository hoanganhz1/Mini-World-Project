local WorldSettingModel = Class("WorldSettingModel", ClassList.UIBaseModel)

function WorldSettingModel:Create(param)
  return ClassList.WorldSettingModel.new(param)
end

function WorldSettingModel:Init(param)
  self.data = {}
  self.define = param.define
end
