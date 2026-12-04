local CustomAvatarModel = Class("CustomAvatarModel", ClassList.UIBaseModel)

function CustomAvatarModel:Create(param)
  return ClassList.CustomAvatarModel.new(param)
end

function CustomAvatarModel:Init(param)
  self:InitData()
end

function CustomAvatarModel:Start()
end

function CustomAvatarModel:InitData()
  self.define = {}
  self.define.PART_TYPE = {
    HEAD = 1,
    CLOTH = 4,
    PANTS = 6,
    SHOES = 7,
    SUIT = 11,
    SkinColor = 10
  }
  self.define.tabType = {
    none = 0,
    customSkinLib = 1,
    ownedCustomSkinLib = 2
  }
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
    actorScale = 1,
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1,
    actorId = 4001,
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
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkinPart = 2,
    customSkin = 3,
    changeSkin = 4
  }
  self.define.dress = {
    partTypes = {
      {
        index = 1,
        partType = self.define.PART_TYPE.SkinColor,
        nameID = 9277,
        icon = ".png",
        oID = "AllTab",
        reportID = 6
      },
      {
        index = 2,
        partType = self.define.PART_TYPE.HEAD,
        nameID = 9235,
        icon = "icon_custom_head.png",
        oID = "HeadDressTab",
        reportID = 1
      },
      {
        index = 3,
        partType = self.define.PART_TYPE.CLOTH,
        nameID = 9238,
        icon = "icon_custom_cloth.png",
        oID = "JacketTab",
        reportID = 2
      },
      {
        index = 4,
        partType = self.define.PART_TYPE.PANTS,
        nameID = 9239,
        icon = "icon_custom_pants.png",
        oID = "TrousersTab",
        reportID = 3
      },
      {
        index = 5,
        partType = self.define.PART_TYPE.SHOES,
        nameID = 9240,
        icon = "icon_custom_shoes.png",
        oID = "ShoesTab",
        reportID = 4
      },
      {
        index = 6,
        partType = self.define.PART_TYPE.SUIT,
        nameID = 9240,
        icon = ".png",
        oID = "ShoesTab",
        reportID = 5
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
  self.define.wishListEmptyTips = 9280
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
  self.define.part = {
    iconPath = "ui/roleicons/avatar_icon1000_%s.png",
    defaultIconPath = "ui/roleicons/sdjm_bd07_no.png",
    sortBase1 = 1000000,
    sortBase2 = 10000,
    sortBase3 = 100,
    sortBase4 = 1
  }
  self.define.sortType = {
    default = 1,
    time = 2,
    priceDrop = 3,
    priceRise = 4,
    maleFirst = 5,
    famaleFirst = 6
  }
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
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
  self.define.searchPartType = 12
  self.DRESS_UP_MODE = {
    AVATAR = 1,
    SKIN = 2,
    EMPTY_AVATAR = 3
  }
  self.loginProtectDeley = 10
  self:ClearPartHistory()
  self:ClearPartRecord()
end

function CustomAvatarModel:GetShieldPartIndex(shieldPartType)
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

function CustomAvatarModel:InitTryOnSkinParts()
  self.data.tryOnSkinParts = {}
  local defaultSkinParts = self.define.actorView.actorDefaultSkin
  for i = 1, #defaultSkinParts do
    local partType = defaultSkinParts[i].partType
    local partId = defaultSkinParts[i].partId
    local partDef = GetInst("ShopDataManager"):GetSkinPartDefById(partId)
    self.data.tryOnSkinParts[partType] = partDef
  end
end

function CustomAvatarModel:FillTryOnSkinParts()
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

function CustomAvatarModel:SetTryOnSkinPart(isTryOn, partType, partId)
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

function CustomAvatarModel:GetTryOnSkinPart(partType)
  return self.data.tryOnSkinParts[partType]
end

function CustomAvatarModel:GetTryOnSkinParts()
  return self.data.tryOnSkinParts
end

function CustomAvatarModel:GetCurPartsRecord()
  return self.curPart
end

function CustomAvatarModel:GetCurPartRecord(partType)
  return self.curPart[partType]
end

function CustomAvatarModel:RemovePart(part)
  self.curPart[part] = nil
end

function CustomAvatarModel:RecordCurPart(part, Uin, ModelID)
  if not self.curPart[part] then
    self.curPart[part] = {}
  end
  self.curPart[part] = {
    Uin = Uin,
    Part = part,
    ModelID = ModelID
  }
end

function CustomAvatarModel:ClearPartRecord()
  self.curPart = {}
end

function CustomAvatarModel:GetCurPartsHistory()
  return self.historyPart
end

function CustomAvatarModel:HistoryCurPart(part, Uin, ModelID)
  if not self.historyPart[part] then
    self.historyPart[part] = {}
  end
  self.historyPart[part] = {
    Uin = Uin,
    Part = part,
    ModelID = ModelID
  }
end

function CustomAvatarModel:ClearPartHistory()
  self.historyPart = {}
end

function CustomAvatarModel:SetARTexture(texture)
  self.data.tryOnTexture = texture
end

function CustomAvatarModel:GetARTexture()
  return self.data.tryOnTexture
end
