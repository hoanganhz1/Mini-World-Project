local IOSAREngineDebugView = {
  m_aBoneNames = {
    "neck_2_joint",
    "neck_1_joint",
    "right_arm_joint",
    "right_forearm_joint",
    "right_hand_joint",
    "left_arm_joint",
    "left_forearm_joint",
    "left_hand_joint",
    "right_upLeg_joint",
    "right_leg_joint",
    "right_foot_joint",
    "left_upLeg_joint",
    "left_leg_joint",
    "left_foot_joint",
    "hips_joint",
    "spine_7_joint",
    "spine_2_joint",
    "transform"
  },
  DEMO_FILENAME = "ARjoint11"
}
_G.IOSAREngineDebugView = IOSAREngineDebugView
ClassesCache:insertSuperClass(IOSAREngineDebugView, AbsAREngineDebugView)

function IOSAREngineDebugView:onClick(szUIName)
  if szUIName == "ARTestFrameIOSDebugFrameSwitchDataTypeBtn" then
    AbsAREngine:switchDataShowingPositionFlag()
  else
    return false
  end
  return true
end

function IOSAREngineDebugView:displayData(index, data)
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
    data = string.format("%.5f", data)
  else
    data = tostring(data)
  end
  ui:SetText(data)
end

function IOSAREngineDebugView:getSwitchDataTypeButton()
  return getglobal("ARTestFrameIOSDebugFrameSwitchDataTypeBtn")
end

function IOSAREngineDebugView:getSdkDataTypeCount()
  return 3
end

function IOSAREngineDebugView:initDebugData()
  local AbsAREngine = _G.AbsAREngine
  AbsAREngine:setUseWorldCenter(false)
  AbsAREngine:setUseSDKPointsFitting(true)
  AbsAREngine:setSDKPointsFittingCount(40)
  AbsAREngine:setSDKPointsFittingMaxRMSE(0.25)
end
