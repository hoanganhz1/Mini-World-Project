local ShopMoneyPay = Class("ShopMoneyPay")
local instance

function ShopMoneyPay:GetInst()
  if instance == nil then
    instance = ClassList.ShopMoneyPay.instance()
  end
  return instance
end

function ShopMoneyPay:Init()
end

function ShopMoneyPay:MoneyPay(orderId, tradeId, amount, itemId, buyType, payType)
  if AccountManager:getAccountData():isPaying() then
    ShowGameTips(GetS(534), 3)
    return
  end
  local apiId = GetClientInfo():getApiId()
  local payItemName = ""
  local itemDef = ItemDefCsv:get(itemId)
  if itemDef then
    payItemName = itemDef.Name
  end
  if apiId == 126 then
  elseif apiId == 122 then
  elseif apiId == 102 then
  elseif apiId == 402 then
  end
  self:SdkPay(orderId, payItemName, amount, tradeId, payType, itemId, buyType)
end

function ShopMoneyPay:GetExtendParams()
  local apiId = GetClientInfo():getApiId()
  local ext = {ApiID = apiId}
  if apiId == 21 or apiId == 47 then
    local Prepay_id = SdkManager:setPayExtendParamsToSdk(0)
    local Signature = SdkManager:setPayExtendParamsToSdk(1)
    local strext = SdkManager:setPayExtendParamsToSdk(2)
    ext = {
      Prepay_id = Prepay_id,
      Signature = Signature,
      strext = strext,
      ApiID = apiId
    }
  else
    local Prepay_id, Signature, strext, b
    b, Prepay_id, Signature, strext = GetClientInfo():setPayExtendParamsByQQ(Prepay_id, Signature, strext)
    MiniLog("ShopMoneyPay ", b, Prepay_id)
    if b then
      ext = {
        Prepay_id = Prepay_id,
        Signature = Signature,
        strext = strext,
        ApiID = apiId
      }
    end
  end
  return ext
end

function ShopMoneyPay:SdkPay(orderId, payItemName, amount, tradeId, payType, itemId, buyType)
  print("ShopMoneySDKPay", orderId, payItemName, amount, tradeId, payType, itemId, buyType)
  if not AccountManager:isLogin() then
    ShowGameTips(GetS(1073), 3)
    return
  end
  local ext = self:GetPayExtendParams()
  print("merci ext ", ext)
  AccountManager:getAccountData():setPayExtendParamsToServer(0, ext.Prepay_id or "")
  AccountManager:getAccountData():setPayExtendParamsToServer(1, ext.Signature or "")
  AccountManager:getAccountData():setPayExtendParamsToServer(2, ext.strext or "")
  local _, sId = pcall(JSON.encode, JSON, {
    uin = AccountManager:getUin(),
    env = GetIWorldConfig():getGameData("game_env"),
    type = buyType,
    id = itemId,
    ts = os.time()
  })
  print("ShopMoneySDKPay sId = " .. sId)
  SdkManager:payToNew2(orderId, payItemName, amount, tradeId, payType, sId)
  self:ListenersPayResult(buyType)
end

function ShopMoneyPay:ListenersPayResult(buyType)
  if buyType == g_enum_payType.vip then
    GetInst("MembersSysMgr"):UpdateMemberData()
  end
end

function ShopMoneyPay:GetPayExtendParams()
  return self.payExtendParams
end

function ShopMoneyPay:SetPayExtendParams(val)
  self.payExtendParams = val or {}
end
