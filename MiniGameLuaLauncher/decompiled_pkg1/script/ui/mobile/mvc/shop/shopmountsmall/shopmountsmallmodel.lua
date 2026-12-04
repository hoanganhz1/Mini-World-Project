local ShopMountsMallModel = Class("ShopMountsMallModel", ClassList.UIBaseModel)

function ShopMountsMallModel:Create(param)
  return ClassList.ShopMountsMallModel.new(param)
end

function ShopMountsMallModel:Init()
  self.data.rideHorseIdList = {}
  self.data.curSelectRideId = 1
  self.data.curSelectRideBaseId = 1
  self.data.giftPrizeList = {}
  self.data.mountsGiftConfig = {}
  self.data.probabilityInfo = {}
end

function ShopMountsMallModel:SetRideHorseIdList(list)
  self.data.rideHorseIdList = {}
  self.data.rideHorseIdList = list
end

function ShopMountsMallModel:GetRideHorseIdList()
  return self.data.rideHorseIdList
end

function ShopMountsMallModel:GetRideHorseId()
  return self.data.rideHorseIdList[1]
end

function ShopMountsMallModel:GetIndexByRideHorseId(id)
  for i, v in pairs(self.data.rideHorseIdList) do
    if v == id then
      return i
    end
  end
  return 1
end

function ShopMountsMallModel:GetCurSelectRideId()
  return self.data.curSelectRideId
end

function ShopMountsMallModel:SetCurSelectRideId(id)
  self.data.curSelectRideId = id
end

function ShopMountsMallModel:GetCurSelectRideBaseId()
  return self.data.curSelectRideBaseId
end

function ShopMountsMallModel:SetCurSelectRideBaseId(id)
  self.data.curSelectRideBaseId = id
end

function ShopMountsMallModel:UpdateMountsGiftData(mountId)
  local hasProbabilityInfo = false
  for i, v in pairs(ns_mount_mall_config) do
    if v.mountid == mountId then
      self.data.mountsGiftConfig[mountId] = v
      self:UpdatePrizeList(v.giftid, mountId)
      local curLang = get_game_lang()
      local probability_key = "probability" .. curLang
      if v[probability_key] then
        self.data.probabilityInfo[mountId] = loadstring("return " .. v[probability_key])()
        hasProbabilityInfo = true
      end
      break
    end
  end
  return hasProbabilityInfo
end

function ShopMountsMallModel:UpdatePrizeList(giftId, horseId)
  local giftList = ns_business_config.gift_mall.welfare_gift_to_id[giftId]
  local allItems = {}
  if giftList then
    if giftList.must_item then
      for _, gift_item in ipairs(giftList.must_item) do
        local itemdef = ItemDefCsv:get(gift_item.id)
        local quality = itemdef.ShowQuality + 1
        local mustItemCount = gift_item.max == gift_item.min and gift_item.max or 0
        table.insert(allItems, {
          itemId = gift_item.id,
          rank = quality,
          itemNum = mustItemCount
        })
      end
    end
    if giftList.random_item then
      for _, gift_item in ipairs(giftList.random_item) do
        local itemdef = ItemDefCsv:get(gift_item.id)
        local quality = itemdef.ShowQuality + 1
        table.insert(allItems, {
          itemId = gift_item.id,
          rank = quality,
          itemNum = gift_item.num
        })
      end
    end
  end
  self.data.giftPrizeList[horseId] = allItems
end

function ShopMountsMallModel:GetMountsGiftData(mountId)
  return self.data.mountsGiftConfig[mountId]
end

function ShopMountsMallModel:GetFruitLotteryCount()
  return AccountManager:getAccountData():getAccountItemNum(10012)
end

function ShopMountsMallModel:GetPrizeList(horseId)
  return self.data.giftPrizeList[horseId]
end

function ShopMountsMallModel:GetProbabilityInfo(horseId)
  local probabilityInfo = self.data.probabilityInfo[horseId]
  local probabilityList = {}
  local probabilityRule = ""
  local needShow = false
  local curLang = get_game_lang()
  local title_key = "title_0"
  if probabilityInfo and next(probabilityInfo) then
    needShow = true
    for i = 1, #probabilityInfo do
      local itemNode = {}
      if probabilityInfo[i][title_key] and probabilityInfo[i].value then
        itemNode.title = probabilityInfo[i][title_key]
        itemNode.value = probabilityInfo[i].value
        table.insert(probabilityList, itemNode)
      else
        probabilityRule = probabilityInfo[i][1]
      end
    end
  end
  return needShow, probabilityList, probabilityRule
end

function ShopMountsMallModel:AddDrawRecord(recordList)
  if not recordList or not next(recordList) then
    return
  end
  local recordHistory = getkv("GoldenFruitDrawRecord") or {}
  local now = getServerTime()
  for i = 1, #recordHistory do
    if 1000 < i or recordHistory[i].drawTime and now - recordHistory[i].drawTime >= 2592000 then
      recordHistory[i] = nil
    end
  end
  local index = #recordHistory
  for i = 1, #recordList do
    index = index + 1
    table.insert(recordHistory, index, recordList[i])
  end
  setkv("GoldenFruitDrawRecord", recordHistory)
end
