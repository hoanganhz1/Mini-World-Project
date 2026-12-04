local CreateRoleWithSkinModel = Class("CreateRoleWithSkinModel")

function CreateRoleWithSkinModel:Create(param)
  return ClassList.CreateRoleWithSkinModel.new(param)
end

function CreateRoleWithSkinModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function CreateRoleWithSkinModel:getIncomingParam()
  return self.data.incomingParam
end

function CreateRoleWithSkinModel:init(param, baseDefine)
  self.data = {}
  self:setIncomingParam(param)
  DebugCreateRolePrint("CreateRoleWithSkinModel:init")
  self.define = baseDefine
  self.data.tabOpenList = {}
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.curTabType = self.define.tabType.customSkinLib
  self.data.curPartType = self.define.dress.partTypes[1].partType
  self.data.tryOnSkinParts = {}
  self.data.curPartIndex = 0
  self.data.curPartSortType = self.define.sortType.default
  self.data.skinSeatInfo = {}
  self.data.curSkinCellIndex = 0
  self.data.curSkinItemIndex = 0
  self.data.AvatarVIP = nil
  self.data.NotAvailableAvatar = nil
  self.data.AvatarVIPRenew = true
  self.data.RecommendedList = {}
  self.data.RecommendedIndex = 0
  self.data.skinListData = {}
  self:InitBirthDate()
  threadpool:work(function()
    GetInst("ShopConfig"):InitCfg()
    GetInst("ShopDataManager"):InitData()
    self.shopDataLoadFinish = true
  end)
  self.curPart = {}
  self.historyPart = {}
  DebugCreateRolePrint("CreateRoleWithSkinModel:init finish")
end

function CreateRoleWithSkinModel:InitBirthDate()
  self.birthMonth = 1
  self.birthYear = 1990
end

function CreateRoleWithSkinModel:SetBirthMonth(num)
  self.birthMonth = num
end

function CreateRoleWithSkinModel:SetBirthYear(num)
  self.birthYear = num
end

function CreateRoleWithSkinModel:GetYearCellData(idx)
  local base_year = os.date("%Y")
  return base_year - idx
end

function CreateRoleWithSkinModel:SetCurNickName(name)
  self.nickName = name
end

function CreateRoleWithSkinModel:GetSkinListData()
  return self.data.skinListData
end

function CreateRoleWithSkinModel:SetRecommendedList(list)
  self.data.RecommendedList = list
  self.data.RecommendedIndex = 0
end

function CreateRoleWithSkinModel:GetPartList()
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
    partList = itemSkin
    self:SetRecommendedIndex(index)
  else
    local randomSkins = GetInst("ShopConfig"):GetRandomSkins()
    local randomIndex = math.random(1, #randomSkins)
    local itemSkin = randomSkins[randomIndex]
    partList = itemSkin.id
  end
  return partList, cur_index
end

function CreateRoleWithSkinModel:GetPartListStr(partList)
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

function CreateRoleWithSkinModel:GetRecommendedList()
  return self.data.RecommendedList
end

function CreateRoleWithSkinModel:GetRecommendedIndex()
  return self.data.RecommendedIndex
end

function CreateRoleWithSkinModel:SetRecommendedIndex(index)
  self.data.RecommendedIndex = index
end

function CreateRoleWithSkinModel:SetCurSkinIndex(cellIndex, itemIndex)
  self.data.curSkinCellIndex = cellIndex
  self.data.curSkinItemIndex = itemIndex
end

function CreateRoleWithSkinModel:GetCurSkinIndex()
  return self.data.curSkinCellIndex, self.data.curSkinItemIndex
end

function CreateRoleWithSkinModel:OrganizeSkinSeatInfo()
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

function CreateRoleWithSkinModel:GetSkinSeatInfo()
  return self.data.skinSeatInfo
end

function CreateRoleWithSkinModel:SetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end

function CreateRoleWithSkinModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function CreateRoleWithSkinModel:GetIndexByPartType(partType)
  for index, value in ipairs(self.define.dress.partTypes) do
    if value.partType == partType then
      return index
    end
  end
  return 0
end

function CreateRoleWithSkinModel:GetCreateRoleAvatarCfg()
  local num = CreateRoleAvatarCsv:getNum()
  local list = {}
  for i = 1, num do
    local c_CreateRoleAvatarDef = CreateRoleAvatarCsv:get(i)
    if c_CreateRoleAvatarDef then
      local cellData = {}
      cellData.ID = c_CreateRoleAvatarDef.ID
      cellData.uin = c_CreateRoleAvatarDef.uin
      cellData.type = c_CreateRoleAvatarDef.type
      local idList = string.split(c_CreateRoleAvatarDef.avatarID, ",")
      cellData.version_min = c_CreateRoleAvatarDef.version_min
      cellData.zoom_percentage = c_CreateRoleAvatarDef.zoom_percentage
      cellData.avatarIDs = {}
      for index, value in ipairs(idList) do
        cellData.avatarIDs[index] = tonumber(value)
      end
      table.insert(list, cellData)
    end
  end
  DebugCreateRolePrint("p ok")
  return list
end

function CreateRoleWithSkinModel:ShopDataLoadSuccessFinish()
  return self.bNetWorkDataLoadSuccess
end

function CreateRoleWithSkinModel:InitFullAvatarCfg()
  local bDataInitFinish = true
  local baseAvatarPartList = self:GetCreateRoleAvatarCfg()
  local partList = {}
  local recommendedList = {}
  self.data.skinListData = {}
  for index, value in ipairs(baseAvatarPartList) do
    if value.type == 3 then
      local aPartId = value.avatarIDs[1]
      local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
      if 0 < #skinDefs then
        for i = 1, #skinDefs do
          if skinDefs[i].ID == aPartId then
            table.insert(self.data.skinListData, skinDefs[i])
          end
        end
      else
        bDataInitFinish = false
      end
    elseif value.type == 2 then
      if value.avatarIDs and next(value.avatarIDs) then
        local partDatas = {}
        for k, aPartId in ipairs(value.avatarIDs) do
          table.insert(partDatas, aPartId)
        end
        table.insert(recommendedList, partDatas)
      end
    elseif value.type == 1 then
      local aPartId = value.avatarIDs[1]
      local fullData = GetInst("ShopDataManager"):GetSkinPartDefById(aPartId)
      if fullData then
        fullData.zoom_percentage = value.zoom_percentage or 100
        table.insert(partList, fullData)
      end
    end
  end
  self.data.skinPartDefs = partList
  self:SetRecommendedList(recommendedList)
  self.bNetWorkDataLoadSuccess = bDataInitFinish
end

function CreateRoleWithSkinModel:OrganizeSkinPartDefs()
  self.data.skinPartDefs = {}
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  if not srcSkinPartDefs or #srcSkinPartDefs <= 0 then
    self.bNetWorkDataLoadSuccess = false
    return
  end
  self:InitFullAvatarCfg()
  self:SetSkinPartTypeDefs()
end

function CreateRoleWithSkinModel:GetCurPartSortType()
  return self.data.curPartSortType
end

function CreateRoleWithSkinModel:SetCurPartSortType(curPartSortType)
  self.data.curPartSortType = curPartSortType
end

function CreateRoleWithSkinModel:SetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
  end
end

function CreateRoleWithSkinModel:GetPartHistory()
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

function CreateRoleWithSkinModel:SortPartByTopID(partType, id)
  local targetData = self.data.skinPartTypeDefs[partType]
  local topData
  if targetData then
    for index, value in ipairs(targetData) do
      if value.ModelID == id then
        topData = value
        table.remove(targetData, index)
        table.insert(targetData, 1, topData)
        break
      end
    end
  end
end

function CreateRoleWithSkinModel:SetSearchKey(key)
  self.data.searchKey = key
end

function CreateRoleWithSkinModel:GetSkinPartDefs()
  return self.data.skinPartDefs
end

function CreateRoleWithSkinModel:GetSkinPartTypeDefs(partType)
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

function CreateRoleWithSkinModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function CreateRoleWithSkinModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function CreateRoleWithSkinModel:GetTabOpenList()
  return self.data.tabOpenList
end

function CreateRoleWithSkinModel:ClearTabOpenList()
  self.data.tabOpenList = {}
end

function CreateRoleWithSkinModel:GetCurTabType()
  return self.data.curTabType
end

function CreateRoleWithSkinModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function CreateRoleWithSkinModel:GetCurPartType()
  return self.data.curPartType
end

function CreateRoleWithSkinModel:SetCurPartType(partType)
  self.data.curPartType = partType
end

function CreateRoleWithSkinModel:GetShieldPartIndex(shieldPartType)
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

function CreateRoleWithSkinModel:InitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end

function CreateRoleWithSkinModel:FillTryOnSkinParts()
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

function CreateRoleWithSkinModel:SetTryOnSkinPart(isTryOn, partType, partId)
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

function CreateRoleWithSkinModel:GetTryOnSkinPart(partType)
  return self.data.tryOnSkinParts[partType]
end

function CreateRoleWithSkinModel:GetTryOnSkinParts()
  return self.data.tryOnSkinParts
end

function CreateRoleWithSkinModel:GetCurPartsRecord()
  return self.curPart
end

function CreateRoleWithSkinModel:GetCurPartRecord(partType)
  return self.curPart[partType]
end

function CreateRoleWithSkinModel:RemovePart(part)
  self.curPart[part] = nil
end

function CreateRoleWithSkinModel:RecordCurPart(part, Uin, ModelID)
  if not self.curPart[part] then
    self.curPart[part] = {}
  end
  self.curPart[part] = {
    Uin = Uin,
    Part = part,
    ModelID = ModelID
  }
end

function CreateRoleWithSkinModel:ClearPartRecord()
  self.curPart = {}
end

function CreateRoleWithSkinModel:GetCurPartsHistory()
  return self.historyPart
end

function CreateRoleWithSkinModel:HistoryCurPart(part, Uin, ModelID)
  if not self.historyPart[part] then
    self.historyPart[part] = {}
  end
  self.historyPart[part] = {
    Uin = Uin,
    Part = part,
    ModelID = ModelID
  }
end

function CreateRoleWithSkinModel:ClearPartHistory()
  self.historyPart = {}
end
