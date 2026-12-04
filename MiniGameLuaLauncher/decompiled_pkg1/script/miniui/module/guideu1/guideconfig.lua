local GuideConfig = Class("GuideConfig")
local instance

local function _DebugGuideLog(...)
  DebugGuideLog("GuideConfig", ...)
end

local DEEPLINK_KEY = "work_guide_novice_ua"
local LANG_KEYS = {
  [1] = "work_guide_novice_organic_en",
  [2] = "work_guide_novice_organic_cn",
  [3] = "work_guide_novice_organic_th",
  [4] = "work_guide_novice_organic_es",
  [5] = "work_guide_novice_organic_pt",
  [7] = "work_guide_novice_organic_jp",
  [8] = "work_guide_novice_organic_ara",
  [10] = "work_guide_novice_organic_vn",
  [15] = "work_guide_novice_organic_idn",
  [16] = "work_guide_novice_organic_my"
}

local function getABTestKey(bGetDeepLinkKey)
  if bGetDeepLinkKey then
    return DEEPLINK_KEY
  else
    local langKey = LANG_KEYS[get_game_lang()]
    if langKey then
      return langKey
    else
      return "work_guide_novice_organic_all"
    end
  end
  return bGetDeepLinkKey and DEEPLINK_KEY or LANG_KEYS[get_game_lang()]
end

local DEFAULT_CONFIG_KEY = -1
local CONFIG_LOAD_STATUS = {
  UNLOAD = 0,
  LOADING = 1,
  LOADED = 2
}
EGuideLoadFlag = {
  Init = -1,
  LoadNewGuideConfigFinish = 0,
  LoadNewGuideConfigFailed = 1,
  CheckNewGuideConfigFailed = 2,
  LoadOldGuideConfigFinish = 100,
  LoadOldGuideConfigFailed = 101
}
local LANGUAGE_CONFIG = {
  [gb_enumLang.LANGUAGE_EN] = 1,
  [gb_enumLang.LANGUAGE_ZHTW] = 2,
  [gb_enumLang.LANGUAGE_THA] = 3,
  [gb_enumLang.LANGUAGE_ESN] = 4,
  [gb_enumLang.LANGUAGE_PTB] = 5,
  [gb_enumLang.LANGUAGE_JPN] = 7,
  [gb_enumLang.LANGUAGE_ARA] = 8,
  [gb_enumLang.LANGUAGE_VIE] = 10,
  [gb_enumLang.LANGUAGE_IND] = 15,
  [gb_enumLang.LANGUAGE_MSA] = 16
}

local function _guideConfigFileName(bDistinctLang)
  return "hw_guidance_config" .. (bDistinctLang and "_" .. get_game_lang() or "")
end

local function _isLangGuideConfigExists()
  local language = get_game_lang()
  if LANGUAGE_CONFIG[language] then
    return true
  end
  return false
end

local function _loadGuideConfigFileWithCallBack(bDistinctLang, callBack)
  local fileName, filePath, fileUrl
  xpcall(function()
    fileName = _guideConfigFileName(bDistinctLang)
    fileUrl, filePath = getLuaConfigFileInfo(fileName)
    ns_http.func.downloadLuaConfig(fileUrl, filePath, ns_data.cf_md5s[fileName], function(ret)
      callBack(ret, fileName, filePath, fileUrl)
    end, "cdn")
  end, function(msg)
    callBack(nil, fileName, filePath, fileUrl)
    _DebugGuideLog(gDebugTraceback(msg, 3))
    SandboxLua.eventDispatcher:Emit(nil, "NetAnalyzeGuidance", MNSandbox.SandboxContext())
  end)
end

local function _onRespGuideConfig(self, ret)
  self._maxVersion = 0
  self._minVersion = 0
  local curVersion = LuaInterface:getCltVersion()
  local versionIdx = ""
  for k, v in pairs(ret) do
    local ret = string.find(k, "version_max_")
    if ret then
      local version = GetClientInfo():clientVersionFromStr(v)
      if version > self._maxVersion and curVersion < version then
        self._maxVersion = version
        versionIdx = string.sub(k, ret + string.len("version_max"), string.len(k))
      end
    end
    ret = string.find(k, "version_min")
    if ret then
      local version = GetClientInfo():clientVersionFromStr(v)
      if version > self._minVersion and curVersion >= version then
        self._minVersion = version
      end
    end
  end
  if ret["noviceguide_exp_new" .. versionIdx] then
    self._exp_new = tonumber(ret["noviceguide_exp_new" .. versionIdx]) or 0
    self._process_exp_new = tonumber(ret["noviceguide_exp_new_process" .. versionIdx]) or self._exp_new
  else
    self._exp_new = tonumber(ret.noviceguide_exp_new) or 0
  end
  if tonumber(ret["noviceguide_exp_old" .. versionIdx]) then
    self._exp_old = tonumber(ret["noviceguide_exp_old" .. versionIdx]) or 0
    self._process_exp_old = tonumber(ret["noviceguide_exp_old_process" .. versionIdx]) or self._exp_old
  else
    self._exp_old = tonumber(ret.noviceguide_exp_old) or 0
  end
  if ret["noviceguide_compare_new" .. versionIdx] then
    self._comp_new = tonumber(ret["noviceguide_compare_new" .. versionIdx]) or 0
    self._process_comp_new = tonumber(ret["noviceguide_compare_new_process" .. versionIdx]) or self._comp_new
  else
    self._comp_new = tonumber(ret.noviceguide_compare_new) or 0
  end
  if ret["noviceguide_compare_old" .. versionIdx] then
    self._comp_old = tonumber(ret["noviceguide_compare_old" .. versionIdx]) or 0
    self._process_comp_old = tonumber(ret["noviceguide_compare_old_process" .. versionIdx]) or self._comp_old
  else
    self._comp_old = tonumber(ret.noviceguide_compare_old) or 0
  end
  if ret["noviceguides" .. versionIdx] then
    _DebugGuideLog("[_onRespGuideConfig]versionIdx=", versionIdx)
    self._originGuideConfig = deep_copy_table(ret["noviceguides" .. versionIdx]) or {}
  else
    _DebugGuideLog("[_onRespGuideConfig]use default")
    self._originGuideConfig = deep_copy_table(ret.noviceguides) or {}
  end
  if not self._originGuideConfig then
    _DebugGuideLog("[_onRespGuideConfig]_originGuideConfig is nil versionIdx=", versionIdx, ",ret=", ret)
  else
    self._originGuideConfig[DEFAULT_CONFIG_KEY] = nil
  end
  _DebugGuideLog("\229\183\178\229\138\160\232\189\189\230\150\176\230\137\139\229\188\149\229\175\188\229\144\142\229\143\176\233\133\141\231\189\174 versionIdx=", versionIdx)
end

local function _initGuideConfig(self)
  self._loadStatus_new = CONFIG_LOAD_STATUS.UNLOAD
  self._loadStatus_old = CONFIG_LOAD_STATUS.UNLOAD
  self._maxVersion = nil
  self._minVersion = nil
  self._exp_new = nil
  self._exp_old = nil
  self._comp_new = nil
  self._comp_old = nil
  self._process_exp_new = nil
  self._process_exp_old = nil
  self._process_comp_new = nil
  self._process_comp_old = nil
  self._originGuideConfig = nil
  self._processGuideConfig = nil
  self._processGuideKey = nil
  self._config_data = nil
  self._new_guide_config = nil
  self._guide_group_index = nil
  self._guide_group = nil
  self._guide_step = nil
  self._guide_event = nil
  self._guide_type = nil
  self._configOpen = false
  self._config_old = nil
  self._config_new = nil
  self.config_callback = nil
  self._use_old_config = true
  self:SetLoadGuideFlag(EGuideLoadFlag.Init)
end

local function _getOldGuideCfg(self)
  return self._originGuideConfig
end

local function _setProcessGuideConfig(self, groupId, isCreateRole)
  local isProcess = true
  if isCreateRole then
    isProcess = false
  end
  self._processGuideKey = groupId
  local configList, newGuideKey = self:GetGuideConfigListByKey(groupId, isProcess)
  if newGuideKey then
    self._processGuideKey = newGuideKey
  end
  self._processGuideConfig = configList
  return self._processGuideConfig
end

function GuideConfig:GetInst()
  if instance == nil then
    instance = ClassList.GuideConfig.instance()
    _initGuideConfig(instance)
  end
  return instance
end

function GuideConfig:GetGuideConfigIndex()
  local guideKey
  if not self:IsUseOldConfig() then
    guideKey = self:GetGuideGroupIndex()
  else
    guideKey = self._processGuideKey
  end
  return guideKey
end

function GuideConfig:GetConfigIsOpen()
  return not self:IsUseOldConfig()
end

function GuideConfig:IsUseOldConfig()
  return self._use_old_config
end

function GuideConfig:SetUseOldConfig(value)
  self._use_old_config = value
end

function GuideConfig:_OnDeeplinkABResult(isExp, groupId, param)
  local isDoLangAB = true
  if isExp and groupId then
    _DebugGuideLog("[_OnDeeplinkABResult]\229\145\189\228\184\173\229\174\158\233\170\140\231\187\132groupId=", groupId)
    if not self:IsUseOldConfig() then
      local data = self:GetGuideGroupByIndex(tonumber(groupId))
      if data and self:CheckGroupCondition(data.condition) then
        self:SetGuideGroupIndex(groupId)
        local configList = self:GetGuideGroupByIndex(self:GetGuideGroupIndex())
        self:SetNewGuideConfig(configList, groupId)
        isDoLangAB = false
      else
        self:SetLoadGuideFlag(EGuideLoadFlag.CheckNewGuideConfigFailed)
      end
    else
      local isCreateRole = param and param.isCreateRole
      local data = _setProcessGuideConfig(self, groupId, isCreateRole)
      if data and type(data) == "table" then
        isDoLangAB = false
      end
    end
  end
  if isDoLangAB then
    self:CheckAbTest(getABTestKey(false), self.onLangABResult, nil, param)
  end
end

function GuideConfig:CheckCountrys(country, default)
  _DebugGuideLog("[CheckCountrys]country=", country, ",default=", default)
  local groupData
  local isConform = false
  if country then
    for key, value in ipairs(country) do
      groupData = self:GetGuideGroupByIndex(value)
      if groupData then
        _DebugGuideLog("[CheckCountrys]CheckGroupCondition key=", key, ",value=", value)
        isConform = self:CheckGroupCondition(groupData.condition)
      else
      end
      if isConform then
        self:SetGuideGroupIndex(value)
        local configList = self:GetGuideGroupByIndex(value)
        _DebugGuideLog("\233\128\137\228\184\173\229\189\147\229\137\141\229\155\189\229\174\182\229\175\185\229\186\148\229\188\149\229\175\188\231\187\132")
        self:SetNewGuideConfig(configList)
        break
      end
    end
  end
  if not isConform and default then
    for index, value in ipairs(default) do
      groupData = self:GetGuideGroupByIndex(value)
      if groupData then
        _DebugGuideLog("[CheckCountrys]CheckGroupCondition index=", index, ",value=", value)
        isConform = self:CheckGroupCondition(groupData)
      end
      if isConform then
        self:SetGuideGroupIndex(value)
        local configList = self:GetGuideGroupByIndex(value)
        self:SetNewGuideConfig(configList)
        _DebugGuideLog("\233\128\137\228\184\173\233\187\152\232\174\164\229\155\189\229\174\182\229\175\185\229\186\148\229\188\149\229\175\188\231\187\132")
        break
      end
    end
  end
  if not isConform then
    self:SetLoadGuideFlag(EGuideLoadFlag.CheckNewGuideConfigFailed)
  end
end

function GuideConfig:onLangABResult(isExp, guideId, param)
  if not self:IsUseOldConfig() and self._config_data then
    local lang = getkv("guide_config_lang") or get_game_lang_code()
    setkv("guide_config_lang", lang)
    local data = self._config_data.ABGuideConfig[lang]
    data = data or self._config_data.ABGuideConfig.all
    if isExp then
      self:CheckCountrys(data.experiment.country, data.experiment.default)
    else
      self:CheckCountrys(data.compare.country, data.compare.default)
    end
  else
    local isNewMachine = GetInst("MiniUIGuideMgr"):GetNewMachineAndUser()
    local isCreateRole = param and param.isCreateRole
    local groupId = self:GetGuideKeyByParam(isExp, isNewMachine, isCreateRole)
    local data = _setProcessGuideConfig(self, groupId, isCreateRole)
    if not data or type(data) ~= table then
    end
  end
end

function GuideConfig:CheckAbTest(key, callback, guideid, param)
  local abTest = false
  if ABTestMgr.HasABTestDataAccount() then
    if ABTestMgr.IsABHitExpAccount(key) then
      abTest = true
    end
    callback(self, abTest, guideid, param)
    _DebugGuideLog("CheckAbTest key=", key, ",abTest=", abTest, ",return true")
    return true
  end
  _DebugGuideLog("CheckAbTest key=", key, ",return false")
  return false
end

function GuideConfig:ProcessNewGuideData(isCreateRole, guide_ab, guide_groupId)
  if guide_ab and tostring(guide_ab) == "1" and guide_groupId then
    local abKey = getABTestKey(true)
    self:CheckAbTest(abKey, self._OnDeeplinkABResult, guide_groupId, {isCreateRole = isCreateRole})
  elseif guide_groupId then
    _DebugGuideLog("ProcessNewGuideData \232\181\176deeplink\231\154\132guide_id\233\133\141\231\189\174=", guide_groupId)
    if not self:IsUseOldConfig() then
      self:SetGuideGroupIndex(guide_groupId)
      local configList = self:GetGuideGroupByIndex(self:GetGuideGroupIndex())
      self:SetNewGuideConfig(configList, guide_groupId)
    else
      _setProcessGuideConfig(self, guide_groupId, isCreateRole)
    end
  else
    local abKey = getABTestKey(false)
    self:CheckAbTest(abKey, self.onLangABResult, nil, {isCreateRole = isCreateRole})
  end
end

function GuideConfig:ProcessDeeplink(LOGTAG)
  local guide_ab, guide_id
  local hasDeepLinkPopupParam = false
  if GameEnum.eModuleSwitch.eNewDeepLinkJump then
    local jsonstr = GetClientInfo():getSchemeJson()
    _DebugGuideLog(LOGTAG, string.format("getSchemeJson:\"%s\"", tostring(jsonstr)))
    local link = JSON:decode(jsonstr)
    if GetInst("jumpMgr"):getParseDeepLinkParam(link) then
      guide_ab, guide_id = nil, nil
      hasDeepLinkPopupParam = true
      _DebugGuideLog(LOGTAG, "deeplink\229\164\132\231\144\134 json\229\134\133\229\174\185\230\156\170\233\133\141\231\189\174AB")
    else
      local function tostring_without_nil(v)
        return v ~= nil and tostring(v) or nil
      end
      
      if link then
        guide_ab, guide_id = tostring_without_nil(link.guide_ab), tostring_without_nil(link.guide_id)
        if guide_ab and type(guide_ab) == "string" then
          guide_ab = tonumber(guide_ab)
        end
        if guide_id and type(guide_id) == "string" then
          guide_id = tonumber(guide_id)
        end
      else
        guide_ab, guide_id = nil, nil
        _DebugGuideLog(LOGTAG, "deeplink\229\164\132\231\144\134 json\229\134\133\229\174\185\230\156\170\233\133\141\231\189\174AB 2")
      end
      hasDeepLinkPopupParam = false
      Mobpush_ClearSchemeJson()
    end
    _DebugGuideLog(LOGTAG, string.format("deeplink\229\164\132\231\144\134 \232\191\148\229\155\158guide_ab:%s, guide_id:%s, deeplinkpopup:%s", tostring(guide_ab), tostring(guide_id), tostring(hasDeepLinkPopupParam)))
  end
  GetInst("MiniUIGuideMgr"):SetHasDeepLinkPopup(hasDeepLinkPopupParam)
  return guide_ab, guide_id
end

function GuideConfig:ProcessNative(LOGTAG)
  local configList = GetInst("GuideStatus"):GetGuideConfigList()
  if configList then
    GetInst("GuideStatus"):SetGuideStepList(nil)
  end
  if configList then
    for i, v in ipairs(configList) do
      _DebugGuideLog(LOGTAG, "\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\230\156\172\229\156\176\230\150\135\228\187\182", v.stepIndex, ",type=", v.type)
    end
    return true, configList
  else
    local stepList = GetInst("GuideStatus"):GetGuideStepList()
    if stepList then
      return false, configList
    else
      return false, nil
    end
  end
end

function GuideConfig:ParseConfigToStepList(configList)
  return GetInst("GuideConfigParser"):ParseConfig(configList)
end

function GuideConfig:CheckVersion(version)
  local curVersion = GetClientInfo():clientVersion()
  if version then
    local inOpenVesion = false
    if version.onversion then
      for key, value in pairs(version.onversion) do
        local vs = GetClientInfo():clientVersionFromStr(value)
        if vs == curVersion then
          inOpenVesion = true
        end
      end
    end
    if version.offversion then
      for key, value in pairs(version.offversion) do
        local vs = GetClientInfo():clientVersionFromStr(value)
        if vs == curVersion then
          return false
        end
      end
    end
    if not inOpenVesion then
      if version.max then
        self._maxVersion = GetClientInfo():clientVersionFromStr(version.max)
      end
      if version.min then
        self._minVersion = GetClientInfo():clientVersionFromStr(version.min)
      end
      if curVersion > self._maxVersion or curVersion < self._minVersion then
        return false
      end
    end
  end
  return true
end

function GuideConfig:CheckApiId(apiids)
  if apiids then
    local curApiid = GetClientInfo():getApiId()
    if apiids.onapi then
      local onapi = string.split(apiids.onapi, ",")
      for k, v in ipairs(onapi) do
        if tonumber(v) == curApiid then
          return true
        end
      end
    end
    if apiids.offapi then
      local offapi = string.split(apiids.offapi, ",")
      for k, v in ipairs(offapi) do
        if tonumber(v) == curApiid then
          return false
        end
      end
    end
  end
  return true
end

function GuideConfig:CheckDevice(device)
  if device then
    return GetIsNewMachine((device.final or 0) * 86400, (device.start or 1) * 86400)
  end
end

function GuideConfig:CheckLang(lang)
  if lang then
    local curlang = get_game_lang()
    for index, value in ipairs(lang) do
      if curlang == tonumber(value) then
        return true
      end
    end
    return false
  end
  return true
end

function GuideConfig:CheckRegions(region)
  if region then
    local curregion = get_game_country()
    for index, value in ipairs(region) do
      if value == curregion then
        return true
      end
    end
    return false
  end
  return true
end

function GuideConfig:CheckGroupCondition(condtion)
  _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\229\188\128\229\167\139\230\163\128\230\181\139")
  if not condtion then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-condtion\230\152\175\231\169\186\231\154\132")
    return false
  end
  local checkversion = self:CheckVersion(condtion.version)
  if not checkversion then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-version")
    return checkversion
  end
  local checkapid = self:CheckApiId(condtion.apiids)
  if not checkapid then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-apiids")
    return checkapid
  end
  local checkdeivce = self:CheckDevice(condtion.device)
  if not checkdeivce then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-device")
    return checkdeivce
  end
  local checklang = self:CheckLang(condtion.lang)
  if not checklang then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-lang")
    return checklang
  end
  local checkregion = self:CheckRegions(condtion.contry)
  if not checkregion then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\228\184\141\233\128\154\232\191\135-contry")
    return checkregion
  end
  _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-\233\128\154\232\191\135")
  return true
end

function GuideConfig:LoadGuideConfigFile(callBack)
  if GetInst("GuideStatus"):GetGuideFinished(GuideLogTag.LoadGuideConfigFile) then
    _DebugGuideLog("\229\188\149\229\175\188\229\183\178\229\174\140\230\136\144\239\188\140\228\187\133\230\139\137\229\143\150\233\133\141\231\189\174\239\188\140\228\184\141\229\129\154\229\136\171\231\154\132\233\128\187\232\190\145")
    self:LoadNewGuideConfigFile(function(isOK, ret)
      GetInst("MainV2Config"):loadMainV2Cfg(ret)
    end)
    self._loadStatus_old = CONFIG_LOAD_STATUS.LOADED
    self._loadStatus_new = CONFIG_LOAD_STATUS.LOADED
    if callBack then
      callBack(true)
    end
    return
  end
  self.config_callback = callBack
  if self._loadStatus_new == CONFIG_LOAD_STATUS.UNLOAD then
    self:LoadNewGuideConfigFile(callBack)
  elseif self._loadStatus_new == CONFIG_LOAD_STATUS.LOADED and not self:IsUseOldConfig() and callBack then
    callBack(true)
  end
  if self._loadStatus_old == CONFIG_LOAD_STATUS.UNLOAD then
    self:LoadOldGuideConfigFile(callBack)
  elseif self._loadStatus_old == CONFIG_LOAD_STATUS.LOADED and self:IsUseOldConfig() and callBack then
    callBack(true)
  end
end

function GuideConfig:ChooseConfig()
  local TAG = "\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189"
  _DebugGuideLog(TAG, " -config_new=", self._config_new, ",_loadStatus_new=", self._loadStatus_new)
  if self._config_new and self._loadStatus_new == CONFIG_LOAD_STATUS.LOADED then
    _DebugGuideLog(TAG, "-\228\184\139\232\189\189\229\174\140\230\136\144", gDebugTraceback())
    GetInst("MainV2Config"):loadMainV2Cfg(self._config_new.gameframepro or self._config_new.gameframeplus)
    self:SetUseOldConfig(not GetInst("MainV2Config"):isUseMainV2())
    if not self:IsUseOldConfig() then
      self._config_data = deep_copy_table(self._config_new)
      self._guide_group = deep_copy_table(self._config_new.GuideGroup)
      self._guide_step = deep_copy_table(self._config_new.StepCfg)
      self._guide_event = deep_copy_table(self._config_new.EventConfig)
      self._guide_type = deep_copy_table(self._config_new.TypeConfig)
      self:SetLoadGuideFlag(EGuideLoadFlag.LoadNewGuideConfigFinish)
      _DebugGuideLog(TAG, "-\230\150\176\229\188\149\229\175\188-\228\189\191\231\148\168\230\150\176\230\161\134\230\158\182\233\133\141\231\189\174 config_callback=", self.config_callback)
      if self.config_callback then
        self.config_callback(true)
      end
    else
      _DebugGuideLog(TAG, "-\230\150\176\229\188\149\229\175\188-\228\184\141\228\189\191\231\148\168 \228\184\139\232\189\189\230\151\167\231\154\132")
      self:SetLoadGuideFlag(EGuideLoadFlag.LoadOldGuideConfigFinish)
      if self._config_old and self._loadStatus_old == CONFIG_LOAD_STATUS.LOADED then
        _onRespGuideConfig(self, self._config_old)
      end
      if self.config_callback then
        self.config_callback(true)
      end
    end
    _DebugGuideLog(TAG, "-\230\150\176\229\188\149\229\175\188-\230\149\176\230\141\174\229\164\132\231\144\134\229\174\140\230\136\144")
  end
end

function GuideConfig:LoadNewGuideConfigFile(callback, isAsnyc)
  local seq = gen_gid()
  local time = os.time()
  local fileName = "newframe_guidance_config"
  local fileUrl, filePath = getLuaConfigFileInfo(fileName)
  _DebugGuideLog("[LoadNewGuideConfigFile]\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\150\176\229\188\149\229\175\188-\232\175\183\230\177\130\228\184\139\232\189\189")
  self._loadStatus_new = CONFIG_LOAD_STATUS.LOADING
  local isOK, ret = ns_http.func.downloadLuaConfigAsync(fileUrl, filePath, ns_data.cf_md5s[fileName], function(isOK, ret)
    _DebugGuideLog("[LoadNewGuideConfigFile]\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\150\176\229\188\149\229\175\188-\228\184\139\232\189\189\229\174\140\230\136\144 cost_time=", os.time() - time)
    if ret and type(ret) == "table" then
      self._config_new = ret
      self._loadStatus_new = CONFIG_LOAD_STATUS.LOADED
      if callback then
        callback(true, ret)
      end
      if isAsnyc then
        threadpool:notify(seq, ETechRecordCode.OK, ret)
      end
    else
      self._loadStatus_new = CONFIG_LOAD_STATUS.UNLOAD
      _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\150\176\229\188\149\229\175\188-\230\149\176\230\141\174\230\156\137\232\175\175 ret=", ret)
      if callback then
        callback(false, ret)
      end
      if isAsnyc then
        threadpool:notify(seq, ETechRecordCode.Bad_Network, ret)
      end
    end
  end, "cdn")
  if isOK then
    if callback then
      callback(false, ret)
    end
    return true, ret
  end
  if isAsnyc then
    return threadpool:wait(seq, 10)
  end
end

function GuideConfig:GetLoadGuideFlag()
  return self._load_guide_flag
end

function GuideConfig:SetLoadGuideFlag(flag)
  _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\230\163\128\230\181\139-flag=", flag)
  self._load_guide_flag = flag
end

function GuideConfig:LoadOldGuideConfigFile(callBack)
  self._loadStatus_old = CONFIG_LOAD_STATUS.LOADING
  local time = os.time()
  _DebugGuideLog("[LoadOldGuideConfigFile]\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\151\167\229\188\149\229\175\188-\232\175\183\230\177\130\228\184\139\232\189\189")
  local hasLangConfig = _isLangGuideConfigExists()
  if hasLangConfig then
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\151\167\229\188\149\229\175\188-\228\184\139\232\189\189\229\184\166\232\175\173\232\168\128\231\154\132\230\150\135\228\187\182=", tostring(get_game_lang()))
  else
    _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\151\167\229\188\149\229\175\188-\228\184\139\232\189\189\228\184\141\229\184\166\232\175\173\232\168\128\231\154\132\230\150\135\228\187\182=", tostring(get_game_lang()))
  end
  _loadGuideConfigFileWithCallBack(hasLangConfig, function(ret, ...)
    _DebugGuideLog("[LoadOldGuideConfigFile]\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\151\167\229\188\149\229\175\188-\228\184\139\232\189\189\229\174\140\230\136\144 cost_time=", os.time() - time)
    local isOk = false
    if ret and type(ret) == "table" then
      self._loadStatus_old = CONFIG_LOAD_STATUS.LOADED
      self._config_old = ret
      isOk = true
      local start, final
      if ret and ret.device then
        start = ret.device.start * 86400
        final = ret.device.final * 86400
      end
      local bNew = GetIsNewMachine(final, start)
      GetInst("MiniUIGuideMgr"):SetNewMachineAndUser(bNew)
    else
      self._loadStatus_old = CONFIG_LOAD_STATUS.UNLOAD
      _DebugGuideLog("\229\188\149\229\175\188\233\133\141\231\189\174\229\138\160\232\189\189-\230\151\167\229\188\149\229\175\188-\230\149\176\230\141\174\230\156\137\232\175\175 ret=", ret)
    end
  end)
end

function GuideConfig:GetGuideConfigListByKey(guideKey, isProcessGuide)
  if type(guideKey) == "string" then
    guideKey = tonumber(guideKey)
  end
  local TAG = "[GetGuideConfigListByKey]\232\142\183\229\143\150\229\188\149\229\175\188\229\142\159\229\167\139\233\133\141\231\189\174-"
  local loadstatus = CONFIG_LOAD_STATUS.UNLOAD
  if self:IsUseOldConfig() then
    loadstatus = self._loadStatus_old
  else
    loadstatus = self._loadStatus_new
  end
  if loadstatus == CONFIG_LOAD_STATUS.LOADED then
    if not self:IsUseOldConfig() then
      _DebugGuideLog(TAG, "\228\189\191\231\148\168\230\150\176\233\133\141\231\189\174\232\161\168 guideKey=", guideKey, ",isProcessGuide=", isProcessGuide)
      local extraConfig
      if isProcessGuide then
        local configList = self:GetGuideGroupByIndex(guideKey)
        self:SetNewGuideConfig(configList)
      end
      extraConfig = self:GetNewGuideConfig()
      if not extraConfig then
        _DebugGuideLog(TAG, "\232\181\176\230\150\176\230\161\134\230\158\182-\233\187\152\232\174\164\229\188\149\229\175\188")
      end
      _DebugGuideLog(TAG, "extraConfig=", extraConfig)
      if extraConfig and extraConfig.step and type(extraConfig.step) == "table" then
        local cfgs = {}
        for i, v in ipairs(extraConfig.step) do
          local stepCfg = self:GetGuideStepByIndex(v)
          stepCfg.stepIndex = v
          local eventCfg = self:GetGuideEventByIndex(stepCfg.event)
          local typeCfg = self:GetGuideTypeByIndex(stepCfg.type)
          stepCfg.event = eventCfg
          stepCfg.group = typeCfg.group
          stepCfg.type = typeCfg.type
          stepCfg.param = typeCfg.param
          table.insert(cfgs, stepCfg)
        end
        _DebugGuideLog(TAG, "cfgs=", cfgs)
        return cfgs
      end
      self:SetConfigList(cfgs)
      return cfgs
    else
      _DebugGuideLog(TAG, "\228\189\191\231\148\168\230\151\167\233\133\141\231\189\174\232\161\168 guideKey=", guideKey)
    end
    
    local function GetOldGuideConfigList()
      if not self._originGuideConfig then
        _DebugGuideLog("[GetOldGuideConfigList]_originGuideConfig is nil")
        return {}
      end
      if isProcessGuide and self._originGuideConfig.processguide then
        return self._originGuideConfig.processguide[tonumber(guideKey)]
      else
        local branchCfg = self._originGuideConfig.branchguide
        local bconfig
        if branchCfg then
          bconfig = branchCfg[tonumber(guideKey) or guideKey]
        end
        if bconfig and bconfig.group and bconfig.type and bconfig.group == "createrole" then
          if bconfig.type == "none" then
            guideKey = bconfig.process_guide
            return self._originGuideConfig.processguide[tonumber(guideKey)], guideKey
          else
            return {
              self._originGuideConfig.branchguide[tonumber(guideKey)]
            }
          end
        end
      end
      if type(guideKey) == "string" then
        return self._originGuideConfig[guideKey] or self._originGuideConfig[tonumber(guideKey)]
      elseif type(guideKey) == "number" then
        return self._originGuideConfig[guideKey] or self._originGuideConfig[tostring(guideKey)]
      else
        return self._originGuideConfig[guideKey]
      end
    end
    
    local configlist = GetOldGuideConfigList()
    self:SetConfigList(configlist)
    return configlist
  end
end

function GuideConfig:GetGuideKeyByParam(bExp, bNew, isCreateRole)
  local loadstatus = CONFIG_LOAD_STATUS.UNLOAD
  if self:IsUseOldConfig() then
    loadstatus = self._loadStatus_old
  else
    loadstatus = self._loadStatus_new
  end
  if loadstatus == CONFIG_LOAD_STATUS.LOADED then
    local key
    if isCreateRole then
      if bExp and bNew then
        key = self._exp_new
      elseif bExp and not bNew then
        key = self._exp_old
      elseif not bExp and not bNew then
        key = self._comp_old
      else
        key = self._comp_new
      end
    elseif bExp and bNew then
      key = self._process_exp_new
    elseif bExp and not bNew then
      key = self._process_exp_old
    elseif not bExp and not bNew then
      key = self._process_comp_old
    else
      key = self._process_comp_new
    end
    _DebugGuideLog("[GetGuideKeyByParam]bExp=", bExp, ",bNew=", bNew, ",isCreateRole=", isCreateRole, ",ABkey=", key)
    return key
  end
end

function GuideConfig:GetDefaultGuideConfigList()
  return GetInst("GuideConfigParser"):GetDefaultGuideConfigList()
end

function GuideConfig:GetDefaultConfigKey()
  return DEFAULT_CONFIG_KEY
end

function GuideConfig:GetGuideGroupByIndex(index)
  if self._guide_group then
    return self._guide_group[index]
  end
end

function GuideConfig:GetGuideStepByIndex(index)
  if self._guide_step then
    return self._guide_step[index]
  end
end

function GuideConfig:GetGuideEventByIndex(index)
  if self._guide_event then
    return self._guide_event[index]
  end
end

function GuideConfig:GetGuideTypeByIndex(index)
  if self._guide_type then
    return self._guide_type[index]
  end
end

function GuideConfig:GetNewGuideConfig()
  return self._new_guide_config
end

function GuideConfig:SetNewGuideConfig(configList, groupId)
  self._new_guide_config = configList
  _DebugGuideLog("[SetNewGuideConfig]guide_config=", self._new_guide_config)
end

function GuideConfig:GetGuideGroupIndex()
  if self._guide_group_index then
    return self._guide_group_index
  end
end

function GuideConfig:SetGuideGroupIndex(groupId)
  self._guide_group_index = groupId
  _DebugGuideLog("[SetGuideGroupIndex]groupId=", groupId)
end

function GuideConfig:GetGuideTemplateDesc(stepData)
  return GetInst("GuideConfigParser"):GetGuideTemplateDesc(stepData)
end

function GuideConfig:SetConfigList(configList)
  self._guide_config_list = configList
end

function GuideConfig:GetConfigList()
  return self._guide_config_list
end

function GuideConfig:ClearConfig()
end

return GuideConfig
