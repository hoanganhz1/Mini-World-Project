local Exchange_ShopModel = Class("Exchange_ShopModel", ClassList.UIBaseModel)

function Exchange_ShopModel:Create(param)
  return ClassList.Exchange_ShopModel.new(param)
end

function Exchange_ShopModel:Init(param)
  self.super:Init(param)
  self.data.CheapList = {}
  self.data.ExpensiveList = {}
  self.data.FragmentShopList = {}
end

function Exchange_ShopModel:LoadExchangeList()
  if ns_business_config.gift_mall then
    local mallData = ns_business_config.gift_mall.welfare_lottery_exchange
    if mallData and next(mallData) ~= nil then
      self:ManageExchangeData(mallData)
    end
  end
end

function Exchange_ShopModel:GetExchangeData(exchangeType)
  if exchangeType == self.define.ChangeType.cheap then
    return self.data.CheapList
  elseif exchangeType == self.define.ChangeType.expensive then
    return self.data.ExpensiveList
  elseif exchangeType == self.define.ChangeType.fragment then
    return self.data.FragmentShopList
  end
end

function Exchange_ShopModel:ManageExchangeData(mallData)
  self.data.CheapList = {}
  self.data.ExpensiveList = {}
  for index, value in ipairs(mallData or {}) do
    if value.type == self.define.ChangeType.cheap then
      table.insert(self.data.CheapList, value)
    elseif value.type == self.define.ChangeType.expensive then
      table.insert(self.data.ExpensiveList, value)
    elseif value.type == self.define.ChangeType.fragment then
      table.insert(self.data.FragmentShopList, value)
    end
  end
  table.sort(self.data.CheapList, function(a, b)
    return a.index < b.index
  end)
  table.sort(self.data.ExpensiveList, function(a, b)
    return a.index < b.index
  end)
  table.sort(self.data.FragmentShopList, function(a, b)
    return a.index < b.index
  end)
end

function Exchange_ShopModel:GetExchangeItemId(exchangeType)
  local itemId = 0
  if exchangeType == self.define.ChangeType.cheap then
    for key, value in pairs(self.data.CheapList) do
      itemId = value.costid
      break
    end
  elseif exchangeType == self.define.ChangeType.expensive then
    for key, value in pairs(self.data.ExpensiveList) do
      itemId = value.costid
      break
    end
  elseif exchangeType == self.define.ChangeType.fragment then
    for key, value in pairs(self.data.FragmentShopList) do
      itemId = value.costid
      break
    end
  end
  return itemId
end
