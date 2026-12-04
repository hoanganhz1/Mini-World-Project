local NewPlayerCenterWardrobeModel = Class("NewPlayerCenterWardrobeModel", ClassList.UIBaseModel)

function NewPlayerCenterWardrobeModel:Create(param)
  return ClassList.NewPlayerCenterWardrobeModel.new(param)
end

function NewPlayerCenterWardrobeModel:Init()
  self.data.skinPartDefs = {}
  self.data.skinPartTypeDefs = {}
  self.data.skinListData = {}
  self.data.curPartType = self.define.dress.partTypes[1].partType
  self.data.curPartIndex = 0
  self.data.tryOnSkinParts = {}
  self.data.exhibition = {}
end

function NewPlayerCenterWardrobeModel:SetCurPartIndex(curPartIndex)
  self.data.curPartIndex = curPartIndex
end

function NewPlayerCenterWardrobeModel:GetCurPartIndex()
  return self.data.curPartIndex
end

function NewPlayerCenterWardrobeModel:OrganizeSkinListData()
  self.data.skinListData = {}
  local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
  for i = 1, #skinDefs do
    local skinDef = skinDefs[i]
    local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
    if skinTime ~= 0 then
      table.insert(self.data.skinListData, skinDef)
    end
  end
end

function NewPlayerCenterWardrobeModel:OrganizeSkinPartData()
  self:OrganizeSkinListData()
  self.data.skinPartDefs = {}
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  for i = 1, #srcSkinPartDefs do
    if not GetInst("ShopDataManager"):IsBasePart(srcSkinPartDefs[i].ModelID) then
      table.insert(self.data.skinPartDefs, srcSkinPartDefs[i])
    end
  end
  self:SetSkinPartTypeDefs()
end

function NewPlayerCenterWardrobeModel:SetSkinPartTypeDefs()
  self.data.skinPartTypeDefs = {}
  for i = 1, #self.data.skinPartDefs do
    local aDef = self.data.skinPartDefs[i]
    if not self.data.skinPartTypeDefs[aDef.Part] then
      self.data.skinPartTypeDefs[aDef.Part] = {}
    end
    if aDef.ownedTime == -1 then
      table.insert(self.data.skinPartTypeDefs[aDef.Part], aDef)
    end
  end
  self.data.skinPartTypeDefs[10] = self.data.skinListData
  self.data.skinPartTypeDefs[11] = {}
end

function NewPlayerCenterWardrobeModel:GetAllSkinPartDefs()
  return self.data.skinPartTypeDefs
end

function NewPlayerCenterWardrobeModel:GetSkinPartTypeDefs(partType)
  return self.data.skinPartTypeDefs[partType]
end

function NewPlayerCenterWardrobeModel:GetCurPartType()
  return self.data.curPartType
end

function NewPlayerCenterWardrobeModel:SetCurPartType(partType)
  self.data.curPartType = partType
end

function NewPlayerCenterWardrobeModel:SetTryOnSkinPart(partType, partDef)
  if self.data.tryOnSkinParts[partType] then
    self.data.tryOnSkinParts[partType] = nil
  end
  self.data.tryOnSkinParts[partType] = partDef
end

function NewPlayerCenterWardrobeModel:GetTryOnSkinParts()
  return self.data.tryOnSkinParts
end

function NewPlayerCenterWardrobeModel:ClearTryOnSkinParts()
  self.data.tryOnSkinParts = {}
end

function NewPlayerCenterWardrobeModel:InitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end

function NewPlayerCenterWardrobeModel:GetExhibition()
  return self.data.exhibition
end

function NewPlayerCenterWardrobeModel:SetExhibition(data)
  if data then
    self.data.exhibition = data
  else
    self.data.exhibition = {}
  end
end

function NewPlayerCenterWardrobeModel:GetExhibitionCount()
  return #self.data.exhibition or 0
end
