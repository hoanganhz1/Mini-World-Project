local gashaponCheapModel = Class("gashaponCheapModel", ClassList.UIBaseModel)

function gashaponCheapModel:Create(param)
  return ClassList.gashaponCheapModel.new(param)
end

function gashaponCheapModel:Init(param)
  self.super:Init(param)
  self.btn_price_type = {
    self.define.Price.free,
    self.define.Price.gold
  }
  self.rewards_config = {}
  self.lottery_info = {}
end

function gashaponCheapModel:SetLotteryInfo(data)
  self.lottery_info = data
end

function gashaponCheapModel:GetLotteryInfo()
  return self.lottery_info
end

function gashaponCheapModel:GetLotteryCount(lottery)
  local num = 0
  if lottery == self.define.Lottery.dreamLottery then
    num = AccountManager:getAccountData():getAccountItemNum(self.define.ID.dreamId)
  elseif lottery == self.define.Lottery.starLottery then
    num = AccountManager:getAccountData():getAccountItemNum(self.define.ID.starId)
  end
  return num
end

function gashaponCheapModel:SetLotteryBtnState(btn_type, btn_price_type)
  self.btn_price_type[btn_type] = btn_price_type
end

function gashaponCheapModel:GetLotteryBtnState(btn_type)
  return self.btn_price_type[btn_type]
end

function gashaponCheapModel:GetLotteryBuyId(view_type, btn_type)
  local btn_price_type = self.btn_price_type[btn_type]
  local buy_id_list = {
    {
      {
        1,
        2,
        3,
        4
      },
      {5, 6}
    },
    {
      {11, 12},
      {13, 14}
    }
  }
  local buy_id = 1
  buy_id = buy_id_list[view_type][btn_type][btn_price_type] or 1
  return buy_id
end

function gashaponCheapModel:SetRewardsConfig(rewards_config)
  self.rewards_config = rewards_config
end

function gashaponCheapModel:GetRewardsConfig()
  return self.rewards_config
end

function gashaponCheapModel:GetLotteryPrice(view_type, btn_type)
  local index_list = {}
  index_list[1] = {2, 6}
  index_list[2] = {12, 14}
  local price = 0
  local data_list = {}
  local index = index_list[view_type][btn_type]
  for k, v in pairs(welfare_lottery_mall) do
    if v.buy_id == index then
      price = v.price or 0
      break
    end
  end
  return price
end
