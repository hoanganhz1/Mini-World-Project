local MapRulePlayerArchiveModel = Class("MapRulePlayerArchiveModel", ClassList.UIBaseModel)

function MapRulePlayerArchiveModel:Create(param)
  return ClassList.MapRulePlayerArchiveModel.new(param)
end

function MapRulePlayerArchiveModel:Init()
  self.data.allGridState = {}
end

function MapRulePlayerArchiveModel:GetAllGridState()
  return self.data.allGridState
end

function MapRulePlayerArchiveModel:InitAllGridState()
  for i, value1 in ipairs(self.define.archiveType) do
    for j, value2 in ipairs(self.define.archiveType[i].optionTypes) do
      table.insert(self.data.allGridState, {type = value2, selectState = true})
    end
  end
end

function MapRulePlayerArchiveModel:SetGridState(index, selectState)
  self.data.allGridState[index].selectState = selectState
end

function MapRulePlayerArchiveModel:GetGridState(index)
  return self.data.allGridState[index].selectState
end
