local WeaponSkin_HelperModule = IModuleBase("WeaponSkin_HelperModule")
_G.WeaponSkin_HelperModule = WeaponSkin_HelperModule
local UPDATE_WEAPON_SKIN_INFO_HOST = "UPDATE_WEAPON_SKIN_INFO_HOST"
local UPDATE_WEAPON_SKIN_INFO_CLIENT = "UPDATE_WEAPON_SKIN_INFO_CLIENT"
local REQ_USER_WEAPONSKIN_INFO_HOST = "REQ_USER_WEAPONSKIN_INFO_HOST"

function WeaponSkin_HelperModule:InitDefine()
  self.define = {}
  self.define.itype = {
    pistol = 1,
    submachineGun = 2,
    seavyMachineGun = 3,
    sniperRifle = 4,
    sword = 5,
    pick = 6,
    ax = 7,
    shovel = 8
  }
  self.define.iattrtype = {
    reloadTime = 1,
    firingrate = 2,
    firrange = 3,
    attachment = 4,
    magazines = 5,
    fightmagazines = 6,
    accumulacooling = 7,
    efficiency = 8,
    durability = 9,
    damagepercent = 10,
    damage = 11,
    bloodvolume = 12,
    physicalpower = 13,
    underwaterbreathe = 14,
    reducedamage = 15,
    accumulatordamageadd = 16,
    accumulatortimesub = 17
  }
  self.define.itemIds = {
    [self.define.itype.pistol] = {15001, 15002},
    [self.define.itype.submachineGun] = {15000},
    [self.define.itype.seavyMachineGun] = {15005},
    [self.define.itype.sniperRifle] = {15004},
    [self.define.itype.sword] = {
      12003,
      12005,
      11061
    },
    [self.define.itype.pick] = {
      11015,
      11014,
      11013,
      11012,
      11011,
      11059,
      11016
    },
    [self.define.itype.ax] = {
      11002,
      11005,
      11004,
      11001,
      11003,
      11060
    },
    [self.define.itype.shovel] = {
      11022,
      11024,
      11021,
      11023,
      11025,
      11062
    }
  }
  self.define.filterItemIds = {
    12009,
    12010,
    12247,
    12587,
    11569,
    11230,
    12001,
    12004,
    12301,
    12302,
    12303,
    12304,
    12305,
    12306,
    12307,
    12311,
    12309,
    12310,
    15529
  }
  self.define.itemDefType = {
    tool = 3,
    bow = 7,
    gun = 10
  }
  self.define.toolDefType = {
    ax = 1,
    pick = 2,
    shovel = 3,
    tool = 6
  }
  self.define.gunDefType = {
    pistol = 10105,
    submachineGun = 10106,
    sniperRifle = 10107,
    seavyMachineGun = 10108
  }
  self.define.attrAddType = {
    gunDamageAdd = 1,
    gunMagazine = 2,
    gunrReloadSpeed = 3,
    bulletStayTime = 4,
    swordDamageAdd = 5,
    swordCDTime = 6,
    toolEffectiveAdd = 7,
    toolCDTime = 8
  }
  self.skinAttrAdds = {}
  self.skinProficiency = {}
end

function WeaponSkin_HelperModule:OnAwake()
  return true
end

function WeaponSkin_HelperModule:OnInit()
  self:InitDefine()
  self.skinInfos = {}
  self._mapId2Type = {}
  self.needUpdateWeaponShow = {}
  for wType, itemIDList in pairs(self.define.itemIds) do
    for _, itemId in pairs(itemIDList) do
      self._mapId2Type[itemId] = wType
    end
  end
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    self:ReqWeaponSkinQualityInfo()
    GetInst("WeaponSkin_Data"):ClearUserSkinWashData()
  end)
  SandboxLuaMsg:SubscibeMsgHandle("PB_USER_WEAPONSKIN_WASHINFO_CH", function(content)
    if not content then
      return
    end
    self:ReqWeaponSkinQualityInfo(content.uin)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(REQ_USER_WEAPONSKIN_INFO_HOST, function(content)
    self:ReqUserSkinInfos(content.uin)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(UPDATE_WEAPON_SKIN_INFO_HOST, function(content)
    GetInst("WeaponSkin_Data"):UpdateUserWeapnSkinData(content.skinList)
    content.skinList = GetInst("WeaponSkin_Data"):GetAllUserSkinDatasCopy()
    self:SetUserWeaponSkinNeedUpdate(content.uin)
    SandboxLuaMsg.sendBroadCast(UPDATE_WEAPON_SKIN_INFO_CLIENT, content)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(UPDATE_WEAPON_SKIN_INFO_CLIENT, function(content)
    if not content or not content.skinList then
      return
    end
    GetInst("WeaponSkin_Data"):UpdateUserWeapnSkinData(content.skinList)
    self:SetUserWeaponSkinNeedUpdate(content.uin)
  end)
  return true
end

function WeaponSkin_HelperModule:SetUserWeaponSkinNeedUpdate(uin)
  uin = uin .. ""
  self.needUpdateWeaponShow[uin] = nil
  self:UpdateSkin()
end

function WeaponSkin_HelperModule:OnUpdate(dtime)
  return true
end

function WeaponSkin_HelperModule:OnFixedTick()
  return true
end

function WeaponSkin_HelperModule:OnShut()
  return true
end

function WeaponSkin_HelperModule:OnEnterWorld()
  if not CurWorld or not CurMainPlayer then
    return
  end
  if CurMainPlayer:getUin() <= 0 then
    return
  end
  self.skinInfos = {}
  self.tipsAlreadyFlag = false
  self.needUpdateWeaponShow = {}
  if CurWorld:isRemoteMode() then
    SandboxLuaMsg.sendToHost(REQ_USER_WEAPONSKIN_INFO_HOST, {
      uin = AccountManager:getUin()
    })
    SandboxLuaMsg.sendToHost("PB_USER_WEAPONSKIN_WASHINFO_CH", {
      uin = AccountManager:getUin()
    })
  else
    self:ReqUserSkinInfos(CurMainPlayer:getUin())
  end
end

function WeaponSkin_HelperModule:HandleLoginEvent()
  self:ReqWeaponSkinQualityInfo()
end

function WeaponSkin_HelperModule:IsDevAttrAddSwitchOpen()
  local bSwitchState = CSOWorldMgr and CSOWorldMgr:GetWDescExtValue(G_GetFromMapid(), "WeaponSkin")
  return bSwitchState ~= false
end

function WeaponSkin_HelperModule:ReSetUserSkins(uin, list, isSync)
  self:RefreshUserSkins(uin, {
    [uin] = list
  }, isSync)
end

function WeaponSkin_HelperModule:RefreshUserSkins(uin, skinList, isSync)
  GetInst("WeaponSkin_Data"):UpdateUserWeapnSkinData(skinList)
  self:SetUserWeaponSkinNeedUpdate(uin)
  if isSync then
    self:SyncWeaponSkinData(uin)
  end
end

function WeaponSkin_HelperModule:ReqUserSkinInfos(uin)
  local url = g_http_common .. "miniw/mall?"
  local paramStr, md5 = http_getParamMD5({
    act = "query_weponskin_weared",
    id = uin
  })
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(respData)
    if respData and respData.ret == 0 then
      self:RefreshUserSkins(uin, respData.data, true)
    else
      print("ReqUserSkinInfos errCode:", respData and respData.ret or 9999)
    end
  end, nil, nil, true, true)
end

function WeaponSkin_HelperModule:isSkinSwitchOpen()
  return getkv("weaponskinswitch") == 1
end

function WeaponSkin_HelperModule:IsCustomModel(itemid)
  local modelType = {
    ICON_GEN_MESH = 1,
    OMOD_GEN_MESH = 2,
    BLOCK_GEN_MESH = 3,
    CUSTOM_GEN_MESH = 4,
    VEHICLE_GEN_MESH = 5,
    FULLY_CUSTOM_GEN_MESH = 6,
    IMPORT_MODEL_GEN_MESH = 7
  }
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef and (itemDef.MeshType == CUSTOM_GEN_MESH or itemDef.MeshType == FULLY_CUSTOM_GEN_MESH or itemDef.MeshType == IMPORT_MODEL_GEN_MESH) then
    return true
  end
  return false
end

function WeaponSkin_HelperModule:IsChangeModel(itemid)
  local modelType = {
    ICON_GEN_MESH = 1,
    OMOD_GEN_MESH = 2,
    BLOCK_GEN_MESH = 3,
    CUSTOM_GEN_MESH = 4,
    VEHICLE_GEN_MESH = 5,
    FULLY_CUSTOM_GEN_MESH = 6,
    IMPORT_MODEL_GEN_MESH = 7
  }
  local itemDef = ItemDefCsv:get(itemid)
  if itemDef then
    local strModel = itemDef.Model
    if strModel ~= "" and string.find(strModel, "*") == 1 and tonumber(string.sub(strModel, 2, -1)) ~= itemid then
      return true
    end
  end
  return false
end

function WeaponSkin_HelperModule:GetItemType(itemid)
  local itemType = self._mapId2Type[itemid]
  for _, filterItemId in pairs(self.define.filterItemIds) do
    if filterItemId == itemid then
      return
    end
  end
  if itemType and (self:IsChangeModel(itemid) or self:IsCustomModel(itemid)) then
    if self:isSkinSwitchOpen() then
      return itemType
    else
      return nil
    end
  end
  if not itemType and self:isSkinSwitchOpen() then
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef then
      if itemDef.Type == self.define.itemDefType.tool then
        local toolDef = ToolDefCsv:get(itemid)
        if toolDef then
          local toolType = toolDef.Type
          if toolType == self.define.toolDefType.tool then
            if itemid <= 9950 and 4100 < itemid then
              return self.define.itype.sword
            end
          elseif toolType == self.define.toolDefType.ax then
            return self.define.itype.ax
          elseif toolType == self.define.toolDefType.pick then
            return self.define.itype.pick
          elseif toolType == self.define.toolDefType.shovel then
            return self.define.itype.shovel
          end
        end
      elseif itemDef.Type == self.define.itemDefType.gun then
        local gunDef = DefMgr:getGunDef(itemid)
        if gunDef and gunDef.GunType == self.define.gunDefType.pistol then
          return self.define.itype.pistol
        elseif gunDef and gunDef.GunType == self.define.gunDefType.submachineGun then
          return self.define.itype.submachineGun
        elseif gunDef and gunDef.GunType == self.define.gunDefType.seavyMachineGun then
          return self.define.itype.seavyMachineGun
        elseif gunDef and gunDef.GunType == self.define.gunDefType.sniperRifle then
          return self.define.itype.sniperRifle
        end
      end
    end
  end
  return itemType
end

function WeaponSkin_HelperModule:GetSkinID(uin, itemid)
  if if_show_weapon() then
    local skinInfo = GetInst("WeaponSkin_Data"):GetUserWeaponSkinInfo(uin)
    if skinInfo then
      local itemType = self:GetItemType(itemid)
      if itemType then
        local skinid = skinInfo[itemType] or 0
        return skinid
      end
    end
  end
  return 0
end

function WeaponSkin_HelperModule:GetGunSkinData()
  return ns_shop_all_weaponskin_config or {}
end

function WeaponSkin_HelperModule:getSkinItemScale(itemid, displayType)
  local scale = 1
  if displayType == ITEM_MODELDISP_CAMERA then
    return 1
  elseif displayType == ITEM_MODELDISP_HAND then
    local toolDef = ToolDefCsv:get(itemid)
    if toolDef then
      for _, _toolType in pairs(self.define.toolDefType) do
        if toolDef.Type == _toolType then
          scale = 2.6
          return scale
        end
      end
    end
  elseif displayType == ITEM_MODELDISP_DROP then
  end
  return scale
end

function WeaponSkin_HelperModule:GetSkinDataById(skinid)
  for _, v in pairs(self:GetGunSkinData()) do
    if v.SkinID == skinid then
      return v
    end
  end
  return nil
end

function WeaponSkin_HelperModule:GetStrKey(val)
  return val .. ""
end

function WeaponSkin_HelperModule:SyncWeaponSkinData(uin)
  if not CurWorld then
    return
  end
  local params = {
    uin = uin,
    skinList = GetInst("WeaponSkin_Data"):GetAllUserSkinDatasCopy()
  }
  if not CurWorld:isRemoteMode() then
    SandboxLuaMsg.sendBroadCast(UPDATE_WEAPON_SKIN_INFO_CLIENT, params)
  else
    SandboxLuaMsg.sendToHost(UPDATE_WEAPON_SKIN_INFO_HOST, params)
  end
end

function WeaponSkin_HelperModule:RefreshWeaponSkin(uin)
  if not (uin and CurWorld) or not CurWorld:getActorMgr() then
    return
  end
  if _G.IsServerBuild then
    return
  end
  local player = CurWorld:getActorMgr():findActorByWID(uin)
  if uin ~= AccountManager:getUin() then
    player = tolua.cast(player, "ClientPlayer")
  end
  if player then
    if player.isShapeShift and player:isShapeShift() then
      return
    end
    if ActorComponentCallModule(player, "CarryComponent", "isCarrying") then
      return
    end
    local itemid = player.getCurToolID and player:getCurToolID() or 0
    local skinid = self:GetSkinID(uin, itemid)
    
    local function setEquipItem()
      player:onSetCurShortcut(player:getCurShortcut())
      player:selectShortcutOnTrigger(player:getCurShortcut())
    end
    
    local zipPath = string.format("data/http/weapon/2000_%d.zip", skinid)
    if gFunc_isStdioFileExist(zipPath) or skinid == 0 then
      setEquipItem()
    else
      GetInst("ShopService"):DownloadWeaponResAsRequired({
        string.format("2000_%d", skinid)
      }, setEquipItem)
    end
  end
end

function WeaponSkin_HelperModule:GetChargeAtkTime()
  return 20000
end

function WeaponSkin_HelperModule:GetAttrAddNumByID(attrID, uin, itemID)
  if not self:IsDevAttrAddSwitchOpen() then
    return 0
  end
  local skinID = self:GetSkinID(uin, itemID)
  local attrList = self:GetAdditionListBySkinID(skinID) or {}
  for k, v in pairs(attrList) do
    if v.id == attrID then
      return v.val
    end
  end
  return 0
end

function WeaponSkin_HelperModule:GetAdditionListBySkinID(skinID)
  local data = self:GetSkinDataById(skinID)
  if not data then
    return
  end
  if not data.Addition or not data.Value then
    print("\230\178\161\230\156\137\229\177\158\230\128\167\233\133\141\231\189\174\230\136\150\230\178\161\230\156\137\233\133\141\231\189\174\229\174\140\230\149\180")
    return {}
  end
  if self.skinAttrAdds[skinID] then
    return self.skinAttrAdds[skinID]
  end
  local attrIDs = string.split(data.Addition, ",") or {}
  local attrVals = string.split(data.Value, ",") or {}
  local attrs = {}
  if #attrIDs == #attrVals then
    for k, attrID in pairs(attrIDs) do
      local attrInfo = {}
      attrInfo.id = tonumber(attrID) or 0
      attrInfo.val = tonumber(attrVals[k]) or 0
      table.insert(attrs, attrInfo)
    end
    self.skinAttrAdds[skinID] = nil
    self.skinAttrAdds[skinID] = attrs
  else
    print("\229\177\158\230\128\167\228\184\142\230\149\176\229\128\188\233\133\141\231\189\174\228\184\141\229\140\185\233\133\141\239\188\140\231\154\174\232\130\164ID\239\188\154%d", skinID)
  end
  return self.skinAttrAdds[skinID]
end

function WeaponSkin_HelperModule:GetSkinCfg(uin, itemid, displayType)
  local skinID = self:GetSkinID(uin, itemid)
  local cfg = {
    skinid = skinID,
    animInterval = self:GetChargeAtkTime(),
    scale = self:getSkinItemScale(itemid, displayType)
  }
  local strCfg = JSON:encode(cfg) or ""
  if 0 < skinID and not self:IsDevAttrAddSwitchOpen() and not self.tipsAlreadyFlag then
    ShowGameTipsWithoutFilter(GetS(120287))
    self.tipsAlreadyFlag = true
  end
  return strCfg
end

function WeaponSkin_HelperModule:Tick()
end

function WeaponSkin_HelperModule:UpdateSkin()
  local skinList = GetInst("WeaponSkin_Data"):GetAllUserSkinDatasCopy()
  for uin, skinInfo in pairs(skinList) do
    if not self.needUpdateWeaponShow[uin] then
      self:RefreshWeaponSkin(uin)
      self.needUpdateWeaponShow[uin] = skinInfo
    end
  end
end

function WeaponSkin_HelperModule:GetOwndSkinItemType(uin, itemId)
  if if_show_weapon() then
    local skinInfo = GetInst("WeaponSkin_Data"):GetUserWeaponSkinInfo(uin)
    local itemType = self:GetItemType(itemId)
    if itemType and skinInfo and skinInfo[itemType] then
      return itemType
    end
    return -1
  else
    return -1
  end
end

function WeaponSkin_HelperModule:GetWeaponSkinProficiencyCache()
  local content = {}
  for wType, value in ipairs(self.define.itemIds) do
    if AccountManager:getAccountData().getSkilledPoint then
      local Point = AccountManager:getAccountData():getSkilledPoint(wType - 1)
      local proficiencyValue = self.skinProficiency[wType] and self.skinProficiency[wType].value or 0
      if Point > proficiencyValue then
        table.insert(content, string.format("%d_%d", wType, Point))
      else
        local skillpoint = proficiencyValue - Point
        if 0 < skillpoint then
          AccountManager:getAccountData():addSkilledPoint(wType - 1, skillpoint)
        end
      end
    end
  end
  if next(content) then
    content = table.concat(content, ",")
    self:ReqSaveWeaponSkinProficiency(content)
  end
end

function WeaponSkin_HelperModule:ReqSaveWeaponSkinProficiency(typeAndValue)
  local url = g_http_common .. "miniw/business?"
  local paramStr, md5 = http_getParamMD5({
    act = "save_weapon_proficiency",
    content = typeAndValue
  })
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(respData)
    if respData and respData.ret == 0 then
      self:RefreshWeaponSkinQualityInfo(respData.data.proficiency)
    else
      print("RefreshWeaponSkinQualityInfo errCode:", respData and respData.ret or 9999)
    end
  end, nil, nil, true, true)
end

function WeaponSkin_HelperModule:ReqWeaponSkinQualityInfo(uin)
  local url = g_http_common .. "miniw/business?"
  local paramStr, md5 = http_getParamMD5({
    act = "weapon_get_data",
    op_uin = uin
  })
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(respData)
    if respData and respData.ret == 0 then
      if uin and uin ~= AccountManager:getUin() then
        GetInst("WeaponSkin_Data"):UpdateUserSkinWashData(uin, respData.data)
        return
      end
      self:RefreshWeaponSkinQualityInfo(respData.data.proficiency)
      self:RefreshWeaponSkinWashingInfo(respData.data)
      self:GetWeaponSkinProficiencyCache()
    else
      print("RefreshWeaponSkinQualityInfo errCode:", respData and respData.ret or 9999)
    end
  end, nil, nil, true, true)
end

function WeaponSkin_HelperModule:ReqWeaponSkinWashAttr(weapon_type, trough, weapon_id, callBack, fcallback)
  local url = g_http_common .. "miniw/business?"
  local paramStr, md5 = http_getParamMD5({
    act = "weapon_wash_attr",
    weapon_type = weapon_type,
    trough = trough,
    weapon_id = weapon_id
  })
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(respData)
    if respData and respData.ret == 0 then
      self:RefreshWeaponSkinQualityInfo(respData.data.proficiency)
      self:RefreshWeaponSkinWashingInfo(respData.data)
      if callBack then
        callBack()
      end
    else
      print("WeaponSkin_HelperModule ReqWeaponSkinWashAttr errCode:", respData and respData.ret or 9999)
      if respData then
        if respData.ret == -7 then
          ShowGameTipsWithoutFilter(GetS(120315))
        else
          ShowGameTipsWithoutFilter(respData.msg)
        end
      else
        ShowGameTipsWithoutFilter("Server error respData return nil")
      end
      if fcallback then
        fcallback()
      end
    end
  end, nil, nil, true, true)
end

function WeaponSkin_HelperModule:ReqWeaponSaveWeaponAttr(trough, weapon_id, callBack)
  local url = g_http_common .. "miniw/business?"
  local paramStr, md5 = http_getParamMD5({
    act = "save_weapon_attr",
    trough = trough,
    weapon_id = weapon_id
  })
  url = table.concat({
    url,
    paramStr,
    "&md5=",
    md5
  })
  ns_http.func.rpc(url, function(respData)
    if respData and respData.ret == 0 then
      self:RefreshWeaponSkinQualityInfo(respData.data.proficiency)
      self:RefreshWeaponSkinWashingInfo(respData.data)
      if ClientCurGame and ClientCurGame:isInGame() and CurWorld and CurWorld:isRemoteMode() then
        SandboxLuaMsg.sendToHost("PB_USER_WEAPONSKIN_WASHINFO_CH", {
          uin = AccountManager:getUin()
        })
      end
      if callBack then
        callBack()
      end
    else
      print("WeaponSkin_HelperModule ReqWeaponSaveWeaponAttr errCode:", respData and respData.ret or 9999)
      if respData then
        ShowGameTipsWithoutFilter(respData.msg)
      end
    end
  end, nil, nil, true, true)
end

function WeaponSkin_HelperModule:RefreshWeaponSkinQualityInfo(data)
  self.skinProficiency = {}
  self.skinProficiency = data
end

function WeaponSkin_HelperModule:RefreshWeaponSkinWashingInfo(data)
  self.skinWashingInfo = {}
  self.skinWashingInfo = data
end

function WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  return self.skinProficiency
end

function WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  return self.skinWashingInfo
end

function WeaponSkin_HelperModule:GetWeaponSkinWashData(uin, skinID)
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  if uin ~= AccountManager:getUin() then
    skinWashingInfo = GetInst("WeaponSkin_Data"):GetUserSkinWashData(uin)
  end
  if skinWashingInfo and skinWashingInfo.data and skinID then
    return skinWashingInfo.data[skinID]
  else
    return nil
  end
end

function WeaponSkin_HelperModule:GetWeaponSkinWashDataItemByType(uin, skinID, attr_type)
  if not self:IsDevAttrAddSwitchOpen() then
    return nil
  end
  local skinWashings = self:GetWeaponSkinWashData(uin, skinID)
  if skinWashings then
    for i, v in pairs(skinWashings) do
      if v.attr_type == attr_type then
        return v
      end
    end
  end
end
