local MiniUIHomelandUpgradeDetailModel = Class("MiniUIHomelandUpgradeDetailModel")

function MiniUIHomelandUpgradeDetailModel:init(pagram)
  self.data = {}
  self.data.param = pagram
  self.data.itemListData = nil
  self.data.materialListData = nil
end

function MiniUIHomelandUpgradeDetailModel:GetIncomingParam()
  return self.data.param
end
