local GuideStatus = Class("GuideStatus")
local instance

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStatus", ...)
end

function GuideStatus:GetInst()
  if instance == nil then
    instance = ClassList.GuideStatus.instance()
    instance:OnInit()
  end
  return instance
end

function GuideStatus:OnInit()
  _DebugGuideLog("GuideStatus:OnInit")
  self.cacheIsGuideFinish = false
  self.cacheGuidekey = nil
  self.cacheConfigList = nil
  self.cacheGroupId = nil
  self.cacheGroupIdStatus = {}
  self.cacheCurGuideData = nil
  self.cacheFinalGroupId = nil
  self.cacheProcessGuideKey = nil
  self.cacheDefaultProcessGuideKey = nil
  self.cacheAccountRegTime = nil
  self.cacheFinishedStepList = nil
  self.cacheFinishedGroupList = nil
  self.cacheDoingU1GuideFlag = false
  self.cacheUIStatusDict = {}
  self.cacheUIStatusFlag = nil
  self.cacheUnlockMultiTab = nil
  self.cacheUseNewFrameFlag = nil
  self.cacheSkipAllStepFlag = nil
end

function GuideStatus:SetAccountCreateTime(time)
  if time and type(time) == "number" then
    self.cacheAccountRegTime = time
  end
end

function GuideStatus:GetAccountCreateTime()
  if self.cacheAccountRegTime then
    return self.cacheAccountRegTime
  else
    local account_time = AccountManager:get_account_create_time()
    return account_time
  end
end

local GUIDE_STEPCONFIG_FILE

local function GetGuideStepConfigFileName()
  if not GUIDE_STEPCONFIG_FILE then
    GUIDE_STEPCONFIG_FILE = "guide_record" .. tostring(get_game_env())
  end
  return GUIDE_STEPCONFIG_FILE
end

function GuideStatus:SetGuideKey(guideKey)
  self.cacheGuidekey = guideKey
  setkv("guidekey", guideKey, GetGuideStepConfigFileName())
end

function GuideStatus:GetGuideKey()
  return self.cacheGuidekey or getkv("guidekey", GetGuideStepConfigFileName())
end

function GuideStatus:SetGuideStepList(stepList)
  setkv("steplist", stepList, GetGuideStepConfigFileName())
end

function GuideStatus:GetGuideStepList()
  return getkv("steplist", GetGuideStepConfigFileName())
end

function GuideStatus:SetGuideConfigList(configList)
  for i, v in ipairs(configList) do
    _DebugGuideLog("\229\173\152\229\130\168-\229\188\149\229\175\188\230\173\165\233\170\164 stepIdx=", v.stepIndex or i, ",type=", v.type)
  end
  self.cacheConfigList = configList
  setkv("configlist", configList, GetGuideStepConfigFileName())
end

function GuideStatus:GetGuideConfigList()
  return self.cacheConfigList or getkv("configlist", GetGuideStepConfigFileName())
end

local GUIDE_FINISH_STATUS_FILE

local function GetGuideFinishStatusFileName()
  if not GUIDE_FINISH_STATUS_FILE then
    GUIDE_FINISH_STATUS_FILE = "guide_status" .. tostring(get_game_env())
  end
  return GUIDE_FINISH_STATUS_FILE
end

function GuideStatus:GetGuideFinished(TAG)
  if not GUIDE_ENABLE then
    return true
  end
  local ret = self.cacheIsGuideFinish or getkv("finished", GetGuideFinishStatusFileName())
  if not ret then
    local finishedGroupId = self:GetFinishGroupId()
    local lastGroupId = self:GetFinalGroupId()
    if TAG then
    end
    if finishedGroupId and 0 <= finishedGroupId and lastGroupId and finishedGroupId >= lastGroupId then
      return true
    else
      if AccountManager:getUin() <= 1000 then
        return false
      end
      local createtime = self:GetAccountCreateTime()
      local now = threadpool:now()
      if now - createtime <= 86400 then
        if not TAG or TAG == GuideLogTag.LoadGuideConfig or TAG == GuideLogTag.LoadGuideConfigFile then
        end
        return false
      else
        if not TAG or TAG == GuideLogTag.LoadGuideConfig or TAG == GuideLogTag.LoadGuideConfigFile then
        end
        return true
      end
      local conn = AccountManager.conn
      if conn and conn.isnewuser then
        if TAG then
        end
        return false
      end
    end
  end
  return ret
end

function GuideStatus:SetGuideFinished(bFinished)
  _DebugGuideLog("[SetGuideFinished]\229\188\149\229\175\188\229\133\168\233\131\168\229\174\140\230\136\144\239\188\140\229\173\152\229\130\168", gDebugTraceback())
  self.cacheIsGuideFinish = bFinished
  self:SetUnlockMultiTab(nil)
  setkv("finished", bFinished, GetGuideFinishStatusFileName())
end

function GuideStatus:GetFinishGroupId()
  return self.cacheGroupId or getkv("groupId", GetGuideFinishStatusFileName())
end

function GuideStatus:SetCurGuideStepData(guideData)
  self.cacheCurGuideData = guideData
  setkv("curGuideStepData", guideData, GetGuideFinishStatusFileName())
end

function GuideStatus:GetCurGuideStepData()
  return self.cacheCurGuideData or getkv("curGuideStepData", GetGuideFinishStatusFileName())
end

function GuideStatus:GetFinishStepList()
  return self.cacheFinishedStepList or getkv("finishedStepList", GetGuideFinishStatusFileName())
end

function GuideStatus:SetFinishStepList(finishedList, guideId, isSave)
  if not self.cacheFinishedStepList then
    self.cacheFinishedStepList = self:GetFinishStepList()
    if not self.cacheFinishedStepList then
      self.cacheFinishedStepList = {}
    end
  end
  for i, v in ipairs(finishedList) do
    if guideId and v.GuideId == guideId and not isSave then
      _DebugGuideLog("\228\190\157\232\181\150\229\133\179\233\148\174\230\173\165\233\170\164\231\154\132\229\173\152\229\130\168 guideId=", guideId)
    else
      self.cacheFinishedStepList["Step_" .. tostring(v.stepIndex)] = true
    end
  end
  _DebugGuideLog("[SetFinishStepList]stepList=", self.cacheFinishedStepList)
  setkv("finishedStepList", self.cacheFinishedStepList, GetGuideFinishStatusFileName())
end

function GuideStatus:SetFinishGroupList(groupList)
  if not self.cacheFinishedGroupList then
    self.cacheFinishedGroupList = self:GetFinishGroupList()
    if not self.cacheFinishedGroupList then
      self.cacheFinishedGroupList = {}
    end
  end
  if groupList then
    for k, v in pairs(groupList) do
      self.cacheFinishedGroupList[k] = v
    end
  end
  _DebugGuideLog("[SetFinishGroupList]groupList=", self.cacheFinishedGroupList)
  setkv("finishedGroupList", self.cacheFinishedGroupList, GetGuideFinishStatusFileName())
end

function GuideStatus:GetFinishGroupList()
  return self.cacheFinishedGroupList or getkv("finishedGroupList", GetGuideFinishStatusFileName())
end

function GuideStatus:GetFinalGroupId()
  return self.cacheFinalGroupId or getkv("lastGroupId", GetGuideFinishStatusFileName())
end

function GuideStatus:GetProcessGuideKey()
  return self.cacheProcessGuideKey or getkv("process_guide_key", GetGuideFinishStatusFileName())
end

function GuideStatus:SetProcessGuideKey(key)
  self.cacheProcessGuideKey = key
  setkv("process_guide_key", key, GetGuideFinishStatusFileName())
end

function GuideStatus:GetU1GuideFlag()
  return self.cacheDoingU1GuideFlag or getkv("DoingU1_Key_" .. AccountManager:getUin())
end

function GuideStatus:SetU1GuideFlag()
  self.cacheDoingU1GuideFlag = 1
  setkv("DoingU1_Key_" .. AccountManager:getUin(), 1, GetGuideFinishStatusFileName())
end

function GuideStatus:InitSceneUIStatus()
  self.cacheUIStatusDict = getkv("SceneUIStatus_" .. AccountManager:getUin(), GetGuideFinishStatusFileName())
  if not self.cacheUIStatusDict then
    self.cacheUIStatusDict = {}
  end
  _DebugGuideLog("\232\167\163\233\148\129UI[InitSceneUIStatus] \229\136\157\229\167\139\229\140\150\232\167\163\233\148\129\231\138\182\230\128\129 statusDict=", self.cacheUIStatusDict)
end

function GuideStatus:SetSceneUIStatus(uiType, status)
  if self.cacheUIStatusDict[uiType] and self.cacheUIStatusDict[uiType] == 1 then
    return
  end
  _DebugGuideLog("\232\167\163\233\148\129UI[SetSceneUIStatus] uiType=", uiType, ",status=", status)
  self.cacheUIStatusDict[uiType] = status
  setkv("SceneUIStatus_" .. AccountManager:getUin(), self.cacheUIStatusDict, GetGuideFinishStatusFileName())
end

function GuideStatus:SetSceneUIStatusOfList(uiTypeList)
  _DebugGuideLog("\232\167\163\233\148\129UI[SetSceneUIStatusOfList] uiTypeList=", uiTypeList)
  for i, v in ipairs(uiTypeList) do
    self:SetSceneUIStatus(v, 1)
  end
  self:SetSceneUIStatusFlag(1)
end

function GuideStatus:GetSceneUIStatus(uiType)
  local ret = self.cacheUIStatusDict[uiType]
  if not ret then
    ret = getkv("SceneUIStatus_" .. AccountManager:getUin(), GetGuideFinishStatusFileName())
    ret = ret and ret[uiType]
  end
  if not ret then
    return 2
  end
  return ret
end

function GuideStatus:GetSceneUIStatusFlag()
  return self.cacheUIStatusFlag or getkv("SceneUIStatusFlag_" .. AccountManager:getUin(), GetGuideFinishStatusFileName()) or 0
end

function GuideStatus:SetSceneUIStatusFlag(flag)
  self.cacheUIStatusFlag = flag
  setkv("SceneUIStatusFlag_" .. AccountManager:getUin(), flag, GetGuideFinishStatusFileName())
end

function GuideStatus:GetUnlockMultiTab()
  return self.cacheUnlockMultiTab or getkv("UnlockMultiTab_" .. AccountManager:getUin(), GetGuideFinishStatusFileName())
end

function GuideStatus:SetUnlockMultiTab(tab)
  if not tab then
    _DebugGuideLog("\232\174\190\231\189\174\232\129\148\230\156\186\229\164\167\229\142\133\233\161\181\231\173\190\233\128\137\230\139\169-\230\184\133\233\153\164", gDebugTraceback())
  elseif tab == 1 then
    _DebugGuideLog("\232\174\190\231\189\174\232\129\148\230\156\186\229\164\167\229\142\133\233\161\181\231\173\190\233\128\137\230\139\169-\229\156\176\229\155\190\229\141\161")
  elseif tab == 2 then
    _DebugGuideLog("\232\174\190\231\189\174\232\129\148\230\156\186\229\164\167\229\142\133\233\161\181\231\173\190\233\128\137\230\139\169-\229\176\143\230\184\184\230\136\143")
  end
  self.cacheUnlockMultiTab = tab
  setkv("UnlockMultiTab_" .. AccountManager:getUin(), tab, GetGuideFinishStatusFileName())
end

function GuideStatus:GetUseNewFrameFlag()
  return self.cacheUseNewFrameFlag or getkv("UseNewFrameFlag_" .. AccountManager:getUin(), GetGuideFinishStatusFileName())
end

function GuideStatus:SetUseNewFrameFlag(flag)
  self.cacheUseNewFrameFlag = flag
  setkv("UseNewFrameFlag_" .. AccountManager:getUin(), flag, GetGuideFinishStatusFileName())
end

function GuideStatus:GetSkipAllStepFlag()
  return self.cacheSkipAllStepFlag or getkv("SkipAllStepFlag_" .. AccountManager:getUin(), GetGuideFinishStatusFileName()) or 0
end

function GuideStatus:SetSkipAllStepFlag(flag)
  self.cacheSkipAllStepFlag = flag
  setkv("SkipAllStepFlag_" .. AccountManager:getUin(), flag, GetGuideFinishStatusFileName())
end

return GuideStatus
