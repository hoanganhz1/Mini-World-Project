if not SandboxClass then
  assert(false)
  return
end
local CraftMgr = SandboxClass:Class("CraftMgr")

function CraftMgr:constructor()
  self.isOpenLog = true
  self.groupMaterial = {}
  self.saveData = {}
end

function CraftMgr:destructor()
  self.groupMaterial = {}
end

function CraftMgr:initMaterial()
  if not next(self.groupMaterial) then
    local num = ItemDefCsv:getNum()
    for i = 1, num do
      local def = ItemDefCsv:get(i - 1)
      if def and def.ItemGroup ~= 0 then
        if self.groupMaterial[def.ItemGroup] then
          table.insert(self.groupMaterial[def.ItemGroup], def)
        else
          self.groupMaterial[def.ItemGroup] = {}
          table.insert(self.groupMaterial[def.ItemGroup], def)
        end
      end
    end
  end
end

function CraftMgr:print(...)
  if self.isOpenLog then
    print("CraftMgr:", ...)
  end
end

function CraftMgr:baseGetCraftMap(func, craftID)
  local maplist = {}
  local def = func(DefMgr, craftID)
  if def then
    for i = 1, 9 do
      if def.MaterialID[i - 1] > 0 then
        if maplist[def.MaterialID[i - 1]] then
          maplist[def.MaterialID[i - 1]] = maplist[def.MaterialID[i - 1]] + def.MaterialCount[i - 1]
        else
          maplist[def.MaterialID[i - 1]] = def.MaterialCount[i - 1]
        end
      else
        break
      end
    end
  end
  return maplist
end

function CraftMgr:getCraftMap(craftID)
  local maplist = {}
  if DefMgr and DefMgr.getCraftingDef then
    maplist = self:baseGetCraftMap(DefMgr.getCraftingDef, craftID)
  end
  return maplist
end

function CraftMgr:getCookbookCraftMap(craftID)
  local maplist = {}
  if DefMgr and DefMgr.getCookbookDef then
    maplist = self:baseGetCraftMap(DefMgr.getCookbookDef, craftID)
  end
  return maplist
end

function CraftMgr:getCraftDataByIdx(idx)
  return self.saveData[idx]
end

function CraftMgr:getCraftDataByCraftIdx(idx)
  for index, value in pairs(self.saveData) do
    if value.craftID == idx then
      return value
    end
  end
  return {}
end

function CraftMgr:baseGetMaterialVector(craftID, func)
  local newmaterials = func(self, craftID)
  local materials = {}
  for k, v in pairs(newmaterials) do
    if type(k) == "number" then
      materials[tostring(k)] = v
    end
  end
  local jsmaterials = JSON:encode(materials)
  return jsmaterials
end

function CraftMgr:getCraftMaterialVector(craftID)
  return self:baseGetMaterialVector(craftID, self.getCraftMap)
end

function CraftMgr:getCookBookMaterialVector(craftID)
  return self:baseGetMaterialVector(craftID, self.getCookbookCraftMap)
end

function CraftMgr:getCookingSpeedPerTick(craftID, fireState, curCountdownTick)
  local craftDef = DefMgr and DefMgr:getCraftingDef(craftID)
  if craftDef == nil then
    return 0
  end
  if curCountdownTick == -1 then
    curCountdownTick = craftDef.CookingTick
  end
  local result = 0
  local heatRate = WorldMgr:getSurviveGameConfig().tamingsavagecfg.tick_rate_small
  if fireState == FIRE_MEDIUM then
    heatRate = WorldMgr:getSurviveGameConfig().tamingsavagecfg.tick_rate_medium
  end
  if fireState == FIRE_BIG then
    heatRate = WorldMgr:getSurviveGameConfig().tamingsavagecfg.tick_rate_big
  end
  result = curCountdownTick * 100 / heatRate
  return result
end

function CraftMgr:canAddToCookProduct(def, level, baseIndex)
  if not def then
    return false
  end
  local tooldef = ToolDefCsv:get(def.CraftingItemID)
  if not tooldef then
    return false
  end
  if tooldef.Type ~= 28 then
    return false
  end
  if level >= tooldef.Level then
    return true
  end
  return false
end

function CraftMgr:canAddToProduct(def, level, baseIndex)
  if not def then
    return false
  end
  local tooldef = ToolDefCsv:get(def.CraftingItemID)
  if not tooldef then
    return false
  end
  if level >= tooldef.Level then
    return true
  end
  return false
end

function CraftMgr:getSameGroupItemNum(groupID)
  self:initMaterial()
  if self.groupMaterial[groupID] then
    return #self.groupMaterial[groupID]
  end
  return 0
end

function CraftMgr:getSameGroupItemID(groupID, index)
  self:initMaterial()
  if self.groupMaterial[groupID] then
    index = index + 1
    if 1 <= index and index <= #self.groupMaterial[groupID] then
      return self.groupMaterial[groupID][index].ID
    end
  end
  return 0
end

function CraftMgr:getCurCraftList(isIncomplete)
  local enoughList = {}
  local notEnoughList = {}
  local hasAnyItemList = {}
  for index, value in pairs(self.saveData) do
    if not isIncomplete then
      if value.minNum > 0 then
        table.insert(enoughList, value)
      elseif value.hasAnyItem == true then
        table.insert(hasAnyItemList, value)
      else
        table.insert(notEnoughList, value)
      end
    elseif value.hasAnyItem == true then
      if value.minNum > 0 then
        table.insert(enoughList, value)
      else
        table.insert(notEnoughList, value)
      end
    end
  end
  table.sort(enoughList, function(a, b)
    return a.sort < b.sort
  end)
  table.sort(notEnoughList, function(a, b)
    return a.sort < b.sort
  end)
  table.sort(hasAnyItemList, function(a, b)
    return a.sort < b.sort
  end)
  local result = {}
  for index, value in ipairs(enoughList) do
    table.insert(result, value)
  end
  for index, value in ipairs(hasAnyItemList) do
    table.insert(result, value)
  end
  for index, value in ipairs(notEnoughList) do
    table.insert(result, value)
  end
  for index, value in ipairs(result) do
    local count = ClientBackpack:getItemCountInNormalPack(value.resultID)
    value.count = count
  end
  return result
end

if not CraftMgr.saveData then
  CraftMgr.saveData = {}
end

function CraftMgr:resetSavaData()
  self.saveData = {}
end

function CraftMgr:baseGetResult(func, craftID, backpackData)
  local newbackpackData = JSON:decode(backpackData)
  backpackData = {}
  for k, v in pairs(newbackpackData) do
    if type(k) == "string" then
      backpackData[tonumber(k)] = v
    end
  end
  local def = func(DefMgr, craftID)
  if def == nil then
    return 0
  end
  local resultID = def.ResultID
  local materials = self:baseGetCraftMap(func, craftID)
  local itemCount = {}
  for materialsk, materialsv in pairs(materials) do
    for backpackDatak, backpackDatav in pairs(backpackData) do
      if backpackDatak == materialsk then
        if itemCount[backpackDatak] then
          itemCount[backpackDatak] = itemCount[backpackDatak] + backpackDatav
        else
          itemCount[backpackDatak] = backpackDatav
        end
      elseif def.IsGroup then
        local itemDef = ItemDefCsv:get(backpackDatak)
        if itemDef and 0 < itemDef.ItemGroup and itemDef.ItemGroup == materialsk then
          if itemCount[materialsk] then
            itemCount[materialsk] = itemCount[materialsk] + backpackDatav
          else
            itemCount[materialsk] = backpackDatav
          end
        end
      end
    end
  end
  local minNum = 999
  local hasAnyItem = false
  for materialsk, materialsv in pairs(materials) do
    if materialsv ~= 0 then
      if itemCount[materialsk] == nil then
        itemCount[materialsk] = 0
      end
      minNum = math.min(minNum, math.floor(itemCount[materialsk] / materialsv))
    end
    if 0 < itemCount[materialsk] then
      hasAnyItem = true
    end
  end
  local hasSame = false
  for index, value in ipairs(self.saveData) do
    if value.craftID == craftID and not hasSame then
      hasSame = true
    end
  end
  if not hasSame then
    local length = #self.saveData + 1
    local sort = def.DisplayOrder
    local newmaterials = {}
    for index, value in pairs(materials) do
      table.insert(newmaterials, {id = index, count = value})
    end
    table.insert(self.saveData, {
      craftID = craftID,
      minNum = minNum,
      hasAnyItem = hasAnyItem,
      sort = sort,
      girdID = length - 1,
      resultID = resultID,
      materials = newmaterials
    })
  end
  if hasAnyItem == false then
    return -1
  end
  return minNum
end

function CraftMgr:getCookbookResult(craftID, backpackData)
  if DefMgr and DefMgr.getCookbookDef then
    return self:baseGetResult(DefMgr.getCookbookDef, craftID, backpackData)
  end
  return -1
end

function CraftMgr:getCraftResult(craftID, backpackData)
  if DefMgr and DefMgr.getCraftingDef then
    return self:baseGetResult(DefMgr.getCraftingDef, craftID, backpackData)
  end
  return -1
end

function CraftMgr:getCookBookRealMaterialVector(craftID, backpackData, num)
  MiniLog("hx getCookBookRealMaterialVector ", backpackData)
  local newbackpackData = JSON:decode(backpackData)
  backpackData = {}
  for k, v in pairs(newbackpackData) do
    if type(k) == "string" then
      backpackData[tonumber(k)] = v
    end
  end
  local func = DefMgr.getCookbookDef
  local def = func(DefMgr, craftID)
  if def == nil then
    return ""
  end
  local resultID = def.ResultID
  local materials = self:baseGetCraftMap(func, craftID)
  local itemCount = {}
  local realMaterialVector = {}
  local resultcount = -1
  if def.IsGroup then
    local dealbackpackdata = {}
    local ItemGroupCout = {}
    for backpackDatak, backpackDatav in pairs(backpackData) do
      local itemDef = ItemDefCsv:get(backpackDatak)
      if itemDef and itemDef.ItemGroup > 0 and itemDef.ItemGroup ~= backpackDatak then
        if not dealbackpackdata[itemDef.ItemGroup] then
          dealbackpackdata[itemDef.ItemGroup] = {}
        end
        if ItemGroupCout[itemDef.ItemGroup] == nil then
          ItemGroupCout[itemDef.ItemGroup] = 0
        end
        if dealbackpackdata[itemDef.ItemGroup][backpackDatak] then
          dealbackpackdata[itemDef.ItemGroup][backpackDatak] = dealbackpackdata[itemDef.ItemGroup][backpackDatak] + backpackDatav
        else
          dealbackpackdata[itemDef.ItemGroup][backpackDatak] = backpackDatav
        end
        if ItemGroupCout[itemDef.ItemGroup] then
          ItemGroupCout[itemDef.ItemGroup] = ItemGroupCout[itemDef.ItemGroup] + backpackDatav
        end
      end
      if not dealbackpackdata[backpackDatak] then
        dealbackpackdata[backpackDatak] = {}
      end
      if ItemGroupCout[backpackDatak] == nil then
        ItemGroupCout[backpackDatak] = 0
      end
      if dealbackpackdata[backpackDatak][backpackDatak] then
        dealbackpackdata[backpackDatak][backpackDatak] = dealbackpackdata[backpackDatak][backpackDatak] + backpackDatav
      else
        dealbackpackdata[backpackDatak][backpackDatak] = backpackDatav
      end
      if ItemGroupCout[backpackDatak] then
        ItemGroupCout[backpackDatak] = ItemGroupCout[backpackDatak] + backpackDatav
      end
    end
    for materialsk, materialsv in pairs(materials) do
      if ItemGroupCout[materialsk] == nil then
        return ""
      end
      local count = ItemGroupCout[materialsk] / materialsv
      if resultcount < 0 then
        resultcount = count
      else
        resultcount = math.min(resultcount, count)
      end
    end
    if num ~= nil and 0 < num and num <= resultcount then
      resultcount = num
    end
    for materialsk, materialsv in pairs(materials) do
      local cont = resultcount * materialsv
      local item = dealbackpackdata[materialsk]
      if item == nil or cont < 1 then
        break
      end
      for itemid, itemcount in pairs(item) do
        if itemcount < cont then
          cont = cont - itemcount
          realMaterialVector[itemid] = itemcount
        else
          realMaterialVector[itemid] = cont
          break
        end
      end
    end
  else
    for materialsk, materialsv in pairs(materials) do
      if backpackData[materialsk] == nil then
        break
      end
      local count = backpackData[materialsk] / materialsv
      if resultcount < 0 then
        resultcount = count
      else
        resultcount = math.min(resultcount, count)
      end
    end
    if num ~= nil and 0 < num and num <= resultcount then
      resultcount = num
    end
    for materialsk, materialsv in pairs(materials) do
      local cont = resultcount * materialsv
      realMaterialVector[materialsk] = cont
    end
  end
  local result = {}
  result.resultcount = resultcount
  local materials = {}
  for k, v in pairs(realMaterialVector) do
    if type(k) == "number" then
      materials[tostring(k)] = v
    end
  end
  result.items = materials
  local jsmaterials = JSON:encode(result)
  return jsmaterials
end

_G.LuaCraftMgr = SandboxClass.CraftMgr:new()
