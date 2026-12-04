local GuideDataHandler = Class("GuideDataHandler")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideDataHandler", ...)
end

local LastGuideGroup = 200
local PrimaryGuideGroup = 100
local NewOptimizeGuideSaveKeyPrefix = "GuideU1_202203_"

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

local EGuideProcessStatus = {
  Init = 0,
  Processing = 1,
  Finish = 2
}

function GuideDataHandler:InitGuideData()
  _DebugGuideLog("GuideDataHandler:InitGuideData")
  self.hasCreteRole = false
  self.enableU1Guide = false
  self.guideFinishedStepList = {}
  self.guideUnFinishedStepList = {}
  self.stopLoadConfig = false
  self.firstMapList = {}
  self.hasProcessFinish = false
  self.processStatus = EGuideProcessStatus.Init
  self.needLocalMap = false
  LastGuideGroup = GetInst("GuideStatus"):GetFinalGroupId()
  local finishedGroupId = GetInst("GuideStatus"):GetFinishGroupId() or -1
  _DebugGuideLog("\232\175\187\229\143\150\229\144\142\229\143\176\233\133\141\231\189\174-\229\188\149\229\175\188\230\173\165\233\170\164 finishedGroupId=", finishedGroupId)
  local cacheValue = getkv("GuideU1_" .. AccountManager:getUin())
  _DebugGuideLog("\232\175\187\229\143\150\233\157\158\229\144\142\229\143\176\233\133\141\231\189\174-\229\188\149\229\175\188\230\173\165\233\170\164 cacheValue=", cacheValue)
  if cacheValue and 0 < cacheValue then
    finishedGroupId = cacheValue
  end
  _DebugGuideLog("\232\175\187\229\143\150\229\188\149\229\175\188\230\173\165\233\170\164\233\133\141\231\189\174 finishedGroupId=", finishedGroupId, ",LastGuideGroup=", LastGuideGroup)
  if GetInst("GuideConfig"):IsUseOldConfig() and LastGuideGroup and finishedGroupId == LastGuideGroup then
    GetInst("GuideStatus"):SetGuideFinished(true)
  end
end

function GuideDataHandler:CheckGuideIsFinished(isGroup, metaType)
  if self.guideGroupStatus and next(self.guideGroupStatus) and (isGroup or metaType) then
    local metaTypeCnt = 0
    local metaFinishedCnt = 0
    for k, isFinish in pairs(self.guideGroupStatus) do
      local strArr = string.split(k, "_")
      if isGroup and tostring(strArr[1]) == metaType then
        metaTypeCnt = metaTypeCnt + 1
        if isFinish then
          metaFinishedCnt = metaFinishedCnt + 1
        end
      elseif tostring(strArr[2]) == metaType then
        return isFinish
      end
    end
    if metaTypeCnt == 0 then
      return true, true
    end
    return metaFinishedCnt == metaTypeCnt
  end
  return GetInst("GuideStatus"):GetGuideFinished()
end

function GuideDataHandler:CheckNeedLocalMap()
  return self.needLocalMap
end

function GuideDataHandler:ClearGuideStepCfg()
  _DebugGuideLog("ClearGuideStepCfg-\230\184\133\231\169\186\229\188\149\229\175\188\233\133\141\231\189\174")
  if not self.guideGroupStatus or next(self.guideGroupStatus) then
    self.guideGroupStatus = {}
  end
  if not self.guideFinishedStepList or next(self.guideFinishedStepList) then
    self.guideFinishedStepList = {}
  end
  if not self.guideUnFinishedStepList or next(self.guideUnFinishedStepList) then
    self.guideUnFinishedStepList = {}
  end
end

function GuideDataHandler:SetAllStepFinished()
  if not self.guideUnFinishedStepList then
    return
  end
  _DebugGuideLog("[SetAllStepFinished]\232\174\190\231\189\174\230\137\128\230\156\137\229\188\149\229\175\188\229\174\140\230\136\144")
  if #self.guideUnFinishedStepList == 0 then
    GetInst("GuideStatus"):SetGuideFinished(true)
  end
  if self.guideUnFinishedStepList then
    for i, stepData in ipairs(self.guideUnFinishedStepList) do
      table.insert(self.guideFinishedStepList, stepData)
      self.guideGroupStatus[stepData.meta.group .. "_" .. stepData.meta.type .. "_" .. stepData.stepIndex] = true
    end
  end
  self.guideUnFinishedStepList = {}
  GetInst("GuideStatus"):SetFinishGroupList(self.guideGroupStatus)
  GetInst("GuideStatus"):SetFinishStepList(self.guideFinishedStepList)
end

function GuideDataHandler:SetGuideStepCfg(stepCfg, isCreateRole)
  self:ClearGuideStepCfg()
  
  local function checkGuideIsFinish(stepData)
    if stepData.meta.group == "createrole" and not isCreateRole then
      _DebugGuideLog("\231\153\187\229\189\149\230\150\176\232\180\166\229\143\183(\232\175\165\232\180\166\229\143\183\229\183\178\232\181\176\232\191\135\229\136\155\232\167\146)\232\183\179\232\191\135\229\136\155\232\167\146\233\161\181\230\137\128\230\156\137\229\188\149\229\175\188 config=", stepData)
      return true
    end
    local ret = false
    local groupList = GetInst("GuideStatus"):GetFinishGroupList()
    if groupList then
      return groupList[stepData.meta.group .. "_" .. stepData.meta.type .. "_" .. stepData.stepIndex] or false
    elseif not GetInst("GuideConfig"):IsUseOldConfig() then
      return false
    else
      local finishedGroupId = GetInst("GuideStatus"):GetFinishGroupId()
      return finishedGroupId and finishedGroupId >= stepData.GroupId
    end
  end
  
  local lastFlag = GetInst("GuideStatus"):GetUseNewFrameFlag()
  _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-lastFlag=", lastFlag)
  if lastFlag then
    if lastFlag == 1 then
      if GetInst("GuideConfig"):IsUseOldConfig() then
        GetInst("GuideStatus"):SetSkipAllStepFlag(1)
        _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\228\184\138\228\184\128\230\172\161\230\152\175\230\150\176\230\161\134\230\158\182\229\188\149\229\175\188\239\188\140\232\191\153\230\172\161\230\152\175\230\151\167\231\154\132\239\188\140\232\183\179\232\191\135\229\188\149\229\175\188")
      end
    elseif not GetInst("GuideConfig"):IsUseOldConfig() then
      GetInst("GuideStatus"):SetSkipAllStepFlag(1)
      _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\228\184\138\228\184\128\230\172\161\230\152\175\230\151\167\230\161\134\230\158\182\229\188\149\229\175\188\239\188\140\232\191\153\230\172\161\230\152\175\230\150\176\231\154\132\239\188\140\232\183\179\232\191\135\229\188\149\229\175\188")
    end
  else
    local oldStepList = GetInst("GuideStatus"):GetGuideStepList()
    if oldStepList and 0 < #oldStepList and not GetInst("GuideConfig"):IsUseOldConfig() then
      GetInst("GuideStatus"):SetSkipAllStepFlag(1)
      _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\228\184\138\228\184\128\230\172\161\230\152\175\230\151\167\230\161\134\230\158\182\229\188\149\229\175\188\239\188\140\232\191\153\230\172\161\230\152\175\230\150\176\231\154\132\239\188\140\232\183\179\232\191\135\229\188\149\229\175\1882")
    end
  end
  GetInst("GuideStatus"):SetUseNewFrameFlag(GetInst("GuideConfig"):IsUseOldConfig() and 0 or 1)
  local exceptionType
  local tempGuideData = GetInst("GuideStatus"):GetCurGuideStepData()
  if tempGuideData and tempGuideData.param.exceptionType then
    exceptionType = tempGuideData.param.exceptionType
    _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\229\189\147\229\137\141\229\173\152\229\130\168\231\154\132\229\188\149\229\175\188 GuideId=", tempGuideData.GuideId, ",exceptionType=", exceptionType)
  end
  for i, v in ipairs(stepCfg) do
    local stepData = deep_copy_table(v)
    local isFinish = checkGuideIsFinish(stepData)
    if GetInst("GuideStatus"):GetSkipAllStepFlag() == 1 then
      _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\229\188\149\229\175\188\229\173\152\229\130\168\229\146\140\229\189\147\229\137\141\233\133\141\231\189\174\228\184\141\228\184\128\230\160\183-\232\183\179\232\191\135 GuideId=", stepData.GuideId)
      isFinish = true
    elseif exceptionType then
      if exceptionType == 2 then
        if stepData.GuideId == tempGuideData.GuideId then
          _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\229\189\147\229\137\141\230\173\165\233\170\164\232\183\179\232\191\135\229\174\140\230\136\144 \232\162\171\232\183\179\232\191\135GuideId=", stepData.GuideId)
          isFinish = true
        end
      elseif exceptionType == 3 then
        _DebugGuideLog("\229\188\130\229\184\184\229\164\132\231\144\134-\229\189\147\229\137\141\231\187\132\232\183\179\232\191\135\229\174\140\230\136\144 \232\162\171\232\183\179\232\191\135GuideId=", stepData.GuideId)
        isFinish = true
      end
    end
    self.guideGroupStatus[stepData.meta.group .. "_" .. stepData.meta.type .. "_" .. stepData.stepIndex] = isFinish
    if isFinish then
      table.insert(self.guideFinishedStepList, stepData)
    else
      _DebugGuideLog("SetGuideStepCfg-\229\161\171\229\133\133 guideUnFinishedStepList")
      table.insert(self.guideUnFinishedStepList, stepData)
      if stepData.SceneId == "MultiLobby" then
        local GuideStepView_MultiLobby = ClassList.GuideStepView_MultiLobby
        if stepData.GuideId == EGuideId.Multi_Focus_MapCard or stepData.GuideId == EGuideId.Multi_Focus_QuickJoin or stepData.GuideId == EGuideId.Multi_ForceFocus_QuickJoin then
          self.needLocalMap = true
        end
      end
      local meta = stepData.meta
      if stepData.SceneId == EGuideScene.Lobby then
        if stepData.GuideId == EGuideId.Lobby_Deeplink then
          stepData.orginparam = stepData.param
          stepData.param = ProcessMapPopupDialogCfg(stepData.param)
        end
      elseif stepData.SceneId == EGuideScene.MultiLobby then
        if stepData.GuideId == EGuideId.Multi_Popup_All then
          stepData.orginparam = stepData.param
          stepData.param = ProcessV3PopupDialogCfg(stepData.param)
        end
      elseif stepData.SceneId == EGuideScene.Single and stepData.GuideId == EGuideId.Archive_Popup_All then
        stepData.orginparam = stepData.param
        stepData.param = ProcessPopupDialogCfg(stepData.param)
      end
    end
  end
  GetInst("GuideStatus"):SetFinishStepList(self.guideFinishedStepList)
end

function GuideDataHandler:_DoSetupGuideSteps(configList, isReset, isNotConfigList, isCreateRole)
  _DebugGuideLog("\229\161\171\229\133\133\229\188\149\229\175\188\230\173\165\233\170\164\233\133\141\231\189\174", gDebugTraceback())
  local stepList
  if isNotConfigList then
    stepList = configList
  else
    for i, v in ipairs(configList) do
      _DebugGuideLog("[_DoSetupGuideSteps]\229\144\142\229\143\176\229\188\149\229\175\188\233\133\141\231\189\174 stepIdx=", v.stepIndex or i, ",type=", v.type)
    end
    stepList = GetInst("GuideConfig"):ParseConfigToStepList(configList)
  end
  self:SetGuideStepCfg(stepList, isCreateRole)
  local finishedAllSteps = #self.guideUnFinishedStepList == 0
  if not finishedAllSteps then
    if GetInst("MiniUIGuideMgr"):GetHasDeepLinkPopup() then
      local stepData = self.guideUnFinishedStepList[1]
      if stepData.SceneId == EGuideScene.Lobby and stepData.GuideId == EGuideId.Lobby_Deeplink then
        self:ClearGuideStepCfg()
        finishedAllSteps = true
      end
    end
  else
    _DebugGuideLog("#self.guideUnFinishedStepList == 0 \229\188\149\229\175\188\229\133\168\233\131\168\229\174\140\230\136\144")
    self:SetAllStepFinished()
  end
  if finishedAllSteps then
    GetInst("GuideStatus"):SetGuideFinished(true)
  end
  self.processStatus = EGuideProcessStatus.Finish
  _DebugGuideLog("\230\137\128\230\156\137\229\188\149\229\175\188\231\187\132\229\136\157\229\167\139\231\138\182\230\128\129=", self.guideGroupStatus)
end

function GuideDataHandler:ProcessGuideConfig(isCreateRole)
  local LOGTAG = "[ProcessGuideConfig]\233\133\141\231\189\174\229\138\160\229\183\165-"
  if self:IsProcessFinish() then
    _DebugGuideLog(LOGTAG, "\229\183\178\229\174\140\230\136\144-\230\151\160\233\156\128\233\135\141\229\164\141\229\164\132\231\144\134")
    return
  end
  _DebugGuideLog(LOGTAG, "-\229\188\128\229\167\139")
  local guideKey = GetInst("GuideStatus"):GetProcessGuideKey()
  local saveLang = getkv("guide_config_lang")
  local needReload = false
  if saveLang and saveLang ~= get_game_lang_code() then
    needReload = true
  end
  _DebugGuideLog("GetProcessGuideKey=", guideKey, ",isCreateRole=", isCreateRole)
  if guideKey or isCreateRole then
    if needReload and not GetInst("GuideConfig"):IsUseOldConfig() then
      local configList = GetInst("GuideConfig"):GetGuideConfigListByKey(guideKey, not isCreateRole)
      _DebugGuideLog("configList from step1.1 guideKey=", guideKey, ",isCreateRole=", isCreateRole)
      self:_DoSetupGuideSteps(configList, false, false, isCreateRole)
      return
    end
    local hasNative = false
    local configList
    hasNative, configList = GetInst("GuideConfig"):ProcessNative(LOGTAG)
    if hasNative then
      _DebugGuideLog("configList from step1.2 hasNative=", hasNative)
      self:_DoSetupGuideSteps(configList, false, false, isCreateRole)
      return
    elseif configList then
      _DebugGuideLog("configList from step1.3 ")
      self:_DoSetupGuideSteps(configList, false, true, isCreateRole)
      return
    end
  end
  local guide_ab, guide_groupId = GetInst("GuideConfig"):ProcessDeeplink(LOGTAG)
  if not ABTestMgr.HasABTestDataAccount() then
    _DebugGuideLog(LOGTAG, "-\230\139\137\228\184\141\229\136\176ABTest,\232\181\176\233\187\152\232\174\164")
    self:LoadDefault()
    return
  end
  GetInst("GuideConfig"):ProcessNewGuideData(isCreateRole, guide_ab, guide_groupId)
  local isProcess = true
  if isCreateRole then
    isProcess = false
  end
  local configList, newGuideKey
  local guideKey = GetInst("GuideConfig"):GetGuideConfigIndex()
  if guideKey then
    configList, newGuideKey = GetInst("GuideConfig"):GetGuideConfigListByKey(guideKey, isProcess)
    _DebugGuideLog("configList from step2.1 guideKey=", guideKey, ",newGuideKey=", newGuideKey)
    if newGuideKey then
      guideKey = newGuideKey
    end
  end
  if configList then
    _DebugGuideLog("configList=", configList)
    local isSaveProcessKey = true
    for k, v in pairs(configList) do
      if v.group == "createrole" and v.type ~= "none" then
        _DebugGuideLog("\233\133\141\231\189\174\230\156\137\229\136\155\232\167\146\229\188\149\229\175\188 v.type=", v.type)
        self.hasCreteRole = true
        if v.type == "talk" then
          isSaveProcessKey = false
        end
      end
    end
    for i, v in ipairs(configList) do
      _DebugGuideLog(LOGTAG, "\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\229\144\142\229\143\176 stepIdx=", v.stepIndex or i, ",type=", v.type)
    end
    _DebugGuideLog(LOGTAG, string.format("finally \229\188\149\229\175\188\231\180\162\229\188\149:%s", tostring(guideKey)))
    _DebugGuideLog(LOGTAG, string.format("deeplink guide_ab:%s, guide_id:%s", tostring(guide_ab), tostring(guide_groupId)))
    self.bProcessFinished = true
    GetInst("GuideStatus"):SetGuideKey(guideKey)
    GetInst("GuideStatus"):SetGuideConfigList(configList)
    if isSaveProcessKey then
      GetInst("GuideStatus"):SetProcessGuideKey(guideKey)
    end
    self:_DoSetupGuideSteps(configList, true, false, isCreateRole)
  else
    _DebugGuideLog(LOGTAG, string.format("cannot get valid guide for guideKey:%s, use default guide steps", tostring(guideKey)))
    self.bProcessFinished = true
    self:LoadDefault()
  end
end

function GuideDataHandler:LoadDefault()
  local LOGTAG = "LoadDefault"
  if self:IsProcessFinish() then
    return
  end
  local flag = GetInst("GuideConfig"):GetLoadGuideFlag()
  _DebugGuideLog(LOGTAG, "\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\230\156\172\229\156\176\233\187\152\232\174\164 flag=", flag)
  if flag ~= EGuideLoadFlag.LoadNewGuideConfigFinish and flag ~= EGuideLoadFlag.LoadOldGuideConfigFinish and flag ~= EGuideLoadFlag.Init then
    _DebugGuideLog(LOGTAG, "\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\230\156\172\229\156\176\233\187\152\232\174\164 \229\164\177\232\180\165")
    GetInst("MiniUIGuideMgr"):SkipAllGuideStep()
    return
  end
  local guideKey = GetInst("GuideConfig"):GetDefaultConfigKey()
  local configList = GetInst("GuideConfig"):GetDefaultGuideConfigList()
  local stepList = GetInst("GuideConfig"):ParseConfigToStepList(configList)
  for i, v in ipairs(configList) do
    _DebugGuideLog(LOGTAG, "\229\188\149\229\175\188\230\173\165\233\170\164-\232\175\187\229\143\150-\230\156\172\229\156\176\233\187\152\232\174\164 stepIdx=", v.stepIndex or i, ",type=", v.type)
  end
  _DebugGuideLog(LOGTAG, string.format("finally guideKey:%s", tostring(guideKey)))
  GetInst("GuideStatus"):SetGuideKey(guideKey)
  GetInst("GuideStatus"):SetGuideConfigList(configList)
  self:_DoSetupGuideSteps(configList, true, false, isCreateRole)
end

function GuideDataHandler:FinishGuideStep(guideStepData, finishConditions, isSkip)
  _DebugGuideLog("[FinishGuideStep]\229\190\133\229\174\140\230\136\144 GuideId=", guideStepData.GuideId, ",GroupId=", guideStepData.GroupId, ",isSkip=", isSkip)
  
  local function checkGuideCanFinish(stepData, condition, isSkip)
    if not condition or type(condition) ~= "table" then
      return true
    end
    if not guideStepData.FinishConditions then
      return true
    end
    local check_count = 0
    local finish_count = 0
    for k, v in pairs(condition) do
      check_count = check_count + 1
      if guideStepData.FinishConditions[k] == v then
        finish_count = finish_count + 1
      elseif k == "GuideId" then
        finish_count = finish_count + 1
      end
    end
    if check_count == finish_count then
      return true
    end
    return false
  end
  
  if not guideStepData then
    _DebugGuideLog("[FinishGuideStep]\228\188\160\229\133\165 stepData \230\152\175\231\169\186\231\154\132")
    return false
  end
  local isCurGuideFinish = checkGuideCanFinish(guideStepData, finishConditions, isSkip)
  if not isCurGuideFinish then
    _DebugGuideLog("[FinishGuideStep]\229\189\147\229\137\141\229\188\149\229\175\188\230\156\170\232\190\190\230\136\144\229\174\140\230\136\144\230\157\161\228\187\182 GuideId=", GuideId)
    return false
  end
  local idx = 1
  while idx <= #self.guideUnFinishedStepList do
    local stepData = self.guideUnFinishedStepList[idx]
    if stepData.GuideId == guideStepData.GuideId then
      table.insert(self.guideFinishedStepList, stepData)
      table.remove(self.guideUnFinishedStepList, idx)
      if stepData.IsPrimaryStep then
        self.guideGroupStatus[guideStepData.meta.group .. "_" .. guideStepData.meta.type .. "_" .. guideStepData.stepIndex] = true
      end
      break
    end
    idx = idx + 1
  end
  if isSkip then
    local groupId = guideStepData.GroupId
    local idx = 1
    local is_finish = false
    while idx <= #self.guideUnFinishedStepList do
      local stepData = self.guideUnFinishedStepList[idx]
      if stepData.GroupId == groupId then
        table.insert(self.guideFinishedStepList, stepData)
        table.remove(self.guideUnFinishedStepList, idx)
        if stepData.IsPrimaryStep then
          self.guideGroupStatus[stepData.meta.group .. "_" .. stepData.meta.type .. "_" .. stepData.stepIndex] = true
        end
      else
        idx = idx + 1
      end
    end
  end
  _DebugGuideLog("\230\173\165\233\170\164\229\136\151\232\161\168-\229\183\178\229\174\140\230\136\144\229\174\140\230\136\144\229\188\149\229\175\188\230\149\176\233\135\143:", #self.guideFinishedStepList)
  _DebugGuideLog("\230\173\165\233\170\164\229\136\151\232\161\168-\229\137\169\228\189\153\230\156\170\229\174\140\230\136\144\229\188\149\229\175\188\230\149\176\233\135\143:", #self.guideUnFinishedStepList)
  if #self.guideUnFinishedStepList == 0 then
    GetInst("GuideStatus"):SetGuideFinished(true)
  end
  GetInst("GuideStatus"):SetFinishGroupList(self.guideGroupStatus)
  GetInst("GuideStatus"):SetFinishStepList(self.guideFinishedStepList, guideStepData.GuideId, guideStepData.IsPrimaryStep)
  return true
end

function GuideDataHandler:SkipGuideStep(guideStepData, outerConditions)
  if not guideStepData then
    _DebugGuideLog("SkipGuideStep guideStepData\230\152\175\231\169\186\231\154\132")
    return
  end
  _DebugGuideLog("[SkipGuideStep]\232\183\179\232\191\135 ", guideStepData.GuideId, guideStepData.GroupId, gDebugTraceback())
  return self:FinishGuideStep(guideStepData, outerConditions, true)
end

function GuideDataHandler:SkipGuideGroup(groupId)
  for i, v in ipairs(self.guideUnFinishedStepList) do
    if v.GroupId == groupId then
      self:SkipGuideStep(v)
      break
    end
  end
end

function GuideDataHandler:IsNewOptimizeGuide()
  local opkey = NewOptimizeGuideSaveKeyPrefix .. AccountManager:getUin()
  if getkv(opkey) == 1 then
    return true
  end
  return false
end

function GuideDataHandler:GetGuideUnFinishedStepList()
  return self.guideUnFinishedStepList or {}
end

function GuideDataHandler:IsProcessFinish()
  return self.processStatus == EGuideProcessStatus.Finish
end

function GuideDataHandler:SearchUnfinishStep(outerConditions)
  _DebugGuideLog("[SearchUnfinishStep]\230\159\165\230\137\190\231\172\166\229\144\136\230\157\161\228\187\182\231\154\132\229\188\149\229\175\188", outerConditions)
  if not self.guideUnFinishedStepList then
    _DebugGuideLog("guideUnFinishedStepList \230\152\175\231\169\186\231\154\132")
    return nil
  end
  local isOk = false
  for i, data in ipairs(self.guideUnFinishedStepList) do
    local stepData = deep_copy_table(data)
    if stepData.SceneId == outerConditions.SceneId then
      if stepData.PrevId and 0 ~= stepData.PrevId then
        local prevGuideId = stepData.PrevId
        local prevStepData = self:GetFinishedStepByGuideId(prevGuideId)
        if prevStepData then
          _DebugGuideLog("\229\137\141\229\144\142\230\173\165\233\170\164\228\190\157\232\181\150\229\133\179\231\179\187--\231\172\166\229\144\136 \230\137\167\232\161\140 GuideId:", stepData.GuideId)
          isOk = true
        end
      else
        _DebugGuideLog("\233\187\152\232\174\164\230\137\167\232\161\140 \230\137\167\232\161\140 GuideId:", stepData.GuideId)
        isOk = true
      end
      if isOk then
        if stepData.param.exceptionType then
        elseif stepData.FinishOnView and stepData.FinishOnView == 1 then
          _DebugGuideLog("\230\156\172\229\156\176\233\133\141\231\189\174-\231\171\139\229\141\179\229\173\152\229\130\168\232\175\165\230\173\165\233\170\164")
          GetInst("GuideStatus"):SetFinishStepList({stepData}, stepData.GuideId, true)
        end
        _DebugGuideLog("\230\159\165\230\137\190\231\172\166\229\144\136\231\154\132\229\188\149\229\175\188 guideId=", stepData.GuideId)
        return stepData
      end
    end
  end
  _DebugGuideLog("\230\137\190\228\184\141\229\136\176\231\172\166\229\144\136\231\154\132\229\188\149\229\175\188")
  return nil
end

function GuideDataHandler:GetFinishedStepByGuideId(guideId)
  for i, stepData in ipairs(self.guideFinishedStepList) do
    if stepData.GuideId == guideId then
      return stepData
    end
  end
  return nil
end

function ProcessPopupDialogCfg(ret)
  local popupDialogCfg = {}
  popupDialogCfg.title = ret["top_column_" .. get_game_lang()] or ret.top_column
  popupDialogCfg.can_close = ret.can_close and true or false
  popupDialogCfg.show_finger_idx = ret.show_finger_idx
  popupDialogCfg.options = {}
  for i = 1, 3 do
    if not ret[i] then
      break
    end
    local option = {}
    option.game_type = ret[i].game_type
    option.map_pool = ret[i].map_pool
    option.pic_url = ret[i].pic_url
    option.title = ret[i]["title_" .. get_game_lang()] or ret[i].title
    option.content = ret[i]["content_" .. get_game_lang()] or ret[i].content
    option.map_list = ret[i].map_list
    option.idx = i
    _DebugGuideLog("\229\136\157\229\167\139\229\140\150\229\188\185\231\170\151\233\128\137\233\161\185:", option)
    table.insert(popupDialogCfg.options, option)
    option.native_pic_path = nil
    ProcessU1GuideDlgPic(i, option, "ui://guideu1/image/createpopup_" .. i)
    local map_list = option.map_list
    if option.map_pool then
      if option.map_pool == 1 then
        GetInst("MiniUIGuideMgr"):ReqMiniworkMapInfo()
      elseif option.map_pool == 2 then
        AllRoomManager:GetMapTypeRoomCache(GetRootName()):RequestMapRooms(false, 1)
      end
    end
    if map_list and 0 < #map_list then
      local idx = math.ceil(math.random(1, #map_list))
      local mapId = map_list[idx]
      option.mapId = mapId
      _DebugGuideLog("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175 mapId:", mapId)
      GetInst("MiniUIGuideMgr"):ReqConfigMapInfo(mapId, false, false)
    end
  end
  return popupDialogCfg
end

function ProcessV3PopupDialogCfg(ret)
  local popupDialogCfgV3 = {}
  popupDialogCfgV3.title = ret["top_title_" .. get_game_lang()] or ret.top_title
  popupDialogCfgV3.can_close = ret.can_close and true or false
  popupDialogCfgV3.options = {}
  for i = 1, 3 do
    if not ret[i] then
      break
    end
    local option = {}
    option.game_type = ret[i].game_type
    option.map_pool = ret[i].map_pool
    option.pic_url = ret[i].pic_url
    option.map_tag = ret[i].map_tag
    option.map_type_id = ret[i].map_type_id
    option.map_type = ret[i]["map_type_" .. get_game_lang()] or ret[i].map_type
    option.description = ret[i]["description_" .. get_game_lang()] or ret[i].description
    option.map_list = ret[i].map_list
    option.idx = i
    _DebugGuideLog("\229\136\157\229\167\139\229\140\150\229\188\185\231\170\151\233\128\137\233\161\185:", option)
    table.insert(popupDialogCfgV3.options, option)
    option.native_pic_path = nil
    ProcessU1GuideDlgPic(i, option, "ui://guideu1/image/popup_" .. i)
    local map_list = option.map_list
    if map_list and 0 < #map_list then
      local idx = math.ceil(math.random(1, #map_list))
      local mapId = map_list[idx]
      option.mapId = mapId
      _DebugGuideLog("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175 mapId:", mapId)
      GetInst("MiniUIGuideMgr"):ReqConfigMapInfo(mapId, false, false)
    end
  end
  return popupDialogCfgV3
end

local function trimUrlFile1(url)
  local ret = url
  local pos = string.find(ret, "?")
  if pos then
    ret = string.sub(ret, 1, pos - 1)
  end
  pos = ns_advert.func.reverseFind(ret, "/")
  if pos then
    ret = string.sub(ret, pos + 1)
  end
  return ret
end

local PicDownloadContext = Class("PicDownloadContext")

function PicDownloadContext.isBlankStr(str)
  return not str or str == ""
end

function PicDownloadContext:_loadImageAfterDownload()
  local bParamOK = self._stopPred and self._loader and not PicDownloadContext.isBlankStr(self._filePath)
  if not bParamOK then
    return
  end
  if not self._stopPred() and not tolua.isnull(self._loader) then
    self._loader:setURL(self._filePath)
  end
end

function PicDownloadContext:_setLoader(stopPred, loader)
  self._stopPred, self._loader = stopPred, loader
  self:_loadImageAfterDownload()
end

function PicDownloadContext:_setFilePath(filePath)
  if PicDownloadContext.isBlankStr(self._filePath) then
    self._filePath = filePath
    self:_loadImageAfterDownload()
  end
end

function PicDownloadContext:downloadPic(remoteUrl, filePath, defaultImagePath, downloadImageTimeout, onDownloadSuccess)
  if not PicDownloadContext.isBlankStr(self._filePath) then
    return
  end
  local downloadFilePath = filePath .. ".tmp"
  if downloadFilePath and IsFileExist(downloadFilePath) then
    gFunc_deleteStdioFile(downloadFilePath)
  end
  local md5code = gFunc_getmd5(filePath)
  _DebugGuideLog("[downloadPic]\232\175\183\230\177\130\228\184\139\232\189\189 remoteUrl=", remoteUrl)
  ns_http.func.downloadFile(remoteUrl, downloadFilePath, md5code, function(userData, ret)
    if ret == 0 then
      _DebugGuideLog("[downloadPic]\230\150\135\228\187\182\228\184\139\232\189\189\229\174\140\230\136\144 100% =", filePath)
      gFunc_renameStdioPath(downloadFilePath, filePath)
      if IsFileExist(filePath) then
        self:_setFilePath(filePath)
        if onDownloadSuccess then
          onDownloadSuccess(filePath)
        end
      else
        _DebugGuideLog("[downloadPic]\230\150\135\228\187\182\228\184\139\232\189\189\229\174\140\230\136\144 \229\164\167\229\176\143\228\184\141\231\172\166\229\144\136=0KB filePath=", filePath)
      end
    else
      _DebugGuideLog("[downloadPic]\230\150\135\228\187\182\228\184\139\232\189\189\229\164\177\232\180\165")
      gFunc_deleteStdioFile(downloadFilePath)
    end
  end)
  if not PicDownloadContext.isBlankStr(defaultImagePath) and defaultImagePath ~= filePath and defaultImagePath ~= downloadFilePath then
    downloadImageTimeout = (not downloadImageTimeout or downloadImageTimeout <= 0) and 8 or downloadImageTimeout
    threadpool:delay(downloadImageTimeout, function()
      if not IsFileExist(filePath) then
        _DebugGuideLog("[downloadPic]\229\174\154\230\151\182\229\153\168\229\174\140\230\136\144, \230\150\135\228\187\182\228\184\139\232\189\189\232\182\133\230\151\182\230\136\150\229\164\167\229\176\143\228\184\141\231\172\166\229\144\136 \228\189\191\231\148\168\233\187\152\232\174\164\229\155\190\231\137\135 ", defaultImagePath)
        self:_setFilePath(defaultImagePath)
      else
        _DebugGuideLog("[downloadPic]\229\174\154\230\151\182\229\153\168\229\174\140\230\136\144\239\188\140\228\189\191\231\148\168\228\184\139\232\189\189\231\154\132\229\155\190\231\137\135 filePath=", filePath)
        self:_setFilePath(filePath)
      end
    end)
  end
  return function(stopPred, loader)
    self:_setLoader(stopPred, loader)
  end
end

function ProcessU1GuideDlgPic(idx, optionCfg, defaultImagePath, downloadImageTimeout)
  local mapTag = optionCfg.map_tag
  local gameType = optionCfg.game_type
  local remoteUrl = optionCfg.pic_url
  local filePath = g_download_root .. trimUrlFile1(remoteUrl)
  local saveKey = string.format("U1GuidePic_%s_%s", tostring(gameType), tostring(idx))
  local existPath = getkv(saveKey, nil, GetClientInfo():getDeviceID())
  
  local function saveExistPath(nativePath)
    setkv(saveKey, nativePath, nil, GetClientInfo():getDeviceID())
    optionCfg.native_pic_path = nativePath
    _DebugGuideLog("\229\188\185\231\170\151\233\128\137\233\161\185\232\131\140\230\153\175\229\155\190\228\184\139\232\189\189\229\174\140\230\136\144url=", optionCfg.native_pic_path)
  end
  
  if existPath and gFunc_isStdioFileExist(existPath) then
    if existPath ~= filePath then
      gFunc_deleteStdioFile(existPath)
      optionCfg.native_pic_path = PicDownloadContext.new():downloadPic(remoteUrl, filePath, defaultImagePath, downloadImageTimeout, saveExistPath)
    else
      local picSize = gFunc_getStdioFileSize(filePath)
      if 1024 < picSize then
        if IsFileExist(filePath) then
          optionCfg.native_pic_path = filePath
        else
        end
      else
        gFunc_deleteStdioFile(filePath)
        optionCfg.native_pic_path = PicDownloadContext.new():downloadPic(remoteUrl, filePath, defaultImagePath, downloadImageTimeout, saveExistPath)
      end
    end
  else
    optionCfg.native_pic_path = PicDownloadContext.new():downloadPic(remoteUrl, filePath, defaultImagePath, downloadImageTimeout, saveExistPath)
  end
  _DebugGuideLog("\229\188\185\231\170\151\233\128\137\233\161\185\232\131\140\230\153\175\229\155\190url=", optionCfg.native_pic_path)
end

function ProcessMapPopupDialogCfg(ret)
  local popupDialogCfg = {}
  popupDialogCfg.can_close = ret.can_close and true or false
  popupDialogCfg.title = ret["top_column_" .. get_game_lang()] or ret.top_column
  popupDialogCfg.desc = ret["bottom_column_" .. get_game_lang()] or ret.bottom_column
  popupDialogCfg.map_pool = ret.map_pool
  popupDialogCfg.map_tag = ret.map_tag
  popupDialogCfg.game_type = ret.game_type
  popupDialogCfg.map_list = ret.map_list
  popupDialogCfg.map_name = ret.map_name
  popupDialogCfg.cover_url = ret.cover_url
  if ret.cover_url then
    popupDialogCfg = loadImgs(popupDialogCfg, ret.cover_url)
  end
  local map_list = ret.map_list
  if map_list and 0 < #map_list then
    local idx = math.random(1, #map_list)
    local mapId = map_list[idx]
    popupDialogCfg.mapId = mapId
    _DebugGuideLog("\232\175\183\230\177\130\229\156\176\229\155\190\228\191\161\230\129\175 mapId:", mapId)
    GetInst("MiniUIGuideMgr"):ReqConfigMapInfo(mapId, false, ret.game_type ~= 2)
  end
  return popupDialogCfg
end

function loadImgs(popupDialogCfg, url)
  local md5code = gFunc_getmd5(url)
  local tempFilePath = g_download_root .. md5code .. "_temp.png_"
  local doneFilePath = g_download_root .. md5code .. "_done.png_"
  popupDialogCfg.tempImgPath = tempFilePath
  popupDialogCfg.doneImgPath = doneFilePath
  popupDialogCfg.coverLoaded = false
  if not IsFileExist(doneFilePath) then
    local function downloadFinish()
      if not IsFileExist(tempFilePath) then
        _DebugGuideLog("[loadImgs]\230\150\135\228\187\182\228\184\141\229\173\152\229\156\168\230\136\150\229\164\167\229\176\143\228\184\141\231\172\166\229\144\136 tempFilePath=", tempFilePath)
        
        return
      end
      gFunc_renameStdioPath(tempFilePath, doneFilePath)
      popupDialogCfg.coverLoaded = true
    end
    
    ns_http.func.downloadFile(url, tempFilePath, md5code, downloadFinish)
  else
    popupDialogCfg.coverLoaded = true
  end
  return popupDialogCfg
end

MiniLog("MNW\230\150\176\230\137\139\229\188\149\229\175\188 \230\149\176\230\141\174\231\177\187\229\138\160\232\189\189-end")
