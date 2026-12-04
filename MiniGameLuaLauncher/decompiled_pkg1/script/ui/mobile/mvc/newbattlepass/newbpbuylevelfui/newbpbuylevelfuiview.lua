local NewBPBuyLevelFuiView = Class("NewBPBuyLevelFuiView", ClassList.UIBaseView)

function NewBPBuyLevelFuiView:Create(param)
  return ClassList[self.className].new(param)
end

function NewBPBuyLevelFuiView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function NewBPBuyLevelFuiView:GetHandleNodes()
  local widgets = {}
  self.widgets = widgets
  widgets.up_more_frome_txt = self.root:getChild("up_more_frome_txt")
  widgets.up_more_to_txt = self.root:getChild("up_more_to_txt")
  widgets.up_more_list = self.root:getChild("up_more_list")
  widgets.up_more_reward_list = self.root:getChild("up_more_reward_list")
  widgets.up_more_buy_btn = self.root:getChild("up_more_buy_btn")
  widgets.up_from_txt = self.root:getChild("up_from_txt")
  widgets.up_to_txt = self.root:getChild("up_to_txt")
  widgets.up_list = self.root:getChild("up_list")
  widgets.up_reward_list = self.root:getChild("up_reward_list")
  widgets.level_txt = self.root:getChild("level_txt")
  widgets.level_up_btn = self.root:getChild("level_up_btn")
  widgets.level_down_btn = self.root:getChild("level_down_btn")
  widgets.up_buy_btn = self.root:getChild("up_buy_btn")
  widgets.close_btn = self.root:getChild("close_btn")
  widgets.img_role = self.root:getChild("img_role")
end

function NewBPBuyLevelFuiView:SetBuyLevel(level)
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local endLevel = level
  self.BuyLevel = endLevel
  self.widgets.up_to_txt:setText(endLevel)
  self.widgets.up_from_txt:setText(currentLevel)
  self.widgets.level_txt:setText(endLevel - currentLevel)
  self:SetBuyPrice(endLevel - currentLevel)
end

function NewBPBuyLevelFuiView:SetHasBuyPackage(hasBuy)
  local hasBuyCtrl = self.root:getController("hasBuyPackage")
  if not hasBuy then
    hasBuyCtrl:setSelectedIndex(0)
  else
    hasBuyCtrl:setSelectedIndex(1)
  end
  self:OnImgDown()
end

function NewBPBuyLevelFuiView:SetBigRewardLevel()
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local maxLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerMaxLevel()
  local endLevel = currentLevel + 40
  if maxLevel < endLevel then
    endLevel = maxLevel
  end
  self.widgets.up_more_frome_txt:setText(currentLevel)
  self.widgets.up_more_to_txt:setText(endLevel)
end

function NewBPBuyLevelFuiView:OnShow(MoreLevelReward)
  self.bigReward = MoreLevelReward
  self:RefreshBigReward()
end

function NewBPBuyLevelFuiView:OnImgDown()
  local havaBuyPackage = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveLevel()
  if not havaBuyPackage then
    GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyExpPic2, self.widgets.img_role)
  else
    GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyExpPic1, self.widgets.img_role)
  end
end

function NewBPBuyLevelFuiView:RefreshBigReward()
  self.widgets.up_more_reward_list:setNumItems(#self.bigReward)
  if self.BuyLevel then
    self.widgets.up_list:setNumItems(#self.bigReward)
  end
  self.widgets.up_more_list:setNumItems(#self.bigReward)
end

function NewBPBuyLevelFuiView:RenderUpRewardList(item, idx)
  local itemInfo = self.ctrl.model:GetCurrentLevelRewardInfo()[idx]
  local itemIcon = item:getChild("reward_img")
  local numTxt = item:getChild("num_txt")
  local qualityCtrl = item:getController("quality_type")
  local itemDef = DefMgr:getItemDef(itemInfo.ItemId)
  if not itemIcon or tolua.isnull(itemIcon) then
    return
  end
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, itemIcon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      itemIcon:setURL(path)
    else
      itemIcon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    itemIcon:setTexture(MiniuiGetItemIconTexture(itemInfo.ItemId))
  end
  numTxt:setText(itemInfo.ItemNum)
  if itemInfo.Quality > 3 then
    itemInfo.Quality = 3
  end
  qualityCtrl:setSelectedIndex(itemInfo.Quality - 1)
end

function NewBPBuyLevelFuiView:RenderUpList(item, idx)
  local canGetTable = self.ctrl.model:GetCurrentLevelCanGet()
  local canNotGetTable = self.ctrl.model:GetCurrentLevelCanNotGet()
  local itemInfo = canGetTable[idx] or canNotGetTable[idx - #canGetTable]
  local itemDef = DefMgr:getItemDef(itemInfo.ItemId)
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local canGetTxt = item:getChild("can_get_txt")
  local canNotGetTxt = item:getChild("can_get_not_txt")
  local ctrlGetStatus = item:getController("get_status_controller")
  local numStr = ""
  if itemInfo.ItemNum > 1 then
    numStr = "x" .. itemInfo.ItemNum
  end
  MiniLog("NewBPBuyLevelFuiView:RenderUpList trace back ", gDebugTraceback())
  if itemInfo.getLevel <= self.BuyLevel then
    local num = self:GetBuyLevelCanGetItemNum(itemInfo.ItemId)
    numStr = "x" .. num
    ctrlGetStatus:setSelectedIndex(1)
    canGetTxt:setText(string.format(GetS(55716) .. "(%s%s)", itemDef.Name, numStr))
  else
    ctrlGetStatus:setSelectedIndex(0)
    canNotGetTxt:setText(string.format(GetS(55717) .. "(%s%s)", itemDef.Name, numStr))
    canNotGetTxt:setColor({
      r = 139,
      g = 119,
      b = 172
    })
  end
end

function NewBPBuyLevelFuiView:GetBuyLevelCanGetItemNum(itemId)
  local rewardInfo = self.ctrl.model:GetCurrentLevelRewardInfo()
  for i, v in ipairs(rewardInfo) do
    if v.ItemId == itemId then
      return v.ItemNum
    end
  end
end

function NewBPBuyLevelFuiView:RenderUpMoreRewardList(item, idx)
  local itemInfo = self.bigReward[idx]
  local itemIcon = item:getChild("reward_img")
  local numTxt = item:getChild("num_txt")
  local qualityCtrl = item:getController("quality_type")
  local itemDef = DefMgr:getItemDef(itemInfo.ItemId)
  if not itemIcon or tolua.isnull(itemIcon) then
    return
  end
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, itemIcon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      itemIcon:setURL(path)
    else
      itemIcon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    itemIcon:setTexture(MiniuiGetItemIconTexture(itemInfo.ItemId))
  end
  numTxt:setText(itemInfo.ItemNum)
  if itemInfo.Quality > 3 then
    itemInfo.Quality = 3
  end
  qualityCtrl:setSelectedIndex(itemInfo.Quality - 1)
end

function NewBPBuyLevelFuiView:RenderUpMoreList(item, idx)
  local itemInfo = self.bigReward[idx]
  local itemDef = DefMgr:getItemDef(itemInfo.ItemId)
  local canGetTxt = item:getChild("can_get_txt")
  local ctrlGetStatus = item:getController("get_status_controller")
  local numStr = ""
  if itemInfo.ItemNum > 1 then
    numStr = "x" .. itemInfo.ItemNum
  end
  ctrlGetStatus:setSelectedIndex(1)
  canGetTxt:setText(string.format(GetS(55716) .. "(%s%s)", itemDef.Name, numStr))
end

function NewBPBuyLevelFuiView:SetBuyPrice(offsetLevel)
  local priceCfg = ns_shop_config2.battle_pass_sell.price
  local originCfg = ns_shop_config2.battle_pass_sell.proposed_price
  local originPrice
  if originCfg and originCfg[3] then
    originPrice = originCfg[3]
  end
  local lvupPrice = priceCfg and priceCfg[3] or 0
  local everyLevelPrice = 25
  
  local function setPriceBtn(btn, isBigReward, sellPrice, _originPrice)
    local disCountCtrl = btn:getController("hasDiscount")
    local buyTypeCtrl = btn:getController("buy_type")
    local buy_value_txt = btn:getChild("buy_value_txt")
    local disCount_value_txt = btn:getChild("disCount_value_txt")
    local discount_buy_value_txt = btn:getChild("discount_buy_value_txt")
    if not isBigReward then
      buyTypeCtrl:setSelectedIndex(3)
    else
      buyTypeCtrl:setSelectedIndex(2)
    end
    if _originPrice ~= nil then
      disCount_value_txt:setText(_originPrice)
      discount_buy_value_txt:setText(sellPrice)
      disCountCtrl:setSelectedIndex(0)
    else
      buy_value_txt:setText(sellPrice)
      disCountCtrl:setSelectedIndex(1)
    end
  end
  
  local upMoreBtn = self.widgets.up_more_buy_btn
  setPriceBtn(upMoreBtn, true, lvupPrice, originPrice)
  local levelUpBtn = self.widgets.up_buy_btn
  setPriceBtn(levelUpBtn, false, everyLevelPrice * offsetLevel)
end
