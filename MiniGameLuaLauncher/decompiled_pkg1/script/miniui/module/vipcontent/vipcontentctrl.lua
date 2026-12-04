local VipContentCtrl = Class("VipContentCtrl", ClassList.UIBaseCtrl)

function VipContentCtrl:Create(param)
  return ClassList.VipContentCtrl.new(param)
end

function VipContentCtrl:Init(param)
  self.super:Init(param)
end

function VipContentCtrl:Start()
  self.super:Start()
end

function VipContentCtrl:Refresh()
  self.super:Refresh()
  local membersSys = GetInst("MembersSysMgr")
  local isMember = membersSys:IsMember()
  local time, date = membersSys:GetMembersRepiredtime()
  local cardData = membersSys:GetClientBuyCfg()
  self.view:SetHasBuyTitleVisible(isMember, date)
  local limitDays = membersSys:GetClientBuyCfg().limit_extend or 0
  local limitSec = limitDays * 24 * 60 * 60
  local now = getServerTime()
  local canRenew = now >= time - limitSec
  local bBuyBtnShow = not isMember or canRenew
  self.view:SetBuyBtnVisible(bBuyBtnShow, cardData.cost_num)
  self.view:UpdateView()
  self.view:SetBuyBtnContent(isMember)
  standReportEvent("22", "SHOP_MINIVIP", "-", "view")
  standReportEvent("22", "SHOP_MINIVIP", "MiniVipRule", "view")
end

function VipContentCtrl:Reset()
  self.super:Reset()
end

function VipContentCtrl:FGUIHandleEvent(eventName)
end

function VipContentCtrl:CloseBtnClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("VipContentAutoGen")
  GetInst("MiniUIManager"):ShowUI("OrderSwitchAutoGen")
end

function VipContentCtrl:BuyBtnClick(obj, context)
  local membersSys = GetInst("MembersSysMgr")
  local cardData = membersSys:GetClientBuyCfg()
  local needNum = cardData.cost_num
  local content = GetS(3801, "\233\135\145\229\184\129", needNum, "\228\188\154\229\145\152")
  
  local function callback(btnName, param)
    if btnName == "right" then
      if membersSys:IsMember() then
        standReportEvent("22", "SHOP_MINIVIP", "RenewConfirm", "click")
      else
        standReportEvent("22", "SHOP_MINIVIP", "MiniBuyConfirm", "click")
      end
      self:OnBuyVip()
    end
  end
  
  StoreMsgBox(5, content, GetS(3802), -4, needNum, needNum, 10002, callback)
  if membersSys:IsMember() then
    standReportEvent("22", "SHOP_MINIVIP", "MiniVipRenew", "click")
  else
    standReportEvent("22", "SHOP_MINIVIP", "MiniVipBuy", "click")
  end
end

function VipContentCtrl:OnBuyVip()
  local membersSys = GetInst("MembersSysMgr")
  local cardData = membersSys:GetClientBuyCfg()
  local curMiniCoin = AccountManager:getAccountData():getMiniCoin()
  if cardData and cardData.cost_num and curMiniCoin < cardData.cost_num then
    local lackNum = cardData.cost_num - curMiniCoin
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(453, cost, buyNum)
    StoreMsgBox(6, text, GetS(456), -1, lackNum, cardData.cost_num, nil, NotEnoughMiniCoinCharge, cost)
    return
  end
  GetInst("MembersSysMgr"):ReqPayForMembers(cardData.store_id, function()
    local time, date = membersSys:GetMembersRepiredtime()
    self.view:CreateAwardView(date)
    self:Refresh()
    self.model:RunCall()
  end)
end

function VipContentCtrl:DetailClick(obj, context)
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = DefMgr:getStringDef(41072),
    textContent = GetS(70781)
  })
  standReportEvent("22", "SHOP_MINIVIP", "MiniVipRule", "click")
end

function VipContentCtrl:SetCloseBtnVisible(bVisible)
  self.view:SetCloseBtnVisible(bVisible)
end
