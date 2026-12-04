local HomelandClosetModel = Class("HomelandClosetModel", ClassList.UIBaseModel)

function HomelandClosetModel:Create(param)
  return ClassList.HomelandClosetModel.new(param)
end

function HomelandClosetModel:Init()
  self.data.curTabType = 1
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.seatInfo = {}
  self.data.defaultSeatInfo = {}
  self.data.tabOpenList = {}
  self:InitActorRotateParam()
  self.data.partsChangeType = {
    parts = false,
    color = false,
    style = false
  }
  self.others = false
end

function HomelandClosetModel:Reset()
end

function HomelandClosetModel:InitActorRotateParam()
  self.data.actorRotateParam = {
    isDrag = false,
    isRotate = false,
    x = 0,
    y = 0,
    posX = 0,
    posY = 0,
    isVertical = false,
    firstClick = true,
    initModelViewAngle = nil
  }
end

function HomelandClosetModel:InitSeatInfo()
  local skinPartIDs
  if self:GetIncomingParam() then
    skinPartIDs = self:GetIncomingParam().skinPartIDs
  end
  if skinPartIDs then
    self.others = true
  end
  local seatInfo
  local seat = GetInst("ShopDataManager"):GetSkinSeatInfo(1)
  if seat then
    seatInfo = deep_copy_table(seat.def)
  end
  if skinPartIDs or not seatInfo then
    self:SetDefaultSeatInfo(1)
    seatInfo = deep_copy_table(self.data.defaultSeatInfo)
  end
  self.data.seatInfo = seatInfo
end

function HomelandClosetModel:SetDefaultSeatInfo(seatId, texture, noSkin)
  self.data.defaultSeatInfo = {}
  self.data.defaultSeatInfo.scale = self.define.defaultSeatInfo.scale
  self.data.defaultSeatInfo.skin = not noSkin and self.define.defaultSeatInfo.skin or {}
  self.data.defaultSeatInfo.texture = self.define.defaultSeatInfo.texture
  if self:PathIsEffective(texture) then
    self.data.defaultSeatInfo.texture = {}
    self.data.defaultSeatInfo.texture.Path = self:PathIsEffective(texture)
  end
  self.data.defaultSeatInfo.seatid = seatId or self.define.defaultSeatInfo.seatid
  self.data.defaultSeatInfo.status = self.define.defaultSeatInfo.status
  self.data.defaultSeatInfo.name = self.define.defaultSeatInfo.name
  self.data.defaultSeatInfo.ts = self.define.defaultSeatInfo.ts
end

function HomelandClosetModel:OrganizeSkinPartDefs()
  self.data.skinPartDefs = {}
  local skinPartIDs
  if self:GetIncomingParam() then
    skinPartIDs = self:GetIncomingParam().skinPartIDs
  end
  local shopInst = GetInst("ShopDataManager")
  if skinPartIDs then
    for partId, parts in pairs(skinPartIDs) do
      for index, modelID in ipairs(parts) do
        local skinPartDef = shopInst:GetSkinPartDefById(modelID)
        if skinPartDef then
          table.insert(self.data.skinPartDefs, skinPartDef)
        end
      end
    end
    self:SetSkinPartTypeDefs(self.data.curPartSortType)
    return
  end
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  for i = 1, #srcSkinPartDefs do
    if not GetInst("ShopDataManager"):IsBasePart(srcSkinPartDefs[i].ModelID) then
      if self.data.curEditType == self.define.editType.plugin then
        if srcSkinPartDefs[i].ownedTime == -1 then
          table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
        end
      elseif srcSkinPartDefs[i].ownedTime == -1 then
        table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
      else
        local isInsert = true
        local limitState = GetInst("ShopDataManager"):GetSkinPartLimitSaveState(srcSkinPartDefs[i].ModelID)
        if limitState == GetInst("ShopDataManager").define.skinPartLimitSaleTag and srcSkinPartDefs[i].ownedTime ~= -1 then
          isInsert = false
        elseif limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag and srcSkinPartDefs[i].ownedTime == 0 then
          isInsert = false
        end
        if isInsert then
          table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
        end
      end
    end
  end
  self:SortSkinPartDefs(self.data.curPartSortType)
end

function HomelandClosetModel:SortSkinPartDefs()
  local function calDefaultSortWeight(skinDef1, skinDef2)
    local weight1 = 0
    
    local weight2 = 0
    if skinDef1.ownedTime ~= 0 then
      weight1 = weight1 + self.define.custom.part.sortBase1
    end
    if skinDef2.ownedTime ~= 0 then
      weight2 = weight2 + self.define.custom.part.sortBase1
    end
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.custom.part.sortBase2
    end
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.custom.part.sortBase2
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.custom.part.sortBase3
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.custom.part.sortBase3
    end
    weight1 = weight1 + skinDef1.ModelID
    weight2 = weight2 + skinDef2.ModelID
    return weight1, weight2
  end
  
  local function defaultSortFuc(skinDef1, skinDef2)
    local weight1, weight2 = calDefaultSortWeight(skinDef1, skinDef2)
    return weight2 < weight1
  end
  
  table.sort(self.data.skinPartDefs, defaultSortFuc)
  self:SetSkinPartTypeDefs()
end

function HomelandClosetModel:SetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
  end
end

function HomelandClosetModel:GetSkinPartTypeDefs(partType)
  return self.data.skinPartTypeDefs[partType]
end

function HomelandClosetModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function HomelandClosetModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function HomelandClosetModel:GetTabOpenList()
  return self.data.tabOpenList
end

function HomelandClosetModel:GetCurTabType()
  return self.data.curTabType
end

function HomelandClosetModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function HomelandClosetModel:PathIsEffective(texturepath)
  if not texturepath then
    return nil
  end
  local path
  if texturepath and not string.find(texturepath, "entity/player/player12") then
    if string.find(texturepath, "/") then
      path = texturepath
    elseif string.sub(texturepath, string.len(texturepath) - 4, string.len(texturepath)) == ".png_" then
      path = "data/arcamera/" .. texturepath
    else
      path = "data/arcamera/" .. texturepath .. ".png_"
    end
    if not gFunc_isStdioFileExist(path) then
      path = nil
    end
  elseif string.find(texturepath, "entity/player/player12") then
    path = texturepath
  end
  return path
end

function HomelandClosetModel:SetCurEditType(editType)
  self.data.curEditType = editType
end

function HomelandClosetModel:GetCurEditType()
  return self.data.curEditType
end

function HomelandClosetModel:SetCurPartTabType(partTabType)
  self.data.curPartTabType = partTabType
end

function HomelandClosetModel:GetTryOnSkinParts()
  return self.data.seatInfo.skin
end

function HomelandClosetModel:GetCurPartTabType()
  return self.data.curPartTabType
end

function HomelandClosetModel:GetSeatInfo()
  return self.data.seatInfo
end

function HomelandClosetModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function HomelandClosetModel:SetCurPartIndex(partIndex)
  self.data.curPartIndex = partIndex
end

function HomelandClosetModel:GetShieldPartIndex(shieldPartType)
  if self.data.seatInfo.skin[shieldPartType] then
    local shieldPartId = self.data.seatInfo.skin[shieldPartType].cfg.ModelID
    if shieldPartId then
      local skinPartTypeDefs = self:GetSkinPartTypeDefs(self:GetCurPartTabType())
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

function HomelandClosetModel:SetTryOnSkinPart(isTryOn, partType, partId)
  local shieldPartIndexs = {}
  if isTryOn then
    local aShildPartIndex = self:GetShieldPartIndex(partType)
    if aShildPartIndex then
      table.insert(shieldPartIndexs, aShildPartIndex)
    end
    self.data.seatInfo.skin[partType] = nil
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    if partDef then
      for k, v in pairs(self.data.seatInfo.skin) do
        local shieldTypes = loadstring("return " .. v.cfg.ShieldID)()
        if shieldTypes and 0 < #shieldTypes then
          for c = 1, #shieldTypes do
            local aShieldType = shieldTypes[c]
            if aShieldType == partDef.Part then
              self.data.seatInfo.skin[k] = nil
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
          self.data.seatInfo.skin[aShieldPartType] = nil
        end
      end
      self.data.seatInfo.skin[partType] = {
        cfg = partDef,
        skin = deep_copy_table(partDef.serverData)
      }
    end
  elseif partType and partId then
    self.data.seatInfo.skin[partType] = nil
  else
    self.data.seatInfo.skin = {}
  end
  return shieldPartIndexs
end

function HomelandClosetModel:SetPartsChangeType(type, val)
  self.data.partsChangeType[type] = val
end

function HomelandClosetModel:SetCurColorBlockIndex(blockIndex)
  self.data.curColorBlockIndex = blockIndex
end

function HomelandClosetModel:GetColorBlockHSB()
  return self.data.curColorBlockHSB
end

function HomelandClosetModel:SetColorBlockHSB(h, s, b)
  self.data.curColorBlockHSB = {}
  self.data.curColorBlockHSB[1] = h
  self.data.curColorBlockHSB[2] = s
  self.data.curColorBlockHSB[3] = b
end

function HomelandClosetModel:SetColorBlockHSBByType(colorType, value)
  self.data.curColorBlockHSB[colorType] = value
  self:SetPartColor()
end

function HomelandClosetModel:SetPartColor()
  local tryOnSkinParts = self:GetTryOnSkinParts()
  local partTabType = self:GetCurPartTabType()
  local skinPart = tryOnSkinParts[partTabType]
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
    local partColor = loadstring("return " .. skinPart.cfg.RGBA)()
    if partColor and 0 < #partColor and partColor[self:GetCurColorBlockIndex()] then
      skinPart.skin.Data.DyeInfo[blockIndex][1] = partColor[self:GetCurColorBlockIndex()][1]
    end
    skinPart.skin.Data.DyeInfo[blockIndex][2] = self.data.curColorBlockHSB[1]
    skinPart.skin.Data.DyeInfo[blockIndex][3] = self.data.curColorBlockHSB[2]
    skinPart.skin.Data.DyeInfo[blockIndex][4] = self.data.curColorBlockHSB[3]
  else
    skinPart.skin = {}
    skinPart.skin.AuthorUin = GetInst("ShopDataManager").define.authorUin
    skinPart.skin.Part = skinPart.cfg.Part
    skinPart.skin.ModelID = skinPart.cfg.ModelID
    skinPart.skin.Data = {}
    skinPart.skin.Data.DyeInfo = {}
    skinPart.skin.Data.DyeInfo[blockIndex] = {}
    skinPart.skin.Data.DyeInfo[blockIndex][1] = 0
    local partColor = loadstring("return " .. skinPart.cfg.RGBA)()
    if partColor and 0 < #partColor and partColor[self:GetCurColorBlockIndex()] then
      skinPart.skin.Data.DyeInfo[blockIndex][1] = partColor[self:GetCurColorBlockIndex()][1]
    end
    skinPart.skin.Data.DyeInfo[blockIndex][2] = self.data.curColorBlockHSB[1]
    skinPart.skin.Data.DyeInfo[blockIndex][3] = self.data.curColorBlockHSB[2]
    skinPart.skin.Data.DyeInfo[blockIndex][4] = self.data.curColorBlockHSB[3]
  end
end

function HomelandClosetModel:GetIsDragColorBar()
  return self.data.isDragColorBar
end

function HomelandClosetModel:SetIsDragColorBar(isDragColorBar)
  self.data.isDragColorBar = isDragColorBar
end

function HomelandClosetModel:GetCurColorBlockIndex()
  return self.data.curColorBlockIndex
end

function HomelandClosetModel:SetActorRotateParamByKey(key, value)
  self.data.actorRotateParam[key] = value
end

function HomelandClosetModel:GetActorRotateParamByKey(key)
  return self.data.actorRotateParam[key]
end

function HomelandClosetModel:GetActorRotateParam()
  return self.data.actorRotateParam
end

function HomelandClosetModel:InitOwnedSkinListData()
  self.data.skinListData = {}
  local skinIDs
  if self:GetIncomingParam() then
    skinIDs = self:GetIncomingParam().skinIDs
  end
  local shopInst = GetInst("ShopDataManager")
  if skinIDs then
    for index, value in ipairs(skinIDs) do
      local skinDef = shopInst:GetSkinDefById(value)
      table.insert(self.data.skinListData, skinDef)
    end
  else
    local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
    for i = 1, #skinDefs do
      local skinDef = skinDefs[i]
      local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
      if skinTime ~= 0 then
        table.insert(self.data.skinListData, skinDef)
      end
    end
  end
end

function HomelandClosetModel:GetOwnedSkinListCount()
  if not self.data.skinListData then
    self:InitOwnedSkinListData()
  end
  return #self.data.skinListData
end

function HomelandClosetModel:GetSkin(index)
  if not self.data.skinListData then
    self:InitOwnedSkinListData()
  end
  return self.data.skinListData[index]
end

function HomelandClosetModel:GetCurSelectSkin()
  if not self.data.skinIndex then
    self.data.skinIndex = 1
    return self:GetSkin(1)
  end
  return self:GetSkin(self.data.skinIndex)
end

function HomelandClosetModel:SetCurSelectSkin(index)
  self.data.skinIndex = index
end

function HomelandClosetModel:GetCurSelectSkinIndex()
  return self.data.skinIndex
end

function HomelandClosetModel:GetCommendAutoPlayUploadInfo()
  return self.data.otherInfo or {}
end

function HomelandClosetModel:SetCommendAutoPlayUploadInfo(param)
  self.data.otherInfo = param or {}
end

function HomelandClosetModel:GetUnOwnedSkinParts()
  local avatarVIP = GetInst("ShopDataManager"):GetAvatarVIP()
  local skinParts = self:GetTryOnSkinParts()
  local tryOnSkinParts = {}
  for k, v in pairs(skinParts) do
    local def = v.cfg
    table.insert(tryOnSkinParts, def)
  end
  self.data.skinParts = {}
  self.data.skinParts[1] = {}
  self.data.skinParts[2] = {}
  self.data.skinParts[3] = {}
  for k, v in pairs(tryOnSkinParts) do
    if not GetInst("ShopDataManager"):IsBasePart(v.ModelID) then
      if v.ownedTime == 0 then
        if avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
          table.insert(self.data.skinParts[1], v)
        else
          table.insert(self.data.skinParts[2], v)
        end
      elseif GetInst("ShopDataManager"):GetSkinPartIsPassLimitTime(v.ModelID) == 0 then
        table.insert(self.data.skinParts[3], v)
      elseif avatarVIP and GetInst("ShopConfig"):IsAvatarVIPUse(v.Tag, v.ModelID, v.CostType) then
        table.insert(self.data.skinParts[1], v)
      else
        table.insert(self.data.skinParts[2], v)
      end
    end
  end
  local unOwnedSkinParts = {}
  if self.data.skinParts[1] and #self.data.skinParts[1] > 0 then
    for _, v in ipairs(self.data.skinParts[1]) do
      table.insert(unOwnedSkinParts, v)
    end
  end
  if self.data.skinParts[2] and #self.data.skinParts[2] > 0 then
    for _, v in ipairs(self.data.skinParts[2]) do
      table.insert(unOwnedSkinParts, v)
    end
  end
  local unOwnedSkinPartIds = {}
  for i = 1, #unOwnedSkinParts do
    table.insert(unOwnedSkinPartIds, unOwnedSkinParts[i].ModelID)
  end
  return unOwnedSkinPartIds
end
