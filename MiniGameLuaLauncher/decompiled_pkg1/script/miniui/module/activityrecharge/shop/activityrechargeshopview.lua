local activityRechargeShopView = Class("activityRechargeShopView", ClassList.UIBaseView)

function activityRechargeShopView:Create(param)
  return ClassList[self.className].new(param)
end

function activityRechargeShopView:Init(param)
  self.super.Init(self, param)
  local level = getglobal("ShopRecharge"):GetFrameLevel() + 1
  self.root:SetFrameLevel(level)
  self.root:setOpaque(false)
end

function activityRechargeShopView:RefreshTransform()
  local MiniUIManager = GetInst("MiniUIManager")
  MiniUIManager:AdaptScreenByParam(self.root, {needAdapt = true})
end

function activityRechargeShopView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.tipTxt = self.root:getChild("tipTxt")
  widgets.receiveBtn = self.root:getChild("receiveBtn")
  widgets.list = self.root:getChild("list")
  widgets.lookBtn = self.root:getChild("lookBtn")
  widgets.rechargeAginTxt = self.root:getChild("rechargeAginTxt")
  widgets.recharegeItemImg = self.root:getChild("recharegeItemImg")
  widgets.rechargeNumTxt = self.root:getChild("rechargeNumTxt")
end

function activityRechargeShopView:SetRechargeAnyOne()
  self.widgets.tipTxt:setText(GetS(55466))
  self.widgets.receiveBtn:setVisible(false)
  self.widgets.rechargeAginTxt:setText("")
  self.widgets.recharegeItemImg:setWidth(0)
  self.widgets.rechargeNumTxt:setText("")
end

function activityRechargeShopView:SetCanReceive()
  self.widgets.tipTxt:setText("")
  self.widgets.receiveBtn:setVisible(true)
  self.widgets.rechargeAginTxt:setText(GetS(55468))
  self.widgets.recharegeItemImg:setWidth(0)
  self.widgets.rechargeNumTxt:setText("")
end

function activityRechargeShopView:SetRechargeByNum(itemInfo)
  self.widgets.tipTxt:setText(GetS(41494))
  self.widgets.receiveBtn:setVisible(false)
  self.widgets.rechargeAginTxt:setText(GetS(55467))
  self.widgets.recharegeItemImg:setWidth(30)
  self.widgets.rechargeNumTxt:setText(itemInfo.num)
  self.widgets.recharegeItemImg:setTexture(MiniuiGetItemIconTexture(itemInfo.id))
end

function activityRechargeShopView:RenderRewardItem(item, idx, itemInfo)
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

function activityRechargeShopView:OnRemove()
end

function activityRechargeShopView:SetRewardNum(num)
  self.widgets.list:setNumItems(num)
end
