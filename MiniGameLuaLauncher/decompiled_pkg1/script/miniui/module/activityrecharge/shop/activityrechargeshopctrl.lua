local activityRechargeShopCtrl = Class("activityRechargeShopCtrl", ClassList.UIBaseCtrl)

function activityRechargeShopCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityRechargeShopCtrl:Init(param)
  self.super.Init(self, param)
end

function activityRechargeShopCtrl:Start()
end

function activityRechargeShopCtrl:OnShow()
  local viewType = self.model:GetViewType()
  if viewType == ActivityRechargeShopViewType.anyRecharge then
    self.view:SetRechargeAnyOne()
  end
  if viewType == ActivityRechargeShopViewType.rechargeByNum then
    local param = self.model:GetIncomingParam()
    self.view:SetRechargeByNum(param.rechargeInfo)
  end
  if viewType == ActivityRechargeShopViewType.receiveReward then
    self.view:SetCanReceive()
  end
  self.view:SetRewardNum(#self.model:GetRewardInfo())
end

function activityRechargeShopCtrl:onRemove()
  self.view:OnRemove()
end

function activityRechargeShopCtrl:Reset()
  self.super.Reset(self)
end

function activityRechargeShopCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.receiveBtn, UIEventType_Click, self.onClickReceive, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.list, UIEventType_ClickItem, self.rewardItemClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.lookBtn, UIEventType_Click, self.tips2OnClick, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list, "GList.itemRenderer", self.renderRewardItem, self)
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    self:OnRechargeSuccess()
  end)
end

function activityRechargeShopCtrl:OnRechargeSuccess()
  if not tolua.isnull(self.view.root) then
    self.view:RefreshTransform()
  end
end

function activityRechargeShopCtrl:tips2OnClick()
  getglobal("BuyMiniCoinHelpFrame"):Show()
  getglobal("BuyMiniCoinHelpFrameTitleName"):SetText(GetS(30182))
  standReportEvent("22", "SHOP_RECHARGE", "RechargeNote", "click")
end

function activityRechargeShopCtrl:onClickReceive()
  local viewType = self.model:GetViewType()
  if viewType == ActivityRechargeShopViewType.receiveReward then
    taskService:CreateTaskSendMsg(TaskType.timeLimitRecharge)
    taskService:SetReceiveGiftList(self.model:GetOpenTaskId())
    taskService:SendTaskMsg()
  end
end

function activityRechargeShopCtrl:renderRewardItem(comp, idx, obj)
  idx = idx + 1
  local itemInfo = self.model:GetRewardInfo()[idx]
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderRewardItem(item, idx, itemInfo)
  item:setCustomData(idx)
end

function activityRechargeShopCtrl:rewardItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local idx = item:getCustomData()
  local itemInfo = self.model:GetRewardInfo()[idx]
  SetMTipsInfo(-1, item:getName(), false, itemInfo.id)
  UpdateMTipsPosForMiniUINode(item)
end
