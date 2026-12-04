local AICustomViewCtrl = ClassEx("AICustomViewCtrl")

function AICustomViewCtrl:Create(param)
  return ClassList.AICustomViewCtrl.new(param)
end

function AICustomViewCtrl:Init(param)
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function AICustomViewCtrl:Start()
  self:InitView()
  self.widgets = self.view.widgets
  self.view:loadCustomNode()
  self.customNodeList = self.view.customNodeList
  self:RegisterEvent()
  self:CalTheMoveNodePosX()
end

function AICustomViewCtrl:OnRefresh(param)
  self.view:OnShow()
  self.type = param.type
  self:SwitchCustom(self.type, param)
end

function AICustomViewCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    curNode.script:OnHide()
  end
end

function AICustomViewCtrl:OnRemove()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    curNode.script:OnRemove()
  end
  self._msgHandler:unregByEventTab(self._EventList)
end

function AICustomViewCtrl:InitView()
  self.view:InitView()
end

function AICustomViewCtrl:RegisterEvent()
  self.widgets.nameEditBtn:addEventListener(UIEventType_Click, function(context)
    self:OnNameEditBtnClicked(context)
  end)
  self.widgets.nameInput:addEventListener(UIEventType_Click, function(context)
    self:OnNameEditBtnClicked(context)
  end)
  self.widgets.cancelBtn:addEventListener(UIEventType_Click, function(context)
    self:OnCancelBtnClicked(context)
  end)
  self.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    self:OnOKBtnClicked(context)
  end)
  local touchId, touchBeginPos, rootPos
  self.widgets.moveNode:setTouchable(true)
  self.widgets.moveNode:addEventListener(UIEventType_TouchBegin, function(context)
    if touchId == nil then
      local input = context:getInput()
      touchId = input:getTouchId()
      touchBeginPos = input:getPosition()
      rootPos = self.widgets.moveNode:getPosition()
      context:captureTouch()
    end
    context:stopPropagation()
  end, 101)
  self.widgets.moveNode:addEventListener(UIEventType_TouchMove, function(context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      rootPos = self.widgets.moveNode:getPosition()
      touchBeginPos = context:getInput():getPosition()
    end
    context:stopPropagation()
  end, 101)
  self.widgets.moveNode:addEventListener(UIEventType_TouchEnd, function(context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      touchId = nil
    end
    context:stopPropagation()
  end, 101)
end

function AICustomViewCtrl:CalTheMoveNodePosX(size)
  local fullScreenSize = GetInst("AIEditorInterface"):GetBaseSize()
  self.minX = -fullScreenSize.width / 2
  self.maxX = fullScreenSize.width / 2
  if size then
    local width = size.width
    if size.width <= fullScreenSize.width / 2 then
      self.minX = -fullScreenSize.width / 2 + width / 2
      self.maxX = fullScreenSize.width / 2 - width / 2
    else
      self.minX = -width / 2
      self.maxX = width / 2
    end
  end
end

function AICustomViewCtrl:AdjustMoveNodePosX(x)
  if x < self.minX then
    x = self.minX
  end
  if x > self.maxX then
    x = self.maxX
  end
  return x
end

function AICustomViewCtrl:UnRegisterEvent()
end

function AICustomViewCtrl:EventTab()
  local switch = {
    [AIDefine.msg.CUSTOMNODE_CHANGESIZE] = function(eventName, param)
      if param and param.size then
        self:CalTheMoveNodePosX(param.size)
        self.view:ChangeDotBGSize(param.size)
      end
    end,
    [AIDefine.msg.CUSTOMBLOCK_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end,
    [AIDefine.msg.CUSTOMVAR_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end
  }
  return switch
end

function AICustomViewCtrl:GetCurrentCustomNode()
  return self.view:GetCurrentCustomNode()
end

function AICustomViewCtrl:SetCurrentCustomNode(nodeID, param)
  self.view:SetCurrentCustomNode(nodeID, param)
end

function AICustomViewCtrl:SwitchCustom(customType, param)
  self:SetCurrentCustomNode(customType, param)
end

function AICustomViewCtrl:IsVisible()
  return self.view.root:isVisible()
end

function AICustomViewCtrl:OnNameEditBtnClicked(context)
  local param = {
    maxCharLen = 30,
    emptyTips = GetS(300189)
  }
  param.oldText = self.widgets.nameInput:getText()
  if self.type and (self.type == AIDefine.customType.VAR or self.type == AIDefine.customType.MESSAGE) then
    param.maxCharLen = 21
    
    function param.callBack(text)
      self.view:ChangeName(text)
      self._msgHandler:dispatcher(AIDefine.msg.CUSTOMVIEW_NAMECHANGED, text)
      return true
    end
  end
  GetInst("UGCCommon"):InputTextView(param)
end

function AICustomViewCtrl:OnCancelBtnClicked(context)
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_SELECTOR)
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_CUSTOM_VIEW)
end

function AICustomViewCtrl:OnOKBtnClicked(context)
  self._msgHandler:dispatcher(AIDefine.msg.CLOSE_CUSTOM_VIEW)
  local uiScript = self:GetCurCustomNodeScript()
  uiScript:OnSave()
end

function AICustomViewCtrl:GetCurCustomNodeScript()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    return curNode.script
  end
end
