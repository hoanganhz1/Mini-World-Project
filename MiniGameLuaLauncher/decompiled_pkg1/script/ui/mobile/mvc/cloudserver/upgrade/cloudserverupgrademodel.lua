local CloudServerUpgradeModel = Class("CloudServerUpgradeModel", ClassList.UIBaseModel)

function CloudServerUpgradeModel:Create(param)
  return ClassList.CloudServerUpgradeModel.new(param)
end

function CloudServerUpgradeModel:Init()
  self.data.IsAgreed = false
  self.data.IsAutoFee = false
  self.data.UpgradeDays = 1
  self.data.UpgradeLevel = 1
  self.data.UpgradeLevelCost = 0
  self.data.UpgradeDaysCost = 0
end
