local HomeLandConfig = Class("HomeLandConfig")
local instance

function HomeLandConfig:GetInst()
  if instance == nil then
    instance = ClassList.HomeLandConfig.instance()
  end
  return instance
end

g_homeFaceCfg = {Producer = 3}

function HomeLandConfig:Init()
  self.localCfg = nil
  self.serverCfg = nil
  self.homeItemDefCache = {}
  self.homeItemDefCacheUnlimitShowInBag = {}
  self.createProducerItemCache = {}
  self.createSubTabCache = {}
  self.define = {}
  self.define.interfaceIdCfg = {
    CreateBackpack = 1,
    PlayBackpack = 2,
    GoodsProducer = 3,
    Handbook = 4,
    FarmStore = 5,
    HomeShop = 6,
    MysticalShop = 7,
    Stove = 8,
    RanchStore = 9,
    CookStore = 14,
    Fodder = 10,
    Manure = 12,
    SmithStore = 15
  }
  self.define.shopDesCfg = {
    [5001] = 43005,
    [5003] = 43006,
    [5002] = 43014,
    [5005] = 43015,
    [6004] = 43022,
    [7002] = 43031,
    [5004] = 43043,
    [5009] = 43044
  }
  self.define.shopNameCfg = {
    [self.define.interfaceIdCfg.FarmStore] = 41257,
    [self.define.interfaceIdCfg.RanchStore] = 41900,
    [self.define.interfaceIdCfg.CookStore] = 41901,
    [self.define.interfaceIdCfg.SmithStore] = 41903
  }
  self.define.farmTipCfg = {
    CropHarvest = {
      sortid = 2,
      npcid = 3134,
      stringid = 41591,
      tipBkgWidth = 258,
      offsetW = -32,
      iconWidth = 82
    },
    LivingMature = {
      sortid = 2,
      npcid = 3120,
      stringid = 41592,
      tipBkgWidth = 258,
      offsetW = -32,
      iconWidth = 82
    },
    CropAndLiving = {
      sortid = 2,
      npcid = 3133,
      stringid = 41594,
      tipBkgWidth = 287,
      offsetW = -46,
      iconWidth = 127
    },
    IncreaseFarmLand = {
      sortid = 1,
      npcid = 3134,
      stringid = 41593,
      tipBkgWidth = 258,
      offsetW = -32,
      iconWidth = 82
    }
  }
  self.define.functionIdCfg = {
    Mineral = 1,
    Blueprint = 2,
    CutdownFarmTime = 3,
    CutdownAnimalTime = 4,
    FarmGoBad = 5,
    AddPetExp = 6,
    AddPetProperty = 7,
    UnlockRecipe = 8,
    UnlockStyle = 9,
    UnlockWeather = 10,
    UnlockSkyBox = 11,
    UnlockMusic = 12,
    Buy = 13,
    Unlock = 14,
    Jump = 15,
    GetPet = 16,
    CompoundPet = 17,
    GetItem = 18,
    UnLimitUse = 19,
    PetFood = 20,
    ToolProperty = 21,
    ToolRecycle = 22
  }
  self.define.costTypeCfg = {
    FreeCoin = 0,
    MiniCoin = 1,
    ManorCoin = 2,
    MiniBean = 3,
    MiniDian = 4,
    Tool = 5
  }
  self.define.costTypeIdCfg = {
    FreeCoinId = 0,
    MiniCoinId = 10002,
    ManorCoinId = 10013,
    MiniBeanId = 10000,
    MiniDianId = 10009,
    ToolId = -1
  }
  self.define.TraderTypeCfg = {
    Farm = 0,
    Mystery = 1,
    Furniture = 2,
    Blueprint = 3,
    Block = 4
  }
  self.define.SellTagCfg = {
    Limit = 1,
    Discount = 3,
    Hot = 5,
    Activity = 6
  }
  self.define.QualityCfg = {
    Terrible = -1,
    Normal = 0,
    Rare = 1,
    Precious = 2,
    Fabulous = 3
  }
  self.define.HomeDrawTypeCfg = {
    SeriesType = 0,
    PetType = 1,
    DunHuang = 2
  }
  self.data = {}
  self.data.homeDrawDataCaches = {}
  self.data.homeDrawDataCaches[self.define.HomeDrawTypeCfg.SeriesType] = {}
  self.data.homeDrawDataCaches[self.define.HomeDrawTypeCfg.PetType] = {}
  self.data.homeDrawDataCaches[self.define.HomeDrawTypeCfg.DunHuang] = {}
  self.data.homeTraderDefBuyCaches = {}
  self.data.homeTraderDefSellCaches = {}
  self.data.homeLevelDefCaches = nil
  self.data.homehighestLevel = 0
  self.define.PetItemID = {
    8001,
    8002,
    8003,
    8004
  }
  self.define.FarmlandCfg = {
    startx = 7,
    starty = 29,
    startz = 4,
    limit = 8,
    clickinterval = 150,
    networkwait = 5,
    treespace = 2
  }
  self.define.SignCfg = {
    {
      chunkx = -1,
      chunkz = -3,
      x = -10,
      y = 30,
      z = -44,
      typ = 1,
      id = 1405
    },
    {
      chunkx = -1,
      chunkz = -3,
      x = -5,
      y = 30,
      z = -36,
      typ = 1,
      id = 1406
    },
    {
      chunkx = -1,
      chunkz = -2,
      x = -10,
      y = 30,
      z = -31,
      typ = 1,
      id = 1404
    },
    {
      chunkx = 1,
      chunkz = -2,
      x = 31,
      y = 30,
      z = -27,
      typ = 2,
      id = 41570
    }
  }
  self.define.homeChestRangeCfg = {
    {
      x = 2,
      y = 30,
      z = -34
    },
    {
      x = 1,
      y = 30,
      z = -34
    },
    {
      x = 1,
      y = 30,
      z = -33
    },
    {
      x = 1,
      y = 30,
      z = -32
    },
    {
      x = 2,
      y = 30,
      z = -32
    },
    {
      x = 2,
      y = 30,
      z = -33
    },
    {
      x = 2,
      y = 31,
      z = -33
    }
  }
  self.define.localHomelandDefCfg = {
    HomeItemDef = function(id)
      return DefMgr:getHomeItemDef(id)
    end,
    HomeCropsSeedDef = function(id)
      return DefMgr:getHomeCropsSeedDef(id)
    end,
    HomeAnimalDef = function(id)
      return DefMgr:getHomeAnimalDef(id)
    end,
    HomeTraderDef = function(id)
      return DefMgr:getHomeTraderDefById(id)
    end,
    HomeBuildDef = function(id)
      return DefMgr:getHomeBuildDefById(id)
    end,
    HomeDrawDef = function(id)
      return DefMgr:getHomeDrawDefById(id)
    end,
    HomeItemUnlockDef = function(id)
      return DefMgr:getHomeItemUnlockDefById(id)
    end,
    PetExploreDef = function(id)
      return DefMgr:getPetExploreDef(id)
    end,
    HomeProducerDef = function(id)
      return DefMgr:getHomeProducerDef(id)
    end,
    HomeTaskDef = function(id)
      return DefMgr:getHomeTaskDef(id)
    end
  }
  self.define.cdnDownloadHomelandDefCfg = {
    HomeItemDef_xls = function(data)
      RespHomelandServerTable_HomeItemDef(data)
    end,
    HomeCropsDef_xls = function(data)
      RespHomelandServerTable_HomeCropsSeedDef(data)
    end,
    HomeTraderDef_xls = function(data)
      RespHomelandServerTable_HomeTraderDef(data)
    end,
    HomeBuildDef_xls = function(data)
      RespHomelandServerTable_HomeBuildDef(data)
    end,
    HomeAnimalDef_xls = function(data)
      RespHomelandServerTable_HomeAnimalDef(data)
    end,
    HomeDrawDef_xls = function(data)
      RespHomelandServerTable_HomeDrawDef(data)
    end,
    HomeCraftDef_xls = function(data)
      RespHomelandServerTable_HomeProducerDef(data)
    end,
    PetExploreDef_xls = function(data)
      RespHomelandServerTable_PetExploreDef(data)
    end,
    HomeItemUnlockDef_xls = function(data)
      RespHomelandServerTable_HomeItemUnlockDef(data)
    end,
    HomeTaskDef_xls = function(data)
      RespHomelandServerTable_HomeTaskDef(data)
    end
  }
end

function HomeLandConfig:GetCfg()
  if self.serverCfg then
    return self.serverCfg
  else
    return self.localCfg
  end
end

function HomeLandConfig:GetCfgByKey(key)
  local cfg = self:GetCfg()
  return cfg[key]
end

function HomeLandConfig:SetCfgByKey(key, value)
  local cfg = self:GetCfg()
  cfg[key] = value
end

function HomeLandConfig:InitCfg()
  if not self.localCfg then
    self:InitLocalCfg()
  end
  if not self.serverCfg then
    self:InitServerCfg()
  end
end

function HomeLandConfig:ResetCfg()
  self.localCfg = nil
  self.serverCfg = nil
  self:InitCfg()
end

function HomeLandConfig:InitLocalCfg()
  self.localCfg = {}
end

function HomeLandConfig:InitServerCfg()
  self.serverCfg = {}
end

function HomeLandConfig:GetSubTypeItemInfo(faceType, tabIndex, subIndex)
  local ret = self:GetSubTypeLabelInfo(faceType, tabIndex)
  if 0 < #ret and subIndex <= #ret then
    return ret[subIndex].id, ret[subIndex].icon, ret[subIndex].nameid
  end
  return 0
end

function HomeLandConfig:GetTabTypeLabelInfo(id)
  local ret = self:GetHomeItemTab(id)
  local data = {}
  for k, v in pairs(ret) do
    table.insert(data, {
      id = v.firstTab,
      icon = v.firstTabIcon,
      nameid = v.firstTabName
    })
  end
  return data
end

function HomeLandConfig:GetSubTypeLabelInfo(id, tabIndex)
  local ret = self:GetHomeItemTab(id)
  local subInfo = ret[tabIndex]
  if subInfo then
    return subInfo.subTab
  else
  end
  return {}
end

function HomeLandConfig:GetHomeItemTab(id)
  if self.createSubTabCache[id] then
    return self.createSubTabCache[id]
  end
  local ret = {}
  local num = DefMgr:getHomeTabDefNum()
  for i = 1, num do
    local def = DefMgr:getHomeTabDefByIndex(i - 1)
    if def and id == def.ID and def.FirstTab_ID > 0 then
      local param = {}
      param.firstTab = def.FirstTab_ID
      param.firstTabIcon = def.FirstTab_Icon
      param.firstTabName = def.FirstTab_Name or 0
      param.secondTabType = def.SecondTabType or 0
      param.subTab = {}
      for j = 1, 5 do
        if 0 < def["SecondTab" .. j .. "_TypeID"] then
          table.insert(param.subTab, {
            id = def["SecondTab" .. j .. "_TypeID"],
            icon = def["SecondTab" .. j .. "_Icon"],
            nameid = def["SecondTab" .. j .. "_Name"] or 0
          })
        end
      end
      table.insert(ret, param)
    end
  end
  if 0 < #ret then
    self.createSubTabCache[id] = ret
  end
  return ret
end

function HomeLandConfig:GetHomeProducerItemDef(itemType)
  if self.createProducerItemCache[itemType] then
    return self.createProducerItemCache[itemType]
  end
  local ret = {}
  local f = itemType % 1000
  local num = DefMgr:getHomeProducerDefNum()
  for i = 1, num do
    local def = DefMgr:getHomeProducerDefByIndex(i - 1)
    if def then
      local data = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", def.ItemID)
      if f == 0 then
        if itemType <= def.ItemType and def.ItemType < itemType + 1000 then
          table.insert(ret, data)
        end
      elseif def.ItemType == itemType then
        table.insert(ret, data)
      end
    end
  end
  if 0 < #ret then
    self.createProducerItemCache[itemType] = ret
  end
  return ret
end

function HomeLandConfig:InitHomeItemDefCache()
  if self.homeItemDefCache and next(self.homeItemDefCache) then
    return
  end
  local num = DefMgr:getHomeItemDefDefNum()
  local def, bigType
  for i = 1, num do
    def = DefMgr:getHomeItemDefByIndex(i - 1) or {}
    def = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", def.ItemID)
    if def then
      if not self.homeItemDefCache[def.ItemType] then
        self.homeItemDefCache[def.ItemType] = {}
      end
      table.insert(self.homeItemDefCache[def.ItemType], def)
      bigType = def.ItemType - math.mod(def.ItemType, 1000)
      if not self.homeItemDefCache[bigType] then
        self.homeItemDefCache[bigType] = {}
      end
      table.insert(self.homeItemDefCache[bigType], def)
    end
  end
end

function HomeLandConfig:GetTotalHomeItemDef()
  if self.homeItemDefCache and next(self.homeItemDefCache) then
    return self.homeItemDefCache
  end
  self:InitHomeItemDefCache()
  return self.homeItemDefCache
end

function HomeLandConfig:GetHomeItemDefByItemType(itemType)
  if self.homeItemDefCache[itemType] then
    return self.homeItemDefCache[itemType]
  end
  self:InitHomeItemDefCache()
  return self.homeItemDefCache[itemType] or {}
end

function HomeLandConfig:GetHomeItemDefUnlimitShowInBagByItemType(itemType)
  if self.homeItemDefCacheUnlimitShowInBag[itemType] then
    return self.homeItemDefCacheUnlimitShowInBag[itemType]
  end
  self.homeItemDefCacheUnlimitShowInBag = {}
  self.homeItemDefCacheUnlimitShowInBag[itemType] = {}
  local itemList = self:GetTotalHomeItemDef()
  for k, v in pairs(itemList) do
    for kk, vv in pairs(v) do
      local find, val1 = self:findFunctionInfoByHomeItemData(vv, self.define.functionIdCfg.UnLimitUse)
      if find and tonumber(val1) ~= 1 and vv.UiType and vv.UiType ~= "" then
        local UiType = string.split(vv.UiType or "", "|")
        for _, st in pairs(UiType) do
          st = tonumber(st)
          self.homeItemDefCacheUnlimitShowInBag[st] = self.homeItemDefCacheUnlimitShowInBag[st] or {}
          table.insert(self.homeItemDefCacheUnlimitShowInBag[st], vv)
        end
      end
    end
  end
  return self.homeItemDefCacheUnlimitShowInBag[itemType]
end

function HomeLandConfig:GetHomeDrawDefByType(drawType)
  local cache = self.data.homeDrawDataCaches[drawType]
  if cache and next(cache) then
    return cache
  end
  local env = 0
  env = GetIWorldConfig():getGameData("game_env")
  local versionNow = 0
  versionNow = GetClientInfo():GetClientVersion()
  local num = DefMgr:getHomeDrawDefNum()
  local localDefData, defData
  for i = 1, num do
    localDefData = DefMgr:getHomeDrawDefByIndex(i - 1)
    if localDefData then
      defData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeDrawDef", localDefData.SeriesID)
      if defData then
        local openServer = "," .. defData.OpenServer .. ","
        local versionCfg = GetClientInfo():clientVersionFromStr(defData.OpenVersion)
        if string.find(openServer, "," .. env .. ",") and versionNow >= versionCfg then
          table.insert(self.data.homeDrawDataCaches[defData.DType], defData)
        end
      end
    end
  end
  return self.data.homeDrawDataCaches[drawType] or {}
end

function HomeLandConfig:GetHomeTraderData(traderType, tradeType)
  tradeType = tradeType or 0
  if tradeType == 0 then
    local cache = self.data.homeTraderDefBuyCaches[traderType]
    if cache and next(cache) then
      return cache
    end
  else
    local cache = self.data.homeTraderDefSellCaches[traderType]
    if cache and next(cache) then
      return cache
    end
  end
  for i = 0, 4 do
    self.data.homeTraderDefBuyCaches[i] = {}
    self.data.homeTraderDefSellCaches[i] = {}
  end
  local versionNow = 0
  versionNow = GetClientInfo():GetClientVersion()
  local num = DefMgr:getHomeTraderDefNum()
  local defData
  for i = 1, num do
    defData = DefMgr:getHomeTraderDefByIndex(i - 1)
    if defData then
      defData = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeTraderDef", defData.ItemID)
      if defData then
        local versionCfg = GetClientInfo():clientVersionFromStr(defData.OpenVersion or "")
        if versionNow >= versionCfg then
          local tmp = {}
          tmp.TradeID = defData.TradeID
          tmp.TraderType = defData.TraderType
          tmp.TradeType = defData.TradeType
          tmp.ItemType = defData.ItemType
          tmp.ItemID = defData.ItemID
          tmp.CostType = defData.CostType
          tmp.CostItemID = defData.CostItemID
          tmp.CostNum = defData.CostNum
          tmp.NumLimit = defData.NumLimit
          tmp.Odds = defData.Odds
          tmp.OpenVersion = defData.OpenVersion
          if defData.TradeType == 0 then
            if not self.data.homeTraderDefBuyCaches[defData.TraderType] then
              self.data.homeTraderDefBuyCaches[defData.TraderType] = {}
            end
            table.insert(self.data.homeTraderDefBuyCaches[defData.TraderType], tmp)
          else
            if not self.data.homeTraderDefSellCaches[defData.TraderType] then
              self.data.homeTraderDefSellCaches[defData.TraderType] = {}
            end
            table.insert(self.data.homeTraderDefSellCaches[defData.TraderType], tmp)
          end
        end
      end
    end
  end
  if tradeType == 0 then
    return self.data.homeTraderDefBuyCaches[traderType]
  end
  return self.data.homeTraderDefSellCaches[traderType]
end

function HomeLandConfig:GetCostTypeIdByCostType(costType)
  if costType == self.define.costTypeCfg.FreeCoin then
    return self.define.costTypeIdCfg.FreeCoinId
  elseif costType == self.define.costTypeCfg.MiniCoin then
    return self.define.costTypeIdCfg.MiniCoinId
  elseif costType == self.define.costTypeCfg.ManorCoin then
    return self.define.costTypeIdCfg.ManorCoinId
  elseif costType == self.define.costTypeCfg.MiniBean then
    return self.define.costTypeIdCfg.MiniBeanId
  elseif costType == self.define.costTypeCfg.MiniDian then
    return self.define.costTypeIdCfg.MiniDianId
  end
  return self.define.costTypeIdCfg.ToolId
end

function HomeLandConfig:GetCostTypeIdNameByCostType(costType)
  if costType == self.define.costTypeCfg.FreeCoin then
    return GetS(362)
  elseif costType == self.define.costTypeCfg.MiniCoin then
    return GetS(74)
  elseif costType == self.define.costTypeCfg.ManorCoin then
    return GetS(41016)
  elseif costType == self.define.costTypeCfg.MiniBean then
    return GetS(372)
  elseif costType == self.define.costTypeCfg.MiniDian then
    return GetS(23042)
  end
  return ""
end

function HomeLandConfig:GetCostTypeByCostId(costId)
  if costId == self.define.costTypeIdCfg.FreeCoinId then
    return self.define.costTypeCfg.FreeCoin
  elseif costId == self.define.costTypeIdCfg.MiniCoinId then
    return self.define.costTypeCfg.MiniCoin
  elseif costId == self.define.costTypeIdCfg.ManorCoinId then
    return self.define.costTypeCfg.ManorCoin
  elseif costId == self.define.costTypeIdCfg.MiniBeanId then
    return self.define.costTypeCfg.MiniBean
  elseif costId == self.define.costTypeIdCfg.MiniDianId then
    return self.define.costTypeCfg.MiniDian
  end
  return self.define.costTypeCfg.Tool
end

function HomeLandConfig:GetTagNameByTag(tag)
  if tag == self.define.SellTagCfg.Limit then
    return GetS(32511)
  elseif tag == self.define.SellTagCfg.Discount then
    return GetS(30203)
  elseif tag == self.define.SellTagCfg.Hot then
    return GetS(9285)
  elseif tag == self.define.SellTagCfg.Activity then
    return GetS(32503)
  end
  return ""
end

function HomeLandConfig:GetQualityName(quality)
  if quality == self.define.QualityCfg.Terrible then
    return GetS(41004)
  elseif quality == self.define.QualityCfg.Normal then
    return GetS(41005)
  elseif quality == self.define.QualityCfg.Rare then
    return GetS(41006)
  elseif quality == self.define.QualityCfg.Precious then
    return GetS(41007)
  elseif quality == self.define.QualityCfg.Fabulous then
    return GetS(41008)
  end
  return ""
end

function HomeLandConfig:GetQualityColor(quality)
  if quality == self.define.QualityCfg.Rare then
    return "#c0AAFFF"
  elseif quality == self.define.QualityCfg.Precious then
    return "#cDA6FFF"
  elseif quality == self.define.QualityCfg.Fabulous then
    return "#cFA7A0F"
  elseif quality == self.define.QualityCfg.Terrible then
    return "#cE0DCCA"
  end
  return "#c3D4546"
end

function HomeLandConfig:GetQualityColorEx(quality)
  if quality == self.define.QualityCfg.Rare then
    return "#0AAFFF"
  elseif quality == self.define.QualityCfg.Precious then
    return "#DA6FFF"
  elseif quality == self.define.QualityCfg.Fabulous then
    return "#FA7A0F"
  elseif quality == self.define.QualityCfg.Terrible then
    return "#E0DCCA"
  end
  return {
    r = 61,
    g = 69,
    b = 70
  }
end

function HomeLandConfig:findHomeItemFunctionInfo(itemId, functionId)
  if not itemId or not functionId then
    return nil
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return nil
  end
  for i = 1, 3 do
    if homeItemDef["Function" .. i .. "_ID"] == functionId then
      return true, homeItemDef["Function" .. i .. "_val1"], homeItemDef["Function" .. i .. "_val2"], homeItemDef["Function" .. i .. "_val3"], homeItemDef["Function" .. i .. "_val4"]
    end
  end
  return false
end

function HomeLandConfig:findFunctionInfoByHomeItemData(homeItemDef, functionId)
  if not homeItemDef or not functionId then
    return nil
  end
  for i = 1, 3 do
    if homeItemDef["Function" .. i .. "_ID"] == functionId then
      return true, homeItemDef["Function" .. i .. "_val1"], homeItemDef["Function" .. i .. "_val2"], homeItemDef["Function" .. i .. "_val3"], homeItemDef["Function" .. i .. "_val4"]
    end
  end
  return false
end

function HomeLandConfig:getHomelandCostInfoByIdAndNum(itemId, num)
  if not itemId or not num then
    return
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return
  end
  local costId = 0
  local costNum = 0
  local costType = 0
  for i = 1, 3 do
    if homeItemDef["Function" .. i .. "_ID"] == GetInst("HomeLandConfig").define.functionIdCfg.Buy then
      costType = tonumber(homeItemDef["Function" .. i .. "_val1"])
      costNum = tonumber(homeItemDef["Function" .. i .. "_val3"]) or 1
      if costType == 1 then
        costId = 10002
      elseif costType == 2 then
        costId = 10013
      elseif costType == 3 then
        costId = 10000
      elseif costType == 4 then
        costId = 10009
      elseif costType == 5 then
        costId = tonumber(homeItemDef["Function" .. i .. "_val2"])
      end
    end
  end
  return costId, costNum * num, costType
end

function HomeLandConfig:GetHomeLevelDefByLevel(level)
  if self.data.homeLevelDefCaches then
    return self.data.homeLevelDefCaches[level]
  end
  self.data.homeLevelDefCaches = {}
  self.data.homehighestLevel = DefMgr:getHomeLevelDefNum()
  for i = 1, self.data.homehighestLevel do
    self.data.homeLevelDefCaches[i] = DefMgr:getHomeLvDef(i)
  end
  return self.data.homeLevelDefCaches[level]
end

function HomeLandConfig:GetHomehighestLevel()
  return self.data.homehighestLevel
end

function HomeLandConfig:GetPetCfg()
  return self.define.PetItemID
end

function HomeLandConfig:GetPetDef()
  if self.data.petDefCaches then
    return self.data.petDefCaches
  end
  local ret = {}
  local num = DefMgr:getPetDefNum()
  for i = 1, num do
    local stage = 1
    for j = 1, math.huge do
      local isAnyDef = false
      for k, v in pairs(self.define.QualityCfg) do
        local def = DefMgr:getPetDefByIndex(i - 1, j, v)
        if def then
          isAnyDef = true
          table.insert(ret, def)
        end
      end
      if not isAnyDef then
        break
      end
    end
  end
  if 0 < #ret then
    self.data.petDefCaches = ret
  end
  return ret
end

function HomeLandConfig:GetFarmlandCfg()
  return self.define.FarmlandCfg
end

function HomeLandConfig:GetSignCfg()
  return self.define.SignCfg
end

function HomeLandConfig:GetHomeChestRangeCfg()
  return self.define.homeChestRangeCfg
end

function HomeLandConfig:GetLocalHomelandDef(tableName, id)
  if self.define.localHomelandDefCfg[tableName] then
    return self.define.localHomelandDefCfg[tableName](id)
  end
  return nil
end

function HomeLandConfig:GetCdnDownloadHomelandDefList()
  local defList = {}
  for defName, _ in pairs(self.define.cdnDownloadHomelandDefCfg) do
    table.insert(defList, defName)
  end
  return defList
end

function HomeLandConfig:GetCdnDownloadHomelandDefCallback(tableName)
  return self.define.cdnDownloadHomelandDefCfg[tableName]
end
