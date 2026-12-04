local MapFileParseInterface = Class("MapFileParseInterface")
local instance

function MapFileParseInterface:GetInst()
  if instance == nil then
    instance = ClassList.MapFileParseInterface.instance()
  end
  return instance
end

function MapFileParseInterface:GetMapDir(owid)
  if not owid then
    return nil
  end
  if AccountManager and AccountManager.getSpecialType and 1 == AccountManager:getSpecialType() then
    return "data/homegarden/homegarden_map/w" .. tostring(owid) .. "/"
  end
  return "data/w" .. tostring(owid) .. "/"
end

function MapFileParseInterface:IsConverIco(owid)
  local filepath = self:GetMapDir(owid)
  local config_path = filepath .. "cover.data"
  if gFunc_isFileExist(config_path) then
    local length = 0
    local cfgstr = gFunc_readBinaryFile(config_path, length)
    if cfgstr then
      cfgstr = JSON:decode(cfgstr)
      if cfgstr.b_cover then
        return cfgstr.b_cover
      end
    end
  end
  return false
end

function MapFileParseInterface:IsUpload(owid)
  local worldDesc = AccountManager:findWorldDesc(mapid)
  if worldDesc then
    local worldopen = worldDesc.open
    if worldopen ~= 0 then
      return true
    elseif worldDesc.realowneruin and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  end
  return false
end

function MapFileParseInterface:IsDeveloperStoreCommodity(owid)
  if self:IsUpload(owid) then
    local worldDesc = AccountManager:findWorldDesc(owid)
    local lowid = 0
    if worldDesc.realowneruin == worldDesc.owneruin then
      lowid = worldDesc.worldid
    else
      lowid = worldDesc.fromowid
    end
    local authorUin = getFromOwid(lowid)
    local code, list = AccountManager:dev_mapstore_get_itemlist(authorUin, lowid, false)
    if code and list then
      for k, v in pairs(list) do
        return self:SkuType(v)
      end
    end
  else
    local filepath = self:GetMapDir(owid)
    local config_path = filepath .. "storeInfo"
    if gFunc_isFileExist(config_path) then
      local b64string = gFunc_readTxtFile(config_path)
      if xxtea and b64string ~= "" then
        local Str = xxtea.decrypt(b64string, string.len(b64string), "b64")
        local jsonStr = Str
        local mp = gPackages.MessagePack
        if mp then
          mp.set_number("float")
          mp.set_array("without_hole")
          if mp.setPackerDecimal then
            mp.setPackerDecimal(mp)
          end
          jsonStr = mp.unpack(Str)
        end
        local ret, data = pcall(JSON.decode, JSON, jsonStr)
        if ret then
          local Skulist = data.Sku
          if Skulist then
            for k, v in pairs(Skulist) do
              return self:SkuType(v)
            end
          end
        end
      end
    end
  end
  return false
end

function MapFileParseInterface:SkuType(sku)
  if sku.CostType == g_DeveloperConfig.Developer.CurrencyType.Money then
    return true
  elseif sku.CostType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    return true
  elseif sku.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    return true
  elseif sku.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    return true
  end
  return false
end

function MapFileParseInterface:IsTrigger(owid)
  self.scriptcount = 0
  self.triggercount = 0
  self:parseFileHaveTrigger(owid, "ss/trigger")
  self:parseFileHaveTrigger(owid, "customui")
  self:parseFileHaveTrigger(owid, "modpkg")
  return 0 < self.triggercount
end

function MapFileParseInterface:IsCustomui(owid)
  return self:parseFileHaveCustomui(owid)
end

function MapFileParseInterface:IsNpcShop(owid)
  if ModMgr.isExistNPCShop then
    return ModMgr:isExistNPCShop(owid)
  end
  return false
end

function MapFileParseInterface:IsCustommodel(owid)
  local filepath = self:GetMapDir(owid)
  local config_path = filepath .. "custommodel/customitems.mf"
  if gFunc_isFileExist(config_path) and CustommodelParse then
    return CustommodelParse:HaveCustommodel(config_path)
  end
  return false
end

function MapFileParseInterface:IsMods(owid)
  return ModMgr:isExistMod(owid, true)
end

function MapFileParseInterface:IsTemp(owid)
  local worldDesc = AccountManager:findWorldDesc(owid)
  if worldDesc and worldDesc.pwid and worldDesc.pwid > 0 then
    return true
  end
  return false
end

function MapFileParseInterface:parseFileHaveTrigger(owid, dir)
  if FileAndDirInfo then
    local filerw = FileAndDirInfo
    local currootPath = self:GetMapDir(owid)
    filerw:clearPath()
    dir = currootPath .. "/" .. dir
    filerw:listFiles(dir)
    local icount = filerw:getfilecount()
    if 0 < icount then
      for i = 1, icount do
        local info = filerw:getFileIndex(i - 1)
        if not info or string.sub(info.filename, -4) ~= ".lua" or string.find(info.filename, "config", 1, true) then
        elseif string.find(info.path, "_type_1", 1, true) then
          self.scriptcount = self.scriptcount + 1
        else
          self.triggercount = self.triggercount + 1
        end
      end
    end
  end
end

function MapFileParseInterface:parseFileHaveCustomui(owid)
  if not FileAndDirInfo then
    return false
  end
  local filerw = FileAndDirInfo
  local dir = "customui/userdefault"
  local currootPath = self:GetMapDir(owid)
  filerw:clearPath()
  dir = currootPath .. "/" .. dir
  filerw:listDirs(dir)
  local icount = filerw:getDircount()
  if 0 < icount then
    for i = 1, icount do
      local info = filerw:getDirIndex(i - 1)
      local project = "customui/userdefault"
      project = project .. "/" .. info.dirname .. "/project.proj"
      project = currootPath .. project
      if gFunc_isFileExist(project) then
        return true
      end
    end
  end
  return false
end

function MapFileParseInterface:parseFileHaveMods(owid, file)
  if not FileAndDirInfo then
    return false
  end
  local filerw = FileAndDirInfo
  local currootPath = self:GetMapDir(owid)
  local fullPath = currootPath .. file
  local defaultModPkg = {}
  defaultModPkg["679f77c8-f422-11e6-bc64-92361f002671"] = "bigbigworld_0.6_679f77c8-f422-11e6-bc64-92361f002671"
  defaultModPkg["83d894b6-f354-11e6-bc64-92361f002671"] = "dangerousworld_0.8_83d894b6-f354-11e6-bc64-92361f002671"
  defaultModPkg["2b96d66d-509b-475b-96fe-7fc131bc2b90"] = "mapdefault_0.1_2b96d66d-509b-475b-96fe-7fc131bc2b90"
  defaultModPkg["3a3fefca-3b02-11e7-a919-92ebcb67fe33"] = "Material_1.6_3a3fefca-3b02-11e7-a919-92ebcb67fe33"
  defaultModPkg["aef3f5e6-48be-4631-b20f-d386bc333f99"] = "Realistic_1.8_aef3f5e6-48be-4631-b20f-d386bc333f99"
  defaultModPkg["07dc3e88-f351-11e6-bc64-92361f002671"] = "ridableanimals_0.7_07dc3e88-f351-11e6-bc64-92361f002671"
  defaultModPkg["bb898837-5079-4f3f-9823-4a37059612f9"] = "survivaldefault_0.2_bb898837-5079-4f3f-9823-4a37059612f9"
  defaultModPkg["6f028e22-f8b1-11e6-bc64-92361f002671"] = "upsidedown_0.8_6f028e22-f8b1-11e6-bc64-92361f002671"
  defaultModPkg["11cef4c3-5465-479b-b43f-9d38c3a5762b"] = "WildManComing_0.9_11cef4c3-5465-479b-b43f-9d38c3a5762b"
  if gFunc_isFileExist(fullPath) then
    local b64string = gFunc_readTxtFile(fullPath)
    if xxtea and b64string ~= "" then
      local Str = xxtea.decrypt(b64string, string.len(b64string), "b64")
      local ret, data = pcall(JSON.decode, JSON, Str)
      if ret then
        local old_owid = 0
        if data.md5hash and "number" == type(data.md5hash) then
          old_owid = data.md5hash
        end
        local isModes = false
        if string.find(file, "/mods") then
          isModes = true
        end
        if (old_owid == owid or isModes) and data.data then
          for k, v in pairs(data.data) do
            if v.uuidStr then
              local paths
              local havemodpkg = false
              local haveDecode = false
              if defaultModPkg[v.uuidStr] then
                paths = currootPath .. "mods/" .. defaultModPkg[v.uuidStr]
              else
                paths = currootPath .. "modpkg/user_1_" .. v.uuidStr
                haveDecode = true
              end
              if self:parsePkg(paths, haveDecode) then
                return true
              end
            end
          end
        end
      end
    end
  end
  return false
end

function MapFileParseInterface:parsePkg(path, decody)
  if path then
    local jsonpath = path .. "/pack_manifest.json"
    if gFunc_isFileExist(jsonpath) then
      local jsonStr = gFunc_readTxtFile(jsonpath)
      if decody then
        jsonStr = xxtea.decrypt(jsonStr, string.len(jsonStr), "b64")
      end
      local ret, jsondata = pcall(JSON.decode, JSON, jsonStr)
      if ret and jsondata and jsondata.uuid then
        return true
      end
    end
  end
  return false
end

function MapFileParseInterface:GetUpatePara(owid)
  local worldDesc = AccountManager:findWorldDesc(owid)
  local updateParam = {}
  if worldDesc then
    updateParam.istemplate = false
    if worldDesc.pwid and worldDesc.pwid > 0 then
      updateParam.istemplate = true
    end
    updateParam.terrain = worldDesc.createdata.terrtype
    local filepath = self:GetMapDir(owid)
    filepath = filepath .. "wglobal.fb"
    if GlobalSetParse and GlobalSetParse.Parse and GlobalSetParse:Parse(filepath) then
      updateParam.gamestart = GlobalSetParse:getRuleOptionVal(GMRULE_STARTMODE)
      updateParam.startplayercount = GlobalSetParse:getRuleOptionVal(GMRULE_STARTPLAYERS)
      updateParam.mapsave = GlobalSetParse:getRuleOptionVal(GMRULE_SAVEMODE)
      updateParam.saveuserdata = GlobalSetParse:getRuleOptionVal(GMRULE_PLAYERATTR_SAVE)
      updateParam.blockplace = GlobalSetParse:getRuleOptionVal(GMRULE_BLOCKPLACE)
      updateParam.blockuse = GlobalSetParse:getRuleOptionVal(GMRULE_BLOCKUSE)
      updateParam.blockdestroy = GlobalSetParse:getRuleOptionVal(GMRULE_BLOCKDESTROY)
      updateParam.makelong = GlobalSetParse:getMakeLong()
    end
    self:IsTrigger(owid)
    updateParam.triggercount = self.triggercount
    updateParam.scriptcount = self.scriptcount
    updateParam.Ismodel = self:IsCustommodel(owid) and 1 or 0
    updateParam.isrent = worldDesc.iCloudArchive == 1 and 1 or 0
    if worldDesc.iCloudArchive == 1 then
      self:addNewCloudArchiveParam(updateParam, owid)
      http_getS1Map()
    end
  end
  print("---MapFileParseInterface-GetUpatePara---", updateParam)
  return updateParam
end

function MapFileParseInterface:addNewCloudArchiveParam(updateParam, owid)
  DebugCloudArchiveLog("MapFileParseInterface:addNewCloudArchiveParam start")
  local CloudArchiveService = GetInst("CloudArchiveService")
  if CloudArchiveService:CheckIsUploadingArchive(owid) then
    local reqStr = CloudArchiveService:GetAddCloudRoomReqStr()
    local httpParamStr = http_getS1Map()
    local addParamStr, addParamsList = url_addParams("?")
    addParamStr = string.gsub(addParamStr, "?", "")
    local finalStr = reqStr .. "&" .. httpParamStr .. addParamStr
    DebugCloudArchiveLog("MapFileParseInterface:addNewCloudArchiveParam finalStr", finalStr)
    updateParam.rent_reqdata = urlEncode(finalStr)
    DebugCloudArchiveLog("MapFileParseInterface:addNewCloudArchiveParam urlEncode", updateParam.rent_reqdata)
    DebugCloudArchiveLog("MapFileParseInterface:addNewCloudArchiveParam finish")
    updateParam.rent_ver = 2
    updateParam.rent_country = gFunc_getCountry()
  end
end
