local NewPlayerCenterMiniShowModel = Class("NewPlayerCenterMiniShowModel", ClassList.UIBaseModel)

function NewPlayerCenterMiniShowModel:Create(param)
  return ClassList.NewPlayerCenterMiniShowModel.new(param)
end

function NewPlayerCenterMiniShowModel:Init()
  self.data.curSelectTabID = self.define.tabDefines.DressUp
  self.data.curSelectID = nil
  self.data.skinListData = {}
  for _, value in pairs(self.define.tabDefines) do
    self.data.skinListData[value] = {}
  end
  self.data.rideHorseTagList = {}
  self.data.rotateAngle = 0
  self.data.horsePreId = 0
  self.data.horsePreLev = 0
  self.data.curCustomShowData = {}
  self.data.permission = 2
end

function NewPlayerCenterMiniShowModel:SetPermissionData(permission)
  self.data.permission = permission or 2
end

function NewPlayerCenterMiniShowModel:GetPermissionData()
  return self.data.permission
end

function NewPlayerCenterMiniShowModel:SetCurSelectTabID(ID)
  self.data.curSelectTabID = ID or self.define.tabDefines.DressUp
end

function NewPlayerCenterMiniShowModel:GetCurSelectTabID()
  return self.data.curSelectTabID
end

function NewPlayerCenterMiniShowModel:SetCurSelectID(ID)
  self.data.curSelectID = ID
end

function NewPlayerCenterMiniShowModel:GetCurSelectID()
  return self.data.curSelectID
end

function NewPlayerCenterMiniShowModel:GetCurSelectTabData()
  return self.data.skinListData[self.data.curSelectTabID]
end

function NewPlayerCenterMiniShowModel:SetCurSelectTabData(datas)
  datas = datas or {}
  self.data.skinListData[self.data.curSelectTabID] = datas
end

function NewPlayerCenterMiniShowModel:LoadRideHorseTagList()
  self.data.rideHorseTagList = {}
  local int_version = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  if ns_version.rider_setting and next(ns_version.rider_setting) then
    for i = 1, #ns_version.rider_setting do
      local version_tabel = ns_version.rider_setting[i]
      local int_version_tag = GetClientInfo():clientVersionFromStr(version_tabel.version_tag)
      if int_version >= int_version_tag then
        table.insert(self.data.rideHorseTagList, version_tabel)
      end
    end
  end
end

function NewPlayerCenterMiniShowModel:GetRideHorseTagList()
  return self.data.rideHorseTagList
end

function NewPlayerCenterMiniShowModel:IsInSaleWeapon(weaponDef)
  local BeginTime = weaponDef.BeginTime or 0
  local EndTime = weaponDef.EndTime and weaponDef.EndTime ~= 0 and weaponDef.EndTime or math.huge
  local curTime = AccountManager:getSvrTime()
  if BeginTime > curTime or EndTime < curTime then
    return false
  end
  return true
end

function NewPlayerCenterMiniShowModel:IsInCloseEnv(CloseEnv)
  local env = GetIWorldConfig() and GetIWorldConfig().getGameData and GetIWorldConfig():getGameData("game_env") or 0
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

function NewPlayerCenterMiniShowModel:IsOpenMinVersion(version_min)
  if type(version_min) == "string" and version_min ~= "" then
    local version_min_ = GetClientInfo():clientVersionFromStr(version_min)
    local version_now_ = GetClientInfo():GetClientVersion()
    if version_min_ > version_now_ then
      return false
    end
  end
  return true
end

function NewPlayerCenterMiniShowModel:OrganizeSkinWeaponDefs()
  self.data.weaponDefs = {}
  if next(ns_shop_forever_weaponskin_config) then
    for key, value in pairs(ns_shop_forever_weaponskin_config) do
      if self:IsInSaleWeapon(value) and self:IsOpenMinVersion(value.CltVersion) and self:IsInCloseEnv(value.CloseEnv) then
        table.insert(self.data.weaponDefs, value)
      end
    end
  end
end

function NewPlayerCenterMiniShowModel:TestData()
  local function isPass(listType, skinDef)
    local flag = false
    
    if listType == self.define.tabDefines.DressUp then
      flag = true
    elseif listType == self.define.tabDefines.Custom then
      local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
      if skinTime == 0 then
        flag = true
      end
    elseif listType == self.define.tabDefines.Mount then
      local skinTime = AccountManager:getAccountData():getSkinTime(skinDef.ID)
      if skinTime ~= 0 then
        flag = true
      end
    end
    return flag
  end
  
  local function add(listType, skinDef, curIndex, maxIndex)
    local isFull = false
    if isPass(listType, skinDef) then
      if #self.aRowSkinDefs < self.define.skinRowMaxNum then
        table.insert(self.aRowSkinDefs, skinDef)
      elseif #self.aRowSkinDefs == self.define.skinRowMaxNum then
        table.insert(self.data.skinListData[listType], self.aRowSkinDefs)
        self.aRowSkinDefs = {}
        table.insert(self.aRowSkinDefs, skinDef)
      end
    end
    if curIndex == maxIndex and #self.aRowSkinDefs > 0 then
      table.insert(self.data.skinListData[listType], self.aRowSkinDefs)
      self.aRowSkinDefs = {}
    end
  end
  
  local function organize(listType)
    if listType ~= self.define.tabDefines.Custom then
      local skinTags = GetInst("ShopConfig"):GetCfgByKey("skinTags")
      print("skinTags", skinTags)
      for i = 1, #skinTags do
        local aSkinTag = skinTags[i]
        local addCount = 0
        local curCount = 0
        for j = 1, #aSkinTag.id do
          local skinDef = GetInst("ShopDataManager"):GetSkinDefById(aSkinTag.id[j])
          print("skinDef", skinDef)
          if skinDef then
            addCount = addCount + 1
          end
        end
        if 0 < addCount then
          table.insert(self.data.skinListData[listType], aSkinTag.title)
        end
        self.aRowSkinDefs = {}
        for j = 1, #aSkinTag.id do
          local skinDef = GetInst("ShopDataManager"):GetSkinDefById(aSkinTag.id[j])
          if skinDef then
            curCount = curCount + 1
            add(listType, skinDef, curCount, addCount)
          end
        end
      end
    else
      self.aRowSkinDefs = {}
      local skinDefs = GetInst("ShopDataManager"):GetSkinDefs()
      print("skinDefs", skinDefs)
      for i = 1, #skinDefs do
        local skinDef = skinDefs[i]
        add(listType, skinDef, i, #skinDefs)
      end
    end
  end
  
  organize(self.define.tabDefines.DressUp)
  organize(self.define.tabDefines.Custom)
  
  local function GetOneBaseHorse(t_BaseHorse, id)
    for i = 1, #t_BaseHorse do
      if t_BaseHorse[i].ID == id then
        return t_BaseHorse[i]
      end
    end
    return nil
  end
  
  local num = DefMgr:getStoreHorseNum()
  local rowDatas = {}
  for i = 1, num do
    local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
    if storeHorseDef and storeHorseDef.Show ~= 1 then
      table.insert(rowDatas, storeHorseDef.BaseHorseID)
      if #rowDatas == self.define.mountRowMaxNum or i == num then
        table.insert(self.data.skinListData[self.define.tabDefines.Mount], rowDatas)
        rowDatas = {}
      end
    end
  end
  local srcSkinPartDefs = GetInst("ShopDataManager"):GetSkinPartDefs()
  print("srcSkinPartDefs", srcSkinPartDefs)
  local tempatas = {}
  local num = #srcSkinPartDefs
  for i = 1, num do
    table.insert(tempatas, srcSkinPartDefs[i])
    if #tempatas == self.define.customRowMaxNum or i == num then
      table.insert(self.data.skinListData[self.define.tabDefines.Custom], tempatas)
      tempatas = {}
    end
  end
  local weaponSkinData = GetInst("ShopDataManager"):GetAllWeaponSkinData()
  local skinWeaponTypeDefs = self.data.weaponDefs
  local ownerWeaponSkinDef = {}
  for k1, v1 in pairs(weaponSkinData) do
    for k2, v2 in pairs(skinWeaponTypeDefs) do
      if v2.SkinID == k1 then
        table.insert(ownerWeaponSkinDef, v2)
      end
    end
  end
  local tempatas = {}
  local num = #ownerWeaponSkinDef
  for i = 1, num do
    table.insert(tempatas, ownerWeaponSkinDef[i])
    if #tempatas == self.define.weaponRowMaxNum or i == num then
      table.insert(self.data.skinListData[self.define.tabDefines.Weapon], tempatas)
      tempatas = {}
    end
  end
  print("self.data.skinListData", self.data.skinListData)
end

function NewPlayerCenterMiniShowModel:SetCurTipRoleViewRotate(rotate)
  self.data.rotateAngle = rotate or 0
end

function NewPlayerCenterMiniShowModel:GetCurTipRoleViewRotate()
  return self.data.rotateAngle
end

function NewPlayerCenterMiniShowModel:SetPreHorseIdAndLev(id, lv)
  self.data.horsePreId = id or 1
  self.data.horsePreLev = lv or 1
end

function NewPlayerCenterMiniShowModel:GetPreHorseIdAndLev()
  return self.data.horsePreId, self.data.horsePreLev
end

function NewPlayerCenterMiniShowModel:SetCurCustomShowData(data)
  self.data.curCustomShowData = {}
  local groupDatas = {}
  if data.skin then
    for key, value in pairs(data.skin) do
      groupDatas[#groupDatas + 1] = value
      if #groupDatas == self.define.customRowMaxNum then
        self.data.curCustomShowData[#self.data.curCustomShowData + 1] = groupDatas
        groupDatas = {}
      end
    end
  end
  if next(groupDatas) then
    self.data.curCustomShowData[#self.data.curCustomShowData + 1] = groupDatas
  end
end

function NewPlayerCenterMiniShowModel:GetCurCustomShowData()
  return self.data.curCustomShowData
end

function NewPlayerCenterMiniShowModel:ParseDatas(datas, rowNum, title, bOther)
  local TempDatas = {}
  local skinDef
  local num = 0
  if title then
    local skinTags = GetInst("ShopConfig"):GetCfgByKey("skinTags")
    print("skinTags", skinTags)
    local totalGroups = {}
    local totalGroupsNum = 0
    local groups = {}
    local aSkinTag
    for i = 1, #skinTags do
      aSkinTag = skinTags[i]
      totalGroups = {}
      for j = 1, #datas do
        for k = 1, #aSkinTag.id do
          if datas[j].SkinID == aSkinTag.id[k] then
            skinDef = GetInst("ShopDataManager"):GetSkinDefById(datas[j].SkinID)
            if skinDef then
              if skinDef.ShowType then
                if skinDef.ShowType == 0 then
                  totalGroups[#totalGroups + 1] = skinDef
                end
              else
                totalGroups[#totalGroups + 1] = skinDef
              end
            end
          end
        end
      end
      totalGroupsNum = #totalGroups
      if 0 < totalGroupsNum then
        TempDatas[#TempDatas + 1] = aSkinTag.title
        groups = {}
        num = 0
        for index = 1, totalGroupsNum do
          if rowNum > num then
            groups[#groups + 1] = totalGroups[index]
          end
          num = num + 1
          if num == rowNum or index == totalGroupsNum then
            num = 0
            TempDatas[#TempDatas + 1] = groups
            groups = {}
          end
        end
      end
    end
  else
    print("custom datas", datas)
    local groupDatas = {}
    local skinDatas = {}
    local seatType = 0
    local shopMgr = GetInst("ShopDataManager")
    for key, value in pairs(datas) do
      skinDatas = {}
      local seatID = tonumber(key)
      if value.skin and seatID then
        local seatType = GetInst("ShopDataManager"):GetSeatTypeById(seatID)
        local uploadState = GetInst("ShopService"):GetARTextureState(self:GetIncomingParam().uin, seatID)
        if seatType == self.define.seatType.ar and uploadState == 2 then
        else
          for k, v in pairs(value.skin) do
            if not shopMgr:IsBasePart(v.ModelID) and (shopMgr:GetSkinPartIsPassLimitTime(v.ModelID) == 0 or bOther) then
              skinDatas[k] = v
            end
          end
          if rowNum > num then
            groupDatas[#groupDatas + 1] = {
              ID = tonumber(key),
              name = value.name,
              scale = value.scale,
              skin = skinDatas,
              texture = value.texture
            }
          end
          num = num + 1
          if num == rowNum then
            num = 0
            TempDatas[#TempDatas + 1] = groupDatas
            groupDatas = {}
          end
        end
      end
    end
    if next(groupDatas) then
      TempDatas[#TempDatas + 1] = groupDatas
    end
  end
  print("ParseDatas TempDatas", TempDatas)
  return TempDatas
end

function NewPlayerCenterMiniShowModel:ParseDressData(datas)
  local dressDatas = self:ParseDatas(datas, self.define.skinRowMaxNum, true)
  return dressDatas
end

function NewPlayerCenterMiniShowModel:ParseCustomData(datas, bOther)
  local customDatas = self:ParseDatas(datas, self.define.skinRowMaxNum, false, bOther)
  return customDatas
end

function NewPlayerCenterMiniShowModel:IsRealHorse(horseID, curLv)
  local isReal = false
  local realHorseId = horseID + curLv
  local horseDef = DefMgr:getHorseDef(realHorseId)
  if horseDef and horseDef.HorseType == 3 then
    isReal = true
  end
  return isReal
end

function NewPlayerCenterMiniShowModel:ParseHorseData(datas)
  local horseDatas = {}
  local totalNum = #datas
  local bRealHorse = false
  local idx = 1
  for index = 1, #datas do
    bRealHorse = self:IsRealHorse(datas[index].RiderID, datas[index].RiderLevel)
    if bRealHorse then
      local row = math.ceil(idx / self.define.mountRowMaxNum)
      horseDatas[row] = horseDatas[row] or {}
      table.insert(horseDatas[row], datas[index].RiderID)
      idx = idx + 1
    end
  end
  return horseDatas
end

function NewPlayerCenterMiniShowModel:ParseWeaponData(datas)
  self:OrganizeSkinWeaponDefs()
  local weaponDatas = {}
  local owneWeaponSkinData = datas.data.package or {}
  local skinWeaponTypeDefs = self.data.weaponDefs
  local ownerWeaponSkinDef = {}
  for k1, v1 in pairs(owneWeaponSkinData) do
    for k2, v2 in pairs(skinWeaponTypeDefs) do
      if v2.SkinID == k1 then
        table.insert(ownerWeaponSkinDef, v2)
      end
    end
  end
  table.sort(ownerWeaponSkinDef, function(a, b)
    return a.SkinID > b.SkinID
  end)
  local tempatas = {}
  local num = #ownerWeaponSkinDef
  for i = 1, num do
    table.insert(tempatas, ownerWeaponSkinDef[i])
    if #tempatas == self.define.weaponRowMaxNum or i == num then
      table.insert(weaponDatas, tempatas)
      tempatas = {}
    end
  end
  return weaponDatas
end

function NewPlayerCenterMiniShowModel:FindData(tabType, id)
  local datas = {}
  local cfgs = self.data.skinListData[tabType]
  if cfgs then
    for index = 1, #cfgs do
      if type(cfgs[index]) == "table" then
        for i = 1, #cfgs[index] do
          if cfgs[index][i].ID == id then
            datas = cfgs[index][i]
            break
          end
        end
      end
    end
  end
  return datas
end

function NewPlayerCenterMiniShowModel:CheckOwedDreess(dressId)
  if self:GetIncomingParam().uin == AccountManager:getUin() then
    return true
  end
  return AccountManager:skin_has(dressId)
end

function NewPlayerCenterMiniShowModel:CheckOwedHorse(horseId, level)
  if self:GetIncomingParam().uin == AccountManager:getUin() then
    return true
  end
  local riderInfo = AccountManager:getAccountData():getHorseLevel_all(horseId)
  if riderInfo and next(riderInfo) and riderInfo[1].ExpireTime and riderInfo[1].ExpireTime == 0 then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    return level ~= -1
  end
  return false
end

function NewPlayerCenterMiniShowModel:CheckOwnedWeapon(weaponId)
  local owned = false
  if self:GetIncomingParam().uin == AccountManager:getUin() then
    owned = true
    return owned
  end
  local weaponSkinData = GetInst("ShopDataManager"):GetAllWeaponSkinData()
  local skinWeaponTypeDefs = self.data.weaponDefs
  local ownerWeaponSkinDef = {}
  for k1, v1 in pairs(weaponSkinData) do
    for k2, v2 in pairs(skinWeaponTypeDefs) do
      if v2.SkinID == k1 and weaponId == k1 then
        owned = true
        break
      end
    end
  end
  return owned
end

function NewPlayerCenterMiniShowModel:GetPreWeaponDef(SkinID)
  local datas = {}
  local cfgs = self.data.skinListData[self.define.tabDefines.Weapon]
  if cfgs then
    for index = 1, #cfgs do
      if type(cfgs[index]) == "table" then
        for i = 1, #cfgs[index] do
          if cfgs[index][i].SkinID == SkinID then
            datas = cfgs[index][i]
            break
          end
        end
      end
    end
  end
  return datas
end
