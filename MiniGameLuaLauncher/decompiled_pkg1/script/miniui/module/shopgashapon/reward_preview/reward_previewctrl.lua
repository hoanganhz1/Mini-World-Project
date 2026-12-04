local Reward_PreviewCtrl = Class("Reward_PreviewCtrl", ClassList.UIBaseCtrl)

function Reward_PreviewCtrl:Create(param)
  return ClassList.Reward_PreviewCtrl.new(param)
end

function Reward_PreviewCtrl:Init(param)
  self.super:Init(param)
  self.RewardType = 1
  self.SelectItemId = 1
  self.SelectItemType = 1
  self.define.ShowSkinSetting = {
    actorId = 5000,
    actorScale = 1,
    horseScale = 0.7,
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg",
    actorComparePos1 = 0,
    actorComparePos2 = 0,
    actorComparePos3 = 0,
    actorWeaponPos2 = 100,
    skinRotation = 0,
    horseRotation = 45,
    weaponRotation = -90
  }
end

function Reward_PreviewCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.model:LoadRewardList()
  self.view.widgets.list_reward:setVirtual()
end

function Reward_PreviewCtrl:Refresh()
  self.super:Refresh()
  self.RewardType = self.model:GetIncomingParam().rewardType or 1
  local rewardList = self.model:GetRewardData(self.RewardType)
  local idList = rewardList.random_id
  self.view.widgets.list_reward:setNumItems(#idList)
  self.SelectItemId = idList[1]
  local itemDef = DefMgr:getItemDef(self.SelectItemId)
  if not itemDef then
    return
  end
  self.SelectItemType = rewardList.random1[1].type
  self.view:ShowAvatarView(self.SelectItemType, itemDef.ShowId)
  self.view:ShowDetailBtn(self.SelectItemType == 1)
  self.view:ShowLeftInfo(itemDef)
  if self.RewardType == self.define.RewardType.cheap then
    standReportEvent("22", "SHOP_Dreambox", "Rewardpreviewdetails", "view")
  elseif self.RewardType == self.define.RewardType.expensive then
    standReportEvent("22", "SHOP_Starbox", "Rewardpreviewdetails", "view")
  end
end

function Reward_PreviewCtrl:Reset()
  self.super:Reset()
  self.view:detachAvatarView()
end

function Reward_PreviewCtrl:FGUIHandleEvent(eventName)
end

function Reward_PreviewCtrl:Btn_backClick()
  GetInst("MiniUIManager"):CloseUI("Reward_PreviewAutoGen")
end

function Reward_PreviewCtrl:Btn_detailsClick()
  if self.SelectItemType == 99 then
    return
  end
  local itemDef = _G.ItemUseSkinDef[self.SelectItemId]
  if not itemDef then
    return
  end
  GetInst("UIManager"):Open("ShopSkinDisplay", {
    skinId = itemDef.SkinID,
    tabType = 1
  })
  GetInst("MiniUIManager"):CloseUI("Reward_PreviewAutoGen", true)
  if self.RewardType == self.define.RewardType.cheap then
    standReportEvent("22", "SHOP_Dreambox", "Rewardpreviewdetails", "click", {
      standby1 = self.SelectItemId
    })
  elseif self.RewardType == self.define.RewardType.expensive then
    standReportEvent("22", "SHOP_Starbox", "Rewardpreviewdetails", "click", {
      standby1 = self.SelectItemId
    })
  end
end

function Reward_PreviewCtrl:List_rewardItemRenderer(comp, idx, obj)
  local rewardList = self.model:GetRewardData(self.RewardType)
  self.view:RewardItemRenderer(obj, idx + 1, rewardList, self.SelectItemId)
end

function Reward_PreviewCtrl:List_rewardClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local rewardItemlist = self.view.widgets.list_reward
  local gird_index = rewardItemlist:getChildIndex(item) + 1
  local itemIndex = rewardItemlist:childIndexToItemIndex(gird_index) or 1
  local rewardList = self.model:GetRewardData(self.RewardType)
  if not rewardList or next(rewardList) == nil then
    return
  end
  self.SelectItemId = rewardList.random_id[itemIndex]
  self.SelectItemType = rewardList.random1[itemIndex].type
  self.view:RefreshRewardListItem(obj, context, rewardList)
end

local start_pos = {x = 0, y = 0}
local yawAngle = 0

function Reward_PreviewCtrl:avatarLoaderTouchBegin(obj, context)
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if not modelView then
    return
  end
  yawAngle = modelView:getCameraYaw()
  start_pos = context:getInput():getPosition()
  context:captureTouch()
end

function Reward_PreviewCtrl:avatarLoaderTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local modelView = self.view.widgets.avatarLoader:getOrInitModelView()
  if not modelView then
    return
  end
  local deltaX = cur_pos.x - start_pos.x
  local angleX = yawAngle + deltaX
  modelView:setRotateAngle(-angleX)
end
