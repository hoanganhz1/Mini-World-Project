local Exchange_ShopView = Class("Exchange_ShopView", ClassList.UIBaseView)

function Exchange_ShopView:Create(param)
  return ClassList.Exchange_ShopView.new(param)
end

function Exchange_ShopView:Init(param)
  self.super:Init(param)
end

function Exchange_ShopView:InitView()
  self.widgets.loader_cheap_bg:setURL("ui/mobile/texture0/bigtex/img_ShopGashaponbg_shop.png")
end

function Exchange_ShopView:ShowTitlePic(type)
  if type == self.define.ChangeType.fragment then
    local mgr = GetInst("GashponManger")
    mgr:setLanguageTexture(self.widgets.loader_title, "fragment_shop.png")
  else
    local mgr = GetInst("GashponManger")
    mgr:setLanguageTexture(self.widgets.loader_title, "exchange_shop.png")
  end
end

function Exchange_ShopView:showOwnItemInfo(itemId)
  local iconUrl = MiniuiGetItemIconTexture(itemId) or ""
  local itemNum = AccountManager:getAccountData():getAccountItemNum(itemId) or 0
  self.widgets.OwnIcon:setTexture(iconUrl)
  self.widgets.OwnNum:setText(itemNum)
end

function Exchange_ShopView:ShopItemRenderer(obj, itemInfo, selectIndex)
  local item = tolua.cast(obj, "miniui.GButton")
  local tipsBg = item:getChild("img_tips")
  local txt_tips = item:getChild("title_info05")
  local icon = item:getChild("loader_icon")
  local iconName = item:getChild("title_info06")
  local itemDef = DefMgr:getItemDef(itemInfo.itemid1)
  if not itemDef then
    return
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  if skinTime == -1 then
    tipsBg:setVisible(true)
    txt_tips:setVisible(true)
  else
    tipsBg:setVisible(false)
    txt_tips:setVisible(false)
  end
  iconName:setText(itemDef.Name)
  local def = GetInst("ShopService"):GetDef()
  local picId = itemInfo.itemid1
  local picUrl = itemInfo.picadd or ""
  local filePath = string.format(def.gashaponExchangeShopPicPath, picId .. "_" .. trimUrlFile(picUrl))
  local texName = check_http_image_jpg(filePath)
  
  local function finishCb()
    if icon and not tolua.isnull(icon) then
      icon:setIcon(texName)
    end
  end
  
  if gFunc_isStdioFileExist(filePath) then
    if finishCb then
      finishCb(filePath)
    end
  else
    local function downloadFinish()
      if filePath and gFunc_isStdioFileExist(filePath) and finishCb then
        finishCb(filePath)
      end
    end
    
    ns_http.func.downloadPng(picUrl, filePath, nil, nil, downloadFinish)
  end
  if itemInfo.index == selectIndex then
    item:getController("c1"):setSelectedIndex(1)
  else
    item:getController("c1"):setSelectedIndex(0)
  end
end

function Exchange_ShopView:RefreshShopListItem(obj, itemInfo)
  local item = tolua.cast(obj, "miniui.GButton")
  local shopItemlist = self.widgets.list_commodity
  local gird_index = shopItemlist:getChildIndex(item) + 1
  local items = shopItemlist:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    if gird_index == i then
      obj:getController("c1"):setSelectedIndex(1)
    else
      obj:getController("c1"):setSelectedIndex(0)
    end
  end
  self:ShowLeftInfo(itemInfo)
end

function Exchange_ShopView:ShowLeftInfo(itemInfo)
  local iconUrl = MiniuiGetItemIconTexture(itemInfo.costid) or ""
  self.widgets.costIcon:setTexture(iconUrl)
  self.widgets.cosetNum:setText(itemInfo.costnum)
  local itemDef = DefMgr:getItemDef(itemInfo.itemid1)
  if not itemDef or itemDef.ShowId <= 0 then
    return
  end
  self:ShowAvatarView(itemDef.ShowId)
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  self:isSkinOwned(skinTime == -1)
end

function Exchange_ShopView:ShowAvatarView(ShowId)
  self:detachAvatarView()
  self.bodyData = UIActorBodyManager:getSkinBodyWithoutCache(ShowId)
  if not self.widgets.avatarLoader.getOrInitModelView then
    return
  end
  local modelView = self.widgets.avatarLoader:getOrInitModelView()
  if modelView then
    modelView:attachActorBody(self.bodyData, 0, false)
  end
  self.bodyData:playAnimBySeqId(self.define.ShowSkinSetting.actorAnim)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(ShowId)
  modelView:playEffect(self.define.ShowSkinSetting.actorEffect, 0)
  if skinDef and skinDef.ShowTimeEffect ~= nil then
    modelView:playEffect(skinDef.ShowTimeEffect, 0)
  end
end

function Exchange_ShopView:detachAvatarView()
  if self.bodyData then
    local modelView = self.widgets.avatarLoader:getOrInitModelView()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(self.bodyData)
    else
      self.bodyData:detachUIModelView(modelView)
    end
    UIActorBodyManager:releaseSkinBodyWithoutCache(self.bodyData)
    self.bodyData = nil
  end
end

function Exchange_ShopView:isSkinOwned(isOwnd)
  if isOwnd then
    self.root:getController("c1"):setSelectedIndex(1)
  else
    self.root:getController("c1"):setSelectedIndex(0)
  end
end
