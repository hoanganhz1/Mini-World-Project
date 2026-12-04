local UIStageBase = SandboxClass:Class("UIStageBase")

function UIStageBase:constructor()
  self.m_nState = UIStageState.UI_STAGE_STATE_PAUSE
  self.m_bPauseOthers = false
  self.m_nLoadProgress = 100
  self.m_nLoadState = UIStageLoadResult.UI_STAGE_LOAD_FINISH
  self.m_uiParam = {}
  self.m_strName = ""
end

function UIStageBase:destructor()
  self.m_transParams = nil
end

function UIStageBase:onInit(params)
  self.m_transParams = params
end

function UIStageBase:updateLoad()
  return self.m_nLoadState or UIStageLoadResult.UI_STAGE_LOAD_FINISH
end

function UIStageBase:getLoadProgress()
  return self.m_nLoadProgress or 100
end

function UIStageBase:onActive()
  self:ShowUI()
end

function UIStageBase:onPause()
  self:HideUI()
end

function UIStageBase:onResume()
  self:ShowUI()
end

function UIStageBase:onExit()
  self:HideUI()
  self:UnregisterAllEvent()
end

function UIStageBase:onCustomEvent(eventName, context)
end

function UIStageBase:RegisterEvent(eventName)
  UIStageCustomEventMgr:RegisterEvent(eventName, self)
end

function UIStageBase:UnregisterEvent(eventName)
  UIStageCustomEventMgr:UnregisterEvent(eventName, self)
end

function UIStageBase:UnregisterAllEvent()
  UIStageCustomEventMgr:UnregisterAllEventOf(self)
end

function UIStageBase:ShowUI()
  if not self.m_uiParam then
    return
  end
  if self.m_uiParam.ui_type == UIFrameType.UI_FRAME_NORMAL then
    local frame = getglobal(self.m_strName)
    if frame then
      frame:Show()
    end
  elseif self.m_uiParam.ui_type == UIFrameType.UI_FRAME_MVC then
    GetInst("UIManager"):Open(self.m_strName, self.m_transParams)
  elseif self.m_uiParam.ui_type == UIFrameType.UI_FRAME_MINIUI then
    GetInst("MiniUIManager"):OpenUI(self.m_uiParam.ui_node, self.m_uiParam.ui_pkgpath, self.m_strName, self.m_transParams)
  end
end

function UIStageBase:HideUI()
  if not self.m_uiParam then
    return
  end
  if self.m_uiParam.ui_type == UIFrameType.UI_FRAME_NORMAL then
    local frame = getglobal(self.m_strName)
    if frame then
      frame:Hide()
    end
  elseif self.m_uiParam.ui_type == UIFrameType.UI_FRAME_MVC then
    GetInst("UIManager"):Close(self.m_strName)
  elseif self.m_uiParam.ui_type == UIFrameType.UI_FRAME_MINIUI then
    GetInst("MiniUIManager"):CloseUI(self.m_strName)
  end
end
