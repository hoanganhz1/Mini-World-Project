local NewBattlePassExchangeModel = Class("NewBattlePassExchangeModel", ClassList.UIBaseModel)

function NewBattlePassExchangeModel:Create(param)
  return ClassList.NewBattlePassExchangeModel.new(param)
end

function NewBattlePassExchangeModel:Init(param)
end

function NewBattlePassExchangeModel:Refresh()
  self.data.SelectRewardInfo = nil
  local curSeasonId = GetInst("NewBattlePassDataManager"):GetCurSeasonId()
  local exchangeData = GetInst("NewBattlePassDataManager"):GetBPConfShop()
  local tbl = {}
  for k, v in ipairs(exchangeData) do
    if v.SeasonId == curSeasonId then
      tbl[#tbl + 1] = v
    end
  end
  self.data.ExchangeData = tbl
end

function NewBattlePassExchangeModel:SetSelectRewardInfo(index, cell)
  self.data.SelectRewardInfo = {index = index, cell = cell}
end

function NewBattlePassExchangeModel:GetSelectRewardInfo()
  return self.data.SelectRewardInfo
end

function NewBattlePassExchangeModel:GetExchangeData()
  return self.data.ExchangeData
end
