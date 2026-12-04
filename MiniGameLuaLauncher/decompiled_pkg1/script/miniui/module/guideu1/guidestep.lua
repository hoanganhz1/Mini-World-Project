local GuideStep = Class("GuideStep")
local Scene_ClassName_Dict = {
  CreateRole = "GuideStepView_CreateRole",
  Lobby = "GuideStepView_Lobby",
  MultiLobby = "GuideStepView_MultiLobby",
  Single = "GuideStepView_Single",
  MoreGame = "GuideStepView_MoreGame",
  SingleCreateWorld = "GuideStepView_Single"
}

local function _DebugGuideLog(...)
  DebugGuideLog("GuideStep", ...)
end

function GuideStep:OnEnterGuide(stepData, condition)
  local cost_time = socket.gettime()
  _DebugGuideLog("[GuideStep:OnEnterGuide]\229\136\157\229\167\139\229\140\150 stepData:", stepData)
  self.stepData = stepData
  local uiResName, uiName
  local resPath = "miniui/miniworld/guideu1"
  local uiName = Scene_ClassName_Dict[stepData.SceneId]
  if not uiName then
    _DebugGuideLog(string.format("create guide failed:uiName is nil,SceneId=%s", tostring(stepData.SceneId)))
    return
  end
  local classInstance = ClassList[uiName]
  if not classInstance then
    _DebugGuideLog(string.format("create guide failed:classInstance is nil,uiName=", tostring(uiName)))
    return
  end
  local template = GetInst("GuideConfig"):GetGuideTemplateDesc(stepData)
  if not template then
    _DebugGuideLog(string.format("create guide failed:template is nil,GuideId=%s", tostring(stepData.GuideId)))
    return
  end
  local commonTemplateDesc = GuideConfigTemplate[stepData.ResType]
  if commonTemplateDesc then
    _DebugGuideLog("commonTemplateDesc=", commonTemplateDesc)
    uiResName = template.uiResName or "GuideMain_Common"
  else
    uiResName = classInstance:CheckUIResName(stepData.SceneId, stepData.ResType)
    if not uiResName then
      _DebugGuideLog(string.format("create guide failed:uiResName is nil,SceneId=%s,ResType=%s", tostring(stepData.GuideId), tostring(stepData.ResType)))
    end
  end
  if uiResName and uiName then
    _DebugGuideLog(string.format("GuideStep:OnEnterGuide uiResName:'%s', uiName:'%s'", tostring(uiResName), tostring(uiName)))
    self.uiName = uiName
    GetInst("MiniUIManager"):AddPackage({resPath})
    GetInst("MiniUIManager"):OpenUI(uiResName, resPath, uiName)
    local ui = self:GetGuideUI()
    local templateType = stepData.ResType
    if not GetInst("GuideConfig"):IsUseOldConfig() and stepData.param.autoappear then
      GetInst("GuideStatus"):SetSceneUIStatusOfList(stepData.param.autoappear)
      if stepData.SceneId == EGuideScene.Lobby then
        CallGuideStateEventFunc(GuideStateEvent.AppearLobby_Func, stepData)
        if stepData.param and stepData.param.unlocktab then
          GetInst("GuideStatus"):SetUnlockMultiTab(stepData.param.unlocktab)
        end
      elseif stepData.SceneId == EGuideScene.MultiLobby then
        CallGuideStateEventFunc(GuideStateEvent.AppearMultiLobby_Func, stepData)
      end
    end
    if stepData.OnEnterEvent then
      _DebugGuideLog("onEnterEvent\230\150\185\230\179\149-\228\187\142stepData\232\142\183\229\143\150=", stepData.OnEnterEvent)
      CallGuideStateEventFunc(stepData.OnEnterEvent, stepData)
    elseif template and template.onEnterEvent then
      _DebugGuideLog("onEnterEvent\230\150\185\230\179\149-\228\187\142\230\168\161\230\157\191\232\142\183\229\143\150=", template.onEnterEvent)
      CallGuideStateEventFunc(template.onEnterEvent, stepData)
    end
    ui.uiResName = uiResName
    local tb = {}
    tb.standby1 = stepData.meta.type
    if stepData.param and stepData.param.componentStyleDict then
      if stepData.param.componentStyleDict.Skip and stepData.param.componentStyleDict.Skip.skiptype then
        tb.standby3 = 2
      elseif stepData.param.componentStyleDict.ClickArea and stepData.param.componentStyleDict.ClickArea.isforce == 2 then
        tb.standby3 = 1
      else
        tb.standby3 = 0
      end
    end
    tb.standby2 = stepData.stepIndex
    GetInst("GuideReport"):ReportData("-", "view", tb)
    ui:OnEnterGuideView(self, stepData, template)
    self.compentList = self:CreateComponent(ui, stepData)
    self.template = template
    ui:SetComponentList(self.compentList)
    GetInst("GuideStatus"):SetCurGuideStepData(stepData)
  else
    _DebugGuideLog("\233\148\153\232\175\175\239\188\140\230\137\190\228\184\141\229\136\176\229\175\185\229\186\148\231\154\132\229\188\149\229\175\188\231\177\187")
  end
  _DebugGuideLog("[GuideStep:OnEnterGuide]\229\136\157\229\167\139\229\140\150\229\174\140\230\136\144 \229\188\149\229\175\188\232\128\151\230\151\182 cost_time=", socket.gettime() - cost_time, ",GuideId=", stepData.GuideId)
end

function GuideStep:UpdateDisplay(isShow, isForce)
  if not isForce and self.never_change then
    return
  end
  self.never_change = isForce
  if isShow then
    self:ShowGuideUI()
  else
    self:HideGuideUI()
  end
end

function GuideStep:Skip()
  GetInst("MiniUIGuideMgr"):SkipGuideStep(self.stepData, nil)
end

function GuideStep:Finish()
  GetInst("MiniUIGuideMgr"):FinishGuideStep(self.stepData, nil)
end

function GuideStep:Destroy()
  _DebugGuideLog("\233\148\128\230\175\129[GuideStep:Destroy]uiName:", self.uiName, gDebugTraceback())
  if self:GetGuideUI() then
    GetInst("MiniUIManager"):CloseUI(self.uiName)
  end
end

function GuideStep:GetGuideUI()
  local ui = GetInst("MiniUIManager"):GetUI(self.uiName)
  return ui
end

function GuideStep:HideGuideUI()
  GetInst("MiniUIManager"):HideUI(self.uiName)
end

function GuideStep:ShowGuideUI()
  GetInst("MiniUIManager"):ShowUI(self.uiName)
end

function GuideStep:OnExitGuide(isSkip, isSkipExitEvent)
  local stepData = self.stepData or self.cacheData.stepData
  isSkipExitEvent = isSkipExitEvent or false
  local ui = self:GetGuideUI()
  if ui then
    if isSkip then
      for k, v in pairs(ui:GetComponentList() or {}) do
        if v.OnSkip then
          v:OnSkip()
        end
      end
      if ui.OnSkip then
        ui:OnSkip()
      end
    else
      for k, v in pairs(ui:GetComponentList() or {}) do
        if v.OnFinish then
          v:OnFinish()
        end
      end
      if ui.OnFinish then
        ui:OnFinish()
      end
    end
    for k, v in pairs(ui:GetComponentList() or {}) do
      if v.OnExitGuide then
        v:OnExitGuide()
      end
    end
    if ui.OnExitGuide then
      ui:OnExitGuide()
    end
    self.compentList = {}
  elseif self.compentList then
    for k, v in pairs(self.compentList) do
      if isSkip then
        if v.OnSkip then
          v:OnSkip()
        end
      elseif v.OnFinish then
        v:OnFinish()
      end
    end
    self.compentList = {}
  end
  if isSkip then
    local tb = {}
    tb.standby1 = stepData.meta.type
    if stepData.param and stepData.param.componentStyleDict then
      if stepData.param.componentStyleDict.Skip and stepData.param.componentStyleDict.Skip.skiptype then
        tb.standby3 = 1
      elseif stepData.param.componentStyleDict.ClickArea and stepData.param.componentStyleDict.ClickArea.isforce == 2 then
        tb.standby3 = 2
      else
        tb.standby3 = 0
      end
    end
    local guideReport = GetInst("GuideReport")
    tb.standby2 = stepData.stepIndex
    guideReport:ReportData("SkipGuide", "active", tb)
  else
    local tb = {}
    tb.standby1 = stepData.meta.type
    tb.standby2 = stepData.stepIndex
    GetInst("GuideReport"):ReportData("FinishGuide", "active", tb)
  end
  self:HideGuideUI()
  local onExitEvent
  if stepData.OnExitEvent then
    onExitEvent = stepData.OnExitEvent
  elseif self.template and self.template.onExitEvent then
    onExitEvent = self.template.onExitEvent
  end
  if not isSkipExitEvent and onExitEvent and onExitEvent ~= GuideStateEventFunc.FinishStep_Func then
    CallGuideStateEventFunc(onExitEvent, stepData)
  else
  end
  if self.finishCallback then
    self.finishCallback(isSkip, stepData)
  end
end

function GuideStep:GetComponentAttachNodeList(container, stepData, templateCfg)
  local componentAttachNodeList = {}
  for i, v in ipairs(templateCfg.cfg) do
    table.insert(componentAttachNodeList, container:GetRoot():getChildByPath(v))
  end
  local componentAttachNodeDict = {}
  if templateCfg.cfgDict then
    for k, v in pairs(templateCfg.cfgDict) do
      componentAttachNodeDict[k] = container:GetRoot():getChildByPath(v)
    end
  end
  return componentAttachNodeList, componentAttachNodeDict
end

function GuideStep:CreateComponent(container, stepData)
  local cost_time = socket.gettime()
  local componentAttachNodeList, componentAttachNodeDict = self:GetComponentAttachNodeList(container, stepData, container.viewCfg)
  if not stepData.Content then
  end
  local subviewList = {}
  local DONT_CREATE_COMPONENT = "DONT_CREATE_COMPONENT"
  local remoteStyleDict = stepData.param.componentStyleDict
  local stepStyleDict = stepData.ComponentStyleDict
  local componentStyleCfg, componentName
  local isUseDefault = true
  local viewNode, componentNode, originType
  local isValid = true
  local componentStyleType = 0
  for i, v in ipairs(deep_copy_table(stepData.Content)) do
    componentStyleCfg = nil
    componentName = nil
    isUseDefault = true
    viewNode = nil
    componentNode = nil
    originType = nil
    isValid = true
    v.rect = nil
    v.textId = nil
    if stepData.ComponentEventDict and stepData.ComponentEventDict[v.type] then
      v.clickEvent = stepData.ComponentEventDict[v.type]
      v.isForce = 1
    end
    if GetInst("GuideConfig"):IsUseOldConfig() then
      if v.type == EGuideU1.Skip then
        originType = v.type
        v.type = DONT_CREATE_COMPONENT
        isValid = false
      elseif v.type == EGuideU1.Bubble then
        if stepData.param then
          if stepData.param.display_type and stepData.param.display_type == 1 then
            originType = v.type
            v.type = DONT_CREATE_COMPONENT
            isValid = false
          elseif not stepData.param.text or "" == stepData.param.text then
            originType = v.type
            v.type = DONT_CREATE_COMPONENT
            isValid = false
          end
        end
      elseif v.type == EGuideU1.Finger and stepData.param and stepData.param.show_finger_idx and stepData.param.show_finger_idx == 1 then
        originType = v.type
        v.type = DONT_CREATE_COMPONENT
        isValid = false
      end
    end
    if remoteStyleDict and type(remoteStyleDict) == "table" then
      componentStyleCfg = remoteStyleDict[v.type]
    end
    if stepStyleDict and type(stepStyleDict) == "table" then
      if not componentStyleCfg then
        componentStyleCfg = stepStyleDict[v.type]
      else
        local stepCfg = stepStyleDict[v.type]
        if stepCfg then
          for k2, v2 in pairs(stepCfg) do
            if not componentStyleCfg[k2] then
              componentStyleCfg[k2] = v2
            end
          end
        end
      end
    end
    if componentStyleCfg and type(componentStyleCfg) == "table" then
      if componentStyleCfg.status and componentStyleCfg.status == 2 then
        originType = v.type
        v.type = DONT_CREATE_COMPONENT
        isValid = false
      elseif componentStyleCfg.Status and componentStyleCfg.Status == 2 then
        originType = v.type
        v.type = DONT_CREATE_COMPONENT
        isValid = false
      else
        v.rect = componentStyleCfg.rect
        v.textId = componentStyleCfg.textId
      end
      v.forceStatus = componentStyleCfg.isforce or componentStyleCfg.IsForce or 2
      v.fadeoutStatus = componentStyleCfg.isfadeout or componentStyleCfg.IsFadeout or 2
      v.clickFinishStatus = componentStyleCfg.isclickfinish or componentStyleCfg.IsClickFinish or 2
      v.clickPassStatus = componentStyleCfg.isclickpass or componentStyleCfg.IsClickPass or 1
      v.skipStatus = componentStyleCfg.skiptype or componentStyleCfg.SkipType or "skipstep"
      if not v.clickEvent or v.clickFinishStatus == 1 then
        v.clickEvent = GuideStateEvent.FinishStep_Func
      end
    end
    if not isValid and originType then
      local invalidNode = componentAttachNodeDict[originType]
      if invalidNode then
        _DebugGuideLog("\230\173\165\233\170\164\233\133\141\231\189\174-\232\138\130\231\130\185\229\186\159\229\188\131 type=", originType, ",\233\154\144\232\151\143\229\185\182\232\167\166\230\145\184\230\151\160\230\149\136")
        invalidNode:setVisible(false)
        invalidNode:setTouchable(false)
        invalidNode:setClickPass(true)
        if originType == EGuideU1.ClickArea and container.uiResName == "GuideMain_Common_Mask" then
          local maskNode = container.rootNode:getChildByPath("GuideStep_100")
          if maskNode then
            maskNode:setVisible(false)
          end
        end
      end
    end
    if v.type == EGuideU1.Finger then
      componentNode = ClassList.GuideComponent_Finger.instance()
    elseif v.type == EGuideU1.PopupDialog then
      componentNode = ClassList.GuideComponent_PopupDialog.instance()
    elseif v.type == EGuideU1.MapTypePopupDialog then
      componentNode = ClassList.GuideComponent_MapType_PopupDialog.instance()
    elseif v.type == EGuideU1.Bubble then
      componentNode = ClassList.GuideComponent_Bubble.instance()
    elseif v.type == EGuideU1.ClickArea then
      componentNode = ClassList.GuideComponent_ClickArea.instance()
    elseif v.type == EGuideU1.Mask then
      componentNode = ClassList.GuideComponent_ClickMask.instance()
    elseif v.type == EGuideU1.Talk then
      componentNode = ClassList.GuideComponent_Talk.instance()
    elseif v.type == EGuideU1.DeepLink then
      GetInst("jumpMgr"):_toFastJionPage(stepData.param)
    elseif v.type == EGuideU1.Dialog then
      componentNode = ClassList.GuideComponent_Dialog.instance()
    elseif v.type == EGuideU1.Unlock then
      componentNode = ClassList.GuideComponent_Unlock.instance()
    elseif v.type == EGuideU1.DownLoadTips then
      componentNode = ClassList.GuideComponent_DownloadTip.instance()
    elseif v.type == EGuideU1.Skip then
      componentNode = ClassList.GuideComponent_Skip.instance()
    elseif v.type == DONT_CREATE_COMPONENT then
      componentNode = nil
    end
    if componentNode then
      if not componentAttachNodeList[i] and not componentAttachNodeDict[v.type] then
        if componentStyleCfg and type(componentStyleCfg) == "table" then
          local styleIdx
          if componentStyleCfg.style then
            styleIdx = componentStyleCfg.style
          end
          if not styleIdx and componentStyleCfg.Style then
            styleIdx = componentStyleCfg.Style
          end
          if styleIdx then
            componentName = EGuideComponentStyle[v.type]["Style" .. tostring(styleIdx)]
            if componentName then
              isUseDefault = false
            else
            end
          end
        end
        if isUseDefault and v.componentName then
          componentName = EGuideComponentStyle[v.type][v.componentName]
          if componentName then
            isUseDefault = false
          end
        end
        if isUseDefault then
          componentName = EGuideComponentStyle[v.type].Default
        end
        viewNode = UIPackage:createObject("guideu1", componentName)
        if viewNode then
          viewNode:setName(componentName)
          if v.type == EGuideU1.Dialog or v.type == EGuideU1.Unlock or v.tyep == EGuideU1.Talk or v.type == EGuideU1.MapTypePopupDialog or v.type == EGuideU1.PopupDialog or v.type == EGuideU1.DownLoadTips or v.type == EGuideU1.Mask then
            viewNode:makeFullScreen()
            viewNode:addRelation(container.rootNode, Size_RelationType)
          end
          container.rootNode:addChild(viewNode)
        else
        end
      else
        viewNode = componentAttachNodeDict[v.type] or componentAttachNodeList[i]
      end
      if viewNode then
        viewNode:setSortingOrder(1000 + i)
        componentNode:InitComponent(container, viewNode, v)
        subviewList[v.type] = componentNode
      else
      end
    elseif v.type ~= EGuideU1.DeepLink and v.type ~= DONT_CREATE_COMPONENT then
      _DebugGuideLog(string.format("can not create component type=%s", v.type))
    end
  end
  return subviewList
end

function GuideStep:ReloadGuide(guideKey)
  GetInst("MiniUIGuideMgr"):ReloadGuide(guideKey)
end

function GuideStep:IsInvalidGuideTargetNode()
  if not self.compentList then
    return false
  end
  for k, v in pairs(self.compentList) do
    if v.IsInvalidGuideTargetNode and not v:IsInvalidGuideTargetNode() then
      return true
    end
  end
  return false
end
