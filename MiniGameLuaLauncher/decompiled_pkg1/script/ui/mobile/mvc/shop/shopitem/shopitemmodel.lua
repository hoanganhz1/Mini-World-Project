local ShopItemModel = Class("ShopItemModel", ClassList.UIBaseModel)

function ShopItemModel:Create(param)
  return ClassList.ShopItemModel.new(param)
end

function ShopItemModel:Init()
  self.data.propList = {}
  self.data.BuyItemIndex = 0
  self:LoadPropList()
end

function ShopItemModel:LoadPropList()
  local ShieldItemList = {
    24601,
    12751,
    12752,
    12856,
    10023,
    10025
  }
  
  function CheckIsShield(id)
    for i = 1, #ShieldItemList do
      if ShieldItemList[i] == id then
        return true
      end
    end
    return false
  end
  
  self.data.propList = {}
  local num = DefMgr:getStorePropNum()
  for i = 1, num do
    local propDef = DefMgr:getStorePropByIndex(i - 1)
    local alreadyNum = AccountManager:getAccountData():getAlreadyBuyNum(propDef.PurchaseLimitID)
    if propDef and (propDef.PurchaseLimitID <= 0 or alreadyNum < propDef.BuyNum) and propDef.ID and not CheckIsShield(propDef.ID) then
      table.insert(self.data.propList, propDef)
    end
  end
end

function ShopItemModel:PropList()
  return self.data.propList
end

function ShopItemModel:PropDef(index)
  if self.data.propList[index] then
    return self.data.propList[index]
  else
    return nil
  end
end

function ShopItemModel:GetBuyItemIndex()
  return self.data.BuyItemIndex
end

function ShopItemModel:SetBuyItemIndex(index)
  self.data.BuyItemIndex = index
end
