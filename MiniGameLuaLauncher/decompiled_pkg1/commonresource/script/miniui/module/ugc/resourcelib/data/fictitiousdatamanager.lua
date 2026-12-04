local FictitiousDataManager = Class("FictitiousDataManager")
local instance

function FictitiousDataManager:GetInst()
  if instance == nil then
    instance = ClassList.FictitiousDataManager.instance()
  end
  return instance
end

local ResourceType = {
  statusid = {
    SourceID = 6,
    SourceValue = {
      [1151] = 61,
      [1150] = 62,
      [1152] = 63
    }
  },
  craftid = {
    SourceID = 10,
    SourceValue = {
      [1] = 81,
      [2] = 82,
      [3] = 83,
      [4] = 84,
      [5] = 85,
      [6] = 86
    }
  },
  furnaceid = {
    SourceID = 12,
    SourceValue = {
      [1] = 91,
      [2] = 92,
      [3] = 93,
      [4] = 94
    }
  }
}
local ItemizeMapCsvConfig = {
  statusid = {
    callfunc = "CreateBuffDef",
    getcount = function()
      return DefMgr:getStatusNum()
    end,
    getdef = function(ix)
      return DefMgr:getStatusDefByIndex(ix)
    end
  },
  craftid = {
    callfunc = "CreateCraftDef",
    getcount = function()
      return DefMgr:getCraftingDefNum()
    end,
    getdef = function(ix)
      return DefMgr:getCraftingDefByIndex(ix)
    end
  },
  furnaceid = {
    callfunc = "CreateFurnaceDef",
    getcount = function()
      return DefMgr:getFurnaceDefNum()
    end,
    getdef = function(ix)
      return DefMgr:getFurnaceDefByIndex(ix)
    end
  }
}

function FictitiousDataManager:Init()
  self.m_data = {}
  for key, value in pairs(ResourceType) do
    self.m_data[key] = {}
  end
end

function FictitiousDataManager:LoadData()
  self:ItemizeMapCsvDef()
end

function FictitiousDataManager:ClearData()
  self:Init()
end

function FictitiousDataManager:GetData()
  return self.m_data
end

function FictitiousDataManager:CreateBuffDef(buffdef)
  if not buffdef or not ResourceType.statusid.SourceValue[buffdef.AtkEffectTypeSID] then
    return nil
  end
  local desc = ""
  if buffdef.Desc ~= "" then
    desc = buffdef.Desc .. "\n"
  end
  for i = 1, MAX_BUFF_ATTRIBS do
    local tmp = buffdef.Status.EffInfo[i - 1]
    if tmp.CopyID > 0 then
      local descStr = GetInst("ModsLibDataManager"):GetStatusEffectDescStr(tmp)
      if descStr ~= "" then
        desc = desc .. descStr .. "\n"
      end
    end
  end
  local def = {
    SourceID = ResourceType.statusid.SourceID,
    SourceValue = buffdef.AtkEffectTypeSID,
    ID = buffdef.ID,
    Name = buffdef.Name,
    Des = desc,
    index = "buff_" .. buffdef.ID,
    Icon = buffdef.Status.IconID,
    edittype = buffdef.AtkEffectTypeSID
  }
  return def
end

function FictitiousDataManager:CreateCraftDef(craftdef)
  if not craftdef then
    return nil
  end
  if craftdef.ResultID == 0 then
    return nil
  end
  local edittype = 0
  if craftdef and craftdef.getEditTypeByIndex then
    edittype = craftdef:getEditTypeByIndex(0)
  else
    edittype = craftdef.EditType
  end
  if not ResourceType.craftid.SourceValue[edittype] then
    return nil
  end
  local name = ""
  local info = ItemDefCsv:get(craftdef.ResultID)
  if info then
    name = info.Name
  end
  local tps = {}
  for i = 0, 8 do
    if craftdef.MaterialID[i] ~= 0 and 0 < craftdef.MaterialCount[i] then
      local mdef = DefMgr:getItemDef(craftdef.MaterialID[i])
      if mdef then
        table.insert(tps, mdef.Name .. " x " .. craftdef.MaterialCount[i])
      end
    end
  end
  local desc = "[color=#FF8920]" .. GetS(1233) .. [[
[/color]
  ]]
  if 0 < #tps then
    local len = math.ceil(#tps / 2)
    for i = 1, #tps do
      desc = desc .. tps[i] .. " "
      if i % len == 0 then
        desc = desc .. [[

  ]]
      end
    end
  else
    desc = desc .. GetS(300043)
  end
  local def = {
    SourceID = ResourceType.craftid.SourceID,
    SourceValue = edittype,
    ID = craftdef.ID,
    Name = name,
    Des = desc,
    index = "craft_" .. craftdef.ID,
    Icon = craftdef.ResultID,
    edittype = edittype
  }
  return def
end

function FictitiousDataManager:CreateFurnaceDef(furnacedef)
  if not furnacedef or not ResourceType.furnaceid.SourceValue[furnacedef.EditType] then
    return nil
  end
  local desc = ""
  if furnacedef.Heat > 0 then
    desc = desc .. GetS(1248) .. ": " .. math.floor(furnacedef.Heat / 20) .. "s\n"
  end
  if 0 < furnacedef.ResultNum then
    local rdef = DefMgr:getItemDef(furnacedef.Result)
    if rdef then
      desc = desc .. GetS(1560) .. ":" .. rdef.Name .. " x " .. furnacedef.ResultNum .. "    "
    end
  else
    desc = desc .. GetS(1560) .. ": " .. GetS(300043) .. "    "
  end
  local furnname
  local rdef = DefMgr:getItemDef(furnacedef.MaterialID)
  if rdef then
    furnname = rdef.Name
  end
  local def = {
    SourceID = ResourceType.furnaceid.SourceID,
    SourceValue = furnacedef.EditType,
    ID = furnacedef.ID,
    Name = furnname or furnacedef.Name,
    Des = desc,
    index = "furnace_" .. furnacedef.ID,
    Icon = furnacedef.MaterialID,
    edittype = furnacedef.EditType
  }
  return def
end

function FictitiousDataManager:ItemizeMapCsvDef()
  for k, v in pairs(ItemizeMapCsvConfig) do
    local icount = v.getcount()
    for i = 0, icount - 1 do
      local ok, def = pcall(self[v.callfunc], self, v.getdef(i))
      if def and ok then
        table.insert(self.m_data[k], def)
        GetInst("ResourceLibDataManager"):AddFictitiousData("FictitiousDataManager", 1, def)
      end
    end
  end
end

function FictitiousDataManager:RestoreData(type, id)
  local def
  if type == "craft" then
    def = self:CreateCraftDef(DefMgr:getCraftingDef(id))
  elseif type == "furnace" then
    def = self:CreateFurnaceDef(DefMgr:getFurnaceDef(id))
  elseif type == "status" then
    def = self:CreateBuffDef(DefMgr:getBuffDef(id))
  end
  if def then
    GetInst("ResourceLibDataManager"):AddFictitiousData("FictitiousDataManager", 1, def)
  end
end
