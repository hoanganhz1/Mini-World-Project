local PluginDataManager = Class("PluginDataManager")
local instance

function PluginDataManager:GetInst()
  if instance == nil then
    instance = ClassList.PluginDataManager.instance()
  end
  return instance
end

local LibraryType = {MAPLIB = 1, ALLLIB = 2}
local ResourceType = {
  block = {
    SourceID = {1, 2}
  },
  actor = {
    SourceID = {1, 3}
  },
  item = {
    SourceID = {1, 4}
  },
  customui = {SourceID = 5},
  status = {
    SourceID = {6, 7}
  },
  plot = {SourceID = 9},
  craft = {
    SourceID = {10, 11}
  },
  furnace = {
    SourceID = {12, 13}
  },
  modpkg = {SourceID = 14},
  blueprint = {SourceID = 99}
}
local ItemizeMapLibConfig = {
  block = {
    callfunc = "CreateBlockDef",
    getcount = function()
      return ModMgr:getBlockCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetBlockDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetBlockDefById(id)
      end
    end
  },
  actor = {
    callfunc = "CreateActorDef",
    getcount = function()
      return ModMgr:getMonsterCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetMonsterDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetMonsterDefById(id)
      end
    end
  },
  item = {
    callfunc = "CreateItemDef",
    getcount = function()
      return ModMgr:getItemCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetItemDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetItemDefById(id)
      end
    end
  },
  craft = {
    callfunc = "CreateCraftDef",
    getcount = function()
      return ModMgr:getCraftCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetCraftingDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetCraftingDefById(id)
      end
    end
  },
  furnace = {
    callfunc = "CreateFurnaceDef",
    getcount = function()
      return ModMgr:getFurnaceCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetFurnaceDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetFurnaceDefById(id)
      end
    end
  },
  plot = {
    callfunc = "CreatePlotDef",
    getcount = function()
      return ModMgr:getPlotCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetNpcPlotDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetNpcPlotDefById(id)
      end
    end
  },
  status = {
    callfunc = "CreateBuffDef",
    getcount = function()
      return ModMgr:getStatusCount()
    end,
    getdef = function(ix)
      return ModMgr:tryGetStatusDefByIndex(ix)
    end,
    refish = function(uuid, id)
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        return gamemod:GetBuffDefById(id)
      end
    end
  },
  modpkg = {
    callfunc = "CreateModPkgDef",
    getcount = function()
      return ModMgr:getMapModCount()
    end,
    getdef = function(ix)
      return ModMgr:getMapModByIndex(ix)
    end,
    refish = function(uuid)
      return ModMgr:getMapModByUUID(uuid)
    end
  },
  customui = {
    callfunc = "CreateCustomuiDef",
    getcount = function()
      return UIProjectLibMgr:GetProjectCount(UILIBTYPE_MAP)
    end,
    getdef = function(ix)
      return UIProjectLibMgr:GetProjcetByIndex(UILIBTYPE_MAP, ix + 1)
    end
  },
  blueprint = {
    callfunc = "CreateBluePrintDef",
    getcount = function()
      return UGCBluePrintMgrIns:GetBluePrintNums(CustomBluePrint)
    end,
    getdef = function(ix)
      return UGCBluePrintMgrIns:GetBluePrint(CustomBluePrint, ix)
    end
  }
}
local ItemizeAllLibConfig = {
  block = {
    callfunc = "CreateBlockDef",
    getcount = function(gamemod)
      return gamemod:GetBlockDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetBlockDefByIndex(ix)
    end
  },
  actor = {
    callfunc = "CreateActorDef",
    getcount = function(gamemod)
      return gamemod:GetMonsterDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetMonsterDefByIndex(ix)
    end
  },
  item = {
    callfunc = "CreateItemDef",
    getcount = function(gamemod)
      return gamemod:GetItemDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetItemDefByIndex(ix)
    end
  },
  status = {
    callfunc = "CreateBuffDef",
    getcount = function(gamemod)
      return gamemod:GetStatusDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetBuffDefByIndex(ix)
    end
  },
  plot = {
    callfunc = "CreatePlotDef",
    getcount = function(gamemod)
      return gamemod:GetNpcPlotDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetNpcPlotDefByIndex(ix)
    end
  },
  craft = {
    callfunc = "CreateCraftDef",
    getcount = function(gamemod)
      return gamemod:GetCraftingDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetCraftingDefByIndex(ix)
    end
  },
  furnace = {
    callfunc = "CreateFurnaceDef",
    getcount = function(gamemod)
      return gamemod:GetFurnaceDefSize()
    end,
    getdef = function(gamemod, ix)
      return gamemod:GetFurnaceDefByIndex(ix)
    end
  },
  modpkg = {
    callfunc = "CreateModPkgDef",
    getcount = function()
      return ModMgr:getAllModCount()
    end,
    getdef = function(ix)
      return ModMgr:getMod(ix)
    end
  },
  customui = {
    callfunc = "CreateCustomuiDef",
    getcount = function()
      return UIProjectLibMgr:GetProjectCount(UILIBTYPE_RES)
    end,
    getdef = function(ix)
      return UIProjectLibMgr:GetProjcetByIndex(UILIBTYPE_RES, ix + 1)
    end
  },
  blueprint = {
    callfunc = "CreateBluePrintDef",
    getcount = function()
      return UGCBluePrintMgrIns:GetBluePrintNums(ResBluePrint)
    end,
    getdef = function(ix)
      return UGCBluePrintMgrIns:GetBluePrint(ResBluePrint, ix)
    end
  }
}
local RefishConfig = {
  block = {
    callfunc = "CreateBlockDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetBlockDefById(id)
      end
    end
  },
  actor = {
    callfunc = "CreateActorDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetMonsterDefById(id)
      end
    end
  },
  item = {
    callfunc = "CreateItemDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetItemDefById(id)
      end
    end
  },
  craft = {
    callfunc = "CreateCraftDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetCraftingDefById(id)
      end
    end
  },
  furnace = {
    callfunc = "CreateFurnaceDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetFurnaceDefById(id)
      end
    end
  },
  plot = {
    callfunc = "CreatePlotDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetNpcPlotDefById(id)
      end
    end
  },
  status = {
    callfunc = "CreateBuffDef",
    refish = function(gamemod, id)
      if gamemod then
        return gamemod:GetBuffDefById(id)
      end
    end
  },
  modpkg = {
    callfunc = "CreateModPkgDef",
    refish = function(uuid, libid)
      return libid == LibraryType.MAPLIB and ModMgr:getMapModByUUID(uuid) or ModMgr:getModByUUID(uuid)
    end
  }
}

function PluginDataManager:Init()
  self.m_EditorFlag = 0
end

function PluginDataManager:LoadData()
  self.m_acountuin = AccountManager:getUin()
  self:ItemizeMapLibMob()
  self:ItemizeAllLibMob()
  self:LoadUploadMOdPkg()
end

function PluginDataManager:ClearData()
  self:Init()
  self.m_acountuin = nil
end

function PluginDataManager:GetData()
end

local function GetModName(gamemod, defname)
  if not gamemod or not gamemod:isExportMod() then
    return defname
  end
  return defname .. "_" .. gamemod:getName()
end

function PluginDataManager:GetModColor(def)
  local color = 2
  if def.CopyID and def.CopyID > 0 then
    if def.gamemod then
      color = def.gamemod:GetAuthorUin() == self.m_acountuin and 3 or 4
      if def.gamemod:GetUUID() == ModMgr:getUserDefaultModUUID() then
        color = 3
      end
    elseif def.ModDescInfo then
      local uin = tonumber(def.ModDescInfo.author) or 0
      color = uin == self.m_acountuin and 3 or 4
      if uin == 0 then
        color = 3
      end
    end
  end
  return color
end

function PluginDataManager:GetPluginEdit(gamemod)
  if gamemod.GetOpenedit then
    if gamemod:GetAuthorUin() == self.m_acountuin then
      return 1
    else
      return gamemod:GetOpenedit() and 1 or -1
    end
  end
  return 0
end

function PluginDataManager:CreateModPkgDef(Mod, libaryid)
  if not Mod then
    return nil
  end
  if Mod:GetModType() == 1 then
    return nil
  end
  local uuid = Mod:getUUID()
  if uuid == ModMgr:getMapDefaultModUUID() or uuid == ModMgr:getUserDefaultModUUID() or uuid == ModMgr:getSurvivalMapDefaultModUUID() then
    return nil
  end
  local accountUin = AccountManager:getUin()
  local flag = PluginPackageFlag.LOCAL
  if string.find(Mod:getModDir(), "data/mods/") then
    flag = PluginPackageFlag.OFFICIAL
  elseif Mod:GetAuthorUin() ~= accountUin then
    flag = PluginPackageFlag.DOWNLOAD
  else
    local info = GetInst("ResourceService"):getOnePluginPackageUploadedInfo(uuid)
    if info then
      if info.use and tonumber(info.use) > 0 then
        flag = PluginPackageFlag.PUBLISHED
      else
        flag = PluginPackageFlag.UPLOADED
      end
    end
  end
  if IsPluginPackageInBanResList(uuid) then
    flag = PluginPackageFlag.BAN
  end
  local desc = libaryid == 2 and ModMgr:getModDescByUUID(uuid) or ModMgr:getMapModDescByUUID(uuid)
  local iconpath = ""
  if desc then
    if desc.iconPath ~= "" then
      iconpath = desc.iconPath
    else
      iconpath = desc.rootDir .. "/icon.png_"
    end
  end
  local forbidden = false
  if not string.find(Mod:getModDir(), "data/mods/") and not string.find(Mod:getModDir(), "data/modpkg/") then
    forbidden = not Mod:getEnableFlag()
  end
  local redExFlag = false
  if desc and Mod and not string.find(Mod:getModDir(), "data/mods/") then
    local oldMod = ModEditorMgr:getCurrentEditMod()
    local oldModDesc = ModEditorMgr:getCurrentEditModDesc()
    ModEditorMgr:requestEditMod(desc, Mod)
    local list = GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel()
    if list and 0 < #list then
      redExFlag = true
    else
      redExFlag = false
    end
    ModEditorMgr:requestEditMod(oldModDesc, oldMod)
  end
  local color = 4
  if desc.authorUin == self.m_acountuin then
    color = 3
  elseif desc.authorUin == 1000 then
    color = 1
  end
  local redFlag = self:CheckModPkgRed(uuid)
  local def = {
    SourceID = ResourceType.modpkg.SourceID,
    ID = uuid,
    Name = desc.name or Mod:getName(),
    Des = desc and desc.description or "",
    Status = flag,
    index = uuid,
    Icon = iconpath,
    Author = desc.authorUin,
    AuthorName = desc.author,
    Size = desc.size,
    forbidden = forbidden,
    importpkg = ModMgr:getMapModByUUID(uuid) and true or false,
    redExFlag = redExFlag,
    resId = desc.timeStamp,
    colorid = color,
    redFlag = redFlag,
    needDownload = false
  }
  return def
end

function PluginDataManager:CreateBlockDef(blockdef, libaryid)
  if not blockdef then
    return nil
  end
  local item = blockdef.gamemod:GetBlockItemDefById(blockdef.ID)
  if libaryid == 1 and not item then
    return
  else
  end
  local def = {
    SourceID = blockdef.CopyID <= 0 and ResourceType.block.SourceID[1] or ResourceType.block.SourceID[2],
    SourceValue = self:GetBlockSourceValue(blockdef, item),
    ID = blockdef.ID,
    Name = GetModName(blockdef.gamemod, blockdef.Name),
    Des = blockdef.MultiLangDesc,
    index = "block_" .. blockdef.ID,
    colorid = self:GetModColor(blockdef),
    forbidden = blockdef.gamemod:getIsDefDiscard(2, blockdef.ID, 1),
    uuid = blockdef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(blockdef.gamemod),
    CopyID = blockdef.CopyID
  }
  if blockdef.CopyID <= 0 and item and item.EXSortId then
    def.EXSortId = item.EXSortId
  end
  return def
end

function PluginDataManager:GetBlockSourceValue(def, itemdef)
  if itemdef and def.CopyID <= 0 then
    return itemdef.ResType
  end
  return 0
end

function PluginDataManager:CreateActorDef(actordef, libid)
  if not actordef then
    return nil
  end
  local itemdef
  if libid == 1 then
    if actordef.CopyID <= 0 then
      local itemid = 0
      itemid = 10000 + actordef.ID
      itemdef = ItemDefCsv:get(itemid)
    else
      local icount = actordef.gamemod:GetItemDefSize()
      for i = 1, icount do
        local def = actordef.gamemod:GetItemDefByIndex(i - 1)
        if def.InvolvedID == actordef.ID then
          itemdef = def
          break
        end
      end
    end
    if not itemdef then
      return nil
    end
  end
  local def = {
    SourceID = actordef.CopyID <= 0 and ResourceType.actor.SourceID[1] or ResourceType.actor.SourceID[2],
    SourceValue = self:GetActorSourceValue(actordef),
    ID = itemdef and itemdef.ID or actordef.ID,
    Name = GetModName(actordef.gamemod, actordef.Name),
    Des = actordef.Desc or "",
    index = "actor_" .. actordef.ID,
    colorid = self:GetModColor(actordef),
    forbidden = actordef.gamemod:getIsDefDiscard(3, actordef.ID, 1),
    uuid = actordef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(actordef.gamemod),
    CopyID = actordef.CopyID,
    InvolvedID = actordef.ID
  }
  if actordef.CopyID <= 0 and itemdef and itemdef.EXSortId then
    def.EXSortId = itemdef.EXSortId
  end
  return def
end

function PluginDataManager:GetActorSourceValue(def)
  if def.CopyID <= 0 then
    local mtype = def.TriggerType
    if mtype == 1 then
      return 21
    elseif mtype == 2 then
      return 22
    elseif mtype == 4 then
      return 23
    elseif mtype == 5 then
      return 24
    else
      return 21
    end
  end
  return 0
end

function PluginDataManager:CreateItemDef(itemdef)
  if not itemdef then
    return nil
  end
  if itemdef.InvolvedID ~= 0 then
    local actordef = DefMgr:getMonsterDef(itemdef.InvolvedID)
    if actordef then
      return nil
    end
    local indef = ItemDefCsv:get(itemdef.InvolvedID)
    if not indef then
      return nil
    end
  end
  local def = {
    SourceID = 0 >= itemdef.CopyID and ResourceType.item.SourceID[1] or ResourceType.item.SourceID[2],
    SourceValue = self:GetItemSourceValue(itemdef),
    ID = itemdef.ID,
    Name = GetModName(itemdef.gamemod, itemdef.Name),
    Des = itemdef.Desc or "",
    index = "item_" .. itemdef.ID,
    colorid = self:GetModColor(itemdef),
    forbidden = itemdef.gamemod:getIsDefDiscard(4, itemdef.ID, 1),
    uuid = itemdef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(itemdef.gamemod),
    CopyID = itemdef.CopyID
  }
  if 0 >= itemdef.CopyID and itemdef and itemdef.EXSortId then
    def.EXSortId = itemdef.EXSortId
  end
  return def
end

function PluginDataManager:GetItemSourceValue(def)
  if def.CopyID <= 0 then
    return def.ResType
  end
  return 0
end

function PluginDataManager:CreateBuffDef(buffdef, libaryid)
  if not buffdef then
    return nil
  end
  local uuid = buffdef.ModDescInfo.uuid
  local gamemod
  if uuid ~= "" then
    gamemod = libaryid == LibraryType.ALLLIB and ModMgr:getModByUUID(uuid) or ModMgr:getMapModByUUID(uuid)
  end
  if not gamemod then
    local defaultid = ModMgr:getUserDefaultModUUID()
    if uuid == defaultid then
      uuid = ModMgr:getMapDefaultModUUID()
      gamemod = ModMgr:getMapModByUUID(uuid)
      if not gamemod or not gamemod:GetBuffDefById(buffdef.ID) then
        return
      end
    else
      return
    end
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
    SourceID = buffdef.CopyID <= 0 and ResourceType.status.SourceID[1] or ResourceType.status.SourceID[2],
    SourceValue = self:GetBuffSourceValue(buffdef),
    ID = buffdef.ID,
    Name = GetModName(gamemod, buffdef.Name),
    Des = desc,
    index = "buff_" .. buffdef.ID,
    Icon = buffdef.Status.IconID,
    colorid = self:GetModColor(buffdef),
    forbidden = gamemod:getIsDefDiscard(8, buffdef.ID, 1),
    uuid = uuid,
    edittype = self:GetPluginEdit(gamemod),
    CopyID = buffdef.CopyID
  }
  return def
end

function PluginDataManager:GetBuffSourceValue(def)
  if def.CopyID <= 0 then
    return def.AtkEffectTypeSID
  end
  return 0
end

function PluginDataManager:CreatePlotDef(plotdef)
  if not plotdef then
    return nil
  end
  local desc = "[color=#FF8920]" .. GetS(11029) .. "[/color]\239\188\154"
  local actordef = DefMgr:getMonsterDef(plotdef.InteractID)
  if actordef then
    desc = desc .. actordef.Name .. "\n"
  else
    desc = desc .. "\n"
  end
  desc = ""
  local icount = plotdef:getDialogueNum()
  if 0 < icount then
    local dig = plotdef:getDialogueDef(0)
    if dig then
      desc = desc .. dig.Text
    end
  end
  local def = {
    SourceID = ResourceType.plot.SourceID,
    ID = plotdef.ID,
    Name = GetModName(plotdef.gamemod, plotdef.Name),
    Des = desc,
    index = "plot_" .. plotdef.ID,
    Icon = plotdef.Icon,
    colorid = self:GetModColor(plotdef),
    forbidden = plotdef.gamemod:getIsDefDiscard(7, plotdef.ID, 1),
    uuid = plotdef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(plotdef.gamemod),
    CopyID = plotdef.CopyID
  }
  return def
end

function PluginDataManager:CreateCraftDef(craftdef)
  if not craftdef then
    return nil
  end
  local name = ""
  local resultdef = DefMgr:getItemDef(craftdef.ResultID)
  if resultdef then
    name = GetModName(craftdef.gamemod, resultdef.Name)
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
    SourceID = 0 >= craftdef.CopyID and ResourceType.craft.SourceID[1] or ResourceType.craft.SourceID[2],
    SourceValue = self:GetCraftSourceValue(craftdef),
    ID = craftdef.ID,
    Name = name,
    Des = desc,
    index = "craft_" .. craftdef.ID,
    Icon = craftdef.ResultID,
    colorid = self:GetModColor(craftdef),
    forbidden = craftdef.gamemod:getIsDefDiscard(5, craftdef.ID, 1),
    uuid = craftdef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(craftdef.gamemod),
    CopyID = craftdef.CopyID
  }
  return def
end

function PluginDataManager:GetCraftSourceValue(def)
  if def.CopyID <= 0 then
    local edittype = 0
    if def.getEditTypeByIndex then
      edittype = def:getEditTypeByIndex(0)
    else
      edittype = def.EditType
    end
    return edittype
  end
  return 0
end

function PluginDataManager:CreateFurnaceDef(furnacedef)
  if not furnacedef then
    return nil
  end
  local name = ""
  local mdef = DefMgr:getItemDef(furnacedef.MaterialID)
  if mdef then
    name = GetModName(furnacedef.gamemod, mdef.Name)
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
  local def = {
    SourceID = 0 >= furnacedef.CopyID and ResourceType.furnace.SourceID[1] or ResourceType.furnace.SourceID[2],
    SourceValue = self:GetFurnaceSourceValue(furnacedef),
    ID = furnacedef.ID,
    Name = name,
    Des = desc,
    index = "furnace_" .. furnacedef.ID,
    Icon = furnacedef.MaterialID,
    colorid = self:GetModColor(furnacedef),
    forbidden = furnacedef.gamemod:getIsDefDiscard(6, furnacedef.ID, 1),
    uuid = furnacedef.gamemod:getUUID(),
    edittype = self:GetPluginEdit(furnacedef.gamemod),
    CopyID = furnacedef.CopyID
  }
  return def
end

function PluginDataManager:GetFurnaceSourceValue(def)
  if def.CopyID <= 0 then
    return def.EditType
  end
  return 0
end

function PluginDataManager:CreateCustomuiDef(uiproject)
  if not uiproject then
    return nil
  end
  local import = false
  local resid = uiproject:GetId()
  import = UIProjectLibMgr:GetProjcet(UILIBTYPE_MAP, resid) and true or false
  local def = {
    SourceID = ResourceType.customui.SourceID,
    ID = resid,
    Name = uiproject:GetName(),
    Des = "",
    index = resid,
    Icon = uiproject:GetPath() .. "/showPic.png_",
    Author = uiproject:GetAuthorUin(),
    AuthorName = uiproject:GetAuthorName(),
    Size = uiproject:GetDirSize(),
    importpkg = import,
    resId = uiproject:GetCreateTime(),
    edittime = uiproject:GetModifyTime(),
    edittype = 1
  }
  return def
end

function PluginDataManager:CreateBluePrintDef(pUgcBluePrint, libaryid)
  if not pUgcBluePrint then
    return nil
  end
  local localId = pUgcBluePrint:GetKey()
  local import = false
  local info, _ = GetInst("UgcBluePrintDataManager"):GetInfoFromMapById(localId)
  import = info and true or false
  local canUpload = false
  local canCancelUpload = false
  if libaryid == LibraryType.ALLLIB then
    local info = GetInst("UgcBluePrintService"):GetUploadInfoById(localId)
    if info then
      canCancelUpload = true
    else
      canUpload = true
      if GetInst("UgcBluePrintService"):IsInUploading(localId) then
        canUpload = false
      end
    end
  end
  local def = {
    ID = localId,
    SourceID = ResourceType.blueprint.SourceID,
    Name = pUgcBluePrint:GetName(),
    Des = "",
    index = localId,
    Icon = "",
    Author = 111,
    AuthorName = "",
    Size = 11,
    importpkg = import,
    resId = 11,
    edittime = 11,
    edittype = 1,
    manage = {2, 11},
    canUpload = canUpload,
    canCancelUpload = canCancelUpload,
    restype = CUSTOM_BLUE_PRINT
  }
  return def
end

function PluginDataManager:ItemizeAllLibMob()
  local lib = LibraryType.ALLLIB
  local uuid = ModMgr:getUserDefaultModUUID()
  local gamemod = ModMgr:getModByUUID(uuid)
  if gamemod then
    ModMgr:parseMod(false, gamemod)
  end
  local tab = {
    "block",
    "actor",
    "item",
    "craft",
    "furnace",
    "plot",
    "status",
    "modpkg",
    "customui",
    "blueprint"
  }
  for i = 1, #tab do
    local k = tab[i]
    local v = ItemizeAllLibConfig[k]
    if k == "modpkg" or k == "customui" or k == "blueprint" then
      local icount = v.getcount()
      for i = 0, icount - 1 do
        local ok, def = pcall(self[v.callfunc], self, v.getdef(i), lib)
        if ok and def then
          GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", lib, def)
        end
      end
    elseif gamemod then
      local icount = v.getcount(gamemod)
      for i = 0, icount - 1 do
        local ok, def = pcall(self[v.callfunc], self, v.getdef(gamemod, i), lib)
        if ok and def then
          GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", lib, def)
        end
      end
    end
  end
end

function PluginDataManager:ItemizeMapLibMob()
  local tab = {
    "block",
    "actor",
    "item",
    "craft",
    "furnace",
    "plot",
    "status",
    "modpkg",
    "customui",
    "blueprint"
  }
  local lib = LibraryType.MAPLIB
  for i = 1, #tab do
    local v = ItemizeMapLibConfig[tab[i]]
    local icount = v.getcount()
    for i = 0, icount - 1 do
      local ok, def = pcall(self[v.callfunc], self, v.getdef(i), lib)
      if ok and def then
        if def.importpkg ~= nil then
          def.importpkg = nil
        end
        GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", lib, def)
      end
    end
  end
end

function PluginDataManager:LoadUploadMOdPkg()
  local tab = {}
  local accountUin = AccountManager:getUin()
  local accountname = AccountManager:getNickName()
  local uploadlist = GetInst("ResourceService"):getPluginPackageUploadedList()
  for _, value in ipairs(uploadlist) do
    if value.uuid and not ModMgr:getModDescByUUID(value.uuid) then
      local flag = PluginPackageFlag.UPLOADED
      if value.use and tonumber(value.use) > 0 then
        flag = PluginPackageFlag.PUBLISHED
      end
      if IsPluginPackageInBanResList(value.uuid) then
        flag = PluginPackageFlag.BAN
      end
      local def = {
        SourceID = ResourceType.modpkg.SourceID,
        ID = value.uuid,
        Name = value.name .. "  (" .. GetS(33139) .. ")",
        Des = value.desc or "",
        Status = flag,
        index = value.uuid,
        Icon = "ui/snap_empty.png",
        Author = accountUin,
        AuthorName = accountname,
        Size = value.size,
        resId = value.id,
        colorid = 3,
        needDownload = true
      }
      GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", LibraryType.ALLLIB, def)
    end
  end
end

function PluginDataManager:SetEditorFlag(flag)
  self.m_EditorFlag = flag
end

function PluginDataManager:GetEditorFlag()
  return self.m_EditorFlag
end

function PluginDataManager:SetEditorPath(flag)
  self.m_EditorPath = flag
end

function PluginDataManager:GetEditorPath()
  return self.m_EditorPath
end

function PluginDataManager:RefreshEditPluginData(param)
  local libary = GetInst("ResourceLibDataManager"):GetLibrary()
  local config
  config = RefishConfig[param.type]
  if config then
    local uuid = param.uuid
    local ok, def
    if param.type == "modpkg" then
      ok, def = pcall(self[config.callfunc], self, config.refish(uuid, libary))
    else
      local gamemod = libary == LibraryType.MAPLIB and ModMgr:getMapModByUUID(uuid) or ModMgr:getModByUUID(uuid)
      ok, def = pcall(self[config.callfunc], self, config.refish(gamemod, param.id), libary)
    end
    if ok and def then
      if def.importpkg ~= nil then
        def.importpkg = nil
      end
      GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", libary, def, true)
    else
      print("ERROR RefreshEditPluginData ", param, def)
    end
  end
  self:SetEditorFlag(0)
end

function PluginDataManager:ReloadCustomUIData(libaryid)
  local key = "customui"
  local config = libaryid == 1 and ItemizeMapLibConfig[key] or ItemizeAllLibConfig[key]
  if config then
    local icount = config.getcount()
    for i = 0, icount - 1 do
      local ok, def = pcall(self[config.callfunc], self, config.getdef(i), libaryid)
      if ok and def then
        if libaryid == 1 then
          def.importpkg = nil
        end
        GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", libaryid, def)
      end
    end
  end
end

function PluginDataManager:ReloadModPkgData(libaryid)
  local key = "modpkg"
  local config = libaryid == 1 and ItemizeMapLibConfig[key] or ItemizeAllLibConfig[key]
  if config then
    local icount = config.getcount()
    for i = 0, icount - 1 do
      local ok, def = pcall(self[config.callfunc], self, config.getdef(i), libaryid)
      if ok and def then
        if libaryid == 1 then
          def.importpkg = nil
        end
        GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", libaryid, def)
      end
    end
  end
  if libaryid == 2 then
    self:LoadUploadMOdPkg()
  end
end

function PluginDataManager:ReloadBluePrintData(libaryid)
  local key = "blueprint"
  local config = libaryid == 1 and ItemizeMapLibConfig[key] or ItemizeAllLibConfig[key]
  if config then
    local icount = config.getcount()
    for i = 0, icount - 1 do
      local ok, def = pcall(self[config.callfunc], self, config.getdef(i), libaryid)
      if ok and def then
        if libaryid == 1 then
          def.importpkg = nil
        end
        def.manage = SceneEditorResourceDef:GetManage(def, libaryid)
        GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", libaryid, def)
      end
    end
  end
end

function PluginDataManager:RemovePluginData(libaryid, data)
  MessageBox(MessageBoxType.pluginForce, GetS(300059), function(btn)
    if ClientCurGame:isInGame() then
      EnterMainMenuInfo.ReLoadGame = {}
      EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
      HideUI2GoMainMenu()
      GetClientGameManagerPtr():gotoGame("MainMenuStage")
    end
  end)
end

function PluginDataManager:RemoveModPkgData(libaryid, data)
  if libaryid == 2 then
    for k, v in pairs(data) do
      if v then
        GetInst("ResourceLibDataManager"):RemoveDataByClassify(libaryid, v.page, v.firstClassify, v.uuid)
      end
    end
  end
end

function PluginDataManager:SnycPluginData(data)
  local uuid = ModMgr:getMapDefaultModUUID()
  local gamemod = ModMgr:getModByUUID(uuid)
  local modpkg = ModMgr:getModPkgByID(uuid)
  if modpkg then
    local key = ""
    for k, v in pairs(data) do
      key = v.key
      local cfg = RefishConfig[v.key]
      if cfg then
        local def = cfg.refish(gamemod, v.ID)
        if def then
          modpkg:parseNewPlugin(v.key, def.ID, v.EnglishName, false)
        else
          modpkg:parseSnycPlugin(v.key, v.EnglishName)
        end
      end
    end
    MessageBox(MessageBoxType.pluginForce, GetS(300060), function(btn)
      if ClientCurGame:isInGame() then
        EnterMainMenuInfo.ReLoadGame = {}
        EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
        HideUI2GoMainMenu()
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
      end
    end)
  end
end

function PluginDataManager:SnycModPkgData(libaryid, data)
  if libaryid == 1 then
    for k, v in pairs(data) do
      local uuid = v.uuid
      local gamemod = ModMgr:getMapModByUUID(uuid)
      if gamemod then
        local def = self:CreateModPkgDef(gamemod, 2)
        if def then
          GetInst("ResourceLibDataManager"):AddFictitiousData("PluginDataManager", 2, def)
        end
      end
    end
  end
end

function PluginDataManager:GetModPkgDef(uuid)
  local uuid = uuid
  local gamemod = ModMgr:getModByUUID(uuid)
  if gamemod then
    local def = self:CreateModPkgDef(gamemod, 2)
    if def then
      return def
    end
  end
end

function PluginDataManager:CheckModPkgRed(uuid)
  local mapmod
  if ModMgr.getModPkgByID then
    mapmod = ModMgr:getModPkgByID(uuid)
  else
    mapmod = ModMgr:getMapModByUUID(uuid)
  end
  if not mapmod then
    return false
  end
  return mapmod:getShowMainAcceSign(AcceSignType_RedPoint)
end

function PluginDataManager:BluePrintUpdateData(param)
  if not param or not param.itemData then
    return
  end
  local data = param.itemData
  local localId = data.resourceID
  if data then
    data.canUpload = false
    data.canCancelUpload = false
    local info = GetInst("UgcBluePrintService"):GetUploadInfoById(localId)
    if info then
      data.canCancelUpload = true
    else
      data.canUpload = true
      if GetInst("UgcBluePrintService"):IsInUploading(localId) then
        data.canUpload = false
      end
    end
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.refish_single_itemview, data)
end
