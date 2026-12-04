local ItemUseSkinDefTools = {}
_G.ItemUseSkinDefTools = ItemUseSkinDefTools

function ItemUseSkinDefTools:checkChameleonUnlocked()
  return self:checkSkinOwned(35) and self:checkSkinOwned(36)
end

function ItemUseSkinDefTools:checkSkinOwned(skinId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("checkSkinOwned(): skinId = " + skinId)
  if not skinId then
    print("checkSkinOwned(): skinId nil")
    return false
  end
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  print("checkSkinOwned(): skinTime = " + skinTime)
  return skinTime ~= 0
end

function ItemUseSkinDefTools:checkSkinOwnedByItemId(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("checkSkinOwnedByItemId(): itemId = " + itemId)
  itemId = tonumber(itemId)
  if not itemId then
    print("checkSkinOwnedByItemId(): itemId nil")
    return false
  end
  if not _G.ItemUseSkinDef then
    local skinId = _G.ITEM_ID_TO_SKIN_ID[itemId]
    return self:checkSkinOwned(skinId)
  end
  local skinId = self:getSkinIDByItemID(itemId)
  return self:checkSkinOwned(skinId)
end

function ItemUseSkinDefTools:checkAvatarOwned(itemId, doNotUpdateSkinPart)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("checkAvatarOwned(): itemId = " + itemId)
  if not itemId then
    return false
  end
  itemId = tonumber(itemId)
  local ShopDataManager = GetInst("ShopDataManager")
  if not ShopDataManager then
    return false
  end
  local avatarModelID = self:getAvatarModelIDByItemID(itemId)
  if not avatarModelID then
    return false
  end
  if not doNotUpdateSkinPart then
    GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(avatarModelID)
  end
  if ShopDataManager:IsBasePart(avatarModelID) then
    return true
  else
    local partDef = ShopDataManager:GetSkinPartDefById(avatarModelID)
    if partDef then
      if partDef.ownedTime == -1 then
        return true
      elseif partDef.ownedTime == 0 then
        return false
      elseif partDef.ownedTime > 0 then
        return false
      end
    end
    return false
  end
end

function ItemUseSkinDefTools:isAvatarSkinItem(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("isAvatarSkinItem(): itemId = " + itemId)
  local skinId = _G.ITEM_ID_TO_SKIN_ID[itemId]
  return skinId and (skinId == 34 or skinId == 35 or skinId == 36) or false
end

function ItemUseSkinDefTools:isAvatarItem(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("isAvatarItem(): itemId = " + itemId)
  if not itemId then
    return false
  end
  local ItemUseSkinDef = _G.ItemUseSkinDef
  itemId = tonumber(itemId)
  local element = ItemUseSkinDef[itemId]
  print("isAvatarItem(): element = " + element)
  if not element then
    return false
  end
  local tostring = _G.tostring
  if tostring(element.Uin) == "" or tostring(element.ModelID) == "" or tostring(element.Tag) == "" or tostring(element.Day) == "" then
    return false
  end
  print("isAvatarItem(): is avatar item")
  return true
end

function ItemUseSkinDefTools:isChameleonSkin(skinId)
  return skinId == 34 or skinId == 35 or skinId == 36
end

function ItemUseSkinDefTools:isChameleonSkinItem(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  return itemId == 20411 or itemId == 20412 or itemId == 20413
end

function ItemUseSkinDefTools:isPermanentSkinItem(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("isPermanentSkinItem(): itemId = " + itemId)
  if not itemId then
    return false
  end
  itemId = tonumber(itemId)
  local element = _G.ItemUseSkinDef[itemId]
  print("isPermanentSkinItem(): element = " + element)
  return element and element.ExpireTimeType == 3 or false
end

function ItemUseSkinDefTools:getSkinIDByItemID(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  print("getSkinIDByItemID(): type(itemId) = ", type(itemId))
  itemId = tonumber(itemId)
  print("getSkinIDByItemID(): type(itemId) = ", type(itemId))
  local element = _G.ItemUseSkinDef[itemId]
  print("getSkinIDByItemID(): element = " + element)
  if not element then
    return nil
  end
  if type(element.SkinID) == "string" and #element.SkinID <= 0 then
    return nil
  end
  return element.SkinID
end

function ItemUseSkinDefTools:getAvatarModelIDByItemID(itemId)
  local print = Android:Localize(Android.SITUATION.QRCODE_SCANNER)
  local element = _G.ItemUseSkinDef[itemId]
  print("getAvatarModelIDByItemID(): element = " + element)
  if not element then
    return nil
  end
  if type(element.ModelID) == "string" and #element.ModelID <= 0 then
    return nil
  end
  return element.ModelID
end

function ItemUseSkinDefTools:isMiniCoin(itemId)
  return itemId == 10002
end

function ItemUseSkinDefTools:isMiniBean(itemId)
  return itemId == 10000
end

function ItemUseSkinDefTools:getItemIDBySkinID(skinId, tag)
  local itemId
  local iusd = _G.ItemUseSkinDef
  for k, v in pairs(iusd) do
    if v.Tag and tag == v.Tag and v.SkinID and skinId == v.SkinID then
      itemId = k
      break
    end
  end
  return itemId
end

function ItemUseSkinDefTools:getItemIDByAvtModelID(modelid)
  local itemId
  local iusd = _G.ItemUseSkinDef
  for k, v in pairs(iusd) do
    if v.ModelID and modelid == v.ModelID and v.Tag and 4 == v.Tag and v.Day and 0 == v.Day then
      itemId = k
      break
    end
  end
  return itemId
end

function ItemUseSkinDefTools:getSkinQuality(skinid)
  local itemId = ItemUseSkinDefTools:getItemIDBySkinID(skinid, 6)
  if not itemId then
    return 1
  end
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef then
    return 1
  end
  if itemDef.QualityLevel and itemDef.QualityLevel ~= 0 then
    return itemDef.QualityLevel
  end
  return 1
end

function ItemUseSkinDefTools:getAvatarQuality(modelid)
  local itemId = ItemUseSkinDefTools:getItemIDByAvtModelID(modelid)
  if not itemId then
    return 1
  end
  local itemDef = ItemDefCsv:get(itemId)
  if not itemDef then
    return 1
  end
  if itemDef.QualityLevel and itemDef.QualityLevel ~= 0 then
    return itemDef.QualityLevel
  end
  return 1
end

function ItemUseSkinDefTools:getItemQuality(itemid)
  local itemDef = ItemDefCsv:get(itemid)
  if not itemDef then
    return 1
  end
  if itemDef.QualityLevel and itemDef.QualityLevel ~= 0 then
    return itemDef.QualityLevel
  end
  return 1
end
