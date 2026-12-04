local ShopMountsManager = Class("ShopMountsManager")
local instance

function ShopMountsManager:GetInst()
  if instance == nil then
    instance = ClassList.ShopMountsManager.instance()
  end
  return instance
end

function ShopMountsManager:Init()
end

function ShopMountsManager:Init()
end

function ShopMountsManager:GetMountsFragmentNum(itmeID)
  local fragmentNum = 0
  if if_show_fragment_convert() then
    fragmentNum = AccountManager:getAccountData():getRiderFragmentNum(itmeID) or 0
  else
    fragmentNum = AccountManager:getAccountData():getAccountItemNum(itmeID) or 0
  end
  return fragmentNum
end
