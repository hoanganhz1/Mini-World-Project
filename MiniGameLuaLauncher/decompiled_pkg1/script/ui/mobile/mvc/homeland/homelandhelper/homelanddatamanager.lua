local HomeLandDataManager = Class("HomeLandDataManager")
local instance

function HomeLandDataManager:GetInst()
  if instance == nil then
    instance = ClassList.HomeLandDataManager.instance()
  end
  return instance
end

function HomeLandDataManager:Init()
  self.data = {}
  self.define = {}
  self.firstEntry = false
  self.data.CurVisiteHomeMapUin = nil
  self.data.CurVisiteHomeMapData = nil
  self.data.CurVisiteHomePetData = {}
  self.data.CurVisiteHomePetGridCount = 0
  self.data.CurFriendPetdata = {}
  self.data.MasterHomeMapData = nil
  self.data.OthersProfile = {}
  self.define.backpackType = {CreateType = 1, PlayType = 2}
  self.data.backpackData = {}
  self.data.backpackData[self.define.backpackType.CreateType] = {}
  self.data.backpackData[self.define.backpackType.PlayType] = {}
  self.data.backpackDataCaches = {}
  self.data.backpackDataCaches[self.define.backpackType.CreateType] = {}
  self.data.backpackDataCaches[self.define.backpackType.PlayType] = {}
  self.data.backpackDataForShow = {}
  self.data.backpackDataForShow[self.define.backpackType.CreateType] = {}
  self.data.backpackDataForShow[self.define.backpackType.PlayType] = {}
  self.data.friendCreateBagData = {}
  self.data.nextRankInfo = {}
  self.data.CurrentRankInfo = {}
  self.data.allPetdata = {}
  self.data.curPetdata = {}
  self.data.curTrainPetdata = {}
  self.data.petGridCount = 0
  self.data.prizeNotices = {}
  self.data.petExploreAwardData = {}
  self.data.traverseBlockCaches = {}
  self.data.exploreMapData = {}
  self.data.exploreMapPastState = {}
  self.data.exploreMilePointReach = {}
  self.data.exploreMilePointData = {}
  self.data.isNeedReportMainUIEvent = true
  self.data.DefinitionServerSwitch = true
  self.data.HomeLandServerLua = {
    HomeItemDef = {},
    HomeCropsSeedDef = {}
  }
end

function HomeLandDataManager:InitData()
end

function HomeLandDataManager:SetMasterHomeMapData(dataInfo)
  self.data.MasterHomeMapData = dataInfo
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.other and self.data.MasterHomeMapData.comm_data.other.businessman then
    self.data.MasterHomeMapData.comm_data.other.businessman.getTime = AccountManager:getSvrTime()
  end
end

function HomeLandDataManager:GetMasterHomeMapData()
  return self.data.MasterHomeMapData
end

function HomeLandDataManager:setFirstEntry(isfirst)
  self.firstEntry = isfirst
end

function HomeLandDataManager:ResetMasterHomeMapData()
  self.data.MasterHomeMapData = nil
end

function HomeLandDataManager:IsFirstEntryHomeLand()
  print("IsFirstEntryHomeLandIsFirstEntryHomeLand", self.data.MasterHomeMapData)
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
    return self.data.MasterHomeMapData.comm_data.attribute.create_manor_time == 0
  end
  return false
end

function HomeLandDataManager:SetFirstEntryGiftToShortcut()
  if not CurWorld or CurWorld:isGameMakerMode() then
    return
  end
  if self.firstEntry and manor_config.manor_server and manor_config.manor_server.gift then
    local t_gift = manor_config.manor_server.gift
    for i = 1, #t_gift do
      self:UpdateShortcutsByItemID(t_gift[i].id)
    end
    self.firstEntry = false
  end
end

function HomeLandDataManager:GetMasterHomeLevel()
  if self.data.MasterHomeMapData then
    if self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
      return self.data.MasterHomeMapData.comm_data.attribute.level
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:SetMasterHomeLevel(level)
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
    self.data.MasterHomeMapData.comm_data.attribute.level = level
  end
end

function HomeLandDataManager:GetMasterHomeExp()
  if self.data.MasterHomeMapData then
    if self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
      return self.data.MasterHomeMapData.comm_data.attribute.exp
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:SetMasterHomeExp(exp)
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
    self.data.MasterHomeMapData.comm_data.attribute.exp = exp
  end
end

function HomeLandDataManager:GetMasterHomeCoin()
  if self.data.MasterHomeMapData then
    if self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
      return self.data.MasterHomeMapData.comm_data.attribute.manorcoin
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:SetMasterHomeCoin(num)
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.attribute then
    self.data.MasterHomeMapData.comm_data.attribute.manorcoin = num
  end
end

function HomeLandDataManager:GetMasterOnLineAccess()
  if self.data.MasterHomeMapData then
    if self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.operation then
      return self.data.MasterHomeMapData.comm_data.operation.online_access
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:SetMasterOnLineAccess(typ, pw)
  if self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.operation then
    self.data.MasterHomeMapData.comm_data.operation.online_access = typ
  end
end

function HomeLandDataManager:SetCurVisiteHomeMapUin(uin)
  self.data.CurVisiteHomeMapUin = uin
end

function HomeLandDataManager:GetCurVisiteHomeMapUin()
  return self.data.CurVisiteHomeMapUin
end

function HomeLandDataManager:SetCurVisiteHomeMapData(dataInfo)
  self.data.CurVisiteHomeMapData = dataInfo
  if self.data.CurVisiteHomeMapData and self.data.CurVisiteHomeMapData.comm_data and self.data.CurVisiteHomeMapData.comm_data.other and self.data.CurVisiteHomeMapData.comm_data.other.businessman then
    self.data.CurVisiteHomeMapData.comm_data.other.businessman.getTime = AccountManager:getSvrTime()
  end
end

function HomeLandDataManager:GetCurVisiteHomeMapData()
  return self.data.CurVisiteHomeMapData
end

function HomeLandDataManager:GetFriendHomeExp()
  if self.data.CurVisiteHomeMapData then
    if self.data.CurVisiteHomeMapData.comm_data then
      return self.data.CurVisiteHomeMapData.comm_data.attribute.exp
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:GetFriendHomeLevel()
  if self.data.CurVisiteHomeMapData then
    if self.data.CurVisiteHomeMapData.comm_data then
      return self.data.CurVisiteHomeMapData.comm_data.attribute.level
    end
    return 0
  end
  return 0
end

function HomeLandDataManager:SaveOthersProfile(uin, profileData)
  if uin and 0 < uin and tostring(uin) and profileData and not self.data.OthersProfile[tostring(uin)] then
    self.data.OthersProfile[tostring(uin)] = profileData
  end
end

function HomeLandDataManager:GetProfileByUin(uin, callback, cell)
  if uin and 0 < uin and tostring(uin) then
    local t_exhibition = _G.t_exhibition
    if t_exhibition.self_data_dirty and uin == AccountManager:getUin() then
      self.data.OthersProfile[tostring(uin)] = nil
    end
    if self.data.OthersProfile[tostring(uin)] == nil then
      threadpool:work(function()
        t_exhibition:GetPlayerProfileByUin(uin, function(ret)
          if ret and ret.ret == 0 then
            local t_exhibition = _G.t_exhibition
            t_exhibition.uin = uin
            t_exhibition.setRetToPool(ret)
            if ret.profile then
              self.data.OthersProfile[tostring(uin)] = ret.profile
              if callback then
                callback(cell, uin, ret.profile)
              end
            end
          end
        end)
      end)
      return
    end
    if callback then
      callback(cell, uin, self.data.OthersProfile[tostring(uin)])
      return
    else
      return self.data.OthersProfile[tostring(uin)]
    end
  end
  return nil
end

function HomeLandDataManager:GetCurVisiteHomeMapUinProfile()
  local friendUin = self:GetCurVisiteHomeMapUin()
  if type(friendUin) == "number" and 0 < friendUin then
    return self:GetProfileByUin(friendUin)
  end
  return nil
end

function HomeLandDataManager:GetBusinessManInfo()
  if not IsMyHomeMap() then
    if self.data.CurVisiteHomeMapData and self.data.CurVisiteHomeMapData.comm_data and self.data.CurVisiteHomeMapData.comm_data.other then
      return self.data.CurVisiteHomeMapData.comm_data.other.businessman
    end
  elseif self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.other then
    return self.data.MasterHomeMapData.comm_data.other.businessman
  end
end

function HomeLandDataManager:UpdateBusinessManInfo(businessManInfo)
  if not IsMyHomeMap() then
    if self.data.CurVisiteHomeMapData and self.data.CurVisiteHomeMapData.comm_data and self.data.CurVisiteHomeMapData.comm_data.other then
      self.data.CurVisiteHomeMapData.comm_data.other.businessman = businessManInfo
    end
  elseif self.data.MasterHomeMapData and self.data.MasterHomeMapData.comm_data and self.data.MasterHomeMapData.comm_data.other then
    self.data.MasterHomeMapData.comm_data.other.businessman = businessManInfo
  end
end

function HomeLandDataManager:GetFarmData()
  if not IsMyHomeMap() and self.data.CurVisiteHomeMapData then
    return self.data.CurVisiteHomeMapData.farm_data
  end
  if self.data.MasterHomeMapData then
    return self.data.MasterHomeMapData.farm_data
  end
end

function HomeLandDataManager:AddExtInfoIntoCreateBagData(data)
  local retData = data
  retData.num = math.floor(retData.num)
  retData.id = tonumber(data.id)
  retData.item_id = retData.id
  retData.goods_num = retData.num
  retData.goods_id = retData.sid
  retData.goods_sub = retData.secondtab
  return retData
end

function HomeLandDataManager:PackCreateBagData(itemId, num, sid, expiry_time)
  local data = {}
  if not itemId then
    return data
  end
  itemId = tonumber(itemId)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    print("PackCreateBagData \232\161\168\230\160\188\229\135\186\233\148\153 homeItemDef itemId = " .. tostring(itemId))
    return data
  end
  data.id = itemId
  data.num = num or 0
  data.secondtab = homeItemDef.ItemType
  data.sid = sid or 0
  data.expiry_time = expiry_time or -1
  return self:AddExtInfoIntoCreateBagData(data)
end

function HomeLandDataManager:AddExtInfoIntoPlayBagData(data)
  local retData = data
  retData.goods_num = math.floor(retData.goods_num)
  retData.item_id = tonumber(data.item_id)
  retData.id = retData.item_id
  retData.num = retData.goods_num
  retData.sid = retData.goods_id
  retData.secondtab = retData.goods_sub
  return retData
end

function HomeLandDataManager:PackPlayBagData(itemId, num, goods_id, owner_uin, quality, extend)
  local data = {}
  if not itemId then
    return data
  end
  itemId = tonumber(itemId)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    print("PackPlayBagData \232\161\168\230\160\188\229\135\186\233\148\153 homeItemDef itemId = " .. tostring(itemId))
    return data
  end
  data.owner_uin = owner_uin or 0
  data.goods_id = goods_id or 0
  data.item_id = itemId
  data.goods_class = 0
  data.goods_sub = homeItemDef.ItemType
  data.goods_num = num or 0
  data.goods_quality = quality or 0
  data.goods_extend = extend or {}
  return self:AddExtInfoIntoPlayBagData(data)
end

function HomeLandDataManager:GetItemBigTypeByItemId(itemId)
  if not itemId then
    return 0
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    print("\232\161\168\230\160\188\230\149\176\230\141\174\229\135\186\233\148\153\228\186\134 homeItemDef itemId = " .. tostring(itemId))
    return 0
  end
  return homeItemDef.ItemType - math.mod(homeItemDef.ItemType, 1000)
end

function HomeLandDataManager:GetBackpackTypeInByItemId(itemId)
  local bigType = self:GetItemBigTypeByItemId(itemId)
  if bigType == 1000 or bigType == 2000 then
    return self.define.backpackType.CreateType
  end
  return self.define.backpackType.PlayType
end

function HomeLandDataManager:GetBackpackTypeInBySubType(subType)
  local bigType = subType - math.mod(subType, 1000)
  if bigType == 1000 or bigType == 2000 then
    return self.define.backpackType.CreateType
  end
  return self.define.backpackType.PlayType
end

function HomeLandDataManager:GetBackpackItemData(itemId, inCaches)
  local function doGetBackpackItemData(data)
    if not itemId then
      return {}
    end
    local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
    if not homeItemDef then
      print("\232\161\168\230\160\188\230\149\176\230\141\174\229\135\186\233\148\153\228\186\134 homeItemDef itemId = " .. tostring(itemId))
      return {}
    end
    local backpackType = self:GetBackpackTypeInByItemId(itemId)
    if not data[backpackType] then
      return {}
    end
    local subTypeDatas = data[backpackType][homeItemDef.ItemType]
    if not subTypeDatas or not next(subTypeDatas) then
      return {}
    end
    return subTypeDatas[itemId] or {}
  end
  
  if inCaches then
    return doGetBackpackItemData(self.data.backpackDataCaches)
  end
  return doGetBackpackItemData(self.data.backpackData)
end

function HomeLandDataManager:GetBackpackItemByItemIdAndSid(itemId, itemSid, inCaches)
  local itemList = self:GetBackpackItemData(itemId, inCaches)
  local sid = ""
  for k, v in pairs(itemList or {}) do
    sid = v.sid or v.goods_id
    if sid == itemSid then
      return v
    end
  end
  return {}
end

function HomeLandDataManager:GetBackpackItemCanUseNumById(itemId)
  local functionIdCfg = GetInst("HomeLandConfig").define.functionIdCfg
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfg.UnLimitUse)
  if isUnlimit then
    return 1
  end
  if GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfg.Unlock) and not isItemUnlockByItemId(itemId) then
    return 0
  end
  return self:GetBackpackItemTotalNum(itemId)
end

function HomeLandDataManager:GetBackpackItemTotalNum(itemId, inCaches)
  local itemList = self:GetBackpackItemData(itemId, inCaches)
  local totalNum = 0
  for k, v in pairs(itemList or {}) do
    if v.num then
      totalNum = totalNum + v.num
    elseif v.goods_num then
      totalNum = totalNum + v.goods_num
    end
  end
  return totalNum
end

function HomeLandDataManager:GetBackpackCostList(itemId, num, inCaches)
  local itemList = self:GetBackpackItemData(itemId, inCaches)
  local costItemList = {}
  local costNum = num
  local ok = true
  for k, v in pairs(itemList or {}) do
    local tmpNum = v.num or v.goods_num
    if tmpNum and costNum <= tmpNum then
      if v.num then
        table.insert(costItemList, {
          sid = v.sid,
          itemid = itemId,
          num = costNum
        })
      elseif v.goods_num then
        table.insert(costItemList, {
          sid = v.goods_id,
          itemid = itemId,
          num = costNum
        })
      end
      costNum = 0
      break
    elseif v.num then
      table.insert(costItemList, {
        sid = v.sid,
        itemid = itemId,
        num = v.num
      })
      costNum = costNum - v.num
    elseif v.goods_num then
      table.insert(costItemList, {
        sid = v.goods_id,
        itemid = itemId,
        num = v.goods_num
      })
      costNum = costNum - v.goods_num
    end
  end
  if 0 < costNum then
    ok = false
  end
  return ok, costItemList, costNum
end

function HomeLandDataManager:CleanAllBackpackCacheData()
  self.data.backpackData = {}
  self.data.backpackData[self.define.backpackType.CreateType] = {}
  self.data.backpackData[self.define.backpackType.PlayType] = {}
  self.data.backpackDataCaches = {}
  self.data.backpackDataCaches[self.define.backpackType.CreateType] = {}
  self.data.backpackDataCaches[self.define.backpackType.PlayType] = {}
  self.data.backpackDataForShow = {}
  self.data.backpackDataForShow[self.define.backpackType.CreateType] = {}
  self.data.backpackDataForShow[self.define.backpackType.PlayType] = {}
end

function HomeLandDataManager:ResetAllBackpackDataFromCache()
  self.data.backpackData = deep_copy_table(self.data.backpackDataCaches)
end

function HomeLandDataManager:SetBackpackTypeDatas(backpackType, subTypeIdList, datas)
  if backpackType == self.define.backpackType.CreateType then
    self:SetCreateBagDatas(backpackType, subTypeIdList, datas)
  elseif backpackType == self.define.backpackType.PlayType then
    self:SetPlayBagDatas(backpackType, subTypeIdList, datas)
  end
end

function HomeLandDataManager:SetCreateBagDatas(backpackType, subTypeIdList, tdatas)
  local function doSetCreateBagDatas(destBag, updateBackpackShow)
    local datas = deep_copy_table(tdatas or {})
    
    if not subTypeIdList or not next(subTypeIdList) then
      destBag[backpackType] = {}
      if updateBackpackShow then
        self.data.backpackDataForShow[backpackType] = {}
      end
      for k, v in pairs(datas or {}) do
        for kk, vv in pairs(v) do
          local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", tonumber(vv.id))
          if homeItemDef then
            destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
            destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)] or {}
            local extData = self:AddExtInfoIntoCreateBagData(vv)
            table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)], extData)
            if updateBackpackShow and homeItemDef.UiType and homeItemDef.UiType ~= "" then
              local UiType = string.split(homeItemDef.UiType or "", "|")
              for _, st in pairs(UiType) do
                st = tonumber(st)
                self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
                self.data.backpackDataForShow[backpackType][st][tonumber(vv.id)] = self.data.backpackDataForShow[backpackType][st][tonumber(vv.id)] or {}
                table.insert(self.data.backpackDataForShow[backpackType][st][tonumber(vv.id)], deep_copy_table(extData))
              end
            end
          end
        end
      end
    else
      destBag[backpackType] = destBag[backpackType] or {}
      if updateBackpackShow then
      end
      for k, v in pairs(subTypeIdList or {}) do
        if math.mod(v, 1000) == 0 then
          for kk, _ in pairs(destBag[backpackType] or {}) do
            if kk - math.mod(kk, 1000) == v then
              destBag[backpackType][kk] = nil
            end
          end
        else
          destBag[backpackType][v] = nil
        end
      end
      for k, v in pairs(datas or {}) do
        for kk, vv in pairs(v or {}) do
          local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", tonumber(vv.id))
          if homeItemDef then
            destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
            destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)] or {}
            local extData = self:AddExtInfoIntoCreateBagData(vv)
            table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(vv.id)], extData)
          end
        end
      end
    end
  end
  
  doSetCreateBagDatas(self.data.backpackDataCaches)
  doSetCreateBagDatas(self.data.backpackData, true)
end

function HomeLandDataManager:ResetCreateBagDatasForShowAfterTraverseChunkEnd()
  local backpackType = self.define.backpackType.CreateType
  local datas = deep_copy_table(self.data.backpackData[backpackType] or {})
  self.data.backpackDataForShow[backpackType] = {}
  for k, v in pairs(datas) do
    for kk, vv in pairs(v) do
      local itemId = tonumber(kk)
      local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
      if homeItemDef and homeItemDef.UiType and homeItemDef.UiType ~= "" then
        local UiType = string.split(homeItemDef.UiType or "", "|")
        for _, st in pairs(UiType) do
          st = tonumber(st)
          self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
          self.data.backpackDataForShow[backpackType][st][itemId] = deep_copy_table(vv)
        end
      end
    end
  end
end

function HomeLandDataManager:SetPlayBagDatas(backpackType, subTypeIdList, tdatas)
  local function doSetPlayBagDatas(destBag, updateBackpackShow)
    local datas = deep_copy_table(tdatas)
    
    if not subTypeIdList or not next(subTypeIdList) then
      destBag[backpackType] = {}
      if updateBackpackShow then
        self.data.backpackDataForShow[backpackType] = {}
      end
      for k, v in pairs(datas or {}) do
        for kk, vv in pairs(v) do
          local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", tonumber(vv.item_id))
          if homeItemDef then
            destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
            destBag[backpackType][homeItemDef.ItemType][tonumber(vv.item_id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(vv.item_id)] or {}
            local extData = self:AddExtInfoIntoPlayBagData(vv)
            table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(vv.item_id)], extData)
            if updateBackpackShow and homeItemDef.UiType and homeItemDef.UiType ~= "" then
              local UiType = string.split(homeItemDef.UiType or "", "|")
              for _, st in pairs(UiType) do
                st = tonumber(st)
                self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
                self.data.backpackDataForShow[backpackType][st][tonumber(vv.item_id)] = self.data.backpackDataForShow[backpackType][st][tonumber(vv.item_id)] or {}
                table.insert(self.data.backpackDataForShow[backpackType][st][tonumber(vv.item_id)], deep_copy_table(extData))
              end
            end
          end
        end
      end
    else
      destBag[backpackType] = destBag[backpackType] or {}
      if updateBackpackShow then
      end
      for k, v in pairs(subTypeIdList or {}) do
        if math.mod(v, 1000) == 0 then
          for kk, _ in pairs(destBag[backpackType] or {}) do
            if kk - math.mod(kk, 1000) == v then
              destBag[backpackType][kk] = nil
            end
          end
        else
          destBag[backpackType][v] = nil
        end
      end
      for k, v in pairs(datas or {}) do
        for kk, vv in pairs(v or {}) do
          local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", tonumber(vv.item_id))
          if homeItemDef then
            destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
            destBag[backpackType][homeItemDef.ItemType][tonumber(vv.item_id)] = destBag[backpackType][homeItemDef.ItemTypek][tonumber(vv.item_id)] or {}
            local extData = self:AddExtInfoIntoPlayBagData(vv)
            table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(vv.item_id)], extData)
          end
        end
      end
    end
  end
  
  doSetPlayBagDatas(self.data.backpackDataCaches)
  doSetPlayBagDatas(self.data.backpackData, true)
end

function HomeLandDataManager:UpdateShortcutsByItemID(itemId, notInsertShortcut)
  if not itemId or not ClientBackpack then
    return
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId, true)
  if not homeItemDef then
    return
  end
  local functionIdCfg = GetInst("HomeLandConfig").define.functionIdCfg
  local isBlueprint = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfg.Blueprint)
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(itemId, functionIdCfg.UnLimitUse)
  local index, id, hasNum
  local find = false
  local minIndex
  hasNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  for i = 1, 8 do
    index = ClientBackpack:getShortcutStartIndex() + i - 1
    id = ClientBackpack:getGridItem(index)
    if id and 0 < id then
      if id == ITEM_BLUEPRINT then
        id = ClientBackpack:getGridUserdata(index)
      end
      if id == itemId then
        if isUnlimit then
          hasNum = 1
        end
        if hasNum == 0 then
          itemId = 0
        end
        find = true
        if hasNum == 0 then
          CurMainPlayer:setItem(0, index, 0, "")
        else
          local curSid = ClientBackpack:getGridSidStr(index) or ""
          local itemList = self:GetBackpackItemData(itemId) or {}
          local doUpdate = true
          for k, v in pairs(itemList) do
            local tmpSid = v.sid or v.goods_id
            if tmpSid == curSid then
              doUpdate = false
              break
            end
          end
          if doUpdate then
            local firstItem = itemList[1] or {}
            local sid = firstItem.sid or firstItem.goods_id or ""
            CurMainPlayer:setItem(itemId, index, hasNum, sid)
          else
            CurMainPlayer:setItem(itemId, index, hasNum, curSid)
          end
        end
      end
    else
      minIndex = minIndex or index
    end
  end
  if not find and minIndex and not notInsertShortcut then
    local itemInBagType = self:GetBackpackTypeInByItemId(itemId)
    local curBagType = GetHomeLandMode()
    if curBagType ~= self.define.backpackType.PlayType and itemInBagType ~= curBagType then
      return
    end
    local itemList = self:GetBackpackItemData(itemId) or {}
    local firstItem = itemList[1] or {}
    local sid = firstItem.sid or firstItem.goods_id or ""
    if isUnlimit then
      CurMainPlayer:setItem(itemId, minIndex, 1, "")
    elseif isBlueprint then
      CurMainPlayer:setItem(itemId, minIndex, 1, sid)
    else
      CurMainPlayer:setItem(itemId, minIndex, hasNum or 1, sid)
    end
  end
end

function HomeLandDataManager:UpdateBackpackByExtractItem(data)
  if data.playing_bag_items and type(data.playing_bag_items) == "table" then
    for i = 1, #data.playing_bag_items do
      self:UpdateBackpackItemData(data.playing_bag_items[i])
    end
  end
end

function HomeLandDataManager:UpdateBackpackItemDatas(datas, notInCaches)
  for k, v in pairs(datas or {}) do
    self:UpdateBackpackItemData(v, notInCaches)
  end
end

function HomeLandDataManager:UpdateBackpackItemData(data, notInCaches)
  if not data or not next(data) then
    print("UpdateBackpackItemData \230\155\180\230\150\176\231\154\132\230\149\176\230\141\174data\228\184\186\231\169\186")
    return
  end
  local itemId = data.id or data.item_id
  local backpackType = self:GetBackpackTypeInByItemId(itemId)
  if backpackType == self.define.backpackType.CreateType then
    self:UpdateCreateBagItemData(data, notInCaches)
  elseif backpackType == self.define.backpackType.PlayType then
    self:UpdatePlayBagItemData(data, notInCaches)
  end
  local ctrl = GetInst("UIManager"):GetCtrl("HomelandBackpack")
  if ctrl and GetInst("UIManager"):GetCtrl("HomelandBackpack", "uiCtrlOpenList") then
    ctrl:SetCurDataListDirtyFlag(true)
    ctrl:SetCurBpMaterialDataDirtyFlag(true)
  end
  self:UpdateShortcutsByItemID(itemId)
end

function HomeLandDataManager:UpdateCreateBagItemData(tdata, notInCaches)
  if not tdata then
    return
  end
  local itemId = tdata.id or tdata.item_id
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return
  end
  local backpackType = self.define.backpackType.CreateType
  if homeItemDef.UiType and homeItemDef.UiType ~= "" then
    local showData = deep_copy_table(tdata)
    local UiType = string.split(homeItemDef.UiType or "", "|") or {}
    for _, st in pairs(UiType) do
      st = tonumber(st)
      self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
      self.data.backpackDataForShow[backpackType][st][tonumber(showData.id)] = self.data.backpackDataForShow[backpackType][st][tonumber(showData.id)] or {}
      local findInShow = false
      for k, v in pairs(self.data.backpackDataForShow[backpackType][st][tonumber(showData.id)]) do
        if v.sid == showData.sid then
          v.num = v.num + showData.num
          self.data.backpackDataForShow[backpackType][st][tonumber(showData.id)][k] = self:AddExtInfoIntoCreateBagData(v)
          findInShow = true
          break
        end
      end
      if not findInShow then
        local extData = deep_copy_table(self:AddExtInfoIntoCreateBagData(showData))
        table.insert(self.data.backpackDataForShow[backpackType][st][tonumber(showData.id)], extData)
      end
    end
  end
  
  local function doUpdateCreateBagItemData(destBag)
    local data = deep_copy_table(tdata)
    destBag[backpackType] = destBag[backpackType] or {}
    local find = false
    destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
    destBag[backpackType][homeItemDef.ItemType][tonumber(data.id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(data.id)] or {}
    for k, v in pairs(destBag[backpackType][homeItemDef.ItemType][tonumber(data.id)]) do
      if v.sid == data.sid then
        v.num = v.num + data.num
        destBag[backpackType][homeItemDef.ItemType][tonumber(data.id)][k] = self:AddExtInfoIntoCreateBagData(v)
        find = true
        break
      end
    end
    if not find then
      local extData = self:AddExtInfoIntoCreateBagData(data)
      table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(data.id)], extData)
    end
  end
  
  if notInCaches then
    doUpdateCreateBagItemData(self.data.backpackData)
    return
  end
  doUpdateCreateBagItemData(self.data.backpackData)
  doUpdateCreateBagItemData(self.data.backpackDataCaches)
end

function HomeLandDataManager:UpdatePlayBagItemData(tdata, notInCaches)
  if not tdata then
    return
  end
  local itemId = tdata.id or tdata.item_id
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return
  end
  local backpackType = self.define.backpackType.PlayType
  if homeItemDef.UiType and homeItemDef.UiType ~= "" then
    local showData = deep_copy_table(tdata)
    local UiType = string.split(homeItemDef.UiType or "", "|")
    for _, st in pairs(UiType) do
      st = tonumber(st)
      self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
      self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)] = self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)] or {}
      local findInShow = false
      for k, v in pairs(self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)]) do
        if v.goods_id == showData.goods_id then
          v.goods_num = v.goods_num + showData.goods_num
          self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)][k] = self:AddExtInfoIntoPlayBagData(v)
          findInShow = true
          break
        end
      end
      if not findInShow then
        local extData = deep_copy_table(self:AddExtInfoIntoPlayBagData(showData))
        table.insert(self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)], extData)
      end
    end
  end
  
  local function doUpdatePlayBagItemData(destBag)
    local data = deep_copy_table(tdata)
    destBag[backpackType] = destBag[backpackType] or {}
    local find = false
    destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
    destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)] or {}
    for k, v in pairs(destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)]) do
      if v.goods_id == data.goods_id then
        v.goods_num = v.goods_num + data.goods_num
        destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)][k] = self:AddExtInfoIntoPlayBagData(v)
        find = true
        break
      end
    end
    if not find then
      local extData = self:AddExtInfoIntoPlayBagData(data)
      table.insert(destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)], extData)
    end
  end
  
  if notInCaches then
    doUpdatePlayBagItemData(self.data.backpackData)
    return
  end
  doUpdatePlayBagItemData(self.data.backpackData)
  doUpdatePlayBagItemData(self.data.backpackDataCaches)
end

function HomeLandDataManager:UpdatePlayBagItemPropetry(tdata, notInCaches)
  if not tdata or not next(tdata) then
    return
  end
  local itemId = tdata.id or tdata.item_id
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return
  end
  local backpackType = self.define.backpackType.PlayType
  if homeItemDef.UiType and homeItemDef.UiType ~= "" then
    local showData = deep_copy_table(tdata)
    local UiType = string.split(homeItemDef.UiType or "", "|")
    for _, st in pairs(UiType) do
      st = tonumber(st)
      self.data.backpackDataForShow[backpackType][st] = self.data.backpackDataForShow[backpackType][st] or {}
      self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)] = self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)] or {}
      for k, v in pairs(self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)]) do
        if v.goods_id == showData.goods_id then
          self.data.backpackDataForShow[backpackType][st][tonumber(showData.item_id)][k] = self:AddExtInfoIntoPlayBagData(v)
          break
        end
      end
    end
  end
  
  local function doUpdatePlayBagItemData(destBag)
    local data = deep_copy_table(tdata)
    destBag[backpackType] = destBag[backpackType] or {}
    destBag[backpackType][homeItemDef.ItemType] = destBag[backpackType][homeItemDef.ItemType] or {}
    destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)] = destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)] or {}
    for k, v in pairs(destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)]) do
      if v.goods_id == data.goods_id then
        destBag[backpackType][homeItemDef.ItemType][tonumber(data.item_id)][k] = self:AddExtInfoIntoPlayBagData(data)
        break
      end
    end
  end
  
  if notInCaches then
    doUpdatePlayBagItemData(self.data.backpackData)
    self:UpdateShortcutsByItemID(itemId)
    return
  end
  doUpdatePlayBagItemData(self.data.backpackData)
  doUpdatePlayBagItemData(self.data.backpackDataCaches)
  self:UpdateShortcutsByItemID(itemId)
end

function HomeLandDataManager:DeleteBackpackItemDatas(items, notInCaches)
  for k, v in pairs(items or {}) do
    self:DeleteBackpackItemData(v)
  end
end

function HomeLandDataManager:DeleteBackpackItemData(item, notInCaches)
  if not item or not next(item) then
    return
  end
  local id = item.id or item.item_id
  local num = item.num or item.goods_num
  local sid = item.sid or item.goods_id
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", id)
  if not homeItemDef then
    return
  end
  local backpackType = self:GetBackpackTypeInByItemId(id)
  if backpackType == self.define.backpackType.CreateType then
    self:DeleteCreateBagItemData(id, num, sid, notInCaches)
  elseif backpackType == self.define.backpackType.PlayType then
    self:DeletePlayBagItemData(id, num, sid, notInCaches)
  end
  local ctrl = GetInst("UIManager"):GetCtrl("HomelandBackpack")
  if ctrl and GetInst("UIManager"):GetCtrl("HomelandBackpack", "uiCtrlOpenList") then
    ctrl:SetCurDataListDirtyFlag(true)
  end
  self:UpdateShortcutsByItemID(id, true)
end

function HomeLandDataManager:DeleteCreateBagItemData(itemId, num, sid, notInCaches)
  local backpackType = self.define.backpackType.CreateType
  itemId = tonumber(itemId)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return false
  end
  if homeItemDef.UiType and homeItemDef.UiType ~= "" and self.data.backpackDataForShow[backpackType] then
    local UiType = string.split(homeItemDef.UiType or "", "|")
    for _, st in pairs(UiType) do
      st = tonumber(st)
      local itemList = self.data.backpackDataForShow[backpackType][st] and self.data.backpackDataForShow[backpackType][st][itemId] or nil
      if itemList and next(itemList) then
        if sid and sid ~= 0 then
          for i = #itemList, 1, -1 do
            if itemList[i].sid == sid then
              itemList[i].num = itemList[i].num - num
              itemList[i] = self:AddExtInfoIntoCreateBagData(itemList[i])
              if 0 >= itemList[i].num then
                table.remove(itemList, i)
                if not next(itemList) then
                  table.remove(self.data.backpackDataForShow[backpackType][st], itemId)
                  self.data.backpackDataForShow[backpackType][st][itemId] = nil
                end
              end
              break
            end
          end
        else
          local tmpNum = num
          for i = #itemList, 1, -1 do
            if tmpNum <= itemList[i].num then
              itemList[i].num = itemList[i].num - tmpNum
              itemList[i] = self:AddExtInfoIntoCreateBagData(itemList[i])
              tmpNum = 0
              if 0 >= itemList[i].num then
                table.remove(itemList, i)
              end
              break
            else
              tmpNum = tmpNum - itemList[i].num
              table.remove(itemList, i)
            end
          end
          if not next(itemList) then
            table.remove(self.data.backpackDataForShow[backpackType][st], itemId)
            self.data.backpackDataForShow[backpackType][st][itemId] = nil
          end
        end
      end
    end
  end
  
  local function doDeleteCreateBagItemData(destBag)
    if not destBag[backpackType] then
      return false
    end
    if not destBag[backpackType][homeItemDef.ItemType] or not next(destBag[backpackType][homeItemDef.ItemType]) then
      return false
    end
    local itemList = destBag[backpackType][homeItemDef.ItemType][itemId]
    if not itemList or not next(itemList) then
      return false
    end
    if sid and sid ~= 0 then
      for i = #itemList, 1, -1 do
        if itemList[i].sid == sid then
          itemList[i].num = itemList[i].num - num
          itemList[i] = self:AddExtInfoIntoCreateBagData(itemList[i])
          local ret = false
          if 0 >= itemList[i].num then
            if itemList[i].num == 0 then
              ret = true
            else
              ret = false
            end
            table.remove(itemList, i)
            if not next(itemList) then
              table.remove(destBag[backpackType][homeItemDef.ItemType], itemId)
              destBag[backpackType][homeItemDef.ItemType][itemId] = nil
            end
          else
            ret = true
          end
          return ret
        end
      end
    else
      local tmpNum = num
      for i = #itemList, 1, -1 do
        if tmpNum <= itemList[i].num then
          itemList[i].num = itemList[i].num - tmpNum
          itemList[i] = self:AddExtInfoIntoCreateBagData(itemList[i])
          tmpNum = 0
          if 0 >= itemList[i].num then
            table.remove(itemList, i)
          end
          break
        else
          tmpNum = tmpNum - itemList[i].num
          table.remove(itemList, i)
        end
      end
      if not next(itemList) then
        table.remove(destBag[backpackType][homeItemDef.ItemType], itemId)
        destBag[backpackType][homeItemDef.ItemType][itemId] = nil
      end
      if tmpNum == 0 then
        return true
      else
        return false
      end
    end
    return false
  end
  
  if notInCaches then
    return doDeleteCreateBagItemData(self.data.backpackData)
  end
  doDeleteCreateBagItemData(self.data.backpackDataCaches)
  return doDeleteCreateBagItemData(self.data.backpackData)
end

function HomeLandDataManager:DeletePlayBagItemData(item_id, goods_num, goods_id, notInCaches)
  local backpackType = self.define.backpackType.PlayType
  item_id = tonumber(item_id)
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", item_id)
  if not homeItemDef then
    return false
  end
  if homeItemDef.UiType and homeItemDef.UiType ~= "" and self.data.backpackDataForShow[backpackType] then
    local UiType = string.split(homeItemDef.UiType or "", "|")
    for _, st in pairs(UiType) do
      st = tonumber(st)
      local itemList = self.data.backpackDataForShow[backpackType][st] and self.data.backpackDataForShow[backpackType][st][item_id] or nil
      if itemList and next(itemList) then
        if goods_id and goods_id ~= 0 then
          for i = #itemList, 1, -1 do
            if itemList[i].goods_id == goods_id then
              itemList[i].goods_num = itemList[i].goods_num - goods_num
              itemList[i] = self:AddExtInfoIntoPlayBagData(itemList[i])
              if 0 >= itemList[i].goods_num then
                table.remove(itemList, i)
                if not next(itemList) then
                  table.remove(self.data.backpackDataForShow[backpackType][st], item_id)
                  self.data.backpackDataForShow[backpackType][st][item_id] = nil
                end
              end
              break
            end
          end
        else
          local tmpNum = goods_num
          for i = #itemList, 1, -1 do
            if tmpNum <= itemList[i].goods_num then
              itemList[i].goods_num = itemList[i].goods_num - tmpNum
              itemList[i] = self:AddExtInfoIntoPlayBagData(itemList[i])
              tmpNum = 0
              if 0 >= itemList[i].goods_num then
                table.remove(itemList, i)
              end
              break
            else
              tmpNum = tmpNum - itemList[i].goods_num
              table.remove(itemList, i)
            end
          end
          if not next(itemList) then
            table.remove(self.data.backpackDataForShow[backpackType][st], item_id)
            self.data.backpackDataForShow[backpackType][st][item_id] = nil
          end
        end
      end
    end
  end
  
  local function doDeletePlayBagItemData(destBag)
    if not destBag[backpackType] then
      return false
    end
    if not destBag[backpackType][homeItemDef.ItemType] or not next(destBag[backpackType][homeItemDef.ItemType]) then
      return false
    end
    local itemList = destBag[backpackType][homeItemDef.ItemType][item_id]
    if not itemList or not next(itemList) then
      return false
    end
    if goods_id and goods_id ~= 0 then
      for i = #itemList, 1, -1 do
        if itemList[i].goods_id == goods_id then
          itemList[i].goods_num = itemList[i].goods_num - goods_num
          itemList[i] = self:AddExtInfoIntoPlayBagData(itemList[i])
          local ret = false
          if 0 >= itemList[i].goods_num then
            if itemList[i].goods_num == 0 then
              ret = true
            else
              ret = false
            end
            table.remove(itemList, i)
            if not next(itemList) then
              table.remove(destBag[backpackType][homeItemDef.ItemType], item_id)
              destBag[backpackType][homeItemDef.ItemType][item_id] = nil
            end
          else
            ret = true
          end
          return ret
        end
      end
    else
      local tmpNum = goods_num
      for i = #itemList, 1, -1 do
        if tmpNum <= itemList[i].goods_num then
          itemList[i].goods_num = itemList[i].goods_num - tmpNum
          itemList[i] = self:AddExtInfoIntoPlayBagData(itemList[i])
          tmpNum = 0
          if 0 >= itemList[i].goods_num then
            table.remove(itemList, i)
          end
          break
        else
          tmpNum = tmpNum - itemList[i].goods_num
          table.remove(itemList, i)
        end
      end
      if not next(itemList) then
        table.remove(destBag[backpackType][homeItemDef.ItemType], item_id)
        destBag[backpackType][homeItemDef.ItemType][item_id] = nil
      end
      if tmpNum == 0 then
        return true
      else
        return false
      end
    end
    return false
  end
  
  if notInCaches then
    return doDeletePlayBagItemData(self.data.backpackData)
  end
  doDeletePlayBagItemData(self.data.backpackDataCaches)
  return doDeletePlayBagItemData(self.data.backpackData)
end

function HomeLandDataManager:GetBackpackShowData(subTypeIdList)
  if not subTypeIdList or not next(subTypeIdList) then
    return {}
  end
  local retData = {}
  local backpackType
  for _, subType in pairs(subTypeIdList) do
    backpackType = GetInst("HomeLandDataManager"):GetBackpackTypeInBySubType(subType)
    if math.mod(subType, 1000) == 0 then
      for k, _ in pairs(self.data.backpackDataForShow[backpackType] or {}) do
        if k - math.mod(k, 1000) == subType then
          for kk, vv in pairs(self.data.backpackDataForShow[backpackType][k] or {}) do
            for kkk, vvv in pairs(vv or {}) do
              table.insert(retData, vvv)
            end
          end
        end
      end
    elseif self.data.backpackDataForShow[backpackType] then
      for k, v in pairs(self.data.backpackDataForShow[backpackType][subType] or {}) do
        for kk, vv in pairs(v or {}) do
          table.insert(retData, vv)
        end
      end
    end
  end
  return deep_copy_table(retData)
end

function HomeLandDataManager:GetBackpackDataByBackpackType(backpackType, inCaches)
  if inCaches then
    return deep_copy_table(self.data.backpackDataCaches[backpackType] or {})
  end
  return deep_copy_table(self.data.backpackData[backpackType] or {})
end

function HomeLandDataManager:GetBackpackDataBySubTypeIdList(subTypeIdList, inCaches)
  local function doGetBackpackDataBySubTypeIdList(destBag)
    local retData = {}
    
    if not subTypeIdList or not next(subTypeIdList) then
      return retData
    end
    local backpackType
    for _, subType in pairs(subTypeIdList) do
      backpackType = self:GetBackpackTypeInBySubType(subType)
      if math.mod(subType, 1000) == 0 then
        for k, _ in pairs(self.data.backpackData[backpackType] or {}) do
          if k - math.mod(k, 1000) == subType then
            for kk, vv in pairs(self.data.backpackData[backpackType][k] or {}) do
              for kkk, vvv in pairs(vv or {}) do
                table.insert(retData, vvv)
              end
            end
          end
        end
      elseif self.data.backpackData[backpackType] then
        for k, v in pairs(self.data.backpackData[backpackType][subType] or {}) do
          for kk, vv in pairs(v or {}) do
            table.insert(retData, vv)
          end
        end
      end
    end
    return deep_copy_table(retData)
  end
  
  if inCaches then
    return doGetBackpackDataBySubTypeIdList(self.data.backpackDataCaches)
  end
  return doGetBackpackDataBySubTypeIdList(self.data.backpackData)
end

function HomeLandDataManager:AddBackpackItemsInHomeLand(items)
  for k, v in pairs(items or {}) do
    self:AddBackpackItemInHomeLand(v.id, v.num)
  end
end

function HomeLandDataManager:AddBackpackItemInHomeLand(id, num, extData)
  local needToBackpack = true
  if id == ITEM_BLUEPRINT then
    id = extData or 0
    needToBackpack = false
  end
  local data
  num = num or 1
  local isUnlimit = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(id, GetInst("HomeLandConfig").define.functionIdCfg.UnLimitUse)
  if isUnlimit then
    needToBackpack = false
  else
    local item = self:GetBackpackItemData(id, true)
    if not item or not next(item) then
      print("can not find data from backpackDataCaches in func AddBackpackItemInHomeLand, id = " .. tostring(id))
      return
    end
    data = item[1]
    data.num = num
    data.goods_num = num
  end
  if not needToBackpack then
    self:UpdateShortcutsByItemID(id)
    return
  end
  self:UpdateBackpackItemData(data, true)
end

function HomeLandDataManager:CostBackpackItemsInHomeLand(items)
  self:DeleteBackpackItemDatas(items, true)
end

function HomeLandDataManager:CostBackpackItemInHomeLand(id, num)
  self:DeleteCreateBagItemData(id, num, nil, true)
  self:UpdateShortcutsByItemID(id, true)
end

function HomeLandDataManager:SetNextRankInfo(info)
  self.data.nextRankInfo = {}
  self.data.nextRankInfo = info
end

function HomeLandDataManager:GetNextRankInfo()
  return self.data.nextRankInfo
end

function HomeLandDataManager:setCurrentRankInfo(info)
  self.data.CurrentRankInfo = {}
  self.data.CurrentRankInfo = info
end

function HomeLandDataManager:getCurrentRankInfo()
  return self.data.CurrentRankInfo
end

function HomeLandDataManager:UpdateHomeLandRankInfo(ret)
  local current_rank_info = {
    AnimalMaxNum = ret.breed_data.RaiseNum or 4,
    AnimalNum = ret.breed_data.hasRaiseNum or 0,
    Level = ret.breed_data.pastureLv,
    AnimalLists = ret.breed_data.animal_list
  }
  HomeLandDataManager:setCurrentRankInfo(current_rank_info)
  local rankDef = DefMgr:getHomeRanchDef(current_rank_info.Level + 1)
  if rankDef == nil then
    rankDef = DefMgr:getHomeRanchDef(current_rank_info.Level)
  end
  local next_ranch_info = {
    CostItemID = rankDef and rankDef.CostItemID or -1,
    CostNum = rankDef and rankDef.CostNum or 100,
    CostType = rankDef and rankDef.CostType or 2,
    RaiseNum = rankDef and rankDef.RaiseNum or 4,
    NeedHomeLv = rankDef and rankDef.NeedHomeLv or 1,
    PastureLv = rankDef and rankDef.PastureLv or 1,
    CostItemNum = rankDef and rankDef.CostItemNum or 0
  }
  HomeLandDataManager:SetNextRankInfo(next_ranch_info)
  print("UpdateHomeLandRankInfo")
  print(ret.breed_data)
end

function HomeLandDataManager:GetAllPetData()
  if self.data.allPetdata and next(self.data.allPetdata) then
    return self.data.allPetdata
  else
    return {}
  end
end

function HomeLandDataManager:GetPetCount()
  return #self.data.allPetdata
end

function HomeLandDataManager:SetAllPetData(data)
  if data then
    self.data.allPetdata = data
    UpdateAccRideCallBtnShow()
  end
end

function HomeLandDataManager:GetPetDataByServerID(serverid)
  for _, v in ipairs(self.data.allPetdata) do
    if v.pet_server_id == serverid then
      return v
    end
  end
  return nil
end

function HomeLandDataManager:UpdatePetDataByServerID(serverid, data)
  local isnew = true
  for i, v in ipairs(self.data.allPetdata) do
    if v.pet_server_id == serverid then
      self.data.allPetdata[i] = {}
      self.data.allPetdata[i] = data
      isnew = false
    end
  end
  if isnew then
    table.insert(self.data.allPetdata, data)
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:UpdatePetDataCarryState(serverid, carry_state)
  for i, v in ipairs(self.data.allPetdata) do
    if v.pet_server_id == serverid then
      self.data.allPetdata[i].pet_play_state = carry_state
    end
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:AddPetData(data)
  if data and next(data) then
    table.insert(self.data.allPetdata, data)
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:FreePetData(pet_server_id)
  if pet_server_id then
    local count = self:GetPetCount()
    for i = 1, count do
      if pet_server_id == self.data.allPetdata[i].pet_server_id then
        table.remove(self.data.allPetdata, i)
        break
      end
    end
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:UpdatePetData(data)
  if data and next(data) then
    local count = self:GetPetCount()
    local changePetCount = #data
    for j = 1, changePetCount do
      for i = 1, count do
        if self.data.allPetdata[i].pet_server_id == data[j].pet_server_id then
          self.data.allPetdata[i] = data[j]
        end
      end
      if self.data.curPetdata.pet_server_id == data[j].pet_server_id then
        self.data.curPetdata = data[j]
      end
    end
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:FindPetByServerID(pet_server_id)
  local petData = {}
  if pet_server_id then
    local count = self:GetPetCount()
    for i = 1, count do
      if pet_server_id == self.data.allPetdata[i].pet_server_id then
        petData = self.data.allPetdata[i]
        break
      end
    end
  end
  return petData
end

function HomeLandDataManager:SetPetUpperLimit(data)
  if data then
    self.data.petGridCount = data
  else
    self.data.petGridCount = 0
  end
end

function HomeLandDataManager:GetPetUpperLimit()
  return self.data.petGridCount
end

function HomeLandDataManager:GetPetRemainingNum()
  return self:GetPetUpperLimit() - self:GetPetCount()
end

function HomeLandDataManager:SetCurPetData(index)
  if #self.data.allPetdata > 0 then
    self.data.curPetdata = self.data.allPetdata[index]
  end
end

function HomeLandDataManager:GetCurPetData()
  if self.data.curPetdata and next(self.data.curPetdata) then
    return self.data.curPetdata
  else
    return {}
  end
end

function HomeLandDataManager:UpdateCurTrainPetData(data)
  if data and next(data) then
    local count = self:GetPetCount()
    for i = 1, count do
      if self.data.allPetdata[i].pet_server_id == data.pet_server_id then
        self.data.curTrainPetdata = data
        break
      end
    end
  else
    self.data.curTrainPetdata = {}
  end
end

function HomeLandDataManager:getCurTrainPetData()
  return self.data.curTrainPetdata or {}
end

function HomeLandDataManager:UpdateCurPetData(data)
  if data and next(data) then
    local count = self:GetPetCount()
    for i = 1, count do
      if self.data.allPetdata[i].pet_server_id == data.pet_server_id then
        self.data.allPetdata[i] = data
        self.data.curPetdata = data
        break
      end
    end
  end
  UpdateAccRideCallBtnShow()
end

function HomeLandDataManager:SetPetExploreAwardData(data)
  if data and next(data) then
    self.data.petExploreAwardData = data
  else
    self.data.petExploreAwardData = {}
  end
end

function HomeLandDataManager:GetPetExploreAwardData()
  if self.data.petExploreAwardData and next(self.data.petExploreAwardData) then
    return self.data.petExploreAwardData
  else
    return {}
  end
end

function HomeLandDataManager:GetFriendAllPetData()
  if self.data.CurVisiteHomePetData and next(self.data.CurVisiteHomePetData) then
    return self.data.CurVisiteHomePetData
  else
    return {}
  end
end

function HomeLandDataManager:GetFriendPetCount()
  return #self.data.CurVisiteHomePetData
end

function HomeLandDataManager:SetFriendAllPetData(data)
  if data then
    self.data.CurVisiteHomePetData = data
  end
end

function HomeLandDataManager:GetFriendPetDataByServerID(serverid)
  for _, v in ipairs(self:GetFriendAllPetData()) do
    if v.pet_server_id == serverid then
      return v
    end
  end
  return nil
end

function HomeLandDataManager:SetFriendPetUpperLimit(data)
  if data then
    self.data.CurVisiteHomePetGridCount = data
  else
    self.data.CurVisiteHomePetGridCount = 0
  end
end

function HomeLandDataManager:GetFriendPetUpperLimit()
  return self.data.CurVisiteHomePetGridCount
end

function HomeLandDataManager:SetFriendCurPetData(index)
  if #self.data.CurVisiteHomePetData > 0 then
    self.data.CurFriendPetdata = self.data.CurVisiteHomePetData[index]
  end
end

function HomeLandDataManager:GetFriendCurPetData()
  if self.data.CurVisiteHomePetData and next(self.data.CurVisiteHomePetData) then
    return self.data.CurFriendPetdata
  else
    return {}
  end
end

function HomeLandDataManager:GetRewardListFromRetData(data)
  local rewardList = {}
  if data then
    if data.coin_items and next(data.coin_items) then
      for k, v in pairs(data.coin_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
    if data.playing_bag_items and next(data.playing_bag_items) then
      for k, v in pairs(data.playing_bag_items or {}) do
        table.insert(rewardList, {
          id = v.item_id,
          num = v.goods_num
        })
      end
    end
    if data.building_bag_items and next(data.building_bag_items) then
      for k, v in pairs(data.building_bag_items or {}) do
        table.insert(rewardList, {
          id = v.id,
          num = v.num
        })
      end
    end
  end
  return rewardList
end

function HomeLandDataManager:SetPrizeNotices(list)
  self.data.prizeNotices = list or {}
end

function HomeLandDataManager:GetPrizeNotices()
  return self.data.prizeNotices
end

function HomeLandDataManager:SetFriendCreateBagData(datas)
  self.data.friendCreateBagData = {}
  for k, v in pairs(datas or {}) do
    self.data.friendCreateBagData[k] = self.data.friendCreateBagData[k] or {}
    for kk, vv in pairs(v) do
      self.data.friendCreateBagData[k][tonumber(vv.id)] = self.data.friendCreateBagData[k][tonumber(vv.id)] or {}
      table.insert(self.data.friendCreateBagData[k][tonumber(vv.id)], vv)
    end
  end
end

function HomeLandDataManager:ResetTraverseBlockCaches()
  self.data.traverseBlockCaches = {}
end

function HomeLandDataManager:TraverseBuildChunk(itemId, num, subType, isMine)
  local destBag
  if isMine then
    destBag = self.data.backpackData[self.define.backpackType.CreateType]
  else
    destBag = self.data.friendCreateBagData
  end
  if not destBag or not next(destBag) then
    return false
  end
  if not destBag[subType] or not next(destBag[subType]) then
    return false
  end
  local itemList = destBag[subType][itemId]
  if not itemList or not next(itemList) then
    return false
  end
  local homeItemDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemId)
  if not homeItemDef then
    return false
  end
  local areaSize = homeItemDef.AreaSize
  if 2 <= areaSize and areaSize < 512 then
    self.data.traverseBlockCaches[itemId] = (self.data.traverseBlockCaches[itemId] or 0) + num
    if areaSize <= self.data.traverseBlockCaches[itemId] then
      self.data.traverseBlockCaches[itemId] = self.data.traverseBlockCaches[itemId] - areaSize
    else
      return true
    end
  end
  local tmpNum = num
  for i = #itemList, 1, -1 do
    if tmpNum <= itemList[i].num then
      itemList[i].num = itemList[i].num - tmpNum
      tmpNum = 0
      if 0 >= itemList[i].num then
        table.remove(itemList, i)
      end
      break
    else
      tmpNum = tmpNum - itemList[i].num
      table.remove(itemList, i)
    end
  end
  if not next(itemList) then
    table.remove(destBag[subType], itemId)
    destBag[subType][itemId] = nil
  end
  if tmpNum == 0 then
    return true
  end
  return false
end

function HomeLandDataManager:CheckCostEnought(costType, costNum, extendparam)
  local hasNum = self:GetUnlockCostHasNum(costType)
  local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
  if costNum > hasNum then
    if costType == costTypeCfg.MiniCoin then
      local function callBack(btnName, extendparam)
        if btnName == "right" then
          local shoptabDta = GetInst("ShopDataManager"):getTabData()
          
          ShopJumpTabView(shoptabDta.recharge, 7, nil, extendparam)
        end
      end
      
      local lackNum = costNum - hasNum
      local text = GetS(3597, lackNum)
      StoreMsgBox(1, text, GetS(456), -1, lackNum, costNum, nil, callBack, extendparam)
      return false
    elseif costType == costTypeCfg.MiniBean then
      getglobal("BeanConvertFrame"):Show()
      return false
    end
  end
  return true
end

function HomeLandDataManager:GetUnlockCostHasNum(costType, costId, itemPlace)
  local hasNum = 0
  local costTypeCfg = GetInst("HomeLandConfig").define.costTypeCfg
  if costType == costTypeCfg.MiniCoin then
    hasNum = AccountManager:getAccountData():getMiniCoin()
  elseif costType == costTypeCfg.ManorCoin then
    hasNum = self:GetMasterHomeCoin()
  elseif costType == costTypeCfg.MiniBean then
    hasNum = AccountManager:getAccountData():getMiniBean()
  elseif costType == costTypeCfg.MiniDian then
    hasNum = AccountManager:getAccountData():getADPoint()
  elseif costType == costTypeCfg.Tool then
    if itemPlace == 1 then
      hasNum = AccountManager:getAccountData():getAccountItemNum(costId)
    else
      hasNum = self:GetBackpackItemTotalNum(costId)
    end
  end
  return hasNum
end

function HomeLandDataManager:GetPetFoodDataList(subTypeList)
  local retData = {}
  if not subTypeList or not next(subTypeList) then
    return retData
  end
  local config = GetInst("HomeLandConfig")
  local petFood = config.define.functionIdCfg.PetFood
  local data = self:GetBackpackDataBySubTypeIdList(subTypeList)
  for k, v in pairs(data or {}) do
    if config:findHomeItemFunctionInfo(v.item_id or v.id, petFood) then
      table.insert(retData, v)
    end
  end
  return retData
end

function HomeLandDataManager:SetAllExploreMapData(data)
  if data and next(data) then
    self.data.exploreMapData = data
  else
    self.data.exploreMapData = {}
  end
end

function HomeLandDataManager:GetAllExploreMapData()
  return self.data.exploreMapData
end

function HomeLandDataManager:GetExploreMapDataByServerid(serverid)
  for i, v in ipairs(self.data.exploreMapData) do
    if v.pet_server_id == serverid then
      return v
    end
  end
  return nil
end

function HomeLandDataManager:GetExploreMapDataByExploreid(explore_id)
  for i, v in ipairs(self.data.exploreMapData) do
    if v.explore_id == explore_id then
      return v
    end
  end
  return nil
end

function HomeLandDataManager:AddExploreMapData(data)
  if data and next(data) then
    local hasExplore = false
    local count = #self.data.exploreMapData
    for i = 1, count do
      if self.data.exploreMapData[i].explore_id == data.explore_id then
        hasExplore = true
        break
      end
    end
    if not hasExplore then
      table.insert(self.data.exploreMapData, data)
    end
  end
end

function HomeLandDataManager:RemoveExploreMapDataByExploreid(explore_id)
  if explore_id then
    local count = #self.data.exploreMapData
    for i = 1, count do
      if self.data.exploreMapData[i].explore_id == explore_id then
        table.remove(self.data.exploreMapData, i)
        break
      end
    end
  end
end

function HomeLandDataManager:SetAllExploreMapPastState(data)
  if data and next(data) then
    self.data.exploreMapPastState = data
  else
    self.data.exploreMapPastState = {}
  end
end

function HomeLandDataManager:GetAllExploreMapPastState()
  return self.data.exploreMapPastState
end

function HomeLandDataManager:GetCanExplorePet()
  local allPet = self.data.allPetdata
  local allPetCount = self:GetPetCount()
  local canExplorePet = {}
  for i = 1, allPetCount do
    if allPet[i].pet_play_state == 0 and allPet[i].fatigue_state == 0 then
      table.insert(canExplorePet, allPet[i])
    end
  end
  return canExplorePet
end

function HomeLandDataManager:SetLeaveHomeClick(leaveHome)
  self.data.leaveHome = leaveHome
end

function HomeLandDataManager:GetLeaveHomeClick()
  return self.data.leaveHome
end

function HomeLandDataManager:SetEnterGameMakerRunModeTime(time)
  self.data.lastEnterTime = time
end

function HomeLandDataManager:GetEnterGameMakerRunModeTime()
  return self.data.lastEnterTime
end

function HomeLandDataManager:SetEnterGameMakerModeTime(time)
  self.data.enterGameMakerModeTime = time
end

function HomeLandDataManager:GetEnterGameMakerModeTime()
  return self.data.enterGameMakerModeTime or 0
end

function HomeLandDataManager:SetEnterHomelandTime(time)
  self.data.enterHomelandTime = time
end

function HomeLandDataManager:GetEnterHomelandTime()
  return self.data.enterHomelandTime or 0
end

function HomeLandDataManager:SetEnterFriendHomelandTime(friendID, time)
  if not self.data.stayFriendHomelandTime then
    self.data.stayFriendHomelandTime = {}
  end
  if not self.data.stayFriendHomelandTime[friendID] then
    self.data.stayFriendHomelandTime[friendID] = 0
  end
  self.data.stayFriendHomelandTime[friendID] = self.data.stayFriendHomelandTime[friendID] + time
end

function HomeLandDataManager:GetEnterFriendHomelandTime(friendID)
  return self.data.stayFriendHomelandTime and self.data.stayFriendHomelandTime[friendID] or 0
end

function HomeLandDataManager:GetAllEnterFriendHomelandTime()
  return self.data.stayFriendHomelandTime or {}
end

function HomeLandDataManager:ResetAllStayFriendHomelandTime()
  self.data.stayFriendHomelandTime = {}
end

function HomeLandDataManager:setReEnterHomeland(flag)
  self.data.isReEnter = flag
end

function HomeLandDataManager:isReEnterHomeland()
  return self.data.isReEnter
end

function HomeLandDataManager:SetNeedReportMainUIEvent(status)
  self.data.isNeedReportMainUIEvent = status
end

function HomeLandDataManager:IsNeedReportMainUIEvent()
  return self.data.isNeedReportMainUIEvent
end

function HomeLandDataManager:SetExploreMilePosatReachData(data)
  local isReach = {
    false,
    false,
    false,
    false,
    false
  }
  local itemList = {}
  if data and next(data) then
    local count = #data
    for i = 1, count do
      local eventinfo = data[i]
      if eventinfo and eventinfo.reach then
        isReach[i] = eventinfo.reach
      end
      if eventinfo then
        itemList[i] = {}
        itemList[i].reach = eventinfo.reach
        itemList[i].Distance = eventinfo.Distance
        itemList[i].PowerValue = eventinfo.PowerValue
      end
    end
  end
  self.data.exploreMilePointReach = isReach
  self.data.exploreMilePointData = itemList
end

function HomeLandDataManager:GetExploreMilePostReachData()
  return self.data.exploreMilePointReach
end

function HomeLandDataManager:GetExploreMilePointData()
  return self.data.exploreMilePointData
end

function HomeLandDataManager:GetHomeLandDefinition(tablename, id, useLocalDef)
  if self.data.DefinitionServerSwitch and not useLocalDef then
    local id_index = tostring(id)
    if self.data.HomeLandServerLua[tablename] and next(self.data.HomeLandServerLua[tablename]) ~= nil and self.data.HomeLandServerLua[tablename][id_index] then
      return self.data.HomeLandServerLua[tablename][id_index]
    end
  end
  return GetInst("HomeLandConfig"):GetLocalHomelandDef(tablename, id)
end

function HomeLandDataManager:SetHomeLandDefinition(tablename, id, def)
  if self.data.DefinitionServerSwitch then
    if self.data.HomeLandServerLua[tablename] == nil then
      self.data.HomeLandServerLua[tablename] = {}
    end
    self.data.HomeLandServerLua[tablename][tostring(id)] = def
  end
end
