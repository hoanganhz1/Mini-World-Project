local TeachingCtrl = Class("TeachingCtrl", ClassList.UIBaseCtrl)

function TeachingCtrl:Create(param)
  return ClassList.TeachingCtrl.new(param)
end

function TeachingCtrl:Init(param)
  self.super:Init(param)
end

function TeachingCtrl:Start()
  self:RegisterEvents()
end

function TeachingCtrl:Refresh()
  self.super:Refresh()
  self.drag_event_enable = true
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.teachingDlg
  if not self.teachingDlgComponent then
    self.teachingDlgComponent = ClassList.TeachingDlgNode.new(param)
  end
  if self.view.root then
    self.fullscreenSize = self.view.root:getSize()
    self.teachingDlgComponent:SetFullScreenSize(self.fullscreenSize.width, self.fullscreenSize.height)
  end
  self.view:HideTeachingDlg()
end

function TeachingCtrl:Reset()
  self.super:Reset()
end

function TeachingCtrl:onRemove()
  self:UnRegisterEvents()
  if self.teachingDlgComponent then
    self.teachingDlgComponent:OnRemove()
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if ClientCurGame then
    ClientCurGame:setOperateUI(false)
  end
end

function TeachingCtrl:GetEvents()
  local events = {
    [TeachingDef.ui_event.enable_drag_event] = function(eventName, enable)
      self.drag_event_enable = enable
    end,
    [TeachingDef.ui_event.picture_close_btn_event] = function(...)
      if self.teachingDlgComponent then
        self.teachingDlgComponent:CancelFullScreen()
      end
    end,
    [TeachingDef.ui_event.refresh_teaching_content_event] = function(eventName, data, index)
      if self.teachingDlgComponent then
        self.teachingDlgComponent:RefreshTeachingContent(data, index)
      end
    end,
    [TeachingDef.ui_event.show_teaching_dlg] = function(eventName, data)
      self:ShowTeachingDlg(data)
    end,
    [TeachingDef.ui_event.hide_teaching_dlg] = function(eventName)
      local data = GetInst("TeachingMessagesData"):GetOnShowMessageData()
      if data and data.autoShow == 1 then
        data.autoShow = 0
        local message = {
          open = 1,
          content = GetS(301332) or "null",
          showTime = 5
        }
        GetInst("TeachingMessagesData"):SetOnShowMessageData(message)
        GetInst("TeachingEventHandler"):ShowMessageDlg({
          msgtype = TeachingDef.message_type.frame
        })
        GetInst("TeachingEventHandler"):HideMessageDlgByTime(message.showTime)
      end
      self:HideTeachingDlg()
    end,
    [TeachingDef.ui_event.get_fullScreen_size] = function(eventName)
      if self.view.root then
        local size = self.view.root:getSize()
        if self.teachingDlgComponent then
          self.teachingDlgComponent:SetFullScreenSize(size.width, size.height)
        end
      end
    end,
    [TeachingDef.data_event.report_step_prev] = function(eventName)
      local pageData = self:GetCurrentPageData()
      local messageData = GetInst("TeachingMessagesData"):SearchId(pageData.messageId)
      local param = {}
      param.standby1 = GetInst("TeachingMessagesData"):GetTeachingMessageReportType(messageData)
      param.standby2 = GetInst("TeachingMessagesData"):GetTeachingMessageReportID(messageData)
      param.standby3 = GetInst("TeachingMessagesData"):GetTeachingMessageReportDetail(pageData)
      param.standby4 = GetInst("TeachingMessagesData"):GetTeachingMessageReportTeachingkey(messageData)
      GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "Previous", "click", param)
    end,
    [TeachingDef.data_event.report_step_next] = function(eventName)
      local pageData = self:GetCurrentPageData()
      local messageData = GetInst("TeachingMessagesData"):SearchId(pageData.messageId)
      local param = {}
      param.standby1 = GetInst("TeachingMessagesData"):GetTeachingMessageReportType(messageData)
      param.standby2 = GetInst("TeachingMessagesData"):GetTeachingMessageReportID(messageData)
      param.standby3 = GetInst("TeachingMessagesData"):GetTeachingMessageReportDetail(pageData)
      param.standby4 = GetInst("TeachingMessagesData"):GetTeachingMessageReportTeachingkey(messageData)
      GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "NextStep", "click", param)
    end,
    [TeachingDef.data_event.report_close_dlg] = function(eventName)
      local pageData = self:GetCurrentPageData()
      local messageData = GetInst("TeachingMessagesData"):SearchId(pageData.messageId)
      local param = {}
      param.standby1 = GetInst("TeachingMessagesData"):GetTeachingMessageReportType(messageData)
      param.standby2 = GetInst("TeachingMessagesData"):GetTeachingMessageReportID(messageData)
      param.standby3 = GetInst("TeachingMessagesData"):GetTeachingMessageReportDetail(pageData)
      param.standby4 = GetInst("TeachingMessagesData"):GetTeachingMessageReportTeachingkey(messageData)
      GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "Close", "click", param)
    end,
    [TeachingDef.ui_event.change_dlg_size] = function(eventName, offsetSize)
      self:ChangeDlgSize(offsetSize)
    end
  }
  return events
end

function TeachingCtrl:RegisterEvents()
  self.teachingDlg_touch_begin_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.teachingDlg, UIEventType_TouchBegin, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    self.currentTeachingDlgTouchPos = context:getInput():getPosition()
  end)
  self.teachingDlg_touch_move_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.teachingDlg, UIEventType_TouchMove, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    local gPos = context:getInput():getPosition()
    if not self.isMoving and (math.abs(gPos.x - self.currentTeachingDlgTouchPos.x) > 4 or 4 < math.abs(gPos.y - self.currentTeachingDlgTouchPos.y)) then
      self.isMoving = true
      self:SetTeachingDlgPos(gPos)
      self.isMoving = false
    end
  end)
  self.teachingDlg_touch_end_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.teachingDlg, UIEventType_TouchEnd, function(obj, context)
    if not self.drag_event_enable then
      return
    end
    if self.teachingDlgComponent then
      self.teachingDlgComponent:UpdateLastPos()
    end
    self.isMoving = false
  end)
  self.eventData = self:GetEvents()
  GetInst("TeachingEventHandler"):regByEventTab(self.eventData)
end

function TeachingCtrl:UnRegisterEvents()
  if self.view.widgets.teachingDlg then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.teachingDlg, self.teachingDlg_touch_begin_key)
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.teachingDlg, self.teachingDlg_touch_move_key)
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.teachingDlg, self.teachingDlg_touch_end_key)
  end
  GetInst("TeachingEventHandler"):unregByEventTab(self.eventData)
end

function TeachingCtrl:SetTeachingDlgPos(gPos)
  if self.view.widgets.teachingDlg then
    local pos = self.view.widgets.teachingDlg:getPosition()
    local posN = {
      x = gPos.x - self.currentTeachingDlgTouchPos.x + pos.x,
      y = gPos.y - self.currentTeachingDlgTouchPos.y + pos.y
    }
    posN = self:IsOverScreen(posN)
    self.view.widgets.teachingDlg:setPosition(posN.x, posN.y)
    self.currentTeachingDlgTouchPos = gPos
  end
end

function TeachingCtrl:IsOverScreen(gPos)
  if self.view.root and self.view.widgets.teachingDlg then
    local maxSize = self.view.root:getSize()
    local teachingDlgSize = self.view.widgets.teachingDlg:getSize()
    if gPos.x < 0 then
      gPos.x = 0
    elseif gPos.x > maxSize.width - teachingDlgSize.width then
      gPos.x = maxSize.width - teachingDlgSize.width
    end
    if 0 > gPos.y then
      gPos.y = 0
    elseif gPos.y > maxSize.height - teachingDlgSize.height then
      gPos.y = maxSize.height - teachingDlgSize.height
    end
  end
  return gPos
end

function TeachingCtrl:ShowTeachingDlg(data)
  if self.view.widgets.teachingDlg then
    self.view.widgets.teachingDlg:setPosition(-408, 67)
    self.currentTeachingDlgTouchPos = self.view.widgets.teachingDlg:getPosition()
    self.view:ShowTeachingDlg()
    self.isShowTeachingDlg = true
    if self.view.root then
      local dlg_controler = self.view.root:getController("dlgAction")
      dlg_controler:setSelectedIndex(1)
    end
    if self.teachingDlgComponent then
      self.teachingDlgComponent:RefreshTeachingContent(data, 1)
    end
  end
end

function TeachingCtrl:HideTeachingDlg()
  self.view:HideTeachingDlg()
  self.isShowTeachingDlg = false
  self:CloseWindow()
end

function TeachingCtrl:CloseWindow()
  GetInst("MiniUIManager"):CloseUI("TeachingAutoGen")
end

function TeachingCtrl:GetCurrentPageData()
  if self.teachingDlgComponent then
    self.teachingDlgComponent:GetVideoData()
    return self.teachingDlgComponent:GetPageData()
  end
  return nil
end

function TeachingCtrl:RecoverTeachingDlg(data)
  if self.view.widgets.teachingDlg then
    if self.teachingDlgComponent then
      self.teachingDlgComponent:SetOnShowMediaSizeType(data.dlgSize)
      self.teachingDlgComponent:RefreshTeachingContent(data.pageData.stepsData, data.pageData.currentStep)
    end
    self.view:ShowTeachingDlg()
    self.isShowTeachingDlg = true
    self.view.widgets.teachingDlg:setPosition(data.pos.x, data.pos.y)
    self.currentTeachingDlgTouchPos = self.view.widgets.teachingDlg:getPosition()
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
      self.view.widgets.teachingDlg:setPosition(data.pos.x, data.pos.y)
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
    end, 0.1, 0, 0, false)
  end
end

function TeachingCtrl:GetDlgPos()
  return self.view.widgets.teachingDlg:getPosition()
end

function TeachingCtrl:GetDlgSizeType()
  if self.teachingDlgComponent then
    return self.teachingDlgComponent:GetOnShowMediaSizeType()
  end
end

function TeachingCtrl:ChangeDlgSize(offsetSize)
  if self.teachingDlgComponent then
    self.teachingDlgComponent:ChangeDlgSize(offsetSize)
  end
end
