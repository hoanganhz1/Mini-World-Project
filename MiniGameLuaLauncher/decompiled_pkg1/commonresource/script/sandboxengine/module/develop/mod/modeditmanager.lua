local bit = require("bit")
local ModEditManager = SandboxClass:Class("ModEditManager")

function ModEditManager:constructor(param)
  self._mgr = ModEditManager
  self._cptr = param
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

function ModEditManager:__writeModfile(dir, filename, datastr, encrypted)
  if not filename or filename == "" then
    return
  end
  local tname = string.gsub(filename, " ", "")
  if string.match(tname, "[^%p%w]") then
    return
  end
  if dir then
    if not gFunc_isStdioDirExist(dir) then
      gFunc_makeStdioDir(dir)
    end
    filename = dir .. "/" .. filename
  end
  if not filename then
    return false
  end
  local StdioRoot = LuaInterface:getStdioRoot()
  if StdioRoot and filename then
    filename = StdioRoot .. filename
  end
  local file = io.open(filename, "w+")
  if not file then
    return false
  end
  local content = ""
  if encrypted then
    local len = content and string.len(datastr)
    content = xxtea.encrypt(datastr, len, "b64") or ""
  else
    content = datastr
  end
  file:write(content)
  file:close()
end

function ModEditManager:__readModFile(filename, encrypted)
  if not self:checkFileExist(filename) then
    return nil
  end
  local content = self:ReadFile(filename)
  if not content then
    return nil
  end
  if encrypted then
    local len = content and string.len(content)
    content = xxtea.decrypt(content, len, "b64") or ""
  end
  return content
end

function ModEditManager:checkFileExist(filepath)
  return gFunc_isFileExist(filepath)
end

function ModEditManager:isStdioDirExist(dir)
  if string.sub(dir, -1, -1) ~= "/" then
    dir = dir .. "/"
  end
  return gFunc_isStdioDirExist(dir)
end

function ModEditManager:MakeStudioDir(dir)
  gFunc_makeStdioDir(dir)
end

function ModEditManager:DeleteStudioDir(dir)
  gFunc_deleteStdioDir(dir)
end

function ModEditManager:DeleteStudioFile(file)
  gFunc_deleteStdioFile(file)
end

function ModEditManager:CopyPkgFile(src, des)
  gFunc_copyPkgFile(src, des)
end

function ModEditManager:CopyFileFromPkgToStdio(src, des)
  gFunc_copyPkgFile(src, des)
end

function ModEditManager:ReadFile(path)
  return gFunc_readTxtFile(path)
end

function ModEditManager:GetFileSize(path)
  return gFunc_getStdioFileSize(path)
end

function ModEditManager:modVersionToStr(version)
  local str = ""
  local v1 = bit.band(version * 256, 255)
  local v2 = bit.band(version, 255)
  return str .. v1 .. v2
end

function ModEditManager:getBlockKey(blockdef)
  local str = ""
  if blockdef then
    local itemdef = self:getBlockItemDefById(blockdef.ID)
    if itemdef then
      str = str .. itemdef.ModDescInfo.author .. itemdef.ModDescInfo.uuid .. itemdef.ModDescInfo.filename
    end
  end
  return str
end

function ModEditManager:getItemKey(itemdef)
  local str = ""
  if itemdef and itemdef.ModDescInfo then
    str = str .. itemdef.ModDescInfo.author .. itemdef.ModDescInfo.uuid .. itemdef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getActorKey(actordef)
  local str = ""
  if actordef and actordef.ModDescInfo then
    str = str .. actordef.ModDescInfo.author .. actordef.ModDescInfo.uuid .. actordef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getCraftingKey(craftingdef)
  local str = ""
  if craftingdef and craftingdef.ModDescInfo then
    str = str .. craftingdef.ModDescInfo.author .. craftingdef.ModDescInfo.uuid .. craftingdef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getFurnaceKey(furnacedef)
  local str = ""
  if furnacedef and furnacedef.ModDescInfo then
    str = str .. furnacedef.ModDescInfo.author .. furnacedef.ModDescInfo.uuid .. furnacedef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getNpcPlotKey(npcplotdef)
  local str = ""
  if npcplotdef and npcplotdef.ModDescInfo then
    str = str .. npcplotdef.ModDescInfo.author .. npcplotdef.ModDescInfo.uuid .. npcplotdef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getNpcTaskKey(npctaskdef)
  local str = ""
  if npctaskdef and npctaskdef.ModDescInfo then
    str = str .. npctaskdef.ModDescInfo.author .. npctaskdef.ModDescInfo.uuid .. npctaskdef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:getStatusKey(buffdef)
  local str = ""
  if buffdef and buffdef.ModDescInfo then
    str = str .. buffdef.ModDescInfo.author .. buffdef.ModDescInfo.uuid .. buffdef.ModDescInfo.filename
  end
  return str
end

function ModEditManager:ReLoadNpcTaskMod()
  local curmod = self:getCurrentEditMod()
  if curmod then
    local uuid = curmod:GetUUID()
    local mod = ModMgr:getModPkgByID(uuid)
    if mod then
      mod:parseMod("npctaskdef")
      if uuid ~= ModMgr:getUserDefaultModUUID() then
        mod:convertNpcPlotOrTask(1)
      end
    else
      local Modpkg = SandboxClass.GameModPkg:new(curmod)
      Modpkg:parseMod("npctaskdef")
      if curmod:GetUUID() ~= ModMgr:getUserDefaultModUUID() then
        Modpkg:convertNpcPlotOrTask(curmod, 1)
      end
    end
  end
end

function ModEditManager:ReLoadNpcPlotMod()
  local curmod = self:getCurrentEditMod()
  if curmod then
    local uuid = curmod:GetUUID()
    local mod = ModMgr:getModPkgByID(uuid)
    if mod then
      mod:parseMod("npcplotdef")
      if uuid ~= ModMgr:getUserDefaultModUUID() then
        mod:convertNpcPlotOrTask(0)
      end
    else
      local Modpkg = SandboxClass.GameModPkg:new(curmod)
      Modpkg:parseMod("npcplotdef")
      if curmod:GetUUID() ~= ModMgr:getUserDefaultModUUID() then
        Modpkg:convertNpcPlotOrTask(curmod, 1)
      end
    end
  end
end

function ModEditManager:ReLoadNpcShopMod()
  local curmod = self:getCurrentEditMod()
  if curmod then
    local uuid = curmod:GetUUID()
    local mod = ModMgr:getModPkgByID(uuid)
    if mod then
      mod:parseMod("npcshopdef")
    else
      local Modpkg = SandboxClass.GameModPkg:new(curmod)
      Modpkg:parseMod("npcshopdef")
    end
  end
end

function ModEditManager:requestCreateBlock(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/block/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateBiome(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/biome/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateOre(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/ore/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateActor(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/actor/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateItem(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/item/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateCrafting(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/crafting/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateFurnace(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/furnace/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreatePlot(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/plot/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateTask(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/task/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateShop(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/shop/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreateStatus(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/status/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:requestCreatePhysicsMaterial(dataStr, filename)
  local moddsc = self:getCurrentEditModDesc()
  if moddsc == nil then
    return false
  end
  local filepath = moddsc.rootDir .. "/behavior/phy_mat/"
  self:__writeModfile(filepath, filename .. ".json", dataStr, moddsc.encrypted)
  return true
end

function ModEditManager:getCurrentEditModPath()
  local moddsc = self:getCurrentEditModDesc()
  if moddsc then
    return moddsc.rootDir
  end
  return ""
end

function ModEditManager:getCurrentEditModUuid()
  local moddsc = self:getCurrentEditModDesc()
  if moddsc then
    return moddsc.uuid
  end
  return ""
end

function ModEditManager:resetAcceSignListFile(jsonstr, uuidstr)
  local mod = ModMgr:getModPkgByID(uuidstr)
  if mod and jsonstr ~= "" then
    mod:parseAcceSignList(json2table(jsonstr))
    local path = mod._cptr:getModDir()
    path = path .. "/sign_manifest.json"
    ModMgr:writeModJsonFileByPath(path, jsonstr, mod._cptr:GetEncryptFlag())
  end
end

function ModEditManager:setStatusInfo(statusid, jsonstr)
  local buffdef = self:getStatusDefById(statusid)
  if not buffdef then
    return false
  end
  local def = ClassList.statusdef.new(buffdef)
  if def then
    def:setStatusInfo(jsonstr)
    return true
  end
  return false
end

function ModEditManager:setPackGiftInfo(packid, jsonstr, itemid)
  local pkdef = self:getPackGiftDef(itemid)
  if pkdef == nil then
    local mod = self:getCurrentEditMod()
    if mod then
      pkdef = GameMod:createPackGiftDef(0)
      pkdef.iPackID = packid
      mod:addPackGiftDef(itemid, pkdef)
      pkdef = self:getPackGiftDef(itemid)
    end
  end
  if not pkdef then
    return false
  end
  local def = ClassList.itemdef.new(pkdef)
  if def then
    def:setPackGiftInfo(jsonstr)
    return true
  end
  return false
end

function ModEditManager:resetCurrentEditMod()
  self._cptr:resetCurrentEditMod()
end

function ModEditManager:getItemEquipDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetItemEquipDefById(id)
  end
  return nil
end

function ModEditManager:getMonsterDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetMonsterDefById(id)
  end
  return nil
end

function ModEditManager:getCraftingDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetCraftingDefById(id)
  end
  return nil
end

function ModEditManager:getFurnaceDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetFurnaceDefById(id)
  end
  return nil
end

function ModEditManager:getNpcPlotDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetNpcPlotDefById(id)
  end
  return nil
end

function ModEditManager:getNpcTaskDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetNpcTaskDefById(id)
  end
  return nil
end

function ModEditManager:getStatusDefById(id)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    return curEditMod:GetBuffDefById(id)
  end
  return nil
end

function ModEditManager:getItemAllSkillString(itemid)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    local uuid = curEditMod:GetUUID()
    local cls = ModMgr:getModPkgByID(uuid)
    if cls then
      return cls:GetItemSkillJsonStringByItemId(itemid)
    end
  end
  return ""
end

function ModEditManager:clearItemSkillID(itemid)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    local uuid = curEditMod:GetUUID()
    local cls = ModMgr:getModPkgByID(uuid)
    if cls then
      return cls:DeleteSkillJsonByItemId(itemid)
    end
  end
end

function ModEditManager:saveItemSkillID(itemid, jsonstr)
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    local uuid = curEditMod:GetUUID()
    local cls = ModMgr:getModPkgByID(uuid)
    if cls then
      return cls:AddSkillJsonByItemId(itemid, jsonstr)
    end
  end
end

function ModEditManager:resetDisableIDListFile(jsonstr, uuid, disable)
  disable = disable or true
  if not jsonstr or not uuid then
    return false
  end
  local cls = ModMgr:getModPkgByID(uuid)
  if cls then
    local tab = json2table(jsonstr)
    local ret = cls:parseDiscards(tab)
    if ret then
      local path = cls:getModDir() .. "/" .. "pack_disables.json"
      ModMgr:writeModJsonFileByPath(path, jsonstr, cls:GetEncryptFlag())
      return true
    end
  end
  return false
end

function ModEditManager:requestCreateTempMapMod()
  print("requestCreateTempMapMod:")
  local uuid = ModMgr:getMapDefaultModUUID()
  local srcZip = "mods/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90.zip"
  local dstZip = "data/mods/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90.zip"
  local modDir = "data/mods/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90"
  local modUncompressDir = "data/mods"
  if not ModFileMgr:copyFileFromPkgToStdio(srcZip, dstZip) then
    print("copy zip failed")
    return false
  end
  self:DeleteStudioDir(modDir)
  if 0 ~= CSOWorld:unzipFile2StdioDir(dstZip, modUncompressDir) then
    print("uncompress zip failed")
    return false
  end
  self:DeleteStudioFile(dstZip)
  local behaviordir = modDir + "/behavior"
  if self:isStdioDirExist(behaviordir) then
    local craftingdir = behaviordir + "/crafting/"
    if not self:isStdioDirExist(craftingdir) then
      self:MakeStudioDir(craftingdir)
    end
    local furnacedir = behaviordir + "/furnace/"
    if not self:isStdioDirExist(furnacedir) then
      self:MakeStudioDir(furnacedir)
    end
    local plotdir = behaviordir + "/plot/"
    if not self:isStdioDirExist(plotdir) then
      self:MakeStudioDir(plotdir)
    end
    local taskdir = behaviordir + "/task/"
    if not self:isStdioDirExist(taskdir) then
      self:MakeStudioDir(taskdir)
    end
    local biomesdir = behaviordir + "/biome/"
    if not self:isStdioDirExist(biomesdir) then
      self:MakeStudioDir(biomesdir)
    end
    local oredir = behaviordir + "/ore/"
    if not self:isStdioDirExist(oredir) then
      self:MakeStudioDir(oredir)
    end
    local shopdir = behaviordir + "/shop/"
    if not self:isStdioDirExist(shopdir) then
      self:MakeStudioDir(shopdir)
    end
  end
  local desPath = "data/w9999998"
  if not self:isStdioDirExist(desPath) then
    self:MakeStudioDir(desPath)
  end
  ModMgr:updateModList(false)
  self:resetCurrentEditMod()
  print("requestCreateTempMapMod succeed")
  return true
end

function ModEditManager:ensureMapHasDefualtMod(owid)
  local mapModsDir = ModManager:getWorldModsDir(owid)
  local defaultModFile = mapModsDir + "/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90/pack_manifest.json"
  if self:checkFileExist(defaultModFile) then
    return true
  end
  local uuid = ModMgr:getMapDefaultModUUID()
  local srcZip = "mods/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90.zip"
  local dstZip = "data/mods/mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90.zip"
  if not ModFileMgr:copyFileFromPkgToStdio(srcZip, dstZip) then
    print("copy zip failed")
    return false
  end
  if 0 ~= CSOWorld:unzipFile2StdioDir(dstZip, mapModsDir) then
    print("uncompress zip failed")
    return false
  end
  self:DeleteStudioFile(dstZip)
  return true
end

function ModEditManager:newRequestCreateMod(jsonstrModInfo)
  print("newRequestCreateMod:")
  if not jsonstrModInfo or jsonstrModInfo == "" then
    return nil
  end
  local strUUID = self._cptr:GenerateNewUUIDString()
  local folderPath = "data/modpkg/" .. "user_" .. MODS_PACKAGE_ORIGINAL .. "_" .. strUUID .. "/"
  local snapshotPath = folderPath .. "icon.png_"
  print("folderPath:", folderPath)
  gFunc_makeStdioDir(folderPath)
  gFunc_copyPkgFile("data/modpkg/tmpImage.png", snapshotPath)
  gFunc_deleteStdioFile("data/modpkg/tmpImage.png")
  local jsonTable = json2table(jsonstrModInfo)
  local desTable = {}
  desTable.name = jsonTable.name or ""
  desTable.description = jsonTable.description or ""
  desTable.author_head_iconindex = jsonTable.headicon or 0
  desTable.open_edit = jsonTable.openedit or false
  desTable.standalone = jsonTable.standalone or false
  desTable.timeStamp = getServerTime() or 0
  desTable.picMd5 = jsonTable.picMd5 or ""
  desTable.uuid = strUUID
  desTable.authoruin = AccountManager:getUin()
  desTable.author = AccountManager:getNickName()
  desTable.pack_version = "0.1"
  desTable.api_version = "0.1"
  desTable.api_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  local manifestFileName = folderPath .. "pack_manifest.json"
  local desJsonStr = table2json(desTable)
  if not desJsonStr then
    return nil
  end
  self:__writeModfile(folderPath, "pack_manifest.json", desJsonStr, ModMgr:getEncryptFlag())
  self:MakeStudioDir(folderPath .. "behavior/")
  self:MakeStudioDir(folderPath .. "behavior/actor/")
  self:MakeStudioDir(folderPath .. "behavior/block/")
  self:MakeStudioDir(folderPath .. "behavior/item/")
  self:MakeStudioDir(folderPath .. "behavior/crafting/")
  self:MakeStudioDir(folderPath .. "behavior/furnace/")
  self:MakeStudioDir(folderPath .. "behavior/plot/")
  self:MakeStudioDir(folderPath .. "behavior/status/")
  self:MakeStudioDir(folderPath .. "behavior/task/")
  self:MakeStudioDir(folderPath .. "behavior/shop/")
  self:MakeStudioDir(folderPath .. "resource/")
  self:MakeStudioDir(folderPath .. "resource/models/")
  self:MakeStudioDir(folderPath .. "resource/shader/")
  self:MakeStudioDir(folderPath .. "resource/sounds/")
  self:MakeStudioDir(folderPath .. "resource/textures/block/")
  self:MakeStudioDir(folderPath .. "resource/textures/entity/")
  local result = ModMgr:createGameModByUUID(strUUID, MODS_PACKAGE_ORIGINAL)
  if result then
    print("newRequestCreateMod:successful: strUUID = ", strUUID)
    self._cptr:resetUserModListFile("data/modpkg", strUUID)
    return strUUID
  end
  return nil
end

function ModEditManager:requestSaveTempMapModSetting()
  self:resetCurrentEditMod()
  local curEditMod = self:getCurrentEditMod()
  if curEditMod then
    ModMgr:parseMod(false, curEditMod)
  end
  local desPath = "data/w9999998/"
  if not self:checkFileExist(desPath) then
    self:MakeStudioDir(desPath)
  end
  local modFolderPath = desPath .. "/mods/"
  if not self:checkFileExist(modFolderPath) then
    self:MakeStudioDir(modFolderPath)
  end
  ModMgr:SetCurWorldModRoot("data/w9999998/mods")
  ModMgr:writeAllocatedIdJson()
  ModMgr:enableCopyMap2TempWorld()
end

function ModEditManager:requestSaveModSetting(modName, modDesc, iconPath, openEditable, standAloneLoad, roleIconIndex, picMd5)
  local curEditDesc = self:getCurrentEditModDesc()
  if not curEditDesc then
    return false
  end
  local uuidStr = curEditDesc.uuid
  local jsontable = {}
  jsontable.name = modName
  jsontable.description = modDesc
  jsontable.author = curEditDesc.author
  jsontable.authoruin = curEditDesc.authorUin
  jsontable.pack_version = tostring(curEditDesc.packVersion)
  jsontable.author_head_iconindex = roleIconIndex
  jsontable.api_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  jsontable.open_edit = openEditable
  jsontable.standalone = standAloneLoad
  jsontable.uuid = uuidStr
  jsontable.picMd5 = picMd5
  jsontable.allocated_id_count = ModMgr:getUserModNewIdAllocated()
  jsontable.timeStamp = getServerTime() or 0
  local tmpPath = curEditDesc.rootDir .. "/pack_manifest.json"
  local jsonstring = table2json(jsontable)
  self:DeleteStudioFile(tmpPath)
  self:__writeModfile(curEditDesc.rootDir, "pack_manifest.json", jsonstring, ModMgr:getEncryptFlag())
  local pos1, pos2 = string.find(curEditDesc.rootDir, "/mods/")
  if pos1 and modName ~= curEditDesc.name then
    local path = "data/mods/" .. modName .. "_0.1_" .. curEditDesc.uuid .. "/"
    gFunc_renameStdioPath(curEditDesc.rootDir, path)
  end
  ModMgr:updateModList(true)
  local dstmoddesc = ModMgr:getModDescByUUID(uuidStr)
  local mod = ModMgr:findModFromLibrary(uuidStr)
  if dstmoddesc and mod then
    local curEditMod = self:getCurrentEditMod()
    ModMgr:parseMod(false, curEditMod)
    local rootdir = string.sub(dstmoddesc.rootDir, 1, -2)
    ModMgr:SetCurWorldModRoot(rootdir)
  end
  local ix1 = string.find(tmpPath, "data/modpkg")
  if not ix1 then
    ModMgr:writeAllocatedIdJson()
  end
  return true
end

function ModEditManager:requestSaveUserModAllocatedId()
  print("requestSaveUserModAllocatedId:")
  local curEditMod = self:getCurrentEditMod()
  local curEditDesc = self:getCurrentEditModDesc()
  if not curEditMod or not curEditDesc then
    return false
  end
  if curEditDesc.uuid == ModMgr:getUserDefaultModUUID() then
    local filename = curEditDesc.rootDir .. "/pack_manifest.json"
    local strJson = self:__readModFile(filename, curEditDesc.encrypted)
    if not strJson then
      return false
    end
    local jsontable = json2table(strJson)
    if not jsontable then
      return false
    end
    jsontable.allocated_id_count = ModMgr:getUserModNewIdAllocated()
    self:__writeModfile(nil, filename, table2json(jsontable), curEditDesc.encrypted)
    return true
  end
  return false
end

function ModEditManager:newRequestParseData(strJsonData, strUUID, nModType)
  print("newRequestParseData:")
  print("strUUID:", strUUID)
  print("nModType:", nModType)
  if not strJsonData or not strUUID then
    return false
  end
  local curEditMod = self:getCurrentEditMod()
  local curEditDesc = self:getCurrentEditModDesc()
  if not curEditMod or not curEditDesc then
    return false
  end
  local dstmoddesc = ModMgr:getModDescByUUID(strUUID)
  local mod = ModMgr:findModFromLibrary(strUUID)
  if not dstmoddesc or not mod then
    return false
  end
  local tempObj = json2table(strJsonData)
  if tempObj.data then
    local dataArray = tempObj.data
    for i = 1, #dataArray do
      local obj = dataArray[i]
      if nModType == BLOCK_MOD then
        if obj.ID then
          local defId = obj.ID
          local def = curEditMod:GetBlockDefById(defId)
          if def then
            local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
            mod:addExportInnerId(CustomBlock, defId, strKey)
            if self:copyBlock(def.EnglishName, curEditDesc, curEditMod, dstmoddesc) then
              local resType = -1
              if def.Type == "custombasic" then
                resType = MOD_CUSTOM_MODEL
              elseif def.Type == "fullycustomblock" then
                resType = MOD_FULLY_CUSTOM_MODEL
              elseif def.Type == "importmodel" then
                resType = MOD_IMPORT_MODEL
              end
              if 0 <= resType then
                self:copyResToMod(resType, def.Texture2, dstmoddesc)
              end
            end
          end
        end
      elseif nModType == ITEM_MOD then
        local defId = obj.ID
        local def = self:getItemDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomItem, defId, strKey)
          if self:copyItem(def.EnglishName, curEditDesc, curEditMod, dstmoddesc) then
            local resType = -1
            if def.MeshType == CUSTOM_GEN_MESH then
              resType = MOD_CUSTOM_MODEL
            elseif def.MeshType == FULLY_CUSTOM_GEN_MESH then
              resType = MOD_FULLY_CUSTOM_MODEL
            elseif def.MeshType == IMPORT_MODEL_GEN_MESH then
              resType = MOD_IMPORT_MODEL
            end
            if 0 <= resType then
              self:copyResToMod(resType, def.Model, dstmoddesc)
            end
            local equipDef = self:getItemEquipDefById(defId)
            if equipDef then
              for j = 1, equipDef.nPartCount do
                local partDef = equipDef.partDef[j - 1]
                local resType = -1
                if partDef.MeshType == CUSTOM_GEN_MESH then
                  resType = MOD_CUSTOM_MODEL
                elseif partDef.MeshType == FULLY_CUSTOM_GEN_MESH then
                  resType = MOD_FULLY_CUSTOM_MODEL
                elseif partDef.MeshType == IMPORT_MODEL_GEN_MESH then
                  resType = MOD_IMPORT_MODEL
                end
                if 0 <= resType then
                  self:copyResToMod(resType, partDef.Model, dstmoddesc)
                end
              end
            end
          end
        end
      elseif nModType == ACTOR_MOD then
        local defId = obj.ID
        local def = self:getMonsterDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomMonster, defId, strKey)
          if self:copyActor(def.EnglishName, curEditDesc, curEditMod, dstmoddesc) then
            local resType = -1
            if def.ModelType == MONSTER_CUSTOM_MODEL then
              resType = MOD_ACTOR_CUSOTM_MODEL
            elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
              resType = MOD_FULLY_CUSTOM_MODEL
            elseif def.ModelType == MONSTER_IMPORT_MODEL then
              resType = MOD_IMPORT_MODEL
            end
            if 0 <= resType then
              self:copyResToMod(resType, def.Model, dstmoddesc)
            end
          end
          local shopNum = DefMgr:getNpcShopDefNum()
          for j = 1, shopNum do
            local shopDef = DefMgr:getNpcShopDefByIndex(j - 1)
            if shopDef and DefMgr:getNpcShopNpcInnerId(shopDef.sInnerKey, shopDef.iShopID / 100, shopDef.iShopID / 100) == def.ID then
              self:copyShop(shopDef.EnglishName, curEditDesc, curEditMod, dstmoddesc)
            end
          end
        end
      elseif nModType == CRAFT_MOD then
        local defId = obj.realID
        local def = self:getCraftingDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomCrafting, defId, strKey)
          self:copyCrafting(def.EnglishName, curEditDesc, curEditMod, dstmoddesc)
        end
      elseif nModType == FURNACE_MOD then
        local defId = obj.realID
        local def = self:getFurnaceDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomFurnace, defId, strKey)
          self:copyFurnace(def.EnglishName, curEditDesc, curEditMod, dstmoddesc)
        end
      elseif nModType == PLOT_MOD then
        local defId = obj.ID
        local def = self:getNpcPlotDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomPlot, defId, strKey)
          self:copyPlot(def.EnglishName, curEditDesc, curEditMod, dstmoddesc)
          local taskNum = def:getCreateTaskIDNum()
          for j = 1, taskNum do
            local taskId = def:getCreateTaskID(j - 1)
            local taskDef = self:getNpcTaskDefById(taskId)
            if taskDef then
              local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, taskDef.EnglishName)
              mod:addExportInnerId(CustomTask, taskId, strKey)
              self:copyTask(taskDef.EnglishName, curEditDesc, curEditMod, dstmoddesc)
            end
          end
        end
      elseif nModType == STATUS_MOD then
        local defId = obj.ID
        local def = self:getStatusDefById(defId)
        if def then
          local strKey = mod:getModsKey(tostring(curEditDesc.authorUin), curEditDesc.uuid, def.EnglishName)
          mod:addExportInnerId(CustomStatus, defId, strKey)
          self:copyStatus(def.EnglishName, curEditDesc, curEditMod, dstmoddesc)
        end
      end
    end
  end
  local modsize = self:GetFileSize(dstmoddesc.rootDir)
  dstmoddesc.size = modsize
  mod:saveCusomModelRef()
end

function ModEditManager:copyBlock(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyBlock:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/block/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/resource/textures/block/" .. filename .. ".png_"
  local dstpath = dstmoddesc.rootDir .. "/resource/textures/block/" .. filename .. ".png_"
  if self:checkFileExist(srcpath) and not self:CopyPkgFile(srcpath, dstpath) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  srcpath = srcmoddesc.rootDir .. "/behavior/block/" .. filename .. ".json"
  dstpath = dstmoddesc.rootDir .. "/behavior/block/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  folderdir = dstmoddesc.rootDir + "/behavior/item/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  srcpath = srcmoddesc.rootDir .. "/behavior/item/" .. filename .. ".json"
  dstpath = dstmoddesc.rootDir .. "/behavior/item/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyItem(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyItem:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/item/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/resource/textures/item/" .. filename .. ".png_"
  local dstpath = dstmoddesc.rootDir .. "/resource/textures/item/" .. filename .. ".png_"
  if self:checkFileExist(srcpath) and not self:CopyPkgFile(srcpath, dstpath) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  srcpath = srcmoddesc.rootDir .. "/behavior/item/" .. filename .. ".json"
  dstpath = dstmoddesc.rootDir .. "/behavior/item/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyActor(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyActor:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/actor/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/resource/textures/entity/" .. filename .. ".png_"
  local dstpath = dstmoddesc.rootDir .. "/resource/textures/entity/" .. filename .. ".png_"
  if self:checkFileExist(srcpath) and not self:CopyPkgFile(srcpath, dstpath) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  srcpath = srcmoddesc.rootDir .. "/behavior/actor/" .. filename .. ".json"
  dstpath = dstmoddesc.rootDir .. "/behavior/actor/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyPhyMaterial(filename, srcmoddesc, srcmod, dstmoddesc)
end

function ModEditManager:copyCrafting(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyCrafting:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/crafting/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/crafting/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/crafting/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyFurnace(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyFurnace:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/furnace/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/furnace/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/furnace/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyPlot(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyPlot:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/plot/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/plot/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/plot/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyTask(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyTask:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/task/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/task/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/task/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyShop(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyShop:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/shop/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/shop/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/shop/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc, SubModType_Shop) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyStatus(filename, srcmoddesc, srcmod, dstmoddesc)
  print("copyShop:")
  if not (filename and srcmoddesc and srcmod) or not dstmoddesc then
    return false
  end
  local encrypted = dstmoddesc.encrypted
  local folderdir = dstmoddesc.rootDir + "/behavior/status/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  local srcpath = srcmoddesc.rootDir .. "/behavior/status/" .. filename .. ".json"
  local dstpath = dstmoddesc.rootDir .. "/behavior/status/" .. filename .. ".json"
  if self:checkFileExist(srcpath) and not self:copyPlugin(srcpath, dstpath, dstmoddesc) then
    print("copy failed: ", srcpath, dstpath)
    return false
  end
  print("successful!")
  return true
end

function ModEditManager:copyResToMod(nResType, strResName, dstmoddesc)
  if not dstmoddesc then
    return
  end
  local mod = ModMgr:findModFromLibrary(dstmoddesc.uuid)
  if not mod then
    return
  end
  local folderdir = dstmoddesc.rootDir .. "/resource/"
  if not self:isStdioDirExist(folderdir) then
    self:MakeStudioDir(folderdir)
  end
  print("copyResToMod ", dstmoddesc.uuid, strResName)
  local _owid = -1
  if CurWorld then
    _owid = CurWorld:getOWID()
  end
  if nResType == MOD_CUSTOM_MODEL or nResType == MOD_ACTOR_CUSOTM_MODEL then
    CustomModelMgr:copyModelFileByModDir(folderdir, strResName, nResType == MOD_ACTOR_CUSOTM_MODEL, CUSTOM_MODEL_TYPE, mod, _owid)
  elseif nResType == MOD_FULLY_CUSTOM_MODEL then
    FullyCustomModelMgr:copyModelFileByModDir(folderdir, strResName, mod, _owid)
  elseif nResType == MOD_IMPORT_MODEL then
    ImportCustomModelMgr:copyModelFileByModDir(folderdir, strResName, mod, _owid)
  end
end

function ModEditManager:copyPlugin(srcpath, dstpath, dstmoddesc, modtype)
  if not (srcpath and dstpath) or not dstmoddesc then
    return false
  end
  modtype = modtype or 0
  local strJson = self:ReadFile(srcpath)
  if not strJson or strJson == "" then
    return false
  end
  local jsonPack = json2table(strJson)
  if not jsonPack then
    return false
  end
  local fromLibToMap = dstmoddesc.uuid == ModMgr:getMapDefaultModUUID()
  if not fromLibToMap then
    if jsonPack.mod_desc and jsonPack.mod_desc.uuid then
      jsonPack.mod_desc.uuid = dstmoddesc.uuid
    end
    if modtype == SubModType_Shop and jsonPack.property then
      local property = jsonPack.property
      if property.sInnerKey then
        local strInnerKey = property.sInnerKey
        local userDefultUuid = ModMgr:getUserDefaultModUUID()
        local pos1, pos2 = string.find(strInnerKey, userDefultUuid, 1, true)
        if pos1 then
          strInnerKey = string.sub(strInnerKey, 1, pos1 - 1) .. dstmoddesc.uuid .. string.sub(strInnerKey, pos2 + 1)
        else
          local mapDefultUuid = ModMgr:getMapDefaultModUUID()
          pos1, pos2 = string.find(strInnerKey, mapDefultUuid, 1, true)
          if pos1 then
            strInnerKey = string.sub(strInnerKey, 1, pos1 - 1) .. dstmoddesc.uuid .. string.sub(strInnerKey, pos2 + 1)
          end
        end
        jsonPack.property.sInnerKey = strInnerKey
      end
    end
  end
  local desJsonStr = table2json(jsonPack)
  self:__writeModfile(nil, dstpath, desJsonStr, dstmoddesc.encrypted)
  return true
end

function ModEditManager:isModSetting(modName, modDesc, openEditable, standAloneLoad, roleIconIndex, picMd5)
  local curEditMod = self:getCurrentEditMod()
  local curEditDesc = self:getCurrentEditModDesc()
  if not curEditMod or not curEditDesc then
    return false
  end
  local jsontable = {}
  jsontable.name = modName
  jsontable.description = modDesc
  jsontable.author = curEditDesc.author
  jsontable.authoruin = curEditDesc.authorUin
  jsontable.pack_version = tostring(curEditDesc.packVersion)
  jsontable.author_head_iconindex = roleIconIndex
  jsontable.api_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  jsontable.open_edit = openEditable or false
  jsontable.standalone = standAloneLoad or false
  jsontable.uuid = curEditDesc.uuid
  jsontable.timeStamp = curEditDesc.timeStamp
  jsontable.picMd5 = curEditDesc.picMd5
  if curEditDesc.uuid == ModMgr:getUserDefaultModUUID() then
    jsontable.allocated_id_count = ModMgr:getUserModNewIdAllocated()
  end
  local filename = curEditDesc.rootDir .. "/pack_manifest.json"
  local strJson = self:__readModFile(filename, curEditDesc.encrypted)
  if not strJson then
    return false
  end
  local jsontable2 = json2table(strJson)
  if not jsontable2 then
    return false
  end
  jsontable2.timeStamp = curEditDesc.timeStamp
  jsontable2.pack_version = tostring(curEditDesc.packVersion)
  if curEditDesc.uuid ~= ModMgr:getUserDefaultModUUID() then
    jsontable2.allocated_id_count = nil
  end
  for k, v in pairs(jsontable) do
    if jsontable2[k] ~= v then
      return false
    end
  end
  return true
end

function ModEditManager:GetModDef(modtype, id, library)
  local def
  if library == 1 then
    if modtype == "actor" then
      def = MonsterCsv:get(id)
    elseif modtype == "block" then
      def = BlockDefCsv:get(id, false)
    elseif modtype == "item" then
      def = ItemDefCsv:get(id)
    elseif modtype == "craft" then
      def = DefMgr:getCraftingDef(id)
    elseif modtype == "furnace" then
      def = DefMgr:getFurnaceDef(id)
    elseif modtype == "plot" then
      def = DefMgr:getNpcPlotDef(id)
    elseif modtype == "status" then
      def = DefMgr:getStatusDef(id)
    end
  elseif modtype == "actor" then
    def = ModEditorMgr:getMonsterDefById(id)
  elseif modtype == "block" then
    def = ModEditorMgr:getBlockDefById(id)
  elseif modtype == "item" then
    def = ModEditorMgr:getItemDefById(id)
  elseif modtype == "craft" then
    def = ModEditorMgr:getCraftingDefById(id)
  elseif modtype == "furnace" then
    def = ModEditorMgr:getFurnaceDefById(id)
  elseif modtype == "plot" then
    def = ModEditorMgr:getNpcPlotDefById(id)
  elseif modtype == "status" then
    def = ModEditorMgr:getStatusDefById(id)
  end
  return def
end

function ModEditManager:SetNeedRefresh(bneed)
  self.bNeedRefresh = bneed
end

function ModEditManager:GetRefreshMods(modtype, id)
  if not self.bNeedRefresh then
    return
  end
  self:SetNeedRefresh(false)
  local def
  if modtype == "actor" then
    def = self:getMonsterDefById(id)
  elseif modtype == "block" then
    def = self:getBlockDefById(id)
  elseif modtype == "item" then
    def = self:getItemDefById(id)
  elseif modtype == "craft" then
    def = self:getCraftingDefById(id)
  elseif modtype == "furnace" then
    def = self:getFurnaceDefById(id)
  elseif modtype == "plot" then
    def = self:getNpcPlotDefById(id)
  elseif modtype == "status" then
    def = self:getStatusDefById(id)
  end
  return def
end
