local TeachingMessageFrameNode = ClassEx("TeachingMessageFrameNode")

function TeachingMessageFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingMessageFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingMessageFrameNode:InitData()
  self.click_linkBtn_key = nil
  self.click_closeBtn_key = nil
  self.messageData = nil
  self.min_textHeight = 60
  self.max_textHeight = 208
  self.textHeight = self.default_textHeight
  self.textLength = 0
end

function TeachingMessageFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.message = self.root:getChild("message")
    if self.widgets.message then
      self.widgets.linkBtn = self.widgets.message:getChild("linkBtn")
      self.widgets.textList = self.widgets.message:getChild("list")
    end
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.closeBtn:setVisible(false)
  end
  self:RegisterEvents()
end

function TeachingMessageFrameNode:OnRemove()
  self:UnRegisterEvents()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.inited = false
  self.widgets = {}
  self.messageData = nil
end

function TeachingMessageFrameNode:RegisterEvents()
  if self.widgets.linkBtn then
    self.click_linkBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.linkBtn, UIEventType_Click, function(obj, context)
      self:ShowTeachingDlg()
    end)
  end
  if self.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:HideUI()
    end)
  end
  if self.widgets.textList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.textList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ListItemRenderer then
        self:ListItemRenderer(comp, idx, obj)
      end
    end)
  end
end

function TeachingMessageFrameNode:UnRegisterEvents()
  if self.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.widgets.linkBtn and self.click_linkBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.linkBtn, self.click_linkBtn_key)
    self.click_linkBtn_key = nil
  end
end

function TeachingMessageFrameNode:CloseUI()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
end

function TeachingMessageFrameNode:HideUI()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_action)
end

function TeachingMessageFrameNode:SetListTouchable(bEnable)
  if self.widgets.textList then
    local srollpane = self.widgets.textList:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
      srollpane:setMouseWheelEnabled(bEnable)
    end
  end
end

function TeachingMessageFrameNode:ListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    local contentText = item:getChild("content")
    if self.messageData.content and type(self.messageData.content) == "string" then
      local contentStr = self.messageData.content
      if contentText then
        contentText:setText(contentStr)
        local contentTextSize = contentText:getSize()
        self.textHeight = contentTextSize.height
        self.textLength = self:GetRichTextRealLength(contentStr)
      end
    end
  end
end

function TeachingMessageFrameNode:RefreshMessage(config)
  if not config then
    self:CloseUI()
    return
  end
  self.messageData = config
  if self.widgets.message then
    if self.widgets.textList then
      self.widgets.textList:setNumItems(1)
    end
    if self.widgets.linkBtn then
      if config.course and type(config.course) == "table" and #config.course > 0 then
        self.widgets.linkBtn:setVisible(true)
        local linkText = self.widgets.linkBtn:getChild("linkText")
        config.linkText = "[color=#00C2FF]" .. GetS(300354) .. "[/color]"
        if linkText and config.linkText and type(config.linkText) == "string" then
          linkText:setText(config.linkText)
        end
      else
        self.widgets.linkBtn:setVisible(false)
      end
    end
    local itemSize = self.widgets.message:getSize()
    local listSize = self.widgets.textList:getSize()
    if self.textLength <= 102 then
      self.widgets.message:setSize(itemSize.width, 74)
      self.widgets.textList:setSize(listSize.width, 64)
      self.widgets.textList:setVerticalAlign(1)
      self.widgets.textList:setAlign(1)
      self:SetListTouchable(false)
    elseif self.textLength <= 120 then
      if config.course and #config.course > 0 then
        self.widgets.message:setSize(itemSize.width, 95)
        self.widgets.textList:setSize(listSize.width, 85)
      else
        self.widgets.message:setSize(itemSize.width, 74)
        self.widgets.textList:setSize(listSize.width, 64)
        self.widgets.textList:setVerticalAlign(1)
        self.widgets.textList:setAlign(1)
      end
      self:SetListTouchable(false)
    elseif self.textHeight <= self.max_textHeight then
      if config.course and #config.course > 0 then
        self.widgets.message:setSize(itemSize.width, self.textHeight + 14 + 21)
        self.widgets.textList:setSize(listSize.width, self.textHeight + 4 + 21)
      else
        self.widgets.message:setSize(itemSize.width, self.textHeight + 14)
        self.widgets.textList:setSize(listSize.width, self.textHeight + 4)
      end
      self:SetListTouchable(false)
    else
      if config.course and #config.course > 0 then
        self.widgets.message:setSize(itemSize.width, self.max_textHeight + 14 + 21)
        self.widgets.textList:setSize(listSize.width, self.max_textHeight)
      else
        self.widgets.message:setSize(itemSize.width, self.max_textHeight + 14)
        self.widgets.textList:setSize(listSize.width, self.max_textHeight)
      end
      self:SetListTouchable(true)
    end
  end
end

function TeachingMessageFrameNode:GetRichTextRealLength(contentStr)
  local richTextStr = string.gsub(contentStr, "%b[]", "")
  local richTextStrLength = string.len(richTextStr)
  return richTextStrLength
end

function TeachingMessageFrameNode:ShowTeachingDlg()
  if self.isOnShowDlg then
    return
  end
  local config = self.messageData
  if not config then
    return
  end
  local stepsData = config.course
  if not stepsData or type(stepsData) ~= "table" or #stepsData <= 0 then
    return
  end
  self.isOnShowDlg = true
  local param = {}
  param.standby1 = GetInst("TeachingMessagesData"):GetTeachingMessageReportType(config)
  param.standby2 = GetInst("TeachingMessagesData"):GetTeachingMessageReportID(config)
  param.standby4 = GetInst("TeachingMessagesData"):GetTeachingMessageReportTeachingkey(config)
  GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "Information", "click", param)
  if config.maxShowCount then
    GetInst("TeachingMessagesData"):SaveMessageLocalData(config.id, config, config.maxShowCount)
  end
  if not GetInst("MiniUIManager"):IsShown("TeachingAutoGen") then
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_videoplayer"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_teaching"
    })
    GetInst("MiniUIManager"):OpenUI("teachingsystemui", "miniui/miniworld/ugc_teaching", "TeachingAutoGen", {disableOperateUI = true})
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
    if teachingCtrl then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.show_teaching_dlg, config)
    end
  else
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
    if teachingCtrl then
      teachingCtrl:HideTeachingDlg()
    end
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_videoplayer"
    })
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_teaching"
    })
    GetInst("MiniUIManager"):OpenUI("teachingsystemui", "miniui/miniworld/ugc_teaching", "TeachingAutoGen", {disableOperateUI = true})
    local teachingCtrl = GetInst("MiniUIManager"):GetCtrl("Teaching")
    if teachingCtrl then
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.show_teaching_dlg, config)
    end
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    self.isOnShowDlg = false
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_action)
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
  end, 0.5, 0, 0, false)
end
