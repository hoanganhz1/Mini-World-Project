local NewBPLevelUpModel = Class("NewBPLevelUpModel", ClassList.UIBaseModel)

function NewBPLevelUpModel:Create(param)
  return ClassList.NewBPLevelUpModel.new(param)
end

function NewBPLevelUpModel:Init(param)
  self.data.Level = 0
end

function NewBPLevelUpModel:getLevel()
  return self.data.Level
end

function NewBPLevelUpModel:Refresh()
  self.data.Level = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
end
