local DevUINode = ClassEx("DevUINode", ClassList.UIEditorBaseNode)

function DevUINode:Init(param)
  self:initData(param)
  self:InitUI()
end

function DevUINode:initData(param)
  param = param or {}
  self.param = param
  self.parent = param.parent
  self.data = {}
  self.data.UIRecord = {}
  self.data.closeList = {}
  self.data.hasOpenMouse = {}
  self.data.keyCodeBind = {}
  self.data.keyBindInit = {}
  self.basicWidget = {}
  self:initBasicWidget()
  self.basicOldVisible = nil
  self.devUIVisDatas = {}
  self.isF9Hide = false
end

function DevUINode:InitUI()
  self.rootNode = GComponent:create()
  self.rootNode:makeFullScreen()
  self:registerMsg()
  if self.parent and self.parent.addChild then
    self.parent:addChild(self.rootNode)
  end
  self.rootNode:SetFrameStrata(FS_BACKGROUND)
  self.rootNode:SetFrameLevel(1)
  self.keyDownListener = GetInst("UGCCommon"):RegKeyboardEvents(nil, function(keyCode, isDown, param)
    return self:keyCodeCallBack(keyCode, isDown)
  end)
end

function DevUINode:makeFullBgScreen()
  self.rootNode:makeFullScreen()
end

function DevUINode:clearUp()
  self.data.UIRecord = {}
  self.data.closeList = {}
  DevUIFrameMgr:ReleaseAllFrame()
  self.rootNode:removeChildren()
  self:RefreshWidgetState()
  self.basicOldVisible = nil
  for _, uiid in pairs(self.data.hasOpenMouse) do
    ClientCurGame:setOperateUI(false)
  end
  self.data.hasOpenMouse = {}
  self.data.keyCodeBind = {}
  self.data.keyBindInit = {}
  self.isF9Hide = false
end

function DevUINode:openUIByUiid(uiid, eventTrigger)
  local _view = DevUIFrameMgr:OpenFrame(uiid, eventTrigger)
  if _view then
    if self:getUIViewByUiid(uiid) then
      return true
    end
    _view = tolua.cast(_view, "miniui.GObject")
    if _view then
      _view:makeFullScreen()
      _view:addRelation(self.rootNode, 14)
      _view:addRelation(self.rootNode, 15)
      _view:setPivot(0.5, 0.5)
      self.rootNode:addChild(_view)
      self.data.UIRecord[uiid] = _view
    end
    self:AddEventListener(_view, UIEventType_Exit, function(context)
      self:resetMouse(uiid)
      self.devUIVisDatas[uiid] = nil
    end)
    return true
  end
  return false
end

function DevUINode:selectControllerPage(uiid, stateName, easetype, time)
  if time and easetype and 0 < time and 0 <= easetype then
    DevUIFrameMgr:SelectControllerPageWithTweenByName(uiid, stateName, time, easetype)
  else
    DevUIFrameMgr:SelectControllerPageByName(uiid, stateName)
  end
end

function DevUINode:showUI(uiid)
  local flg = self:openUIByUiid(uiid, true)
  if not flg then
    print("open ui error! :", uiid)
    return
  end
  self:onUIOpen(uiid)
  local uiNode = self:getUIViewByUiid(uiid)
  if not uiNode:isVisible() then
    local parent = uiNode:getParent()
    parent:setChildIndex(uiNode, 10000)
  end
  uiNode:setVisible(true)
  local nodeModel = self.modelMG:getMapModel(uiid)
  if nodeModel then
    if self.basicOldVisible == nil then
      self.basicOldVisible = self:GetCurrentBasicWidgetState()
    end
    if not self.devUIVisDatas[uiid] then
      self.devUIVisDatas[uiid] = {}
    end
    for key, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
      if value < 31 then
        self.devUIVisDatas[uiid][value] = nodeModel:getMainUIVisible(value)
      end
    end
    if not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.OPERATION) then
      self.devUIVisDatas[uiid][UIEditorDef.TREE_ITEM_TYPE.MOUNT] = false
    end
    if not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.MAIN) then
      for key, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
        if value < 31 then
          self.devUIVisDatas[uiid][value] = false
        end
      end
    elseif not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT) then
      local list = {
        MAP = 4,
        SHOP = 5,
        INVITE = 6
      }
      for key, value in pairs(list) do
        if value < 31 then
          self.devUIVisDatas[uiid][value] = false
        end
      end
    elseif not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.STATUS) then
      local list = {
        HPBAR = 12,
        HUNGER = 13,
        BUFF = 14,
        OXYGEN = 15
      }
      for key, value in pairs(list) do
        if value < 31 then
          self.devUIVisDatas[uiid][value] = false
        end
      end
    elseif not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION) then
      local list = {
        MOUNT = 8,
        ROCKER = 16,
        JUMP = 17,
        SNEAK = 18,
        ACTION = 19
      }
      for key, value in pairs(list) do
        if value < 31 then
          self.devUIVisDatas[uiid][value] = false
        end
      end
    elseif not nodeModel:getMainUIVisible(UIEditorDef.TREE_ITEM_TYPE.SCORE) then
      local list = {POINTS = 21, TIME = 22}
      for key, value in pairs(list) do
        if value < 31 then
          self.devUIVisDatas[uiid][value] = false
        end
      end
    end
    self:RefreshWidgetState()
    if nodeModel:getOpenShowMouse() then
      self:resetMouse(uiid)
      ClientCurGame:setOperateUI(true)
      table.insert(self.data.hasOpenMouse, uiid)
    end
    if nodeModel:getOpenOtherCloseMe() then
      table.insert(self.data.closeList, uiid)
    end
    local tab = nodeModel.data.keyBind
    if not self.data.keyBindInit[uiid] and table.num_pairs(tab) > 0 then
      for nodeId, keyCode in pairs(tab) do
        if keyCode < InputKeyCode.SDLK_a then
          keyCode = keyCode + 32
        end
        self.data.keyCodeBind[keyCode] = self.data.keyCodeBind[keyCode] or {}
        local curKeyBind = self.data.keyCodeBind[keyCode]
        table.insert(curKeyBind, {strid = nodeId, uiid = uiid})
      end
      self.data.keyBindInit[uiid] = true
    end
  end
  self:dispatcher(UIEditorMsg.DEVUI_MSG.ui_open, {uiid = uiid})
  print("showUI end:", uiid)
  SwitchSightMode()
end

function DevUINode:keyCodeCallBack(keyCode, isDown)
  if keyCode == InputKeyCode.SDLK_F9 and isDown then
    local flg = self.rootNode:isVisible()
    self.rootNode:setVisible(not flg)
    if flg then
      self.isF9Hide = true
    end
  end
  if keyCode < InputKeyCode.SDLK_a or keyCode > InputKeyCode.SDLK_z then
    return
  end
  local eventType = isDown and 3 or 2
  local stopFlg = false
  for _, value in ipairs(self.data.keyCodeBind[keyCode] or {}) do
    local strId = value.strid
    local uiid = value.uiid
    if self:getIsVisible(uiid) then
      DevUIFrameMgr:OnTriggerEvent(0, eventType, uiid, strId)
      print(" the ui touch the key down event nodeId, keycode:", strId, keyCode)
      stopFlg = true
    end
  end
  if stopFlg then
    return true
  end
end

function DevUINode:hideUI(param)
  local uiid = param
  for tmpUiid, view in pairs(self.data.UIRecord) do
    if tmpUiid == uiid then
      DevUIFrameMgr:CloseFrame(uiid)
      view:setVisible(false)
      self:resetMouse(uiid)
      self.devUIVisDatas[uiid] = nil
      self:RefreshWidgetState()
      SwitchSightMode()
      break
    end
  end
end

function DevUINode:hideAllUI()
  for uiid, view in pairs(self.data.UIRecord) do
    DevUIFrameMgr:CloseFrame(uiid)
    view:setVisible(false)
    self:resetMouse(uiid)
    self.devUIVisDatas = {}
    self:RefreshWidgetState()
  end
end

function DevUINode:closeAllUI()
  for _, view in pairs(self.data.UIRecord) do
    view:removeFromParent()
  end
  self.data.UIRecord = {}
end

function DevUINode:hasShowUI()
  for uiid, view in pairs(self.data.UIRecord) do
    if view:isVisible() then
      return true
    end
  end
end

function DevUINode:getIsVisible(uiid)
  return self.data.UIRecord[uiid] and self.data.UIRecord[uiid]:isVisible()
end

function DevUINode:escBtnClick()
  if self.isF9Hide and not self.rootNode:isVisible() then
    self.rootNode:setVisible(true)
    self.isF9Hide = false
  end
  local len = #self.data.hasOpenMouse
  if 0 < len then
    self:hideUI(self.data.hasOpenMouse[len])
    return true
  end
  return false
end

function DevUINode:getUIViewByUiid(uiid)
  return self.data.UIRecord[uiid]
end

function DevUINode:resetMouse(tUiid)
  for idx, uiid in ipairs(self.data.hasOpenMouse) do
    if tUiid == uiid then
      if ClientCurGame then
        ClientCurGame:setOperateUI(false)
      end
      table.remove(self.data.hasOpenMouse, idx)
      break
    end
  end
end

function DevUINode:onUIOpen(uiid)
  for _, _uiid in ipairs(self.data.closeList) do
    if uiid ~= _uiid then
      self:hideUI(_uiid)
    end
  end
  self.data.closeList = {}
end

function DevUINode:DoMsgHandler()
  local switch = {
    [UIEditorMsg.DEVUI_MSG.toggle_game_model] = function(eventName, param)
      self:clearUp()
    end,
    [UIEditorMsg.DEVUI_MSG.show_dev_ui] = function(eventName, param)
      self:showUI(param.uiid)
    end,
    [UIEditorMsg.DEVUI_MSG.hide_dev_ui] = function(eventName, param)
      self:hideUI(param.uiid)
    end,
    [UIEditorMsg.DEVUI_MSG.hide_all_dev_ui] = function(eventName, param)
      self:hideAllUI()
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_text] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_text", param)
      self:setText(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_texture] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_texture", param)
      self:setTexture(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_size] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_size", param)
      self:setSize(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_fontsize] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_fontsize", param)
      self:setFontSize(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_color] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_color", param)
      self:setColor(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_show] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_show", param)
      param.visible = true
      self:setVisible(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_hide] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_hide", param)
      param.visible = false
      self:setVisible(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_rotate] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_rotate", param)
      self:setRotate(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_alpha] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_alpha", param)
      self:setAlpha(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_position] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_position", param)
      self:setPosition(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_state] = function(eventName, param)
      self:confirmUIOpen(param)
      print("trigger_change_element_state", param)
      self:selectControllerPage(param.uiid, param.pageIndex, param.easetype, param.time)
    end,
    [UIEditorMsg.UIEDITOR_MSG.change_pc_screensize] = function(eventName, param)
      self:makeFullBgScreen()
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_change_element_animate] = function(eventName, param)
      self:confirmUIOpen(param)
      self:setUINodeAnimateByUIid(param)
    end,
    [UIEditorMsg.DEVUI_MSG.trigger_provider_element_animate] = function(eventName, param)
      self:confirmUIOpen(param)
      local loopCount = 0
      if type(param.param.loopCount) == "number" and param.param.loopCount == 1 then
        loopCount = -1
      end
      param.param.loopCount = loopCount
      self:setUINodeAnimate(param.node, param.param)
    end
  }
  return switch
end

function DevUINode:setUINodeAnimateByUIid(param)
  if not param then
    return
  end
  if type(param) ~= "table" then
    return
  end
  if not param.elId then
    return
  end
  local gNode, uiType = self:getNode(param.elId)
  if gNode == nil then
    gNode = self:getUIViewByUiid(param.elId)
  end
  if param.animateId == 40001 and type(gNode.getChildById) == "function" then
    local textfield = gNode:getChildById(gNode.id + "_child")
    if textfield then
      gNode = textfield
    end
  end
  if not gNode then
    return
  end
  self:setUINodeAnimate(gNode, param)
end

function DevUINode:setUINodeAnimate(gNode, param)
  if not gNode then
    return
  end
  if not param then
    return
  end
  if type(param) ~= "table" then
    return
  end
  if type(param.animateId) ~= "number" then
    return
  end
  if type(param.duration) ~= "number" or param.duration < 0 then
    return
  end
  if type(param.loopCount) ~= "number" then
    return
  end
  if type(param.delayTime) ~= "number" or 0 > param.delayTime then
    return
  end
  local gNodeType = tolua.type(gNode)
  local gObject
  if gNodeType ~= "fairygui::GObject" then
    gObject = tolua.cast(gNode, "fairygui::GObject")
  else
    gObject = gNode
  end
  if not gObject then
    return
  end
  local visible = gNode:isVisible()
  local internalVisible = gNode:getInternalVisible()
  if param.animateId == 0 then
    StopGobjUIAnimate(gObject, UIANIMATION_STOP_ALL)
  elseif param.animateId == 1 then
    StopGobjUIAnimate(gObject, UIANIMATION_STOP_OBJ_ALL)
  elseif param.animateId == 10001 then
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    if param.duration == 0 then
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_SHOW, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
  elseif param.animateId == 10002 then
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    if param.duration == 0 then
      return
    end
    local originScaleX = gNode:getScaleX()
    local originScaleY = gNode:getScaleY()
    local endScale = Rainbow.Vector2f()
    endScale.x = originScaleX
    endScale.y = originScaleY
    local startScale = Rainbow.Vector2f()
    startScale.x = originScaleX * 0.5
    startScale.y = originScaleY * 0.5
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_SHOW, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SCALE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, startScale, endScale)
  elseif param.animateId == 10003 then
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    if param.duration == 0 then
      return
    end
    local originScaleX = gNode:getScaleX()
    local originScaleY = gNode:getScaleY()
    local endScale = Rainbow.Vector2f()
    endScale.x = originScaleX
    endScale.y = originScaleY
    local startScale = Rainbow.Vector2f()
    startScale.x = originScaleX * 1.5
    startScale.y = originScaleY * 1.5
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_SHOW, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SCALE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, startScale, endScale)
  elseif param.animateId == 20001 then
    if visible == false or internalVisible == false then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    if param.duration == 0 then
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_HIDE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
  elseif param.animateId == 20002 then
    if visible == false or internalVisible == false then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    if param.duration == 0 then
      return
    end
    local originScaleX = gNode:getScaleX()
    local originScaleY = gNode:getScaleY()
    local endScale = Rainbow.Vector2f()
    endScale.x = originScaleX * 1.5
    endScale.y = originScaleY * 1.5
    local startScale = Rainbow.Vector2f()
    startScale.x = originScaleX
    startScale.y = originScaleY
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_HIDE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SCALE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, startScale, endScale)
  elseif param.animateId == 20003 then
    if visible == false or internalVisible == false then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ALPHA)
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    if param.duration == 0 then
      return
    end
    local originScaleX = gNode:getScaleX()
    local originScaleY = gNode:getScaleY()
    local endScale = Rainbow.Vector2f()
    endScale.x = originScaleX * 0.5
    endScale.y = originScaleY * 0.5
    local startScale = Rainbow.Vector2f()
    startScale.x = originScaleX
    startScale.y = originScaleY
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FADE_HIDE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SCALE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, startScale, endScale)
  elseif param.animateId == 30001 then
    if param.duration == 0 then
      return
    end
    local amplitude = 30
    StopGobjUIAnimate(gObject, UIANIMATION_MOVE)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_TREMBLING, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, amplitude)
  elseif param.animateId == 30002 then
    if param.duration == 0 then
      return
    end
    local jumpingHeight = 50
    StopGobjUIAnimate(gObject, UIANIMATION_MOVE)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_JUMPING, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, jumpingHeight)
  elseif param.animateId == 30003 then
    if param.duration == 0 then
      return
    end
    local heartbeatScale = 0.5
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_HEARTBEAT, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, heartbeatScale)
  elseif param.animateId == 30004 then
    if param.duration == 0 then
      return
    end
    local swayRot = 60
    StopGobjUIAnimate(gObject, UIANIMATION_ROTARTE)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SWAY, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, swayRot)
  elseif param.animateId == 30005 then
    if param.duration == 0 then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ROTARTE)
    local curRot = gNode:getRotation()
    local targetRot = curRot + 360
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_ROTARTE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut, targetRot)
  elseif param.animateId == 30006 then
    if param.duration == 0 then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_SCALE)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FLIP_X, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut)
  elseif param.animateId == 30007 then
    if param.duration == 0 then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_STOP_OBJ_ALL)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FILL_CLOCKWISE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut)
  elseif param.animateId == 30008 then
    if param.duration == 0 then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_STOP_OBJ_ALL)
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_FILL_COUNTERCLOCKWISE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut)
  elseif param.animateId == 30009 then
    if param.duration == 0 then
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_TWINKLE, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut)
  elseif param.animateId == 40001 then
    if param.duration == 0 then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_TYPEWRITER)
    gNode:setCustomData({
      typewriter = param.extra
    })
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_TYPEWRITER, param.duration, param.loopCount, param.delayTime, true, LinearTransformation.QuadInOut)
  elseif param.animateId == 50001 then
    if type(param.endValue) ~= "table" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_MOVE)
    local startPosX = gNode:getX()
    local startPosY = gNode:getY()
    local startPos = Rainbow.Vector2f()
    startPos.x = startPosX
    startPos.y = startPosY
    local endPos = Rainbow.Vector2f()
    if type(param.endValue.x) == "number" then
      endPos.x = param.endValue.x
    else
      endPos.x = startPosX
    end
    if type(param.endValue.y) == "number" then
      endPos.y = param.endValue.y
    else
      endPos.y = startPosY
    end
    if param.duration == 0 then
      gObject:setX(endPos.x)
      gObject:setY(endPos.y)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_MOVE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startPos, endPos)
  elseif param.animateId == 50002 then
    if type(param.endValue) ~= "table" then
      return
    end
    if type(param.endValue.x) ~= "number" or type(param.endValue.y) ~= "number" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_MOVE)
    local startPosX = gNode:getX()
    local startPosY = gNode:getY()
    local startPos = Rainbow.Vector2f()
    startPos.x = startPosX
    startPos.y = startPosY
    local endPos = Rainbow.Vector2f()
    endPos.x = startPosX + param.endValue.x
    endPos.y = startPosY + param.endValue.y
    if param.duration == 0 then
      gNode:setX(endPos.x)
      gNode:setY(endPos.y)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_MOVE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startPos, endPos)
  elseif param.animateId == 50003 then
    if type(param.endValue) ~= "table" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_SIZE)
    local curWidth = gNode:getWidth()
    local curHeight = gNode:getHeight()
    local startSize = Rainbow.Vector2f()
    startSize.x = curWidth
    startSize.y = curHeight
    local endSize = Rainbow.Vector2f()
    if type(param.endValue.w) == "number" then
      endSize.x = param.endValue.w
    else
      endSize.x = curWidth
    end
    if type(param.endValue.h) == "number" then
      endSize.y = param.endValue.h
    else
      endSize.y = curHeight
    end
    if param.duration == 0 then
      gNode:setWidth(endSize.x)
      gNode:setHeight(endSize.y)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SIZE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startSize, endSize)
  elseif param.animateId == 50004 then
    if type(param.endValue) ~= "table" then
      return
    end
    if type(param.endValue.w) ~= "number" or type(param.endValue.h) ~= "number" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_SIZE)
    local startWidth = gNode:getWidth()
    local startHeight = gNode:getHeight()
    local endWidth = startWidth + param.endValue.w
    local endHeight = startHeight + param.endValue.h
    local startSize = Rainbow.Vector2f()
    startSize.x = startWidth
    startSize.y = startHeight
    local endSize = Rainbow.Vector2f()
    endSize.x = endWidth
    endSize.y = endHeight
    if param.duration == 0 then
      gNode:setWidth(endWidth)
      gNode:setHeight(endHeight)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_SIZE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startSize, endSize)
  elseif param.animateId == 50005 then
    if type(param.endValue) ~= "number" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ROTARTE)
    local startRot = gNode:getRotation()
    local endRot = param.endValue
    if param.duration == 0 then
      gNode:setRotation(endRot)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_ROTARTE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startRot, endRot)
  elseif param.animateId == 50006 then
    if type(param.endValue) ~= "number" then
      return
    end
    StopGobjUIAnimate(gObject, UIANIMATION_ROTARTE)
    local startRot = gNode:getRotation()
    local endRot = startRot + param.endValue
    if param.duration == 0 then
      gNode:setRotation(endRot)
      return
    end
    SetGObjUIAnimate(param.elId, gObject, UIANIMATION_ROTARTE, param.duration, param.loopCount, param.delayTime, false, LinearTransformation.QuadInOut, startRot, endRot)
  end
end

function DevUINode:refreshFillAnim(gNode, attrType, data)
  if not gNode then
    return
  end
  local gObj = tolua.cast(gNode, "fairygui::GObject")
  if not gObj then
    return
  end
  if type(gNode.getParent) ~= "function" then
    return
  end
  local parentCom = gNode:getParent()
  if tolua.type(parentCom) ~= "miniui.GComponent" then
    return
  end
  if type(gNode.getUid) ~= "function" then
    return
  end
  local uid = gNode:getUid()
  local fillAnimLoader = parentCom:getChild(uid + "loader_fill_animation")
  if not fillAnimLoader then
    return
  end
  if attrType == 1 then
    if type(visible) ~= "boolean" then
      visible = true
    end
    if not visible then
      StopGobjUIAnimate(gObj, UIANIMATION_FILL_CLOCKWISE)
      StopGobjUIAnimate(gObj, UIANIMATION_FILL_COUNTERCLOCKWISE)
      return
    end
  elseif attrType == 2 then
    if type(data) ~= "number" then
      return
    end
    fillAnimLoader:setCustomData({color = data})
  end
end

function DevUINode:setText(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
      local gContent = self:getContentNode(param.id, gNode)
      if gContent then
        gContent:setText(param.text)
      end
    elseif uiType == UICOMPONENT_BUTTON then
    end
  end
end

function DevUINode:setTexture(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    if uiType == UICOMPONENT_TEXTURE then
      local gContent = self:getContentNode(param.id, gNode)
      if gContent then
        self:analysisTextureId(gContent, param.url)
      end
    elseif uiType == UICOMPONENT_BUTTON then
      self:analysisTextureId(gNode:getChild("icon"), param.url)
    end
  end
end

function DevUINode:analysisTextureId(gloader, strId)
  if strId and strId ~= "" then
    local id = tonumber(strId)
    if id then
      local type = math.floor(id / 1000000)
      if type == DEVUI_ICONRES_TYPE_ICONBANK then
        id = id % 1000000
        local def = DefMgr:getBuffDef(id)
        if def and def.Status.IconID then
          id = type * 1000000 + def.Status.IconID
        else
          return
        end
      end
      print("strid:", strId)
      GetInst("UIEditorPicSelectorMgr"):setCellIconById(id, gloader)
    else
      local _, _, sType, sId = string.find(strId, "(%w+)_([%w-_]+)")
      print("sType, sId", sType, sId)
      tolua.cast(gloader, "miniui.GLoader"):setCustomData(sId)
      if tonumber(sType) == DEVUI_ICONRES_TYPE_CUSTOMPIC then
        GetInst("ResourceDataManager"):SetGloaderIconCustomPic(gloader, sId)
      else
        MiniuiSetRoleIcon(gloader, sId, sType)
      end
    end
  end
end

function DevUINode:getAvatorById(id)
  if not id then
    return
  end
  local icount = ChangeModelManager and ChangeModelManager:getAvatorCount() or ResourceCenter:getMapAcatorCount()
  for i = 1, icount do
    local json = ChangeModelManager and ChangeModelManager:getAvatorData(i - 1) or ResourceCenter:getAvatorData(i - 1)
    if json ~= "" then
      local data = json2table(json)
      if data.id == id then
        return data
      end
    end
  end
end

function DevUINode:setSize(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode and param.width and param.height then
    gNode:setSize(param.width, param.height)
    local gContent = self:getContentNode(param.id, gNode)
    if gContent then
      gContent:setSize(param.width, param.height)
    end
  end
end

function DevUINode:setFontSize(param)
  local gNode, uiType = self:getNode(param.id)
  local fontSize = param.fontSize
  if gNode and fontSize then
    fontSize = 400 < fontSize and 400 or fontSize
    if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_INPUT then
      local gContent = self:getContentNode(param.id, gNode)
      if gContent then
        gContent:setFontSize(fontSize)
      end
    elseif uiType == UICOMPONENT_BUTTON then
      gNode:setTitleFontSize(fontSize)
    end
  end
end

function DevUINode:setColor(param)
  local color = param.color
  local colorStr = ""
  if type(color) == "number" then
    colorStr = string.format("%x", color)
  elseif type(color) == "string" then
    if string.sub(color, 1, 2) == "0x" or string.sub(color, 1, 2) == "0X" then
      colorStr = string.sub(color, 3)
    else
      colorStr = color
    end
  else
    return
  end
  local lackLen = 6 - string.len(colorStr)
  if 0 < lackLen then
    for i = 1, lackLen do
      colorStr = "0" .. colorStr
    end
  else
    colorStr = string.sub(colorStr, 1, 6)
  end
  color = tonumber(colorStr, 16) or 0
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    if uiType == UICOMPONENT_LABEL or uiType == UICOMPONENT_TEXTURE or uiType == UICOMPONENT_INPUT then
      local gContent = self:getContentNode(param.id, gNode)
      if gContent and gContent.setProp then
        gContent:setProp(2, color)
      end
      if uiType == UICOMPONENT_INPUT then
        local curText = gContent:getText()
        gContent:setText("")
        gContent:setText(curText)
      end
    elseif uiType == UICOMPONENT_BUTTON then
      local icon = tolua.cast(gNode:getChild("icon"), "miniui.GLoader")
      if icon and icon.setProp then
        icon:setProp(2, color)
      end
    end
    self:refreshFillAnim(gNode, 2, color)
  end
end

function DevUINode:setVisible(param)
  local pDevNode = GetInst("UIEditorModelManager"):FindNodeById(param.uiid, param.id)
  if pDevNode and pDevNode.GetPlatformType then
    if pDevNode:GetPlatformType() == NODE_PLATFORM_TYPE_MOBILE and GetClientInfo():isPC() then
      return
    elseif pDevNode:GetPlatformType() == NODE_PLATFORM_TYPE_PC and GetClientInfo():isMobile() then
      return
    end
  end
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    self:refreshFillAnim(gNode, 1, param.visible)
    if gNode:isVisible() then
      gNode:setInternalVisible(param.visible)
      gNode:getParent():childStateChanged(gNode)
    else
      gNode:setVisible(param.visible)
    end
    local gContent = self:getContentNode(param.id, gNode)
    if gContent then
      if gContent:isVisible() then
        gContent:setInternalVisible(param.visible)
        gContent:getParent():childStateChanged(gContent)
      else
        gContent:setVisible(param.visible)
      end
    end
  end
end

function DevUINode:setRotate(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    gNode:setRotation(param.rotate)
  end
end

function DevUINode:setAlpha(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    gNode:setAlpha(param.alpha)
  end
end

function DevUINode:setPosition(param)
  local gNode, uiType = self:getNode(param.id)
  if gNode then
    gNode:setPosition(param.x, param.y)
  end
end

function DevUINode:getNode(id)
  local uiType = 0
  local gObj, uiType = DevUIFrameMgr:FindObject(id, uiType)
  local gCom = gObj and tolua.cast(gObj, "miniui.GComponent")
  return gCom, uiType
end

function DevUINode:getContentNode(id, gCom)
  local gCom = gCom or self:getNode(id)
  local gChild = gCom and gCom:getChildById(id .. "_child")
  gChild = gChild and tolua.cast(gChild, "miniui.GObject")
  return gChild
end

function DevUINode:confirmUIOpen(param)
  local uiid = param.uiid
  if not self:getUIViewByUiid(uiid) then
    local flg = self:openUIByUiid(uiid, false)
    if flg then
      local _view = self:getUIViewByUiid(uiid)
      if _view then
        _view = tolua.cast(_view, "miniui.GObject")
        if _view then
          _view:setVisible(false)
        end
      end
    end
  end
end

function DevUINode:OnExit()
  if CustomPicMgr and CustomPicMgr.ReleaseHuires then
    CustomPicMgr:ReleaseHuires()
  end
  DevUIFrameMgr:ReleaseAllFrame()
  self.basicOldVisible = nil
  GetInst("UGCCommon"):unRegKeyboradEvent(self.keyDownListener)
  print("DevUINode:OnExit  called")
end

function DevUINode:initBasicWidget()
  self.basicWidget = {
    [UIEditorDef.TREE_ITEM_TYPE.HPBAR] = {
      HPBar = {
        IsShown = function()
          return HpBarFrame_IsHpBarShow()
        end,
        Show = function()
          HpBarFrame_ShowHpBar(true)
        end,
        Hide = function()
          HpBarFrame_ShowHpBar(false)
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.HUNGER] = {
      Hunger = {
        IsShown = function()
          return HpBarFrame_IsHuBarShow() or HpBarFrame_IsStBarShow()
        end,
        Show = function()
          local gameRule = WorldMgr:getGameMakerManager()
          if gameRule and gameRule:getIsStrengthUsed() then
            HpBarFrame_ShowStBar(true)
          else
            HpBarFrame_ShowHuBar(true)
          end
        end,
        Hide = function()
          HpBarFrame_ShowHuBar(false)
          HpBarFrame_ShowStBar(false)
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.OXYGEN] = {
      Oxygen = {
        IsShown = function()
          return getglobal("PlayerOxygenBar"):IsShown()
        end,
        Show = function()
          getglobal("PlayerOxygenBar"):Show()
        end,
        Hide = function()
          getglobal("PlayerOxygenBar"):Hide()
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.OBJECT] = {
      PlayShortcut = {
        IsShown = function()
          return getglobal("PlayShortcut"):IsShown()
        end,
        Show = function()
          local mountType = CurMainPlayer:getMountType()
          if mountType == MOUNT_DRIVE then
            return
          end
          getglobal("PlayShortcut"):Show()
        end,
        Hide = function()
          getglobal("PlayShortcut"):Hide()
        end
      },
      PlayMainFrameBackpack = {
        IsShown = function()
          return getglobal("PlayMainFrameBackpack"):IsShown()
        end,
        Show = function()
          local mountType = CurMainPlayer:getMountType()
          if mountType == MOUNT_DRIVE then
            return
          end
          getglobal("PlayMainFrameBackpack"):Show()
        end,
        Hide = function()
          getglobal("PlayMainFrameBackpack"):Hide()
        end
      },
      PlayerExpBar = getglobal("PlayerExpBar"),
      PlayerLevelBar = getglobal("PlayerLevelBar")
    },
    [UIEditorDef.TREE_ITEM_TYPE.MAP] = {
      Compass = {
        IsShown = function()
          return PixelMapInterface:IsShowCompass()
        end,
        Show = function()
          PixelMapInterface:ShowCompass()
        end,
        Hide = function()
          PixelMapInterface:HideCompass()
        end
      },
      Function = getglobal("GongNengFrameMenuArrow"),
      Note = getglobal("AdventureNoteBtn"),
      Speaker = getglobal("SpeakerSwitchBtn"),
      ArchiveGrade = getglobal("ArchiveGradeBtn"),
      GVoiceJoinRoomBt = getglobal("GVoiceJoinRoomBtn"),
      ChangeViewBtn = getglobal("ChangeViewBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.ROCKER] = {
      Rocker = {
        IsShown = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.IsHideJumpUi then
              return not touchCtrl:IsHideRockerUI()
            end
          end
          return true
        end,
        Show = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideRockerUi then
              touchCtrl:HideRockerUi(false)
            end
          end
        end,
        Hide = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideRockerUi then
              touchCtrl:HideRockerUi(true)
            end
          end
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.JUMP] = {
      Jump = {
        IsShown = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.IsHideJumpUi then
              return not touchCtrl:IsHideJumpUi()
            end
          end
          return true
        end,
        Show = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideJumpUi then
              touchCtrl:HideJumpUi(false)
            end
          end
        end,
        Hide = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideJumpUi then
              touchCtrl:HideJumpUi(true)
            end
          end
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.SNEAK] = {
      Sneak = {
        IsShown = function()
          return getglobal("PlayMainFrameSneak"):IsShown()
        end,
        Show = function()
          if CurMainPlayer:getOPWay() == 1 or CurMainPlayer:getOPWay() == 3 or CurMainPlayer:getOPWay() == 5 then
            return
          end
          local mountType = CurMainPlayer:getMountType()
          if 0 < mountType then
            return
          end
          getglobal("PlayMainFrameSneak"):Show()
        end,
        Hide = function()
          getglobal("PlayMainFrameSneak"):Hide()
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.ACTION] = {
      Action = {
        IsShown = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.IsHideJumpUi then
              return not touchCtrl:IsHideActionUi()
            end
          end
          return true
        end,
        Show = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideJumpUi then
              touchCtrl:HideActionUi(false)
            end
          end
        end,
        Hide = function()
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.HideJumpUi then
              touchCtrl:HideActionUi(true)
            end
          end
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.SCORE] = {
      Points = {
        IsShown = function()
          return getglobal("BattleBtn"):IsShown()
        end,
        Show = function()
          getglobal("BattleBtn"):Show()
          SetBattleBtn()
        end,
        Hide = function()
          getglobal("BattleBtn"):Hide()
        end
      }
    },
    [UIEditorDef.TREE_ITEM_TYPE.SHOP] = {
      Shop = getglobal("GongNengFrameDeveloperStoreBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.INVITE] = {
      Invite = getglobal("InteractiveBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.CHAT] = {
      MultiChatBtn = getglobal("MultiChatBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.CAMERA] = {
      CameraBtn = getglobal("GongNengFrameOpenCameraModeBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.REDPAPER] = {
      CameraBtn = getglobal("GongNengFrameOpenRedPocket")
    },
    [UIEditorDef.TREE_ITEM_TYPE.MOUNT] = {
      Out = getglobal("AccRideCallBtn"),
      Change = getglobal("AccRideChangeBtn"),
      Summon = getglobal("AccSummonBtn")
    },
    [UIEditorDef.TREE_ITEM_TYPE.SIGHT] = {
      Sight = {
        IsShown = function()
          if CurMainPlayer and CurMainPlayer.getPCControl then
            local pcCtrl = CurMainPlayer:getPCControl()
            if pcCtrl and pcCtrl.IsDrawSight then
              return pcCtrl:IsDrawSight()
            end
          end
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.IsDrawSight then
              return touchCtrl:IsDrawSight()
            end
          end
          return true
        end,
        Show = function()
          if CurMainPlayer and CurMainPlayer.getPCControl then
            local pcCtrl = CurMainPlayer:getPCControl()
            if pcCtrl and pcCtrl.SetDrawSight then
              pcCtrl:SetDrawSight(true)
            end
          end
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.SetDrawSight then
              touchCtrl:SetDrawSight(true)
            end
          end
        end,
        Hide = function()
          if CurMainPlayer and CurMainPlayer.getPCControl then
            local pcCtrl = CurMainPlayer:getPCControl()
            if pcCtrl and pcCtrl.SetDrawSight then
              pcCtrl:SetDrawSight(false)
            end
          end
          if CurMainPlayer and CurMainPlayer.getTouchControl then
            local touchCtrl = CurMainPlayer:getTouchControl()
            if touchCtrl and touchCtrl.SetDrawSight then
              touchCtrl:SetDrawSight(false)
            end
          end
        end
      }
    }
  }
  if isAbroadEvn() then
    self.basicWidget[UIEditorDef.TREE_ITEM_TYPE.MAP].Speaker = nil
    self.basicWidget[UIEditorDef.TREE_ITEM_TYPE.MAP].ArchiveGrade = nil
    self.basicWidget[UIEditorDef.TREE_ITEM_TYPE.MAP].GVoiceJoinRoomBt = nil
    self.basicWidget[UIEditorDef.TREE_ITEM_TYPE.REDPAPER] = {}
  end
end

function DevUINode:GetCurrentBasicWidgetState()
  local originState = {}
  for k, v in pairs(self.basicWidget) do
    originState[k] = {}
    for kk, vv in pairs(v) do
      if getglobal("GongNengFrame"):IsShown() then
        originState[k][kk] = vv:IsShown()
      else
        originState[k][kk] = true
      end
    end
  end
  return originState
end

function DevUINode:ChangeBasicOldVisible(obj, value)
  if self.basicOldVisible and obj then
    for k, v in pairs(self.basicWidget) do
      if self.basicOldVisible[k] then
        for kk, vv in pairs(v) do
          if vv == obj then
            self.basicOldVisible[k][kk] = value
            break
          end
        end
      end
    end
  end
end

function DevUINode:RefreshWidgetState()
  if not CurWorld then
    return
  end
  for widgetType, widgets in pairs(self.basicWidget) do
    local isVisible = self:GetWidgetState(widgetType)
    if isVisible then
      if self.basicOldVisible then
        for key, widget in pairs(widgets) do
          if self.basicOldVisible[widgetType][key] then
            if not widget:IsShown() then
              widget:Show()
            end
          elseif widget:IsShown() then
            widget:Hide()
          end
        end
      end
    else
      for _, widget in pairs(widgets) do
        widget:Hide()
      end
    end
  end
  WolrdGameTopBtnLayout()
end

function DevUINode:GetWidgetState(widgeType)
  if self.devUIVisDatas and widgeType then
    for uiid, value in pairs(self.devUIVisDatas) do
      if value and value[widgeType] == false then
        return false
      end
    end
  end
  return true
end

function DevUINode:isMainUICanShow(uiType)
  return self:GetWidgetState(uiType)
end
