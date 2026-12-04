local ShopGiftModel = Class("ShopGiftModel", ClassList.UIBaseModel)

function ShopGiftModel:Create(param)
  return ClassList.ShopGiftModel.new(param)
end

function ShopGiftModel:Init()
  self.data.GiftList = {}
  self.data.BuyItemIndex = 0
end

function ShopGiftModel:Refresh()
end

function ShopGiftModel:UpdateGiftData(data)
end

function ShopGiftModel:CheckItemOwned(itemDef)
  local itemType = itemDef.ShowType
  if 0 < itemType and itemType < 7 then
    if itemType == 1 then
      return self:CheckSkinOwned(itemDef)
    elseif itemType == 2 then
      return self:CheckRiderOwned(itemDef)
    elseif itemType == 3 then
      return self:CheckAvatarOwned(itemDef)
    elseif itemType == 6 then
      return self:CheckWeaponOwned(itemDef)
    end
  end
  return false
end

function ShopGiftModel:SetMultipleLanguageInfo(giftList)
  local gift_mall_data = ns_business_config.gift_mall
  local mul_lang_data = gift_mall_data.welfare_gift_mul_lang or {}
  for _key, giftInfo in pairs(giftList) do
    for k, v in pairs(mul_lang_data) do
      if giftInfo.giftitem_id == v.giftitem_id then
        local lang_now = get_game_lang()
        local giftNameKey = "giftname" .. lang_now
        local descKey = "description" .. lang_now
        local luckyDescKey = "luckydescription" .. lang_now
        if v[giftNameKey] then
          giftInfo.giftname = v[giftNameKey]
        end
        if v[descKey] then
          giftInfo.description = v[descKey]
        end
        if v[luckyDescKey] then
          giftInfo.luckydescription = v[luckyDescKey]
        end
        break
      end
    end
  end
end

function ShopGiftModel:CheckWeaponOwned(itemDef)
  local skinId = itemDef.ShowId
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(skinId)
  if weaponSkinTime < 0 then
    return true
  end
  return false
end

function ShopGiftModel:CheckSkinOwned(itemDef)
  local skinTime = AccountManager:getAccountData():getSkinTime(itemDef.ShowId)
  return skinTime < 0
end

function ShopGiftModel:CheckRiderOwned(itemDef)
  local riderInfo = AccountManager:getAccountData():getHorseLevel_all(itemDef.ShowId)
  if riderInfo and next(riderInfo) and riderInfo[1].ExpireTime and riderInfo[1].ExpireTime == 0 then
    local level = AccountManager:getAccountData():getHorseLevel(itemDef.ShowId)
    return level ~= -1
  end
  return false
end

function ShopGiftModel:CheckAvatarOwned(itemDef)
  local owned = ItemUseSkinDefTools:isAvatarItem(itemDef.ID) and ItemUseSkinDefTools:checkAvatarOwned(itemDef.ID, true)
  return owned
end

function ShopGiftModel:ManageGiftData(callback)
  print("ShopGiftModel:ManageGiftData ext")
  local giftList = {}
  local date = os.date("*t", os.time())
  local nextZeroTimes = GetInst("TimerUtil"):GetNextZeroTime()
  nextZeroTimes[1] = nextZeroTimes.day
  nextZeroTimes[2] = nextZeroTimes.week
  nextZeroTimes[3] = nextZeroTimes.month
  if #self.data.GiftList > 0 then
    for i, v in pairs(self.data.GiftList) do
      local time_enabled = os.time() > v.online and os.time() < v.offline
      local tVers = string.split(v.ver, "-")
      v.version_min = tVers[1]
      v.version_max = tVers[2]
      local checkTb = copy_table(v)
      checkTb.langs = v.lang
      checkTb.countrys = v.country
      checkTb.lang = nil
      checkTb.country = nil
      v.ownedItems = {}
      local apiid_ver_enabled = check_apiid_ver_conditions(checkTb)
      if time_enabled and apiid_ver_enabled then
        local typeLimitInfo = GetInst("ShopDataManager"):GetUserLotteryGiftLimit(v.limittime)
        v.limitUsed = typeLimitInfo and typeLimitInfo.buy_list and typeLimitInfo.buy_list[v.giftitem_id] and typeLimitInfo.buy_list[v.giftitem_id].times or 0
        v.refreshTime = nextZeroTimes[v.limittime] or nil
        local totalDiscount = 0
        local ownedItemIds = {}
        local isOwnedAllItem = true
        local allItems = {}
        if v.detail then
          if v.detail.must_item then
            for _, gift_item in ipairs(v.detail.must_item) do
              local itemdef = ItemDefCsv:get(gift_item.id)
              local quality = itemdef.ShowQuality + 1
              if v.show_type == 1 then
                quality = self.define.flagType.MUST
              end
              local mustItemCount = gift_item.max == gift_item.min and gift_item.max or 0
              if not gift_item.max == gift_item.min then
                print([[
sundy--->>ERROR<< 
--code_func >>ShopGiftModel:ManageGiftData<< 
--reason: MUST ITEM COUNT >>MAX != MIN<< 
----itemCfg = >>>]], gift_item)
              end
              local bOwned = self:CheckItemOwned(itemdef)
              if quality == 6 then
                bOwned = false
              end
              if bOwned then
                table.insert(ownedItemIds, gift_item.id)
                if v.discount and 1 >= v.discount then
                  local discountPrice = gift_item.ori * v.discount
                  totalDiscount = totalDiscount + discountPrice
                end
              else
                isOwnedAllItem = false
              end
              table.insert(allItems, {
                id = gift_item.id,
                tag = quality,
                count = mustItemCount,
                isOwned = bOwned
              })
            end
            v.disCountPrice = v.price
            v.discountNum = 0
            v.isOwnedAllGrops = isOwnedAllItem
            if 0 < totalDiscount then
              totalDiscount = math.floor(totalDiscount)
              v.disCountPrice = v.price - totalDiscount
              v.discountNum = totalDiscount
              v.ownedItems = ownedItemIds
            end
            if v.disCountPrice > v.price then
              v.disCountPrice = v.price
            end
          end
          if v.detail.random_item then
            for _, gift_item in ipairs(v.detail.random_item) do
              local itemdef = ItemDefCsv:get(gift_item.id)
              local quality = itemdef.ShowQuality + 1
              local bOwned = self:CheckItemOwned(itemdef)
              if quality == 6 then
                bOwned = false
              end
              if bOwned then
                table.insert(ownedItemIds, gift_item.id)
                if v.discount and 1 >= v.discount then
                  local discountPrice = gift_item.ori * v.discount
                  totalDiscount = totalDiscount + discountPrice
                end
              else
                isOwnedAllItem = false
              end
              table.insert(allItems, {
                id = gift_item.id,
                tag = quality,
                count = gift_item.num,
                isOwned = bOwned
              })
            end
            v.disCountPrice = v.price
            v.discountNum = 0
            v.isOwnedAllGrops = isOwnedAllItem
            if 0 < totalDiscount then
              totalDiscount = math.floor(totalDiscount)
              v.disCountPrice = v.price - totalDiscount
              v.discountNum = totalDiscount
              v.ownedItems = ownedItemIds
            end
            if v.disCountPrice > v.price then
              v.disCountPrice = v.price
            end
          end
        end
        v.propData = allItems
        if v.limit == v.limitUsed and v.limitshow == 0 then
        else
          table.insert(giftList, v)
        end
      end
    end
  end
  table.sort(giftList, function(a, b)
    return a.sort < b.sort
  end)
  self:SetMultipleLanguageInfo(giftList)
  self.data.GiftList = giftList
  print("allGiftList:", giftList)
  if callback then
    callback()
  end
end

function ShopGiftModel:UpdateGropOwnedInfo(data)
  self:ManageGiftData()
  print("\230\155\180\230\150\176\229\144\142\231\154\132giftData = ", self.data.GiftList)
end

function ShopGiftModel:LoadGiftDataList(callback)
  self.data.GiftList = {}
  if ns_business_config.gift_mall then
    local mallData = ns_business_config.gift_mall.welfare_gift_mall
    if mallData then
      self.data.GiftList = mallData
      self:ManageGiftData(callback)
    end
  end
end

function ShopGiftModel:GetGiftDataList()
  return self.data.GiftList
end

function ShopGiftModel:GetGiftDataByID(index)
  for i, v in pairs(self.data.GiftList) do
    if index == v.giftid then
      return v
    end
  end
  return nil
end

function ShopGiftModel:GetGiftDataByIndex(index)
  return self.data.GiftList[index]
end

function ShopGiftModel:GetGiftKeyByID(index)
  for i, v in pairs(self.data.GiftList) do
    if index == v.giftid then
      return i
    end
  end
  return 0
end

function ShopGiftModel:RemoveGiftByIndex(index)
  table.remove(self.data.GiftList, index)
end

function ShopGiftModel:GetPropDataByIndex(index)
  if self.data.GiftList[index] and self.data.GiftList[index].propData then
    return self.data.GiftList[index].propData
  else
    return nil
  end
end

function ShopGiftModel:GetBuyGiftIndex()
  return self.data.BuyGiftIndex
end

function ShopGiftModel:SetBuyGiftIndex(index)
  self.data.BuyGiftIndex = index
end

function ShopGiftModel:GetGiftBuyEnabled(data)
  if data and data.limittime and data.limittime > 0 then
    return data.limitUsed < data.limit
  end
  return true
end
