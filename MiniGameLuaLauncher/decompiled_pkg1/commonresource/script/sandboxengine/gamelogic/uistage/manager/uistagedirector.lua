local UIStageDirector = SandboxClass:Class("UIStageDirector")

function UIStageDirector:constructor()
  UIStageDirector.m_stageList = {}
  UIStageDirector.m_newStageOpenWay = UIStageOpenWay.UI_STAGE_OPEN_WAY_REPLACE
  UIStageDirector.m_newStage = nil
  UIStageDirector.m_newStageLoadingStyle = UILoadingStyle.UI_LOADING_STYLE_NO
  UIStageCustomEventMgr:RegisterEvent("FrameUpdate", self)
end

function UIStageDirector:destructor()
  UIStageCustomEventMgr:UnregisterAllEventOf(self)
  while #self.m_stageList > 0 do
    self:popupStage(false)
  end
end

function UIStageDirector:onFrameUpdate(deltaTime)
  if self.m_newStage then
    local result = self.m_newStage:updateLoad()
    if result == UIStageLoadResult.UI_STAGE_LOAD_ERROR then
      self.m_newStage:onExit()
      self.m_newStage = nil
      self:activeTopStage()
      UIStageLoading:HideStageLoading(self.m_newStageLoadingStyle)
      return
    end
    if result == UIStageLoadResult.UI_STAGE_LOAD_CONTINUE then
      local progress = self.m_newStage:getLoadProgress()
      UIStageLoading:UpdateStageLoading(progress, self.m_newStageLoadingStyle)
      return
    end
    UIStageLoading:HideStageLoading(self.m_newStageLoadingStyle)
    if self.m_newStageOpenWay == UIStageOpenWay.UI_STAGE_OPEN_WAY_REPLACE then
      self:popupStage(false)
    elseif self.m_newStageOpenWay == UIStageOpenWay.UI_STAGE_OPEN_WAY_CLEAR then
      while #self.m_stageList > 0 do
        self:popupStage(false)
      end
    end
    table.insert(self.m_stageList, self.m_newStage)
    self.m_newStage.m_nState = UIStageState.UI_STAGE_STATE_ACTIVE
    local tempStage = self.m_newStage
    self.m_newStage = nil
    tempStage:onActive()
  end
end

function UIStageDirector:openStage(stageName, customParams, openWay, uiParam, pauseOthers, loadingStyle)
  if self.m_newStage then
    return
  end
  local topStage = self:getTopStage()
  if topStage then
    MiniLog("openStageopenStageA=", topStage.m_strName)
  end
  if topStage and topStage.m_strName == stageName then
    topStage:onInit(customParams)
    topStage:ShowUI()
    MiniLog("openStageopenStageB=", stageName)
    return
  end
  self.m_newStage = UIStageGetNewStage(stageName)
  if self.m_newStage then
    self.m_newStage.m_bPauseOthers = pauseOthers or false
    self.m_newStage.m_strName = stageName
    self.m_newStage.m_uiParam = uiParam
    self.m_newStage.m_nState = UIStageState.UI_STAGE_STATE_PAUSE
    self.m_newStage:onInit(customParams)
  else
    return
  end
  if self.m_newStage.m_bPauseOthers then
    self:pauseAllStage()
  end
  self.m_newStageOpenWay = openWay or UIStageOpenWay.UI_STAGE_OPEN_WAY_PUSH
  self.m_newStageLoadingStyle = loadingStyle or UILoadingStyle.UI_LOADING_STYLE_NO
  if self.m_newStageLoadingStyle == UILoadingStyle.UI_LOADING_STYLE_NO then
    self:onFrameUpdate()
  else
    UIStageLoading:ShowStageLoading(self.m_newStageLoadingStyle)
  end
end

function UIStageDirector:closeStage(stageName)
  local ntop = #self.m_stageList
  for i = ntop, 1, -1 do
    local stage = self.m_stageList[i]
    if stage.m_strName == stageName then
      stage:onExit()
      stage:delete()
      table.remove(self.m_stageList, i)
      break
    end
  end
end

function UIStageDirector:popupStage(activeTopStage)
  local ntop = #self.m_stageList
  if 0 < ntop then
    local stage = self.m_stageList[ntop]
    stage:onExit()
    stage:delete()
    table.remove(self.m_stageList, ntop)
  end
  if activeTopStage == true then
    self:activeTopStage()
  end
end

function UIStageDirector:activeTopStage()
  local ntop = #self.m_stageList
  while 0 < ntop do
    local stage = self.m_stageList[ntop]
    if stage.m_nState == UIStageState.UI_STAGE_STATE_PAUSE then
      stage.m_nState = UIStageState.UI_STAGE_STATE_ACTIVE
      stage:onResume()
    end
    if stage.m_bPauseOthers then
      break
    end
    ntop = ntop - 1
  end
end

function UIStageDirector:pauseAllStage()
  local ntop = #self.m_stageList
  while 0 < ntop do
    local stage = self.m_stageList[ntop]
    if stage.m_nState == UIStageState.UI_STAGE_STATE_ACTIVE then
      stage.m_nState = UIStageState.UI_STAGE_STATE_PAUSE
      stage:onPause()
    end
    ntop = ntop - 1
  end
end

function UIStageDirector:getTopStage()
  local ntop = #self.m_stageList
  if 0 < ntop then
    return self.m_stageList[ntop]
  end
  return nil
end

_G.UIStageDirector = UIStageDirector:new()
