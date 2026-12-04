local CookbookModel = Class("CookbookModel", ClassList.UIBaseModel)

function CookbookModel:Create(param)
  return ClassList.CookbookModel.new(param)
end

function CookbookModel:Init(param)
  self.super:Init(param)
  self.cookbook = {}
  self.food = {}
  self.foodgroupids = {}
end

function CookbookModel:InitCookBookData()
  if #self.cookbook > 0 then
    return
  end
  self.cookbook = {}
  local num = DefMgr:getCookbookNum()
  local ableOPen = true
  for i = 1, num do
    local iteminfo = {}
    local def = DefMgr:getCookbookByIndex(i - 1)
    iteminfo.id = def.ID
    iteminfo.itemid = def.ResultID
    local types = def.Type
    local count = types:size() - 1
    ableOPen = false
    for k = 0, count do
      if types[k] == 7 then
        ableOPen = true
        break
      end
    end
    if ableOPen then
      iteminfo.materials = LuaCraftMgr:getCookbookCraftMap(def.ID)
      if WorldMgr and WorldManager.CheckIsUnlock then
        local uin = 0
        if not isAbroadEvn() then
          uin = GetMyUin()
        else
          uin = AccountManager:getUin()
        end
        iteminfo.isUnlock = WorldMgr:CheckIsUnlock(uin, def.ID)
      end
      table.insert(self.cookbook, iteminfo)
    end
  end
  table.sort(self.cookbook, function(a, b)
    if a.isUnlock and b.isUnlock then
      return a.itemid > b.itemid
    end
    if a.isUnlock then
      return true
    end
    return false
  end)
end

function CookbookModel:InitFoodData()
  if next(self.food) ~= nil then
    return
  end
  local data = {}
  local num = DefMgr:getFoodNum()
  for i = 1, num do
    local iteminfo = {}
    local def = DefMgr:getFoodDefByIndex(i - 1)
    if def.IngredientsType and def.IngredientsType == 0 then
      iteminfo.id = def.ID
      local info = self:GetItemInfo(iteminfo.id)
      iteminfo.showText = info.showText
      iteminfo.attributeStr = info.attributeStr
      iteminfo.ItemGroup = info.ItemGroup
      iteminfo.name = info.name
      if 0 < iteminfo.ItemGroup then
        table.insert(data, iteminfo)
      end
    end
  end
  for index, value in ipairs(data) do
    if self.food[value.ItemGroup] == nil then
      self.food[value.ItemGroup] = {}
      self.food[value.ItemGroup].id = value.ItemGroup
      local def = ItemDefCsv:get(value.ItemGroup)
      if def then
        self.food[value.ItemGroup].name = def.Name
      else
        self.food[value.ItemGroup].name = ""
      end
      self.food[value.ItemGroup].items = {}
      table.insert(self.foodgroupids, value.ItemGroup)
    end
    if value.id ~= value.ItemGroup then
      table.insert(self.food[value.ItemGroup].items, value)
    end
  end
end

function CookbookModel:GetFoodNum()
  return #self.foodgroupids
end

function CookbookModel:GetFoodGroupInfoByindex(index)
  local groupid = self.foodgroupids[index]
  if groupid then
    return self.food[groupid]
  end
  return nil
end

function CookbookModel:GetFoodGroupNum(id)
  if self.food[id] then
    return #self.food[id].items
  end
  return 0
end

function CookbookModel:GetFoodItemInfo(groupid, index)
  if self.food[groupid] then
    return self.food[groupid].items[index]
  end
  return nil
end

function CookbookModel:GetItemInfo(itemid)
  local iteminfo = {}
  iteminfo.id = itemid
  local showText = ""
  local itemDef = ItemDefCsv:get(itemid)
  if not itemDef then
    return nil
  end
  if itemDef.Desc ~= nil and itemDef.Desc ~= "" then
    local desc = itemDef.Desc
    local _, count = desc:gsub("%@item%_", "")
    print(count)
    local resultDesc = desc
    if 0 < count then
      for i = 1, count do
        local _, resultCount = resultDesc:gsub("%@item%_", "")
        if 0 < resultCount then
          local itemIdString = resultDesc:match("%@item%_.-%#")
          if itemIdString ~= nil and itemIdString ~= "" and string.len(itemIdString) > 7 then
            local itemId = itemIdString:sub(7, string.len(itemIdString) - 1)
            itemId = tonumber(itemId)
            if itemId == nil then
              return
            end
            local itemDef = ItemDefCsv:get(itemId)
            local repleaseName = itemDef and itemDef.Name or ""
            repleaseName = "%#c0aba1d" .. "  " .. repleaseName .. "%#n"
            local repleaseDesc = string.gsub(resultDesc, itemIdString, repleaseName, 1)
            resultDesc = repleaseDesc
          end
        end
      end
    end
    showText = GenerateUBBStr(resultDesc)
  end
  showText = string.gsub(showText, "\n", "<br/>")
  showText = GenerateUBBStr(showText) .. "<br/><input type='button'  width='10' height='10' /><br/>"
  iteminfo.showText = showText
  iteminfo.attributeStr = self:GetItemAttributeStr(itemid)
  iteminfo.ItemGroup = itemDef.ItemGroup
  iteminfo.name = itemDef.Name
  return iteminfo
end

function CookbookModel:GetItemAttributeStr(itemid)
  local attrTable = {}
  local attrNum = #attrTable
  local toolDef = DefMgr:getToolDef(itemid)
  if toolDef ~= nil then
    local atkpoint = 0
    if 0 <= toolDef.AttackType and toolDef.AttackType <= 1 then
      atkpoint = toolDef.Attacks[toolDef.AttackType]
    end
    if 0 < atkpoint then
      table.insert(attrTable, {
        attr = GetS(80325) .. "+" .. atkpoint,
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[3] then
      table.insert(attrTable, {
        attr = GetS(80304) .. "+" .. toolDef.Armors[3],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[0] then
      table.insert(attrTable, {
        attr = GetS(34239) .. "+" .. toolDef.Armors[0],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[1] then
      table.insert(attrTable, {
        attr = GetS(34240) .. "+" .. toolDef.Armors[1],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[2] then
      table.insert(attrTable, {
        attr = GetS(34241) .. "+" .. toolDef.Armors[2],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[9] then
      table.insert(attrTable, {
        attr = GetS(80305) .. "+" .. toolDef.Armors[9],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[6] then
      table.insert(attrTable, {
        attr = GetS(34244) .. "+" .. toolDef.Armors[6],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[4] then
      table.insert(attrTable, {
        attr = GetS(34242) .. "+" .. toolDef.Armors[4],
        attrType = "tool"
      })
    end
    if 0 < toolDef.Armors[5] then
      table.insert(attrTable, {
        attr = GetS(34243) .. "+" .. toolDef.Armors[5],
        attrType = "tool"
      })
    end
    if 0 < toolDef.MoveSpeed then
      table.insert(attrTable, {
        attr = GetS(80306) .. "+" .. toolDef.MoveSpeed,
        attrType = "tool"
      })
    end
    if 0 > toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80328) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.TemperatureDefense then
      table.insert(attrTable, {
        attr = GetS(80327) .. "+" .. math.abs(toolDef.TemperatureDefense),
        attrType = "tool"
      })
    end
    if 0 < toolDef.SwimSpeed then
      table.insert(attrTable, {
        attr = GetS(80310) .. "+" .. toolDef.SwimSpeed,
        attrType = "tool"
      })
    end
  end
  local foodDef = DefMgr:getFoodDef(itemid)
  if foodDef ~= nil then
    if 0 < foodDef.HealAmount then
      table.insert(attrTable, {
        attr = GetS(80312) .. "+" .. foodDef.HealAmount,
        attrType = "food"
      })
    end
    if 0 < foodDef.HealStamina then
      table.insert(attrTable, {
        attr = GetS(80313) .. "+" .. foodDef.HealStamina,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetShield then
      table.insert(attrTable, {
        attr = GetS(80314) .. "+" .. foodDef.GetShield,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetInsistence then
      table.insert(attrTable, {
        attr = GetS(80315) .. "+" .. foodDef.GetInsistence,
        attrType = "food"
      })
    end
    if 0 < foodDef.GetOxygen then
      table.insert(attrTable, {
        attr = GetS(80316) .. "+" .. foodDef.GetOxygen,
        attrType = "food"
      })
    end
    if 0 < foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. "+" .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
    if 0 > foodDef.AddTemperature then
      table.insert(attrTable, {
        attr = GetS(80326) .. foodDef.AddTemperature,
        attrType = "food"
      })
    end
  end
  attrNum = #attrTable
  local attrString = ""
  for i = 1, attrNum do
    print("show index:", i, " content:", attrTable[i].attr)
    local tmp_str = ""
    if attrTable[i].attrType == "tool" then
      tmp_str = "<font color='#FFE446' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    elseif attrTable[i].attrType == "food" then
      tmp_str = "<font color='#8DDF43' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    else
      tmp_str = "<font color='#00B0F0' size='17'>" .. attrTable[i].attr .. "</font><br/>"
      attrString = attrString .. tmp_str
    end
  end
  return attrString
end

function CookbookModel:GetCookBookByindex(index)
  return self.cookbook[index]
end

function CookbookModel:GetCookBookNum()
  return #self.cookbook
end

function CookbookModel:GetFoodItemUrl()
  return "ui://58vhss88sw1j1q"
end

function CookbookModel:GetTipUrl()
  return "ui://58vhss88vdqs12"
end

return CookbookModel
