local ResourceSidebarMoreFrameNode = ClassEx("ResourceSidebarMoreFrameNode")

function ResourceSidebarMoreFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function ResourceSidebarMoreFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
  self:RefreshList()
end

function ResourceSidebarMoreFrameNode:InitData()
  self.data = {}
end

function ResourceSidebarMoreFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.moreList = self.root:getChild("itemList")
    self.widgets.moreItem = self.root:getChild("leftItem")
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.widgets.operation = self.root:getChild("operation")
    self.controller = self.root:getController("c1")
    self.shrinkController = self.widgets.shrinkBtn:getController("c1")
    local operation = self.root:getChild("operation")
    self.widgets.button_revoke = operation:getChild("button_revoke")
    self.widgets.button_recovery = operation:getChild("button_recovery")
    GetInst("MiniUIComponents"):setCallback(self.widgets.moreList, "GList.itemRenderer", function(comp, idx, obj)
      if self.MoreListItemRenderer then
        self:MoreListItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.moreList, UIEventType_ClickItem, function(obj, context)
      if self.MoreListClickItem then
        self:MoreListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.moreList, UIEventType_RightClickItem, function(obj, context)
      if self.MoreListClickItem then
        self:MoreListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
      self:RefreshController()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchbegin)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchbegin)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
  end
end

function ResourceSidebarMoreFrameNode:RefreshList()
  self:UpdateMoreLeftItem()
  local config = self.model:GetMoreConfig()
  if config then
    local num = #config
    self.widgets.moreList:setNumItems(num)
  end
end

function ResourceSidebarMoreFrameNode:MoreListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local data = self.model:GetMoreConfigByIndex(index)
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    self:UpdateMoreUI(item, data)
    item:setCustomData(index)
  end
end

function ResourceSidebarMoreFrameNode:MoreListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  if item then
    local index = item:getCustomData()
    if index == 1 then
      if GetInst("SceneEditorMsgHandler") then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_bag)
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5009", "MINI_ADVANCEDMODEMORE_RESOURCES", "-", "click")
    elseif index == 2 then
      if GetInst("SceneEditorMsgHandler") then
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.open_resource_pool, {
          lib = 1,
          pageIndex = 1,
          firstClassifyID = 5
        })
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5009", "MINI_ADVANCEDMODEMORE_UIEDITOR", "-", "click")
    elseif index == 3 then
      GongNengFrameDeveloperStoreBtn_OnClick()
      GetInst("UGCCommon"):UGCStandReportEvent("5013", "MINI_ADVANCEDMODEMORE_DEVELOPERSTORE", "-", "click")
    elseif index == 4 then
      CreateBackpackFrameOpenCreatorWikiBtn_OnClick()
      GetInst("UGCCommon"):UGCStandReportEvent("5009", "MINI_ADVANCEDMODEMORE_DEVELOPERCOLLEGE", "-", "click")
    end
  end
end

function ResourceSidebarMoreFrameNode:UpdateMoreLeftItem()
  self.widgets.moreItem:setTouchable(false)
  local normalIcon = self.widgets.moreItem:getChild("normalIcon")
  normalIcon:setIcon(string.format("ui://ugc_resourcesidebar/Image/icon_play_selected"))
  local selectedIcon = self.widgets.moreItem:getChild("selectIcon")
  selectedIcon:setIcon(string.format("ui://ugc_resourcesidebar/Image/icon_play_selected"))
end

function ResourceSidebarMoreFrameNode:UpdateMoreUI(item, data)
  local icon = item:getChild("icon")
  icon:setIcon(string.format("ui://ugc_resourcesidebar/Image/%s", data.icon))
  local txt = item:getChild("txt")
  txt:setText(data.title)
  local selectedIndex = self.controller:getSelectedIndex()
  local controller = item:getController("c1")
  if 0 == selectedIndex then
    controller:setSelectedIndex(0)
  else
    controller:setSelectedIndex(1)
  end
end

function ResourceSidebarMoreFrameNode:RefreshController(sIndex)
end

function ResourceSidebarMoreFrameNode:OnKeyDown(keyCode, ctrlIsDown, isDown)
end
