local ShopCustomSkinLibv2Model = Class("ShopCustomSkinLibv2Model", ClassList.UIBaseModel)
_G.SkinLibv2ModelSortPart = {
  iconPath = "ui/roleicons/avatar_icon1000_%s.png",
  defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
  sortBase1 = 1000000,
  sortBase2 = 10000,
  sortBase3 = 100,
  sortBase4 = 1
}

function ShopCustomSkinLibv2Model:Create(param)
  return ClassList.ShopCustomSkinLibv2Model.new(param)
end

function ShopCustomSkinLibv2Model:Init(param)
  self.data = {}
  self:setIncomingParam(param)
  self.define.actorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      25,
      -320
    },
    actorScale = 1.5,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.6,
    actorId = 4000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.dress = {
    partTypes = {
      {
        index = 1,
        partType = 10,
        nameID = 9277,
        icon = "icon_custom_all",
        oID = "AllTab"
      },
      {
        index = 2,
        partType = 11,
        nameID = 1051,
        icon = "icon_custom_record",
        oID = "HistoryTab"
      },
      {
        index = 3,
        partType = 1,
        nameID = 9235,
        icon = "icon_custom_head",
        oID = "HeadDressTab"
      },
      {
        index = 4,
        partType = 2,
        nameID = 9236,
        icon = "icon_custom_Expression",
        oID = "ExpressionTab"
      },
      {
        index = 5,
        partType = 3,
        nameID = 9237,
        icon = "icon_custom_mask",
        oID = "FacialDecorationTab"
      },
      {
        index = 6,
        partType = 4,
        nameID = 9238,
        icon = "icon_custom_cloth",
        oID = "JacketTab"
      },
      {
        index = 7,
        partType = 5,
        nameID = 9278,
        icon = "icon_custom_hands",
        oID = "HandDressTab"
      },
      {
        index = 8,
        partType = 6,
        nameID = 9239,
        icon = "icon_custom_pants",
        oID = "TrousersTab"
      },
      {
        index = 9,
        partType = 7,
        nameID = 9240,
        icon = "icon_custom_shoes",
        oID = "ShoesTab"
      },
      {
        index = 10,
        partType = 8,
        nameID = 9241,
        icon = "icon_custom_back",
        oID = "BackDecorationTab"
      },
      {
        index = 11,
        partType = 9,
        nameID = 9279,
        icon = "icon_custom_foot",
        oID = "FootprintTab"
      }
    },
    partAnims = {
      100401,
      nil,
      nil,
      100402,
      100403,
      100404,
      nil,
      100405,
      nil
    },
    offsetX = -15,
    offsetY = 12,
    tabHeight = 68
  }
  self.define.skinPartTypeNum = 11
  self.define.skinPartType = {
    none = 0,
    head = 1,
    face = 2,
    mask = 3,
    coat = 4,
    glove = 5,
    pants = 6,
    shoes = 7,
    back = 8,
    footprint = 9
  }
  self.define.partListView = {
    width = 450,
    height = 543,
    cellCountOfRow = 3,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 180
  }
  self.define.part = SkinLibv2ModelSortPart
  self.define.skinListView = {
    width = 1100,
    height = 600,
    titleHeight = 46,
    itemHeight = 300,
    cellCountOfRow = 5,
    titleStartOffsetX = 0,
    titleStartOffsetY = 0,
    itemStartOffsetX = 15,
    itemStartOffsetY = 10,
    offsetX = 147,
    offsetY = 10
  }
  self.define.sortBaseType = {
    default = 1,
    time = 2,
    priceDrop = 3,
    priceRise = 4,
    maleFirst = 5,
    famaleFirst = 6,
    owned = 7,
    minibean = 8,
    minipoint = 9,
    advertobtain = 10
  }
  self.define.sortType = {
    self.define.sortBaseType.default,
    self.define.sortBaseType.time,
    self.define.sortBaseType.priceDrop,
    self.define.sortBaseType.priceRise,
    self.define.sortBaseType.maleFirst,
    self.define.sortBaseType.famaleFirst,
    self.define.sortBaseType.owned,
    self.define.sortBaseType.minipoint
  }
  self.define.sortText = {
    [1] = GenerateUBBStr(GetS(30031)),
    [2] = GenerateUBBStr(GetS(30032)),
    [3] = GenerateUBBStr(GetS(30033)),
    [4] = GenerateUBBStr(GetS(30034)),
    [5] = GenerateUBBStr(GetS(30035)),
    [6] = GenerateUBBStr(GetS(30036)),
    [7] = GenerateUBBStr(GetS(55559)),
    [8] = GenerateUBBStr(GetS(55556))
  }
  self.define.dayTimeBase = 86400
  self.define.leftDayTips = 9009
  self.define.specialPriceTips = 950
  self.define.hotSaleTips = 9285
  self.define.limitSaleTips = 21727
  self.define.limitBuyTips = 21816
  self.define.activityGetTips = 21729
  self.define.useBtn = {cancel = 3018, tryOn = 9283}
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5,
    point = 8,
    advert = 9
  }
  self.define.seatCostType = {
    none = 0,
    bean = 1,
    coin = 2
  }
  self.define.costIconId = {
    none = 0,
    bean = 10000,
    coin = 10002
  }
  self.define.costTitleId = {
    none = 0,
    bean = 372,
    coin = 74,
    unlock = 9229,
    empty = 20239
  }
  self.define.seat = {
    seatType = {
      none = 0,
      normal = 1,
      ar = 2
    },
    titleId = {9246, 20232},
    tipsId = 20488,
    groupSeatMaxNum = 5,
    deleteFail = 773,
    messageBoxType = 5,
    messageBoxTips = 9176,
    unlockTips = 9184,
    lackCoin = 453,
    lackCoin2 = 456,
    lackBean = 4775,
    unlockSuccess = 4773,
    unlockConfirm = 3802
  }
  self.define.useBtn2 = {cancel = 3018, use = 186}
  self.define.saveBtn = {
    unOwnedTips1 = 21728,
    unOwnedTips2 = 21730,
    save = 9178,
    seatFull = 9183,
    sure = 9187,
    defaultScale = 1,
    defaultName = 9255,
    statisticsId = 20001,
    saveFail = 3941
  }
  self.define.friendGiftBtn = {
    unGiftTips1 = 30177,
    unGiftTips2 = 30177,
    unGiftTips3 = 30172,
    isEmpty = 30171,
    DefPart = {
      [1] = 2,
      [4] = 3,
      [6] = 4
    }
  }
  self.define.searchPartType = 12
  self.define.wishListFullTips = 9272
  self.define.wishListExist = 9281
  self.define.wishListAdded = 9282
  self.define.ARPicCheckState = {
    passAudit = 1,
    waitUpload = 2,
    inAudit = 3,
    violation = 4
  }
  self.define.ARUploadLimit = _G.ns_version.custom_skin_upload_oneday or 5
  self.define.ShopServiceInst = GetInst("ShopService")
  self.data.tabOpenList = {}
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.curTabType = 1
  self.data.curPartType = self.define.dress.partTypes[1].partType
  self.data.tryOnSkinParts = {}
  self.data.curPartIndex = 0
  self.data.curPartSortType = self.define.sortBaseType.default
  self.data.skinSeatInfo = {}
  self.data.curSkinCellIndex = 0
  self.data.curSkinItemIndex = 0
  self.data.AvatarVIP = nil
  self.data.NotAvailableAvatar = nil
  self.data.AvatarVIPRenew = true
  self.data.RecommendedList = {}
  self.data.RecommendedIndex = 0
end

function ShopCustomSkinLibv2Model:Start()
  self.ShopDataManager = GetInst("ShopDataManager")
end

function ShopCustomSkinLibv2Model:setIncomingParam(param)
  self.data.incomingParam = param
end

function ShopCustomSkinLibv2Model:getIncomingParam()
  return self.data.incomingParam
end

function ShopCustomSkinLibv2Model:GetDefine()
  return self.define
end

function ShopCustomSkinLibv2Model:getIsUsingArMode()
  return self.isUsingArMode == true
end

function ShopCustomSkinLibv2Model:setIsUsingArMode(isUse)
  self.isUsingArMode = isUse
end

function ShopCustomSkinLibv2Model:getSkinPartTypeData(index)
  if self.define.dress.partTypes[index] then
    return self.define.dress.partTypes[index]
  end
  return {}
end

function ShopCustomSkinLibv2Model:getSkinPartSelectData(index)
  local curPartType = self:GetCurPartType()
  local skinPartTypeDefs = self:GetSkinPartTypeDefs(curPartType)
  local tryOnSkinParts = self:GetTryOnSkinParts()
  local partTypeIndex = self:PartTypeToTypeIndex(curPartType)
  local data = {}
  data.curPartType = curPartType
  data.skinPartTypeDefs = skinPartTypeDefs
  data.tryOnSkinParts = tryOnSkinParts
  data.partTypeIndex = partTypeIndex
  data.partDef = skinPartTypeDefs[index]
  if not data.partDef then
    return nil
  end
  data.cost_TextureHuiresXml = "ui/mobile/texture2/common_icon.xml"
  if data.partDef.CostType == self.define.costType.bean then
    data.cost_iconUrl = "ui://common/common_icon0/icon_bean"
  elseif data.partDef.CostType == self.define.costType.point then
    data.cost_iconUrl = "ui://common/common_icon0/icon10009"
  else
    data.cost_iconUrl = "ui://common/common_icon0/icon_coin"
  end
  data.cost_text = data.partDef.Num
  data.isSelected = self:CheckPartCellCheckState(data.partDef)
  data.owned = data.partDef.ownedTime ~= 0
  local canBuyTable = self:GetCanBuyStatus(data.partDef)
  data.canBuy = canBuyTable.buyBtnShow
  data.isAdvert = data.partDef.CostType == self.define.costType.advert
  if data.isAdvert then
    local game_env = get_game_env()
    local str = string.split(data.partDef.AdTaskId, ",")
    local condition, progress
    if game_env == 10 or #str == 1 then
      condition = self:getTaskCondionById(str[1])
      progress = self:getTaskProgressById(str[1])
    else
      condition = self:getTaskCondionById(str[2])
      progress = self:getTaskProgressById(str[2])
    end
    data.advert_progress = progress
    data.advert_condition = condition
    data.isPc = self:IsPCMode()
  end
  data.adCfg = self.ShopDataManager:GetADPlayConfigByModelId(data.partDef.ModelID)
  if data.adCfg then
    data.isPc = self:IsPCMode()
    data.adPlayCount = self.ShopDataManager:GetAvatarADPlayCount(data.partDef.ModelID)
    data.adButtonGray = self:IsADPlayTimesUseUp()
  end
  data.ExperimentState, data.ExperimentRemainTime = self:GetPartCellExperienceState(data.partDef)
  data.ExperimentRemainTime = self:GetRemainTime(data.ExperimentRemainTime)
  data.buyLimit = self:GetPartBuyLimitState(data.partDef)
  return data
end

function ShopCustomSkinLibv2Model:GetPartCellExperienceState(partDef)
  local isShow = false
  local remainTime = 0
  if partDef.serverTag == GetInst("ShopDataManager").define.skinPartExperienceTag or 0 < partDef.ownedTime then
    remainTime = partDef.ownedTime - AccountManager:getSvrTime()
    if 0 < partDef.ownedTime and 0 < remainTime then
      isShow = true
    else
      isShow = false
    end
  else
    isShow = false
  end
  return isShow, remainTime
end

function ShopCustomSkinLibv2Model:GetPartBuyLimitState(partDef)
  local buyLimitTipsIsShow = false
  local buyLimitTipsStr = ""
  local def = GetInst("ShopDataManager").define
  local standby3
  if partDef.ownedTime ~= -1 then
    if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(partDef.Tag, partDef.ModelID, partDef.CostType) then
      buyLimitTipsIsShow = false
    else
      standby3 = 0
      local saleState = GetInst("ShopDataManager"):GetSkinPartSaleState(partDef.ModelID)
      if partDef.Tag == def.skinPartLimitSaleTag and saleState ~= def.skinPartSaleState.inSale then
        buyLimitTipsStr = GetS(self.define.limitSaleTips)
        buyLimitTipsIsShow = true
        standby3 = 2
      elseif partDef.Tag == def.skinPartLimitBuyTag and saleState ~= def.skinPartSaleState.inSale then
        buyLimitTipsStr = GetS(self.define.limitBuyTips)
        buyLimitTipsIsShow = true
        standby3 = 3
      elseif partDef.Tag == def.skinPartActivityGetTag then
        buyLimitTipsStr = GetS(self.define.activityGetTips)
        buyLimitTipsIsShow = true
        standby3 = 1
      else
        buyLimitTipsIsShow = false
      end
    end
  else
    buyLimitTipsIsShow = false
    local isTryOn = self:CheckPartCellCheckState(partDef)
    if isTryOn then
      standby3 = 2
    else
      standby3 = 3
    end
  end
  return {
    buyLimitTipsIsShow = buyLimitTipsIsShow,
    buyLimitTipsStr = buyLimitTipsStr,
    standby3 = standby3
  }
end

function ShopCustomSkinLibv2Model:GetCanBuyStatus(partDef)
  local def = GetInst("ShopDataManager").define
  local buyBtnShow = false
  local useBtnShow = false
  if partDef.ownedTime ~= -1 then
    local saleState = GetInst("ShopDataManager"):GetSkinPartSaleState(partDef.ModelID)
    if partDef.Tag == def.skinPartLimitSaleTag and saleState ~= def.skinPartSaleState.inSale then
      buyBtnShow = false
      useBtnShow = false
    elseif partDef.Tag == def.skinPartLimitBuyTag and saleState ~= def.skinPartSaleState.inSale then
      buyBtnShow = false
      useBtnShow = false
    elseif partDef.Tag == def.skinPartActivityGetTag then
      buyBtnShow = false
      useBtnShow = false
    else
      buyBtnShow = true
      useBtnShow = false
    end
  else
    buyBtnShow = false
    useBtnShow = true
  end
  return {buyBtnShow = buyBtnShow, useBtnShow = useBtnShow}
end

function ShopCustomSkinLibv2Model:CheckPartCellCheckState(partDef)
  local tryOnSkinParts = self.data.tryOnSkinParts
  local t_parts = tryOnSkinParts[partDef.Part]
  if t_parts and t_parts.ModelID and t_parts.ModelID == partDef.ModelID then
    return true
  end
  return false
end

function ShopCustomSkinLibv2Model:getCurSkinPartAmount()
  local curPartType = self:GetCurPartType()
  local skinPartTypeDefs = self:GetSkinPartTypeDefs(curPartType)
  return #skinPartTypeDefs
end

function ShopCustomSkinLibv2Model:getDressPartTypesNum()
  return #self.define.dress.partTypes
end

function ShopCustomSkinLibv2Model:SetTaskCfg(cfg)
  self.taskCfgData = {}
  for key, value in pairs(cfg) do
    self.taskCfgData[value.task_id] = value
  end
end

function ShopCustomSkinLibv2Model:SetTaskStatus(data)
  self.taskStatusData = {}
  for key, value in pairs(data) do
    self.taskStatusData[value.task_id] = value
  end
end

function ShopCustomSkinLibv2Model:getTaskStatusDataById(taskId)
  if not self.taskStatusData then
    return
  end
  local data = self.taskStatusData[tonumber(taskId)]
  if data then
    return data
  end
end

function ShopCustomSkinLibv2Model:getTaskGiftId(taskId)
  local cfg = self:getTaskCfgById(taskId)
  if cfg then
    return cfg.gifts[1].id
  end
end

function ShopCustomSkinLibv2Model:getTaskProgressById(taskId)
  local data = self:getTaskStatusDataById(taskId)
  local cfg = self:getTaskCfgById(taskId)
  if data and cfg then
    return data.progress[tostring(UserTaskReportType.UserTaskReportType_AvatarWatchAD)][tostring(cfg.gifts[1].id)]
  end
end

function ShopCustomSkinLibv2Model:getTaskCfgById(taskId)
  if not self.taskCfgData then
    return
  end
  local data = self.taskCfgData[tonumber(taskId)]
  if data then
    return data
  end
end

function ShopCustomSkinLibv2Model:getTaskCondionById(taskId)
  local data = self:getTaskCfgById(taskId)
  if data then
    return data.conditions[tostring(UserTaskReportType.UserTaskReportType_AvatarWatchAD)][tostring(data.gifts[1].id)].condition_value
  end
end

function ShopCustomSkinLibv2Model:currentTabPageIsHistory()
  local curPartType = self:GetCurPartType()
  if curPartType == self.define.dress.partTypes[2].partType then
    return true
  end
end

function ShopCustomSkinLibv2Model:SetRecommendedList(list)
  self.data.RecommendedList = list
  self.data.RecommendedIndex = 0
end

function ShopCustomSkinLibv2Model:GetPartList()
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

function ShopCustomSkinLibv2Model:GetPartListStr(partList)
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

function ShopCustomSkinLibv2Model:GetRecommendedList()
  return self.data.RecommendedList
end

function ShopCustomSkinLibv2Model:GetRecommendedIndex()
  return self.data.RecommendedIndex
end

function ShopCustomSkinLibv2Model:SetRecommendedIndex(index)
  self.data.RecommendedIndex = index
end

function ShopCustomSkinLibv2Model:SetCurSkinIndex(cellIndex, itemIndex)
  self.data.curSkinCellIndex = cellIndex
  self.data.curSkinItemIndex = itemIndex
end

function ShopCustomSkinLibv2Model:GetCurSkinIndex()
  return self.data.curSkinCellIndex, self.data.curSkinItemIndex
end

function ShopCustomSkinLibv2Model:OrganizeSkinSeatInfo()
  self.data.skinSeatInfo = {}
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
end

function ShopCustomSkinLibv2Model:GetSkinSeatInfo()
  return self.data.skinSeatInfo
end

function ShopCustomSkinLibv2Model:SetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end

function ShopCustomSkinLibv2Model:GetCurPartIndex()
  return self.data.curPartIndex
end

function ShopCustomSkinLibv2Model:OrganizeSkinPartDefs()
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
      srcSkinPartDefs[i].adCfg = self.ShopDataManager:GetADPlayConfigByModelId(srcSkinPartDefs[i].ModelID)
      table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
    end
  end
  self:SortSkinPartDefs(self.data.curPartSortType)
end

function ShopCustomSkinLibv2Model:GetCurPartSortType()
  return self.data.curPartSortType
end

function ShopCustomSkinLibv2Model:SetCurPartSortType(curPartSortType)
  self.data.curPartSortType = curPartSortType
end

function ShopCustomSkinLibv2Model:SortSkinPartDefs(sortType)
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
  
  local sortPartList = GetInst("ShopDataManager"):GetAvatarCfgSortList()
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
  
  local function timeSortFuc(skinDef1, skinDef2)
    if isEnableConfigSort then
      local versionRet = remoteCfgSort(skinDef1, skinDef2)
      if versionRet ~= nil then
        return versionRet
      end
    end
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
    if sortType == self.define.sortBaseType.priceRise then
      table.sort(normalSkinPartDefs, priceRiseSortFuc)
    elseif sortType == self.define.sortBaseType.priceDrop then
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
    return timeSortFuc(skinDef1, skinDef2)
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
    return timeSortFuc(skinDef1, skinDef2)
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
    return timeSortFuc(skinDef1, skinDef2)
  end
  
  local function advertFirstSortFunc_v2(skinDef1, skinDef2)
    if skinDef1.adCfg ~= nil or skinDef2.adCfg ~= nil then
      if skinDef1.adCfg ~= nil and skinDef2.adCfg ~= nil then
        return timeSortFuc(skinDef1, skinDef2)
      end
      if skinDef1.adCfg ~= nil and skinDef2.adCfg == nil then
        return true
      end
      if skinDef1.adCfg == nil and skinDef2.adCfg ~= nil then
        return false
      end
    end
    return timeSortFuc(skinDef1, skinDef2)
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
  
  if sortType == self.define.sortBaseType.default then
    table.sort(self.data.skinPartDefs, defaultSortFuc)
    topping()
  elseif sortType == self.define.sortBaseType.time then
    table.sort(self.data.skinPartDefs, timeSortFuc)
    topping()
  elseif sortType == self.define.sortBaseType.priceRise then
    priceSortFuc(sortType)
    topping()
  elseif sortType == self.define.sortBaseType.priceDrop then
    priceSortFuc(sortType)
    topping()
  elseif sortType == self.define.sortBaseType.maleFirst then
    maleFirstSortFuc()
    topping(function(skinDef)
      return skinDef.Sex == 1
    end)
  elseif sortType == self.define.sortBaseType.famaleFirst then
    famaleFirstSortFuc()
    topping(function(skinDef)
      return skinDef.Sex == 2
    end)
  elseif sortType == self.define.sortBaseType.owned then
    table.sort(self.data.skinPartDefs, ownedFirstSortFunc)
    topping(function(skinDef)
      return skinDef.ownedTime ~= 0
    end)
  elseif sortType == self.define.sortBaseType.minibean then
    table.sort(self.data.skinPartDefs, minibeanFirstSortFunc)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.bean
    end)
  elseif sortType == self.define.sortBaseType.minipoint then
    table.sort(self.data.skinPartDefs, minipointFirstSortFunc)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.point
    end)
  elseif sortType == self.define.sortBaseType.advertobtain then
    table.sort(self.data.skinPartDefs, advertFirstSortFunc_v2)
    topping(function(skinDef)
      return skinDef.CostType == self.define.costType.advert
    end)
  end
  self:SetSkinPartTypeDefs()
end

function ShopCustomSkinLibv2Model:SetSkinPartTypeDefs()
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

function ShopCustomSkinLibv2Model:GetPartHistory()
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

function ShopCustomSkinLibv2Model:SetSearchKey(key)
  self.data.searchKey = key
end

function ShopCustomSkinLibv2Model:GetSearchKey()
  return self.data.searchKey
end

function ShopCustomSkinLibv2Model:GetSkinPartDefs()
  return self.data.skinPartDefs
end

function ShopCustomSkinLibv2Model:GetSkinPartTypeDefs(partType)
  if not self.isSearchMode then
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

function ShopCustomSkinLibv2Model:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopCustomSkinLibv2Model:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopCustomSkinLibv2Model:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopCustomSkinLibv2Model:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function ShopCustomSkinLibv2Model:GetCurTabType()
  return self.data.curTabType
end

function ShopCustomSkinLibv2Model:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopCustomSkinLibv2Model:GetCurPartType()
  return self.data.curPartType
end

function ShopCustomSkinLibv2Model:SetCurPartType(partType)
  if partType == self.define.searchPartType then
    self.isSearchMode = true
    return
  else
    self.isSearchMode = false
  end
  self.data.curPartType = partType
end

function ShopCustomSkinLibv2Model:SetCurPartDef(def)
  self.data.curPartDef = def
end

function ShopCustomSkinLibv2Model:GetCurPartDef()
  return self.data.curPartDef
end

function ShopCustomSkinLibv2Model:GetShieldPartIndex(shieldPartType)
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

function ShopCustomSkinLibv2Model:ClearTryOnSkinParts()
  self.data.tryOnSkinParts = {}
end

function ShopCustomSkinLibv2Model:InitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end

function ShopCustomSkinLibv2Model:FillTryOnSkinParts()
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

function ShopCustomSkinLibv2Model:SetTryOnSkinPart(isTryOn, partType, partId, defSkin)
  local shieldPartIndexs = {}
  if isTryOn then
    local aShildPartIndex = self:GetShieldPartIndex(partType)
    if aShildPartIndex then
      table.insert(shieldPartIndexs, aShildPartIndex)
    end
    self.data.tryOnSkinParts[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      partDef = deep_copy_table(partDef)
      partDef.skin = defSkin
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
  if not self:currentTabPageIsHistory() then
    GetInst("ShopDataManager"):AddPartToHistory(partId)
    self:GetPartHistory()
  end
  return shieldPartIndexs
end

function ShopCustomSkinLibv2Model:GetTryOnSkinPart(partType)
  return self.data.tryOnSkinParts[partType]
end

function ShopCustomSkinLibv2Model:GetTryOnSkinParts()
  return self.data.tryOnSkinParts
end

function ShopCustomSkinLibv2Model:PartTypeIndexToType(index)
  local partTypesDef = self.define.dress.partTypes
  print("ShopCustomSkinLibv2Model PartTypeIndexToType", partTypesDef)
  return partTypesDef[index].partType
end

function ShopCustomSkinLibv2Model:PartTypeToTypeIndex(partType)
  local partTypesDef = self.define.dress.partTypes
  for i = 1, #partTypesDef do
    local aPartTypeDef = partTypesDef[i]
    if aPartTypeDef.partType == partType then
      return aPartTypeDef.index
    end
  end
end

function ShopCustomSkinLibv2Model:SetARTexture(texture)
  self.data.tryOnTexture = texture
end

function ShopCustomSkinLibv2Model:GetARTexture()
  return self.data.tryOnTexture
end

function ShopCustomSkinLibv2Model:GetPartTypeByIndex(typeIndex)
  return self.define.dress.partTypes[typeIndex] and self.define.dress.partTypes[typeIndex].partType
end

function ShopCustomSkinLibv2Model:RepAiRecommend(reqFinishFn)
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
      if reqFinishFn then
        reqFinishFn()
      end
    else
      print("RandomBtnClicked", code, ret)
    end
  else
    print("RandomBtnClicked error request_ai_recommend_skin_list nil")
  end
end

function ShopCustomSkinLibv2Model:GetSortType()
  return self.define.sortType
end

function ShopCustomSkinLibv2Model:GetSortText()
  return self.define.sortText
end

function ShopCustomSkinLibv2Model:SetCurSearchName(searchName)
  print("ShopCustomSkinLibv2Model:SetCurSearchName searchName", searchName)
  self.searchName = searchName
end

function ShopCustomSkinLibv2Model:GetCurSearchName()
  return self.searchName
end

function ShopCustomSkinLibv2Model:GetCurColorBlockIndex()
  return self.data.curColorBlockIndex
end

function ShopCustomSkinLibv2Model:SetCurColorBlockIndex(blockIndex)
  self.data.curColorBlockIndex = blockIndex
end

function ShopCustomSkinLibv2Model:GetColorBlockHSB()
  return self.data.curColorBlockHSB
end

function ShopCustomSkinLibv2Model:SetColorBlockHSB(h, s, b)
  self.data.curColorBlockHSB = {}
  self.data.curColorBlockHSB[1] = h
  self.data.curColorBlockHSB[2] = s
  self.data.curColorBlockHSB[3] = b
end

function ShopCustomSkinLibv2Model:SetColorBlockHSBByType(colorType, value)
  self.data.curColorBlockHSB[colorType] = value
  self:SetPartColor()
end

function ShopCustomSkinLibv2Model:SetPartColor()
  local tryOnSkinParts = self:GetTryOnSkinParts()
  local partTabType = self:GetCurPartType()
  local skinPart = tryOnSkinParts[partTabType]
  skinPart = skinPart or self:GetCurPartDef()
  local blockIndex = self:GetCurColorBlockIndex()
  if skinPart.skin then
    if not skinPart.skin.Data then
      skinPart.skin.Data = {}
    end
    if not skinPart.skin.Data.DyeInfo then
      skinPart.skin.Data.DyeInfo = {}
    end
    if not skinPart.skin.Data.DyeInfo[blockIndex] then
      skinPart.skin.Data.DyeInfo[blockIndex] = {}
    end
    skinPart.skin.Data.DyeInfo[blockIndex][1] = 0
    local partColor = loadstring("return " .. skinPart.RGBA)()
    if partColor and 0 < #partColor and partColor[self:GetCurColorBlockIndex()] then
      skinPart.skin.Data.DyeInfo[blockIndex][1] = partColor[self:GetCurColorBlockIndex()][1]
    end
    skinPart.skin.Data.DyeInfo[blockIndex][2] = self.data.curColorBlockHSB[1]
    skinPart.skin.Data.DyeInfo[blockIndex][3] = self.data.curColorBlockHSB[2]
    skinPart.skin.Data.DyeInfo[blockIndex][4] = self.data.curColorBlockHSB[3]
  else
    skinPart.skin = {}
    skinPart.skin.AuthorUin = GetInst("ShopDataManager").define.authorUin
    skinPart.skin.Part = skinPart.Part
    skinPart.skin.ModelID = skinPart.ModelID
    skinPart.skin.Data = {}
    skinPart.skin.Data.DyeInfo = {}
    skinPart.skin.Data.DyeInfo[blockIndex] = {}
    skinPart.skin.Data.DyeInfo[blockIndex][1] = 0
    local partColor = loadstring("return " .. skinPart.RGBA)()
    if partColor and 0 < #partColor and partColor[self:GetCurColorBlockIndex()] then
      skinPart.skin.Data.DyeInfo[blockIndex][1] = partColor[self:GetCurColorBlockIndex()][1]
    end
    skinPart.skin.Data.DyeInfo[blockIndex][2] = self.data.curColorBlockHSB[1]
    skinPart.skin.Data.DyeInfo[blockIndex][3] = self.data.curColorBlockHSB[2]
    skinPart.skin.Data.DyeInfo[blockIndex][4] = self.data.curColorBlockHSB[3]
  end
  tryOnSkinParts[skinPart.Part] = skinPart
end

function ShopCustomSkinLibv2Model:getPartTypeNum()
  return self.define.skinPartTypeNum
end

function ShopCustomSkinLibv2Model:GetRemainTime(remainTime)
  local playTimeStr
  local hour = string.format("%d", math.floor(remainTime / 3600))
  local min = string.format("%02d", math.floor(remainTime % 3600 / 60))
  local sec = string.format("%02d", math.floor(remainTime % 60))
  playTimeStr = tostring(hour) .. ":" .. tostring(min) .. ":" .. tostring(sec)
  return playTimeStr
end

function ShopCustomSkinLibv2Model:IsADPlayTimesUseUp()
  local cfg = self.ShopDataManager:GetADPlayTimesConfig()
  local playedTimes = self.ShopDataManager:GetTodayTotalADPlayTimes()
  if not playedTimes then
    return true
  end
  if not (cfg and cfg.adslimit) or self.ShopDataManager:GetTodayTotalADPlayTimes() >= cfg.adslimit then
    return true
  end
  return false
end

function ShopCustomSkinLibv2Model:IsPCMode()
  return GetClientInfo():isPC()
end

function ShopCustomSkinLibv2Model:enablePCTest()
  return false
end
