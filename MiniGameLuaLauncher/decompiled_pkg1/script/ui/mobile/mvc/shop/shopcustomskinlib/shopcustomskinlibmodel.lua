local ShopCustomSkinLibModel = Class("ShopCustomSkinLibModel", ClassList.UIBaseModel)

function ShopCustomSkinLibModel:Create(param)
  return ClassList.ShopCustomSkinLibModel.new(param)
end

function ShopCustomSkinLibModel:Init()
  self.data.tabOpenList = {}
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.curTabType = 1
  self.data.curPartType = self.define.dress.partTypes[1].partType
  self.data.tryOnSkinParts = {}
  self.data.curPartIndex = 0
  self.data.curPartSortType = self.define.sortType.default
  self.data.skinSeatInfo = {}
  self.data.curSkinCellIndex = 0
  self.data.curSkinItemIndex = 0
  self.data.recommendPart = {}
  self.data.recommendIndex = 0
  self.data.AvatarVIP = nil
  self.data.NotAvailableAvatar = nil
  self.data.AvatarVIPRenew = true
  self.data.RecommendedList = {}
  self.data.RecommendedIndex = 0
end

function ShopCustomSkinLibModel:RepAiRecommend()
  self.data.recommendPart = {}
  local recommendPart = {}
  if AccountManager.request_ai_recommend_skin_list then
    local code, ret = AccountManager:request_ai_recommend_skin_list(generateRequestID(), "work_foreign_ecpm")
    print("RandomBtnClicked1", code, ret)
    print("RandomBtnClicked2", generateRequestID(), "work_foreign_ecpm")
    if code == ErrorCode.OK then
      ret = JSON:decode(ret)
      if ret and ret.code ~= 0 then
        return
      end
      if ret and ret.data and ret.data.skin_list then
        self.data.recommendPart = ret.data.skin_list
      end
      GetInst("UIManager"):GetCtrl("ShopCustomSkinLib"):RandomBtnClicked()
    else
      print("RandomBtnClicked", code, ret)
    end
  else
    print("RandomBtnClicked error request_ai_recommend_skin_list nil")
  end
end

function ShopCustomSkinLibModel:GetRecommendPart()
  return self.data.recommendPart
end

function ShopCustomSkinLibModel:SetRecommendedList(list)
  self.data.RecommendedList = list
  self.data.RecommendedIndex = 0
end

function ShopCustomSkinLibModel:GetPartList()
  local list = self:GetRecommendedList()
  local partList = {}
  local cur_index = 0
  if next(list) then
    local totalNum = #list
    local index = self:GetRecommendedIndex() + 1
    if totalNum < index then
      index = 1
    end
    cur_index = index
    local itemSkin = list[index]
    partList = itemSkin.avatar_list
    self:SetRecommendedIndex(index)
  else
    local randomSkins = GetInst("ShopConfig"):GetRandomSkins()
    local randomIndex = math.random(1, #randomSkins)
    local itemSkin = randomSkins[randomIndex]
    partList = itemSkin.id
  end
  return partList, cur_index
end

function ShopCustomSkinLibModel:GetPartListStr(partList)
  local tipsList = ""
  if type(partList) == "table" then
    for _, partId in pairs(partList) do
      tipsList = tipsList .. partId .. ","
    end
    return tipsList
  else
    return partList
  end
  return tipsList
end

function ShopCustomSkinLibModel:GetRecommendedList()
  return self.data.RecommendedList
end

function ShopCustomSkinLibModel:GetRecommendedIndex()
  return self.data.RecommendedIndex
end

function ShopCustomSkinLibModel:SetRecommendedIndex(index)
  self.data.RecommendedIndex = index
end

function ShopCustomSkinLibModel:SetCurSkinIndex(cellIndex, itemIndex)
  self.data.curSkinCellIndex = cellIndex
  self.data.curSkinItemIndex = itemIndex
end

function ShopCustomSkinLibModel:GetCurSkinIndex()
  return self.data.curSkinCellIndex, self.data.curSkinItemIndex
end

function ShopCustomSkinLibModel:OrganizeSkinSeatInfo()
  self.data.skinSeatInfo = {}
  
  local function getInfoFunc()
    if GetInst("ShopDataManager").UpdatePlayerUsingSeatInfo then
      GetInst("ShopDataManager"):InitSkinSeatInfos_Wear()
      GetInst("ShopDataManager"):UpdatePlayerUsingSeatInfo()
    else
      GetInst("ShopDataManager"):InitPlayerUsingSeatInfo()
    end
  end
  
  if threadpool.running then
    getInfoFunc()
  else
    threadpool:work(getInfoFunc)
  end
  local skinSeatInfos = GetInst("ShopDataManager"):GetSkinSeatInfos()
  
  local function add(seatType)
    if not skinSeatInfos[seatType] then
      return
    end
    local titleId = self.define.seat.titleId[seatType]
    table.insert(self.data.skinSeatInfo, titleId)
    local seatInfo = skinSeatInfos[seatType]
    local groupSeatInfo = {}
    local groupSeatMaxNum = self.define.seat.groupSeatMaxNum
    local seatEmptyNum = 0
    local seatUnOpenIndex = 0
    if seatType == self.define.seat.seatType.normal then
      local wearInfo = skinSeatInfos[self.define.seat.seatType.wear]
      if wearInfo and wearInfo.currentWearSeat then
        table.insert(groupSeatInfo, 1, wearInfo)
      else
        table.insert(groupSeatInfo, 1, {})
      end
    end
    for i = 1, #seatInfo do
      local aSeatInfo = seatInfo[i]
      if seatType == self.define.seat.seatType.ar and aSeatInfo and aSeatInfo.def then
        aSeatInfo.def.uploadState = GetInst("ShopService"):GetARTextureState(AccountManager:getUin(), aSeatInfo.def.seatid)
        GetInst("ShopService"):CheckAndResetArSkinUploadState(AccountManager:getUin(), aSeatInfo.def.seatid)
      end
      if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
        if groupSeatMaxNum > #groupSeatInfo then
          aSeatInfo.seatType = seatType
          table.insert(groupSeatInfo, aSeatInfo)
        elseif #groupSeatInfo == groupSeatMaxNum then
          table.insert(self.data.skinSeatInfo, groupSeatInfo)
          groupSeatInfo = {}
          aSeatInfo.seatType = seatType
          table.insert(groupSeatInfo, aSeatInfo)
        end
      end
      if aSeatInfo.isEmpty then
        seatEmptyNum = seatEmptyNum + 1
      end
      if not aSeatInfo.isOpen and seatUnOpenIndex == 0 then
        seatUnOpenIndex = i
      end
    end
    if 0 < seatEmptyNum then
      if groupSeatMaxNum > #groupSeatInfo then
        table.insert(groupSeatInfo, {
          isEmpty = true,
          emptyNum = seatEmptyNum,
          seatType = seatType
        })
      elseif #groupSeatInfo == groupSeatMaxNum then
        table.insert(self.data.skinSeatInfo, groupSeatInfo)
        groupSeatInfo = {}
        table.insert(groupSeatInfo, {
          isEmpty = true,
          emptyNum = seatEmptyNum,
          seatType = seatType
        })
      end
    end
    if 0 < seatUnOpenIndex then
      if groupSeatMaxNum > #groupSeatInfo then
        table.insert(groupSeatInfo, {
          isUnOpen = true,
          unOpenIndex = seatUnOpenIndex,
          seatType = seatType
        })
      elseif #groupSeatInfo == groupSeatMaxNum then
        table.insert(self.data.skinSeatInfo, groupSeatInfo)
        groupSeatInfo = {}
        table.insert(groupSeatInfo, {
          isUnOpen = true,
          unOpenIndex = seatUnOpenIndex,
          seatType = seatType
        })
      end
    end
    if 0 < #groupSeatInfo then
      table.insert(self.data.skinSeatInfo, groupSeatInfo)
    end
  end
  
  add(self.define.seat.seatType.normal)
  add(self.define.seat.seatType.ar)
  print("seat.seatType.normal skinSeatInfo", self.data.skinSeatInfo[2])
end

function ShopCustomSkinLibModel:GetSkinSeatInfo()
  return self.data.skinSeatInfo
end

function ShopCustomSkinLibModel:SetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end

function ShopCustomSkinLibModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function ShopCustomSkinLibModel:OrganizeSkinPartDefs()
  if self.data.curPartSortType == self.define.sortBaseType.default then
    local skinPartDefs, skinPartTypeDefs = GetInst("ShopDataManager"):GetSkinLibV2DefaultSortDef()
    if skinPartDefs and skinPartTypeDefs then
      self.data.skinPartDefs = skinPartDefs
      self.data.skinPartTypeDefs = skinPartTypeDefs
      return
    end
  end
  self.data.skinPartDefs = {}
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  for i = 1, #srcSkinPartDefs do
    if not GetInst("ShopDataManager"):IsBasePart(srcSkinPartDefs[i].ModelID) then
      table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
    end
  end
  self:SortSkinPartDefs(self.data.curPartSortType)
end

function ShopCustomSkinLibModel:GetCurPartSortType()
  return self.data.curPartSortType
end

function ShopCustomSkinLibModel:SetCurPartSortType(curPartSortType)
  self.data.curPartSortType = curPartSortType
end

function ShopCustomSkinLibModel:SortSkinPartDefs(sortType)
  local function calDefaultSortWeight(skinDef1, skinDef2)
    local weight1 = 0
    
    local weight2 = 0
    if skinDef1 and skinDef2 then
      if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef1.ModelID) and GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(skinDef1.ModelID) == 0 then
        weight1 = weight1 + self.define.part.sortBase1
      end
      if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef2.ModelID) and GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(skinDef2.ModelID) == 0 then
        weight2 = weight2 + self.define.part.sortBase1
      end
      if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef1.ModelID) then
        weight1 = weight1 + self.define.part.sortBase2
      end
      if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef2.ModelID) then
        weight2 = weight2 + self.define.part.sortBase2
      end
      weight1 = weight1 + skinDef1.ModelID
      weight2 = weight2 + skinDef2.ModelID
    end
    return weight1, weight2
  end
  
  local function defaultSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = calDefaultSortWeight(skinDef1, skinDef2)
    if weight2 < weight1 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function timeSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = calDefaultSortWeight(skinDef1, skinDef2)
    if weight1 < weight2 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function getPriceWeight(skinDef1, skinDef2)
    local weight1 = 0
    local weight2 = 0
    if skinDef1.CostType == self.define.costType.bean then
      weight1 = weight1 - self.define.part.sortBase1
    end
    if skinDef2.CostType == self.define.costType.bean then
      weight2 = weight2 - self.define.part.sortBase1
    end
    if skinDef1.CostType == self.define.costType.coin then
      weight1 = weight1 - self.define.part.sortBase2
    end
    if skinDef2.CostType == self.define.costType.coin then
      weight2 = weight2 - self.define.part.sortBase2
    end
    weight1 = weight1 + skinDef1.Num
    weight2 = weight2 + skinDef2.Num
    return weight1, weight2
  end
  
  local function priceRiseSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = getPriceWeight(skinDef1, skinDef2)
    if weight1 < weight2 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function priceDropSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = getPriceWeight(skinDef1, skinDef2)
    if weight2 < weight1 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function priceSortFuc(sortType)
    local limitSkinPartDefs = {}
    local activitySkinPartDefs = {}
    local normalSkinPartDefs = {}
    for i = 1, #self.data.skinPartDefs do
      local aDef = self.data.skinPartDefs[i]
      local stateDef = GetInst("ShopDataManager").define
      if GetInst("ShopDataManager"):GetSkinPartLimitSaveState(aDef.ModelID) == stateDef.skinPartLimitSaleTag or GetInst("ShopDataManager"):GetSkinPartLimitSaveState(aDef.ModelID) == stateDef.skinPartLimitBuyTag then
        table.insert(limitSkinPartDefs, aDef)
      elseif GetInst("ShopDataManager"):GetSkinPartLimitSaveState(aDef.ModelID) == stateDef.skinPartActivityGetTag then
        table.insert(activitySkinPartDefs, aDef)
      else
        table.insert(normalSkinPartDefs, aDef)
      end
    end
    if sortType == self.define.sortType.priceRise then
      table.sort(normalSkinPartDefs, priceRiseSortFuc)
    elseif sortType == self.define.sortType.priceDrop then
      table.sort(normalSkinPartDefs, priceDropSortFuc)
    end
    self.data.skinPartDefs = {}
    for i = 1, #normalSkinPartDefs do
      local aDef = normalSkinPartDefs[i]
      table.insert(self.data.skinPartDefs, aDef)
    end
    for i = 1, #limitSkinPartDefs do
      local aDef = limitSkinPartDefs[i]
      table.insert(self.data.skinPartDefs, aDef)
    end
    for i = 1, #activitySkinPartDefs do
      local aDef = activitySkinPartDefs[i]
      table.insert(self.data.skinPartDefs, aDef)
    end
  end
  
  local function sexFirstSortFuc(sexType1, sexType2)
    table.sort(self.data.skinPartDefs, defaultSortFuc)
    local skinPartDefs = {}
    for i = 1, #self.data.skinPartDefs do
      local aDef = self.data.skinPartDefs[i]
      if aDef.Sex == sexType1 then
        table.insert(skinPartDefs, aDef)
      end
    end
    for i = 1, #self.data.skinPartDefs do
      local aDef = self.data.skinPartDefs[i]
      if aDef.Sex ~= sexType1 and aDef.Sex ~= sexType2 then
        table.insert(skinPartDefs, aDef)
      end
    end
    for i = 1, #self.data.skinPartDefs do
      local aDef = self.data.skinPartDefs[i]
      if aDef.Sex == sexType2 then
        table.insert(skinPartDefs, aDef)
      end
    end
    self.data.skinPartDefs = skinPartDefs
  end
  
  local function maleFirstSortFuc()
    sexFirstSortFuc(1, 2)
  end
  
  local function famaleFirstSortFuc()
    sexFirstSortFuc(2, 1)
  end
  
  local function ownedFirstSortFunc(skinDef1, skinDef2)
    if skinDef1.ownedTime ~= 0 or skinDef2.ownedTime ~= 0 then
      if skinDef1.ownedTime == -1 or skinDef2.ownedTime == -1 then
        if skinDef1.ownedTime == skinDef2.ownedTime then
          if (skinDef1.serverData and skinDef1.serverData.CreateTime or 0) > (skinDef2.serverData and skinDef2.serverData.CreateTime or 0) then
            return true
          elseif (skinDef1.serverData and skinDef1.serverData.CreateTime or 0) == (skinDef2.serverData and skinDef2.serverData.CreateTime or 0) then
            return timeSortFuc(skinDef1, skinDef2)
          else
            return false
          end
        end
        if skinDef1.ownedTime == -1 and skinDef2.ownedTime ~= -1 then
          return true
        end
        if skinDef1.ownedTime ~= -1 and skinDef2.ownedTime == -1 then
          return false
        end
      end
      if skinDef1.ownedTime ~= 0 and skinDef2.ownedTime ~= 0 then
        if (skinDef1.serverData and skinDef1.serverData.CreateTime or 0) > (skinDef2.serverData and skinDef2.serverData.CreateTime or 0) then
          return true
        elseif (skinDef1.serverData and skinDef1.serverData.CreateTime or 0) == (skinDef2.serverData and skinDef2.serverData.CreateTime or 0) then
          return timeSortFuc(skinDef1, skinDef2)
        else
          return false
        end
      end
      if skinDef1.ownedTime ~= 0 and skinDef2.ownedTime == 0 then
        return true
      end
      if skinDef1.ownedTime == 0 and skinDef2.ownedTime ~= 0 then
        return false
      end
    end
    return timeSortFuc(skinDef1, skinDef2)
  end
  
  local function minibeanFirstSortFunc(skinDef1, skinDef2)
    if skinDef1.CostType == self.define.costType.bean or skinDef2.CostType == self.define.costType.bean then
      if skinDef1.CostType == skinDef2.CostType then
        return timeSortFuc(skinDef1, skinDef2)
      end
      if skinDef1.CostType == self.define.costType.bean and skinDef2.CostType ~= self.define.costType.bean then
        return true
      end
      if skinDef1.CostType ~= self.define.costType.bean and skinDef2.CostType == self.define.costType.bean then
        return false
      end
    end
  end
  
  local function minipointFirstSortFunc(skinDef1, skinDef2)
    if skinDef1.CostType == self.define.costType.point or skinDef2.CostType == self.define.costType.point then
      if skinDef1.CostType == skinDef2.CostType then
        return timeSortFuc(skinDef1, skinDef2)
      end
      if skinDef1.CostType == self.define.costType.point and skinDef2.CostType ~= self.define.costType.point then
        return true
      end
      if skinDef1.CostType ~= self.define.costType.point and skinDef2.CostType == self.define.costType.point then
        return false
      end
    end
  end
  
  local function advertFirstSortFunc(skinDef1, skinDef2)
    if skinDef1.CostType == self.define.costType.advert or skinDef2.CostType == self.define.costType.advert then
      if skinDef1.CostType == skinDef2.CostType then
        return timeSortFuc(skinDef1, skinDef2)
      end
      if skinDef1.CostType == self.define.costType.advert and skinDef2.CostType ~= self.define.costType.advert then
        return true
      end
      if skinDef1.CostType ~= self.define.costType.advert and skinDef2.CostType == self.define.costType.advert then
        return false
      end
    end
  end
  
  local function topping(conditionFunc)
    if ns_shop_config2.top_avatar then
      local now = os.time()
      local config = ns_shop_config2.top_avatar
      if check_apiid_ver_conditions(config) and now >= config.startime and now <= config.endtime then
        local index = 1
        local idList = config.id
        for j = 1, #self.data.skinPartDefs do
          local skinDef = self.data.skinPartDefs[j]
          local isTop = false
          for i = 1, #idList do
            if idList[i] == skinDef.ModelID then
              if conditionFunc then
                if conditionFunc(skinDef) then
                  isTop = true
                  break
                end
              else
                isTop = true
                break
              end
            end
          end
          if isTop then
            table.remove(self.data.skinPartDefs, j)
            table.insert(self.data.skinPartDefs, index, skinDef)
            index = index + 1
          end
        end
      end
    end
  end
  
  if sortType == self.define.sortType.default then
    table.sort(self.data.skinPartDefs, defaultSortFuc)
    topping()
  elseif sortType == self.define.sortType.time then
    table.sort(self.data.skinPartDefs, timeSortFuc)
    topping()
  elseif sortType == self.define.sortType.priceRise then
    priceSortFuc(sortType)
    topping()
  elseif sortType == self.define.sortType.priceDrop then
    priceSortFuc(sortType)
    topping()
  elseif sortType == self.define.sortType.maleFirst then
    maleFirstSortFuc()
    topping(function(skinDef)
      return skinDef.Sex == 1
    end)
  elseif sortType == self.define.sortType.famaleFirst then
    famaleFirstSortFuc()
    topping(function(skinDef)
      return skinDef.Sex == 2
    end)
  elseif sortType == self.define.sortType.owned then
    table.sort(self.data.skinPartDefs, ownedFirstSortFunc)
    topping(function(skinDef)
      return skinDef.ownedTime ~= 0
    end)
  elseif sortType == self.define.sortType.minibean then
    table.sort(self.data.skinPartDefs, minibeanFirstSortFunc)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.bean
    end)
  elseif sortType == self.define.sortType.minipoint then
    table.sort(self.data.skinPartDefs, minipointFirstSortFunc)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.point
    end)
  elseif sortType == self.define.sortType.advertobtain then
    table.sort(self.data.skinPartDefs, advertFirstSortFunc)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.advert
    end)
  end
  self:SetSkinPartTypeDefs()
end

function ShopCustomSkinLibModel:SetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
  end
  self.data.skinPartTypeDefs[10] = self.data.skinPartDefs
  self:GetPartHistory()
end

function ShopCustomSkinLibModel:GetPartHistory()
  self.data.skinPartTypeDefs[11] = {}
  local historyPartDefs = GetInst("ShopDataManager"):GetPartHistory()
  for i = 1, #historyPartDefs do
    local aDef = historyPartDefs[i]
    for j = 1, #self.data.skinPartDefs do
      local bDef = self.data.skinPartDefs[j]
      if aDef.ModelID == bDef.ModelID then
        table.insert(self.data.skinPartTypeDefs[11], aDef)
        break
      end
    end
  end
end

function ShopCustomSkinLibModel:SetSearchKey(key)
  self.data.searchKey = key
end

function ShopCustomSkinLibModel:GetSkinPartDefs()
  return self.data.skinPartDefs
end

function ShopCustomSkinLibModel:GetSkinPartTypeDefs(partType)
  if partType ~= self.define.searchPartType then
    return self.data.skinPartTypeDefs[partType]
  else
    local searchPartTypeDefs = {}
    for i = 1, #self.data.skinPartTypeDefs[10] do
      local aPartDef = self.data.skinPartTypeDefs[10][i]
      local aPartName = ""
      if aPartDef.AstringID ~= "" then
        local itemDef = ItemDefCsv:get(tonumber(aPartDef.AstringID))
        if itemDef then
          aPartName = itemDef.Name
        end
      end
      if string.find(aPartName, self.data.searchKey) then
        table.insert(searchPartTypeDefs, aPartDef)
      end
    end
    return searchPartTypeDefs
  end
end

function ShopCustomSkinLibModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopCustomSkinLibModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopCustomSkinLibModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopCustomSkinLibModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopCustomSkinLibModel:GetCurTabType()
  return self.data.curTabType
end

function ShopCustomSkinLibModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopCustomSkinLibModel:GetCurPartType()
  return self.data.curPartType
end

function ShopCustomSkinLibModel:SetCurPartType(partType)
  self.data.curPartType = partType
end

function ShopCustomSkinLibModel:GetShieldPartIndex(shieldPartType)
  if self.data.tryOnSkinParts[shieldPartType] then
    local shieldPartId = self.data.tryOnSkinParts[shieldPartType].ModelID
    if shieldPartId then
      local skinPartTypeDefs = self:GetSkinPartTypeDefs(self:GetCurPartType())
      for i = 1, #skinPartTypeDefs do
        local aDef = skinPartTypeDefs[i]
        if aDef.Part == shieldPartType and aDef.ModelID == shieldPartId then
          return i
        end
      end
    end
  end
  return nil
end

function ShopCustomSkinLibModel:InitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end

function ShopCustomSkinLibModel:FillTryOnSkinParts()
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if not self.data.tryOnSkinParts[partType] then
      self.data.tryOnSkinParts[partType] = partDef
    end
  end
end

function ShopCustomSkinLibModel:SetTryOnSkinPart(isTryOn, partType, partId)
  local shieldPartIndexs = {}
  if isTryOn then
    local aShildPartIndex = self:GetShieldPartIndex(partType)
    if aShildPartIndex then
      table.insert(shieldPartIndexs, aShildPartIndex)
    end
    self.data.tryOnSkinParts[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(self.data.tryOnSkinParts) do
        local shieldTypes = loadstring("return " .. v.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              self.data.tryOnSkinParts[k] = nil
            end
          end
        end
      end
      local shieldPartTypes = loadstring("return " .. partDef.ShieldID)()
      if shieldPartTypes and 0 < #shieldPartTypes then
        for i = 1, #shieldPartTypes do
          local aShieldPartType = shieldPartTypes[i]
          local aShildPartIndex = self:GetShieldPartIndex(aShieldPartType)
          if aShildPartIndex then
            table.insert(shieldPartIndexs, aShildPartIndex)
          end
          self.data.tryOnSkinParts[aShieldPartType] = nil
        end
      end
      self.data.tryOnSkinParts[partType] = partDef
    end
  elseif partType and partId then
    self.data.tryOnSkinParts[partType] = nil
  else
    self.data.tryOnSkinParts = {}
  end
  return shieldPartIndexs
end

function ShopCustomSkinLibModel:GetTryOnSkinPart(partType)
  return self.data.tryOnSkinParts[partType]
end

function ShopCustomSkinLibModel:GetTryOnSkinParts()
  return self.data.tryOnSkinParts
end
