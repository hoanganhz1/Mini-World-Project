local TeachingMessageCtrl = Class("TeachingMessageCtrl", ClassList.UIBaseCtrl)

function TeachingMessageCtrl:Create(param)
  return ClassList.TeachingMessageCtrl.new(param)
end

function TeachingMessageCtrl:Init(param)
  self.super:Init(param)
end

function TeachingMessageCtrl:Start()
  self:RegisterEvents()
end

function TeachingMessageCtrl:Refresh()
  self.super:Refresh()
  self.view:SetFrameLayout(self.model:GetIncomingParam())
  self.view:SetFlip(self.model:GetIncomingParam())
  self.isOnAction = false
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.messageFrame
  if not self.messageFrameComponent then
    self.messageFrameComponent = ClassList.TeachingMessageFrameNode.new(param)
  end
  param.root = self.view.widgets.messagePage
  if not self.messageListPageComponent then
    self.messageListPageComponent = ClassList.TeachingMessageListFrameNode.new(param)
  end
  self.view:HideMessageFrame()
  self.view:HideMessagePage()
  self.view:HideMaskBtn()
end

function TeachingMessageCtrl:Reset()
  self.super:Reset()
end

function TeachingMessageCtrl:onRemove()
  self:UnRegisterEvents()
  if self.messageFrameComponent then
    self.messageFrameComponent:OnRemove()
  end
  if self.messageListPageComponent then
    self.messageListPageComponent:OnRemove()
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.schedulerCloseMessage then
    GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
    self.schedulerCloseMessage = nil
  end
  self.isShowMessageFrame = false
  self.isShowMessagePage = false
  self.isShowTips = false
end

function TeachingMessageCtrl:GetEvents()
  local events = {
    [TeachingDef.ui_event.show_message_frame] = function(eventName, data)
      self:ShowMessageFrame(data)
    end,
    [TeachingDef.ui_event.hide_message_frame_with_action] = function(eventName)
      self:HideMessageFrame()
    end,
    [TeachingDef.ui_event.show_message_page] = function(eventName)
      self:ShowMessagePage()
    end,
    [TeachingDef.ui_event.chang_tab] = function(eventName, isShowTips)
      self.isShowTips = isShowTips
    end,
    [TeachingDef.ui_event.stop_hide_time_count] = function(eventName)
      if self.schedulerCloseMessage then
        GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
        self.schedulerCloseMessage = nil
      end
    end
  }
  return events
end

function TeachingMessageCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  GetInst("TeachingEventHandler"):regByEventTab(self.eventData)
  if self.view.widgets.maskBtn then
    self.click_maskBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.maskBtn, UIEventType_TouchEnd, function(obj, context)
      context:stopPropagation()
      self:HideMessageFrame()
    end)
  end
end

function TeachingMessageCtrl:UnRegisterEvents()
  GetInst("TeachingEventHandler"):unregByEventTab(self.eventData)
  if self.view.widgets.maskBtn and self.click_maskBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.maskBtn, self.click_maskBtn_key)
    self.click_maskBtn_key = nil
  end
end

function TeachingMessageCtrl:SetMessageFramePos(x, y)
  if self.view.root then
    local pos = {}
    pos.x = x - 4
    pos.y = y - 1
    local localPos = self.view.root:globalToLocal(pos)
    if self.view.widgets.messageFrame then
      self.view.widgets.messageFrame:setPosition(localPos.x, localPos.y)
    end
    if self.view.widgets.messagePage then
      self.view.widgets.messagePage:setPosition(localPos.x, localPos.y)
    end
  end
end

function TeachingMessageCtrl:ShowMessageFrame(data)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.schedulerCloseMessage then
    GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
    self.schedulerCloseMessage = nil
  end
  if self.messageFrameComponent then
    self.messageFrameComponent:RefreshMessage(data)
  end
  if self.isShowMessageFrame then
    self.view.widgets.messageFrame:setScale(1, 1)
    return
  end
  if self.view.widgets.messageFrame then
    self.view.widgets.messageFrame:setScale(0.01, 0.01)
  end
  if self.view.widgets.messagePage then
    self.view.widgets.messagePage:setScale(0.01, 0.01)
  end
  self.view:ShowMessageFrame()
  self.view:HideMessagePage()
  self.view:HideMaskBtn()
  self.isShowMessageFrame = true
  self.isShowMessagePage = false
  if self.view.root then
    local msg_controler = self.view.root:getController("messageAction")
    local frameParam = self.model:GetIncomingParam()
    if frameParam.from == "visualCode" then
      msg_controler:setSelectedIndex(3)
    else
      msg_controler:setSelectedIndex(1)
    end
  end
end

function TeachingMessageCtrl:ShowMessageFrameDlg(data)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.schedulerCloseMessage then
    GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
    self.schedulerCloseMessage = nil
  end
  if self.messageFrameComponent then
    self.messageFrameComponent.messageData = data
    self.messageFrameComponent:ShowTeachingDlg()
  end
end

function TeachingMessageCtrl:ShowMessagePage(isShowTips)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.schedulerCloseMessage then
    GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
    self.schedulerCloseMessage = nil
  end
  if self.messageListPageComponent then
    self.messageListPageComponent:ShowList(isShowTips)
    self.isShowTips = isShowTips
  end
  if self.isShowMessagePage then
    self.view.widgets.messagePage:setScale(1, 1)
    return
  end
  if self.view.widgets.messagePage then
    self.view.widgets.messagePage:setScale(0.01, 0.01)
  end
  if self.view.widgets.messageFrame then
    self.view.widgets.messageFrame:setScale(0.01, 0.01)
  end
  self.view:ShowMessagePage()
  self.view:HideMessageFrame()
  self.view:ShowMaskBtn()
  self.isShowMessagePage = true
  self.isShowMessageFrame = false
  if self.view.root then
    local msg_controler = self.view.root:getController("messageAction")
    local frameParam = self.model:GetIncomingParam()
    if frameParam.from == "visualCode" then
      msg_controler:setSelectedIndex(3)
    else
      msg_controler:setSelectedIndex(1)
    end
  end
end

function TeachingMessageCtrl:HideMessageFrameByTime(time)
  if time and type(time) == "number" and 0 < time then
    if self.schedulerCloseMessage then
      GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
      self.schedulerCloseMessage = nil
    end
    self.schedulerCloseMessage = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      if self.isShowMessageFrame then
        self:HideMessageFrame()
      end
      if self.schedulerCloseMessage then
        GetInst("MiniUIScheduler"):unreg(self.schedulerCloseMessage)
        self.schedulerCloseMessage = nil
      end
    end, time, 0, 0, false)
  end
end

function TeachingMessageCtrl:HideMessageFrame()
  if self.view.root then
    local msg_controler = self.view.root:getController("messageAction")
    local frameParam = self.model:GetIncomingParam()
    if frameParam.from == "visualCode" then
      msg_controler:setSelectedIndex(2)
    else
      msg_controler:setSelectedIndex(0)
    end
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
      self.view:HideMessageFrame()
      self.view:HideMessagePage()
      self.view:HideMaskBtn()
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
      self:CloseTeachingUI()
    end, 0.1, 0, 0, false)
  end
end

function TeachingMessageCtrl:CloseTeachingUI()
  local messageType = {}
  if self.isShowMessagePage then
    messageType.msgtype = TeachingDef.message_type.page
    messageType.isShowTips = self.isShowTips
    GetInst("TeachingMessagesData"):SetLastShowMessageType(messageType)
  else
    messageType.msgtype = TeachingDef.message_type.frame
    GetInst("TeachingMessagesData"):SetLastShowMessageType(messageType)
  end
  GetInst("MiniUIManager"):CloseUI("TeachingMessageAutoGen")
end

function TeachingMessageCtrl:GetOnShowMessageType()
  if self.isShowMessageFrame then
    return TeachingDef.message_type.frame
  elseif self.isShowMessagePage then
    return TeachingDef.message_type.page
  end
end
