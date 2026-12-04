local ShopSubscriptionExplainCtrl = Class("ShopSubscriptionExplainCtrl", ClassList.UIBaseCtrl)

function ShopSubscriptionExplainCtrl:Create(param)
  return ClassList.ShopSubscriptionExplainCtrl.new(param)
end

function ShopSubscriptionExplainCtrl:Init(param)
  self.define.payType = {
    {
      index = 1,
      name = GetS(70635)
    },
    {
      index = 2,
      name = GetS(70645)
    }
  }
  self.define.curPayType = 0
  self.define.curfee_id = 0
  self.define.common_payType = 100
  self.define.curMember = 0
end

function ShopSubscriptionExplainCtrl:Start()
end

function ShopSubscriptionExplainCtrl:Reset()
  self.view:HideUI()
  self.define.curfee_id = 0
  self.define.curMember = 0
end

function ShopSubscriptionExplainCtrl:Refresh()
  self.define.curPayType = 1
  local data = self.model:GetIncomingParam().timeSlotData
  local productContent = self.model:GetIncomingParam().productContent
  self.view:ShowView(data, productContent)
  local report = self.model:GetIncomingParam().reportData
  if report and next(report) then
    self.define.curMember = report[1] or 1
    standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "-", "view", {
      standby1 = self.define.curMember,
      standby2 = report[2]
    })
  end
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "AutomaticButton", "view", {button_state = 0})
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "AutomaticAgreement", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Privacy", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Cancel", "view")
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "view", {
    standby1 = self.define.curMember
  })
end

function ShopSubscriptionExplainCtrl:CancelBtnOnClick()
  GetInst("UIManager"):Close(self.define.uiName)
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Cancel", "click")
end

function ShopSubscriptionExplainCtrl:BuyBtnOnClick()
  local status = self.view:GetAgreeToggleStatus()
  if status then
    local appid = GetClientInfo():getApiId()
    local data = self.model:GetIncomingParam().timeSlotData
    if appid == 7 then
      ShowLoadLoopFrame2(true, "file:ShopSubscriptionExplainCtrl -- BuyBtnOnClick")
      GetInst("ShopService"):ReqCreateSubscriptionOrder(data.fee_id, data.fee_type, 0, data.fee_price, function(ret)
        ShowLoadLoopFrame2(false)
        print("merci CreateSubscriptionOrder  ", ret.orderid, ret)
        if ret and ret[1].ret and ret[1].ret == ErrorCode.OK then
          local ext = {
            business_order_id = ret.orderid,
            fee_id = data.fee_id,
            fee_type = g_enum_comm.Business.SUBSCRIBE_MINIB,
            uin = AccountManager:getUin(),
            os = AccountManager:getSvrTime()
          }
          self:CreatOrder(data, ext)
        elseif ret and ret[1].ret and ret[1].ret == 9999 then
          MessageBox(4, GetS(70456), nil, nil, true)
        else
          MessageBox(4, GetS(70651), nil, nil, true)
        end
      end)
    elseif appid == 45 then
      self:CreatOrder(data, {})
    else
      self:CreatOrder(data, {})
    end
    standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Buy", "click", {
      standby1 = self.define.curMember
    })
  else
    MessageBox(4, GetS(70636), nil, nil, true)
  end
end

function ShopSubscriptionExplainCtrl:CreatOrder(data, ext)
  self.define.curfee_id = data.fee_id
  local amount = data.fee_price / 100 or 0
  local tradeId = GetInst("ShopDataManager"):GetMiniCoinSubscriptionProductID(data.fee_id)
  local productName = ""
  local businessCode = GetBusinessCode(tonumber(data.fee_id))
  local payType = 0
  if SdkManager:hasTPPay() then
    payType = 1
  end
  local serverNotify = GetServerNotify(payType)
  local code, info = AccountManager:remote_call("shopsvr", "order_new", amount, serverNotify, businessCode, ext)
  if code == ErrorCode.OK then
    GetInst("UIManager"):Close(self.define.uiName)
    if GetInst("UIManager"):GetCtrl("ShopSubscription") then
      GetInst("UIManager"):GetCtrl("ShopSubscription"):TimeSlotCloseOnClick()
    end
    SdkManager:payToNew2(info.order.OrderID, productName, amount, tradeId, self.define.common_payType, "")
  else
    MessageBox(4, GetS(70651), nil, nil, true)
  end
end

function ShopSubscriptionExplainCtrl:PrivacyPolicyOnClick()
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "Privacy", "click")
  if gIsSingleGame then
    local msgframe = getglobal("AgreementFrame")
    if msgframe then
      msgframe:SetClientUserData(1, 100504)
      msgframe:SetClientUserData(2, 100502)
      msgframe:Show()
    end
    return
  end
  if arg1 then
    local url = "http://www.mini1.cn/index.php/privacyPolicy"
    local appid = GetClientInfo():getApiId()
    if appid < 300 and arg1 == "\233\154\144\231\167\129\229\141\143\232\174\174" then
      url = "http://www.mini1.cn/index.php/privacyPolicy"
    elseif 300 < appid and arg1 == "Privacy Policy" then
      url = "http://en.mini1.cn/index.php/terms?id=2"
    end
    SdkManager:BrowserShowWebpage(url)
  end
end

function ShopSubscriptionExplainCtrl:ReadAndAgreeTextOnClick()
  local url = ns_shop_config2.shop_subscription.agreement_url
  SdkManager:BrowserShowWebpage(url)
  standReportEvent("22", "SHOP_SUBSCRIBE_EXPLAIN", "AutomaticAgreement", "click")
end

function ShopSubscriptionExplainCtrl:ReadAndAgreeBtnOnClick()
  self.view:ShowAgreeToggleStatus()
end

function ShopSubscriptionExplainCtrl:PayTypeBtnOnClick()
end

function ShopSubscriptionExplainCtrl:SelectPayType(id)
  self.view:ShowSelectPayType(id)
  self.view:ShowPayTypeList()
end
