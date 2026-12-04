local CSVersionUpgradeModel = Class("CSVersionUpgradeModel", ClassList.UIBaseModel)

function CSVersionUpgradeModel:Create(param)
  return ClassList.CSVersionUpgradeModel.new(param)
end

function CSVersionUpgradeModel:Init()
  self.data.LatestVersion = ""
  self.data.SelectedRoom = {}
end
