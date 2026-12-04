_G.table2json = _G.table2json or function(data)
  if type(data) ~= "table" then
    return ""
  end
  local ok, json = pcall(JSON.encode, JSON, data)
  if not ok then
    print("JSON.encode Error!", table.tostring(data))
    return ""
  end
  return json
end
_G.json2table = _G.json2table or function(json)
  if type(json) ~= "string" or string.len(json) == 0 then
    return {}
  end
  local ok, data = pcall(JSON.decode, JSON, json)
  if not ok then
    print("JSON.decode Error!", json)
    return {}
  end
  if type(data) ~= "table" then
    return {}
  end
  return data
end

function ParseMapModPkgs(addpool, mod, type, flags)
  if ModMgr.parseModEx then
    return ModMgr:parseModEx(addpool, mod, type, flags)
  end
end

function ReleaseModPkg(uuid)
  if ModMgr.releaseModPkg then
    ModMgr:releaseModPkg(uuid)
  end
end

function GetTxtDescInModsOfMapAndSave(owid, type)
  ModMgr:GetTxtDescInModsOfMapAndSave(owid, type)
end

function ConvertModParams(uuid)
  ModMgr:ConvertModParam(uuid)
end

local ModManager = SandboxClass:Class("ModManager")

function ModManager:constructor(param)
  self._mgr = ModManager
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
      end
    end,
    __newindex = function(t, k, v)
      t._mgr[k] = v
    end
  })
  self.m_Mods = {}
end

function ModManager:getEncryptFlag()
  return self._cptr:getEncryptFlag()
end

function ModManager:getCurModPath(owid)
  return "data/w" .. owid .. "/mods"
end

function ModManager:getCurModPkgPath(owid)
  return "data/w" .. owid .. "/modpkg"
end

function ModManager:getModPkgByID(uuid)
  if self.m_Mods[uuid] then
    return self.m_Mods[uuid]
  end
end

function ModManager:delcomma(str)
  local pos1, pos2 = string.find(str, ",}")
  if not pos1 then
    pos1, pos2 = string.find(str, ",[%s]*}")
  end
  if not pos1 and not pos2 then
    return str
  else
    str = string.sub(str, 1, pos1 - 1) .. string.sub(str, pos1 + 1)
  end
  return self:delcomma(str)
end

function ModManager:readModJsonFileByPath(filepath, ency)
  local file = io.open(LuaInterface:getStdioRoot() .. filepath, "r")
  if not file then
    return false, ""
  end
  local content = file:read("*a")
  file:close()
  if not content then
    return false, ""
  end
  if ency then
    local len = content and string.len(content)
    content = xxtea.decrypt(content, len, "b64") or ""
  end
  content = self:delcomma(content)
  return true, content
end

function ModManager:enableCopyMap2TempWorld()
  local dst_path = self._cptr:GetCurWorldModRoot()
  if not gFunc_isStdioDirExist(dst_path) then
    gFunc_makeStdioDir(dst_path)
  end
  local modFolderPath = "data/w9999998/mods/"
  if not gFunc_isStdioDirExist(modFolderPath) then
    gFunc_makeStdioDir(modFolderPath)
  end
  local modFolderMapPath = modFolderPath + "mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90/"
  if not gFunc_isStdioDirExist(modFolderMapPath) then
    gFunc_makeStdioDir(modFolderMapPath)
  end
  local behaviordir = modFolderMapPath + "behavior/"
  if not gFunc_isStdioDirExist(behaviordir) then
    gFunc_makeStdioDir(behaviordir)
  end
  local tempDir = behaviordir + "crafting/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "furnace/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "plot/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "task/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "shop/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "biome/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "ore/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "block/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "actor/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  tempDir = behaviordir + "item/"
  if gFunc_isStdioDirExist(tempDir) then
    gFunc_deleteStdioDir(tempDir)
  end
  gFunc_makeStdioDir(tempDir)
  local jsontable = {}
  jsontable.name = ""
  jsontable.description = ""
  jsontable.author = AccountManager:getNickName()
  jsontable.pack_version = "0.1"
  jsontable.authoruin = AccountManager:getUin()
  jsontable.api_version = GetClientInfo():clientVersionToStr(GetClientInfo():GetClientVersion())
  jsontable.open_edit = true
  jsontable.uuid = "2b96d66d-509b-475b-96fe-7fc131bc2b90"
  local path = modFolderPath .. "/pack_manifest.json"
  self:writeModJsonFileByPath(path, table2json(jsontable), false)
  local uuidStr = self:getMapDefaultModUUID()
  self:copyMods2Map(uuidStr, "w9999998")
  return true
end

function ModManager:copyMods2Map(uuid, owid, specialType)
  specialType = specialType or NORMAL_WORLD
  local mod_src = self._cptr:findModFromLibrary(uuid)
  local desc_src = self._cptr:getModDescByUUID(uuid)
  if not mod_src or not desc_src then
    return false
  end
  local moddir_src = mod_src:getModDir()
  local rootpath = "data"
  if HOME_GARDEN_WORLD == specialType then
    rootpath = rootpath .. "/homegarden/homegarden_map"
  end
  local modFolderPath = rootpath .. "/" .. owid .. "/mods"
  
  local function copyfilebydir(dir)
    local srcdir = LuaInterface:getStdioRoot() .. moddir_src .. "/" .. dir
    local size = gFunc_directoryParseCreate(srcdir)
    for i = 1, size do
      local ok, dirChild, isdir = gFunc_directoryParseGetResult(i - 1, "", true)
      if ok and dirChild and not isdir then
        local uuidStr = self:getMapDefaultModUUID()
        local src = moddir_src .. "/" .. dir .. "/" .. dirChild
        local des = modFolderPath .. "/mapdefault_0.1_" .. uuidStr .. "/" .. dir .. "/" .. dirChild
        gFunc_copyPkgFile(src, des)
      end
    end
  end
  
  local dirlist = {
    "behavior/block",
    "behavior/item",
    "behavior/actor",
    "behavior/horse",
    "behavior/buff",
    "behavior/crafting",
    "behavior/furnace",
    "behavior/plot",
    "behavior/task",
    "behavior/shop",
    "behavior/status",
    "behavior/biome",
    "behavior/ore"
  }
  for i = 1, #dirlist do
    copyfilebydir(dirlist[i])
  end
end

function ModManager:writeModJsonFileByPath(filepath, content, ency)
  print(content)
  local file = io.open(LuaInterface:getStdioRoot() .. filepath, "w")
  if not file then
    return false
  end
  if ency then
    local len = content and string.len(content)
    content = xxtea.encrypt(content, len, "b64") or ""
  end
  print(content)
  file:write(content)
  file:close()
  return true
end

function ModManager:modIsImportInMap(owid, uuid, modType)
  local path = "data/w" .. owid .. "/modpkg/user_" .. modType .. "_" .. uuid
  if gFunc_isStdioDirExist(path) then
    return true
  end
  return false
end

function ModManager:parseModEx(addpool, mod, parsetype, flags)
  if mod == nil then
    return false
  end
  local Modpkg = SandboxClass.GameModPkg:new(mod, parsetype, flags)
  Modpkg:parseModInfo()
  if parsetype then
    Modpkg:ParseMapModPkgs()
    Modpkg:parseExportAlloctId()
    if flags and LuaInterface:band(flags, LMF_ParseComponents) > 0 then
      Modpkg:parseAllMod()
    end
  end
  local uuid = mod:GetUUID()
  if addpool or not self.m_Mods[uuid] then
    self.m_Mods[uuid] = Modpkg
  else
    self.m_Mods[uuid]:SyncData(Modpkg)
  end
  return true
end

function ModManager:ConvertModParam(uuid)
  if uuid then
    local v = self.m_Mods[uuid]
    if v then
      v:convertModParam()
    end
  end
end

function ModManager:releaseModPkg(uuid)
  if uuid then
    local v = self.m_Mods[uuid]
    if v then
      v:destructor()
    end
    self.m_Mods[uuid] = nil
  else
    for k, v in pairs(self.m_Mods) do
      v:destructor()
    end
    self.m_Mods = {}
  end
end

function ModManager:getModNumByUUID(uuid)
  if self.m_Mods[uuid] then
    return self.m_Mods[uuid]:getModNum()
  end
  return 0
end

function ModManager:getModDescByUUID(uuid)
  if uuid == nil then
    print(debug.traceback())
    assert(0)
    return nil
  end
  return self._cptr:getModDescByUUID(uuid)
end

function ModManager:GetTxtDescInModsOfMapAndSave(owid, onGame, specialType)
  onGame = onGame or true
  specialType = specialType or 0
  if onGame and self:isExistMod(owid, false) == false then
    return
  end
  local rootpath = "data"
  if specialType == 1 then
    rootpath = rootpath .. "/homegarden/homegarden_map"
  end
  local modFolderPath = rootpath .. "/w" .. owid .. "/mods"
  if not gFunc_isStdioDirExist(modFolderPath) then
    return
  end
  local lang = get_game_lang()
  local modpaths = {
    "plot",
    "task",
    "block",
    "actor",
    "item",
    "shop",
    "status"
  }
  
  local function GetTxtDescOfPlotMod(jstab, filename)
    local property = jstab.property
    local target_str = ""
    if not property then
      return
    end
    if property.name and property.name ~= "" then
      target_str = target_str .. property.name .. ";"
    end
    if property.content then
      for i = 1, #property.content do
        if property.content[i].text and property.content[i].text ~= "" then
          target_str = target_str .. property.content[i].text .. ";"
        end
        if property.content[i].answer then
          for j = 1, #property.content[i].answer do
            local answer_txt = ""
            answer_txt = property.content[i].answer[j].text
            if property.content[i].answer[j].multilangtext then
              local multiLangText = property.content[i].answer[j].multilangtext
              multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
              if multiLangText and multiLangText ~= "" then
                answer_txt = multiLangText
              end
            end
            if answer_txt and answer_txt ~= "" then
              target_str = target_str .. answer_txt .. ";"
            end
          end
        end
        if property.content[i].multilangtext then
          local multiLangText = property.content[i].multilangtext
          multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
          if multiLangText and multiLangText ~= "" then
            target_str = target_str .. multiLangText .. ";"
          end
        end
      end
    end
    if target_str ~= "" then
      WorldStringManager:insert(filename, target_str, WSB_PLOT_MOD, owid, specialType)
    end
  end
  
  local function GetTxtDescOfTaskMod(jstab, filename)
    local jstab = jstab.property
    if not jstab then
      return
    end
    local target_str = ""
    local taskdef
    if jstab.id then
      taskdef = GameMod:createNpcTaskDef(jstab.id)
    end
    if not taskdef and jstab.copyid then
      taskdef = GameMod:createNpcTaskDef(jstab.copyid)
    end
    if not taskdef then
      return
    end
    if jstab.name and jstab.name ~= "" then
      target_str = target_str .. jstab.name .. ";"
    end
    if jstab.multilangtext then
      local multiLangText = jstab.multilangtext
      multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
      if multiLangText and multiLangText ~= "" then
        target_str = target_str .. multiLangText .. ";"
      end
    end
    
    local function parsestr(data, ix)
      local num = taskdef:getDialogueNum(ix)
      for i = 1, #data do
        local txt = data[i].text
        if txt and txt ~= "" then
          if i <= num then
            local def = taskdef:getDialogueDef(ix, i - 1)
            if def then
              local str = def.Text
              if string.sub(str, 1, 1) == "@" then
                local sid = tonumber(string.sub(str, 1))
                if GetS(sid) ~= txt then
                  target_str = target_str .. txt .. ";"
                end
              else
                target_str = target_str .. txt .. ";"
              end
            else
              target_str = target_str .. txt .. ";"
            end
          else
            target_str = target_str .. txt .. ";"
          end
        end
        if data[i].multilangtext and ix == 0 then
          local multiLangText = data[i].multilangtext
          multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
          if multiLangText and multiLangText ~= "" then
            target_str = target_str .. multiLangText .. ";"
          end
        end
        if data[i].answer then
          for j = 1, #data[i].answer do
            local txt = data[i].answer[j].text
            if txt and txt ~= "" then
              if i <= num then
                local def = taskdef:getDialogueDef(ix, i - 1)
                if def then
                  local asnum = def.getAnswerNum()
                  if j <= asnum and def.getAnswerDef(j - 1) then
                    local str = def.getAnswerDef(j - 1).Text
                    if string.sub(str, 1, 1) == "@" then
                      local sid = tonumber(string.sub(str, 1))
                      if GetS(sid) ~= txt then
                        target_str = target_str .. txt .. ";"
                      end
                    else
                      target_str = target_str .. txt .. ";"
                    end
                  else
                    target_str = target_str .. txt .. ";"
                  end
                else
                  target_str = target_str .. txt .. ";"
                end
              else
                target_str = target_str .. txt .. ";"
              end
            end
          end
        end
      end
    end
    
    if jstab.plot_dialogue then
      parsestr(jstab.plot_dialogue, 0)
    end
    if jstab.uncompleted_dialogue then
      parsestr(jstab.uncompleted_dialogue, 1)
    end
    if jstab.completed_dialogue then
      parsestr(jstab.completed_dialogue, 2)
    end
    if target_str ~= "" then
      WorldStringManager:insert(filename, target_str, WSB_TASK_MOD, owid)
    end
  end
  
  local function GetTxtDescOfBlockMod(jstab, filename)
    local target_str = ""
    local blockdef
    local property = jstab.property
    if property.id then
      blockdef = GameMod:createBlockDef(property.id, true)
    end
    if not blockdef and property.copyid then
      blockdef = GameMod:createBlockDef(property.copyid, true)
    end
    if blockdef then
      local data
      if jstab.item_property then
        data = jstab.item_property
      elseif property.english_name then
        local ename = property.english_name
        if ename == "" then
          return
        end
        local ret, content = ModMgr:readModJsonFileByPath(modFolderPath .. "/behavior/item/" .. ename .. ".json", false)
        if ret then
          local etab = json2table(content)
          data = etab.property
        end
      end
      if not data then
        return
      end
      if data.name and data.name ~= "" and data.name ~= blockdef.Name then
        target_str = target_str .. data.name .. ";"
      end
      if data.describe and data.describe ~= "" and data.describe ~= blockdef.MultiLangDesc then
        target_str = target_str .. data.describe .. ";"
      end
      if data.multilangname then
        local multiLangText = data.multilangname
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" and blockdef.MultiLangName then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if data.multilangdesc then
        local multiLangText = data.multilangdesc
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" and blockdef.MultiLangDesc then
          target_str = target_str .. multiLangText .. ";"
        end
      end
    end
    if property.name and property.name ~= "" then
      target_str = target_str .. property.name .. ";"
    end
    if target_str ~= "" then
      local keystrstr = tostring(AccountManager:getUin()) .. filename
      WorldStringManager:insert(keystrstr, target_str, WSB_BLOCK_MOD, owid)
    end
  end
  
  local function GetTxtDescOfMonsterMod(jstab, filename)
    jstab = jstab.property
    if not jstab then
      return
    end
    
    local function checkActorCopyID(actorid)
      actorid = tonumber(actorid)
      local num = DefMgr:getAntiCrackToLoadNum()
      for i = 1, num do
        local anticrack = DefMgr:getAntiCrackToLoadDef(i - 1)
        if anticrack and anticrack.Type == 3 and anticrack.ID == actorid then
          return 3400
        end
      end
      return actorid
    end
    
    local actorid = -1
    local target_str = ""
    if jstab.id then
      actorid = jstab.id
    end
    if jstab.copyid then
      actorid = checkActorCopyID(jstab.copyid)
    end
    local customDef = GameMod:createMonsterDef(actorid)
    local customDefOri = GameMod:createMonsterDef(actorid, true)
    if customDef then
      if jstab.name and jstab.name ~= "" and jstab.name ~= customDef.Name then
        target_str = target_str .. jstab.name .. ";"
      end
      if jstab.desc and jstab.desc ~= "" then
        target_str = target_str .. jstab.desc .. ";"
      end
      if jstab.dialogue and jstab.dialogue ~= "" and (not (customDefOri and customDefOri.Dialogue) or jstab.dialogue ~= customDefOri.Dialogue) then
        target_str = target_str .. jstab.dialogue .. ";"
      end
      if jstab.english_name and jstab.english_name ~= "" then
        filename = jstab.english_name
      end
      if jstab.multilangname then
        local multiLangText = jstab.multilangname
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" and customDef.Name then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if jstab.multilangdesc then
        local multiLangText = jstab.multilangdesc
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if target_str ~= "" then
        local keystrstr = tostring(AccountManager:getUin()) .. filename
        WorldStringManager:insert(keystrstr, target_str, WSB_ACTOR_MOD, owid)
      end
    end
  end
  
  local function GetTxtDescOfItemMod(jstab, filename)
    jstab = jstab.property
    if not jstab then
      return
    end
    local itemid = -1
    local target_str = ""
    if jstab.id then
      itemid = jstab.id
    end
    if jstab.copyid then
      itemid = jstab.copyid
    end
    local customDef = GameMod:createItemDef(itemid)
    if customDef then
      if jstab.name and jstab.name ~= "" and jstab.name ~= customDef.Name then
        target_str = target_str .. jstab.name .. ";"
      end
      if jstab.describe and jstab.describe ~= "" and jstab.describe ~= customDef.Desc then
        target_str = target_str .. jstab.describe .. ";"
      end
      if jstab.english_name and jstab.english_name ~= "" then
        filename = jstab.english_name
      end
      if jstab.multilangname then
        local multiLangText = jstab.multilangname
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" and customDef.Name then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if jstab.multilangdesc then
        local multiLangText = jstab.multilangdesc
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang) or ""
        if multiLangText and multiLangText ~= "" and customDef.Desc ~= multiLangText then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if target_str ~= "" then
        local keystrstr = tostring(AccountManager:getUin()) .. filename
        WorldStringManager:insert(keystrstr, target_str, WSB_ITEM_MOD, owid)
      end
    end
  end
  
  local function GetTxtDescOfNPCShopMod(jstab, filename)
    jstab = jstab.property
    local target_str = ""
    if not jstab then
      return
    end
    if jstab.sShopName and jstab.sShopName ~= "" then
      target_str = target_str .. jstab.sShopName .. ";"
    end
    if jstab.sShopDesc and jstab.sShopDesc ~= "" then
      target_str = target_str .. jstab.sShopDesc .. ";"
    end
    if jstab.english_name and jstab.english_name ~= "" then
      filename = jstab.english_name
    end
    if target_str ~= "" then
      local keystrstr = tostring(AccountManager:getUin()) .. filename
      WorldStringManager:insert(keystrstr, target_str, WSB_NPCSHOP_MOD, owid)
    end
  end
  
  local function GetTxtDescOfStatusMod(jstab, filename)
    jstab = jstab.property
    local statusId = -1
    local target_str = ""
    if jstab.id then
      statusId = jstab.id
    end
    if jstab.copyid then
      statusId = jstab.copyid
    end
    local customDef = GameMod:createStatusDef(statusId)
    if customDef then
      if jstab.name and jstab.name ~= "" and jstab.name ~= customDef.Name then
        target_str = target_str .. jstab.name .. ";"
      end
      if jstab.describe and jstab.describe ~= "" and jstab.describe ~= customDef.Desc then
        target_str = target_str .. jstab.describe .. ";"
      end
      if jstab.english_name and jstab.english_name ~= "" then
        filename = jstab.english_name
      end
      if jstab.multilangname then
        local multiLangText = jstab.multilangname
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang)
        if multiLangText and multiLangText ~= "" and customDef.Name then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if jstab.multilangdesc then
        local multiLangText = jstab.multilangdesc
        multiLangText = GetClientInfo():parseTextFromLanguageJson(multiLangText, lang)
        if multiLangText and multiLangText ~= "" and customDef.Desc ~= multiLangText then
          target_str = target_str .. multiLangText .. ";"
        end
      end
      if target_str ~= "" then
        local keystrstr = tostring(AccountManager:getUin()) .. filename
        WorldStringManager:insert(keystrstr, target_str, WSB_STATUS_MOD, owid)
      end
    end
  end
  
  WorldStringManager:removeFile(WSB_PLOT_MOD)
  WorldStringManager:removeFile(WSB_TASK_MOD)
  WorldStringManager:removeFile(WSB_BLOCK_MOD)
  WorldStringManager:removeFile(WSB_ACTOR_MOD)
  WorldStringManager:removeFile(WSB_ITEM_MOD)
  WorldStringManager:removeFile(WSB_NPCSHOP_MOD)
  WorldStringManager:removeFile(WSB_STATUS_MOD)
  local dirResult = MdirScaner()
  ModFileMgr:scanOneLevel(modFolderPath, dirResult, true)
  local defaultUUID = ModMgr:getMapDefaultModUUID()
  local dirCount = dirResult:getcount()
  for j = 0, dirCount - 1 do
    local dir1 = dirResult:getPathIndex(j)
    local str1 = string.gsub(dir1, "-", "_")
    local str2 = string.gsub(defaultUUID, "-", "_")
    if string.find(str1, str2) then
      modFolderPath = dir1
      for k, v in pairs(modpaths) do
        local dir = dir1 .. "/behavior/" .. v
        if gFunc_isStdioDirExist(dir) then
          local files = ModFileMgr:getModFile(dir)
          local icount = files:getcount()
          for i = 1, icount do
            local file = files:getPathIndex(i - 1)
            local filedir = dir .. "/" .. file .. ".json"
            local ret, content = ModMgr:readModJsonFileByPath(filedir, false)
            if ret then
              local tab = json2table(content)
              if next(tab) ~= nil and tab.property then
                if v == "plot" then
                  GetTxtDescOfPlotMod(tab, file)
                end
                if v == "task" then
                  GetTxtDescOfTaskMod(tab, file)
                end
                if v == "block" then
                  GetTxtDescOfBlockMod(tab, file)
                end
                if v == "actor" then
                  GetTxtDescOfMonsterMod(tab, file)
                end
                if v == "item" then
                  GetTxtDescOfItemMod(tab, file)
                end
                if v == "shop" then
                  GetTxtDescOfNPCShopMod(tab, file)
                end
                if v == "status" then
                  GetTxtDescOfStatusMod(tab, file)
                end
              end
            end
          end
        end
      end
      break
    end
  end
end

function ModManager:SetBiomeChunkArrayValByIndex(blockid, nval, biomedef, strtype)
  if biomedef then
    local cls = ClassList.biomesdef.new(biomedef)
    if cls then
      cls:SetBiomeChunkArrayValByIndex(blockid, nval, strtype)
    end
  end
end

function ModManager:SetBiomeMonsterValByID(monsterid, nval, biomedef)
  if biomedef then
    local cls = ClassList.biomesdef.new(biomedef)
    if cls then
      cls:SetBiomeMonsterValByID(monsterid, nval)
    end
  end
end
