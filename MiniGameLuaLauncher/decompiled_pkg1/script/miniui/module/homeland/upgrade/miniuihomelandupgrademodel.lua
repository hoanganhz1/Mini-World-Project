local MiniUIHomelandUpgradeModel = Class("MiniUIHomelandUpgradeModel")

function MiniUIHomelandUpgradeModel:init(pagram)
  self.data = {}
  self.data.param = pagram
  self.data.itemListData = nil
  self.data.materialListData = nil
end

function MiniUIHomelandUpgradeModel:GetIncomingParam()
  return self.data.param
end
