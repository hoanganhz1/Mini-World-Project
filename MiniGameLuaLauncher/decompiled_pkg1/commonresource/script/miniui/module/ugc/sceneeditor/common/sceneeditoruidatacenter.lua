local SceneEditorUIDataCenter = Class("SceneEditorUIDataCenter")
local instance

function SceneEditorUIDataCenter:GetInst()
  if instance == nil then
    instance = ClassList.SceneEditorUIDataCenter.instance()
  end
  return instance
end

function SceneEditorUIDataCenter:Init()
  self._curProject = nil
  self._curNodeId = nil
  self._keyCodeDown = {}
  self._keycodeCallBack = {}
  self._keyboardEventKeyIdx = 1
  self._anyKeycodeCallBack = {}
  self._anyKeyboardEventIdx = 1
  self.data = {}
  self.data.tabId = SceneEditorUIDef.MAIN_TAB.TYPE_RES
  self.data.toolType = SceneEditorUIDef.FUNCTION_BTN.BUILD
  self.data.tabDisable = false
  self.data.SelectAreaFillID = 667
  self.data.currentSceneID = 0
  self.data.currentSceneTime = 0
  self.data.inPlayView = false
  self.data.curGameType = SceneEditorUIDef.GAME_TYPE.CREATE
  self.data.toolTypeBeforeEditorPrefab = nil
  self.data.showResourceBagAfterEditorPrefab = nil
end

function SceneEditorUIDataCenter:ClearUp()
  self:Init()
end

function SceneEditorUIDataCenter:SetProject(project)
  print("SceneEditorUIDataCenter:SetProject", project)
  self._curProject = project
end

function SceneEditorUIDataCenter:GetProject(project)
  return self._curProject
end

function SceneEditorUIDataCenter:GetCurNode()
  return self._curNodeId and self._curProject:FindNode(self._curNodeId)
end

function SceneEditorUIDataCenter:SetCurNodeId(nodeId)
  self._curNodeId = nodeId
end

function SceneEditorUIDataCenter:GetCurNodeId()
  return self._curNodeId
end

function SceneEditorUIDataCenter:GetRootNode()
  if self._curProject then
    return self._curProject:GetRoot()
  end
end

function SceneEditorUIDataCenter:SaveProject()
  if self._curProject then
    GetInst("SceneEditorProjectManager"):SaveProject(self._curProject)
  end
end

function SceneEditorUIDataCenter:KeyCodeEvent(keyCode, isDown)
  self._keyCodeDown[keyCode] = isDown
  if self:CallKeyboardEvent(keyCode, isDown) then
    return true
  end
  return self:CallKeyboardEvent(keyCode, isDown, 10000)
end

function SceneEditorUIDataCenter:GetKeyCodeDown(keyCode)
  return self._keyCodeDown[keyCode]
end

function SceneEditorUIDataCenter:GenKeyboardEventKey()
  self._keyboardEventKeyIdx = self._keyboardEventKeyIdx + 1
  return self._keyboardEventKeyIdx
end

function SceneEditorUIDataCenter:RegKeyboardEvents(keyCodes, callBack, priority, param)
  local key = self:GenKeyboardEventKey()
  if keyCodes == nil then
    self:__RegKeyboard(10000, callBack, priority, param, key)
  elseif type(keyCodes) == "table" then
    for _, keycode in ipairs(keyCodes) do
      self:__RegKeyboard(keycode, callBack, priority, param, key)
    end
  end
  return key
end

function SceneEditorUIDataCenter:__RegKeyboard(keyCode, callBack, priority, param, key)
  if not keyCode then
    print("keyCode is nil")
    return
  end
  self._keycodeCallBack[keyCode] = self._keycodeCallBack[keyCode] or {}
  local num = #self._keycodeCallBack[keyCode]
  local newPriority = priority ~= nil and priority or (num + 1) * 10000
  table.insert(self._keycodeCallBack[keyCode], {
    priority = newPriority,
    callBack = callBack,
    param = param,
    key = key
  })
  table.sort(self._keycodeCallBack[keyCode], function(a, b)
    return a.priority > b.priority
  end)
end

function SceneEditorUIDataCenter:CallKeyboardEvent(keyCode, isDown, tmpKeyCode)
  local eventList = self._keycodeCallBack[tmpKeyCode or keyCode] or {}
  for _, val in ipairs(eventList) do
    if val.callBack and val.callBack(keyCode, isDown, val.param) then
      return true
    end
  end
  return false
end

function SceneEditorUIDataCenter:unRegKeyboradEvent(key)
  for keyCode, list in pairs(self._keycodeCallBack) do
    for index = #list, 1, -1 do
      if list[index] and list[index].key == key then
        table.remove(list, index)
      end
    end
  end
end

function SceneEditorUIDataCenter:AutoRegKeyboardEvents(obj, keyCodes, callBack, priority, param)
  local key = self:RegKeyboardEvents(keyCodes, callBack, priority, param)
  if obj then
    GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Exit, function()
      self:unRegKeyboradEvent(key)
    end)
  else
    print("ERROR!!! the obj is nil")
  end
  return key
end

function SceneEditorUIDataCenter:AutoRegAnyKeyboardEvents(obj, callBack, param)
  if not callBack or type(callBack) ~= "function" then
    return
  end
  if not obj then
    MiniLog("ERROR!!! the obj is nil")
    return
  end
  if not self._anyKeycodeCallBack then
    self._anyKeycodeCallBack = {}
  end
  local key = self._anyKeyboardEventIdx + 1
  self._anyKeyboardEventIdx = key
  table.insert(self._anyKeycodeCallBack, {
    callBack = callBack,
    key = key,
    param = param
  })
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Exit, function()
    for index = #self._anyKeycodeCallBack, 1, -1 do
      if self._anyKeycodeCallBack[index] and self._anyKeycodeCallBack[index].key == key then
        table.remove(self._anyKeycodeCallBack, index)
      end
    end
  end)
  return key
end

function SceneEditorUIDataCenter:unRegAnyKeyboradEvent(key)
  for index = #self._anyKeycodeCallBack, 1, -1 do
    if self._anyKeycodeCallBack[index] and self._anyKeycodeCallBack[index].key == key then
      table.remove(self._anyKeycodeCallBack, index)
    end
  end
end

function SceneEditorUIDataCenter:AnyKeyCodeEvent(keyCode, isDown)
  if ClientCurGame and ClientCurGame.isInModifyKey and ClientCurGame:isInModifyKey() then
    return
  end
  if keyCode == 0 then
    return
  end
  for _, info in ipairs(self._anyKeycodeCallBack) do
    if info.callBack then
      info.callBack(keyCode, isDown, info.param)
    end
  end
end

function SceneEditorUIDataCenter:GetMode()
  if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().GetGameType then
    return ClientGameMgr:getCurGame():GetGameType()
  end
  return nil
end

function SceneEditorUIDataCenter:SwitchMode()
  if ClientGameMgr:getCurGame() and ClientGameMgr:getCurGame().GetGameType and ClientGameMgr:getCurGame().SetGameType then
    if ClientGameMgr:getCurGame():GetGameType() == UGCGAMETYPE_BUILD then
      ClientGameMgr:getCurGame():SetGameType(UGCGAMETYPE_HIGH)
    elseif ClientGameMgr:getCurGame():GetGameType() == UGCGAMETYPE_HIGH then
      ClientGameMgr:getCurGame():SetGameType(UGCGAMETYPE_BUILD)
      if self.isNeedReLoadBackpack then
        self.isNeedReLoadBackpack = false
        LoadCreateBackpackDef()
      end
    end
  end
end

function SceneEditorUIDataCenter:SetNeedReLoadBackpack()
  self.isNeedReLoadBackpack = true
end

function SceneEditorUIDataCenter:SetSpecialMode(params)
  self.data.specialModeParams = params
end

function SceneEditorUIDataCenter:GetSpecialModeParams()
  return self.data.specialModeParams
end

function SceneEditorUIDataCenter:GetIsInObjPlaceMode()
  if self.data.specialModeParams then
    return self.data.specialModeParams.mode == SceneEditorUIDef.EDIT_MODE.OBJ_PLACE
  end
  return false
end

function SceneEditorUIDataCenter:GetIsObjSelectMode()
  if self.data.specialModeParams then
    return self.data.specialModeParams.mode == SceneEditorUIDef.EDIT_MODE.OBJ_SELECT
  end
  return false
end

function SceneEditorUIDataCenter:GetIsSceneTreeMode()
  if self.data.specialModeParams then
    return self.data.specialModeParams.mode == SceneEditorUIDef.EDIT_MODE.SCENE_TREE
  end
  return false
end

function SceneEditorUIDataCenter:SetToolType(type)
  self.data.toolType = type
end

function SceneEditorUIDataCenter:GetToolType()
  return self.data.toolType
end

function SceneEditorUIDataCenter:SetTabId(tabId)
  self.data.tabId = tabId
end

function SceneEditorUIDataCenter:GetTabId()
  return self.data.tabId
end

function SceneEditorUIDataCenter:SetTabDisable(taDisable)
  self.data.tabDisable = taDisable
end

function SceneEditorUIDataCenter:GetTabDisable()
  return self.data.tabDisable
end

function SceneEditorUIDataCenter:SetGameType(gameType)
  self.data.curGameType = gameType
end

function SceneEditorUIDataCenter:GetGameType()
  return self.data.curGameType
end

function SceneEditorUIDataCenter:SetInPlayView(flg)
  self.data.inPlayView = flg
end

function SceneEditorUIDataCenter:GetInPlayView()
  return self.data.inPlayView
end

function SceneEditorUIDataCenter:IsVisualEnterHigh()
  if self.data.inPlayView or self.data.specialModeParams then
    return true
  end
  return false
end

function SceneEditorUIDataCenter:SetSelectAreaFillID(fillID)
  self.data.SelectAreaFillID = fillID
end

function SceneEditorUIDataCenter:GetSelectAreaFillID()
  return self.data.SelectAreaFillID
end

function SceneEditorUIDataCenter:SetToolTypeBeforeEditorPrefab(toolType)
  self.data.toolTypeBeforeEditorPrefab = toolType
end

function SceneEditorUIDataCenter:GetToolTypeBeforeEditorPrefab()
  return self.data.toolTypeBeforeEditorPrefab
end

function SceneEditorUIDataCenter:SetShowResourceBagAfterEditorPrefab(showResourceBag)
  self.data.showResourceBagAfterEditorPrefab = showResourceBag
end

function SceneEditorUIDataCenter:GetShowResourceBagAfterEditorPrefab()
  return self.data.showResourceBagAfterEditorPrefab
end

function SceneEditorUIDataCenter:IntoUGCScene(sceneID)
  if self.data.currentSceneID ~= 0 and self.data.currentSceneID ~= sceneID then
    local time = os.time()
    local costTime = time - self.data.currentSceneTime
    local sceneTxt, cardTxt
    if self.data.currentSceneID == 1 then
      sceneTxt = "5005"
      cardTxt = "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE"
    elseif self.data.currentSceneID == 2 then
      sceneTxt = "5006"
      cardTxt = "MINI_ADVANCEDMODEDEVELOP_MAINSCENE"
    elseif self.data.currentSceneID == 3 then
      sceneTxt = "5012"
      cardTxt = "MINI_ADVANCEDMODEDEPLAY_MAINSCENE"
    end
    if sceneTxt and cardTxt then
      local sendData = {}
      sendData.standby1 = math.ceil(costTime * 1000)
      sendData.standby3 = "0"
      local wdesc = AccountManager:getCurWorldDesc()
      if wdesc and wdesc.pwid and 0 < wdesc.pwid then
        sendData.standby3 = "" .. wdesc.pwid
      else
        local worldParam = GetInst("UGCCommon"):GetWorldDescExKeyValue("theMapFromWorldParam")
        if worldParam then
          sendData.standby3 = "" .. worldParam
        end
      end
      sendData.from_scene = getLastRptsID()
      GetInst("UGCCommon"):UGCStandReportEvent(sceneTxt, cardTxt, "-", "mode_exit", sendData)
    end
  end
  if sceneID ~= 0 and self.data.currentSceneID ~= sceneID then
    self.data.currentSceneID = sceneID
    self.data.currentSceneTime = os.time()
    local sceneTxt, cardTxt
    if sceneID == 1 then
      sceneTxt = "5005"
      cardTxt = "MINI_ADVANCEDMODEASSEMBLING_MAINSCENE"
    elseif sceneID == 2 then
      sceneTxt = "5006"
      cardTxt = "MINI_ADVANCEDMODEDEVELOP_MAINSCENE"
    elseif sceneID == 3 then
      sceneTxt = "5012"
      cardTxt = "MINI_ADVANCEDMODEDEPLAY_MAINSCENE"
    end
    if sceneTxt and cardTxt then
      local eventTb = {
        from_scene = getLastRptsID()
      }
      GetInst("UGCCommon"):UGCStandReportEvent(sceneTxt, cardTxt, "-", "mode_enter", eventTb)
    end
  end
end
