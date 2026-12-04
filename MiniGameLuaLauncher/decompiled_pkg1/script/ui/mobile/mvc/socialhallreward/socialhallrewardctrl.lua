local SocialHallRewardCtrl = Class("SocialHallRewardCtrl", ClassList.UIBaseCtrl)

function SocialHallRewardCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function SocialHallRewardCtrl:Init(param)
  self.super.Init(self, param)
end

function SocialHallRewardCtrl:Start()
  self.model:OnStart()
end

function SocialHallRewardCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.list_icon, "GList.itemRenderer", self.RewardItemRender, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.list_icon, UIEventType_ClickItem, self.RewardItemClick, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.bg, UIEventType_Click, self.BgClick, self)
end

function SocialHallRewardCtrl:OnShow()
  self.define.rewardInfo = SocialHallActivityManager:MergeGetItem(self.model:GetIncomingParam())
  self.define.effectInfo = self.model:GetIncomingParam()
  self.view:SetRewardNum()
end

function SocialHallRewardCtrl:onRemove()
  self.view:OnRemove()
end

function SocialHallRewardCtrl:RewardItemRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  local data = self.define.rewardInfo[idx]
  self.view:RewardItemRender(item, data)
end

function SocialHallRewardCtrl:RewardItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local gird_index = self.view.widgets.list_icon:getChildIndex(item) + 1
  local itemIndex = self.view.widgets.list_icon:childIndexToItemIndex(gird_index) or 1
  local giftInfo = self.define.rewardInfo[itemIndex]
  SetMTipsInfo(-1, "", false, giftInfo.id)
  UpdateMTipsPosForMiniUINode(item)
end

function SocialHallRewardCtrl:BgClick(obj, context)
  MiniLog("invoke hide reward view")
  SocialHallActivityManager:HideRewardView()
end

function SocialHallRewardCtrl:Reset()
  self.super.Reset(self)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "SocialHallReward",
    pageContent = self.define.effectInfo
  })
end
