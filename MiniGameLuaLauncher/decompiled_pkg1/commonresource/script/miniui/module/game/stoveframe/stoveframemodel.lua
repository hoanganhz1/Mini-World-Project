local StoveFrameModel = Class("StoveFrameModel", ClassList.UIBaseModel)

function StoveFrameModel:Create(param)
  return ClassList.StoveFrameModel.new(param)
end

function StoveFrameModel:Init(param)
  self.super:Init(param)
  self.stovedata = {}
  self.num = 0
  self.uin = 0
  self.prameitem = {}
  self.Groups = {}
  self.furnaceFuel = {}
  self.blockdef = nil
end

function StoveFrameModel:Initmode()
  self:ReshBackItemInfo()
  self.Groups = {}
  self.stovedata = {}
  local groups = {}
  local groupitems = {}
  local num = DefMgr:getCookbookNum()
  local ableOPen = true
  for i = 1, num do
    local iteminfo = {}
    local def = DefMgr:getCookbookByIndex(i - 1)
    iteminfo.crafid = def.ID
    iteminfo.itemid = def.ResultID
    local types = def.Type
    local count = types:size() - 1
    ableOPen = false
    for k = 0, count do
      if types[k] == 8 then
        ableOPen = true
        break
      end
    end
    iteminfo.materials = LuaCraftMgr:getCookbookCraftMap(def.ID)
    self:InitCookBookItem(iteminfo.crafid, iteminfo.materials)
    if CurWorld and CurWorld:isGameMakerMode() then
      iteminfo.isUnlock = true
    elseif WorldMgr and WorldManager.CheckIsUnlock then
      local uin = 0
      if not isAbroadEvn() then
        uin = GetMyUin()
      else
        uin = AccountManager:getUin()
      end
      iteminfo.isUnlock = WorldMgr:CheckIsUnlock(uin, def.ID)
    end
    if iteminfo.isUnlock and ableOPen then
      if self.prameitem[iteminfo.crafid] then
        local item = self.prameitem[iteminfo.crafid]
        iteminfo.enough = 1
        for index, value in ipairs(item) do
          if 0 > value.enough then
            iteminfo.enough = -1
            break
          end
        end
      else
        iteminfo.enough = -1
      end
      local itemdef = self:GetItemInfo(iteminfo.itemid)
      if 0 < itemdef.ItemGroup then
        if not self.stovedata[itemdef.ItemGroup] then
          self.stovedata[itemdef.ItemGroup] = {}
          self.stovedata[itemdef.ItemGroup].infos = {}
          self.stovedata[itemdef.ItemGroup].count = 0
          self.stovedata[itemdef.ItemGroup].enough = -1
          table.insert(groups, itemdef.ItemGroup)
        end
        table.insert(self.stovedata[itemdef.ItemGroup].infos, iteminfo)
      else
        table.insert(groupitems, iteminfo.itemid)
        self.stovedata[iteminfo.itemid] = iteminfo
      end
    end
  end
  for index, value in ipairs(groups) do
    if self.stovedata[value] then
      self.stovedata[value].count = #self.stovedata[value].infos
      table.sort(self.stovedata[value].infos, function(a, b)
        return a.enough > b.enough
      end)
      for key, info in ipairs(self.stovedata[value].infos) do
        if 0 < info.enough then
          self.stovedata[value].enough = 1
          break
        end
      end
    end
  end
  self.Groups = groups
  for key, value in pairs(groupitems) do
    table.insert(self.Groups, value)
  end
  table.sort(self.Groups, function(a, b)
    return self.stovedata[a].enough > self.stovedata[b].enough
  end)
end

function StoveFrameModel:GetCookBookItemGroupidByCrafid(crafid)
  if DefMgr and DefMgr.getCookbookDef then
    local def = DefMgr:getCookbookDef(crafid)
    if def then
      local itemid = def.ResultID
      local itemdef = self:GetItemInfo(itemid)
      if itemdef.ItemGroup > 0 then
        return itemdef.ItemGrou
      else
        local groupids = self.stovedata[itemid]
        if groupids then
          return itemid
        end
      end
    end
  end
  return 0
end

function StoveFrameModel:GetCookBookItemByGroupidAndCrafid(groupid, crafid)
  local groupids = self.stovedata[groupid]
  if groupids then
    if groupids.count and groupids.count > 0 then
      for index, value in ipairs(groupids.infos) do
        if value.crafid == crafid then
          return value
        end
      end
    elseif groupids.crafid == crafid then
      return groupids
    end
  end
  return nil
end

function StoveFrameModel:InitCookBookItem(crafid, materials)
  local infos = {}
  for key, value in pairs(materials) do
    local info = {}
    info.itemid = key
    info.count = value
    if self.items[key] then
      info.num = self.items[key].count
    else
      info.num = 0
    end
    if info.num >= info.count then
      info.enough = 1
    else
      info.enough = -1
    end
    table.insert(infos, info)
  end
  if 0 < #infos then
    self.prameitem[crafid] = infos
  end
end

function StoveFrameModel:getCookBookItem(crafid, materials)
  if not self.prameitem[crafid] then
    self:InitCookBookItem(crafid, materials)
  end
  return self.prameitem[crafid]
end

function StoveFrameModel:getCookBookItemByCrafid(crafid)
  return self.prameitem[crafid]
end

function StoveFrameModel:getCookBookItemByCrafidAndIndex(crafid, index)
  local item = self:getCookBookItemByCrafid(crafid)
  if item then
    return item[index]
  end
  return nil
end

function StoveFrameModel:GetUpListItem(crafid, index)
end

function StoveFrameModel:getCookBookItemNumByCrafid(crafid)
  if self.prameitem[crafid] then
    return #self.prameitem[crafid]
  end
  return 0
end

function StoveFrameModel:GetGroupNum()
  return #self.Groups
end

function StoveFrameModel:GetGroupIdByIndex(Index)
  return self.Groups[Index]
end

function StoveFrameModel:GetGroupItemsNumByGroupId(groupid)
  local items = self.stovedata[groupid]
  if items and items.count then
    return items.count
  end
  return 0
end

function StoveFrameModel:GetGroupItemByIndex(groupid, index)
  local items = self.stovedata[groupid]
  if items and items.infos then
    return items.infos[index]
  end
  return nil
end

function StoveFrameModel:GetGroupItems(groupid)
  local items = self.stovedata[groupid]
  return items
end

function StoveFrameModel:CookBookItemNum(groupid, index)
  local info = self:GetGroupItemByIndex(groupid, index)
  if self:getCookBookItem(info.crafid, info.enough, info.num) then
    return #self:getCookBookItem(info.crafid, info.enough, info.num)
  end
  return 0
end

function StoveFrameModel:CookBookIteminfobyindex(groupid, index, index2)
  local info = self:GetGroupItemByIndex(groupid, index)
  if info then
    local items = self:getCookBookItem(info.crafid, info.enough, info.num)
    if items and items[info.crafid] then
      return items[info.crafid][index2]
    end
  end
  return nil
end

function StoveFrameModel:GetMaxNum(groupid, crafid)
  local info = self:GetCookBookItemByGroupidAndCrafid(groupid, crafid)
  if info then
    local num = self:GetCraftNum(info.materials)
    return num
  end
  return 0
end

function StoveFrameModel:GetCraftNum(materials)
  local count = -1
  for key, value in pairs(materials) do
    if self.items[key] then
      local itemcount = self.items[key].count
      local temp = math.floor(itemcount / value)
      if count < 0 then
        count = temp
      else
        count = math.min(count, temp)
      end
    else
      return 0
    end
  end
  return count
end

function StoveFrameModel:GetContainer()
  if not CurWorld then
    return
  end
  local param = self:GetIncomingParam()
  local x, y, z = param.x, param.y, param.z
  local container = CurWorld:getContainerMgr():getContainer(x, y, z)
  if container then
    container = tolua.cast(container, "WorldStove")
    if container then
      return container
    end
  end
  return nil
end

function StoveFrameModel:GetBlockDef()
  if CurWorld then
    local param = self:GetIncomingParam()
    local x, y, z = param.x, param.y, param.z
    local blockid = CurWorld:getBlockID(x, y, z)
    return DefMgr:getBlockDef(blockid)
  end
  return nil
end

function StoveFrameModel:GetCookBookNum()
  return self.num
end

function StoveFrameModel:GetInfoByIndex(index)
  return self.stovedata[index]
end

function StoveFrameModel:GetItemInfo(itemId)
  if itemId then
    return DefMgr:getItemDef(itemId)
  else
    return nil
  end
end

function StoveFrameModel:ReshFurnaceInfo()
  self.furnaceFuel = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil and furnaceDef.Type == 0 and 0 < furnaceDef.Heat then
      table.insert(self.furnaceFuel, grid_index)
    end
  end
  for i = 1, MAX_SHORTCUT do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    local furnaceDef = DefMgr:getFurnaceDefByMaterialID(itemId)
    if furnaceDef ~= nil and furnaceDef.Type == 0 and 0 < furnaceDef.Heat then
      table.insert(self.furnaceFuel, grid_index)
    end
  end
end

function StoveFrameModel:ReshBackItemInfo()
  self.items = {}
  local data = {}
  for i = 1, BACK_PACK_GRID_MAX do
    local info = {}
    local grid_index = BACKPACK_START_INDEX + i - 1
    info.gridindex = grid_index
    info.itemId = ClientBackpack:getGridItem(grid_index)
    info.count = ClientBackpack:getGridNum(grid_index)
    table.insert(data, info)
  end
  for i = 1, MAX_SHORTCUT do
    local info = {}
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    info.gridindex = grid_index
    info.itemId = ClientBackpack:getGridItem(grid_index)
    info.count = ClientBackpack:getGridNum(grid_index)
    table.insert(data, info)
  end
  for key, value in pairs(data) do
    local itemdef = self:GetItemInfo(value.itemId)
    if itemdef and itemdef.ItemGroup > 0 then
      if not self.items[itemdef.ItemGroup] then
        self.items[itemdef.ItemGroup] = {}
        self.items[itemdef.ItemGroup].count = value.count
        self.items[itemdef.ItemGroup].infos = {}
        table.insert(self.items[itemdef.ItemGroup].infos, value)
      else
        self.items[itemdef.ItemGroup].count = self.items[itemdef.ItemGroup].count + value.count
        table.insert(self.items[itemdef.ItemGroup].infos, value)
      end
    end
    if not self.items[value.itemId] then
      self.items[value.itemId] = {}
      self.items[value.itemId].count = value.count
      self.items[value.itemId].infos = {}
      table.insert(self.items[value.itemId].infos, value)
    else
      self.items[value.itemId].count = self.items[value.itemId].count + value.count
      table.insert(self.items[value.itemId].infos, value)
    end
  end
end

function StoveFrameModel:GetFurnaceNum()
  return #self.furnaceFuel
end

function StoveFrameModel:GetFurnaceInfoByIndex(index)
  local info = {}
  local gridindex = self.furnaceFuel[index]
  if gridindex then
    info.gridindex = gridindex
    info.itemId = ClientBackpack:getGridItem(gridindex)
    info.count = ClientBackpack:getGridNum(gridindex)
    return info
  end
  return nil
end

function StoveFrameModel:GetFurnaceGridindex()
  return STOVE_START_INFEX + 6
end

function StoveFrameModel:GetStoveResultGridindex()
  return STOVE_START_INFEX + 5
end

function StoveFrameModel:GetStoveResultItemInfo()
  local info = {}
  local gridindex = self:GetStoveResultGridindex()
  if gridindex then
    info.gridindex = gridindex
    info.itemid = ClientBackpack:getGridItem(gridindex)
    if info.itemid > 0 then
      info.count = ClientBackpack:getGridNum(gridindex)
    else
      local container = self:GetContainer()
      if container then
        local crafid = container:GetCurrentCraftID()
        if DefMgr and DefMgr.getCookbookDef then
          local def = DefMgr:getCookbookDef(crafid)
          if def then
            info.itemid = def.ResultID
          end
        end
      end
      info.count = 0
    end
    return info
  end
  return nil
end

function StoveFrameModel:HaveFurnace()
  local count = ClientBackpack:getGridNum(self:GetFurnaceGridindex())
  if 0 < count then
    return true
  end
  local container = self:GetContainer()
  if container and container:isBonFire() then
    return true
  end
  return false
end

function StoveFrameModel:isBonFire()
  local container = self:GetContainer()
  if container and container:isBonFire() then
    return true
  end
  return false
end

function StoveFrameModel:FurnaceMoveToBackPack()
  local container = self:GetContainer()
  local count = ClientBackpack:getGridNum(self:GetFurnaceGridindex())
  if 0 < count and container then
    local itemid = ClientBackpack:getGridItem(self:GetFurnaceGridindex())
    container:takeFurnace(CurMainPlayer)
    ClientBackpack:removeItem(self:GetFurnaceGridindex(), count)
  end
end

function StoveFrameModel:ResultMoveToBackPack()
  local iteminfo = self:GetStoveResultItemInfo()
  local container = self:GetContainer()
  if iteminfo and iteminfo.count > 0 and container then
    container:takeResult(CurMainPlayer)
    GetItemTips(iteminfo.itemid, iteminfo.count)
    ClientBackpack:removeItem(iteminfo.gridindex, iteminfo.count)
  end
end

function StoveFrameModel:GetMakingCount()
  return #self:GetMakingMaterials()
end

function StoveFrameModel:GetMakingMaterials()
  self.makingMaterials = {}
  local iteminfos = {}
  local infos = {}
  local container = self:GetContainer()
  for index = STOVE_START_INFEX, STOVE_START_INFEX + 4 do
    local info = {}
    info.itemId = ClientBackpack:getGridItem(index)
    if info.itemId > 0 then
      local itemdef = self:GetItemInfo(info.itemId)
      info.count = ClientBackpack:getGridNum(index)
      if itemdef and 0 < itemdef.ItemGroup then
        if iteminfos[itemdef.ItemGroup] then
          iteminfos[itemdef.ItemGroup].count = iteminfos[itemdef.ItemGroup].count + info.count
        else
          local ginfo = {}
          ginfo.itemId = info.itemId
          ginfo.count = info.count
          iteminfos[itemdef.ItemGroup] = ginfo
        end
      end
      iteminfos[info.itemId] = info
    end
  end
  if container then
    local crafid = container:GetCurrentCraftID()
    local materials = LuaCraftMgr:getCookbookCraftMap(crafid)
    for key, value in pairs(materials) do
      local info = {}
      info.itemid = key
      info.count = value
      if iteminfos[key] then
        info.num = iteminfos[key].count
      else
        info.num = 0
      end
      if info.num >= info.count then
        info.enough = 1
      else
        info.enough = -1
      end
      table.insert(infos, info)
    end
  end
  self.makingMaterials = infos
  return infos
end

function StoveFrameModel:GetMakingitebyindex(index)
  if self.makingMaterials[index] then
    return self.makingMaterials[index]
  end
  return nil
end

function StoveFrameModel:GetFurnaceItemInfo()
  local info = {}
  if not ClientBackpack then
    return info
  end
  local count = ClientBackpack:getGridNum(self:GetFurnaceGridindex())
  if 0 < count then
    info.count = count
    info.itemid = ClientBackpack:getGridItem(self:GetFurnaceGridindex())
    local def = self:GetItemInfo(info.itemid)
    if def then
      info.Name = def.Name
    end
  end
  return info
end

function StoveFrameModel:GetMainItem(groupid, crafid)
  local container = self:GetContainer()
  if container then
    local item = {}
    if container:isCooking() then
      local crafid = container:GetCurrentCraftID()
      local num = container:GetCurrentCraftNum()
      local def = DefMgr:getCookbookDef(crafid)
      item.index = 0
      item.crafid = crafid
      item.itemid = def.ResultID
      item.count = def.ResultCount * num
      item.enough = 1
    elseif 0 < ClientBackpack:getGridNum(self:GetStoveResultGridindex()) then
      item.index = 0
      item.crafid = container:GetCurrentCraftID()
      item.count = ClientBackpack:getGridNum(self:GetStoveResultGridindex())
      item.itemid = ClientBackpack:getGridItem(self:GetStoveResultGridindex())
      item.enough = 1
    end
    if next(item) ~= nil then
      return item
    end
  end
  return self:GetCookBookItemByGroupidAndCrafid(groupid, crafid)
end

function StoveFrameModel:HaveResult()
  return ClientBackpack:getGridNum(self:GetStoveResultGridindex()) > 0
end

function StoveFrameModel:GetStoveTemp()
  return "ui://58vhss885doi1r"
end

function StoveFrameModel:GetTipTemp()
  return "ui://58vhss88jie8j"
end
