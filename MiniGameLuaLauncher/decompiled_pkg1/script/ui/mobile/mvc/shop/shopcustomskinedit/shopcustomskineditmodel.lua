local ShopCustomSkinEditModel = Class("ShopCustomSkinEditModel", ClassList.UIBaseModel)

function ShopCustomSkinEditModel:Create(param)
  return ClassList.ShopCustomSkinEditModel.new(param)
end

function ShopCustomSkinEditModel:Init()
  self.data.curEditType = self.define.editType.normal
  self.data.tabOpenList = {}
  self.data.curTabType = self.define.tabType.dress
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.seatInfo = {}
  self.data.defaultSeatInfo = {}
  self.data.curPartTabType = self.define.dress.partTypes[1].index
  self.data.curPartIndex = 0
  self.data.curColorBlockIndex = 0
  self.data.curColorBlockHSB = nil
  self.data.curAnimTabType = 0
  self.data.curStyleTabType = 0
  self.data.isShowUI = true
  self:InitStyleParamList()
  self.data.styleModifying = false
  self:InitActorRotateParam()
  self.data.partsChangeType = {
    parts = false,
    color = false,
    style = false
  }
  self.data.isDragColorBar = false
end

function ShopCustomSkinEditModel:InitActorRotateParam()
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

function ShopCustomSkinEditModel:InitStyleParamList()
  self.data.styleParamList = {}
  local barValue = self.define.style.barValue
  local styleCount = DefMgr:getARStyleDefSize()
  for i = 1, styleCount - 1 do
    local param = DefMgr:getARStyleDef(i)
    local organizedParam = {}
    organizedParam.id = i
    organizedParam.hue = math.floor(param.Hue * barValue.base) / barValue.base * barValue.halfBase + barValue.offset1
    organizedParam.saturability = math.floor(param.Saturability * barValue.base) / barValue.base * barValue.halfBase + barValue.offset1
    organizedParam.lightness = math.floor(param.Lightness * barValue.base) / barValue.base * barValue.halfBase + barValue.offset1
    organizedParam.sharpen = math.floor(param.Sharpen * barValue.base) / barValue.base * barValue.offset2
    organizedParam.solid = math.floor(param.Solid * barValue.base) / barValue.base
    organizedParam.tinting = math.floor((param.Tinting + 1) * barValue.base) / barValue.base
    self.data.styleParamList[i] = organizedParam
  end
end

function ShopCustomSkinEditModel:GetIsDragColorBar()
  return self.data.isDragColorBar
end

function ShopCustomSkinEditModel:SetIsDragColorBar(isDragColorBar)
  self.data.isDragColorBar = isDragColorBar
end

function ShopCustomSkinEditModel:GetCurEditType()
  return self.data.curEditType
end

function ShopCustomSkinEditModel:SetCurEditType(editType)
  self.data.curEditType = editType
end

function ShopCustomSkinEditModel:AddTabToOpenList(tabType)
  self.data.tabOpenList[tabType] = true
end

function ShopCustomSkinEditModel:DeleteTabFromOpenList(tabType)
  self.data.tabOpenList[tabType] = nil
end

function ShopCustomSkinEditModel:GetTabOpenList()
  return self.data.tabOpenList
end

function ShopCustomSkinEditModel:GetCurTabType()
  return self.data.curTabType
end

function ShopCustomSkinEditModel:SetCurTabType(tabType)
  self.data.curTabType = tabType
end

function ShopCustomSkinEditModel:GetIsShowUI()
  return self.data.isShowUI
end

function ShopCustomSkinEditModel:SetIsShowUI(isShow)
  self.data.isShowUI = isShow
end

function ShopCustomSkinEditModel:OrganizeSkinPartDefs()
  self.data.skinPartDefs = {}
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
        elseif (limitState == GetInst("ShopDataManager").define.skinPartActivityGetTag or limitState == GetInst("ShopDataManager").define.skinPartLimitJumpTag) and srcSkinPartDefs[i].ownedTime == 0 then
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

function ShopCustomSkinEditModel:SortSkinPartDefs()
  local function calDefaultSortWeight(skinDef1, skinDef2)
    local weight1 = 0
    
    local weight2 = 0
    if skinDef1.ownedTime ~= 0 then
      weight1 = weight1 + self.define.dress.part.sortBase1
    end
    if skinDef2.ownedTime ~= 0 then
      weight2 = weight2 + self.define.dress.part.sortBase1
    end
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.dress.part.sortBase2
    end
    if GetInst("ShopDataManager"):GetSkinPartIsInLimitSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.dress.part.sortBase2
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef1.ModelID) then
      weight1 = weight1 + self.define.dress.part.sortBase3
    end
    if GetInst("ShopDataManager"):GetSkinPartIsHotSale(skinDef2.ModelID) then
      weight2 = weight2 + self.define.dress.part.sortBase3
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

function ShopCustomSkinEditModel:SetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    if aDef.ownedTime == 0 or aDef.ownedTime == -1 or aDef.ownedTime and 0 < aDef.ownedTime - AccountManager:getSvrTime() then
      table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
    end
  end
end

function ShopCustomSkinEditModel:GetSkinPartTypeDefs(partType)
  return self.data.skinPartTypeDefs[partType]
end

function ShopCustomSkinEditModel:InitSeatInfo()
  local incomingParam = self:GetIncomingParam()
  local editType = incomingParam.editType
  local seatId = incomingParam.seatId
  local texturePath = incomingParam.texturePath
  local seatInfo = {}
  if editType == self.define.editType.normal then
    seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
    if not seatInfo then
      self:SetDefaultSeatInfo(seatId)
      seatInfo = deep_copy_table(self.data.defaultSeatInfo)
    end
  elseif editType == self.define.editType.ar then
    seatInfo = deep_copy_table(GetInst("ShopDataManager"):GetSkinSeatInfo(seatId).def)
    if not seatInfo then
      self:SetDefaultSeatInfo(seatId, nil, true)
      seatInfo = deep_copy_table(self.data.defaultSeatInfo)
    elseif texturePath then
      if not seatInfo.texture then
        seatInfo.texture = {}
      end
      if not seatInfo.texture.Path then
        seatInfo.texture.Path = texturePath
      end
      GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      self:SetDefaultSeatInfo(seatId, texturePath, true)
    end
  elseif editType == self.define.editType.arFactory then
    self:SetDefaultSeatInfo(seatId, incomingParam.texturePath, true)
    seatInfo = deep_copy_table(self.data.defaultSeatInfo)
  elseif editType == self.define.editType.plugin then
    self:SetDefaultSeatInfo(seatId)
    seatInfo = deep_copy_table(self.data.defaultSeatInfo)
  elseif editType == self.define.editType.wear then
    local skinSeatInfos = deep_copy_table(GetInst("ShopDataManager"):GetCurrentWearSeatInfo())
    seatInfo = skinSeatInfos and skinSeatInfos.def
    if not seatInfo then
      self:SetDefaultSeatInfo(nil)
      seatInfo = deep_copy_table(self.data.defaultSeatInfo)
    elseif texturePath then
      if not seatInfo.texture then
        seatInfo.texture = {}
      end
      if not seatInfo.texture.Path then
        seatInfo.texture.Path = texturePath
      end
      GetInst("ShopDataManager"):SaveSkinSeatInfo(seatId, seatInfo)
      self:SetDefaultSeatInfo(seatId, texturePath, true)
    end
  end
  if not seatInfo.texture then
    seatInfo.texture = {}
  end
  self.data.seatInfo = seatInfo
end

function ShopCustomSkinEditModel:SetDefaultSeatInfo(seatId, texture, noSkin)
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

function ShopCustomSkinEditModel:PathIsEffective(texturepath)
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

function ShopCustomSkinEditModel:GetSeatInfo()
  return self.data.seatInfo
end

function ShopCustomSkinEditModel:GetShieldPartIndex(shieldPartType)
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

function ShopCustomSkinEditModel:SetTryOnSkinPart(isTryOn, partType, partId)
  local shieldPartIndexs = {}
  if isTryOn and partType then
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

function ShopCustomSkinEditModel:GetTryOnSkinPart(partType)
  return self.data.seatInfo.skin[partType]
end

function ShopCustomSkinEditModel:GetTryOnSkinParts()
  return self.data.seatInfo.skin
end

function ShopCustomSkinEditModel:GetCurPartTabType()
  return self.data.curPartTabType
end

function ShopCustomSkinEditModel:SetCurPartTabType(partTabType)
  self.data.curPartTabType = partTabType
end

function ShopCustomSkinEditModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function ShopCustomSkinEditModel:SetCurPartIndex(partIndex)
  self.data.curPartIndex = partIndex
end

function ShopCustomSkinEditModel:GetCurColorBlockIndex()
  return self.data.curColorBlockIndex
end

function ShopCustomSkinEditModel:SetCurColorBlockIndex(blockIndex)
  self.data.curColorBlockIndex = blockIndex
end

function ShopCustomSkinEditModel:GetColorBlockHSB()
  return self.data.curColorBlockHSB
end

function ShopCustomSkinEditModel:SetColorBlockHSB(h, s, b)
  self.data.curColorBlockHSB = {}
  self.data.curColorBlockHSB[1] = h
  self.data.curColorBlockHSB[2] = s
  self.data.curColorBlockHSB[3] = b
end

function ShopCustomSkinEditModel:SetColorBlockHSBByType(colorType, value)
  self.data.curColorBlockHSB[colorType] = value
  self:SetPartColor()
end

function ShopCustomSkinEditModel:SetPartColor()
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

function ShopCustomSkinEditModel:GetCurAnimTabType()
  return self.data.curAnimTabType
end

function ShopCustomSkinEditModel:SetCurAnimTabType(animTabType)
  self.data.curAnimTabType = animTabType
end

function ShopCustomSkinEditModel:GetCurStyleTabType()
  return self.data.curStyleTabType
end

function ShopCustomSkinEditModel:SetCurStyleTabType(styleTabType)
  self.data.curStyleTabType = styleTabType
end

function ShopCustomSkinEditModel:GetStyleParam(styleTabType)
  return self.data.styleParamList[styleTabType]
end

function ShopCustomSkinEditModel:SetStyleParam(styleTabType, styleParam)
  self.data.styleParamList[styleTabType] = {}
  for k, v in pairs(styleParam) do
    self.data.styleParamList[styleTabType][k] = v
  end
end

function ShopCustomSkinEditModel:SetStyleParamByKey(styleTabType, key, value)
  self.data.styleParamList[styleTabType][key] = value
end

function ShopCustomSkinEditModel:CopyStyleParamToCustom()
  local curStyleTabType = self:GetCurStyleTabType()
  local srcParam = self:GetStyleParam(curStyleTabType)
  self:SetStyleParam(self.define.style.styleTypes[3].index, srcParam)
end

function ShopCustomSkinEditModel:SetIsStyleModifying(isModifying)
  self.data.styleModifying = isModifying
end

function ShopCustomSkinEditModel:GetIsStyleModifying()
  return self.data.styleModifying
end

function ShopCustomSkinEditModel:SetActorRotateParamByKey(key, value)
  self.data.actorRotateParam[key] = value
end

function ShopCustomSkinEditModel:GetActorRotateParamByKey(key)
  return self.data.actorRotateParam[key]
end

function ShopCustomSkinEditModel:GetActorRotateParam()
  return self.data.actorRotateParam
end

function ShopCustomSkinEditModel:SetPartsChangeType(type, val)
  self.data.partsChangeType[type] = val
end

function ShopCustomSkinEditModel:GetPartsChangeType(type)
  return self.data.partsChangeType[type]
end

function ShopCustomSkinEditModel:ClearPartsChange()
  self.data.partsChangeType = {
    parts = false,
    color = false,
    style = false
  }
end
