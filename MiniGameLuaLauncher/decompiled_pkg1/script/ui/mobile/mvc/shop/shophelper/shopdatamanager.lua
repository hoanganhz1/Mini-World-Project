local ShopDataManager = Class("ShopDataManager")
local instance
local currentWearSeatKey = 3
local localShopDataKey = "localShopDataKey"
local currentWearKey = "currentWearKey"
local tabData = {
  none = 0,
  commend = 1,
  skinLib = 2,
  customSkinLib = 3,
  mounts = 4,
  role = 5,
  item = 6,
  recharge = 7,
  warehouse = 8,
  gift = 9,
  prizeDraw = 10,
  advert = 11,
  preferential = 12,
  subscription = 13,
  gashapon = 14,
  mountsMall = 15,
  exclusive = 16,
  weapon = 17,
  gashaponCheap = 19,
  gashaponExpensive = 20,
  preferential2 = 12,
  sprayPaint = 21,
  customSkinLibSub = 24,
  ownedCustomSkinLib = 25,
  recommendSkinLib = 26,
  customSkinLibSubV2 = 27,
  wealfareShop = 28,
  wealfareLottery = 29
}

function ShopDataManager:GetInst()
  if instance == nil then
    instance = ClassList.ShopDataManager.instance()
    instance:onInit()
  end
  return instance
end

function ShopDataManager:onInit()
  self.data = {}
  self.define = {}
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkin = 2
  }
  self.define.authorUin = 1000
  self.define.wishList = {maxNum = 30, alreadyExistTips = 9281}
  self.define.skinLimitSaleTag = 1
  self.define.skinHotSaleTag = 2
  self.define.skinSpecialPriceTag = 3
  self.define.skinCollectionTag = 4
  self.define.skinClassicTag = 5
  self.define.basePartIdList = {
    1,
    2,
    3,
    4,
    5,
    7
  }
  self.define.skinPartSaleState = {
    inSale = 0,
    waitForSale = 1,
    overSale = 2
  }
  self.define.skinPartLimitSaleTag = 1
  self.define.skinPartSpecialPriceTag = 3
  self.define.skinPartExperienceTag = 4
  self.define.skinPartHotSaleTag = 5
  self.define.skinPartActivityGetTag = 6
  self.define.skinPartLimitBuyTag = 7
  self.define.skinPartLimitJumpTag = 8
  self.define.skinSeatDef = {
    normalSeatMaxNum = 20,
    arSeatMaxNum = 5,
    vipSeatMaxNum = 5,
    baseIndex = 1000,
    vipMinIndex = 2001,
    vipMaxIndex = 3000,
    seatType = {normal = 1, ar = 2}
  }
  self.define.skinPartHistoryMaxCount = 90
  self.define.sortBase1 = 1000000
  self.define.sortBase2 = 10000
  self.define.sortBase3 = 100
  self.define.fragmentId = 24806
  self.data.userLotteryGiftLuckyData = {}
  self.data.userLotteryGiftLimitData = {}
  self.data.showProductInfo = {}
  self.data.timeSlotInfo = {}
  self.data.minicoinInfo = {}
  self.data.subscriptionStatus = {}
  self.data.originalSubscriptionStatus = {}
  self.data.subscriptionBillingPoint = {}
  self.data.allWeaponskinData = {}
  self.data.useWeaponskinData = {}
  self.data.treasureSkinData = {}
  self.data.skinSeatCfgList = {}
  self.data.skinSeatInfos = {}
  self.data.requestCache = {}
  self:RegisterShopEvent(EnumGameEvent.TaskService_GetTaskStatus, self.OnTaskServiceUpdate, self)
end

function ShopDataManager:getTabData()
  return tabData
end

function ShopDataManager:InitData()
  self:InitAvatarVIP()
  self:InitSkinDefs()
  self:InitSkinPartDefs()
  self:InitSkinSeatInfos()
  if not self.localCacheWearIsInit then
    local localCacheWear = self:GetLocalCurrentWearSeatPartDef()
    self.data.skinSeatInfos[currentWearSeatKey] = self:MakeCurrentWearSeatInfo(localCacheWear)
    self.localCacheWearIsInit = true
  end
end

function ShopDataManager:IsBasePart(partId)
  if partId then
    for i = 1, #self.define.basePartIdList do
      if self.define.basePartIdList[i] == partId then
        return true
      end
    end
    return false
  else
    return false
  end
end

function ShopDataManager:InitSkinDefs()
  self.data.skinDefs = {}
  local skinNum = RoleSkinCsv:getNum()
  for i = 1, skinNum do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    local isShow = AccountManager:skin_can_show(skinDef.ID)
    if isShow then
      table.insert(self.data.skinDefs, skinDef)
    else
      SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeGetSkin", MNSandbox.SandboxContext())
    end
  end
  self:LinkSkinDefs()
  self:LinkChangeSkinDefs()
end

function ShopDataManager:LinkSkinDefs()
  self.data.skinIndexs = {}
  for i = 1, #self.data.skinDefs do
    local aDef = self.data.skinDefs[i]
    self.data.skinIndexs[aDef.ID] = i
  end
end

function ShopDataManager:LinkChangeSkinDefs()
  local temp = {}
  for i = 1, #self.data.skinDefs do
    local aDef = self.data.skinDefs[i]
    if aDef and aDef.PreSkin then
      local preSkin = split(aDef.PreSkin, ",")
      if preSkin and preSkin[1] and preSkin[2] then
        local id, index
        id = tonumber(preSkin[1])
        index = tonumber(preSkin[2])
        if not temp[id] then
          temp[id] = {}
        end
        if 0 < index then
          temp[id][index] = aDef.ID
        end
      end
    end
  end
  self.data.changeSkinList = temp
end

function ShopDataManager:GetPreSkinOrgSkin(skinId)
  local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
  if skinDef and skinDef.PreSkin and skinDef.PreSkin ~= "" then
    local preSkin = split(skinDef.PreSkin, ",")
    if preSkin and preSkin[1] and preSkin[2] then
      local id, index
      id = tonumber(preSkin[1])
      index = tonumber(preSkin[2])
      if id and 0 < index then
        return id
      end
    end
  end
  return nil
end

function ShopDataManager:GetChangeSkinListById(skinId)
  if self.data.changeSkinList and skinId then
    return self.data.changeSkinList[skinId]
  end
  return nil
end

function ShopDataManager:GetSkinDefs()
  return self.data.skinDefs
end

function ShopDataManager:GetSkinDefById(id)
  if self.data.skinIndexs and self.data.skinIndexs[id] then
    local skinIndex = self.data.skinIndexs[id]
    local skinDef = self.data.skinDefs[skinIndex]
    return skinDef
  end
  return nil
end

function ShopDataManager:InitSkinPartDefs()
  self.data.skinPartDefs = {}
  self.data.skinPartIndexs = {}
  if AccountManager.avatar_official_skin_cfg_list then
    self.data.skinPartDefs = copy_table(AccountManager:avatar_official_skin_cfg_list())
    self:SortSkinPartDefs()
    self:ClearSkinPartServerData()
  else
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeGetAvatar", MNSandbox.SandboxContext())
  end
end

function ShopDataManager:FilterSkinPartDefs()
  local tmpSkinPartDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aSkinPartDef = self.data.skinPartDefs[i]
    local ret = self:SkinPartIsCanShow(aSkinPartDef.ModelID)
    if ret then
      table.insert(tmpSkinPartDefs, aSkinPartDef)
    end
  end
  self.data.skinPartDefs = tmpSkinPartDefs
end

function ShopDataManager:SkinPartIsCanShow(partId)
  if partId then
    local partDef = self:GetSkinPartDefById(partId)
    if partDef then
      if partDef.Tag == self.define.skinPartLimitSaleTag or partDef.Tag == self.define.skinPartSpecialPriceTag or partDef.Tag == self.define.skinPartExperienceTag then
        return true
      elseif partDef.ownedTime == 0 then
        if partDef.Tag == self.define.skinPartLimitBuyTag then
          return false
        elseif self:GetSkinPartSaleState(partId) == self.define.skinPartSaleState.inSale then
          return true
        else
          return false
        end
      elseif self:GetSkinPartIsPassLimitTime(partId) == 0 then
        return true
      else
        return true
      end
    else
      return false
    end
  else
    return false
  end
end

function ShopDataManager:LinkSkinPartDefs()
  self.data.skinPartIndexs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    self.data.skinPartIndexs[aDef.Uin .. "_" .. aDef.ModelID] = i
  end
end

function ShopDataManager:ClearSkinPartServerData()
  if self.data.skinPartDefs then
    for i = 1, #self.data.skinPartDefs do
      local aDef = self.data.skinPartDefs[i]
      aDef.serverData = nil
      aDef.ownedTime = 0
      aDef.serverTag = 0
    end
  end
end

function ShopDataManager:SortSkinPartDefs()
  if IsStandAloneMode() then
    return
  end
  local sortSkinPartDefs = {}
  local groupCommendSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  if groupCommendSkins == nil then
    return
  end
  local groupSkin = groupCommendSkins[1].skins
  local insertIds = {}
  
  local function isInserted(insertIds, insertId)
    for i = 1, #insertIds do
      local aInsertId = insertIds[i]
      if aInsertId == insertId then
        return true
      end
    end
    return false
  end
  
  for i = 1, #groupSkin do
    local itemSkin = groupSkin[i]
    if itemSkin.type == self.define.skinType.customSkin then
      for j = 1, #itemSkin.id do
        local aPartId = itemSkin.id[j]
        local aPartDef = self:GetSkinPartDefById(aPartId)
        if aPartDef and next(aPartDef) and not isInserted(insertIds, aPartId) then
          table.insert(sortSkinPartDefs, aPartDef)
          table.insert(insertIds, aPartId)
        end
      end
    end
  end
  
  local function calDefaultSortWeight(skinDef1, skinDef2)
    local weight1 = 0
    local weight2 = 0
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.sortBase1
    end
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.sortBase1
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.sortBase2
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.sortBase2
    end
    weight1 = weight1 + skinDef1.ModelID
    weight2 = weight2 + skinDef2.ModelID
    return weight1, weight2
  end
  
  local function defaultSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = calDefaultSortWeight(skinDef1, skinDef2)
    return weight2 < weight1
  end
  
  for i = 1, #self.data.skinPartDefs do
    local partDef = self.data.skinPartDefs[i]
    local isIn = false
    for j = 1, #sortSkinPartDefs do
      local sortPartDef = sortSkinPartDefs[j]
      if partDef.ModelID == sortPartDef.ModelID then
        isIn = true
        break
      end
    end
    if not isIn then
      table.insert(sortSkinPartDefs, partDef)
    end
  end
  self.data.skinPartDefs = sortSkinPartDefs
  self:LinkSkinPartDefs()
end

function ShopDataManager:SortShopLeftPanelTabs(tabs)
  local isOk = false
  local tabData = GetInst("ShopConfig"):GetStoreTagOrder()
  if not tabData or not next(tabData.tag_order) then
    tabData = GetInst("ShopConfig"):GetStoreTagOrderDefault()
  end
  local orderTag = tabData and tabData.tag_order or nil
  if orderTag then
    isOk = true
  end
  table.insert(orderTag, 99)
  local temp = {}
  local newTabs = {}
  for _, order in pairs(orderTag) do
    order = tonumber(order)
    local tab = tabs[order]
    if tab and temp[order] == nil then
      local sub
      if tabData.child_order and next(tabData.child_order) then
      else
        tabData = GetInst("ShopConfig"):GetStoreTagOrderDefault()
      end
      sub = tabData.child_order[order]
      if sub then
        tab.subTabs = {}
        for key, value in ipairs(sub) do
          table.insert(tab.subTabs, tabs[value])
        end
      end
      temp[order] = true
      table.insert(newTabs, tab)
    end
  end
  return isOk, newTabs
end

function ShopDataManager:GetSkinPartDefs()
  return self.data.skinPartDefs
end

function ShopDataManager:GetSkinPartDefById(partId)
  local authorUin = self.define.authorUin
  local partDef = {}
  if not self.data.skinPartIndexs then
    self.data.skinPartIndexs = {}
  end
  if not self.data.skinPartDefs then
    self.data.skinPartDefs = {}
  end
  if type(partId) == "number" then
    local partIndex = self.data.skinPartIndexs[authorUin .. "_" .. partId] or 1
    partDef = self.data.skinPartDefs[partIndex]
  elseif type(partId) == "table" then
    for i = 1, #partId do
      local aId = partId[i]
      local aDef = GetInst("ShopDataManager"):GetSkinPartDefById(aId)
      table.insert(partDef, aDef)
    end
  end
  return partDef
end

function ShopDataManager:GetSkinPartDefByIndex(partIndex)
  return self.data.skinPartDefs[partIndex]
end

function ShopDataManager:SetSkinPartOwnedFlag(data)
  MiniLog("SetSkinPartOwnedFlag", gDebugTraceback())
  for i = 1, #data do
    local aData = data[i]
    local aAuthorUin = aData.AuthorUin
    local aPartId = aData.ModelID
    local aPartIndex = self.data.skinPartIndexs[aAuthorUin .. "_" .. aPartId]
    if self.data.skinPartDefs[aPartIndex] then
      self.data.skinPartDefs[aPartIndex].serverData = aData
      if aData.ExpireTime then
        self.data.skinPartDefs[aPartIndex].ownedTime = aData.ExpireTime
      end
      if aData.Tag then
        self.data.skinPartDefs[aPartIndex].serverTag = aData.Tag
      end
    end
  end
  self:InitWishList()
end

function ShopDataManager:UpdateSkinPartOwnedFlag(partId)
  MiniLog("ShopDataManager:UpdateSkinPartOwnedFlag ", gDebugTraceback())
  if partId then
    threadpool:work(function()
      local partDef = self:GetSkinPartDefById(partId)
      local data
      if type(partId) == "table" then
        data = partDef
      else
        data = {partDef}
      end
      local code, data = AccountManager:avatar_skin_info_list(data)
      if code == ErrorCode.OK then
        self:SetSkinPartOwnedFlag(data)
      end
    end)
  end
end

function ShopDataManager:GetSkinPartIsExpire(time)
  local isExpire = false
  if time then
    if time == -1 then
      isExpire = false
    elseif time == 0 then
      isExpire = true
    else
      local serverTime = AccountManager:getSvrTime()
      if 0 <= time - serverTime then
        isExpire = false
      else
        isExpire = true
      end
    end
  end
  return isExpire
end

function ShopDataManager:GetSkinPartSaleState(partId)
  local saleState = self.define.skinPartSaleState.inSale
  local partDef = self:GetSkinPartDefById(partId)
  if partDef and partDef.BeginTime then
    if partDef.BeginTime == 0 then
      saleState = self.define.skinPartSaleState.inSale
    end
    local serverTime = AccountManager:getSvrTime()
    if serverTime < partDef.BeginTime then
      saleState = self.define.skinPartSaleState.waitForSale
    elseif partDef.EndTime and partDef.EndTime ~= 0 and serverTime > partDef.EndTime then
      saleState = self.define.skinPartSaleState.overSale
    else
      saleState = self.define.skinPartSaleState.inSale
    end
  else
    saleState = self.define.skinPartSaleState.inSale
  end
  return saleState
end

function ShopDataManager:GetSkinPartDefSaleState(partDef)
  local saleState = self.define.skinPartSaleState.inSale
  if partDef and partDef.BeginTime then
    if partDef.BeginTime == 0 then
      saleState = self.define.skinPartSaleState.inSale
    end
    local serverTime = AccountManager:getSvrTime()
    if serverTime < partDef.BeginTime then
      saleState = self.define.skinPartSaleState.waitForSale
    elseif partDef.EndTime and partDef.EndTime ~= 0 and serverTime > partDef.EndTime then
      saleState = self.define.skinPartSaleState.overSale
    else
      saleState = self.define.skinPartSaleState.inSale
    end
  else
    saleState = self.define.skinPartSaleState.inSale
  end
  return saleState
end

function ShopDataManager:IsLimitSaleAndInLimitTime(partDef)
  if not partDef then
    return false
  end
  if partDef.Tag == self.define.skinPartLimitSaleTag and self:GetSkinPartDefSaleState(partDef) == 0 and self:GetSkinPartDefIsPassLimitTime(partDef) then
    return true
  end
  return false
end

function ShopDataManager:GetSkinPartIsInLimitSale(partId)
  local isInLimitSale = false
  local partDef = self:GetSkinPartDefById(partId)
  if partDef and partDef.Tag == self.define.skinPartLimitSaleTag and self:GetSkinPartSaleState(partId) == 0 then
    return true
  else
    return false
  end
end

function ShopDataManager:GetSkinPartIsPassLimitTime(partId)
  local partDef = self:GetSkinPartDefById(partId)
  if partDef and partDef.ownedTime == -1 then
    return ErrorCode.OK
  elseif partDef and partDef.ownedTime then
    local leftTime = partDef.ownedTime - AccountManager:getSvrTime()
    if partDef.ownedTime > 0 and 0 < leftTime then
      return ErrorCode.OK
    else
      return 1
    end
  else
    return ErrorCode.OK
  end
end

function ShopDataManager:GetSkinPartDefIsPassLimitTime(partDef)
  if partDef and partDef.ownedTime == -1 then
    return ErrorCode.OK
  elseif partDef and partDef.ownedTime then
    local leftTime = partDef.ownedTime - AccountManager:getSvrTime()
    if partDef.ownedTime > 0 and 0 < leftTime then
      return ErrorCode.OK
    else
      return 1
    end
  else
    return ErrorCode.OK
  end
end

function ShopDataManager:GetSkinPartIsHotSale(partId)
  local partDef = self:GetSkinPartDefById(partId)
  if partDef and partDef.Tag == self.define.skinPartHotSaleTag then
    return true
  else
    return false
  end
end

function ShopDataManager:GetSkinPartDefIsHotSale(partDef)
  if partDef and partDef.Tag == self.define.skinPartHotSaleTag then
    return true
  else
    return false
  end
end

function ShopDataManager:GetSkinPartLimitSaveState(partId)
  local partDef = self:GetSkinPartDefById(partId)
  if partDef then
    if partDef.Tag == self.define.skinPartLimitSaleTag and self:GetSkinPartSaleState(partId) ~= 0 then
      return self.define.skinPartLimitSaleTag
    elseif partDef.Tag == self.define.skinPartLimitBuyTag and self:GetSkinPartSaleState(partId) ~= 0 then
      return self.define.skinPartLimitBuyTag
    elseif partDef.Tag == self.define.skinPartActivityGetTag then
      return self.define.skinPartActivityGetTag
    elseif partDef.Tag == self.define.skinPartLimitJumpTag then
      return self.define.skinPartLimitJumpTag
    end
  else
    print("ShopDataManager:GetSkinPartLimitSaveState", gDebugTraceback())
  end
  return 0
end

function ShopDataManager:ShieldPartsColorBlock(ModelID)
  if not ns_version.ShieldPartsSkinColorCfg or not check_apiid_ver_conditions(ns_version.ShieldPartsSkinColorCfg) then
    return false
  end
  print("ShieldPartsColorBlock ModelID = ", ModelID)
  local cfg = ns_version.ShieldPartsSkinColorCfg.ModelIDList
  if cfg and ModelID and cfg[ModelID] then
    return true
  end
  return false
end

function ShopDataManager:InitWishList()
  self.data.wishList = {}
  local wishList = AccountManager:avatar_wish_list()
  for i = 1, #wishList do
    local _, _, partId = string.find(wishList[i], "%d+%.(%d+)")
    if partId then
      local partDef = self:GetSkinPartDefById(tonumber(partId))
      if partDef and partDef.ownedTime == 0 then
        table.insert(self.data.wishList, partDef.ModelID)
      end
    end
  end
end

function ShopDataManager:GetWishList()
  return self.data.wishList
end

function ShopDataManager:GetWishListMaxNum()
  return self.define.wishList.maxNum
end

function ShopDataManager:GetWishListCurNum()
  return #self.data.wishList
end

function ShopDataManager:AddPartToWishList(partId)
  local isIn = self:GetIsPartInWishList(partId)
  if isIn then
    ShowGameTips(GetS(self.define.wishList.alreadyExistTips))
    return
  end
  if partId and not self:IsBasePart(partId) then
    local id = self.define.authorUin .. "." .. partId
    local code = AccountManager:avatar_wish_add(id)
    if code == ErrorCode.OK then
      table.insert(self.data.wishList, partId)
    end
  end
end

function ShopDataManager:GetIsPartInWishList(partId)
  for i = 1, #self.data.wishList do
    if self.data.wishList[i] == partId then
      return true
    end
  end
  return false
end

function ShopDataManager:DelPartFromWishList(partId, callback)
  if partId and not self:IsBasePart(partId) then
    for i = 1, #self.data.wishList do
      if self.data.wishList[i] == partId then
        local id = self.define.authorUin .. "." .. partId
        local code = AccountManager:avatar_wish_rm(id)
        if code == ErrorCode.OK then
          table.remove(self.data.wishList, i)
          if callback then
            callback()
          end
          break
        end
      end
    end
  end
end

function ShopDataManager:ClearWishList()
  self.data.wishList = {}
end

function ShopDataManager:IsNormalVipSkinSeat(seatId)
  if seatId >= self.define.skinSeatDef.vipMinIndex and seatId <= self.define.skinSeatDef.vipMaxIndex then
    return true
  end
  return false
end

local Current_Wear_Seat_Key = -1

function ShopDataManager:IsNormalSkinSeatType(seatId)
  if seatId == Current_Wear_Seat_Key then
    return true
  end
  if seatId < self.define.skinSeatDef.baseIndex then
    return true
  end
  return false
end

function ShopDataManager:InitSkinSeatInfos_Wear()
  print("ShopDataManager:InitSkinSeatInfos_Wear start")
  local code, curWearSeat = AccountManager:avatar_seat_wear_get()
  if code ~= ErrorCode.OK then
    print("ShopDataManager:InitSkinSeatInfos_Wear avatar_seat_wear_get fail")
  end
  print("InitSkinSeatInfos curWearSeat", curWearSeat)
  if not curWearSeat or type(curWearSeat) ~= "table" or not next(curWearSeat) then
    local localData = self:GetLocalCurrentWearSeatPartDef()
    if localData and 0 < #localData then
      curWearSeat = localData
    else
      curWearSeat = {
        scale = 1,
        skin = {}
      }
    end
  end
  if not curWearSeat.skin then
    curWearSeat.skin = {}
  end
  self.data.skinSeatInfos[currentWearSeatKey] = self:MakeCurrentWearSeatInfo(curWearSeat)
  self:SaveLocalCurrentWearSeatPartDef(curWearSeat)
  print("self.data.skinSeatInfos[currentWearSeatKey]", self.data.skinSeatInfos[currentWearSeatKey])
  self.localCacheWearIsInit = true
  print("ShopDataManager:InitSkinSeatInfos_Wear end")
end

function ShopDataManager:MakeCurrentWearSeatInfo(curWearSeat)
  local seatInfo = {}
  local seatDef = {}
  seatDef.skin = {}
  if not curWearSeat.skin then
    return {}
  end
  for slot, wearData in pairs(curWearSeat.skin) do
    local partDef = self:GetSkinPartDefById(wearData.ModelID)
    local insideOwnTime
    if IsStandAloneMode() then
      insideOwnTime = ErrorCode.OK
    else
      insideOwnTime = self:GetSkinPartIsPassLimitTime(wearData.ModelID)
    end
    if partDef and insideOwnTime == ErrorCode.OK then
      seatDef.skin[tonumber(slot)] = {
        cfg = partDef,
        skin = {}
      }
      if partDef.serverData then
        for key, value in pairs(partDef.serverData) do
          seatDef.skin[tonumber(slot)].skin[key] = value
        end
        if seatDef.skin[tonumber(slot)].skin and next(seatDef.skin[tonumber(slot)].skin) then
          seatDef.skin[tonumber(slot)].skin.Data = wearData.Data
        end
      end
    end
  end
  seatDef.name = GetS(55560)
  seatDef.scale = curWearSeat.scale or 1
  seatDef.status = "wear"
  seatDef.seatid = Current_Wear_Seat_Key
  seatDef.isWearing = true
  seatDef.using = curWearSeat.using
  seatDef.texture = curWearSeat.texture
  seatInfo.def = seatDef
  seatInfo.currentWearSeat = true
  return seatInfo
end

function ShopDataManager:SaveLocalCurrentWearSeatPartDef(dataTable)
  local dataStr = table_tostring(dataTable or {})
  setkv(localShopDataKey, dataStr, currentWearKey)
end

function ShopDataManager:GetLocalCurrentWearSeatPartDef()
  local dataStr = getkv(localShopDataKey, currentWearKey)
  if dataStr then
    local dataTable = table_loadstring(dataStr)
    return dataTable
  end
  return {}
end

function ShopDataManager:GetCurrentWearSeatInfo()
  local skinSeatInfos = self:GetSkinSeatInfos()
  return skinSeatInfos and skinSeatInfos[currentWearSeatKey]
end

function ShopDataManager:GetCurrentWearSeatPartDef()
  if not self.localCacheWearIsInit then
    local localCacheWear = self:GetLocalCurrentWearSeatPartDef()
    self.data.skinSeatInfos[currentWearSeatKey] = self:MakeCurrentWearSeatInfo(localCacheWear)
    self.localCacheWearIsInit = true
  end
  if self.data.skinSeatInfos and self.data.skinSeatInfos[currentWearSeatKey] and self.data.skinSeatInfos[currentWearSeatKey].def then
    return self.data.skinSeatInfos[currentWearSeatKey].def
  end
  return {}
end

function ShopDataManager:MakeSetWearSeatData(seatDef)
  local wear_set_data = {
    skin = {},
    scale = 1
  }
  wear_set_data.scale = seatDef.scale
  wear_set_data.texture = seatDef.texture
  if wear_set_data.texture then
    wear_set_data.texture.seadid = seatDef.seadid
  end
  for key, oneSkin in pairs(seatDef.skin) do
    local oneData
    if oneSkin.serverData and next(oneSkin.serverData) then
      oneData = oneSkin.serverData
    elseif oneSkin.skin and next(oneSkin.skin) then
      oneData = oneSkin.skin
    elseif oneSkin.cfg then
      oneData = {
        ModelID = oneSkin.cfg.ModelID,
        AuthorUin = oneSkin.cfg.Uin,
        Part = oneSkin.cfg.Part
      }
    end
    if oneData and oneData.Part then
      local tempData = {
        ModelID = oneData.ModelID,
        AuthorUin = oneData.AuthorUin,
        Part = oneData.Part,
        Data = oneData.Data
      }
      wear_set_data.skin[tostring(oneData.Part)] = tempData
    end
  end
  return wear_set_data
end

function ShopDataManager:SetCurrentWearSeat(seatInfo)
  local defData = {
    skin = seatInfo,
    scale = 1,
    seadid = seatInfo.seadid
  }
  local wear_set_data = self:MakeSetWearSeatData(defData)
  local saveCode = AccountManager:avatar_current_wear_set(wear_set_data.scale, wear_set_data.skin, wear_set_data.texture)
  if saveCode == ErrorCode.OK then
    self:SetAvatarWearIsChange(true)
  end
  return saveCode
end

function ShopDataManager:ClearWearSeatSlot()
end

function ShopDataManager:CopyWearSeatToSlot(seatId)
  if seatId == nil then
    seatId = GetInst("ShopDataManager"):FindEmptySeatId(1)
  end
  local saveCode = AccountManager:avatar_wear_save(seatId)
  print("ShopDataManager:CopyWearSeatToSlot seatId:", seatId, "saveCode:", saveCode)
  if saveCode == ErrorCode.OK then
    local curWearSeat = self:GetCurrentWearSeatPartDef()
    local seatInfo = {}
    seatInfo.scale = curWearSeat.scale or 1
    seatInfo.name = GetS(9255)
    seatInfo.seatid = seatId
    seatInfo.skin = deep_copy_table(curWearSeat.skin)
    self:AddSkinSeatInfo(seatId, seatInfo)
  end
  return saveCode
end

function ShopDataManager:SetAvatarWearIsChange(isChange)
  self.avatarWearIsChange = isChange
end

function ShopDataManager:GetAvatarWearIsChange()
  return self.avatarWearIsChange
end

function ShopDataManager:CheckIsValidCustomSeatId(seatId)
  if 1 <= seatId and seatId <= 20 or 1001 <= seatId and seatId <= 1005 then
    return true
  end
  return false
end

function ShopDataManager:InitSkinSeatInfos()
  print("InitSkinSeatInfos \229\149\134\229\159\142\230\149\176\230\141\174\229\136\157\229\167\139\229\140\150")
  self.data.skinSeatInfos = {}
  threadpool:work(function()
    local code1, seatList = AccountManager:avatar_seat_list()
    print("get seatList is", table2json(seatList))
    local code2, emptySeatList = AccountManager:avatar_free_seat_list()
    local seatCfgList = AccountManager:avatar_seat_cfg()
    self.data.skinSeatInfos[1] = {}
    for i = 1, self.define.skinSeatDef.normalSeatMaxNum do
      self.data.skinSeatInfos[1][i] = {
        id = 0,
        isOpen = false,
        isEmpty = false,
        cfg = nil,
        def = nil
      }
    end
    self.data.skinSeatInfos[2] = {}
    for i = 1, self.define.skinSeatDef.arSeatMaxNum do
      self.data.skinSeatInfos[2][i] = {
        id = 0,
        isOpen = false,
        isEmpty = false,
        cfg = nil,
        def = nil
      }
    end
    if code1 == ErrorCode.OK and code2 == ErrorCode.OK and seatList ~= nil then
      local normalSeatIndex = 0
      local arSeatIndex = 0
      for i = 1, #seatList do
        if seatList[i] < 1000 then
          normalSeatIndex = normalSeatIndex + 1
          self.data.skinSeatInfos[1][normalSeatIndex].id = seatList[i]
          self.data.skinSeatInfos[1][normalSeatIndex].isOpen = true
        else
          arSeatIndex = arSeatIndex + 1
          self.data.skinSeatInfos[2][arSeatIndex].id = seatList[i]
          self.data.skinSeatInfos[2][arSeatIndex].isOpen = true
        end
      end
      for i = 1, 2 do
        local aTypeSeatInfo = self.data.skinSeatInfos[i]
        for j = 1, #aTypeSeatInfo do
          local aSkinSeatInfo = aTypeSeatInfo[j]
          for k = 1, #emptySeatList do
            local aEmptyId = emptySeatList[k]
            if aSkinSeatInfo.id == aEmptyId then
              aSkinSeatInfo.isEmpty = true
              break
            end
          end
        end
      end
      normalSeatIndex = 0
      arSeatIndex = 0
      for i = 1, #seatCfgList do
        local aCfg = seatCfgList[i]
        if aCfg.ID and aCfg.SeatType then
          if aCfg.SeatType == 1 then
            normalSeatIndex = normalSeatIndex + 1
            self.data.skinSeatInfos[aCfg.SeatType][normalSeatIndex].cfg = aCfg
          elseif aCfg.SeatType == 2 then
            arSeatIndex = arSeatIndex + 1
            self.data.skinSeatInfos[aCfg.SeatType][arSeatIndex].cfg = aCfg
          end
        end
      end
      for i = 1, 2 do
        local aTypeSeatInfo = self.data.skinSeatInfos[i]
        if aTypeSeatInfo then
          for j = 1, #aTypeSeatInfo do
            local aSeatInfo = aTypeSeatInfo[j]
            if aSeatInfo.isOpen and not aSeatInfo.isEmpty then
              local code, seatDef = AccountManager:avatar_seat_info(aSeatInfo.id)
              if code == ErrorCode.OK and seatDef and seatDef.skin and seatDef.status == "used" then
                local tempSkin = {}
                for k, v in pairs(seatDef.skin) do
                  if self:GetSkinPartIsPassLimitTime(v.ModelID) == 0 then
                    tempSkin[k] = v
                  end
                end
                if 0 < #tempSkin then
                  seatDef.skin = tempSkin
                end
                aSeatInfo.def = seatDef
              end
            end
          end
        end
      end
      if self.InitSkinSeatInfos_Wear then
        self:InitSkinSeatInfos_Wear()
      end
      self:InitPlayerUsingSeatInfo()
    end
  end)
end

function ShopDataManager:InitPlayerUsingSeatInfo()
  print("InitPlayerUsingSeatInfo \229\188\128\229\167\139")
  if not isEducationalVersion then
    threadpool:work(function()
      self:InitSkinSeatInfos_Wear()
      self:UpdatePlayerUsingSeatInfo()
    end)
  end
end

function ShopDataManager:UpdatePlayerUsingSeatInfo()
  local seatInfo = self:GetCurrentWearSeatPartDef()
  local isUsing = false
  if seatInfo and seatInfo.using and seatInfo.skin and next(seatInfo.skin) ~= nil then
    isUsing = true
  end
  if isUsing then
    if seatInfo.texture == nil then
      seatInfo.texture = {}
    end
    self.data.playerUsingSeatInfo = seatInfo
  else
    self.data.playerUsingSeatInfo = nil
    if seatInfo and next(seatInfo) ~= nil then
      print("UpdatePlayerUsingSeatInfo \230\178\161\231\148\168\229\174\154\229\136\182\232\163\133\230\137\174 using=", seatInfo.using)
      print("UpdatePlayerUsingSeatInfo \230\178\161\231\148\168\229\174\154\229\136\182\232\163\133\230\137\174 skin is empty=", next(seatInfo.skin) == nil)
    else
      print("UpdatePlayerUsingSeatInfo \230\178\161\231\148\168\229\174\154\229\136\182\232\163\133\230\137\174 seatInfo is empty")
    end
  end
  GetInst("eventMgr"):dispatch(EnumGameEvent.Player_Seat_Info_Refresh, seatInfo)
end

function ShopDataManager:GetPlayerUsingSeatInfo(callback)
  if not self.data.playerUsingSeatInfo then
    local seatInfo = self:GetCurrentWearSeatPartDef()
    if seatInfo and seatInfo.using then
      self.data.playerUsingSeatInfo = seatInfo
      print("GetPlayerUsingSeatInfo uin=", AccountManager:getUin(), ", \232\175\183\230\177\130\232\191\148\229\155\158 seatid=", seatInfo.seatid)
      if callback then
        callback(self.data.playerUsingSeatInfo)
      end
      return self.data.playerUsingSeatInfo
    else
      self.data.playerUsingSeatInfo = nil
    end
  end
  if callback then
    if self.data.playerUsingSeatInfo then
      print("GetPlayerUsingSeatInfo uin=", AccountManager:getUin(), ",\232\191\148\229\155\158\231\188\147\229\173\152\231\154\132 SeatInfo=", self.data.playerUsingSeatInfo, gDebugTraceback())
    else
      print("GetPlayerUsingSeatInfo uin=", AccountManager:getUin(), ",\231\188\147\229\173\152\230\152\175\231\169\186\231\154\132")
    end
    callback(self.data.playerUsingSeatInfo)
  end
  return self.data.playerUsingSeatInfo
end

function ShopDataManager:IsCurrentSeatInfoGotTexture()
  local curSeatInfo = self:GetPlayerUsingSeatInfo()
  if curSeatInfo and curSeatInfo.texture and next(curSeatInfo.texture) then
    return true
  else
    return false
  end
end

function ShopDataManager:GetSkinSeatInfos()
  return self.data.skinSeatInfos
end

function ShopDataManager:GetSkinSeatInfo(seatId)
  local seatType = self:GetSeatTypeById(seatId)
  local skinSeatTypeInfo = self.data.skinSeatInfos[seatType]
  if skinSeatTypeInfo then
    for i = 1, #skinSeatTypeInfo do
      local aInfo = skinSeatTypeInfo[i]
      if aInfo.id == seatId then
        return aInfo
      end
    end
  end
end

function ShopDataManager:GetSkinSeatDef()
  return self.define.skinSeatDef
end

function ShopDataManager:GetSkinSeatNum(seatType)
  local useNum = 0
  local openNum = 0
  local maxNum = 0
  for i = 1, #self.data.skinSeatInfos[seatType] do
    local aSeatInfo = self.data.skinSeatInfos[seatType][i]
    if aSeatInfo.isOpen then
      openNum = openNum + 1
      if not aSeatInfo.isEmpty then
        useNum = useNum + 1
      end
    end
  end
  if seatType == self.define.skinSeatDef.seatType.normal then
    maxNum = self.define.skinSeatDef.normalSeatMaxNum
  elseif seatType == self.define.skinSeatDef.seatType.ar then
    maxNum = self.define.skinSeatDef.arSeatMaxNum
  end
  return useNum, openNum, maxNum
end

function ShopDataManager:GetSkinSeatTotalNum()
  local useNum = 0
  local openNum = 0
  local maxNum = 0
  for k, v in pairs(self.define.skinSeatDef.seatType or {}) do
    local tmpUseNum, tmpOpenNum, tmpMaxNum = self:GetSkinSeatNum(v)
    useNum = useNum + tmpUseNum
    openNum = openNum + tmpOpenNum
    maxNum = maxNum + tmpMaxNum
  end
  return useNum, openNum, maxNum
end

function ShopDataManager:GetDefaultTotalSeatNum()
  if not self.data.defaultTotalSeatNum then
    local num = 0
    for k, v in pairs(self.data.skinSeatCfgList or {}) do
      num = num + 1
    end
    self.data.defaultTotalSeatNum = num
  end
  return self.data.defaultTotalSeatNum
end

function ShopDataManager:GetDefaultVipSeatNum()
  if not self.data.defaultVipSeatNum then
    local num = 0
    for k, v in pairs(self.data.skinSeatCfgList or {}) do
      if v.ID >= self.define.skinSeatDef.vipMinIndex and v.ID <= self.define.skinSeatDef.vipMaxIndex then
        num = num + 1
      end
    end
    self.data.defaultVipSeatNum = num
  end
  return self.data.defaultVipSeatNum
end

function ShopDataManager:GetSkinSeatCfg(seatType, seatIndex)
  local skinSeatInfo = self.data.skinSeatInfos[seatType][seatIndex]
  return skinSeatInfo.cfg
end

function ShopDataManager:GetSkinSeatId(seatType, seatIndex)
  local skinSeatInfo = self.data.skinSeatInfos[seatType][seatIndex]
  return skinSeatInfo.id
end

function ShopDataManager:GetSeatTypeById(seatId)
  if self:IsNormalSkinSeatType(seatId) then
    return self.define.skinSeatDef.seatType.normal
  else
    return self.define.skinSeatDef.seatType.ar
  end
end

function ShopDataManager:UnlockSeat(seatType, seatIndex)
  if not self.data.skinSeatInfos[seatType] then
    return
  end
  local skinSeatInfo = self.data.skinSeatInfos[seatType][seatIndex]
  skinSeatInfo.id = seatIndex
  skinSeatInfo.isEmpty = true
  skinSeatInfo.isOpen = true
end

function ShopDataManager:GetUnlockSeatIndex()
  local index = 1
  local skinSeatTypeInfo = self.data.skinSeatInfos[1]
  for i = 1, #skinSeatTypeInfo do
    local aInfo = skinSeatTypeInfo[i]
    if aInfo.isOpen then
      index = index + 1
    end
  end
  return index
end

function ShopDataManager:ClearSkinSeatInfo(seatId)
  local seatType = self:GetSeatTypeById(seatId)
  local skinSeatTypeInfo = self.data.skinSeatInfos[seatType]
  local deleteInfo
  for i = 1, #skinSeatTypeInfo do
    local aInfo = skinSeatTypeInfo[i]
    if aInfo.id == seatId then
      aInfo.def = nil
      aInfo.isEmpty = true
      deleteInfo = aInfo
      table.remove(skinSeatTypeInfo, i)
      break
    end
  end
  if deleteInfo then
    table.insert(skinSeatTypeInfo, deleteInfo)
  end
end

function ShopDataManager:FindEmptySeatId(seatType)
  local skinSeatTypeInfo = self.data.skinSeatInfos[seatType]
  for i = 1, #skinSeatTypeInfo do
    local aInfo = skinSeatTypeInfo[i]
    if aInfo.isEmpty then
      return aInfo.id
    end
  end
end

function ShopDataManager:AddSkinSeatInfo(seatId, seatDef)
  local seatType = self:GetSeatTypeById(seatId)
  local skinSeatTypeInfo = self.data.skinSeatInfos[seatType]
  for i = 1, #skinSeatTypeInfo do
    local aInfo = skinSeatTypeInfo[i]
    if aInfo.id == seatId then
      aInfo.def = seatDef
      aInfo.isEmpty = false
    end
  end
end

function ShopDataManager:SaveSkinSeatInfo(seatId, seatDef)
  local seatType = self:GetSeatTypeById(seatId)
  local verifyCode = self:VerifySeatInfo(seatId, seatDef)
  if verifyCode == ErrorCode.OK then
    local saveCode = AccountManager:avatar_seat_save(seatId, seatDef)
    if saveCode == ErrorCode.OK then
      self:AddSkinSeatInfo(seatId, seatDef)
      self:InitPlayerUsingSeatInfo()
      return saveCode
    else
      return saveCode
    end
  else
    return verifyCode
  end
end

function ShopDataManager:VerifySeatInfo(seatId, seatDef)
  return ErrorCode.OK
end

function ShopDataManager:AddPartToHistoryAndSave(partIDList)
  local uin = AccountManager:getUin()
  local historyPartIds = getkv(uin .. "historyPartIds") or {}
  for i = 1, #partIDList do
    self:AddPartToHistory(partIDList[i], historyPartIds)
  end
  setkv(uin .. "historyPartIds", historyPartIds)
end

function ShopDataManager:AddPartToHistory(partId)
  local uin = AccountManager:getUin()
  local historyPartIds = getkv(uin .. "historyPartIds")
  historyPartIds = historyPartIds or {}
  local historyIndex = 0
  for i = 1, #historyPartIds do
    local aPartId = historyPartIds[i]
    if aPartId == partId then
      historyIndex = i
      break
    end
  end
  if historyIndex ~= 0 then
    table.remove(historyPartIds, historyIndex)
    table.insert(historyPartIds, partId)
  else
    if #historyPartIds >= self.define.skinPartHistoryMaxCount then
      table.remove(historyPartIds, 1)
    end
    table.insert(historyPartIds, partId)
  end
  setkv(uin .. "historyPartIds", historyPartIds)
end

function ShopDataManager:GetPartHistory()
  local uin = AccountManager:getUin()
  local partIds = getkv(uin .. "historyPartIds") or {}
  local partDefs = {}
  for i = #partIds, 1, -1 do
    local aPartDef = self:GetSkinPartDefById(partIds[i])
    table.insert(partDefs, aPartDef)
  end
  return partDefs
end

function ShopDataManager:GetFragmentCount()
  return AccountManager:getAccountData():getAccountItemNum(self.define.fragmentId)
end

function ShopDataManager:InitAvatarVIP()
  local account = AccountManager.account
  local avatarVIP = account and account.leveldb and account.leveldb.avatar_pvc
  if avatarVIP and GetInst("ShopConfig"):CheckAvatarVIPInApiidsAndVersion() then
    local curTime = AccountManager:getSvrTime()
    if avatarVIP > curTime then
      self.data.avatarVIP = avatarVIP
    else
      self.data.avatarVIP = nil
    end
  else
    self.data.avatarVIP = nil
  end
end

function ShopDataManager:GetAvatarVIP()
  if self.data.avatarVIP then
    local curTime = AccountManager:getSvrTime()
    if curTime < self.data.avatarVIP then
      return self.data.avatarVIP
    end
  end
  return nil
end

function ShopDataManager:GetAvatarVIPLeftDay()
  local endTime = self.data.avatarVIP or 0
  local HOUR24 = 86400
  if endTime and 0 <= endTime then
    local curTime = AccountManager:getSvrTime()
    local remainingTime = endTime - curTime
    local day = 0
    if HOUR24 < remainingTime then
      day = math.ceil(remainingTime / HOUR24)
      if 999 < day then
        day = 999
      end
    else
      day = 1
    end
    return day
  end
  return 0
end

function ShopDataManager:GetOwnedSkins(strLen)
  local skinListData = {}
  skinListData.data = {}
  local skinDefs = self:GetSkinDefs()
  for i = 1, #skinDefs do
    local skinDef = skinDefs[i]
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      table.insert(skinListData.data, skinDef.ID)
    end
  end
  local str = JSON:encode(skinListData)
  local cfgLen = str and str:len()
  if cfgLen >= strLen - 1 then
    return ""
  end
  return str
end

function ShopDataManager:GetOwnedSkinParts(strLen)
  local skinPartList = {}
  local avatarVIP = self:GetAvatarVIP()
  local serverTime = AccountManager:getSvrTime()
  for k, v in pairs(self.data.skinPartDefs) do
    if not skinPartList[v.Part] then
      skinPartList[v.Part] = {}
    end
    if not self:IsBasePart(v.ModelID) then
      if v.ownedTime == 0 then
        if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
          table.insert(skinPartList[v.Part], v.ModelID)
        else
        end
      elseif self:GetSkinPartIsPassLimitTime(v.ModelID) == 0 then
        table.insert(skinPartList[v.Part], v.ModelID)
      else
        if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
          table.insert(skinPartList[v.Part], v.ModelID)
        else
        end
      end
    end
  end
  local str = JSON:encode(skinPartList)
  local cfgLen = str and str:len()
  if cfgLen >= strLen - 1 then
    return ""
  end
  return str
end

function ShopDataManager:SetUserLotteryGiftLucky(data)
  if data then
    self.data.userLotteryGiftLuckyData = data
  else
    self.data.userLotteryGiftLuckyData = {}
  end
end

function ShopDataManager:GetUserLotteryGiftLucky(id)
  if not self.data.userLotteryGiftLuckyData[id] then
    self.data.userLotteryGiftLuckyData[id] = ns_business_config.gift_mall.welfare_gift_to_id[id] and ns_business_config.gift_mall.welfare_gift_to_id[id].luckylimit[1] or 0
  end
  return self.data.userLotteryGiftLuckyData[id]
end

function ShopDataManager:UpdateUserLotteryGiftLucky(id, luckyValue)
  self.data.userLotteryGiftLuckyData[id] = luckyValue
end

function ShopDataManager:SetUserLotteryGiftLimit(data)
  if data then
    self.data.userLotteryGiftLimitData = data
  else
    self.data.userLotteryGiftLimitData = {}
  end
end

function ShopDataManager:GetUserLotteryGiftLimit(nType)
  if self.data.userLotteryGiftLimitData[nType] then
    return self.data.userLotteryGiftLimitData[nType]
  end
  return {}
end

function ShopDataManager:UpdateUserLotteryGiftLimit(nType, id, count)
  if not self.data.userLotteryGiftLimitData[nType] then
    self.data.userLotteryGiftLimitData[nType] = {
      buy_list = {},
      flush_time = os.time()
    }
  end
  if not self.data.userLotteryGiftLimitData[nType].buy_list then
    self.data.userLotteryGiftLimitData[nType].buy_list = {}
  end
  if not self.data.userLotteryGiftLimitData[nType].buy_list[id] then
    self.data.userLotteryGiftLimitData[nType].buy_list[id] = {all_times = 0, times = 0}
  end
  self.data.userLotteryGiftLimitData[nType].buy_list[id].times = self.data.userLotteryGiftLimitData[nType].buy_list[id].times + count
  self.data.userLotteryGiftLimitData[nType].buy_list[id].all_times = self.data.userLotteryGiftLimitData[nType].buy_list[id].all_times + count
end

function ShopDataManager:SetAllSinscriptionProductInfo()
  self.data.timeSlotInfo = {}
  local productInfo = {}
  self.data.showProductInfo = {}
  self.data.minicoinInfo = {}
  self.data.subscriptionBillingPoint = {}
  local data = ns_shop_config2.ProductInfo
  if data and next(data) then
    for k, value in pairs(data) do
      value.fee_id = k
      table.insert(productInfo, value)
      if value.recharge then
        table.insert(self.data.showProductInfo, value)
        table.insert(self.data.minicoinInfo, value.recharge)
      end
    end
    table.sort(self.data.showProductInfo, function(a, b)
      return a.bak_minib < b.bak_minib
    end)
    table.sort(self.data.minicoinInfo, function(a, b)
      return a.Cost < b.Cost
    end)
    for i = 1, #self.data.showProductInfo do
      local tempdata = {}
      local billingPoint = {}
      for j = 1, #productInfo do
        if productInfo[j].gear_id == self.data.showProductInfo[i].gear_id then
          table.insert(tempdata, productInfo[j])
          table.insert(billingPoint, productInfo[j].fee_id)
        end
      end
      table.sort(tempdata, function(a, b)
        return a.got_times < b.got_times
      end)
      table.insert(self.data.timeSlotInfo, tempdata)
      table.insert(self.data.subscriptionBillingPoint, billingPoint)
    end
  end
end

function ShopDataManager:GetShowSinscriptionProductInfo()
  return self.data.showProductInfo
end

function ShopDataManager:GetFreeNetworkTrafficProductInfo()
  return {
    Num = 0,
    Cost = 18,
    Desc = "",
    Name = "",
    ProductID = 0,
    ID = 0,
    Tag = 4,
    IsHide = 0,
    IconId = 14113,
    Url = ""
  }
end

function ShopDataManager:GetTimeSlotProductInfo()
  return self.data.timeSlotInfo
end

function ShopDataManager:GetRechargeProductInfo()
  return self.data.minicoinInfo
end

function ShopDataManager:SetSubscriptionStatus(data)
  self.data.subscriptionStatus = {}
  self.data.originalSubscriptionStatus = {}
  if data then
    self.data.originalSubscriptionStatus = data
    local billingPoint = self:GetSubscriptionBillingPoint()
    local newStatusData = {}
    for i = 1, #billingPoint do
      local cur = {}
      local tempdata = billingPoint[i]
      for j = 1, #tempdata do
        for k, v in pairs(data) do
          if tempdata[j] == tonumber(k) then
            cur[tonumber(k)] = v
          end
        end
      end
      table.insert(newStatusData, cur)
    end
    self.data.subscriptionStatus = newStatusData
  end
end

function ShopDataManager:GetOrSubscriptionStatus()
  return self.data.originalSubscriptionStatus
end

function ShopDataManager:GetSubscriptionStatus()
  return self.data.subscriptionStatus
end

function ShopDataManager:GetSubscriptionBillingPoint()
  return self.data.subscriptionBillingPoint
end

function ShopDataManager:GetMiniCoinSubscriptionProductID(fee_id)
  local data = ns_shop_config2.products_to_fee_id_config
  local appid = GetClientInfo():getApiId()
  local tradeId = ""
  if appid == 7 then
    if data.HW_Product_ID then
      for key, value in pairs(data.HW_Product_ID) do
        if fee_id == value then
          tradeId = tostring(key)
          break
        end
      end
    end
  elseif appid == 45 then
    tradeId = tostring(fee_id)
  end
  return tradeId
end

function ShopDataManager:GetMiniCoinSubscribeStatus()
  local statusData = self:GetSubscriptionStatus()
  local curTime = AccountManager:getSvrTime()
  local newStatus = {}
  for i, v1 in ipairs(statusData) do
    local status = 0
    if next(v1) then
      local isHide = false
      for _, v2 in pairs(v1) do
        if v2.IsFired == 0 then
          isHide = true
          break
        elseif curTime < v2.VaildTimeStamp then
          isHide = true
          break
        end
      end
      if isHide then
        status = 1
      else
        status = 0
      end
    end
    newStatus[i] = status
  end
  return newStatus
end

function ShopDataManager:GetSubscribeExpireStatus()
  local expire_feeid = {}
  local statusData = self:GetSubscriptionStatus()
  local remindTime = ns_shop_config2.shop_subscription.remind_day
  local curTime = AccountManager:getSvrTime()
  for i, v1 in ipairs(statusData) do
    local max
    local fee_id = 0
    for k, v2 in pairs(v1) do
      if max == nil then
        max = v2
        fee_id = k
      end
      if max.VaildTimeStamp < v2.VaildTimeStamp then
        fee_id = k
        max = v2
      end
    end
    if max and max.IsFired == 1 and fee_id ~= 0 then
      local t = max.VaildTimeStamp - curTime
      if 0 < t and t <= remindTime * 86400 then
        table.insert(expire_feeid, fee_id)
      end
    end
  end
  return expire_feeid
end

function ShopDataManager:IsMiniCoinProductID(productID)
  local data = ns_shop_config2.products_to_fee_id_config
  local appid = GetClientInfo():GetAppId()
  local isFind = true
  if appid == 7 then
    if data.HW_Product_ID then
      for key, value in pairs(data.HW_Product_ID) do
        if tonumber(productID) == key then
          isFind = false
          break
        end
      end
    end
  elseif appid == 45 and data.iOS_Product_ID then
    local prefix = data.iOS_Product_Pre
    local keyData = {}
    for k, v in pairs(data.iOS_Product_ID) do
      local newkey = prefix .. k
      table.insert(keyData, newkey)
    end
    for key, value in pairs(keyData) do
      if productID == value then
        isFind = false
        break
      end
    end
  end
  return isFind
end

function ShopDataManager:SetAllWeaponSkinData(data)
  self.data.allWeaponskinData = data
end

function ShopDataManager:GetAllWeaponSkinData()
  return self.data.allWeaponskinData
end

function ShopDataManager:GetWeaponSkinTime(id)
  if self.data.allWeaponskinData[id] then
    return self.data.allWeaponskinData[id].expired
  end
  return 0
end

function ShopDataManager:UpdateWeaponSkin(id, val)
  if self.data.allWeaponskinData[id] then
    self.data.allWeaponskinData[id].expired = val
  else
    self.data.allWeaponskinData[id] = {expired = val}
  end
end

function ShopDataManager:SetUseWeaponSkinData(data)
  self.data.useWeaponskinData = data
end

function ShopDataManager:HasUseWeaponSkin(id, weaonType)
  if self.data.useWeaponskinData[weaonType] and self.data.useWeaponskinData[weaonType] == id then
    return true
  end
  return false
end

function ShopDataManager:FindCurrentWeaponDef(skinId)
  if next(ns_shop_forever_weaponskin_config) then
    for key, value in pairs(ns_shop_forever_weaponskin_config) do
      if skinId == value.SkinID then
        return value
      end
    end
  end
  return nil
end

function ShopDataManager:FindSameWeaponSkinData(skinId)
  local weapontab = {}
  if next(ns_shop_all_weaponskin_config) then
    for key, value in pairs(ns_shop_all_weaponskin_config) do
      if skinId == value.SkinID then
        table.insert(weapontab, value)
      end
    end
    table.sort(weapontab, function(a, b)
      return tonumber(a.ExpireTimeType) > tonumber(b.ExpireTimeType)
    end)
  end
  return weapontab
end

function ShopDataManager:RequestTreasureSkinInfo(callBack)
  local function callback(ret)
    if ret and ret.ret == 0 and ret.data then
      self.data.treasureSkinData = ret.data
      
      if callBack then
        callBack()
      end
    end
  end
  
  local temp_url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "get_skin_spray_ids"
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
end

function ShopDataManager:GetTreasureSkinData()
  return self.data.treasureSkinData or {}
end

function ShopDataManager:CleanTreasureSkinData()
  self.data.treasureSkinData = {}
end

function ShopDataManager:IsTreasureSkinId(skinId)
  for k, v in pairs(ns_business_config.webItems or {}) do
    if v.ifgather == 1 and v.modelid == skinId then
      return true
    end
  end
  return false
end

function ShopDataManager:IsInSaleWeapon(weaponDef)
  local BeginTime = weaponDef.BeginTime or 0
  local EndTime = weaponDef.EndTime and weaponDef.EndTime ~= 0 and weaponDef.EndTime or math.huge
  local curTime = AccountManager:getSvrTime()
  if BeginTime > curTime or EndTime < curTime then
    return false
  end
  return true
end

function ShopDataManager:IsInCloseEnv(CloseEnv)
  local env = GetClientInfo():getGameData("game_env") or 0
  if type(CloseEnv) == "string" and CloseEnv ~= "" then
    if string.find(CloseEnv, ",") then
      local CloseEnvList = string.split(CloseEnv, ",")
      if next(CloseEnvList) then
        for _, Env in ipairs(CloseEnvList) do
          if tostring(env) == Env then
            return false
          end
        end
      end
    end
  elseif type(CloseEnv) == "number" and env == CloseEnv then
    return false
  end
  return true
end

function ShopDataManager:IsOpenMinVersion(version_min)
  if type(version_min) == "string" and version_min ~= "" then
    local version_min_ = GetClientInfo():clientVersionFromStr(version_min)
    local version_now_ = GetClientInfo():clientVersion()
    if version_min_ > version_now_ then
      return false
    end
  end
  return true
end

function ShopDataManager:IsCustomSkinOwned(part_id)
  for k, v in pairs(self.data.skinPartDefs or {}) do
    if v.ModelID == part_id and v.ownedTime == -1 then
      return true
    end
  end
  return false
end

function ShopDataManager:FindMiniCoinSubscriptionProductID(productID)
  local data = ns_shop_config2.products_to_fee_id_config
  local appid = GetClientInfo():getApiId()
  local isFind = false
  if if_show_shop_subscription() then
    if appid == 7 then
      if data.HW_Product_ID then
        for key, value in pairs(data.HW_Product_ID) do
          if tonumber(productID) == key then
            isFind = true
            break
          end
        end
      end
    elseif appid == 45 and data.iOS_Product_ID then
      local prefix = data.iOS_Product_Pre
      local keyData = {}
      for k, v in pairs(data.iOS_Product_ID) do
        local newkey = prefix .. k
        table.insert(keyData, newkey)
      end
      for key, value in pairs(keyData) do
        if productID == value then
          isFind = true
          break
        end
      end
    end
  end
  return isFind
end

function ShopDataManager:RegisterShopEvent(eventName, callback)
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(eventName .. "_" .. TaskType.benefits, callback, self)
end

function ShopDataManager:GetSkinTasks()
  return self.skinTaskList
end

function ShopDataManager:SyncSkinTasks()
  if not self.skinTaskList or not next(self.skinTaskList) then
    print("OwnedSkinsTask \229\136\151\232\161\168\230\152\175\231\169\186\231\154\132")
    return false
  end
  local needWaitCnt = 0
  for _, _skinTaskInfo in ipairs(self.skinTaskList) do
    needWaitCnt = needWaitCnt + self:SendOwnedSkinsTaskMsg(_skinTaskInfo.skinId)
  end
  return needWaitCnt ~= 0
end

function ShopDataManager:SendOwnedSkinsTaskMsg(skinId)
  local skinSeatInfos = self:GetSkinSeatInfos(3)
  local skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  if skinTime and skinTime == -1 then
    local cacheData = self.data.requestCache[skinId]
    if cacheData and os.time() < cacheData.curTime then
      print("OwnedSkinsTask \228\184\141\233\135\141\229\164\141\229\143\145\233\128\129\228\187\187\229\138\161 skinId=", skinId)
      return 0
    end
    print("OwnedSkinsTask \229\143\145\233\128\129\228\187\187\229\138\161 skinId=", skinId)
    local taskMgr = GetInst("UserTaskTriggerManager")
    taskMgr:TriggerUserTask(UserTaskReportType.UserTaskReportType_BuySkin, skinId, 1)
    self.data.requestCache[skinId] = {
      curTime = os.time() + 3,
      skinId = skinId
    }
    return 1
  else
    print("OwnedSkinsTask \228\184\141\231\172\166\229\144\136\230\139\165\230\156\137\230\157\161\228\187\182 skinId=", skinId, ",skinTime=", skinTime)
  end
  return 0
end

function ShopDataManager:OnTaskServiceUpdate(evtName, msg)
  if not (msg and msg.code == 0 and msg.data) or type(msg.data) ~= "table" then
    return
  end
  self.skinTaskList = {}
  for i, _taskInfo in ipairs(msg.data) do
    for conditionsType, conditions in pairs(_taskInfo.progress) do
      for conditionsId, progress in pairs(conditions) do
        if tonumber(conditionsType) then
          conditionsType = tonumber(conditionsType)
        end
        if tonumber(conditionsId) then
          conditionsId = tonumber(conditionsId)
        end
        if conditionsType == UserTaskReportType.UserTaskReportType_BuySkin and tonumber(conditionsId) then
          local _skinId = conditionsId
          print("OwnedSkinsTask OnTaskServiceUpdate _skinId=", _skinId, ",task_statu=", _taskInfo.task_status, _taskInfo)
          if _taskInfo.task_status == TaskStatueTreasureEnum.TaskReceived then
            table.insert(self.skinTaskList, {skinId = _skinId, taskInfo = _taskInfo})
          end
        end
      end
    end
  end
  self:SyncSkinTasks()
end

function ShopDataManager:ShieldPartsColorBlock(ModelID)
  print("ShopDataManager:ShieldPartsColorBlock not ns_version.ShieldPartsSkinColorCfg ", not ns_version.ShieldPartsSkinColorCfg)
  if not ns_version.ShieldPartsSkinColorCfg or not check_apiid_ver_conditions(ns_version.ShieldPartsSkinColorCfg) then
    return false
  end
  print("ShieldPartsColorBlock ModelID = ", ModelID)
  local cfg = ns_version.ShieldPartsSkinColorCfg.ModelIDList
  if cfg and ModelID and cfg[ModelID] then
    return true
  end
  return false
end

function ShopDataManager:AvatarCfgSwitchControl(oneCfg, key, logTag)
  local curApiId = GetClientInfo():getApiId()
  local curCountry = get_game_country()
  local firstTime = oneCfg.apiidIsOk == nil and oneCfg.countryIsOk == nil and oneCfg.timeIsOk == nil and oneCfg.versionIsOk == nil
  local reasionStr = ""
  if oneCfg.apiidIsOk == nil then
    oneCfg.apiidIsOk = false
    reasionStr = "apiidIsOk = false"
    if oneCfg.apiids then
      local finder_ = "," .. curApiId .. ","
      local ret = string.find("," .. oneCfg.apiids .. ",", finder_)
      if ret then
        oneCfg.apiidIsOk = true
      end
    elseif oneCfg.apiids_no then
      local finder_ = "," .. curApiId .. ","
      local ret = string.find("," .. oneCfg.apiids_no .. ",", finder_)
      if not ret then
        oneCfg.apiidIsOk = true
      end
    else
      oneCfg.apiidIsOk = true
    end
  end
  if oneCfg.countryIsOk == nil then
    oneCfg.countryIsOk = false
    reasionStr = "countryIsOk = false"
    if oneCfg.oncountry then
      local finder_ = "," .. curCountry .. ","
      local ret = string.find("," .. oneCfg.oncountry .. ",", finder_)
      if ret then
        oneCfg.countryIsOk = true
      end
    elseif oneCfg.offcountry then
      local finder_ = "," .. curCountry .. ","
      local ret = string.find("," .. oneCfg.offcountry .. ",", finder_)
      if not ret then
        oneCfg.countryIsOk = true
      end
    else
      oneCfg.countryIsOk = true
    end
  end
  oneCfg.timeIsOk = true
  if oneCfg.startime then
    local now_ = getServerNow()
    local start_time_ = uu.get_time_stamp(oneCfg.startime)
    if now_ < start_time_ then
      oneCfg.timeIsOk = false
      reasionStr = "startime timeIsOk = false" .. tostring(start_time_)
    end
  end
  if oneCfg.endtime then
    local now_ = getServerNow()
    local end_time_ = uu.get_time_stamp(oneCfg.endtime)
    if now_ > end_time_ then
      oneCfg.timeIsOk = false
      reasionStr = "end_time_ timeIsOk = false" .. tostring(end_time_)
    end
  end
  if oneCfg.versionIsOk == nil then
    oneCfg.versionIsOk = true
    if oneCfg.version_min then
      local version_min_ = GetClientInfo():clientVersionFromStr(oneCfg.version_min)
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_min_ > version_now_ then
        oneCfg.versionIsOk = false
        reasionStr = "version_min_ versionIsOk = false" .. tostring(version_min_)
      end
    end
    if oneCfg.version_max then
      local version_max_ = GetClientInfo():clientVersionFromStr(oneCfg.version_max)
      local version_now_ = GetClientInfo():GetClientVersion()
      if version_max_ < version_now_ then
        oneCfg.versionIsOk = false
        reasionStr = "version_max_ versionIsOk = false" .. tostring(version_max_)
      end
    end
  end
  local cfgOk = oneCfg.apiidIsOk and oneCfg.countryIsOk and oneCfg.timeIsOk and oneCfg.versionIsOk
  if firstTime then
    DebugRechargeActivityPrint("ShopDataManager:AvatarCfgSwitchControl isok:", cfgOk, logTag, key, reasionStr)
  end
  return cfgOk
end

function ShopDataManager:GetAvatarCfgSortList()
  if not ns_shop_config2.top_avatar_oversea then
    return nil
  end
  for key, oneCfg in ipairs(ns_shop_config2.top_avatar_oversea) do
    if oneCfg.open == 1 then
      local cfgOk = self:AvatarCfgSwitchControl(oneCfg, key, "avatarSort")
      if cfgOk then
        if not oneCfg.avataridList then
          local avataridList = string.split(oneCfg.avatarid, ",")
          oneCfg.avataridList = {}
          local count = #avataridList
          for index, value in ipairs(avataridList) do
            oneCfg.avataridList[tonumber(value)] = count - index + 1
          end
        end
        return oneCfg.avataridList
      end
    end
  end
  return nil
end

function ShopDataManager:GetAvatarADGainPlayCount(callbackFn, forceLoad)
  DebugRechargeActivityPrint("GetAvatarADGainPlayCount", forceLoad)
  
  local function doCallback(adPlayData)
    if callbackFn then
      callbackFn(adPlayData)
    end
  end
  
  if not forceLoad and self.avatarTodayADPlayData then
    doCallback(self.avatarTodayADPlayData)
  else
    threadpool:work(function()
      DebugRechargeActivityPrint("GetAvatarADGainPlayCount AccountManager:avatar_shopsvr_ad_info_by_business")
      local code, ret2 = AccountManager:avatar_shopsvr_ad_info_by_business()
      if code == ErrorCode.OK then
        self.avatarTodayADPlayData = ret2
        DebugRechargeActivityPrint("GetAvatarADGainPlayCount AccountManager:avatar_shopsvr_ad_info_by_business finish", table.tostring(self.avatarTodayADPlayData))
      else
      end
      if self.avatarTodayADPlayData then
        doCallback(self.avatarTodayADPlayData)
      end
    end)
  end
end

function ShopDataManager:GetTodayTotalADPlayTimes()
  local totalCount = self.avatarTodayADPlayData and self.avatarTodayADPlayData.total
  return totalCount
end

function ShopDataManager:GetAvatarADPlayCount(ModelID)
  if self.avatarTodayADPlayData and self.avatarTodayADPlayData.list then
    return self.avatarTodayADPlayData.list[tostring(ModelID)] or 0
  end
  return 0
end

function ShopDataManager:GetADPlayConfigByModelId(ModelID)
  if not ModelID then
    return
  end
  if not self.avatarADPlayTimesConfig then
    local adConfig, set_id = self:GetADPlayTimesConfig()
    if adConfig and adConfig.avts then
      self.avatarADPlayTimesConfig = {}
      for list_id, avtValue in ipairs(adConfig.avts) do
        if avtValue.id and type(avtValue.id) == "string" then
          local idsList = string.split(avtValue.id, ",")
          for _, oneId in ipairs(idsList) do
            self.avatarADPlayTimesConfig[tonumber(oneId)] = {
              ad_id = avtValue.ad_id,
              time = avtValue.time,
              count = avtValue.count,
              set_id = set_id,
              list_id = list_id
            }
          end
        end
      end
    end
  end
  return self.avatarADPlayTimesConfig and self.avatarADPlayTimesConfig[ModelID]
end

function ShopDataManager:GetADPlayTimesConfig()
  if not ns_shop_config2.ads_avatar then
    return nil
  end
  for key, oneCfg in ipairs(ns_shop_config2.ads_avatar) do
    if oneCfg.open == 1 then
      local cfgOk = self:AvatarCfgSwitchControl(oneCfg, key, "adconfig")
      if cfgOk then
        return oneCfg, key
      end
    end
  end
  return nil
end

function ShopDataManager:UpdateSingleAvatarExpireTime(ModelID, ExpireTime)
  if not ExpireTime then
    return
  end
  local skinDef = self:GetSkinPartDefById(ModelID)
  skinDef.ownedTime = ExpireTime
end

function ShopDataManager:SetAvatarInfo(data)
  self.data.avatarInfo = {}
  for seatId, value in pairs(data) do
    self.data.avatarInfo[seatId] = value
  end
end

function ShopDataManager:GetAvatarStatusBySeatId(seatId)
  if self.data.avatarInfo and self.data.avatarInfo[seatId] then
    return self.data.avatarInfo[seatId].state
  end
  return 1
end

function ShopDataManager:GetAvatarNameBySeatId(seatId)
  if self.data.avatarInfo and self.data.avatarInfo[seatId] then
    local name = string.gsub(self.data.avatarInfo[seatId].name, "\n", "")
    return name
  end
  return ""
end

function ShopDataManager:SetAvatarInfoBySeatId(seatId, data)
  if self.data.avatarInfo and self.data.avatarInfo[seatId] then
    self.data.avatarInfo[seatId] = data
  end
end

function ShopDataManager:IsMiniCoinLimited(id)
  local config = ns_shop_config2.Shop_RechargeApiidLimit_Switch
  print("ShopDataManager:IsMiniCoinLimited id = ", id, ", config = ", config)
  if config and config[id] and check_apiid_ver_conditions(config[id]) then
    return true
  end
  return false
end

function ShopDataManager:CanLoadMiniCoin(miniCoinDef)
  if miniCoinDef == nil then
    return false
  end
  local alreadyNum = AccountManager:getAccountData():getAlreadyBuyNum(miniCoinDef.PurchaseLimitID)
  if miniCoinDef.IsHide then
    return false
  end
  if miniCoinDef.PurchaseLimitID > 0 and alreadyNum >= miniCoinDef.BuyNum then
    return false
  end
  if GetClientInfo():GetAppId() ~= 6 and GetClientInfo():GetAppId() ~= 5 and not SdkManager:hasTPPay() and miniCoinDef.Cost > 30 then
    return false
  end
  return true
end

function ShopDataManager:IsMiniCoinUnavailble(id)
  local shop_recharge = ns_shop_config2.shop_recharge
  if shop_recharge and shop_recharge.double_reward and check_apiid_ver_conditions(shop_recharge.double_reward) then
    local double_reward = shop_recharge.double_reward
    local apiId = GetClientInfo():GetAppId()
    local config
    if GetClientInfo():isApple() then
      if 300 <= apiId then
        config = double_reward.minicoin_ios_en
      else
        config = double_reward.minicoin_ios
      end
    elseif 300 <= apiId and apiId <= 399 then
      if apiId == 345 or apiId == 346 then
        config = double_reward.minicoin_ios_en
      else
        config = double_reward.minicoin_google
      end
    elseif apiId == 410 or apiId == 402 or apiId == 411 then
      config = double_reward.minicoin_google
    else
      config = double_reward.minicoin
    end
    if config then
      for i = 1, #config do
        if config[i].id == id and config[i].open == 0 then
          return true
        end
      end
    end
  end
  return false
end

function ShopDataManager:InsertMiniCoinData(miniCoinDef)
  if self:CanLoadMiniCoin(miniCoinDef) and not self:IsMiniCoinUnavailble(miniCoinDef.ID) and not self:IsMiniCoinLimited(miniCoinDef.ID) then
    if miniCoinDef.Order and miniCoinDef.Order > 0 then
      local orderIndex = 0
      for idx = 1, miniCoinDef.Order do
        local index = miniCoinDef.Order + 1 - idx
        if self.data.miniCoinList[index] and 0 < self.data.miniCoinList[index].Order then
          orderIndex = index + 1
          break
        end
      end
      if orderIndex == 0 then
        if self.data.miniCoinList[1] and 0 < self.data.miniCoinList[1].Order then
          table.insert(self.data.miniCoinList, miniCoinDef.Order, miniCoinDef)
        else
          table.insert(self.data.miniCoinList, 1, miniCoinDef)
        end
      elseif 0 < orderIndex then
        table.insert(self.data.miniCoinList, orderIndex, miniCoinDef)
      else
        table.insert(self.data.miniCoinList, miniCoinDef)
      end
    else
      table.insert(self.data.miniCoinList, miniCoinDef)
    end
  end
end

function ShopDataManager:GetMiniCoinDefByIndex(index)
  if GetClientInfo():GetAppId() == 5 then
    index = index + 13
  end
  return DefMgr:getMiniCoinDefByIndex(index)
end

function ShopDataManager:InitMiniCoinList()
  self.data.miniCoinList = {}
  local num = DefMgr:getMiniCoinNum()
  for i = 1, num do
    local miniCoinDef = self:GetMiniCoinDefByIndex(i - 1)
    self:InsertMiniCoinData(miniCoinDef)
  end
  local coinList = self.data.miniCoinList
  if 0 < #coinList and coinList[1].Sort then
    table.sort(self.data.miniCoinList, function(a, b)
      return a.Sort < b.Sort
    end)
  end
  GetInst("ShopDataManager"):InitMiniCoinAskForList()
  return copy_table(self.data.miniCoinList)
end

function ShopDataManager:GetMiniCoinList()
  return copy_table(self.data.miniCoinList)
end

function ShopDataManager:GetMiniCoinDataByIndex(index)
  if index and 0 < index and self.data.miniCoinList then
    return self.data.miniCoinList[index]
  end
  return nil
end

function ShopDataManager:IsAskForAvailable()
  if ns_shop_config2 and ns_shop_config2.demand_minicoin_conf and check_apiid_ver_conditions(ns_shop_config2.demand_minicoin_conf) and ns_shop_config2.demand_minicoin_conf.cfg then
    return true
  end
  return false
end

function ShopDataManager:InitMiniCoinAskForList()
  if self:IsAskForAvailable() then
    self.data.miniCoinAskForList = {}
    local count = #self.data.miniCoinList
    for i = 1, count do
      local data = self.data.miniCoinList[i]
      if data and data.BuyNum == 0 then
        table.insert(self.data.miniCoinAskForList, {
          ID = data.ID,
          Name = data.Name,
          IconId = data.IconId,
          Num = data.Num,
          Cost = data.Cost,
          Desc = data.Desc,
          IsHide = data.IsHide,
          Tag = data.Tag
        })
      end
    end
    return copy_table(self.data.miniCoinAskForList)
  end
  return nil
end

function ShopDataManager:GetMiniCoinAskForList()
  if self.data.miniCoinAskForList then
    return copy_table(self.data.miniCoinAskForList)
  end
  return nil
end

function ShopDataManager:GetUnlimitedCfg()
  local cfg = copy_table(ns_shop_config2.unlimited_data_all)
  if cfg and check_apiid_ver_conditions(cfg) then
    cfg.Num = 0
    cfg.Cost = 0
    cfg.Desc = ""
    cfg.Name = ""
    cfg.ProductID = 0
    cfg.ID = 0
    cfg.Tag = 5
    cfg.IsHide = 0
    cfg.IconId = 0
    return cfg
  end
  return nil
end

function ShopDataManager:GetMiniYouKuVipCfg()
  local cfg = GetInst("ShopService"):GetMiniYoukuVipConfig()
  if cfg and check_apiid_ver_conditions(cfg) then
    cfg.Num = 0
    cfg.Cost = 0
    cfg.Desc = ""
    cfg.ProductID = 0
    cfg.ID = 0
    cfg.Tag = 7
    cfg.IsHide = 0
    cfg.IconId = 0
    return cfg
  end
  return nil
end

function ShopDataManager:configFirstRecharge()
  if ActivityMainCtrl and ActivityMainCtrl.RequestWelfareRewardData then
    ActivityMainCtrl:RequestWelfareRewardData("loop=1")
  end
  self.data.firstRechargeData.id = self.define.ns_ma.firstRechargeTaskId
  self.data.firstRechargeData.index = 51
  self.define.ns_ma.func.resetMAUI(self.data.firstRechargeData.index)
  if self.define.ns_ma.reward_list[self.data.firstRechargeData.id] ~= nil then
    self.data.firstRechargeData.stat = self.define.ns_ma.reward_list[self.data.firstRechargeData.id].stat or 0
  else
    self.data.firstRechargeData.stat = 0
  end
  if self.define.ns_ma.server_config[self.data.firstRechargeData.index] ~= nil then
    self.define.isHaveFirstCharge = true
    self.data.firstRechargeData.giftId = self.define.ns_ma.server_config[self.data.firstRechargeData.index][1].gift[1].id
  else
    self.define.isHaveFirstCharge = false
    self.data.firstRechargeData.giftId = 0
  end
end

function ShopDataManager:UpdateLocalWeaponSkin(itemDef)
  if not itemDef then
    return
  end
  local weaponSkinData = self:FindSameWeaponSkinData(itemDef.ShowId)
  local expired = 0
  local nowTime = self.data.allWeaponskinData[itemDef.ShowId] and self.data.allWeaponskinData[itemDef.ShowId].expired or getServerNow()
  for i, v in ipairs(weaponSkinData) do
    if v.Name == itemDef.Name then
      expired = v.ExpireTime == -1 and v.ExpireTime or nowTime + v.ExpireTime
      break
    end
  end
  self:UpdateWeaponSkin(itemDef.ShowId, expired)
end

function ShopDataManager:GetBagBuyEnable()
  local default, buy_unlock, vip_unlock = self:GetWarehouseBagSize()
  return buy_unlock < 50
end

function ShopDataManager:GetWarehouseBagSize()
  local maxCount = AccountManager:getAccountData():getBagMaxCap()
  local default = 256
  local vip_unlock = GetInst("MembersSysMgr"):IsMember() and 50 or 0
  local buy_unlock = maxCount - default - vip_unlock
  return default, buy_unlock, vip_unlock
end

function ShopDataManager:OrganizeSkinPartDefsToSkinLibV2()
  local retDef = {}
  local srcSkinPartDefs = self:GetSkinPartDefs()
  for i = 1, #srcSkinPartDefs do
    if not self:IsBasePart(srcSkinPartDefs[i].ModelID) then
      srcSkinPartDefs[i].adCfg = self:GetADPlayConfigByModelId(srcSkinPartDefs[i].ModelID)
      table.insert(retDef, srcSkinPartDefs[i])
    end
  end
  self:SortSkinPartDefault(retDef)
end

function ShopDataManager:SortSkinPartDefault(retDef)
  local sortPartList = self:GetAvatarCfgSortList()
  local isEnableConfigSort = sortPartList ~= nil
  
  local function remoteCfgSort(skinDef1, skinDef2)
    local versionWeight1 = sortPartList[skinDef1.ModelID] or 0
    local versionWeight2 = sortPartList[skinDef2.ModelID] or 0
    if versionWeight1 == 0 and versionWeight2 == 0 then
      return nil
    else
    end
    return versionWeight1 > versionWeight2
  end
  
  local function calDefaultSortWeight(skinDef1, skinDef2)
    local weight1 = 0
    local weight2 = 0
    if skinDef1 and skinDef2 then
      if self:GetSkinPartIsInLimitSale(skinDef1.ModelID) and self:GetSkinPartIsPassLimitTime(skinDef1.ModelID) == 0 then
        weight1 = weight1 + SkinLibv2ModelSortPart.sortBase1
      end
      if self:GetSkinPartIsInLimitSale(skinDef2.ModelID) and self:GetSkinPartIsPassLimitTime(skinDef2.ModelID) == 0 then
        weight2 = weight2 + SkinLibv2ModelSortPart.sortBase1
      end
      if self:GetSkinPartIsHotSale(skinDef1.ModelID) then
        weight1 = weight1 + SkinLibv2ModelSortPart.sortBase2
      end
      if self:GetSkinPartIsHotSale(skinDef2.ModelID) then
        weight2 = weight2 + SkinLibv2ModelSortPart.sortBase2
      end
      weight1 = weight1 + skinDef1.ModelID
      weight2 = weight2 + skinDef2.ModelID
    end
    return weight1, weight2
  end
  
  local function defaultSortFuc(skinDef1, skinDef2)
    if isEnableConfigSort then
      local versionRet = remoteCfgSort(skinDef1, skinDef2)
      if versionRet ~= nil then
        return versionRet
      end
    end
    local weight1, weight2 = calDefaultSortWeight(skinDef1, skinDef2)
    if weight2 < weight1 then
      return true
    elseif weight1 == weight2 then
      return false
    else
      return false
    end
  end
  
  local function topping(conditionFunc)
    if ns_shop_config2.top_avatar then
      local now = os.time()
      local config = ns_shop_config2.top_avatar
      if check_apiid_ver_conditions(config) and now >= config.startime and now <= config.endtime then
        local index = 1
        local idList = config.id
        for j = 1, #retDef do
          local skinDef = retDef[j]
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
            table.remove(retDef, j)
            table.insert(retDef, index, skinDef)
            index = index + 1
          end
        end
      end
    end
  end
  
  table.sort(retDef, defaultSortFuc)
  topping()
  self:SetSkinPartTypeDefs(retDef)
  self.skinPartDefs = retDef
end

function ShopDataManager:SetSkinPartTypeDefs(retDef)
  self.skinPartTypeDefs = {}
  for i = 1, #retDef do
    local aDef = retDef[i]
    if not self.skinPartTypeDefs[aDef.Part] then
      self.skinPartTypeDefs[aDef.Part] = {}
    end
    table.insert(self.skinPartTypeDefs[aDef.Part], aDef)
  end
  self.skinPartTypeDefs[10] = retDef
  self:GetLibV2PartHistory(retDef)
end

function ShopDataManager:GetLibV2PartHistory(retDef)
  self.skinPartTypeDefs[11] = {}
  local historyPartDefs = self:GetPartHistory()
  for i = 1, #historyPartDefs do
    local aDef = historyPartDefs[i]
    for j = 1, #retDef do
      local bDef = retDef[j]
      if aDef.ModelID == bDef.ModelID then
        table.insert(self.skinPartTypeDefs[11], aDef)
        break
      end
    end
  end
end

function ShopDataManager:GetSkinLibV2DefaultSortDef()
  return self.skinPartDefs, self.skinPartTypeDefs
end
