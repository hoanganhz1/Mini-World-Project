local ShopRechargeGuideCtrl = Class("ShopRechargeGuideCtrl", ClassList.UIBaseCtrl)

function ShopRechargeGuideCtrl:Create(param)
  return ClassList.ShopRechargeGuideCtrl.new(param)
end

function ShopRechargeGuideCtrl:Init(param)
  self.define.miniCoinBoxMaxNum = 10
  self.define.haveSpecial = false
end

function ShopRechargeGuideCtrl:Start()
end

function ShopRechargeGuideCtrl:Refresh()
  local Special_rechageguide_apiids = ns_version.anti_addiction and ns_version.anti_addiction.Special_rechageguide_apiids
  if Special_rechageguide_apiids and type(Special_rechageguide_apiids) == "string" then
    local ret = string.find("," .. GetClientInfo():getApiId() .. ",", Special_rechageguide_apiids)
    if ret then
      self.define.haveSpecial = true
    end
  end
  self.view:Refresh(self.model:GetRechargeItemList(), self.model:GetMonthRechargeData())
end

function ShopRechargeGuideCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
end

function ShopRechargeGuideCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ShopRechargeGuideCtrl:ShopRechargeGuideSpRecharge()
end
