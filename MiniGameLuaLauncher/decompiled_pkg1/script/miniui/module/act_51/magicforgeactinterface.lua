local MagicForgeActInterface = ClassEx("MagicForgeActInterface")
local instance

function MagicForgeActInterface:GetInst()
  if instance == nil then
    instance = ClassList.MagicForgeActInterface.instance()
  end
  return instance
end

function MagicForgeActInterface:Init()
  self.initPrice = 1
  self.forgeExchange = 10
  self.forgeId = 97506
  self.forgeProtect = 3
  self.state = 0
  self.level = 0
  self.shopCoin = 10048
  self.forgeIsFree = true
  self.actCfgs = {}
  self.shopCfg = {}
  self.shopList = {}
  self.rewardCfg = {}
  self.rewardMap = {}
  self.rewardList = {}
  self.Show3DModelSetting = {
    actorId = 5000,
    actorScale = 1,
    horseScale = 0.4,
    weaponScale = 1.8,
    actorAnim = 100108,
    actorEffect = 1038,
    soundPath = "sounds/skin/%s.ogg",
    horseSoundPath = "sounds/storehorse/%s.ogg",
    actorComparePos1 = 0,
    actorComparePos2 = 0,
    actorComparePos3 = 0,
    actorWeaponPos2 = 100,
    skinRotation = 0,
    horseRotation = 45,
    weaponRotation = -90
  }
end

function MagicForgeActInterface:openMainView()
  local function openViewCallBack()
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      
      "miniui/miniworld/common_comp"
    })
    GetInst("MiniUIManager"):OpenUI("main_magicForgeActivity", "miniui/miniworld/act_51_magic", "main_magicForgeActivityAutoGen")
  end
  
  self:loadConfigData(openViewCallBack)
end

function MagicForgeActInterface:loadConfigData(openViewCallBack)
  local function callBack2(ret)
    if ret and ret.ret == 0 and ret.msg then
      self:OrganizeActivityData(ret.msg, openViewCallBack)
    elseif ret and ret.ret and t_ErrorCodeToString[ret.ret] then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[ret.ret]), 3)
    end
  end
  
  local function callBack()
    if self:ActIsOpen() then
      GetInst("MagicForgeActService"):ReqGetForgeStatus(callBack2)
    else
      ShowGameTips(GetS(200400))
    end
  end
  
  self:ReqLotteryWuYiConfig(callBack)
end

function MagicForgeActInterface:GetActCfg()
  return self.actCfgs
end

function MagicForgeActInterface:GetForgeProtect()
  return self.forgeProtect
end

function MagicForgeActInterface:ReqLotteryWuYiConfig(callBack)
  if next(self.actCfgs or {}) and next(self.shopCfg or {}) and next(self.rewardCfg or {}) then
    if callBack then
      callBack()
    end
    return
  end
  GetInst("VisualCfgMgr"):ReqCfg("Act_51", function(code, ret)
    if code == 0 and ret then
      self.actCfgs = ret.ctrl_cfg
      self.rewardCfg = ret.reward_cfg
      self.shopCfg = ret.shop_cfg.items
      self.initPrice = ret.level_cfg.init_minicoin
      self.forgeProtect = ret.level_cfg.forge_protect
      self.shopCoin = ret.shop_cfg.item_id
      self.forgeExchange = ret.level_cfg.forge_item_exchange
      self.forgeId = ret.level_cfg.forge_itemid
      if #self.rewardList == 0 then
        for key, rewardCongif in pairs(self.rewardCfg) do
          for i, v in ipairs(rewardCongif.items) do
            local id = v.id
            if not self.rewardMap[id] then
              self.rewardMap[id] = true
              table.insert(self.rewardList, v)
            end
          end
        end
      end
      if callBack then
        callBack()
      end
    end
  end)
end

function MagicForgeActInterface:ActIsOpen()
  local param = {
    version_min = self.actCfgs.version_min,
    start_time = self.actCfgs.startTime / 1000,
    end_time = self.actCfgs.endTime / 1000,
    apiids_no = self.actCfgs.apiids_no
  }
  if self.actCfgs.switch and check_apiid_ver_conditions(param) then
    return true
  end
  return false
end

function MagicForgeActInterface:OrganizeActivityData(data, openViewCallBack)
  self.state = data.state
  self.level = data.level
  self.forgeProtect = data.levelup_count
  self.shopList = {}
  local exchangeDataList = data.exchanged_items or {}
  for key, exchangeConfig in ipairs(self.shopCfg) do
    if exchangeConfig.state == 1 then
      local param = copy_table(exchangeConfig)
      for exchangeIndex, exchangeData in pairs(exchangeDataList) do
        if param.id == exchangeData.item_id then
          param.count = exchangeData.count
        end
      end
      param.index = key
      table.insert(self.shopList, param)
    end
  end
  if openViewCallBack then
    openViewCallBack()
  end
end

function MagicForgeActInterface:GetCurForgeStateAndLevel()
  return self.state, self.level
end

function MagicForgeActInterface:GetRewardByLevel(level)
  for k, v in pairs(self.rewardCfg) do
    if level == v.level then
      return v.items
    end
  end
end

function MagicForgeActInterface:GetForgePriceByLevel(level)
  if level == 0 then
    return self.initPrice
  else
    for k, v in pairs(self.rewardCfg) do
      if level == v.level then
        return v.forge_minicoin
      end
    end
  end
end

function MagicForgeActInterface:GetShopList()
  return self.shopList
end

function MagicForgeActInterface:GetRewardList()
  return self.rewardList
end

function MagicForgeActInterface:GetShopGoodsById(id)
  for k, v in pairs(self.shopList) do
    if id == v.id then
      return v, v.index
    end
  end
end

function MagicForgeActInterface:GetItemType(id)
  local itemId = tonumber(id)
  if itemId and 0 < itemId then
    local itemDef = DefMgr:getItemDef(itemId)
    if itemDef then
      if itemDef.ShowType == 1 then
        return 1
      elseif itemDef.ShowType == 2 then
        return 2
      elseif itemDef.ShowType == 3 then
        return 3
      elseif itemDef.ShowType == 6 then
        return 6
      elseif itemDef.ShowType == 9 then
        return 9
      else
        return -1
      end
    end
  end
end

function MagicForgeActInterface:SetCurForgeType(isFree)
  self.forgeIsFree = isFree
end

function MagicForgeActInterface:GetCurForgeType()
  return self.forgeIsFree
end

function MagicForgeActInterface:GetExchangeCoinID()
  return self.shopCoin
end

function MagicForgeActInterface:GetLotteryCoinPrice()
  return self.forgeExchange
end

function MagicForgeActInterface:GetLotteryCoinId()
  return self.forgeId
end

function MagicForgeActInterface:GetExchangeCoin()
  return AccountManager:getAccountData():getAccountItemNum(self.shopCoin) or 0
end

function MagicForgeActInterface:GetLotteryCoin()
  return AccountManager:getAccountData():getAccountItemNum(self.forgeId) or 0
end

function MagicForgeActInterface:IsAllItemOwned()
  local isOwned = true
  for i, v in ipairs(self.rewardList) do
    if v.id ~= self.shopCoin and not self:IsItemOwned(v.id) then
      isOwned = false
    end
  end
  return isOwned
end

function MagicForgeActInterface:IsItemOwnedById(itemId)
  return self:IsItemOwned(itemId)
end

function MagicForgeActInterface:SetCurModelLevel(level)
  self.curModelLevel = level
end

function MagicForgeActInterface:GetCurModelLevel()
  return self.curModelLevel
end

function MagicForgeActInterface:OpenPopupView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_magicPopup", "miniui/miniworld/act_51_magic", "main_magicPopupAutoGen", param)
end

function MagicForgeActInterface:OpenExchangeView(param)
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/common_comp"
  })
  GetInst("MiniUIManager"):OpenUI("main_magicExchange", "miniui/miniworld/act_51_magic", "main_magicExchangeAutoGen", param)
end

function MagicForgeActInterface:Show3DModelView(loader3D, itemId, scale, isPlay, weaponPosY)
  if not loader3D or not loader3D.getOrInitModelView then
    return
  end
  local modelView = loader3D:getOrInitModelView()
  if not modelView then
    return
  end
  local skinId, showType
  if itemId then
    local itemdef = DefMgr:getItemDef(itemId)
    if itemdef and itemdef.ShowId then
      skinId = itemdef.ShowId
      showType = itemdef.ShowType
    end
  end
  if not skinId then
    return
  end
  if loader3D.BodyData then
    self:Clear3DModelData(loader3D)
  end
  loader3D.ActorBodyType = showType
  local scale = scale and 0 < scale and scale or 1
  local isPlay = isPlay == nil and true or isPlay
  if showType == 1 then
    local skinDef = RoleSkinCsv:get(skinId)
    if not skinDef then
      return
    end
    loader3D.BodyData = UIActorBodyManager:getSkinBodyWithoutCache(skinId)
    if not loader3D.BodyData then
      return
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(loader3D.BodyData, 0, false)
    else
      loader3D.BodyData:attachUIModelView(modelView, 0, false)
    end
    loader3D.BodyData:setScale(self.Show3DModelSetting.actorScale * scale)
    modelView:setRotateAngle(self.Show3DModelSetting.skinRotation)
    modelView:setActorPosition(self.Show3DModelSetting.actorComparePos1, self.Show3DModelSetting.actorComparePos2, self.Show3DModelSetting.actorComparePos3)
    if isPlay then
      local skinDef = GetInst("ShopDataManager"):GetSkinDefById(skinId)
      loader3D.BodyData:playAnimBySeqId(self.Show3DModelSetting.actorAnim)
      modelView:playEffect(self.Show3DModelSetting.actorEffect, 0)
      if skinDef then
        if skinDef.ShowTimeEffect ~= nil then
          modelView:playEffect(skinDef.ShowTimeEffect, 0)
        end
        if skinDef.Sound ~= nil then
          PlayStoreSound2DCloseBGMusic(string.format(self.Show3DModelSetting.soundPath, skinDef.Sound))
        end
      end
    end
  elseif showType == 3 then
    loader3D.BodyData = UIActorBodyManager:getAvatarBody(self.Show3DModelSetting.actorId, false)
    if not loader3D.BodyData then
      return
    end
    modelView:attachActorBody(loader3D.BodyData, 0, false)
    loader3D.BodyData:setScale(self.Show3DModelSetting.actorScale * scale)
    GetInst("AvatarBodyManager"):DelSkinPart({
      isAll = true,
      body = loader3D.BodyData,
      isUse = false
    })
    local footPrintPoint = {
      x = -50,
      y = 0,
      z = 0
    }
    GetInst("AvatarBodyManager"):AddSkinPart({
      id = skinId,
      body = loader3D.BodyData,
      actorView = modelView,
      footPrintPoint = footPrintPoint
    })
    loader3D.BodyData:setScale(self.Show3DModelSetting.actorScale)
    modelView:setRotateAngle(self.Show3DModelSetting.skinRotation * scale)
    modelView:setActorPosition(self.Show3DModelSetting.actorComparePos1, self.Show3DModelSetting.actorComparePos2, self.Show3DModelSetting.actorComparePos3)
  elseif showType == 2 then
    loader3D.BodyData = UIActorBodyManager:getHorseBody(skinId, false)
    if not loader3D.BodyData then
      return
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(loader3D.BodyData, 0, false)
    else
      loader3D.BodyData:attachUIModelView(modelView, 0, false)
    end
    loader3D.BodyData:setScale(self.Show3DModelSetting.horseScale * scale)
    modelView:setRotateAngle(self.Show3DModelSetting.horseRotation)
    modelView:setActorPosition(self.Show3DModelSetting.actorComparePos1, self.Show3DModelSetting.actorComparePos2, self.Show3DModelSetting.actorComparePos3)
    if isPlay then
      local storeHorseDef = DefMgr:getStoreHorseByID(skinId)
      if storeHorseDef and storeHorseDef.Sound and storeHorseDef.Sound ~= "" then
        PlayStoreSound2DCloseBGMusic(string.format(self.Show3DModelSetting.horseSoundPath, storeHorseDef.Sound))
      end
    end
  elseif showType == 6 then
    local zipPath = string.format("data/http/weapon/2000_%d.zip", skinId)
    local omodPath = string.format("2000_%d/%d.omod", skinId, skinId)
    local texPath = string.format("2000_%d/%d.png_", skinId, skinId)
    local resPath = string.format("2000_%d/%d.ent", skinId, skinId)
    if not gFunc_isStdioFileExist(zipPath) then
      GetInst("ShopService"):DownloadWeaponResAsRequired({
        string.format("2000_%d", skinId)
      }, function()
        local node = GetInst("MiniUIManager"):GetUI("main_magicForgeActivityAutoGen")
        if not node or not node.ctrl then
          return
        end
        node.ctrl:OnResDownLoad()
      end)
      return
    end
    loader3D.BodyData = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    if not loader3D.BodyData then
      return
    end
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(loader3D.BodyData, 0, false)
    else
      loader3D.BodyData:attachUIModelView(modelView, 0, false)
    end
    modelView:setRotateAngle(self.Show3DModelSetting.weaponRotation)
    local posY = weaponPosY or self.Show3DModelSetting.actorWeaponPos2
    local weaponDef = GetInst("ShopDataManager"):FindCurrentWeaponDef(skinId)
    if weaponDef and weaponDef.EffectType == 5 then
      posY = 30
    end
    loader3D.BodyData:setScale(self.Show3DModelSetting.weaponScale * scale)
    modelView:setActorPosition(self.Show3DModelSetting.actorComparePos1, posY, self.Show3DModelSetting.actorComparePos3)
    if isPlay then
      loader3D.BodyData:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
    end
  end
end

function MagicForgeActInterface:Clear3DModelData(loader3D)
  if loader3D.BodyData and loader3D and loader3D.getOrInitModelView then
    if GetMusicManager then
      GetMusicManager():PlayStoreSound2D("")
    end
    local modelView = loader3D:getOrInitModelView()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(loader3D.BodyData)
    else
      loader3D.BodyData:detachUIModelView(modelView)
    end
    if loader3D.ActorBodyType and loader3D.ActorBodyType == 1 then
      UIActorBodyManager:releaseSkinBodyWithoutCache(loader3D.BodyData)
    elseif loader3D.ActorBodyType and loader3D.ActorBodyType == 3 then
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAll = true,
        body = loader3D.BodyData,
        isUse = false
      })
    end
    loader3D.BodyData = nil
    loader3D.ActorBodyType = nil
  end
end

function MagicForgeActInterface:IsItemOwned(itemId, showId, itemType)
  local ItemTypeDefine = {
    Role = 0,
    Skin = 1,
    Horse = 2,
    Avatar = 3,
    Weapon = 6,
    HeadFrame = 8,
    Spray = 9,
    Bubble = 11,
    EntrySell = 12,
    Head = 16
  }
  local showId = showId
  if itemId then
    local itemdef = DefMgr:getItemDef(itemId)
    showId = showId or itemdef and itemdef.ShowId or nil
    itemType = itemType or itemdef and itemdef.ShowType or -1
  end
  if not showId then
    return false
  end
  local isShowOwned = false
  local hasItem = false
  local isOnWareHouse = false
  if itemType == ItemTypeDefine.Head then
    isShowOwned = GetInst("HeadInfoSysMgr"):IsPlayerPortraitHeadOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.HeadFrame then
    local open_, left_ = func_has_opened_head_frames(showId)
    isShowOwned = 0 < open_
    hasItem = true
  elseif itemType == ItemTypeDefine.Skin then
    local skinTime = AccountManager:getAccountData():getSkinTime(showId)
    isShowOwned = skinTime == -1
    hasItem = true
  elseif itemType == ItemTypeDefine.Avatar then
    isShowOwned = GetInst("ShopDataManager"):IsCustomSkinOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Horse then
    local storeHorseDef = DefMgr:getStoreHorseByID(showId)
    local horseBaseId = storeHorseDef and storeHorseDef.BaseHorseID or nil
    if horseBaseId then
      local level = AccountManager:getAccountData():getHorseLevel(horseBaseId)
      if level ~= -1 and showId <= horseBaseId + level then
        isShowOwned = true
      end
    end
    if not isShowOwned and storeHorseDef then
      local needGoodsNum = storeHorseDef.GoodsNum or 0
      local GoodsID = storeHorseDef.GoodsID or 0
      local hasGoodsNum = 0 < GoodsID and AccountManager:getAccountData():getAccountItemNum(storeHorseDef.GoodsID) or -1
      if needGoodsNum <= hasGoodsNum then
        isOnWareHouse = true
      end
    end
  elseif itemType == ItemTypeDefine.Weapon then
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(showId)
    isShowOwned = weaponSkinTime == -1
    hasItem = true
  elseif itemType == ItemTypeDefine.Spray then
    isShowOwned = GetInst("ShopPaintDataManager"):CheckSprayPaintIsOwned(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.EntrySell then
    isShowOwned = GetInst("BroadcastMgr"):IsBroadcastGet(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Bubble then
    isShowOwned = GetInst("ChatBubbleMgr"):IsBubbleGet(showId)
    hasItem = true
  elseif itemType == ItemTypeDefine.Role then
    local geniusLv = AccountManager:getAccountData():getGenuisLv(showId)
    local roleDef = DefMgr:getRoleDef(showId, geniusLv)
    isShowOwned = geniusLv and 0 <= geniusLv
  end
  if not isShowOwned and not isOnWareHouse and itemId then
    isOnWareHouse = hasItem and 0 < AccountManager:getAccountData():getAccountItemNum(itemId) or false
  end
  return isShowOwned, isOnWareHouse
end

function MagicForgeActInterface:setLanguageTexture(img, textureName)
  local texturePath = "ui/mobile/texture0/bigtex/"
  local hasLangText = {
    [1] = true,
    [2] = true,
    [3] = true,
    [4] = true,
    [5] = true,
    [7] = true,
    [10] = true,
    [15] = true,
    [16] = true
  }
  local setName = ""
  if hasLangText[get_game_lang()] then
    setName = texturePath .. get_game_lang() .. "_" .. textureName
  else
    setName = texturePath .. "1_" .. textureName
  end
  img:setURL(setName)
end
