local VisualCodeCustomViewCtrl = ClassEx("VisualCodeCustomViewCtrl")

function VisualCodeCustomViewCtrl:Create(param)
  return ClassList.VisualCodeCustomViewCtrl.new(param)
end

function VisualCodeCustomViewCtrl:Init(param)
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function VisualCodeCustomViewCtrl:Start()
  self:InitView()
  self.widgets = self.view.widgets
  self.view:loadCustomNode()
  self.customNodeList = self.view.customNodeList
  self:RegisterEvent()
  self:CalTheMoveNodePosX()
end

function VisualCodeCustomViewCtrl:OnRefresh(param)
  self.view:OnShow()
  self.type = param.type or VisualCodeDef.customType.BLOCK
  self:SwitchCustom(self.type, param)
end

function VisualCodeCustomViewCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    curNode.script:OnHide()
  end
end

function VisualCodeCustomViewCtrl:OnRemove()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    curNode.script:OnRemove()
  end
  self._msgHandler:unregByEventTab(self._EventList)
end

function VisualCodeCustomViewCtrl:InitView()
  self.view:InitView()
end

function VisualCodeCustomViewCtrl:RegisterEvent()
  self.evKeyNameEditBtnClick = FuiRegEventAutoRecycle(self.widgets.nameEditBtn, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnNameEditBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.nameInput, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnNameEditBtnClicked(context)
  end))
  self.evKeyCancelBtnClick = FuiRegEventAutoRecycle(self.widgets.cancelBtn, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnCancelBtnClicked(context)
  end))
  self.evKeyOkBtnClick = FuiRegEventAutoRecycle(self.widgets.okBtn, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnOKBtnClicked(context)
  end))
  local touchId, touchBeginPos, rootPos
  self.widgets.moveNode:setTouchable(true)
  FuiRegEventAutoRecycle(self.widgets.moveNode, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_ITEMMENU)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_CUSTOMBLOCK_MENU)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_CENTERTIPS)
    if touchId == nil then
      local input = context:getInput()
      touchId = input:getTouchId()
      touchBeginPos = input:getPosition()
      rootPos = self.widgets.moveNode:getPosition()
      context:captureTouch()
    end
    context:stopPropagation()
  end), 101)
  FuiRegEventAutoRecycle(self.widgets.moveNode, UIEventType_TouchMove, cc.handler(self, function(this, context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      rootPos = self.widgets.moveNode:getPosition()
      touchBeginPos = context:getInput():getPosition()
    end
    context:stopPropagation()
  end), 101)
  FuiRegEventAutoRecycle(self.widgets.moveNode, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      touchId = nil
    end
    context:stopPropagation()
  end), 101)
end

function VisualCodeCustomViewCtrl:CalTheMoveNodePosX(size)
  local fullScreenSize = GetInst("VisualCodeInterface"):GetBaseSize()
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

function VisualCodeCustomViewCtrl:AdjustMoveNodePosX(x)
  if x < self.minX then
    x = self.minX
  end
  if x > self.maxX then
    x = self.maxX
  end
  return x
end

function VisualCodeCustomViewCtrl:UnRegisterEvent()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.nameEditBtn, self.evKeyNameEditBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cancelBtn, self.evKeyCancelBtnClick)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.okBtn, self.evKeyOkBtnClick)
end

function VisualCodeCustomViewCtrl:EventTab()
  local switch = {
    [VisualCodeDef.msg.CUSTOMNODE_CHANGESIZE] = function(eventName, param)
      if param and param.size then
        self:CalTheMoveNodePosX(param.size)
        self.view:ChangeDotBGSize(param.size)
      end
    end,
    [VisualCodeDef.msg.CUSTOMBLOCK_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end,
    [VisualCodeDef.msg.CUSTOMVAR_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end
  }
  return switch
end

function VisualCodeCustomViewCtrl:GetCurrentCustomNode()
  return self.view:GetCurrentCustomNode()
end

function VisualCodeCustomViewCtrl:SetCurrentCustomNode(nodeID, param)
  self.view:SetCurrentCustomNode(nodeID, param)
end

function VisualCodeCustomViewCtrl:SwitchCustom(customType, param)
  self:SetCurrentCustomNode(customType, param)
end

function VisualCodeCustomViewCtrl:IsVisible()
  return self.view.root:isVisible()
end

function VisualCodeCustomViewCtrl:OnNameEditBtnClicked(context)
  local param = {
    maxCharLen = 30,
    emptyTips = GetS(300189)
  }
  param.oldText = self.widgets.nameInput:getText()
  if self.type then
    if self.type == VisualCodeDef.customType.BLOCK then
      function param.callBack(text)
        local script = self.view:GetCurrentCustomScript()
        
        if text and script and script.GetCurName and script:GetCurName() == text and text ~= "" then
          return true
        end
        if not GetInst("VCFunctionMgr"):CanUseFuntionName(text) then
          ShowGameTips(GetS(300188))
          return false
        end
        self.view:ChangeName(text)
        self._msgHandler:dispatcher(VisualCodeDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    elseif self.type == VisualCodeDef.customType.MESSAGE then
      param.emptyTips = GetS(300425)
      
      function param.callBack(text)
        local script = self.view:GetCurrentCustomScript()
        if text and script and script.GetCurName and script:GetCurName() == text and text ~= "" then
          return true
        end
        if not GetInst("VCCustomMsgMgr"):IsMsgNameValid(text) then
          ShowGameTips(GetS(300424))
          return false
        end
        self.view:ChangeName(text)
        self._msgHandler:dispatcher(VisualCodeDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    elseif self.type == VisualCodeDef.customType.VAR then
      param.maxCharLen = 21
      
      function param.callBack(text)
        self.view:ChangeName(text)
        self._msgHandler:dispatcher(VisualCodeDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    end
  end
  GetInst("UGCCommon"):InputTextView(param)
end

function VisualCodeCustomViewCtrl:OnCancelBtnClicked(context)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_CUSTOM_VIEW)
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
end

function VisualCodeCustomViewCtrl:OnOKBtnClicked(context)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLOSE_CUSTOM_VIEW)
  local uiScript = self:GetCurCustomNodeScript()
  uiScript:OnSave()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.recover_message_frame)
end

function VisualCodeCustomViewCtrl:GetCurCustomNodeScript()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    return curNode.script
  end
end
