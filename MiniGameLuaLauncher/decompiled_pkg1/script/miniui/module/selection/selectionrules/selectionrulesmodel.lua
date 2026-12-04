local selectionRulesModel = Class("selectionRulesModel", ClassList.UIBaseModel)

function selectionRulesModel:Create(param)
  return ClassList.selectionRulesModel.new(param)
end

function selectionRulesModel:Init(param)
  self.arrRules = {}
end

function selectionRulesModel:SetRules(arr)
  self.arrRules = arr
end

function selectionRulesModel:GetRules()
  return self.arrRules
end
