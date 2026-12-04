local ARMotionCaptureModel = Class("ARMotionCaptureModel", ClassList.UIBaseModel)

function ARMotionCaptureModel:Create(param)
  return ClassList.ARMotionCaptureModel.new(param)
end

function ARMotionCaptureModel:Init()
  self:ResetModelData()
  self.data.curAnimTypeIndex = self.define.animTypeDefault
end

function ARMotionCaptureModel:ResetModelData()
  local data = self.data
  data.RecordTime = 0
  data.PauseTime = 0
  data.body = nil
  data.SkinInfo = nil
  data.SkinID = 0
  data.somebody = false
  data.underGuidance = false
  data.loadGuideMotion = false
  data.CaptureStartTime = nil
  self:loadSkinSelections()
end

function ARMotionCaptureModel:loadSkinSelections()
  local env = GetIWorldConfig():getGameData("game_env")
  local apiId = GetClientInfo():GetAppId()
  local env1Test = env == 1 or apiId == 999
  local count = RoleSkinCsv:getNum()
  local curCount, skinCount = 0, 0
  if self.data.SkinInfo == nil then
    self.data.SkinInfo = {}
  end
  for i = 1, count do
    local def = RoleSkinCsv:getByIndex(i - 1)
    if def and (env1Test or def.Arbody and def.Arbody == 1) then
      local skinTime = AccountManager:getAccountData():getSkinTime(def.ID)
      if env1Test or skinTime ~= 0 then
        if skinCount % 5 == 0 then
          curCount = curCount + 1
          skinCount = 1
        end
        if self.data.SkinInfo[curCount] == nil then
          self.data.SkinInfo[curCount] = {}
        end
        self.data.SkinInfo[curCount][skinCount] = {
          img = string.format("ui/roleicons/%d.png", def.Head),
          headId = def.Head,
          skinId = def.ID,
          skinType = 2
        }
        skinCount = skinCount + 1
      end
    end
  end
end

function ARMotionCaptureModel:GetSkinCount()
  return #self.data.SkinInfo
end

function ARMotionCaptureModel:GetSkinByIndex(index)
  return self.data.SkinInfo[index]
end

function ARMotionCaptureModel:SetRecordTime(t)
  self.data.RecordTime = t
end

function ARMotionCaptureModel:GetRecordTime()
  return self.data.RecordTime
end

function ARMotionCaptureModel:SetPauseTime(t)
  self.data.PauseTime = t
end

function ARMotionCaptureModel:GetPauseTime()
  return self.data.PauseTime
end

function ARMotionCaptureModel:setActorBody(actorBody)
  self.data.body = actorBody
end

function ARMotionCaptureModel:getActorBody()
  return self.data.body
end

function ARMotionCaptureModel:SetCurSkinID(skinId)
  if self.data.SkinID == skinId then
    self.data.SkinID = 0
  else
    self.data.SkinID = skinId
  end
end

function ARMotionCaptureModel:GetCurSkinID()
  return self.data.SkinID
end

function ARMotionCaptureModel:isUnderGuidance()
  return self.data.underGuidance
end

function ARMotionCaptureModel:getGuideIndex()
  return self.GuideIndex
end

function ARMotionCaptureModel:setAnimTypeIndex(index)
  self.data.curAnimTypeIndex = index or self.define.animTypeDefault
end

function ARMotionCaptureModel:getAnimTypeIndex()
  return self.data.curAnimTypeIndex
end

function ARMotionCaptureModel:statisticsCaptureTime()
  local startTime = self.data.CaptureStartTime
  if startTime then
    local t = os.time() - startTime
    statisticsGameEventNew(50012, t)
    self.data.CaptureStartTime = nil
  end
end

function ARMotionCaptureModel:onDelayCaptureSwitch()
  local delay = getkv("DelayCaptureState") or false
  delay = not delay
  setkv("DelayCaptureState", delay)
  return delay
end

function ARMotionCaptureModel:onGuideNext()
  local print = Android:Localize(Android.SITUATION.AR_MOTION_CAPTURE)
  local szKeyName = self:getGuideSettingKeyName()
  local needGuidance
  if self.data.underGuidance then
    needGuidance = true
  else
    needGuidance = getkv(szKeyName)
    if needGuidance == nil then
      needGuidance = true or needGuidance
    end
  end
  if not needGuidance then
    setkv(szKeyName, false)
    self.data.underGuidance = false
    return false
  end
  local guideIndex = self.GuideIndex
  guideIndex = guideIndex + 1
  if guideIndex == 1 and not self.data.loadGuideMotion then
    self.data.loadGuideMotion = true
    AbsAREngine:loadCustomMotion(self.define.TEST_CUSTOM_MOTION_FILE_PATH, self.define.TEST_CUSTOM_MOTION_UIN)
  end
  local maxGuidancePage = self:getMaxGuidancePage()
  if guideIndex > maxGuidancePage then
    setkv(szKeyName, false)
    self.data.underGuidance = false
    return false
  end
  self.GuideIndex = guideIndex
  self.data.underGuidance = true
  return true
end

function ARMotionCaptureModel:onGuidanceSkip()
  local szKeyName = self:getGuideSettingKeyName()
  setkv(szKeyName, false)
  self.data.underGuidance = false
end

function ARMotionCaptureModel:Refresh()
end

function ARMotionCaptureModel:isPlayingPreview()
  return false
end

function ARMotionCaptureModel:isSomebodyThere()
  return false
end

function ARMotionCaptureModel:onBodyCapture()
end

function ARMotionCaptureModel:onBodyLost()
end

function ARMotionCaptureModel:onRecordFinish()
end

function ARMotionCaptureModel:onPreviewFinish()
end

function ARMotionCaptureModel:startRecording()
end

function ARMotionCaptureModel:startPlayingPreviewData()
end
