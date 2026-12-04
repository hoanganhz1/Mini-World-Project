local HWAREngineDebugView = {
  m_aBoneNames = {
    "\229\164\180",
    "\233\162\136\233\131\168",
    "\229\143\179\232\130\169",
    "\229\143\179\232\130\152",
    "\229\143\179\230\137\139\232\133\149",
    "\229\183\166\232\130\169",
    "\229\183\166\232\130\152",
    "\229\183\166\230\137\139\232\133\149",
    "\229\143\179\233\171\139\229\133\179\232\138\130",
    "\229\143\179\232\134\157",
    "\229\143\179\232\132\154\232\133\149",
    "\229\183\166\233\171\139\229\133\179\232\138\130",
    "\229\183\166\232\134\157\231\155\150",
    "\229\183\166\232\132\154\232\133\149",
    "\232\186\171\228\189\147\228\184\173\229\191\131\231\130\185",
    "\229\143\179\232\128\179",
    "\229\143\179\231\156\188",
    "\233\188\187",
    "\229\183\166\231\156\188",
    "\229\183\166\232\128\179",
    "\232\132\138\230\164\142",
    "\229\143\179\232\132\154\229\176\150",
    "\229\183\166\232\132\154\229\176\150"
  },
  DEMO_FILENAME = "20200618_195242"
}
_G.HWAREngineDebugView = HWAREngineDebugView
ClassesCache:insertSuperClass(HWAREngineDebugView, AbsAREngineDebugView)

function HWAREngineDebugView:onGameEvent(szGameEvent)
  local ge = GameEventQue:getCurEvent()
  if szGameEvent == "GE_SHOW_AR_SKELETON_DATA" then
    local skeletonData = ge.body.arSkeletonPointInfo
    self:displayData(skeletonData.index, skeletonData.value)
  elseif self:superOnGameEvent(szGameEvent) then
  else
    return false
  end
  return true
end

function HWAREngineDebugView:onClick(szUIName)
  if szUIName == "ARTestFrameHWDebugFrameSwitchDataTypeBtn" then
    AbsAREngine:switchDataShowingPositionFlag()
  else
    return false
  end
  return true
end

function HWAREngineDebugView:displayData(index, data)
  local boneCount = self:getBoneCount()
  local sdkDataTypeCount = self:getSdkDataTypeCount()
  if index <= 0 or index > boneCount * sdkDataTypeCount then
    return
  end
  local ui = self.m_clsDataLayoutManager:get(index)
  if not ui then
    return
  end
  if not self:isShown() then
    return
  end
  if type(data) == "number" then
    if data < 10 and -10 < data then
      data = string.format("%.3f", data)
    end
  else
    data = tostring(data)
  end
  ui:SetText(data)
end

function HWAREngineDebugView:getSwitchDataTypeButton()
  return getglobal("ARTestFrameHWDebugFrameSwitchDataTypeBtn")
end

function HWAREngineDebugView:getSdkDataTypeCount()
  return 5
end

function HWAREngineDebugView:initDebugData()
  local AbsAREngine = _G.AbsAREngine
  AbsAREngine:setUseWorldCenter(false)
  ARInterface:setShowDebugDrawing(false)
  AbsAREngine:setUseSDKPointsFitting(true)
  AbsAREngine:setSDKPointsFittingCount(20)
  AbsAREngine:setSDKPointsFittingMaxRMSE(0.25)
  ARInterface:setMaxGradientBottom(1)
  ARInterface:setShowSpecialBg(true)
  ARInterface:setShowDebugDrawing(true)
end
