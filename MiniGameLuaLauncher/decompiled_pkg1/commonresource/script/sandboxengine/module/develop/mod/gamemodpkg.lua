local bit = require("bit")

local function GetLangJsonStr(str, lang)
  local tab = {
    "en_",
    "tw_",
    "tha_",
    "esn_",
    "ptb_",
    "fra_",
    "jpn_",
    "ara_",
    "kor_",
    "vie_",
    "rus_",
    "tur_",
    "ita_",
    "ger_",
    "ind_",
    "msa_"
  }
  if tab[lang] then
    return tab[lang] .. str
  end
  return str
end

local AllModPaths = {
  monsterdef = {
    "/behavior/actor",
    "addMonsterDef"
  },
  blockdef = {
    "/behavior/block",
    "addBlockDef"
  },
  itemdef = {
    "/behavior/item",
    "addItemDef"
  },
  furnacedef = {
    "/behavior/furnace",
    "addFurnaceDef"
  },
  buffdef = {
    "/behavior/buff",
    "addBuffDef"
  },
  npctaskdef = {
    "/behavior/task",
    "addNpcTaskDef"
  },
  craftdef = {
    "/behavior/crafting",
    "addCraftingDef"
  },
  npcplotdef = {
    "/behavior/plot",
    "addNpcPlotDef"
  },
  npcshopdef = {
    "/behavior/shop",
    "addNpcShopDef"
  },
  horsedef = {
    "/behavior/horse",
    "addHorseDef"
  },
  biomesdef = {
    "/behavior/biome",
    "addBiomeDef"
  },
  statusdef = {
    "/behavior/status",
    "addStatusDef"
  },
  oredef = {
    "/behavior/ore",
    "addOreDef"
  },
  physicsmatdef = {
    "/behavior/phy_mat",
    "addPhysicsMaterialDef"
  }
}
local GameModPkg = SandboxClass:Class("GameModPkg")

function GameModPkg:constructor(param, parsetype, flags)
  self._mgr = GameModPkg
  self._cptr = param
  self.parsetype = parsetype
  self.parseflags = flags
  self.ItemSkills = {}
  self.MonsterAIs = {}
  self.AcceSignList = {}
  self.DefDiscards = {}
  self.modCount = 0
  setmetatable(self, {
    __index = function(t, k)
      if t._mgr[k] then
        return t._mgr[k]
      end
      local cmgr = param
      local f = cmgr and cmgr[k]
      if type(f) == "function" then
        return function(self, ...)
          return f(cmgr, ...)
        end
      elseif param[k] ~= nil then
        return param[k]
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
end

function GameModPkg:checkActorCopyID(actorid)
  local num = DefMgr:getAntiCrackToLoadNum()
  for i = 1, num do
    local anticrack = DefMgr:getAntiCrackToLoadDef(i - 1)
    if anticrack and anticrack.Type == 3 and anticrack.ID == actorid then
      return 3400
    end
  end
  return actorid
end

function GameModPkg:checkActorModel(model)
  local modelid = tonumber(model) or 0
  if not modelid then
    return model
  end
  local num = DefMgr:getAntiCrackToLoadNum()
  for i = 1, num do
    local anticrack = DefMgr:getAntiCrackToLoadDef(i - 1)
    if anticrack and anticrack.Type == 0 and anticrack.ID == modelid then
      return "100026"
    end
  end
  return model
end

function GameModPkg:loadSlotJsonObj(classname, filename)
  if not AllModPaths[classname] or self._cptr:getIsCCModType(CCModType_LibPool) then
    return
  end
  local path = self._cptr:getModDir() .. AllModPaths[classname][1] .. "/" .. filename .. ".json"
  local ret, content = ModMgr:readModJsonFileByPath(path, self._cptr:GetEncryptFlag())
  if ret then
    return json2table(content)
  end
end

function GameModPkg:saveSlot(classname, content, filename)
  if not AllModPaths[classname] or self._cptr:getIsCCModType(CCModType_LibPool) then
    return
  end
  local path = self._cptr:getModDir() .. AllModPaths[classname][1] .. "/" .. filename .. ".json"
  local ret, content = ModMgr:writeModJsonFileByPath(path, content, self._cptr:GetEncryptFlag())
end

function GameModPkg:_Content2Tab(content)
  local tab = json2table(content)
  if content ~= "" and next(tab) == nil then
    local ix1, ix2 = string.find(content, [[
,[ ]*[
]*[	]*}]])
    if ix1 and ix2 then
      content = string.sub(content, 1, ix1 - 1) .. string.sub(content, ix2)
      tab = json2table(content)
    end
    ix1, ix2 = string.find(content, [=[
,[ ]*[
]*[	]*]]=])
    if ix1 and ix2 then
      content = string.sub(content, 1, ix1 - 1) .. string.sub(content, ix2)
      tab = json2table(content)
    end
    if next(tab) == nil then
      local jstab = jsonxxObject:new()
      local ret = jstab:parse(content)
      if ret then
        tab = jstab:toTable()
      end
      jstab:delete()
    end
  end
  return tab
end

function GameModPkg:parseMod(classname)
  local value = AllModPaths[classname]
  if value then
    local path = self._cptr:getModDir()
    local entry = self._cptr:GetEncryptFlag()
    local isentryed = self._cptr:GetEncrypted()
    local dir = path .. value[1]
    local modstate = string.find(path, "mods")
    local modpkgstate = string.find(path, "modpkg")
    if gFunc_isStdioDirExist(dir) then
      local files = ModFileMgr:getModFile(dir)
      local icount = files:getcount()
      for i = 1, icount do
        local file = files:getPathIndex(i - 1)
        local filedir = dir .. "/" .. file .. ".json"
        local ret, content = ModMgr:readModJsonFileByPath(filedir, entry)
        if ret and ClassList[classname] then
          if isentryed then
            local decryptContent = ModMgr:DecryptAsString(self._cptr, filedir)
            if decryptContent ~= "" then
              content = decryptContent
            end
            content = ModMgr:delcomma(content)
          end
          local modstype = string.sub(value[1], 11)
          local modname
          if modstate then
            modname = "mod_" .. modstype .. "_" .. file .. "_"
          end
          if modpkgstate then
            modname = string.sub(path, modpkgstate + 7) .. "_" .. modstype .. "_" .. file .. "_"
          end
          local tab = json2table(content)
          if content ~= "" and next(tab) == nil then
            local ix1, ix2 = string.find(content, [[
,[ ]*[
]*[	]*}]])
            if ix1 and ix2 then
              content = string.sub(content, 1, ix1 - 1) .. string.sub(content, ix2)
              tab = json2table(content)
            end
            ix1, ix2 = string.find(content, [=[
,[ ]*[
]*[	]*]]=])
            if ix1 and ix2 then
              content = string.sub(content, 1, ix1 - 1) .. string.sub(content, ix2)
              tab = json2table(content)
            end
            if next(tab) == nil then
              local jstab = jsonxxObject:new()
              local ret = jstab:parse(content)
              if ret then
                tab = jstab:toTable()
              end
              jstab:delete()
            end
          end
          if next(tab) ~= nil then
            local def = ClassList[classname].new()
            local ret = def:parseObj(self, tab, file, self.parsetype, modname)
            local fuc = self._cptr[value[2]]
            if ret == true and fuc and def._cptr then
              if fuc then
                fuc(self._cptr, def._cptr)
                self.modCount = self.modCount + 1
              end
            elseif not string.find(filedir, "userdefault_") then
              print(" Parse ", filedir)
            end
          elseif not string.find(filedir, "Material_") then
            print(" json ", filedir)
          end
        end
      end
    end
  end
end

function GameModPkg:parseModLogicFile(mod)
  if not mod then
    return
  end
  mod:parseLogicContent()
end

function GameModPkg:parseAllMod()
  self.modCount = 0
  local mod = self._cptr
  mod:setParsedFlag(true)
  mod:clearCustomResInfo()
  for key, value in pairs(AllModPaths) do
    self:parseMod(key)
  end
  self:parseModLogicFile(mod)
  mod:replaceIdByEnglishName()
  if mod:GetUUID() ~= ModMgr:getUserDefaultModUUID() then
    self:ParseModeSkill()
  end
end

function GameModPkg:parseModInfo()
  local mod = self._cptr
  local path = mod:getModDir()
  local encry = false
  local modpkgstate = string.find(path, "modpkg")
  local modpkgName = "nil"
  local modpkg_name = "nil_name"
  local modpkg_desc = "nil_desc"
  if modpkgstate then
    modpkgName = string.sub(path, modpkgstate + 7) .. "_pack_manifest"
    modpkg_name = modpkgName .. "_name"
    modpkg_desc = modpkgName .. "_description"
  end
  if string.find(path, "modpkg") then
    encry = true
  end
  local ret, content = ModMgr:readModJsonFileByPath(path .. "/pack_manifest.json", encry)
  if not ret then
    return false
  end
  local jstab = json2table(content)
  local needWriteBack = true
  local lang = IWorldConfig:getInstance():getGameData("lang")
  mod:SetAuthorUin(AccountManager:getUin())
  mod:SetAuthorName(AccountManager:getNickName())
  if jstab[GetLangJsonStr("name", lang)] then
    mod:SetName(jstab[GetLangJsonStr("name", lang)])
    local modpkgn = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, modpkg_name, jstab[GetLangJsonStr("name", lang)])
    mod:SetName(modpkgn or "")
  else
    mod:SetName(jstab.name or "")
    local modpkgn = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, modpkg_name, jstab.name)
    mod:SetName(modpkgn or "")
  end
  mod:SetModType(jstab.mod_type or 0)
  if jstab.uuid then
    mod:SetUUID(jstab.uuid)
  end
  if jstab.authoruin then
    mod:SetAuthorUin(jstab.authoruin)
    needWriteBack = false
  end
  if jstab[GetLangJsonStr("description", lang)] then
    mod:SetDescription(jstab[GetLangJsonStr("description", lang)])
    local modpkgd = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, modpkg_desc, jstab[GetLangJsonStr("description", lang)])
    mod:SetDescription(modpkgd or "")
  else
    mod:SetDescription(jstab.description or "")
    local modpkgd = WorldStringTranslateMgr:getTransStrByKey(TRANSLATE_TYPE_MOD, modpkg_desc, jstab.description)
    mod:SetDescription(modpkgd or "")
  end
  if jstab.pack_version then
    mod:setPackVersion(GetClientInfo():clientVersionFromStr(jstab.pack_version))
  end
  if jstab.api_version then
    mod:setAPIVersion(GetClientInfo():clientVersionFromStr(jstab.api_version))
  end
  if jstab[GetLangJsonStr("author", lang)] then
    mod:SetAuthorName(jstab[GetLangJsonStr("author", lang)])
  end
  if jstab.blockid_count_requset then
    mod.m_IdAllocateInfo[0].idCountRequset = jstab.blockid_count_requset
  end
  mod:setHeadIconIndex(jstab.author_head_iconindex or 999)
  if jstab.monsterid_count_requset then
    mod.m_IdAllocateInfo[1].idCountRequset = jstab.monsterid_count_requset
  end
  if jstab.open_edit ~= nil then
    if type(jstab.open_edit) == "boolean" then
      mod:SetOpenedit(jstab.open_edit)
    else
      mod:SetOpenedit(true)
    end
  end
  if jstab.standalone ~= nil then
    if type(jstab.standalone) == "boolean" then
      mod:SetStandalone(jstab.standalone)
    else
      mod:SetStandalone(false)
    end
  end
  if jstab.encrypted ~= nil then
    if type(jstab.encrypted) == "boolean" then
      mod:SetEncrypted(jstab.encrypted)
    else
      mod:SetEncrypted(false)
    end
  end
  if jstab.allocated_id_count then
    local icount = jstab.allocated_id_count
    if mod:GetUUID() == ModMgr:getUserDefaultModUUID() then
      ModMgr:setUserModNewIdAllocated(icount)
    end
  end
  mod:SetCreateTime(jstab.timeStamp or 0)
  mod:SetPicMd5(jstab.picMd5 or "")
  if needWriteBack and mod:GetUUID() == ModMgr:getUserDefaultModUUID() then
    jstab.authoruin = mod:GetAuthorUin()
    jstab.author = mod:GetAuthorName()
    local content = table2json(jstab)
    if content ~= "" then
      ModMgr:writeModJsonFileByPath(path .. "/pack_manifest.json", content, mod:GetEncrypted())
    end
  end
  local ret, content = ModMgr:readModJsonFileByPath(path .. "/custommodelref.json")
  if ret then
    local jstab = json2table(content)
    if jstab.cmrefs then
      for k, v in pairs(jstab.cmrefs) do
        if v.file_name and v.refnum then
          mod:addCustomModelRef(1, v.file_name, false)
        end
      end
    end
  end
end

function GameModPkg:ParseMapModPkgs()
  local mod = self._cptr
  local path = mod:getModDir()
  local encry = false
  if string.find(path, "modpkg") then
    encry = true
  end
  local ret, content = ModMgr:readModJsonFileByPath(path .. "/pack_disables.json", encry)
  local jstab = json2table(content)
  if next(jstab) then
    self:parseDiscards(jstab)
  end
  if mod:isExportMod() then
    local ret, content = ModMgr:readModJsonFileByPath(path .. "/sign_manifest.json", encry)
    if ret then
      local jstab = json2table(content)
      self:parseAcceSignList(jstab.redsign)
    end
  end
end

function GameModPkg:parseExportAlloctId()
  if not self._cptr:isExportMod() then
    return
  end
end

function GameModPkg:parseDiscards(jstab)
  if jstab then
    self._cptr:resetEnableMod(DefDisCardType_Static)
    if jstab.data then
      for k, v in pairs(jstab.data) do
        for i = 1, #v do
          if 0 < v[i] then
            self._cptr:setDefDiscard(k, v[i], DefDisCardType_Static)
          end
        end
      end
    end
    return true
  end
  return false
end

function GameModPkg:parseAcceSignList(jstab)
  if jstab then
    self.AcceSignList = {}
    for k, v in pairs(jstab) do
      self.AcceSignList[k] = v or 0
    end
  end
end

function GameModPkg:getShowMainAcceSign(type)
  for k, v in pairs(self.AcceSignList) do
    local num = bit.band(v, type)
    if 0 < num then
      return true
    end
  end
  return false
end

function GameModPkg:getShowTabsAcceSign(type, modtype)
  if modtype == nil then
    return false
  end
  local v = self.AcceSignList[modtype]
  if v then
    local num = bit.band(v, type)
    if 0 < num then
      return true
    end
  end
  return false
end

function GameModPkg:getShowCellAcceSign(type, modtype, defId)
  if modtype and defId then
    modtype = modtype .. "-" .. defId
  end
  return self:getShowTabsAcceSign(type, modtype)
end

function GameModPkg:setShowCellAcceSign(signtype, modtype, defId, showFlag)
  if modtype and defId then
    modtype = modtype .. "-" .. defId
  end
  local val = self.AcceSignList[modtype] or 0
  local val2 = val
  if showFlag then
    val2 = bit.bor(val2, signtype)
  else
    val2 = bit.band(val2, bit.bnot(signtype))
  end
  if val == val2 then
    return
  end
  self.AcceSignList[modtype] = val2
  if not showFlag then
    for k, v in pairs(self.AcceSignList) do
      if v == 0 then
        self.AcceSignList[k] = nil
      end
    end
  end
  local tab = {}
  tab.redsign = self.AcceSignList
  if next(tab) then
    local path = self._cptr:getModDir()
    path = path .. "/sign_manifest.json"
    ModMgr:writeModJsonFileByPath(path, table2json(tab), self._cptr:GetEncrypted())
  end
end

function GameModPkg:convertNpcPlotOrTask(type)
  if not self._cptr then
    return
  end
  local mod = self._cptr
  local jstab
  local needSaveJson = false
  local bMapExport = mod:isExportMod() and not mod:getIsCCModType(CCModType_LibPool)
  local foreign_id = 0
  if type == -1 then
    self:convertNpcPlotOrTask(0)
    self:convertNpcPlotOrTask(1)
  end
  if type == 0 then
    local icount = mod:GetNpcPlotDefSize()
    for i = 1, icount do
      local def = mod:GetNpcPlotDefByIndex(i - 1)
      if def then
        needSaveJson = false
        foreign_id = def.InteractID
        if 0 < foreign_id then
          if foreign_id >= USER_MOD_NEWID_BASE then
            def.InteractID = ModMgr:foreignNpcPlotId2InnerId(def, foreign_id, 3402, mod, CustomMonster)
          elseif foreign_id < 3000 and bMapExport then
            local tid = mod:InnerId2OldKey(CustomMonster, foreign_id)
            def.InteractID = ModMgr:key2InnerId(tid, 3402, CustomMonster, mod)
            if foreign_id ~= def.InteractID then
              needSaveJson = true
              if jstab == nil then
                jstab = self:loadSlotJsonObj("npcplotdef", def.EnglishName)
              end
              if jstab and jstab.property.interact_id then
                jstab.property.interact_id = def.InteractID
              end
            end
          end
          def.InteractID = ModMgr:idValidate(CustomMonster, def.InteractID, mod, 3402)
        end
        local tcount = def:getConditionNum()
        for j = 1, tcount do
          local sdef = def:getConditionDef(j - 1)
          if sdef then
            local scount = sdef:GetTaskIDsNum()
            for a = 1, scount do
              foreign_id = sdef:GetTaskIDByIndex(a - 1)
              if foreign_id >= USER_MOD_NEWID_BASE then
                sdef:setTaskID(a - 1, ModMgr:foreignNpcPlotId2InnerId(def, foreign_id, 1, mod))
              elseif bMapExport then
                local tid = mod:InnerId2OldKey(CustomPlot, foreign_id)
                sdef:setTaskID(a - 1, ModMgr:key2InnerId(tid, foreign_id, CustomPlot, mod))
                if foreign_id ~= sdef:GetTaskIDByIndex(a - 1) then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npcplotdef", def.EnglishName)
                  end
                  local idname = "task_id" .. a
                  if jstab and jstab.property and jstab.property.condition and jstab.property.condition[idname] then
                    jstab.property.condition[idname] = sdef:GetTaskIDByIndex(a - 1)
                  end
                end
              end
              foreign_id = sdef:GetTaskIDByIndex(a - 1)
              sdef:setTaskID(a - 1, ModMgr:idValidate(CustomPlot, foreign_id, mod, 1))
            end
            if 0 <= sdef.ItemID then
              foreign_id = sdef.ItemID
              if foreign_id >= USER_MOD_NEWID_BASE then
                sdef.ItemID = ModMgr:foreignNpcPlotId2InnerId(def, foreign_id, 11202, mod)
              elseif 4096 < foreign_id and foreign_id < 10000 and bMapExport then
                local tid = mod:InnerId2OldKey(CustomItem, foreign_id)
                sdef.ItemID = ModMgr:key2InnerId(tid, 11202, CustomItem, mod)
                if foreign_id ~= sdef.ItemID then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npcplotdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.condition and jstab.property.condition.item_id then
                    jstab.property.condition.item_id = sdef.ItemID
                  end
                end
              end
              sdef.ItemID = ModMgr:idValidate(CustomItem, sdef.ItemID, mod, 11202)
            end
          end
        end
        local tcount = def:getDialogueNum()
        for j = 1, tcount do
          local sdef = def:getDialogueDef(j - 1)
          if sdef then
            local scount = sdef:getAnswerNum()
            for a = 1, scount do
              local asdef = sdef:getAnswerDef(a - 1)
              if asdef and asdef.FuncType == ANSWER_TASK then
                foreign_id = asdef.Val
                if 0 < foreign_id then
                  if foreign_id >= USER_MOD_NEWID_BASE then
                    asdef.Val = ModMgr:foreignNpcPlotId2InnerId(def, foreign_id, 1, mod)
                  elseif bMapExport then
                    local tid = mod:InnerId2OldKey(CustomTask, foreign_id)
                    asdef.Val = ModMgr:key2InnerId(tid, foreign_id, CustomTask, mod)
                    if foreign_id ~= asdef.Val then
                      needSaveJson = true
                      if jstab == nil then
                        jstab = self:loadSlotJsonObj("npcplotdef", def.EnglishName)
                      end
                      if jstab and jstab.property and jstab.property.content and jstab.property.condition.content and jstab.property.condition.answer then
                        jstab.property.condition.answer[a].Val = asdef.Val
                      end
                    end
                  end
                  asdef.Val = ModMgr:idValidate(CustomTask, asdef.Val, mod, 1)
                end
              end
            end
          end
        end
        local tcount = def:getCreateTaskIDNum()
        for j = 1, tcount do
          foreign_id = def:getCreateTaskID(j - 1)
          if 0 < foreign_id then
            if foreign_id >= USER_MOD_NEWID_BASE then
              def:setCreateTaskID(j - 1, ModMgr:foreignNpcPlotId2InnerId(def, foreign_id, 1, mod))
            elseif bMapExport then
              local tid = mod:InnerId2OldKey(CustomTask, foreign_id)
              def:setCreateTaskID(j - 1, ModMgr:key2InnerId(tid, foreign_id, CustomTask, mod))
              if foreign_id ~= def:getCreateTaskID(j - 1) then
                needSaveJson = true
                if jstab == nil then
                  jstab = self:loadSlotJsonObj("npcplotdef", def.EnglishName)
                end
                if jstab and jstab.property and jstab.property.create_taskids then
                  jstab.property.create_taskids[j] = def:getCreateTaskID(j - 1)
                end
              end
            end
            def:setCreateTaskID(j - 1, ModMgr:idValidate(CustomTask, def:getCreateTaskID(j - 1), mod, 1))
          end
        end
      end
      if needSaveJson and jstab then
        self:saveSlot("npcplotdef", table2json(jstab), def.EnglishName)
      end
    end
  elseif type == 1 then
    local icount = mod:GetNpcTaskDefSize()
    for i = 1, icount do
      local def = mod:GetNpcTaskDefByIndex(i - 1)
      if def then
        needSaveJson = false
        foreign_id = def.InteractID
        if 0 < foreign_id then
          if foreign_id >= USER_MOD_NEWID_BASE then
            def.InteractID = ModMgr:foreignNpcTaskId2InnerId(def, foreign_id, 3402, mod, CustomMonster)
          elseif foreign_id < 3000 and bMapExport then
            local tid = mod:InnerId2OldKey(CustomMonster, foreign_id)
            def.InteractID = ModMgr:key2InnerId(tid, 3402, CustomMonster, mod)
            if foreign_id ~= def.InteractID then
              needSaveJson = true
              if jstab == nil then
                jstab = self:loadSlotJsonObj("npctaskdef", def.EnglishName)
              end
              if jstab and jstab.property.interact_id then
                jstab.property.interact_id = def.InteractID
              end
            end
          end
          def.InteractID = ModMgr:idValidate(CustomMonster, def.InteractID, mod, 3402)
        end
        local tcount = def:getTaskContentDeNum()
        for j = 1, tcount do
          local sdef = def:getTaskContentDef(j - 1)
          if sdef then
            if sdef.Type == KILL_MOB then
              foreign_id = sdef.ID
              if 0 < foreign_id then
                if foreign_id >= USER_MOD_NEWID_BASE then
                  sdef.ID = ModMgr:foreignNpcTaskId2InnerId(def, foreign_id, 3402, mod, CustomMonster)
                elseif foreign_id < 3000 and bMapExport then
                  local tid = mod:InnerId2OldKey(CustomMonster, foreign_id)
                  sdef.ID = ModMgr:key2InnerId(tid, 3402, CustomMonster, mod)
                  if foreign_id ~= sdef.ID then
                    needSaveJson = true
                    if jstab == nil then
                      jstab = self:loadSlotJsonObj("npctaskdef", def.EnglishName)
                    end
                    if jstab and jstab.property and jstab.property.taskcontent and jstab.property.taskcontent[j] and jstab.property.taskcontent[j].id then
                      jstab.property.taskcontent[j].id = sdef.ID
                    end
                  end
                end
                sdef.ID = ModMgr:idValidate(CustomMonster, sdef.ID, mod, 3402)
              end
            elseif sdef.Type == PAY_ITEM then
              foreign_id = sdef.ID
              if 0 < foreign_id then
                if foreign_id >= USER_MOD_NEWID_BASE then
                  sdef.ID = ModMgr:foreignNpcTaskId2InnerId(def, foreign_id, 11202, mod)
                elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
                  local iType = 4096 < foreign_id and CustomItem or CustomBlock
                  local tid = mod:InnerId2OldKey(iType, foreign_id)
                  sdef.ID = ModMgr:key2InnerId(tid, 4096 < foreign_id and 11202 or 101, iType, mod)
                  if foreign_id ~= sdef.ID then
                    needSaveJson = true
                    if jstab == nil then
                      jstab = self:loadSlotJsonObj("npctaskdef", def.EnglishName)
                    end
                    if jstab and jstab.property and jstab.property.taskcontent and jstab.property.taskcontent[j] and jstab.property.taskcontent[j].id then
                      jstab.property.taskcontent[j].id = sdef.ID
                    end
                  end
                end
                if sdef.ID > 2000 and 4096 > sdef.ID then
                  sdef.ID = ModMgr:idValidate(CustomBlock, sdef.ID, mod, 101)
                elseif 4096 < sdef.ID then
                  sdef.ID = ModMgr:idValidate(CustomItem, sdef.ID, mod, 11202)
                end
              end
            end
          end
        end
        local tcount = def:getTaskRewardDeNum()
        for j = 1, tcount do
          local sdef = def:getTaskRewardDef(j - 1)
          if sdef and sdef.Type == 0 then
            foreign_id = sdef.ID
            if 0 < foreign_id then
              if foreign_id >= USER_MOD_NEWID_BASE then
                sdef.ID = ModMgr:foreignNpcTaskId2InnerId(def, foreign_id, 11202, mod)
              elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
                local iType = 4096 < foreign_id and CustomItem or CustomBlock
                local tid = mod:InnerId2OldKey(iType, foreign_id)
                sdef.ID = ModMgr:key2InnerId(tid, 4096 < foreign_id and 11202 or 101, iType, mod)
                if foreign_id ~= sdef.ID then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npctaskdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.taskreward and jstab.property.taskreward[j] and jstab.property.taskreward[j].id then
                    jstab.property.taskreward[j].id = sdef.ID
                  end
                end
              end
              if sdef.ID > 2000 and 4096 > sdef.ID then
                sdef.ID = ModMgr:idValidate(CustomBlock, sdef.ID, mod, 101)
              elseif 4096 < sdef.ID then
                sdef.ID = ModMgr:idValidate(CustomItem, sdef.ID, mod, 11202)
              end
            end
          end
        end
      end
      if needSaveJson and jstab then
        self:saveSlot("npctaskdef", table2json(jstab), def.EnglishName)
      end
    end
  end
end

function GameModPkg:convertModParam()
  if not self._cptr or self._cptr:GetUUID() == ModMgr:getUserDefaultModUUID() then
    return
  end
  local mod = self._cptr
  local foreign_id = 0
  local inner_id = 0
  local iType = 0
  local needSaveJson = false
  local bMapExport = mod:isExportMod() and not mod:getIsCCModType(CCModType_LibPool)
  local jstab
  self._cptr:ClearItemSkill()
  local icount = mod:GetItemDefSize()
  for i = 1, icount do
    local def = mod:GetItemDefByIndex(i - 1)
    jstab = nil
    if def then
      needSaveJson = false
      if def.Type == ITEM_TYPE_TOOL or def.Type == ITEM_TYPE_BOW or def.Type == ITEM_TYPE_PROJECTILE or def.Type == ITEM_TYPE_EQUIP or def.Type == ITEM_TYPE_TOOL_PROJECTILE then
        local tooldef = mod:GetToolDefById(def.ID)
        if tooldef then
          for j = 1, 6 do
            foreign_id = tooldef.RepairId[j - 1]
            if foreign_id >= USER_MOD_NEWID_BASE then
              tooldef.RepairId[j - 1] = ModMgr:foreignItemId2InnerId(def, foreign_id, 411, mod)
            elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
              local itype = 4096 < foreign_id and CustomItem or CustomBlock
              local itid = mod:InnerId2OldKey(itype, foreign_id)
              tooldef.RepairId[j - 1] = ModMgr:key2InnerId(itid, 411, iType, mod)
              if foreign_id ~= tooldef.RepairId[j - 1] then
                needSaveJson = true
                if jstab == nil then
                  jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                end
                if jstab and jstab.property then
                  local name = "tool_repareid" .. j
                  if jstab.property[name] then
                    jstab.property[name] = tooldef.RepairId[j - 1]
                  end
                end
              end
            end
            if tooldef.RepairId[j - 1] and 0 < tooldef.RepairId[j - 1] then
              tooldef.RepairId[j - 1] = ModMgr:idValidate(CustomItem, tooldef.RepairId[j - 1], mod, 411)
            end
          end
          foreign_id = tooldef.ConsumeID
          if foreign_id ~= -1 then
            if foreign_id >= USER_MOD_NEWID_BASE then
              tooldef.ConsumeID = ModMgr:foreignItemId2InnerId(def, foreign_id, 12051, mod)
            elseif 4096 < foreign_id and foreign_id < 10000 and bMapExport then
              local itid = mod:InnerId2OldKey(CustomItem, foreign_id)
              tooldef.ConsumeID = ModMgr:key2InnerId(itid, 12051, CustomItem, mod)
              if foreign_id ~= tooldef.ConsumeID then
                needSaveJson = true
                if jstab == nil then
                  jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                end
                if jstab and jstab.property then
                  local name = "consume_itemid"
                  if jstab.property[name] then
                    jstab.property[name] = tooldef.ConsumeID
                  end
                end
              end
            end
            if 4096 < foreign_id then
              tooldef.ConsumeID = ModMgr:idValidate(CustomItem, tooldef.ConsumeID, mod, 12051)
            end
          end
        end
      elseif def.Type == ITEM_TYPE_FOOD then
      elseif def.Type == ITEM_TYPE_GUN then
        local gundef = mod:GetGunDefById(def.ID)
        if gundef then
          foreign_id = gundef.BulletID
          if foreign_id >= USER_MOD_NEWID_BASE then
            gundef.BulletID = ModMgr:foreignItemId2InnerId(def, foreign_id, 12051, mod)
          elseif 4096 < foreign_id and foreign_id < 10000 and bMapExport then
            local itid = mod:InnerId2OldKey(CustomItem, foreign_id)
            gundef.BulletID = ModMgr:key2InnerId(itid, 12051, CustomItem, mod)
            if foreign_id ~= gundef.BulletID then
              needSaveJson = true
              if jstab == nil then
                jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
              end
              if jstab and jstab.property then
                local name = "bullet_id"
                if jstab.property[name] then
                  jstab.property[name] = gundef.BulletID
                end
              end
            end
          end
          if 4096 < gundef.BulletID then
            local str = "" .. AccountManager:getUin() .. mod:GetUUID() .. gundef.BulletFileName
            local id = ModMgr:getItemAllocatedID(str)
            if -1 < id then
              gundef.BulletID = id
            end
          end
        end
      elseif def.Type == ITEM_TYPE_PACK and mod:isExportMod() then
        local packdef = mod:GetPackGiftDefById(def.ID)
        if packdef then
          local icost = math.floor(packdef.iCostItemInfo / 1000)
          if icost >= USER_MOD_NEWID_BASE then
            icost = ModMgr:foreignItemId2InnerId(def, icost, 101, mod)
            packdef.iCostItemInfo = icost * 1000 + packdef.iCostItemInfo % 1000
          elseif 2000 < icost and icost < 10000 and bMapExport then
            local itype = 4096 < icost and CustomItem or CustomBlock
            local tid = mod:InnerId2OldKey(itype, icost)
            icost = ModMgr:key2InnerId(tid, 101, itype, mod)
            local tmcost = packdef.iCostItemInfo
            packdef.iCostItemInfo = icost * 1000 + packdef.iCostItemInfo % 1000
            if tmcost ~= packdef.iCostItemInfo then
              needSaveJson = true
              if jstab == nil then
                jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
              end
              if jstab and jstab.property then
                local name = "iCostItemInfo"
                if jstab.property[name] then
                  jstab.property[name] = packdef.iCostItemInfo
                end
              end
            end
          end
          local icount = packdef:getPackItemListSize()
          for j = 1, icount do
            local pitem = packdef:getPackItemDefByIdx(j - 1)
            if pitem then
              local iTmpId = math.floor(pitem.iItemInfo / 1000)
              if iTmpId >= USER_MOD_NEWID_BASE then
                iTmpId = ModMgr:foreignItemId2InnerId(def, iTmpId, 101, mod)
                pitem.iItemInfo = iTmpId * 1000 + pitem.iItemInfo % 1000
              elseif 2000 < iTmpId and iTmpId < 10000 and bMapExport then
                local itype = 4096 < iTmpId and CustomItem or CustomBlock
                local inid = mod:InnerId2OldKey(itype, iTmpId)
                iTmpId = ModMgr:key2InnerId(inid, 101, itype, mod)
                local sid = pitem.iItemInfo
                pitem.iItemInfo = iTmpId * 1000 + sid % 1000
                if sid ~= pitem.iItemInfo then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.packItemList and jstab.property.packItemList[j] and jstab.property.packItemList[j].iItemInfo then
                    jstab.property.packItemList[j].iItemInfo = pitem.iItemInfo
                  end
                end
              end
            end
          end
        end
      end
      if self.ItemSkills[def.ID] then
        def:clearSkill()
        local sktab = self.ItemSkills[def.ID]
        for j = 1, #sktab do
          local skilldef = sktab[j].templateid and GameMod:createItemSkillDef(sktab[j].templateid) or nil
          if skilldef then
            if sktab[j].Key then
              skilldef.Key = sktab[j].Key
            end
            if sktab[j].SkillType then
              skilldef.SkillType = sktab[j].SkillType
            end
            if sktab[j].ChargeMove then
              skilldef.ChargeMove = sktab[j].ChargeMove
            end
            if sktab[j].ChargeType then
              skilldef.ChargeType = sktab[j].ChargeType
            end
            if sktab[j].ChargeTime then
              skilldef.ChargeTime = sktab[j].ChargeTime
            end
            if sktab[j].Cooldown then
              skilldef.CDTime = sktab[j].Cooldown
            end
            if sktab[j].Distance then
              skilldef.Distance = sktab[j].Distance
            end
            if sktab[j].TargetType then
              skilldef.TargetType = sktab[j].TargetType
            end
            if sktab[j].TargetClass then
              skilldef.TargetClass = sktab[j].TargetClass
            end
            if sktab[j].TargetID then
              skilldef.TargetID = sktab[j].TargetID
            end
            if sktab[j].RangeType then
              skilldef.RangeType = sktab[j].RangeType
            end
            if sktab[j].RangeVal1 then
              skilldef.RangeVal1 = sktab[j].RangeVal1
            end
            if sktab[j].RangeVal2 then
              skilldef.RangeVal2 = sktab[j].RangeVal2
            end
            if sktab[j].RangeVal3 then
              skilldef.RangeVal3 = sktab[j].RangeVal3
            end
            if sktab[j].TargetCamp then
              skilldef.TargetCamp = sktab[j].TargetCamp
            end
            if sktab[j].ChargeEffect then
              local def = DefMgr:getParticleDef(sktab[j].ChargeEffect)
              if def and def.EffectName then
                skilldef.ChargeEffect = def.EffectName
              else
                skilldef.ChargeEffect = ""
              end
            end
            if sktab[j].ChargeEffectSize then
              skilldef.ChargeEffectSize = sktab[j].ChargeEffectSize
            end
            if sktab[j].ChargeEffectTime then
              skilldef.ChargeEffectTime = sktab[j].ChargeEffectTime
            end
            if sktab[j].AttackEffect then
              local def = DefMgr:getParticleDef(sktab[j].AttackEffect)
              if def and def.EffectName then
                skilldef.AttackEffect = def.EffectName
              else
                skilldef.AttackEffect = ""
              end
            end
            if sktab[j].AttackEffectSize then
              skilldef.AttackEffectSize = sktab[j].AttackEffectSize
            end
            if sktab[j].AttackEffectTime then
              skilldef.AttackEffectTime = sktab[j].AttackEffectTime
            end
            if sktab[j].EffectTarget then
              local def = DefMgr:getParticleDef(sktab[j].EffectTarget)
              if def and def.EffectName then
                skilldef.EffectTarget = def.EffectName
              end
            end
            if sktab[j].EffectTargetSize then
              skilldef.EffectTargetSize = sktab[j].EffectTargetSize
            end
            if sktab[j].EffectTargetTime then
              skilldef.EffectTargetTime = sktab[j].EffectTargetTime
            end
            if sktab[j].AttackSound then
              local def = DefMgr:getSoundDef(sktab[j].AttackSound)
              if def and def.SoundPath then
                skilldef.AttackSound = def.SoundPath
              end
            end
            if sktab[j].EffectTargetSound then
              local def = DefMgr:getSoundDef(sktab[j].EffectTargetSound)
              if def and def.SoundPath then
                skilldef.EffectTargetSound = def.SoundPath
              end
            end
            if sktab[j].ShowProjectile then
              skilldef.ShowProjectile = sktab[j].ShowProjectile == 1
            end
            if sktab[j].Costs then
              for k = 1, #sktab[j].Costs do
                local costsdef = skilldef:getSkillCost(k - 1)
                if costsdef then
                  if sktab[j].Costs[k].CostType then
                    costsdef.CostType = sktab[j].Costs[k].CostType
                  end
                  if sktab[j].Costs[k].CostTarget then
                    costsdef.CostTarget = sktab[j].Costs[k].CostTarget
                    if sktab[j].Costs[k].CostType == 2 then
                      if costsdef.CostTarget >= USER_MOD_NEWID_BASE then
                        costsdef.CostTarget = ModMgr:foreignItemId2InnerId(def, costsdef.CostTarget, 200, mod)
                      elseif 2000 < costsdef.CostTarget and 10000 > costsdef.CostTarget and bMapExport then
                        local itype = 4096 < costsdef.CostTarget and CustomItem or CustomBlock
                        local tid = mod:InnerId2OldKey(itype, costsdef.CostTarget)
                        local tempTarget = ModMgr:key2InnerId(tid, 200, itype, mod)
                        if tempTarget ~= costsdef.CostTarget then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Costs then
                            jstab.itemskills[k].Costs.CostTarget = tempTarget
                          end
                        end
                        costsdef.CostTarget = tempTarget
                      end
                      if 4096 < costsdef.CostTarget then
                        costsdef.CostTarget = ModMgr:idValidate(CustomItem, costsdef.CostTarget, mod, 200)
                      end
                      sktab[j].Costs[k].CostTarget = costsdef.CostTarget
                    end
                  end
                  if sktab[j].Costs[k].CostVal then
                    costsdef.CostVal = sktab[j].Costs[k].CostVal
                  end
                end
              end
            end
            if sktab[j].Functions then
              for k = 1, #sktab[j].Functions do
                local iss = k - 1
                local fundef = skilldef:getSkillFunction(iss)
                if fundef then
                  if sktab[j].Functions[k].function_id then
                    fundef.oper_id = sktab[j].Functions[k].function_id
                  end
                  if fundef.oper_id == 1 then
                    if sktab[j].Functions[k].BlockID then
                      local iTmpId = sktab[j].Functions[k].BlockID
                      fundef.func.blockfun.BlockID = iTmpId
                      if iTmpId >= USER_MOD_NEWID_BASE then
                        fundef.func.blockfun.BlockID = ModMgr:foreignItemId2InnerId(def, iTmpId, 200, mod)
                        sktab[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                      elseif 2000 < iTmpId and iTmpId <= 4096 and bMapExport then
                        fundef.func.blockfun.BlockID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomBlock, iTmpId), 200, CustomBlock, mod)
                        sktab[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                        if iTmpId ~= fundef.func.blockfun.BlockID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions then
                            jstab.itemskills[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].ActionType then
                      fundef.func.blockfun.ActionType = sktab[j].Functions[k].ActionType
                    end
                    if sktab[j].Functions[k].DropOut then
                      fundef.func.blockfun.DropOut = sktab[j].Functions[k].DropOut
                    end
                  elseif fundef.oper_id == 2 then
                    if sktab[j].Functions[k].AttackType then
                      fundef.func.attackfun.AttackType = sktab[j].Functions[k].AttackType
                    end
                    if sktab[j].Functions[k].AttackVal then
                      fundef.func.attackfun.AttackVal = sktab[j].Functions[k].AttackVal
                    end
                  elseif fundef.oper_id == 3 then
                    if sktab[j].Functions[k].BuffID then
                      local iStatusId = sktab[j].Functions[k].BuffID
                      if iStatusId >= USER_MOD_NEWID_BASE_STATUS * 5 then
                        if bMapExport then
                          local tempStatusId = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomStatus, iStatusId), iStatusId, CustomStatus, mod)
                          if tempStatusId ~= iStatusId then
                            needSaveJson = true
                            if jstab == nil then
                              jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                            end
                            if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].BuffID then
                              jstab.itemskills[j].Functions[k].BuffID = tempStatusId
                            end
                          end
                        end
                      elseif iStatusId > USER_MOD_NEWID_BASE_STATUS then
                        iStatusId = ModMgr:foreignItemId2InnerId(def, iStatusId, iStatusId, mod)
                        if jstab == nil then
                          jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                        end
                        jstab.itemskills[j].Functions[k].BuffID = iStatusId
                      end
                      fundef.func.bufffun.BuffID = iStatusId
                    end
                    if sktab[j].Functions[k].Duration then
                      fundef.func.bufffun.Duration = sktab[j].Functions[k].Duration
                    end
                    if sktab[j].Functions[k].Odds then
                      fundef.func.bufffun.Odds = sktab[j].Functions[k].Odds
                    end
                    if not sktab[j].Functions[k].function_id then
                      local attdef = skilldef:getSkillFunction(1)
                      if attdef and attdef.oper_id == 2 then
                        if sktab[j].Functions[k].AttackType then
                          attdef.func.attackfun.AttackType = sktab[j].Functions[k].AttackType
                        end
                        if sktab[j].Functions[k].AttackVal then
                          attdef.func.attackfun.AttackVal = sktab[j].Functions[k].AttackVal
                        end
                      end
                    end
                  elseif fundef.oper_id == 4 then
                    if sktab[j].Functions[k].RepelPower then
                      fundef.func.driftfun.RepelPower = sktab[j].Functions[k].RepelPower
                    end
                    if sktab[j].Functions[k].BlowUpPower then
                      fundef.func.driftfun.BlowUpPower = sktab[j].Functions[k].BlowUpPower
                    end
                  elseif fundef.oper_id == 5 then
                    if sktab[j].Functions[k].CallNum then
                      fundef.func.summonfun.CallNum = sktab[j].Functions[k].CallNum
                    end
                    if sktab[j].Functions[k].MobID then
                      local itmpid = sktab[j].Functions[k].MobID
                      fundef.func.summonfun.MobID = itmpid
                      if itmpid >= USER_MOD_NEWID_BASE then
                        fundef.func.summonfun.MobID = ModMgr:foreignItemId2InnerId(def, fundef.func.summonfun.MobID, 3400, mod, CustomMonster)
                        sktab[j].Functions[k].MobID = fundef.func.summonfun.MobID
                      elseif itmpid < 3000 and bMapExport then
                        fundef.func.summonfun.MobID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomMonster, itmpid), 3400, CustomMonster, mod)
                        sktab[j].Functions[k].MobID = fundef.func.summonfun.MobID
                        if itmpid ~= fundef.func.summonfun.MobID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].MobID then
                            jstab.itemskills[j].Functions[k].MobID = fundef.func.summonfun.MobID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].IsFollow then
                      fundef.func.summonfun.IsFollow = sktab[j].Functions[k].IsFollow
                    end
                    if sktab[j].Functions[k].Duration then
                      fundef.func.summonfun.Duration = sktab[j].Functions[k].Duration
                    end
                  elseif fundef.oper_id == 6 then
                    if sktab[j].Functions[k].TreatType then
                      fundef.func.curefun.TreatType = sktab[j].Functions[k].TreatType
                    end
                    if sktab[j].Functions[k].TreatVal then
                      fundef.func.curefun.TreatVal = sktab[j].Functions[k].TreatVal
                    end
                  elseif fundef.oper_id == 7 then
                    if sktab[j].Functions[k].ProjectileID then
                      local iTmpId = sktab[j].Functions[k].ProjectileID
                      fundef.func.throwfun.ProjectileID = iTmpId
                      if iTmpId >= USER_MOD_NEWID_BASE then
                        fundef.func.throwfun.ProjectileID = ModMgr:foreignItemId2InnerId(def, fundef.func.throwfun.ProjectileID, 12051, mod)
                        sktab[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                      elseif 4096 < iTmpId and iTmpId < 10000 and bMapExport then
                        fundef.func.throwfun.ProjectileID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomItem, iTmpId), 12051, CustomItem, mod)
                        sktab[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                        if iTmpId ~= fundef.func.throwfun.ProjectileID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].ProjectileID then
                            jstab.itemskills[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].SpeedAdd then
                      fundef.func.throwfun.SpeedAdd = sktab[j].Functions[k].SpeedAdd
                    end
                  end
                end
              end
            end
            local skillid = 100000 * j + def.ID
            skilldef.ID = skillid
            self._cptr:addItemSkillDef(skilldef)
            def:pushSkillID(skilldef.ID)
          end
        end
      end
      if needSaveJson and jstab then
        self:saveSlot("itemdef", table2json(jstab), def.EnglishName)
      end
    end
  end
  
  local function convertBlockModParam(def, defattr, jsname, checkid1, checkid2, ix)
    foreign_id = ix and def[defattr][ix].item or def[defattr].item
    if foreign_id >= USER_MOD_NEWID_BASE then
      if ix then
        def[defattr][ix].item = ModMgr:foreignBlockId2InnerId(def, foreign_id, checkid1, mod)
      else
        def[defattr].item = ModMgr:foreignBlockId2InnerId(def, foreign_id, checkid1, mod)
      end
    elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
      local iType = 4096 < foreign_id and CustomItem or CustomBlock
      local sid = 0
      if ix then
        def[defattr][ix].item = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, foreign_id), 4096 < foreign_id and checkid2 or checkid1, iType, mod)
        sid = def[defattr][ix].item
      else
        def[defattr].item = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, foreign_id), 4096 < foreign_id and checkid2 or checkid1, iType, mod)
        sid = def[defattr]
      end
      if foreign_id ~= sid then
        needSaveJson = true
        if jstab == nil then
          jstab = self:loadSlotJsonObj("blockdef", def.EnglishName)
        end
        if jstab and jstab.property and jstab.property[jsname] then
          jstab.property[jsname] = sid
        end
      end
    end
    if ix then
      if def[defattr][ix].item > 2000 and def[defattr][ix].item < 4096 then
        def[defattr][ix].item = ModMgr:idValidate(CustomBlock, def[defattr][ix].item, mod, checkid1)
      elseif def[defattr][ix].item > 4096 then
        def[defattr][ix].item = ModMgr:idValidate(CustomItem, def[defattr][ix].item, mod, checkid2)
      end
    elseif def[defattr].item > 2000 and def[defattr].item < 4096 then
      def[defattr].item = ModMgr:idValidate(CustomBlock, def[defattr].item, mod, checkid1)
    elseif def[defattr].item > 4096 then
      def[defattr].item = ModMgr:idValidate(CustomItem, def[defattr].item, mod, checkid2)
    end
  end
  
  local icount = mod:GetBlockDefSize()
  for i = 1, icount do
    local def = mod:GetBlockDefByIndex(i - 1)
    if def then
      jstab = nil
      needSaveJson = false
      convertBlockModParam(def, "ToolMineDrops", "tool_mine_drop1", 101, 12500, 0)
      convertBlockModParam(def, "ToolMineDrops", "tool_mine_drop2", 101, 12500, 1)
      convertBlockModParam(def, "HandMineDrops", "hand_mine_drop", 101, 12500)
      if needSaveJson and jstab then
        self:saveSlot("blockdef", table2json(jstab), def.EnglishName)
      end
    end
  end
  local icount = mod:GetMonsterDefSize()
  for i = 1, icount do
    local def = mod:GetMonsterDefByIndex(i - 1)
    if def then
      jstab = nil
      needSaveJson = false
      for j = 1, 3 do
        foreign_id = def.DropItem[j - 1]
        if foreign_id >= USER_MOD_NEWID_BASE then
          def.DropItem[j - 1] = ModMgr:foreignActorId2InnerId(def, foreign_id, 101, mod)
        elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
          local iType = 4096 < foreign_id and CustomItem or CustomBlock
          def.DropItem[j - 1] = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, foreign_id), 4096 < foreign_id and 12500 or 101, iType, mod)
          if foreign_id ~= def.DropItem[j - 1] then
            needSaveJson = true
            if jstab == nil then
              jstab = self:loadSlotJsonObj("monsterdef", def.EnglishName)
            end
            if jstab and jstab.property and jstab.property["drop_item" .. j] then
              jstab.property["drop_item" .. j] = def.DropItem[j - 1]
            end
          end
        end
        if 2000 < def.DropItem[j - 1] and 4096 > def.DropItem[j - 1] then
          def.DropItem[j - 1] = ModMgr:idValidate(CustomBlock, def.DropItem[j - 1], mod, 101)
        elseif 4096 < def.DropItem[j - 1] then
          def.DropItem[j - 1] = ModMgr:idValidate(CustomItem, def.DropItem[j - 1], mod, 12500)
        end
      end
      if def.BuffId >= USER_MOD_NEWID_BASE_STATUS * 5 then
        if bMapExport then
          local tempBuffId = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomStatus, def.BuffId), def.BuffId, CustomStatus, mod)
          if tempBuffId ~= def.BuffId then
            needSaveJson = true
            if jstab == nil then
              jstab = self:loadSlotJsonObj("monsterdef", def.EnglishName)
            end
            if jstab and jstab.property and jstab.property.buff_id then
              jstab.property.buff_id = def.BuffId
            end
          end
          def.BuffId = tempBuffId
        end
      elseif def.BuffId >= USER_MOD_NEWID_BASE_STATUS then
        def.BuffId = ModMgr:foreignActorId2InnerId(def, def.BuffId, def.BuffId, mod)
      end
      
      local function convertAIParam(def, data, attrname, checkid, inertype, jsix)
        if data[attrname] then
          foreign_id = data[attrname]
          local inner_id = 0
          if foreign_id >= USER_MOD_NEWID_BASE then
            if attrname == "block_id" and checkid == 101 then
              checkid = 104
            end
            inner_id = ModMgr:foreignActorId2InnerId(def, foreign_id, checkid, mod)
            data[attrname] = inner_id
          elseif bMapExport and (attrname == "projectileid" and 4096 < foreign_id and foreign_id < 10000 or attrname == "monster_id" and foreign_id < 3000 or attrname == "block_id" and 2000 < foreign_id and foreign_id < 4096 or attrname == "id" and 4096 < foreign_id and foreign_id < 10000 or attrname == "atkeeid" and foreign_id < 3000 or attrname == "item_id" and 2000 < foreign_id and foreign_id < 10000 or attrname == "sleep_blockid" and 2000 < foreign_id and foreign_id < 4096 or attrname == "food_id" and 4096 < foreign_id) then
            if attrname == "item_id" then
              inertype = 4096 < foreign_id and CustomItem or CustomBlock
            end
            inner_id = ModMgr:key2InnerId(mod:InnerId2OldKey(inertype, foreign_id), checkid, inertype, mod)
            if foreign_id ~= inner_id then
              needSaveJson = true
              if jstab == nil then
                jstab = self:loadSlotJsonObj("monsterdef", def.EnglishName)
              end
              if jstab and jstab.set_ai then
                local name = attrname .. jsix
                jstab.set_ai[name] = inner_id
              end
            end
          end
          inner_id = data[attrname]
          if attrname == "projectileid" or attrname == "id" then
            if 4096 < inner_id then
              inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
              data[attrname] = inner_id
            end
          elseif attrname == "monster_id" or attrname == "atkeeid" then
            inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
            data[attrname] = inner_id
          elseif attrname == "block_id" then
            if checkid == 101 and 2000 < inner_id and inner_id < 4096 or checkid == 200 and 2000 < foreign_id and foreign_id <= 4096 then
              inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
              data[attrname] = inner_id
            end
          elseif attrname == "item_id" then
            if 2000 < foreign_id and foreign_id < 10000 then
              inner_id = ModMgr:idValidate(4096 < foreign_id and CustomItem or CustomBlock, inner_id, mod, checkid)
              data[attrname] = inner_id
            end
          elseif attrname == "craft_id" then
            if 1000 < foreign_id then
              inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
              data[attrname] = inner_id
            end
          elseif attrname == "sleep_blockid" then
            if 2000 < foreign_id and foreign_id <= 4096 then
              inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
              data[attrname] = inner_id
            end
          elseif attrname == "food_id" and 4096 < foreign_id then
            inner_id = ModMgr:idValidate(inertype, inner_id, mod, checkid)
            data[attrname] = inner_id
          end
        end
      end
      
      if self.MonsterAIs[def.ID] then
        local jsAi = self.MonsterAIs[def.ID]
        for j = 1, #jsAi do
          local data = jsAi[j]
          if data.name then
            if data.name == "projectile_attack" then
              convertAIParam(def, data, "projectileid", 12051, CustomItem, j)
            end
            if data.name == "hold_monster" then
              convertAIParam(def, data, "monster_id", 3402, CustomMonster, j)
            end
            if data.name == "love_block" then
              convertAIParam(def, data, "block_id", 101, CustomBlock, j)
            end
            if data.name == "beg" then
              convertAIParam(def, data, "id", 12500, CustomItem, j)
            end
            if data.name == "kick_away" then
              convertAIParam(def, data, "monster_id", 3402, CustomItem, j)
            end
            if data.name == "make_trouble" then
              convertAIParam(def, data, "block_id", 101, CustomBlock, j)
            end
            if data.name == "target_specific_entity" then
              convertAIParam(def, data, "atkeeid", 3402, CustomMonster, j)
            end
            if data.name == "tempt" then
              convertAIParam(def, data, "id", 12500, CustomItem, j)
            end
            if data.name == "gather" then
              convertAIParam(def, data, "block_id", 200, CustomBlock, j)
            end
            if data.name == "pick" or data.name == "store_item" or data.name == "get_item" then
              convertAIParam(def, data, "item_id", 200, CustomBlock, j)
            end
            if data.name == "compose_item" then
              convertAIParam(def, data, "craft_id", 1, CustomCrafting, j)
            end
            if data.name == "like_sleep" then
              convertAIParam(def, data, "sleep_blockid", 828, CustomBlock, j)
            end
            if data.name == "eat_food" or data.name == "hungry" then
              convertAIParam(def, data, "food_id", 12502, CustomItem, j)
            end
          end
        end
      end
      if needSaveJson and jstab then
        self:saveSlot("monsterdef", table2json(jstab), def.EnglishName)
      end
    end
  end
  
  local function convertItemModParam(iscraft, def, defattr, jsname, checkid1, checkid2, ix, classname)
    foreign_id = ix and def[defattr][ix] or def[defattr]
    if foreign_id >= USER_MOD_NEWID_BASE then
      local forid = 0
      if iscraft then
        forid = ModMgr:foreignCraftingId2InnerId(def, foreign_id, checkid2, mod)
      else
        forid = ModMgr:foreignFurnaceId2InnerId(def, foreign_id, checkid2, mod)
      end
      if ix then
        def[defattr][ix] = forid
      else
        def[defattr] = forid
      end
    elseif 2000 < foreign_id and foreign_id < 10000 and bMapExport then
      local iType = 4096 < foreign_id and CustomItem or CustomBlock
      local sid = 0
      if ix then
        def[defattr][ix] = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, foreign_id), 4096 < foreign_id and checkid2 or checkid1, iType, mod)
        sid = def[defattr][ix]
      else
        def[defattr] = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, foreign_id), 4096 < foreign_id and checkid2 or checkid1, iType, mod)
        sid = def[defattr]
      end
      if foreign_id ~= sid then
        needSaveJson = true
        if jstab == nil then
          jstab = self:loadSlotJsonObj(classname, def.EnglishName)
        end
        if ix then
          jsname = jsname .. ix + 1
          if jstab and jstab.property and jstab.property[jsname] then
            jstab.property[jsname] = sid
          end
        elseif jstab and jstab.property and jstab.property[jsname] then
          jstab.property[jsname] = sid
        end
      end
    end
    if ix then
      if 2000 < def[defattr][ix] and def[defattr][ix] < 4096 then
        def[defattr][ix] = ModMgr:idValidate(CustomBlock, def[defattr][ix], mod, checkid1)
      elseif 4096 < def[defattr][ix] then
        def[defattr][ix] = ModMgr:idValidate(CustomItem, def[defattr][ix], mod, checkid2)
      end
    elseif 2000 < def[defattr] and def[defattr] < 4096 then
      def[defattr] = ModMgr:idValidate(CustomBlock, def[defattr], mod, checkid1)
    elseif 4096 < def[defattr] then
      def[defattr] = ModMgr:idValidate(CustomItem, def[defattr], mod, checkid2)
    end
  end
  
  local icount = mod:GetCraftingDefSize()
  for i = 1, icount do
    local def = mod:GetCraftingDefByIndex(i - 1)
    if def then
      jstab = nil
      needSaveJson = false
      convertItemModParam(true, def, "ResultID", "result_id", 101, 11323, nil, "craftdef")
      for j = 1, 6 do
        convertItemModParam(true, def, "MaterialID", "material_id", 101, 11323, j - 1, "craftdef")
      end
      if needSaveJson and jstab then
        self:saveSlot("craftdef", table2json(jstab), def.EnglishName)
      end
    end
  end
  local icount = mod:GetFurnaceDefSize()
  for i = 1, icount do
    local def = mod:GetFurnaceDefByIndex(i - 1)
    if def then
      jstab = nil
      convertItemModParam(false, def, "Result", "result", 101, 11202, nil, "furnacedef")
      convertItemModParam(false, def, "Result2", "result2", 101, 11202, nil, "furnacedef")
      convertItemModParam(false, def, "Result3", "result3", 101, 11202, nil, "furnacedef")
      convertItemModParam(false, def, "MaterialID", "materialid", 101, 11202, nil, "furnacedef")
      if needSaveJson and jstab then
        self:saveSlot("furnacedef", table2json(jstab), def.EnglishName)
      end
    end
  end
  self:convertNpcPlotOrTask(-1)
  if mod:isExportMod() then
    local icount = mod:GetNpcShopDefSize()
    for i = 1, icount do
      local def = mod:GetNpcShopDefByIndex(i - 1)
      if def then
        jstab = nil
        needSaveJson = false
        local iActorId = math.floor(def.iShopID / 100)
        local scount = def:getSkuSize()
        if scount then
          for j = 1, scount do
            local itemdef = def:getNpcShopSkuDefByIdx(j - 1)
            if itemdef then
              local iTempId = itemdef.iItemID
              if iTempId >= USER_MOD_NEWID_BASE then
                local monsterdef = mod:GetMonsterDefById(iActorId)
                if monsterdef then
                  itemdef.iItemID = ModMgr:foreignActorId2InnerId(monsterdef, iTempId, 101, mod)
                end
              elseif 2000 < iTempId and foreign_id < 10000 and bMapExport then
                local iType = 4096 < iTempId and CustomItem or CustomBlock
                itemdef.iItemID = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, iTempId), 101, iType, mod)
                if iTempId ~= itemdef.iItemID then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npcshopdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.shopItemMap then
                    jstab.property.shopItemMap[j].iItemID = itemdef.iItemID
                  end
                end
              end
              local iTempId = itemdef.iCostItemInfo1 / 1000
              if iTempId >= USER_MOD_NEWID_BASE then
                local monsterdef = mod:GetMonsterDefById(iActorId)
                if monsterdef then
                  iTempId = ModMgr:foreignActorId2InnerId(monsterdef, iTempId, 101, mod)
                  itemdef.iCostItemInfo1 = iTempId * 1000 + itemdef.iCostItemInfo1 % 1000
                end
              elseif 2000 < iTempId and foreign_id < 10000 and bMapExport then
                local iType = 4096 < iTempId and CustomItem or CustomBlock
                iTempId = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, iTempId), 101, iType, mod)
                local tid = itemdef.iCostItemInfo1
                itemdef.iCostItemInfo1 = iTempId * 1000 + itemdef.iCostItemInfo1 % 1000
                if tid ~= itemdef.iCostItemInfo1 then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npcshopdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.shopItemMap then
                    jstab.property.shopItemMap[j].iCostItemInfo1 = itemdef.iCostItemInfo1
                  end
                end
              end
              local iTempId = itemdef.iCostItemInfo2 / 1000
              if iTempId >= USER_MOD_NEWID_BASE then
                local monsterdef = mod:GetMonsterDefById(iActorId)
                if monsterdef then
                  iTempId = ModMgr:foreignActorId2InnerId(monsterdef, iTempId, 101, mod)
                  itemdef.iCostItemInfo2 = iTempId * 1000 + itemdef.iCostItemInfo2 % 1000
                end
              elseif 2000 < iTempId and foreign_id < 10000 and bMapExport then
                local iType = 4096 < iTempId and CustomItem or CustomBlock
                iTempId = ModMgr:key2InnerId(mod:InnerId2OldKey(iType, iTempId), 101, iType, mod)
                local tid = itemdef.iCostItemInfo2
                itemdef.iCostItemInfo2 = iTempId * 1000 + itemdef.iCostItemInfo2 % 1000
                if tid ~= itemdef.iCostItemInfo2 then
                  needSaveJson = true
                  if jstab == nil then
                    jstab = self:loadSlotJsonObj("npcshopdef", def.EnglishName)
                  end
                  if jstab and jstab.property and jstab.property.shopItemMap then
                    jstab.property.shopItemMap[j].iCostItemInfo2 = itemdef.iCostItemInfo2
                  end
                end
              end
            end
          end
        end
        if needSaveJson and jstab then
          self:saveSlot("npcshopdef", table2json(jstab), def.EnglishName)
        end
      end
    end
  end
end

function GameModPkg:getModNum()
  return self.modCount
end

function GameModPkg:GetItemSkillJsonArrayByItemId(itemid)
  return self.ItemSkills[itemid] or {}
end

function GameModPkg:GetItemSkillJsonStringByItemId(itemid)
  local tab = self.ItemSkills[itemid] or {}
  local str = table2json(tab)
  return str
end

function GameModPkg:DeleteSkillJsonByItemId(itemid)
  self.ItemSkills[itemid] = nil
end

function GameModPkg:AddSkillJsonByItemId(itemid, jsonstr)
  local jstab = json2table(jsonstr)
  if next(jstab) then
    local tab = self.ItemSkills[itemid] or {}
    table.insert(tab, jstab)
    self.ItemSkills[itemid] = copy_table(tab)
  end
end

function GameModPkg:setDefDiscard(modType, defId, disstype)
  local key = tostring(modType) .. "_" .. defId
  if not self.DefDiscards[key] then
    self.DefDiscards[key] = 0
  end
  self.DefDiscards[key] = bit.bor(self.DefDiscards[key], disstype)
end

function GameModPkg:resetEnableMod(type)
  for k, v in pairs(self.DefDiscards) do
    if bit.band(v, type) ~= 0 then
      self.DefDiscards[k] = bit.band(self.DefDiscards[k], bit.bnot(v))
    end
  end
end

function GameModPkg:getIsDefDiscard(modType, defId, disstype)
  if next(self.DefDiscards) then
    local key = tostring(modType) .. "_" .. defId
    local val = self.DefDiscards[key]
    if bit.band(val, disstype) ~= 0 then
      return true
    end
  end
  return false
end

local NewModPaths = {
  block = {
    type = "blockdef",
    checkfunc = function(gamemod, id)
      return gamemod:GetBlockDefById(id)
    end
  },
  actor = {
    type = "monsterdef",
    checkfunc = function(gamemod, id)
      id = math.floor(id % 10000)
      return gamemod:GetMonsterDefById(id)
    end
  },
  item = {
    type = "itemdef",
    checkfunc = function(gamemod, id)
      return gamemod:GetItemDefById(id)
    end
  },
  status = {
    type = "statusdef",
    checkfunc = function(gamemod, id)
      return gamemod:GetBuffDefById(id)
    end
  },
  plot = {
    type = "npcplotdef",
    checkfunc = function(gamemod, id)
      return gamemod:GetNpcPlotDefById(id)
    end
  },
  craft = {
    type = "craftdef",
    checkfunc = function(gamemod, id)
      return gamemod:GetCraftingDefById(id)
    end
  },
  furnace = {
    type = "furnacedef",
    checkfunc = function(gamemod, id)
      return gamemod:GetFurnaceDefById(id)
    end
  }
}

function GameModPkg:parseNewPlugin(modtype, id, filename, isnewplugin)
  local config = NewModPaths[modtype]
  if not config then
    return
  end
  if not self._cptr then
    return
  end
  local ok, plugindef = pcall(config.checkfunc, self._cptr, id)
  if not ok or not plugindef then
    return
  end
  local value = AllModPaths[config.type]
  if value then
    local path = self._cptr:getModDir()
    local modstate = string.find(path, "mods")
    local modpkgstate = string.find(path, "modpkg")
    local entryptFlag = self._cptr:GetEncryptFlag()
    local isentryed = self._cptr:GetEncrypted()
    local modstype = string.sub(value[1], 11)
    local dir = path .. value[1]
    local filepath = dir .. "/" .. filename .. ".json"
    local classname = config.type
    if gFunc_isStdioFileExist(filepath) then
      local ret, content = ModMgr:readModJsonFileByPath(filepath, entryptFlag)
      if ret and ClassList[classname] then
        if isentryed then
          content = ModMgr:EncryptWithMd5(self._cptr, content)
          content = ModMgr:delcomma(content)
        end
        local tab = self:_Content2Tab(content)
        if next(tab) ~= nil then
          local def = ClassList[classname].new()
          if def then
            local modname
            if modstate then
              modname = "mod_" .. modstype .. "_" .. filename .. "_"
            end
            if modpkgstate then
              modname = string.sub(path, modpkgstate + 7) .. "_" .. modstype .. "_" .. filename .. "_"
            end
            local ret, strs = pcall(def.UpdateEditAttr, def, plugindef, self, tab, 1, isnewplugin, modname)
            if not ret then
              print("error  ", filepath, strs)
            end
          end
        else
          print("Error json ", filepath)
        end
      end
    end
    if classname == "itemdef" then
      self:ParseModeSkill()
    end
  end
end

function GameModPkg:parseSnycPlugin(type, filename)
  local config = NewModPaths[type]
  if not config then
    return
  end
  if not self._cptr then
    return
  end
  local value = AllModPaths[config.type]
  if value then
    local path = self._cptr:getModDir()
    local modstate = string.find(path, "mods")
    local modpkgstate = string.find(path, "modpkg")
    local entryptFlag = self._cptr:GetEncryptFlag()
    local isentryed = self._cptr:GetEncrypted()
    local dir = path .. value[1]
    local filepath = dir .. "/" .. filename .. ".json"
    local classname = config.type
    if gFunc_isStdioFileExist(filepath) then
      local ret, content = ModMgr:readModJsonFileByPath(filepath, entryptFlag)
      if ret and ClassList[classname] then
        if isentryed then
          content = ModMgr:EncryptWithMd5(self._cptr, content)
          content = ModMgr:delcomma(content)
        end
        local tab = self:_Content2Tab(content)
        if next(tab) ~= nil then
          local def = ClassList[classname].new()
          local modstype = string.sub(value[1], 11)
          local modname
          if modstate then
            modname = "mod_" .. modstype .. "_" .. filename .. "_"
          end
          if modpkgstate then
            modname = string.sub(path, modpkgstate + 7) .. "_" .. modstype .. "_" .. filename .. "_"
          end
          local ret = def:parseObj(self, tab, filename, 0, modname)
          local fuc = self._cptr[value[2]]
          if ret == true and fuc and def._cptr then
            if fuc then
              fuc(self._cptr, def._cptr)
            end
          else
            print(" Parse fail ", filepath)
          end
        else
          print("Error json ", filepath)
        end
      end
    end
    if classname == "itemdef" then
      self:ParseModeSkill()
    end
  end
end

function GameModPkg:SyncData(data)
  if not data then
    return
  end
  self.parsetype = data.parsetype
  self.parseflags = data.flags
  self.ItemSkills = data.ItemSkills
  self.MonsterAIs = data.MonsterAIs
  self.AcceSignList = data.AcceSignList
  self.DefDiscards = data.DefDiscards
  self.modCount = data.modCount
end

function GameModPkg:ParseModeSkill()
  local mod = self._cptr
  mod:ClearItemSkill()
  local bMapExport = mod:isExportMod() and not mod:getIsCCModType(CCModType_LibPool)
  local icount = mod:GetItemDefSize()
  for i = 1, icount do
    local def = mod:GetItemDefByIndex(i - 1)
    local jstab
    if def then
      local needSaveJson = false
      def:clearSkill()
      if self.ItemSkills[def.ID] then
        local sktab = self.ItemSkills[def.ID]
        for j = 1, #sktab do
          local skilldef = sktab[j].templateid and GameMod:createItemSkillDef(sktab[j].templateid) or nil
          if skilldef then
            if sktab[j].Key then
              skilldef.Key = sktab[j].Key
            end
            if sktab[j].SkillType then
              skilldef.SkillType = sktab[j].SkillType
            end
            if sktab[j].ChargeMove then
              skilldef.ChargeMove = sktab[j].ChargeMove
            end
            if sktab[j].ChargeType then
              skilldef.ChargeType = sktab[j].ChargeType
            end
            if sktab[j].ChargeTime then
              skilldef.ChargeTime = sktab[j].ChargeTime
            end
            if sktab[j].Cooldown then
              skilldef.CDTime = sktab[j].Cooldown
            end
            if sktab[j].Distance then
              skilldef.Distance = sktab[j].Distance
            end
            if sktab[j].TargetType then
              skilldef.TargetType = sktab[j].TargetType
            end
            if sktab[j].TargetClass then
              skilldef.TargetClass = sktab[j].TargetClass
            end
            if sktab[j].TargetID then
              skilldef.TargetID = sktab[j].TargetID
            end
            if sktab[j].RangeType then
              skilldef.RangeType = sktab[j].RangeType
            end
            if sktab[j].RangeVal1 then
              skilldef.RangeVal1 = sktab[j].RangeVal1
            end
            if sktab[j].RangeVal2 then
              skilldef.RangeVal2 = sktab[j].RangeVal2
            end
            if sktab[j].RangeVal3 then
              skilldef.RangeVal3 = sktab[j].RangeVal3
            end
            if sktab[j].TargetCamp then
              skilldef.TargetCamp = sktab[j].TargetCamp
            end
            if sktab[j].ChargeEffect then
              local def = DefMgr:getParticleDef(sktab[j].ChargeEffect)
              if def and def.EffectName then
                skilldef.ChargeEffect = def.EffectName
              else
                skilldef.ChargeEffect = ""
              end
            end
            if sktab[j].ChargeEffectSize then
              skilldef.ChargeEffectSize = sktab[j].ChargeEffectSize
            end
            if sktab[j].ChargeEffectTime then
              skilldef.ChargeEffectTime = sktab[j].ChargeEffectTime
            end
            if sktab[j].AttackEffect then
              local def = DefMgr:getParticleDef(sktab[j].AttackEffect)
              if def and def.EffectName then
                skilldef.AttackEffect = def.EffectName
              else
                skilldef.AttackEffect = ""
              end
            end
            if sktab[j].AttackEffectSize then
              skilldef.AttackEffectSize = sktab[j].AttackEffectSize
            end
            if sktab[j].AttackEffectTime then
              skilldef.AttackEffectTime = sktab[j].AttackEffectTime
            end
            if sktab[j].EffectTarget then
              local def = DefMgr:getParticleDef(sktab[j].EffectTarget)
              if def and def.EffectName then
                skilldef.EffectTarget = def.EffectName
              end
            end
            if sktab[j].EffectTargetSize then
              skilldef.EffectTargetSize = sktab[j].EffectTargetSize
            end
            if sktab[j].EffectTargetTime then
              skilldef.EffectTargetTime = sktab[j].EffectTargetTime
            end
            if sktab[j].AttackSound then
              local def = DefMgr:getSoundDef(sktab[j].AttackSound)
              if def and def.SoundPath then
                skilldef.AttackSound = def.SoundPath
              end
            end
            if sktab[j].EffectTargetSound then
              local def = DefMgr:getSoundDef(sktab[j].EffectTargetSound)
              if def and def.SoundPath then
                skilldef.EffectTargetSound = def.SoundPath
              end
            end
            if sktab[j].ShowProjectile then
              skilldef.ShowProjectile = sktab[j].ShowProjectile == 1
            end
            if sktab[j].Costs then
              for k = 1, #sktab[j].Costs do
                local costsdef = skilldef:getSkillCost(k - 1)
                if costsdef then
                  if sktab[j].Costs[k].CostType then
                    costsdef.CostType = sktab[j].Costs[k].CostType
                  end
                  if sktab[j].Costs[k].CostTarget then
                    costsdef.CostTarget = sktab[j].Costs[k].CostTarget
                    if sktab[j].Costs[k].CostType == 2 then
                      if costsdef.CostTarget >= USER_MOD_NEWID_BASE then
                        costsdef.CostTarget = ModMgr:foreignItemId2InnerId(def, costsdef.CostTarget, 200, mod)
                      elseif costsdef.CostTarget > 2000 and costsdef.CostTarget < 10000 and bMapExport then
                        local itype = costsdef.CostTarget > 4096 and CustomItem or CustomBlock
                        local tid = mod:InnerId2OldKey(itype, costsdef.CostTarget)
                        local tempTarget = ModMgr:key2InnerId(tid, 200, itype, mod)
                        if tempTarget ~= costsdef.CostTarget then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Costs then
                            jstab.itemskills[k].Costs.CostTarget = tempTarget
                          end
                        end
                        costsdef.CostTarget = tempTarget
                      end
                      if costsdef.CostTarget > 4096 then
                        costsdef.CostTarget = ModMgr:idValidate(CustomItem, costsdef.CostTarget, mod, 200)
                      end
                      sktab[j].Costs[k].CostTarget = costsdef.CostTarget
                    end
                  end
                  if sktab[j].Costs[k].CostVal then
                    costsdef.CostVal = sktab[j].Costs[k].CostVal
                  end
                end
              end
            end
            if sktab[j].Functions then
              for k = 1, #sktab[j].Functions do
                local iss = k - 1
                local fundef = skilldef:getSkillFunction(iss)
                if fundef then
                  if sktab[j].Functions[k].function_id then
                    fundef.oper_id = sktab[j].Functions[k].function_id
                  end
                  if fundef.oper_id == 1 then
                    if sktab[j].Functions[k].BlockID then
                      local iTmpId = sktab[j].Functions[k].BlockID
                      fundef.func.blockfun.BlockID = iTmpId
                      if iTmpId >= USER_MOD_NEWID_BASE then
                        fundef.func.blockfun.BlockID = ModMgr:foreignItemId2InnerId(def, iTmpId, 200, mod)
                        sktab[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                      elseif 2000 < iTmpId and iTmpId <= 4096 and bMapExport then
                        fundef.func.blockfun.BlockID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomBlock, iTmpId), 200, CustomBlock, mod)
                        sktab[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                        if iTmpId ~= fundef.func.blockfun.BlockID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions then
                            jstab.itemskills[j].Functions[k].BlockID = fundef.func.blockfun.BlockID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].ActionType then
                      fundef.func.blockfun.ActionType = sktab[j].Functions[k].ActionType
                    end
                    if sktab[j].Functions[k].DropOut then
                      fundef.func.blockfun.DropOut = sktab[j].Functions[k].DropOut
                    end
                  elseif fundef.oper_id == 2 then
                    if sktab[j].Functions[k].AttackType then
                      fundef.func.attackfun.AttackType = sktab[j].Functions[k].AttackType
                    end
                    if sktab[j].Functions[k].AttackVal then
                      fundef.func.attackfun.AttackVal = sktab[j].Functions[k].AttackVal
                    end
                  elseif fundef.oper_id == 3 then
                    if sktab[j].Functions[k].BuffID then
                      local iStatusId = sktab[j].Functions[k].BuffID
                      if iStatusId >= USER_MOD_NEWID_BASE_STATUS * 5 then
                        if bMapExport then
                          local tempStatusId = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomStatus, iStatusId), iStatusId, CustomStatus, mod)
                          if tempStatusId ~= iStatusId then
                            needSaveJson = true
                            if jstab == nil then
                              jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                            end
                            if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].BuffID then
                              jstab.itemskills[j].Functions[k].BuffID = tempStatusId
                            end
                          end
                        end
                      elseif iStatusId > USER_MOD_NEWID_BASE_STATUS then
                        iStatusId = ModMgr:foreignItemId2InnerId(def, iStatusId, iStatusId, mod)
                        if jstab == nil then
                          jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                        end
                        if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].BuffID then
                          jstab.itemskills[j].Functions[k].BuffID = iStatusId
                        end
                      end
                      fundef.func.bufffun.BuffID = iStatusId
                    end
                    if sktab[j].Functions[k].Duration then
                      fundef.func.bufffun.Duration = sktab[j].Functions[k].Duration
                    end
                    if sktab[j].Functions[k].Odds then
                      fundef.func.bufffun.Odds = sktab[j].Functions[k].Odds
                    end
                    if not sktab[j].Functions[k].function_id then
                      local attdef = skilldef:getSkillFunction(1)
                      if attdef and attdef.oper_id == 2 then
                        if sktab[j].Functions[k].AttackType then
                          attdef.func.attackfun.AttackType = sktab[j].Functions[k].AttackType
                        end
                        if sktab[j].Functions[k].AttackVal then
                          attdef.func.attackfun.AttackVal = sktab[j].Functions[k].AttackVal
                        end
                      end
                    end
                  elseif fundef.oper_id == 4 then
                    if sktab[j].Functions[k].RepelPower then
                      fundef.func.driftfun.RepelPower = sktab[j].Functions[k].RepelPower
                    end
                    if sktab[j].Functions[k].BlowUpPower then
                      fundef.func.driftfun.BlowUpPower = sktab[j].Functions[k].BlowUpPower
                    end
                  elseif fundef.oper_id == 5 then
                    if sktab[j].Functions[k].CallNum then
                      fundef.func.summonfun.CallNum = sktab[j].Functions[k].CallNum
                    end
                    if sktab[j].Functions[k].MobID then
                      local itmpid = sktab[j].Functions[k].MobID
                      fundef.func.summonfun.MobID = itmpid
                      if itmpid >= USER_MOD_NEWID_BASE then
                        fundef.func.summonfun.MobID = ModMgr:foreignItemId2InnerId(def, fundef.func.summonfun.MobID, 3400, mod, CustomMonster)
                        sktab[j].Functions[k].MobID = fundef.func.summonfun.MobID
                      elseif itmpid < 3000 and bMapExport then
                        fundef.func.summonfun.MobID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomMonster, itmpid), 3400, CustomMonster, mod)
                        sktab[j].Functions[k].MobID = fundef.func.summonfun.MobID
                        if itmpid ~= fundef.func.summonfun.MobID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].MobID then
                            jstab.itemskills[j].Functions[k].MobID = fundef.func.summonfun.MobID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].IsFollow then
                      fundef.func.summonfun.IsFollow = sktab[j].Functions[k].IsFollow
                    end
                    if sktab[j].Functions[k].Duration then
                      fundef.func.summonfun.Duration = sktab[j].Functions[k].Duration
                    end
                  elseif fundef.oper_id == 6 then
                    if sktab[j].Functions[k].TreatType then
                      fundef.func.curefun.TreatType = sktab[j].Functions[k].TreatType
                    end
                    if sktab[j].Functions[k].TreatVal then
                      fundef.func.curefun.TreatVal = sktab[j].Functions[k].TreatVal
                    end
                  elseif fundef.oper_id == 7 then
                    if sktab[j].Functions[k].ProjectileID then
                      local iTmpId = sktab[j].Functions[k].ProjectileID
                      fundef.func.throwfun.ProjectileID = iTmpId
                      if iTmpId >= USER_MOD_NEWID_BASE then
                        fundef.func.throwfun.ProjectileID = ModMgr:foreignItemId2InnerId(def, fundef.func.throwfun.ProjectileID, 12051, mod)
                        sktab[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                      elseif 4096 < iTmpId and iTmpId < 10000 and bMapExport then
                        fundef.func.throwfun.ProjectileID = ModMgr:key2InnerId(mod:InnerId2OldKey(CustomItem, iTmpId), 12051, CustomItem, mod)
                        sktab[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                        if iTmpId ~= fundef.func.throwfun.ProjectileID then
                          needSaveJson = true
                          if jstab == nil then
                            jstab = self:loadSlotJsonObj("itemdef", def.EnglishName)
                          end
                          if jstab and jstab.itemskills and jstab.itemskills[j].Functions and jstab.itemskills[j].Functions[k].ProjectileID then
                            jstab.itemskills[j].Functions[k].ProjectileID = fundef.func.throwfun.ProjectileID
                          end
                        end
                      end
                    end
                    if sktab[j].Functions[k].SpeedAdd then
                      fundef.func.throwfun.SpeedAdd = sktab[j].Functions[k].SpeedAdd
                    end
                  end
                end
              end
            end
            local skillid = 100000 * j + def.ID
            skilldef.ID = skillid
            self._cptr:addItemSkillDef(skilldef)
            def:pushSkillID(skilldef.ID)
          end
        end
      end
      if needSaveJson and jstab then
        self:saveSlot("itemdef", table2json(jstab), def.EnglishName)
      end
    end
  end
end
