local Reward_PreviewView = Class("Reward_PreviewView", ClassList.UIBaseView)

function Reward_PreviewView:Create(param)
  return ClassList.Reward_PreviewView.new(param)
end

function Reward_PreviewView:Init(param)
  self.super:Init(param)
  self.ActorBodyType = 0
end

function Reward_PreviewView:InitView()
end

function Reward_PreviewView:InitView()
  self.widgets.loader_cheap_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_jlyl.png")
  self.widgets.loader_rewardsbg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_jlyl02.png")
  local mgr = GetInst("GashponManger")
  mgr:setLanguageTexture(self.widgets.title_loader, "reward_preview.png")
end

function Reward_PreviewView:RewardItemRenderer(obj, idx, rewardList, selectItemId)
  local item = tolua.cast(obj, "miniui.GButton")
  local tipsBg = item:getChild("img_tips")
  local txt_tips = item:getChild("title_info05")
  local icon = item:getChild("loader_icon")
  local iconName = item:getChild("name_icon")
  local iconNum = item:getChild("title_info07")
  local iconFrame = item:getChild("img_frame")
  local itemId = rewardList.random_id[idx]
  local itemNum = rewardList.random1[idx].num
  local itemType = rewardList.random1[idx].type
  local itemDef = DefMgr:getItemDef(itemId)
  if not itemDef then
    return
  end
  local isShowOwned = false
  if itemType == 1 then
    local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
    isShowOwned = skinTime == -1
  elseif itemType == 2 then
    isShowOwned = GetInst("ShopDataManager"):IsCustomSkinOwned(itemDef.ShowId)
  elseif itemType == 3 then
    local open_, left_ = func_has_opened_head_frames(itemDef.ShowId)
    isShowOwned = 0 < open_
  elseif itemType == 6 then
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(itemDef.ShowId)
    isShowOwned = weaponSkinTime == -1
  elseif itemType == 7 then
    isShowOwned = GetInst("ShopPaintDataManager"):CheckSprayPaintIsOwned(itemDef.ShowId)
  end
  if isShowOwned then
    tipsBg:setVisible(true)
    txt_tips:setVisible(true)
  else
    tipsBg:setVisible(false)
    txt_tips:setVisible(false)
  end
  local fname = itemDef.Name
  local strlen, bdef = getStringLength(fname, 36)
  if bdef then
    fname = string.sub(itemDef.Name, 1, strlen) .. "..."
  end
  iconName:setText(fname)
  if itemDef.ShowType == 6 or itemDef.ShowType == 7 then
    if GetInst("ShopService"):CheckSkinWeaponRes(itemDef.ShowId, icon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", itemDef.ShowId)
      icon:setURL(path)
    else
      icon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    icon:setTexture(MiniuiGetItemIconTexture(itemId))
  end
  local canShowFrame = itemDef.ShowType == 7
  if canShowFrame then
    iconFrame:setWidth(25)
    iconFrame:setHeight(25)
  else
    iconFrame:setWidth(0)
    iconFrame:setWidth(0)
  end
  iconNum:setText("x" .. itemNum)
  if itemId == selectItemId then
    item:getController("c1"):setSelectedIndex(1)
  else
    item:getController("c1"):setSelectedIndex(0)
  end
end

function Reward_PreviewView:RefreshRewardListItem(obj, context, itemInfo)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local rewardItemlist = self.widgets.list_reward
  local gird_index = rewardItemlist:getChildIndex(item) + 1
  local itemIndex = rewardItemlist:childIndexToItemIndex(gird_index) or 1
  local items = rewardItemlist:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    if gird_index == i then
      obj:getController("c1"):setSelectedIndex(1)
    else
      obj:getController("c1"):setSelectedIndex(0)
    end
  end
  local itemType = itemInfo.random1[itemIndex].type
  local itemId = itemInfo.random_id[itemIndex]
  self:detachAvatarView()
  self.widgets.loader_item:setVisible(false)
  local itemDef = DefMgr:getItemDef(itemId)
  if not itemDef then
    return
  end
  MiniLog("itemType is", itemType)
  if itemType == 99 or itemType == 7 or itemType == 3 then
    self:ShowItemView(itemId)
  else
    self:ShowAvatarView(itemType, itemDef.ShowId)
  end
  self:ShowLeftInfo(itemDef)
  self:ShowDetailBtn(itemType == 1)
end

function Reward_PreviewView:ShowLeftInfo(def)
  self.widgets.leftName:setText(def.Name)
  self.widgets.leftDesc:setText(def.Desc)
end

function Reward_PreviewView:ShowAvatarView(itemType, skinId)
  if not self.widgets.avatarLoader.getOrInitModelView then
    return
  end
  local modelView = self.widgets.avatarLoader:getOrInitModelView()
  if not modelView then
    return
  end
  self.ActorBodyType = itemType
  if itemType == 1 then
    local skinDef = RoleSkinCsv:get(skinId)
    self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(skinId)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(self.bodyData, 0, false)
    else
      self.bodyData:attachUIModelView(modelView, 0, false)
    end
    self.bodyData:setScale(self.define.ShowSkinSetting.actorScale)
    modelView:setRotateAngle(self.define.ShowSkinSetting.skinRotation)
    modelView:setActorPosition(self.define.ShowSkinSetting.actorComparePos1, self.define.ShowSkinSetting.actorComparePos2, self.define.ShowSkinSetting.actorComparePos3)
    local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
    self.bodyData:playAnimBySeqId(self.define.ShowSkinSetting.actorAnim)
    modelView:playEffect(self.define.ShowSkinSetting.actorEffect, 0)
    if skinDef and skinDef.ShowTimeEffect ~= nil then
      modelView:playEffect(skinDef.ShowTimeEffect, 0)
    end
  elseif itemType == 2 then
    self.bodyData = UIActorBodyManager:getAvatarBody(self.define.ShowSkinSetting.actorId, false)
    if self.bodyData then
      modelView:attachActorBody(self.bodyData, 0, false)
      self.bodyData:setScale(self.define.ShowSkinSetting.actorScale)
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAll = true,
        body = self.bodyData,
        isUse = false
      })
      local footPrintPoint = {
        x = -60,
        y = 30,
        z = 0
      }
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = skinId,
        body = self.bodyData,
        actorView = modelView,
        footPrintPoint = footPrintPoint
      })
    end
    self.bodyData:setScale(self.define.ShowSkinSetting.actorScale)
    modelView:setRotateAngle(self.define.ShowSkinSetting.skinRotation)
    modelView:setActorPosition(self.define.ShowSkinSetting.actorComparePos1, self.define.ShowSkinSetting.actorComparePos2, self.define.ShowSkinSetting.actorComparePos3)
  elseif itemType == 5 then
    self.bodyData = UIActorBodyManager:getHorseBody(skinId, false)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(self.bodyData, 0, false)
    else
      self.bodyData:attachUIModelView(modelView, 0, false)
    end
    self.bodyData:setScale(self.define.ShowSkinSetting.horseScale)
    modelView:setRotateAngle(self.define.ShowSkinSetting.horseRotation)
    modelView:setActorPosition(self.define.ShowSkinSetting.actorComparePos1, self.define.ShowSkinSetting.actorComparePos2, self.define.ShowSkinSetting.actorComparePos3)
  elseif itemType == 6 then
    local zipPath = string.format("data/http/weapon/2000_%d.zip", skinId)
    local omodPath = string.format("2000_%d/%d.omod", skinId, skinId)
    local texPath = string.format("2000_%d/%d.png_", skinId, skinId)
    local resPath = string.format("2000_%d/%d.ent", skinId, skinId)
    self.bodyData = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    if gFunc_isStdioFileExist(zipPath) and self.bodyData then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(self.bodyData, 0, false)
      else
        self.bodyData:attachUIModelView(modelView, 0, false)
      end
      modelView:setRotateAngle(self.define.ShowSkinSetting.weaponRotation)
      modelView:setActorPosition(self.define.ShowSkinSetting.actorComparePos1, self.define.ShowSkinSetting.actorWeaponPos2, self.define.ShowSkinSetting.actorComparePos3)
      self.bodyData:setScale(self.define.ShowSkinSetting.actorScale)
      self.bodyData:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
    end
  end
end

function Reward_PreviewView:detachAvatarView()
  if self.bodyData then
    local modelView = self.widgets.avatarLoader:getOrInitModelView()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(self.bodyData)
    else
      self.bodyData:detachUIModelView(modelView)
    end
    if self.ActorBodyType == 1 then
      UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    end
    self.bodyData = nil
  end
end

function Reward_PreviewView:ShowItemView(itemId)
  self.widgets.loader_item:setVisible(true)
  self.widgets.loader_item:setTexture(MiniuiGetItemIconTexture(itemId))
end

function Reward_PreviewView:ShowDetailBtn(isVisvble)
  self.widgets.btn_details:setVisible(isVisvble)
end
