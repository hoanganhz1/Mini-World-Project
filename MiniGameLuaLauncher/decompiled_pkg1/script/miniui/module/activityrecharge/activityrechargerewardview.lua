local activityRechargeRewardView = Class("activityRechargeRewardView", ClassList.UIBaseView)

function activityRechargeRewardView:Create(param)
  return ClassList[self.className].new(param)
end

function activityRechargeRewardView:Init(param)
  self.super.Init(self, param)
end

function activityRechargeRewardView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.sureBtn = self.root:getChild("sureBtn")
  widgets.closeBtn = self.root:getChild("closeBtn")
  widgets.titleTxt = self.root:getChild("titleTxt")
  widgets.rewardList = self.root:getChild("rewardList")
  widgets.btnTxt = widgets.sureBtn:getChild("title")
  widgets.rewardTipTxt = self.root:getChild("rewardTipTxt")
end

function activityRechargeRewardView:SetReceiveView()
  self.widgets.btnTxt:setText(GetS(381))
  self.widgets.rewardTipTxt:setText(GetS(3020))
end

function activityRechargeRewardView:SetTipView()
  self.widgets.btnTxt:setText(GetS(55470))
  self.widgets.rewardTipTxt:setText(GetS(55469))
end

function activityRechargeRewardView:SetRewardNum(num)
  self.widgets.rewardList:setNumItems(num)
end

function activityRechargeRewardView:RenderRewardItem(item, idx, itemInfo)
  local img = item:getChild("imgLoader")
  local numTxt = item:getChild("numTxt")
  local itemQuality = item:getController("itemQuality")
  numTxt:setText(itemInfo.num)
  local itemDef = DefMgr:getItemDef(itemInfo.id)
  if itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType or itemDef.ShowType == NoticeModeByExchange.ItemType.weaponType1 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, img, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      img:setURL(path)
    else
      img:setURL("ui/gunicons/weapon_default.png")
    end
  else
    img:setTexture(MiniuiGetItemIconTexture(itemInfo.id))
  end
  local num, itemQualityIndex = math.modf((idx + 1) / 2)
  itemQuality:setSelectedIndex(itemQualityIndex * 2)
end

function activityRechargeRewardView:OnRemove()
end
