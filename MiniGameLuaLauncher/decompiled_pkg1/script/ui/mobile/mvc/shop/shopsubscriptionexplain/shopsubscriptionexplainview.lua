local ShopSubscriptionExplainView = Class("ShopSubscriptionExplainView", ClassList.UIBaseView)

function ShopSubscriptionExplainView:Create(param)
  return ClassList.ShopSubscriptionExplainView.new(param)
end

function ShopSubscriptionExplainView:Init()
  self:InitView()
end

function ShopSubscriptionExplainView:InitView()
  self.explainBg = getglobal("ShopSubscriptionExplainBkg")
  self.explain = getglobal("ShopSubscriptionExplainExplain")
  self.payinfo = getglobal("ShopSubscriptionExplainPayInfo")
  self.unsubscribe = getglobal("ShopSubscriptionExplainUnsubscribe")
  self.renew = getglobal("ShopSubscriptionExplainRenew")
  self.protocol = getglobal("ShopSubscriptionExplainRead")
  self.privacyPolicy = getglobal("ShopSubscriptionExplainPrivacyPolicy")
  self.payTypeFrame = getglobal("ShopSubscriptionExplainPayTypeFrame")
  self.payTypeText = getglobal("ShopSubscriptionExplainPayTypeFrameCurSelectedPayName")
  self.selectArrow = getglobal("ShopSubscriptionExplainPayTypeFrameDropDownArrow")
  self.selectList = getglobal("ShopSubscriptionExplainPayTypeFrameList")
  self.agreeSelect = getglobal("ShopSubscriptionExplainToggleSelect")
  self.productName = getglobal("ShopSubscriptionExplainGoodsContent")
  self.awradName = getglobal("ShopSubscriptionExplainAwardContent")
  self.payTypeTab = {}
  for i = 1, #self.define.payType do
    local itemData = {}
    local item = self:GetChild("Item" .. i, self.selectList)
    itemData.select = self:GetChild("Selected", item)
    itemData.name = self:GetChild("Name", item)
    itemData.name:SetText(self.define.payType[i].name)
    self.payTypeTab[i] = itemData
  end
  self.explain:SetText(GetS(70623), 224, 220, 202)
  self.payinfo:SetText(GetS(70626))
  self.unsubscribe:SetText(GetS(70627))
  self.renew:SetText(GetS(70628))
  self.protocol:SetText(GetS(70631))
  self.privacyPolicy:SetText(GetS(70630))
  self.selectArrow:Hide()
end

function ShopSubscriptionExplainView:ShowView(data, productContent)
  if data and next(data) then
    local minicoin = 0
    if data.bak_minib and data.free_minib then
      minicoin = data.bak_minib + data.free_minib
    end
    self.productName:SetText(productContent)
    self.awradName:SetText(GetS(70650, minicoin))
  end
  self.payTypeFrame:Hide()
  self.explainBg:SetSize(838, 590)
end

function ShopSubscriptionExplainView:ShowAgreeToggleStatus()
  if self.agreeSelect:IsShown() then
    self.agreeSelect:Hide()
    standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "AutomaticButton", "click", {button_state = 0})
  else
    self.agreeSelect:Show()
    standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "AutomaticButton", "click", {button_state = 1})
  end
end

function ShopSubscriptionExplainView:GetAgreeToggleStatus()
  return self.agreeSelect:IsShown()
end

function ShopSubscriptionExplainView:HideUI()
  self.agreeSelect:Hide()
  self.selectList:Hide()
  self.selectArrow:SetAngle(90)
end

function ShopSubscriptionExplainView:ShowPayTypeList()
  if self.selectList:IsShown() then
    self.selectList:Hide()
    self.selectArrow:SetAngle(90)
  else
    self.selectList:Show()
    self.selectArrow:SetAngle(270)
  end
end

function ShopSubscriptionExplainView:ShowCurPayType()
  self.payTypeText:SetText(self.define.payType[self.define.curPayType].name)
end

function ShopSubscriptionExplainView:ShowSelectPayType(id)
  self.define.curPayType = id
  for i = 1, #self.define.payType do
    if id == self.define.payType[i].index then
      self.payTypeTab[i].select:Show()
    else
      self.payTypeTab[i].select:Hide()
    end
  end
  self:ShowCurPayType()
end
