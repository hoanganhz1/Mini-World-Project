local MiniUIUpgradeModel = Class("MiniUIUpgradeModel")

function MiniUIUpgradeModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function MiniUIUpgradeModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUIUpgradeModel:getIncomingParam()
  return self.data.incomingParam
end
