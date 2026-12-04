local UGCSelectorCustomViewCtrl = ClassEx("UGCSelectorCustomViewCtrl")

function UGCSelectorCustomViewCtrl:Create(param)
  return ClassList.UGCSelectorCustomViewCtrl.new(param)
end

function UGCSelectorCustomViewCtrl:Init(param)
  self.incomingParam = param.incomingParam
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
  self._EventList = self:EventTab()
  self._msgHandler:regByEventTab(self._EventList)
end

function UGCSelectorCustomViewCtrl:Start()
  self:InitView()
  self.widgets = self.view.widgets
  self.view:loadCustomNode()
  self.customNodeList = self.view.customNodeList
  self:RegisterEvent()
  self:CalTheMoveNodePosX()
end

function UGCSelectorCustomViewCtrl:OnRefresh(param)
  self.view:OnShow()
  self.type = param.type or UGCSelectorDef.customType.BLOCK
  self:SwitchCustom(self.type, param)
end

function UGCSelectorCustomViewCtrl:OnReset()
  self.view:OnHide()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script and curNode.script.OnHide then
    curNode.script:OnHide()
  end
end

function UGCSelectorCustomViewCtrl:OnRemove()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script and curNode.script.OnRemove then
    curNode.script:OnRemove()
  end
  self._msgHandler:unregByEventTab(self._EventList)
end

function UGCSelectorCustomViewCtrl:InitView()
  self.view:InitView()
end

function UGCSelectorCustomViewCtrl:RegisterEvent()
  self.widgets.nameEditBtn:addEventListener(UIEventType_Click, function(context)
    self:OnNameEditBtnClicked(context)
  end, 100)
  self.widgets.nameInput:addEventListener(UIEventType_Click, function(context)
    self:OnNameEditBtnClicked(context)
  end, 100)
  self.widgets.cancelBtn:addEventListener(UIEventType_Click, function(context)
    self:OnCancelBtnClicked(context)
  end, 100)
  self.widgets.okBtn:addEventListener(UIEventType_Click, function(context)
    self:OnOKBtnClicked(context)
  end, 100)
  local touchId, touchBeginPos, rootPos
  self.widgets.moveNode:setTouchable(true)
  self.widgets.moveNode:addEventListener(UIEventType_TouchBegin, function(context)
    self._msgHandler:dispatcher(UGCSelectorDef.msg.CLOSE_CUSTOMBLOCK_MENU)
    if touchId == nil then
      local input = context:getInput()
      touchId = input:getTouchId()
      touchBeginPos = input:getPosition()
      rootPos = self.widgets.moveNode:getPosition()
      context:captureTouch()
    end
    context:stopPropagation()
  end, 100)
  self.widgets.moveNode:addEventListener(UIEventType_TouchMove, function(context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      rootPos = self.widgets.moveNode:getPosition()
      touchBeginPos = context:getInput():getPosition()
    end
    context:stopPropagation()
  end, 100)
  self.widgets.moveNode:addEventListener(UIEventType_TouchEnd, function(context)
    if touchId == context:getInput():getTouchId() then
      local curPos = context:getInput():getPosition()
      local newPosX = curPos.x - touchBeginPos.x + rootPos.x
      self.widgets.moveNode:setX(self:AdjustMoveNodePosX(newPosX))
      touchId = nil
    end
    context:stopPropagation()
  end, 100)
end

function UGCSelectorCustomViewCtrl:CalTheMoveNodePosX(size)
  local fullScreenSize = GetInst("UGCSelectorInterface"):GetBaseSize()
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

function UGCSelectorCustomViewCtrl:AdjustMoveNodePosX(x)
  if x < self.minX then
    x = self.minX
  end
  if x > self.maxX then
    x = self.maxX
  end
  return x
end

function UGCSelectorCustomViewCtrl:UnRegisterEvent()
end

function UGCSelectorCustomViewCtrl:EventTab()
  local switch = {
    [UGCSelectorDef.msg.CUSTOMNODE_CHANGESIZE] = function(eventName, param)
      if param and param.size then
        self:CalTheMoveNodePosX(param.size)
        self.view:ChangeDotBGSize(param.size)
      end
    end,
    [UGCSelectorDef.msg.CUSTOMBLOCK_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end,
    [UGCSelectorDef.msg.CUSTOMVAR_NAMECHANGED] = function(eventName, param)
      if param and param.text then
        self.view:ChangeName(param.text)
      end
    end
  }
  return switch
end

function UGCSelectorCustomViewCtrl:GetCurrentCustomNode()
  return self.view:GetCurrentCustomNode()
end

function UGCSelectorCustomViewCtrl:SetCurrentCustomNode(nodeID, param)
  self.view:SetCurrentCustomNode(nodeID, param)
end

function UGCSelectorCustomViewCtrl:SwitchCustom(customType, param)
  self:SetCurrentCustomNode(customType, param)
end

function UGCSelectorCustomViewCtrl:IsVisible()
  return self.view.root:isVisible()
end

function UGCSelectorCustomViewCtrl:OnNameEditBtnClicked(context)
  local param = {
    maxCharLen = 30,
    emptyTips = GetS(300189)
  }
  param.oldText = self.widgets.nameInput:getText()
  if self.type then
    if self.type == UGCSelectorDef.customType.BLOCK then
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
        self._msgHandler:dispatcher(UGCSelectorDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    elseif self.type == UGCSelectorDef.customType.MESSAGE then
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
        self._msgHandler:dispatcher(UGCSelectorDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    elseif self.type == UGCSelectorDef.customType.VAR then
      param.maxCharLen = 21
      
      function param.callBack(text)
        self.view:ChangeName(text)
        self._msgHandler:dispatcher(UGCSelectorDef.msg.CUSTOMVIEW_NAMECHANGED, text)
        return true
      end
    end
  end
  GetInst("UGCCommon"):InputTextView(param)
end

function UGCSelectorCustomViewCtrl:OnCancelBtnClicked(context)
  GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.CLOSE_CUSTOM_VIEW)
end

function UGCSelectorCustomViewCtrl:OnOKBtnClicked(context)
  GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.CLOSE_CUSTOM_VIEW)
  local uiScript = self:GetCurCustomNodeScript()
  uiScript:OnSave()
end

function UGCSelectorCustomViewCtrl:GetCurCustomNodeScript()
  local curNode = self:GetCurrentCustomNode()
  if curNode and curNode.script then
    return curNode.script
  end
end
