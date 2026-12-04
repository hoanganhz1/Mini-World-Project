local VipPaymentCtrl = Class("VipPaymentCtrl", ClassList.UIBaseCtrl)

function VipPaymentCtrl:Create(param)
  return ClassList.VipPaymentCtrl.new(param)
end

function VipPaymentCtrl:Init(param)
  self.super:Init(param)
end

function VipPaymentCtrl:Start()
  self.super:Start()
end

function VipPaymentCtrl:Refresh()
  self.super:Refresh()
  self.view:SetBg(self.model:isDeveloper())
  self:Btn_months_1Click()
  self:Btn_coinClick()
  self.view:RefreshPayBtn(GetInst("MembersSysMgr"):IsMember())
end

function VipPaymentCtrl:Reset()
  self.super:Reset()
end

function VipPaymentCtrl:FGUIHandleEvent(eventName)
end

function VipPaymentCtrl:Btn_months_1Click(obj, context)
  self.view.widgets.controller_c1:setSelectedIndex(0)
  self.exptime = 31
  self:RefreshCost()
  standReportEvent("22", "SHOP_MINIVIP", "VipCardBuyMonth", "view")
end

function VipPaymentCtrl:Btn_months_3Click(obj, context)
  self.view.widgets.controller_c1:setSelectedIndex(1)
  self.exptime = 93
  self:RefreshCost()
  standReportEvent("22", "SHOP_MINIVIP", "VipCardBuySeason", "view")
end

function VipPaymentCtrl:Btn_months_6Click(obj, context)
  self.view.widgets.controller_c1:setSelectedIndex(2)
  self.exptime = 186
  self:RefreshCost()
  standReportEvent("22", "SHOP_MINIVIP", "VipCardBuyHalfYear", "view")
end

function VipPaymentCtrl:Btn_months_12Click(obj, context)
  self.view.widgets.controller_c1:setSelectedIndex(3)
  self.exptime = 372
  self:RefreshCost()
  standReportEvent("22", "SHOP_MINIVIP", "VipCardBuyYear", "view")
end

function VipPaymentCtrl:RefreshCost()
  self.view:RefreshCostBtn(false)
  self:SetCurPayConfig()
  for k, v in pairs(ns_business_config.vip_cfg.VipCardBuy) do
    if v.exptime == self.exptime and v.subscribe == 0 then
      if v.cost_type == 2 then
        self.view:RefreshCoinCost(v)
      elseif v.cost_type == 5 then
        self.view:RefreshCNYCost(v)
        
        local function isIncludeValue(tab, value)
          for k, v in pairs(tab) do
            if v == value then
              return true
            end
          end
          return false
        end
        
        local canCNYCost = false
        local vipDirectPurchase = ns_shop_config2.VipSystemConfig and ns_shop_config2.VipSystemConfig.DirectPurchase or {}
        if vipDirectPurchase and check_apiid_ver_conditions(vipDirectPurchase) then
          local apiId = GetClientInfo():GetAppId()
          local apiIds = v.apiids
          local apiIds_no = v.apiids_no
          if apiIds then
            canCNYCost = isIncludeValue(apiIds, apiId)
          elseif apiIds_no then
            canCNYCost = not isIncludeValue(apiIds_no, apiId)
          end
        end
        self.view:RefreshCostBtn(canCNYCost)
        if not canCNYCost then
          self:Btn_coinClick()
        end
      end
    end
  end
end

function VipPaymentCtrl:SetCurPayConfig()
  local configs = ns_business_config.vip_cfg.VipCardBuy
  for k, v in pairs(configs) do
    if v.cost_type == self.cost_type and v.exptime == self.exptime and v.subscribe == 0 then
      self.curPayConfig = v
      return
    end
  end
  self.curPayConfig = nil
end

function VipPaymentCtrl:GetCurPayConfig()
  return self.curPayConfig
end

function VipPaymentCtrl:Btn_payClick(obj, context)
  local config = self.curPayConfig
  if config then
    if config.cost_type == 2 then
      self:OnMiniCoinPay(config)
    elseif config.cost_type == 5 then
      self:OnCNYPay(config)
    end
  end
end

function VipPaymentCtrl:OnCNYPay(config)
  MiniLog("merciconfig", config)
  GetInst("MembersSysMgr"):ReqCreatetVipOrder(config)
end

function VipPaymentCtrl:OnMiniCoinPay(config)
  local curMiniCoin = AccountManager:getAccountData():getMiniCoin()
  if config and config.cost_num and curMiniCoin < config.cost_num then
    local lackNum = config.cost_num - curMiniCoin
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    if self.model:isDeveloper() then
      ShowGameTips(GetS(456), 3)
      GetInst("MiniUIManager"):AddPackage({
        "miniui/miniworld/c_Mini_Recharge",
        "miniui/miniworld/C_QQVIP_icon"
      })
      GetInst("MiniUIManager"):OpenUI("main_Recharge", "miniui/miniworld/c_Mini_Recharge", "main_RechargeAutoGen")
    else
      StoreMsgBox(6, text, GetS(456), -1, lackNum, config.cost_num, nil, NotEnoughMiniCoinCharge, cost)
    end
    return
  end
  local playviptype = self.view.widgets.controller_c1:getSelectedIndex() + 1
  if self.model:isDeveloper() then
    local para = self.model:GetDeveloperPlayParam()
    GetInst("MembersSysMgr"):ReqDeveloperStorePayForMembers(config.store_id, para, function(ret)
      local callfun = self.model:GetPayEndCallFun()
      if callfun then
        callfun(ret, playviptype)
      end
      if not ret or ret.ret ~= 0 or ret.data then
      end
      self:OnPaySuc()
    end)
  else
    GetInst("MembersSysMgr"):ReqPayForMembers(config.store_id, function()
      self:OnPaySuc()
    end)
  end
end

function VipPaymentCtrl:OnPaySuc()
  local membersSys = GetInst("MembersSysMgr")
  local time, date = membersSys:GetMembersRepiredtime()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("VipContent2")
  if ctrl then
    ctrl.view:CreateAwardView(date)
    ctrl.model:RunCall()
  end
  if getglobal("ShopCustomSkinLib"):IsShown() then
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib").model:OrganizeSkinSeatInfo()
    GetInst("UIManager"):GetCtrl("ShopCustomSkinLib").view:UpdateSkinListView(true)
  end
  self:Btn_closeClick()
end

function VipPaymentCtrl:Btn_cnyClick(obj, context)
  self.view:RefreshBtnColor(1)
  self.cost_type = 5
  self:SetCurPayConfig()
end

function VipPaymentCtrl:Btn_coinClick(obj, context)
  self.view:RefreshBtnColor(0)
  self.cost_type = 2
  self:SetCurPayConfig()
end

function VipPaymentCtrl:Btn_demandClick(obj, context)
  local config = self:GetCurPayConfig()
  if config then
    GetInst("MiniUIManager"):CloseUI("VipPaymentAutoGen", true)
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = config,
      giftType = g_enum_comm.FriendGiftType.VIPCARD,
      frameType = 3
    })
  end
end

function VipPaymentCtrl:Btn_presentClick(obj, context)
  if not AccountSafetyCheck:ShowSafetyBindCheck() then
    ShowGameTipsWithoutFilter(GetS(30174))
    return
  end
  local config = self:GetCurPayConfig()
  if config then
    GetInst("MiniUIManager"):CloseUI("VipPaymentAutoGen", true)
    GetInst("UIManager"):Open("ShopFriendGift", {
      Data = config,
      giftType = g_enum_comm.FriendGiftType.VIPCARD,
      frameType = 1
    })
  end
end

function VipPaymentCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipPaymentAutoGen", true)
end
