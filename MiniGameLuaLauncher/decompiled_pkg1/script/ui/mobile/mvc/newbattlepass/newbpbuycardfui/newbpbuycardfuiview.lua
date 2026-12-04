local NewBPBuyCardFuiView = Class("NewBPBuyCardFuiView", ClassList.UIBaseView)

function NewBPBuyCardFuiView:Create(param)
  return ClassList[self.className].new(param)
end

function NewBPBuyCardFuiView:Init(param)
  self.super.Init(self, param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function NewBPBuyCardFuiView:GetHandleNodes()
  local widgets = {}
  self.widgets = widgets
  widgets.level_up_get_list = self.root:getChild("level_up_get_list")
  widgets.level_up_reward_list = self.root:getChild("level_up_reward_list")
  widgets.level_up_buy_btn = self.root:getChild("level_up_buy_btn")
  widgets.buy_get_list = self.root:getChild("buy_get_list")
  widgets.buy_reward_list = self.root:getChild("buy_reward_list")
  widgets.buy_btn = self.root:getChild("buy_btn")
  widgets.close_btn = self.root:getChild("close_btn")
  widgets.role_1_img = self.root:getChild("role_1_img")
  widgets.role_2_img = self.root:getChild("role_2_img")
end

function NewBPBuyCardFuiView:SetUpGetListNum(num)
  self.widgets.level_up_get_list:setNumItems(num)
end

function NewBPBuyCardFuiView:SetUpRewardListNum(num)
  self.widgets.level_up_reward_list:setNumItems(num)
end

function NewBPBuyCardFuiView:SetBuyGetListNum(num)
  self.widgets.buy_get_list:setNumItems(num)
end

function NewBPBuyCardFuiView:SetBuyRewardListNum(num)
  self.widgets.buy_reward_list:setNumItems(num)
end

function NewBPBuyCardFuiView:RenderBuyRewardItem(item, idx)
  local itemInfo = self.buyCardRewards[idx]
  local itemIcon = item:getChild("reward_img")
  local numTxt = item:getChild("num_txt")
  local qualityCtrl = item:getController("quality_type")
  local itemDef = DefMgr:getItemDef(itemInfo.itemId)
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
    itemIcon:setTexture(MiniuiGetItemIconTexture(itemInfo.itemId))
  end
  numTxt:setText(itemInfo.itemNum)
  if itemInfo.quality > 3 then
    itemInfo.quality = 3
  end
  qualityCtrl:setSelectedIndex(itemInfo.quality - 1)
end

function NewBPBuyCardFuiView:RenderBuyGetItem(item, idx)
  local itemInfo = self.canGetTable[idx] or self.canNotGetTable[idx - #self.canGetTable]
  local itemDef = DefMgr:getItemDef(itemInfo.itemId)
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local canGetTxt = item:getChild("can_get_txt")
  local canNotGetTxt = item:getChild("can_get_not_txt")
  local ctrlGetStatus = item:getController("get_status_controller")
  local numStr = ""
  if currentLevel >= itemInfo.getLevel then
    ctrlGetStatus:setSelectedIndex(1)
    canGetTxt:setText(string.format(GetS(55716) .. "(%s%s)", itemDef.Name, numStr))
  else
    ctrlGetStatus:setSelectedIndex(0)
    canNotGetTxt:setText(string.format(GetS(55717) .. "(%s%s)", itemDef.Name, numStr))
  end
end

function NewBPBuyCardFuiView:RenderLevelUpRewardItem(item, idx)
  local itemInfo = self.levelUpRewards[idx]
  local itemIcon = item:getChild("reward_img")
  local numTxt = item:getChild("num_txt")
  local qualityCtrl = item:getController("quality_type")
  local itemDef = DefMgr:getItemDef(itemInfo.itemId)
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
    itemIcon:setTexture(MiniuiGetItemIconTexture(itemInfo.itemId))
  end
  numTxt:setText(itemInfo.itemNum)
  if itemInfo.quality > 3 then
    itemInfo.quality = 3
  end
  qualityCtrl:setSelectedIndex(itemInfo.quality - 1)
end

function NewBPBuyCardFuiView:RenderLevelUpGetItem(item, idx)
  local itemInfo = self.levelUpRewards[idx]
  local itemDef = DefMgr:getItemDef(itemInfo.itemId)
  local currentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel() + 40
  local canGetTxt = item:getChild("can_get_txt")
  local canNotGetTxt = item:getChild("can_get_not_txt")
  local ctrlGetStatus = item:getController("get_status_controller")
  local numStr = ""
  if currentLevel >= itemInfo.getLevel then
    ctrlGetStatus:setSelectedIndex(1)
    canGetTxt:setText(string.format(GetS(55716) .. "(%s%s)", itemDef.Name, numStr))
  else
    ctrlGetStatus:setSelectedIndex(0)
    canNotGetTxt:setText(string.format(GetS(55717) .. "(%s%s)", itemDef.Name, numStr))
  end
end

function NewBPBuyCardFuiView:Refresh()
  local playerCurrentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  self.buyCardGet = GetInst("NewBattlePassDataManager"):GetBpBuyReward(playerCurrentLevel)
  self.levelUpRewards = GetInst("NewBattlePassDataManager"):GetBpBuyReward(playerCurrentLevel + 40)
  self.buyCardRewards = self.levelUpRewards
  self.canGetTable, self.canNotGetTable = self:SaveGetListInfo(self.levelUpRewards)
  local buyRewardNum = math.min(#self.buyCardRewards, 6)
  local levelRewardNum = math.min(#self.levelUpRewards, 6)
  self:SetBuyGetListNum(levelRewardNum)
  self:SetBuyRewardListNum(buyRewardNum)
  self:SetUpGetListNum(levelRewardNum)
  self:SetUpRewardListNum(levelRewardNum)
  self:SetPrice()
end

function NewBPBuyCardFuiView:SaveGetListInfo(buyRewardInfo)
  local levelRewardNum = math.min(#buyRewardInfo, 6)
  local playerCurrentLevel = GetInst("NewBattlePassDataManager"):GetBPPlayerCurLevel()
  local canNotGetTable = {}
  local canGetTable = {}
  for i = 1, levelRewardNum do
    local value = buyRewardInfo[i]
    if playerCurrentLevel < value.getLevel then
      table.insert(canNotGetTable, value)
    else
      for i, v in ipairs(self.buyCardGet) do
        if v.itemId == value.itemId then
          value = deep_copy_table(value)
          value.itemNum = v.itemNum
        end
      end
      table.insert(canGetTable, value)
    end
  end
  return canGetTable, canNotGetTable
end

function NewBPBuyCardFuiView:SetPrice()
  local priceCfg = ns_shop_config2.battle_pass_sell.price
  local basePrice = priceCfg and priceCfg[1] or 0
  local lvupPackagePrice = priceCfg and priceCfg[2] or 0
  local originCfg = ns_shop_config2.battle_pass_sell.proposed_price
  local originPrice_bp, originPrice_bp_level
  if originCfg then
    originPrice_bp = originCfg[1]
    originPrice_bp_level = originCfg[2]
  end
  
  local function setBtnPrice(btn, isUpLevel, buyPrice, _originPrice)
    local disCountCtrl = btn:getController("hasDiscount")
    local buyTypeCtrl = btn:getController("buy_type")
    local disCount_value_txt = btn:getChild("disCount_value_txt")
    local discount_buy_value_txt = btn:getChild("discount_buy_value_txt")
    local buy_value_txt = btn:getChild("buy_value_txt")
    if isUpLevel then
      buyTypeCtrl:setSelectedIndex(1)
    else
      buyTypeCtrl:setSelectedIndex(0)
    end
    if _originPrice ~= nil then
      disCount_value_txt:setText(_originPrice)
      discount_buy_value_txt:setText(buyPrice)
      disCountCtrl:setSelectedIndex(0)
    else
      buy_value_txt:setText(buyPrice)
      disCountCtrl:setSelectedIndex(1)
    end
  end
  
  setBtnPrice(self.widgets.buy_btn, false, basePrice, originPrice_bp)
  setBtnPrice(self.widgets.level_up_buy_btn, true, lvupPackagePrice, originPrice_bp_level)
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyCardPic1, self.widgets.role_1_img)
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyCardPic2, self.widgets.role_2_img)
end

function NewBPBuyCardFuiView:OnImgDown()
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyCardPic1, self.widgets.role_1_img)
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.buyCardPic2, self.widgets.role_2_img)
end
