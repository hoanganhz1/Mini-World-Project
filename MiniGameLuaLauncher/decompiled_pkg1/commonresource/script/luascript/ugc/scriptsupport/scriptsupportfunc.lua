local CJson = require("cjson")

local function GetRealOwnerUin()
  if not CurWorld or not AccountManager then
    return nil
  end
  local realowneruin
  if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
    local owid = CurWorld:getOWID()
    local desc = AccountManager:findWorldDesc(owid)
    if desc then
      realowneruin = desc.realowneruin
    end
  else
  end
  return realowneruin
end

_G.ScriptSupportFunc = {
  CSVLIMIT = {
    [1] = "checkIsDeveloper",
    [2] = "checkIsChannel999",
    [3] = "checkIsUin4",
    [4] = "checkIsDomestic",
    [5] = "checkIsAbroad",
    [6] = "checkIsDomesticDeveloper",
    [7] = "checkIsAbroadDeveloper"
  },
  CSVCONFIG = {
    TriggerItem = function(id)
      return ScriptSupportFunc:getTriggerItemDef(id)
    end,
    TriggerParam = function(id)
      return DefMgr:getTriggerParamDef(id)
    end,
    TriggerFunction = function(id)
      return ScriptSupportFunc:getTriggerFunctionDef(id)
    end,
    TriggerEnum = function(id)
      return ScriptSupportFunc:getTriggerEnumDef(id)
    end,
    itemdef = function(id, param)
      local def
      if ModEditorMgr and param and param.IsGetModDef then
        def = ModEditorMgr:getItemDefById(id)
      end
      if def == nil then
        def = DefMgr:getItemDef(id)
      end
      if id == 0 and not def then
        def = DefMgr:getBlockDef(id)
      end
      return def
    end,
    monster = function(id, param)
      local def
      if ModEditorMgr and param and param.IsGetModDef then
        def = ModEditorMgr:getMonsterDefById(id)
      end
      if def == nil then
        def = DefMgr:getMonsterDef(id)
      end
      return def
    end,
    buffdef = function(id, param)
      local def
      if ModEditorMgr and param and param.IsGetModDef then
        def = ModEditorMgr:getStatusDefById(id)
      end
      if ModMgr and param and param.findinall then
        def = ModMgr:tryGetStatusDefEx(id)
      end
      if def == nil then
        def = DefMgr:getStatusDef(id)
      end
      return def
    end,
    triggeract = function(id)
      local def = DefMgr:getTriggerActDef(id)
      def.Name = def and GetS(def.stringID)
      return def
    end,
    particledef = function(id)
      return DefMgr:getParticleDef(id)
    end,
    sounddef = function(id)
      return DefMgr:getSoundDef(id)
    end,
    coustomUI = function(id)
      if UIProjectLibMgr and UIProjectLibMgr.GetProjcet then
        local project = UIProjectLibMgr:GetProjcet(1, id)
        if project then
          local config = {}
          config.Name = project:GetName()
          if config.Name == "" then
            config.Name = "\230\156\170\229\145\189\229\144\141\231\149\140\233\157\162"
          end
          return config
        end
      end
      return nil
    end,
    elementID = function(elemetid)
      local obj = UIProjectLibMgr:FindNodeById(elemetid)
      if obj then
        local config = {}
        config.Name = obj:GetName()
        if config.Name == "" then
          config.Name = "\230\156\170\229\145\189\229\144\141\229\133\131\228\187\182"
        end
        return config
      end
    end,
    textureID = function(picid)
      if type(picid) == "string" then
        local name = GetInst("UIEditorPicSelectorMgr"):getNameByInternalId(picid)
        local config = {}
        config.Name = name
        if config.Name == "" then
          config.Name = "\230\156\170\229\145\189\229\144\141\231\186\185\231\144\134"
        end
        return config
      end
    end,
    pageIndex = function(pageid)
      if UIProjectLibMgr and UIProjectLibMgr.GetProjcet and pageid then
        local ret = {}
        local ix = string.find(pageid, "-")
        if ix then
          ret[1] = string.sub(pageid, 1, ix - 1)
          ret[2] = string.sub(pageid, ix + 1)
          if ret and ret[1] and ret[2] then
            local obj = UIProjectLibMgr:FindNodeById(ret[1])
            if obj and obj:HasControllerPage(ret[2]) then
              local config = {}
              config.Name = ret[2]
              return config
            end
          end
        end
      end
    end,
    qqMusicId = function(idStr)
      if idStr then
        local ret = StringSplit(idStr, "|")
        if ret and ret[1] and ret[2] and ret[3] then
          local config = {}
          config.Name = ret[2] .. "-" .. ret[3]
          return config
        end
      end
    end,
    shoppage = function(value)
      local config = {Name = ""}
      if not value or value == "" then
        return config
      end
      local str = ""
      local m = string.split(value, "#")
      local max = m[1]
      if m[2] then
        local l = string.split(m[2], ",")
        str = GetS(300396, #l)
      end
      config.Name = str
      return config
    end
  },
  checkCsvLimit = function(self, limitVal)
    if not limitVal or limitVal == 0 then
      return true
    end
    local funcname = self.CSVLIMIT[limitVal]
    if funcname and self[funcname] then
      local func = self[funcname]
      if func then
        return func(self)
      end
    end
    if LuaInterface and LuaInterface:isdebug() then
      return false
    else
      return false
    end
  end,
  checkIsDeveloper = function(self)
    if loadDeveloperInfo then
      return g_DeveloperInfo and true or false
    end
    local isDeveloper = AccountManager and AccountManager:dev_developer_info(AccountManager:getUin()) or ErrorCode.FAILED
    return isDeveloper == ErrorCode.OK
  end,
  checkIsChannel999 = function(self)
    local apiid = LuaInterface and LuaInterface.getApiId and LuaInterface:getApiId() or 0
    return apiid == 999
  end,
  checkIsUin4 = function(self)
    return AccountManager:getUin() < 10000
  end,
  checkIsDomestic = function(self)
    return not isAbroadEvn()
  end,
  checkIsAbroad = function(self)
    return isAbroadEvn()
  end,
  checkIsDomesticDeveloper = function(self)
    return not isAbroadEvn() and self:checkIsDeveloper()
  end,
  checkIsAbroadDeveloper = function(self)
    return isAbroadEvn() and self:checkIsDeveloper()
  end,
  getTriggerItemDef = function(self, factor, limit)
    local config = factor and DefMgr and DefMgr:getTriggerItemDef(factor)
    if not limit or config and self:checkCsvLimit(config.Display) then
      return config
    end
  end,
  getTriggerFunctionDef = function(self, factor, limit)
    local config = factor and DefMgr and DefMgr:getTriggerFunctionDef(factor)
    if not limit or config and self:checkCsvLimit(config.Display) then
      return config
    end
  end,
  getTriggerEnumDef = function(self, factor, limit)
    local config = factor and DefMgr and DefMgr:getTriggerEnumDef(factor)
    if not limit or config and self:checkCsvLimit(config.Display) then
      return config
    end
  end,
  GetCsvConfig = function(self, id, configName, param)
    if configName == "buffdef" then
      id = self:Buff2Csvid(id)
    end
    if "shoppage" ~= configName and "coustomUI" ~= configName and "elementID" ~= configName and "pageIndex" ~= configName and "qqMusicId" ~= configName and "textureID" ~= configName then
      id = tonumber(id) or 0
    end
    local func = self.CSVCONFIG[configName]
    if func then
      return func(id, param)
    end
  end,
  Buff2Csvid = function(self, buff)
    local typebuff = type(buff)
    if typebuff == "table" then
      if DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(buff.id) then
        return buff.id
      else
        return buff.id * 1000 + buff.lvl
      end
    elseif typebuff == "number" then
      local buffid = math.floor(buff / 1000)
      if DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(buffid) then
        return buffid
      else
        return buff
      end
    end
  end,
  playAdvertisingForSelf = function(self, adname, callbackevent)
    local eventname = callbackevent and callbackevent.name
    local eventparams = callbackevent and callbackevent.params
    
    local function make_callback(eventname, eventparams, ret)
      if type(eventname) ~= "string" then
        return
      end
      local newparams = eventparams and copy_table(eventparams) or {}
      newparams.EventADName = adname
      newparams.EventExeResult = ret
      local tdata = {name = eventname, params = newparams}
      local callbackdata = {result = ret}
      return function()
        local str = CJson.encode(callbackdata)
        AdvertisementService:ExcuteCallback(str)
        ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_TRIGGEREVENT, tdata)
      end
    end
    
    local funcsuccess = make_callback(eventname, eventparams, true)
    local funcfailed = make_callback(eventname, eventparams, false)
    if TriggerToPlayADPush then
      local msg = ""
      if eventparams and eventparams.def and eventparams.def.msgStr and TriggerEventToFactor then
        msg = TriggerEventToFactor(eventparams.def.msgStr)
      end
      local triggerID = 0
      if eventparams and eventparams.def and eventparams.def.triggerID then
        triggerID = eventparams.def.triggerID
      end
      if TriggerToPlayADPush(adname, funcsuccess, funcfailed, msg, triggerID) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  playAdvertisingTaskForSelf = function(self, adname, taskname, eventname)
    local function make_callback(taskname, ret)
      local tdata = {taskname, ret}
      
      return function()
        ScriptSupportTask:reportTaskToHost(SSTASKID.HOST_RECEIVETASK, tdata)
      end
    end
    
    local funcsuccess = make_callback(taskname, true)
    local funcfailed = make_callback(taskname, false)
    if TriggerToPlayADPush then
      if eventname and TriggerEventToFactor then
        eventname = TriggerEventToFactor(eventname)
      end
      if TriggerToPlayADPush(adname, funcsuccess, funcfailed, eventname) then
        return ErrorCode.OK
      end
    end
    return ErrorCode.FAILED
  end,
  checkRealOwnerIsDeveloper = function(self)
    local realowneruin = GetRealOwnerUin()
    if not realowneruin then
      return false
    end
    local isDeveloper = AccountManager and AccountManager.dev_developer_info and AccountManager:dev_developer_info(realowneruin) or ErrorCode.FAILED
    return isDeveloper == ErrorCode.OK
  end,
  checkRealOwnerIsDeveloperCallback = function(self, funcCallback, ...)
    if not funcCallback then
      return
    end
    threadpool:work(function(...)
      local realowneruin = GetRealOwnerUin()
      if not realowneruin then
        return
      end
      local isDeveloper = AccountManager and AccountManager.dev_developer_info and AccountManager:dev_developer_info(realowneruin) or ErrorCode.FAILED
      if isDeveloper == ErrorCode.OK or GetClientInfo():isPureServer() == true then
        funcCallback(...)
      else
      end
    end, ...)
  end,
  DataCompare = function(self, val1, val2)
    local typeval = type(val1)
    if typeval ~= type(val2) then
      return false
    end
    if typeval ~= "table" then
      return val1 == val2
    end
    local keycount = 0
    for k, v in pairs(val1) do
      if not self:DataCompare(v, val2[k]) then
        return false
      end
      keycount = keycount + 1
    end
    for k, v in pairs(val2) do
      keycount = keycount - 1
    end
    return keycount == 0
  end,
  DataCompareExclude = function(self, val1, val2, excludeLocal, ecludeGlobal)
    local typeval = type(val1)
    if typeval ~= type(val2) then
      return false
    end
    if typeval ~= "table" then
      return val1 == val2
    end
    excludeLocal = excludeLocal or {}
    ecludeGlobal = ecludeGlobal or {}
    local keycount = 0
    for k, v in pairs(val1) do
      if not excludeLocal[k] and not ecludeGlobal[k] then
        if not self:DataCompareExclude(v, val2[k], {}, ecludeGlobal) then
          return false
        end
        keycount = keycount + 1
      end
    end
    for k, v in pairs(val2) do
      if not excludeLocal[k] and not ecludeGlobal[k] then
        keycount = keycount - 1
      end
    end
    return keycount == 0
  end,
  GetModelName = function(self, modStr)
    local tab = utils.split(modStr, "_")
    if tab and next(tab) then
      local pre = tab[1]
      local id = tab[2]
      if pre == "mob" then
        id = tonumber(id)
        local def = DefMgr:getMonsterDef(id)
        return def and def.Name or ""
      elseif pre == "role" then
        id = tonumber(id)
        local def = DefMgr:getRoleDef(id, 0)
        return def and def.Name or ""
      elseif pre == "skin" then
        id = tonumber(id)
        local def = DefMgr:getRoleSkinDef(id)
        return def and def.Name or ""
      elseif pre == "avator" then
        local avatorPlugins = {}
        local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
        for i = 1, icount do
          local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
          if json ~= "" then
            local data = json2table(json)
            if data then
              table.insert(avatorPlugins, data)
            end
          end
        end
        if avatorPlugins then
          for i = 1, #avatorPlugins do
            local def = avatorPlugins[i]
            if def and def.id == id then
              return def.name
            end
          end
        end
      elseif pre == "item" then
        id = tonumber(id)
        local def = DefMgr:getItemDef(id)
        return def and def.Name or ""
      elseif pre == "block" then
        id = tonumber(id)
        local def = DefMgr:getBlockDef(id)
        return def and def.Name or ""
      elseif pre == "importmodel" then
        if #tab == 4 and tab[2] == "s" then
          local info = UGCGetInst("UGCMapResourceMgr"):GetResourceInfo(tab[2] .. "_" .. tab[3] .. "_" .. tab[4])
          if info then
            return info:GetName()
          end
          return ""
        end
        local model = ImportCustomModelMgr:findImportCustomModel(MAP_MODEL_CLASS, id)
        model = model or ImportCustomModelMgr:findImportCustomModel(RES_MODEL_CLASS, id)
        local str = ""
        if model then
          str = model:getName()
          str = str == "" and "1" or str
        end
        return str
      elseif pre == "fullycustom" then
        local model = FullyCustomModelMgr:findFullyCustomModel(MAP_MODEL_CLASS, id, true)
        model = model or FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, id, true)
        local str = ""
        if model then
          str = model:getName()
          str = str == "" and "1" or str
        end
        return str
      elseif pre == "custom" then
        local str = ""
        local modelData = CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, id)
        if modelData then
          return modelData.modelname
        else
          modelData = CustomModelMgr:findCustomActorModelData(RES_MODEL_CLASS, id)
          if modelData then
            str = modelData.modelname
          end
        end
        local csmodel = CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, id)
        csmodel = csmodel or CustomModelMgr:getCustomModel(RES_MODEL_CLASS, id)
        if csmodel then
          str = csmodel:getModelName()
        end
        str = str == "" and "1" or str
        return str
      elseif pre == "newModel" then
        local def = GetInst("CsvConfig"):GetOneLineById("ResModel", tonumber(id))
        local str = def.Name
        return str
      end
    end
    return ""
  end,
  IsModelDataComplete = function(self, modStr)
    local tab = utils.split(modStr, "_")
    if tab and next(tab) then
      local pre = tab[1]
      local id = tab[2]
      if pre == "mob" then
        id = tonumber(id)
        local def = DefMgr:getMonsterDef(id)
        return def ~= nil
      elseif pre == "role" then
        id = tonumber(id)
        local def = DefMgr:getRoleDef(id, 0)
        return def ~= nil
      elseif pre == "skin" then
        id = tonumber(id)
        local def = DefMgr:getRoleSkinDef(id)
        return def ~= nil
      elseif pre == "avator" then
        local avatorPlugins = {}
        local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
        for i = 1, icount do
          local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
          if json ~= "" then
            local data = json2table(json)
            if data then
              table.insert(avatorPlugins, data)
            end
          end
        end
        if avatorPlugins then
          for i = 1, #avatorPlugins do
            local def = avatorPlugins[i]
            if def and def.id == id then
              return true
            end
          end
        end
        return false
      elseif pre == "item" then
        id = tonumber(id)
        local def = DefMgr:getItemDef(id)
        return def ~= nil
      elseif pre == "block" then
        id = tonumber(id)
        local def = DefMgr:getBlockDef(id)
        return def ~= nil
      elseif pre == "importmodel" then
        local model = ImportCustomModelMgr:findImportCustomModel(MAP_MODEL_CLASS, id)
        if model then
          return true
        else
          model = ImportCustomModelMgr:findImportCustomModel(RES_MODEL_CLASS, id)
          if model then
            return true
          end
        end
      elseif pre == "fullycustom" then
        local model = FullyCustomModelMgr:findFullyCustomModel(MAP_MODEL_CLASS, id, true)
        if model then
          return true
        else
          model = FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, id, true)
          if model then
            return true
          end
        end
      elseif pre == "custom" then
        local modelData = CustomModelMgr:findCustomActorModelData(MAP_MODEL_CLASS, id)
        if modelData then
          return true
        else
          modelData = CustomModelMgr:findCustomActorModelData(RES_MODEL_CLASS, id)
          if modelData then
            return true
          end
        end
        local csmodel = CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, id)
        csmodel = csmodel or CustomModelMgr:getCustomModel(RES_MODEL_CLASS, id)
        if csmodel then
          return true
        end
      end
    end
    return false
  end
}
