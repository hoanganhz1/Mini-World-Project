local TeachingMessageListFrameNode = ClassEx("TeachingMessageListFrameNode")

function TeachingMessageListFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingMessageListFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingMessageListFrameNode:InitData()
  self.click_tipsBtn_key = nil
  self.click_teachingBtn_key = nil
  self.teachingData = nil
  self.tipsData = nil
  self.click_linkBtn_keys = {}
  self.tabType = {teaching = 1, tips = 2}
  self.tabSelectedColor = {
    r = 0,
    g = 194,
    b = 255
  }
  self.tabNomalColor = {
    r = 255,
    g = 255,
    b = 255
  }
  self.baseListWidth = nil
  self.baseTipsItemHeight = nil
  self.selectedTab = nil
  self.tipsTotalHeight = 0
  self.pictureStatus = {
    error = 1,
    loading = 2,
    normal = 3
  }
end

function TeachingMessageListFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.teachingNode = self.root:getChild("teachingNode")
    self.widgets.academyBtn = self.widgets.teachingNode:getChild("academyBtn")
    self.widgets.academyBtn:setTitle(GetS(1000406) .. ">")
    if isAbroadEvn() then
      self.widgets.academyBtn:setVisible(false)
    end
    self.widgets.teachingList = self.widgets.teachingNode:getChild("teachingList")
    self.widgets.teachingBtn = self.root:getChild("teachingBtn")
    self.widgets.tipsBtn = self.root:getChild("tipsBtn")
    self.widgets.tipsList = self.root:getChild("tipsList")
    self.widgets.noDataText = self.root:getChild("noDataText")
  end
  self:RegisterEvents()
  self:SetBaseListWidth()
end

function TeachingMessageListFrameNode:OnRemove()
  self:UnRegisterEvents()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.inited = false
  self.widgets = {}
  self.teachingData = nil
  self.tipsData = nil
  self.baseListWidth = nil
  self.selectedTab = nil
  self.tipsTotalHeight = 0
end

function TeachingMessageListFrameNode:RegisterEvents()
  if self.widgets.teachingBtn then
    self.click_teachingBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.teachingBtn, UIEventType_Click, function(obj, context)
      if self.selectedTab == self.tabType.teaching then
        return
      end
      self:RefreshTeachingList()
    end)
  end
  if self.widgets.tipsBtn then
    self.click_tipsBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tipsBtn, UIEventType_Click, function(obj, context)
      if self.selectedTab == self.tabType.tips then
        return
      end
      self:RefreshTipsList()
    end)
  end
  if self.widgets.teachingList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.teachingList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TeachingListItemRenderer then
        self:TeachingListItemRenderer(comp, idx, obj)
      end
    end)
    self.click_teachingCell_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.teachingList, UIEventType_ClickItem, function(obj, context)
      if self.TeachingListClickItem then
        self:TeachingListClickItem(obj, context)
      end
    end)
  end
  if self.widgets.tipsList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.tipsList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TipsListItemRenderer then
        self:TipsListItemRenderer(comp, idx, obj)
      end
    end)
  end
  if self.widgets.academyBtn then
    self.click_academyBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.academyBtn, UIEventType_Click, function(obj, context)
      self:ClickAcademyBtn()
    end)
  end
end

function TeachingMessageListFrameNode:UnRegisterEvents()
  if self.widgets.teachingBtn and self.click_teachingBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.teachingBtn, self.click_teachingBtn_key)
    self.click_teachingBtn_key = nil
  end
  if self.widgets.tipsBtn and self.click_tipsBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.tipsBtn, self.click_tipsBtn_key)
    self.click_tipsBtn_key = nil
  end
  if self.widgets.teachingList and self.click_teachingCell_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.teachingList, self.click_teachingCell_key)
    self.click_teachingCell_key = nil
  end
  if self.click_academyBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.academyBtn, self.click_academyBtn_key)
    self.click_academyBtn_key = nil
  end
  for k, v in pairs(self.click_linkBtn_keys) do
    if k and v then
      GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
    end
  end
  self.click_linkBtn_keys = {}
end

function TeachingMessageListFrameNode:SetBaseListWidth()
  if self.widgets.teachingList then
    self.baseListWidth = self.widgets.teachingList:getSize().width
  end
end

function TeachingMessageListFrameNode:CloseUI()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame)
end

function TeachingMessageListFrameNode:HideUI()
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.hide_message_frame_with_action)
end

function TeachingMessageListFrameNode:SetListTouchable(bEnable)
  if self.widgets.tipsList then
    local srollpane = self.widgets.tipsList:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
      srollpane:setMouseWheelEnabled(bEnable)
    end
  end
end

function TeachingMessageListFrameNode:ShowNoDataText(textStr)
  if self.widgets.noDataText then
    self.widgets.noDataText:setVisible(true)
    self.widgets.noDataText:setText(textStr)
  end
  if self.widgets.tipsList then
    self.widgets.tipsList:setVisible(false)
  end
  if self.widgets.teachingNode then
    self.widgets.teachingNode:setVisible(false)
  end
end

function TeachingMessageListFrameNode:HideNoDataText()
  if self.widgets.noDataText then
    self.widgets.noDataText:setVisible(false)
  end
end

function TeachingMessageListFrameNode:SetTabBtnSelectedByType(tabType)
  if not tabType then
    return
  end
  if self.widgets.tipsBtn and self.widgets.teachingBtn then
    if tabType == self.tabType.teaching then
      self:SetTabBtnSelectedStyle(false, self.widgets.tipsBtn)
      self:SetTabBtnSelectedStyle(true, self.widgets.teachingBtn)
    elseif tabType == self.tabType.tips then
      self:SetTabBtnSelectedStyle(true, self.widgets.tipsBtn)
      self:SetTabBtnSelectedStyle(false, self.widgets.teachingBtn)
    end
  end
  self.selectedTab = tabType
end

function TeachingMessageListFrameNode:SetTabBtnSelectedStyle(isSelected, btn)
  if btn then
    local iconOff = btn:getChild("icon_off")
    local iconOn = btn:getChild("icon_on")
    local text = btn:getChild("text")
    local blue_bar = btn:getChild("blue_bar")
    if not (iconOff and iconOn and text) or not blue_bar then
      return
    end
    if isSelected then
      iconOff:setVisible(false)
      iconOn:setVisible(true)
      blue_bar:setVisible(true)
      text:setColor(self.tabSelectedColor)
    else
      iconOff:setVisible(true)
      iconOn:setVisible(false)
      blue_bar:setVisible(false)
      text:setColor(self.tabNomalColor)
    end
  end
end

function TeachingMessageListFrameNode:ShowList(isShowTips)
  local tipsData = GetInst("TeachingMessagesData"):GetMessages()
  local teachingData = GetInst("TeachingMessagesData"):GetTeachingGuideListData()
  if tipsData and 0 < #tipsData then
    self:RefreshTipsList()
  elseif teachingData and 0 < #teachingData then
    self:RefreshTeachingList()
  else
    self:RefreshTipsList()
  end
end

function TeachingMessageListFrameNode:RefreshTipsList()
  local tipsData = GetInst("TeachingMessagesData"):GetMessages()
  self:SetTabBtnSelectedByType(self.tabType.tips)
  if not tipsData or type(tipsData) ~= "table" or #tipsData <= 0 then
    self:ShowNoDataText(GetS(300274))
    return
  end
  self.tipsData = tipsData
  self:ShowTipsList()
  if self.widgets.tipsList then
    local listSize = self.widgets.tipsList:getSize()
    self.tipsTotalHeight = 0
    self.widgets.tipsList:setNumItems(#tipsData)
    if self.baseListWidth then
      if self.tipsTotalHeight <= listSize.height then
        self.widgets.tipsList:setSize(self.baseListWidth, listSize.height)
      else
        self.widgets.tipsList:setSize(self.baseListWidth + 11, listSize.height)
      end
    end
  end
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.chang_tab, true)
end

function TeachingMessageListFrameNode:ShowTipsList()
  self:HideNoDataText()
  if self.widgets.tipsList then
    self.widgets.tipsList:setVisible(true)
  end
  if self.widgets.teachingNode then
    self.widgets.teachingNode:setVisible(false)
  end
end

function TeachingMessageListFrameNode:TipsListItemRenderer(comp, idx, obj)
  local index = idx + 1
  if not self.tipsData or type(self.tipsData) ~= "table" or #self.tipsData <= 0 then
    return
  end
  local config = self.tipsData[index]
  if not config then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    local itemSize = item:getSize()
    item:setSize(itemSize.width, 80)
    local contentText = item:getChild("content")
    if config.content and type(config.content) == "string" then
      local contentStr = config.content
      if contentText then
        contentText:setText(contentStr)
        local contentTextSize = contentText:getSize()
        local textLength = self:GetRichTextRealLength(contentStr)
        local twoLineLength = self:GetTextTwoLineLength(contentText)
        if textLength <= twoLineLength - 21 then
          item:setSize(itemSize.width, 80)
        elseif textLength <= twoLineLength - 6 then
          if config.course and type(config.course) == "table" and 0 < #config.course then
            item:setSize(itemSize.width, 105)
          else
            item:setSize(itemSize.width, 80)
          end
        elseif config.course and type(config.course) == "table" and 0 < #config.course then
          item:setSize(itemSize.width, contentTextSize.height + 23 + 25)
        else
          item:setSize(itemSize.width, contentTextSize.height + 23)
        end
      end
    end
    local linkBtn = item:getChild("linkBtn")
    if linkBtn then
      if config.course and type(config.course) == "table" and 0 < #config.course then
        linkBtn:setVisible(true)
        linkBtn:setCustomData(config)
        local linkText = linkBtn:getChild("linkText")
        config.linkText = "[color=#00C2FF]" .. GetS(300354) .. "[/color]"
        if linkText and config.linkText and type(config.linkText) == "string" then
          linkText:setText(config.linkText)
        end
        if self.click_linkBtn_keys[linkBtn] then
          GetInst("MiniUIEventDispatcher"):removeEventListener(linkBtn, self.click_linkBtn_keys[linkBtn])
          self.click_linkBtn_keys[linkBtn] = nil
        end
        if linkBtn then
          self.click_linkBtn_keys[linkBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(linkBtn, UIEventType_Click, function(obj, context)
            self:ShowTeachingDlg(obj:getCustomData())
          end)
        end
      else
        linkBtn:setVisible(false)
      end
    end
    self.tipsTotalHeight = self.tipsTotalHeight + item:getSize().height + 8
  end
end

function TeachingMessageListFrameNode:RefreshTeachingList()
  local teachingData = GetInst("TeachingMessagesData"):GetTeachingGuideListData()
  self:SetTabBtnSelectedByType(self.tabType.teaching)
  if not teachingData or type(teachingData) ~= "table" or #teachingData <= 0 then
    self:ShowNoDataText(GetS(300275))
    return
  end
  self.teachingData = teachingData
  self:ShowTeachingList()
  if self.widgets.teachingList then
    local listSize = self.widgets.teachingList:getSize()
    if self.baseListWidth then
      if #teachingData <= 8 then
        self.widgets.teachingList:setSize(self.baseListWidth, listSize.height)
      else
        self.widgets.teachingList:setSize(self.baseListWidth + 11, listSize.height)
      end
    end
    self.widgets.teachingList:setNumItems(#teachingData)
  end
  GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "help", "view")
  GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.chang_tab, false)
end

function TeachingMessageListFrameNode:ShowTeachingList()
  self:HideNoDataText()
  if self.widgets.tipsList then
    self.widgets.tipsList:setVisible(false)
  end
  if self.widgets.teachingNode then
    self.widgets.teachingNode:setVisible(true)
  end
end

function TeachingMessageListFrameNode:TeachingListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local customData = {}
  customData.index = index
  if not self.teachingData or type(self.teachingData) ~= "table" or #self.teachingData <= 0 then
    return
  end
  local config = self.teachingData[index]
  if not config then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    local image = item:getChild("image")
    local errorFrame = item:getChild("error")
    self:SetPicture(config.image, image, errorFrame, customData)
    item:setCustomData(customData)
  end
end

function TeachingMessageListFrameNode:TeachingListClickItem(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GButton")
  if cell then
    local customData = cell:getCustomData()
    local config = self.teachingData[customData.index]
    if customData and customData.isError then
      local image = cell:getChild("image")
      local errorFrame = cell:getChild("error")
      self:SetPicture(config.image, image, errorFrame, customData)
      cell:setCustomData(customData)
    else
      local param = {}
      param.standby1 = GetInst("TeachingMessagesData"):GetTeachingReportTitle(config)
      GetInst("UGCCommon"):UGCStandReportEvent("5014", "MINI_ADVANCEDMODE_TUTORIAL", "help", "click", param)
      self:ShowTeachingDlg(config)
    end
  end
end

function TeachingMessageListFrameNode:ShowPictureErrorFrame(errorFrame, type)
  if errorFrame then
    errorFrame:setVisible(true)
    local image = errorFrame:getChild("image")
    local text = errorFrame:getChild("text")
    local icon_loading = errorFrame:getChild("icon_loading")
    if type == self.pictureStatus.error then
      image:setVisible(true)
      text:setVisible(true)
      icon_loading:setVisible(false)
    elseif type == self.pictureStatus.loading then
      image:setVisible(false)
      text:setVisible(false)
      icon_loading:setVisible(true)
    else
      errorFrame:setVisible(false)
    end
  end
end

function TeachingMessageListFrameNode:SetPicture(url, icon, errorFrame, data)
  if not url or type(url) ~= "string" or url == "" then
    if icon then
      icon:setVisible(false)
    end
    self:ShowPictureErrorFrame(errorFrame, self.pictureStatus.error)
    data.isError = true
    return
  end
  self:ShowPictureErrorFrame(errorFrame, self.pictureStatus.loading)
  GetInst("TeachingNetwork"):DownloadImg(url, function(filePath)
    if tolua.isnull(icon) or tolua.isnull(errorFrame) then
      return
    end
    if filePath then
      if icon then
        icon:setURL(filePath)
        icon:setVisible(true)
      end
      self:ShowPictureErrorFrame(errorFrame, self.pictureStatus.normal)
      data.isError = false
    else
      if icon then
        icon:setVisible(false)
      end
      self:ShowPictureErrorFrame(errorFrame, self.pictureStatus.error)
      data.isError = true
    end
  end)
end

function TeachingMessageListFrameNode:GetRichTextRealLength(contentStr)
  local richTextStr = string.gsub(contentStr, "%b[]", "")
  local richTextStrLength = string.len(richTextStr)
  return richTextStrLength
end

function TeachingMessageListFrameNode:GetTextTwoLineLength(contentText)
  local fontSize = contentText:getFontSize()
  local textSize = contentText:getSize()
  return math.floor(textSize.width / fontSize * 2 * 3)
end

function TeachingMessageListFrameNode:ClampRichTextString(originStr, resultStr)
  local firstIndexOrigin, endIndexOrigin, firstIndexResult, endIndexResult, colorStr
  local startIndexOrigin = 1
  local startIndexResult = 1
  local arrayIndex = 1
  local resultStrArray = {}
  repeat
    firstIndexOrigin, endIndexOrigin = string.find(originStr, "%[.-%[/.-%]", startIndexOrigin)
    if firstIndexOrigin and endIndexOrigin then
      resultStrArray[arrayIndex] = string.sub(resultStr, startIndexResult, firstIndexOrigin - 1)
      arrayIndex = arrayIndex + 1
      resultStr = string.sub(resultStr, firstIndexOrigin)
      local strContent = string.match(originStr, "%](.-)%[/.-%]", startIndexOrigin)
      local replaceStr = string.sub(originStr, firstIndexOrigin, endIndexOrigin)
      resultStr = string.gsub(resultStr, strContent, replaceStr, 1)
      firstIndexResult, endIndexResult = string.find(resultStr, "%[.-%[/.-%]", startIndexResult)
      if firstIndexResult and endIndexResult then
        resultStrArray[arrayIndex] = string.sub(resultStr, startIndexResult, endIndexResult)
        if endIndexResult < string.len(resultStr) then
          resultStr = string.sub(resultStr, endIndexResult + 1)
        else
          resultStr = ""
        end
      end
      arrayIndex = arrayIndex + 1
      originStr = string.sub(originStr, endIndexOrigin + 1)
    end
  until not firstIndexOrigin or not endIndexOrigin
  local resultStrTemp = ""
  local length = #resultStrArray
  for idxArray = 1, length do
    resultStrTemp = resultStrTemp .. resultStrArray[idxArray]
  end
  resultStrTemp = resultStrTemp .. resultStr
  return resultStrTemp
end

function TeachingMessageListFrameNode:ShowTeachingDlg(config)
  if self.isOnShowDlg then
    return
  end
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

function TeachingMessageListFrameNode:ClickAcademyBtn()
  local url = "https://dev-wiki.mini1.cn/cyclopdeia?wikiMenuId=1" .. "&portrait=1"
  open_http_link(url, "posting")
end
