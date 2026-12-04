local HomelandRankUpgradeModel = Class("HomelandRankUpgradeModel", ClassList.UIBaseModel)

function HomelandRankUpgradeModel:Create(param)
  return ClassList.HomelandRankUpgradeModel.new(param)
end

function HomelandRankUpgradeModel:Init()
  self.data.NextLevel = 2
end

function HomelandRankUpgradeModel:Reset()
end
