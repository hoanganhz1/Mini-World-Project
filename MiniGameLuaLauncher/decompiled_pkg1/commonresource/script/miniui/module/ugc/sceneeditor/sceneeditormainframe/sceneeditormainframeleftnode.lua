local SceneEditorMainframeLeftNode = ClassEx("SceneEditorMainframeLeftNode")

function SceneEditorMainframeLeftNode:Init(param)
  if param then
    self.root = param.root
  end
end

function SceneEditorMainframeLeftNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
  self:RefreshUI()
end

function SceneEditorMainframeLeftNode:InitData()
  self.data = {}
  self.data.tabConfig = {}
  self.data.tabConfig[SceneEditorUIDef.MAIN_TAB.TYPE_RES] = {
    title = GetS(300206),
    icon = ""
  }
  self.data.tabConfig[SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT] = {
    title = GetS(300106),
    icon = ""
  }
  self.data.tabConfig[SceneEditorUIDef.MAIN_TAB.TYPE_PLAY] = {
    title = GetS(3806),
    icon = ""
  }
  self.data.tabConfig[SceneEditorUIDef.MAIN_TAB.TYPE_MORE] = {
    title = GetS(9332),
    icon = ""
  }
end

function SceneEditorMainframeLeftNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.list = self.root:getChild("list")
    GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      if self.ListItemRenderer then
        self:ListItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.ListClickItem then
        self:ListClickItem(obj, context)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_RightClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.ListClickItem then
        self:ListClickItem(obj, context)
      end
    end)
  end
end

function SceneEditorMainframeLeftNode:RefreshUI()
  self:RefreshList()
  local param = {}
  param.tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  param.typeId = GetInst("SceneEditorUIDataCenter"):GetToolType()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_tabid, param)
end

function SceneEditorMainframeLeftNode:RefreshList()
  local num = #self.data.tabConfig
  self.widgets.list:setNumItems(num)
end

function SceneEditorMainframeLeftNode:ListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local config = self.data.tabConfig[index]
  if not config then
    return
  end
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    local icon = item:getChild("icon")
    icon:setIcon(string.format("ui://ugc_sceneeditor/image2/icon_tab_%d", index))
    local title = item:getChild("title")
    title:setText(config.title)
    local status = false
    local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
    if tabId == index then
      status = true
    end
    item:setSelected(status)
    local tabDisable = GetInst("SceneEditorUIDataCenter"):GetTabDisable()
    if tabDisable then
      item:setTouchable(false)
      icon:setColor({
        r = 204,
        g = 204,
        b = 204
      })
    else
      item:setTouchable(true)
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
    if index == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
      self.widgets.arrow = item:getChild("arrow")
      self.widgets.arrowbg = item:getChild("arrowbg")
      local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
      self.widgets.arrow:setVisible(tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES)
      self.widgets.arrowbg:setVisible(tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES)
      self.widgets.icon = icon
      self.widgets.title = title
    end
  end
end

function SceneEditorMainframeLeftNode:ListClickItem(obj, context)
  if GetInst("SceneEditorUIDataCenter"):GetTabDisable() then
    return
  end
  local selectedIndex = self.widgets.list:getSelectedIndex() + 1
  self:OnSelectTab(selectedIndex)
end

function SceneEditorMainframeLeftNode:OnSelectTab(selectedIndex, isOut)
  if isOut then
    self.widgets.list:setSelectedIndex(selectedIndex - 1)
  end
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  local toolType = GetInst("SceneEditorUIDataCenter"):GetToolType()
  if selectedIndex ~= tabId then
    GetInst("SceneEditorUIDataCenter"):SetTabId(selectedIndex)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_select_tabid, {tabId = selectedIndex, typeId = toolType})
    if selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
      GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_SELECT", "-", "click")
    elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_MORE then
      GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_MORE", "-", "click")
    elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_PLAY then
      GetInst("UGCCommon"):UGCStandReportEvent("5006", "MINI_ADVANCEDMODEDEVELOP_PLAYMETHOD", "-", "click")
    end
    if selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
      GetInst("UGCCommon"):SendTeachingCourseMsg(21001)
    elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
      GetInst("UGCCommon"):SendTeachingCourseMsg(21101)
    elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_PLAY then
      GetInst("UGCCommon"):SendTeachingCourseMsg(21201)
    elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_MORE then
      GetInst("UGCCommon"):SendTeachingCourseMsg(21301)
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
  elseif selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mapeditor_button_tool_down)
  end
  if self.widgets.arrow then
    self.widgets.arrow:setVisible(selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_RES)
  end
  if self.widgets.arrowbg then
    self.widgets.arrowbg:setVisible(selectedIndex == SceneEditorUIDef.MAIN_TAB.TYPE_RES)
  end
end

function SceneEditorMainframeLeftNode:OpenPlayModeUI()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/commonTexture"
  })
  GetInst("MiniUIManager"):OpenUI("devToolsMain", "miniui/miniworld/ugc_devTools", "DevToolsAutoGen")
end

function SceneEditorMainframeLeftNode:OnToolModeChanged(mode)
  local mode_build = 1
  local mode_brush = 2
  local mode_area = 3
  local path = "ui://ugc_sceneeditor/image2/icon_tool_build"
  local text = GetS(300206)
  if mode_build == mode then
    path = "ui://ugc_sceneeditor/image2/icon_tool_build"
    text = GetS(300206)
  elseif mode_brush == mode then
    path = "ui://ugc_sceneeditor/image2/icon_tool_brush"
    text = GetS(25006)
  elseif mode_area == mode then
    path = "ui://ugc_sceneeditor/image2/icon_tool_area"
    text = GetS(300105)
  end
  self:ChangeIconAndTitle(path, text)
end

function SceneEditorMainframeLeftNode:ChangeIconAndTitle(iconPath, title)
  if not self.widgets then
    return
  end
  if self.widgets.icon then
    self.widgets.icon:setIcon(iconPath)
  end
  if self.widgets.title then
    self.widgets.title:setText(title)
  end
end

function SceneEditorMainframeLeftNode:ChangeArrowScale(bShrink)
  if not self.widgets then
    return
  end
  if self.widgets.arrow then
    self.widgets.arrow:setScaleX(bShrink and -1 or 1)
  end
end
