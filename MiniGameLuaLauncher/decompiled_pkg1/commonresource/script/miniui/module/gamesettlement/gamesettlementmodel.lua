local GameSettlementModel = Class("GameSettlementModel", ClassList.UIBaseModel)

function GameSettlementModel:Create(param)
  return ClassList.GameSettlementModel.new(param)
end

function GameSettlementModel:Init(param)
  self.super:Init(param)
end

function GameSettlementModel:Refresh()
  GetInst("GameSettlementGData"):InitAllPlayerData(self.define.fast_run_flag)
end

function GameSettlementModel:Reset()
  GetInst("GameSettlementGData"):Reset()
end
