local MapRuleModel = Class("MapRuleModel", ClassList.UIBaseModel)

function MapRuleModel:Create(param)
  return ClassList.MapRuleModel.new(param)
end

function MapRuleModel:Init(param)
  self.data = {}
  self.define = param.define
end
