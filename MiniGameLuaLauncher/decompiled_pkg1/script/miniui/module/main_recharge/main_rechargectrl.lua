local main_RechargeCtrl = Class("main_RechargeCtrl", ClassList.UIBaseCtrl)

function main_RechargeCtrl:Create(param)
  return ClassList.main_RechargeCtrl.new(param)
end

function main_RechargeCtrl:Init(param)
  self.super:Init(param)
  self.chargeName = nil
end

function main_RechargeCtrl:Start()
  self.super:Start()
  self.view:InitView()
end

function main_RechargeCtrl:Refresh()
  self.super:Refresh()
  local data
  if GetInst("UIManager"):GetCtrl("ShopRecharge") then
    data = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinListFromDef()
  else
    GetInst("UIManager"):Open("ShopRecharge")
    GetInst("UIManager"):Close("ShopRecharge")
    data = GetInst("UIManager"):GetCtrl("ShopRecharge"):GetMiniCoinListFromDef()
  end
  self.model:SetRechargeData(data)
  local num = #data
  self.view.widgets.list_recharge:setNumItems(num)
  self:Register()
end

function main_RechargeCtrl:Reset()
  self.super:Reset()
  self:UnRegister()
end

function main_RechargeCtrl:Register()
  self:RegisterEvent("GIE_PAY_RESULT")
end

function main_RechargeCtrl:UnRegister()
  self:UnRegisterEvent("GIE_PAY_RESULT")
end

function main_RechargeCtrl:FGUIHandleEvent(eventName)
  local node = GetInst("MiniUIManager"):GetUI("main_RechargeAutoGen")
  if not node and not node.ctrl then
    return
  end
  local self = node.ctrl
  if eventName == "GIE_PAY_RESULT" then
    local eventData = GameEventQue:getCurEvent()
    local result = eventData.body.paydata.result
    if self.chargeName then
      if result == 1 then
        standReportEvent("6001", "PROP_DETAILS", "Accomplish", "purchase_succeed", {
          standby1 = self.chargeName
        })
      else
        standReportEvent("6001", "PROP_DETAILS", "Accomplish", "purchase_failed", {
          standby1 = self.chargeName
        })
      end
      self.chargeName = nil
    end
  end
end

function main_RechargeCtrl:Frame3TitleBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_RechargeAutoGen", true)
end

function main_RechargeCtrl:List_rechargeClickItem(obj, context)
  threadpool:work(function()
    local item = tolua.cast(context:getData(), "miniui.GComponent")
    local tablist = tolua.cast(obj, "miniui.GList")
    local index = tablist:getChildIndex(item) + 1
    if index == 0 then
      return
    end
    self:BuyMiniCoin(index)
  end)
end

function main_RechargeCtrl:List_rechargeItemRenderer(comp, idx, obj)
  local data = self.model:GetRechargeData() or {}
  local itemData = data[idx + 1]
  self.view:ItemRenderer(obj, idx + 1, itemData)
end

function main_RechargeCtrl:RemoveListener(btn)
  if btn and btn.key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.key)
    btn.key = nil
  end
end

function main_RechargeCtrl:BuyMiniCoin(index)
  if AccountManager:getAccountData():isPaying() then
    ShowGameTips(GetS(534), 3)
    return
  end
  if 0 < index then
    local data = self.model:GetRechargeData() or {}
    local itemData = data[index]
    if not itemData then
      Log("main_RechargeCtrl itemData is nil")
      return
    end
    self:BuyMiniCoinTipsFrame_OnShow(itemData)
    standReportEvent("22", "SHOP_RECHARGE", "RechargeGear", "click", {
      standby1 = itemData.Num,
      standby2 = 0
    })
  end
end

function main_RechargeCtrl:BuyMiniCoinTipsFrame_OnShow(itemData)
  if not itemData then
    Log("main_RechargeCtrl BuyMiniCoinTipsFrame_OnShow itemData is nil")
    return
  end
  if ns_shop_config2 and ns_shop_config2.Recharge_Points_Apiids and itemData.Tag > 0 then
    local finder_ = "," .. GetClientInfo():getApiId() .. ","
    local ret = string.find("," .. ns_shop_config2.Recharge_Points_Apiids .. ",", finder_)
    if ret ~= nil then
      getglobal("BuyMiniCoinTipsFrame"):Show()
      SetItemIcon(getglobal("BuyMiniCoinTipsFrameIcon"), itemData.IconId)
      getglobal("BuyMiniCoinTipsFrameTitleText"):SetText(GetS(30178), 55, 54, 47)
    else
      self:PayMiniCoin(itemData)
    end
  else
    self:PayMiniCoin(itemData)
  end
end

function main_RechargeCtrl:PayMiniCoin(miniTab)
  local cost = miniTab.Cost
  self.chargeName = miniTab.Name
  ChargeMiniCoins(miniTab.Name, cost, miniTab.ID, miniTab.Num)
end
