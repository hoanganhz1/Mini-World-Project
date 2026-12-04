local GameBaseSettingFrameView = ClassEx("GameBaseSettingFrameView")

function GameBaseSettingFrameView:Create(param)
  return ClassList.GameBaseSettingFrameView.new(param)
end

function GameBaseSettingFrameView:Init(param)
  self.root = param.root
  self.widgets = {}
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
  self._loader = UGCGetInst("GameBaseSetLoad")
  self.maxIndex = 0
  if self.root then
    local cid = 0
    if WorldMgr and WorldMgr.getFromWorldID then
      cid = WorldMgr:getFromWorldID()
    end
    GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_Exit, function(obj, context)
      local param = {}
      param.cid = cid
      param.standby1 = GetOptionData()
      if not param.standby1 then
        param.standby1 = ""
      end
      standReportEvent("5013", "MINI_ADVANCEDMODEDEVELOP_PLAYMETHOD", "PlayMode", "playmode_apply", param)
    end)
    self.widgets.left = self.root:getChild("left")
    if self.widgets.left then
      self.widgets.leftList = self.widgets.left:getChild("list")
      GetInst("MiniUIComponents"):setCallback(self.widgets.leftList, "GList.itemRenderer", function(comp, idx, obj)
        if self.LeftListItemRenderer then
          self:LeftListItemRenderer(comp, idx, obj)
        end
      end)
      self.evKeyLeftListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftList, UIEventType_ClickItem, function(obj, context)
        if self.LeftListClickItem then
          self:LeftListClickItem(obj, context)
        end
      end)
      self.evKeyLeftListRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftList, UIEventType_RightClickItem, function(obj, context)
        if self.LeftListClickItem then
          self:LeftListClickItem(obj, context)
        end
      end)
    end
    self.widgets.list = self.root:getChild("list")
    if self.widgets.list then
      self.evKeyContentListClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
        if self.ContentListClickItem then
          self:ContentListClickItem(obj, context)
        end
      end)
      self.evKeyContentListRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_RightClickItem, function(obj, context)
        if self.ContentListClickItem then
          self:ContentListClickItem(obj, context)
        end
      end)
      self.evKeyContentListScroll = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_Scroll, function(obj, context)
        if self.ContentListScroll then
          self:ContentListScroll()
        end
        GetInst("GameBaseSettingUIInterface"):ReleaseCombobox()
      end)
      GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list)
    end
    self.widgets.branch = self.root:getChild("list2")
    if self.widgets.branch then
      self.widgets.listBranch = self.widgets.branch:getChild("list")
      if self.widgets.listBranch then
        self.evKeyListBranchClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.listBranch, UIEventType_ClickItem, function(obj, context)
          if self.BranchListClickItem then
            self:BranchListClickItem(obj, context)
          end
        end)
        self.evKeyBranchListRightClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.listBranch, UIEventType_RightClickItem, function(obj, context)
          if self.BranchListClickItem then
            self:BranchListClickItem(obj, context)
          end
        end)
        GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.listBranch)
      end
      self.widgets.backBtn = self.widgets.branch:getChild("backBtn")
      self.evKeyBackBtnClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.backBtn, UIEventType_Click, function(obj, context)
        local curLayer = self.model:GetCurLayer()
        if curLayer == GameBaseSettingUtils.Layer.LAYER_1 then
          self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToMain)
        elseif curLayer == GameBaseSettingUtils.Layer.LAYER_2 then
          self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_SwitchToBranch, {isBack = true})
        end
      end)
      self.widgets.list2Title = self.widgets.branch:getChild("list2Title")
      self.widgets.branchOperBtn1 = self.widgets.branch:getChild("buttonOper1")
      self.evKeyBranchOperBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.branchOperBtn1, UIEventType_Click, function(obj, context)
        local isSelected = self.widgets.branchOperBtn1:isSelected()
        self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_BranchOper, {isSelected = isSelected})
      end)
      self.widgets.branchOperBtn2 = self.widgets.branch:getChild("buttonOper2")
      self.evKeyBranchOperBtn2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.branchOperBtn2, UIEventType_Click, function(obj, context)
        local branchConfig = self.model:GetCurBranchConfig()
        if branchConfig and branchConfig.operate then
          branchConfig:operate()
          self.msgHandler:dispatcher(GameBaseSettingUIDef.common.GameSetting_RefreshBranch)
        end
      end)
      self.widgets.restoreBtn = self.widgets.branch:getChild("restoreBtn")
      self.evKeyRestoreBtn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.restoreBtn, UIEventType_Click, function(obj, context)
        local branchConfig = self.model:GetCurBranchConfig()
        if branchConfig and branchConfig.operate then
          GetInst("GameBaseSettingUIInterface"):ShowMessageBox(GetS(301260), self, function()
            branchConfig:operate()
            if branchConfig.id == GameBaseSettingUtils.DetailView.SkyBoxAdvanced then
              self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_RESTORE_TEMPLATE)
              self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE)
            elseif branchConfig.id == GameBaseSettingUtils.DetailView.PostProcessAdvanced then
              self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_RESTORE_TEMPLATE)
              self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_CHANGE_TEMPLATE)
            end
          end)
        end
      end)
    end
    self.widgets.maskBtn = self.root:getChild("maskBtn")
    if self.widgets.maskBtn then
      self.evKeyMaskBtnClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.maskBtn, UIEventType_Click, function(obj, context)
        self:OnMaskBtnClicked()
      end)
    end
    local listBG = self.root:getChild("listBg")
    GetInst("GameBaseSettingUIInterface"):SetListLTUINode(listBG)
  end
end

function GameBaseSettingFrameView:InitView(model)
  self.model = model
  local parent = self.root
  if not self.numberInputNode then
    self.numberInputNode = ClassList.SettingNumberInput.new({
      parent = parent,
      mask = self.widgets.maskBtn
    })
  end
  if not self.menuTips then
    self.menuTips = ClassList.SettingMenuTips.new({
      parent = parent,
      mask = self.widgets.maskBtn
    })
  end
end

function GameBaseSettingFrameView:Refresh()
  self:RefreshLeftList()
  self:HideNumberInput()
  self:CloseColorBoard()
  self:HideMenuTips()
end

function GameBaseSettingFrameView:RefreshLeftList()
  if self.model then
    local leftListData = self.model:GetLeftListConfig()
    if type(leftListData) == "table" and 0 < #leftListData then
      self.widgets.leftList:setNumItems(#leftListData)
      self.widgets.leftList:setSelectedIndex(self.model:GetCurSelectIndex() - 1)
      self:CreateContentList()
    end
  end
end

function GameBaseSettingFrameView:LeftListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.model then
    local leftData = self.model:GetLeftListConfigByIndex(index)
    if leftData then
      local icon = leftData.icon
      local iconSelected = leftData.iconSelected
      local title = leftData.title
      item:setIcon(icon)
      item:setTitle(title)
      local title2 = item:getChild("title2")
      if title2 then
        title2:setText(title)
      end
      local selectIcon = item:getChild("selectIcon")
      if selectIcon then
        selectIcon:setIcon(iconSelected)
      end
    end
  end
end

function GameBaseSettingFrameView:RefreshListItem(index, item, cfg, navi, parameter)
  if item and cfg then
    if cfg.class2 then
      local classType = self._loader:GetClassTypeByUIType(cfg.class2)
      if not item.script then
        self:CreateItemScript(classType, index, item, cfg, navi, parameter, cfg.class2)
      else
        local componentId = self:CreateComponentId(classType, cfg.class2, index)
        local itemComponentId = item.script:GetComponentId()
        if componentId == itemComponentId then
        else
          item.script:OnRemove()
          self:CreateItemScript(classType, index, item, cfg, navi, parameter, cfg.class2)
        end
      end
    elseif cfg.uiType then
      local classType = self._loader:GetClassTypeByUIType(cfg.uiType)
      if not item.script then
        self:CreateItemScript(classType, index, item, cfg, navi, parameter, cfg.uiType)
      else
        local componentId = self:CreateComponentId(classType, cfg.uiType, index)
        local itemComponentId = item.script:GetComponentId()
        if componentId == itemComponentId then
          item.script:Refresh()
        else
          item.script:OnRemove()
          self:CreateItemScript(classType, index, item, cfg, navi, parameter, cfg.uiType)
        end
      end
    end
  end
end

function GameBaseSettingFrameView:CreateItemScript(classType, index, item, cfg, navi, parameter, uiType)
  item.script = classType.new({
    parent = self,
    root = item,
    config = cfg,
    navi = navi,
    param = parameter,
    deep = 1
  })
  local componentId = self:CreateComponentId(classType, uiType, index)
  item.script:SetComponentId(componentId)
end

function GameBaseSettingFrameView:CreateComponentId(classType, uiType, index)
  local curTab = self.model:GetCurSelectIndex()
  return "1_" .. classType.className .. "_" .. uiType .. "_" .. tostring(curTab) .. "_" .. tostring(index)
end

function GameBaseSettingFrameView:LeftListClickItem(obj, context)
  local selectedIndex = self.widgets.leftList:getSelectedIndex() + 1
  if selectedIndex == self.model:GetCurSelectIndex() then
    return
  end
  if RankSetData then
    if selectedIndex == 6 then
      RankSetData:OnLoadData()
    else
      RankSetData:FullshData()
    end
  end
  if EnvSetData then
    if selectedIndex == 1 then
      EnvSetData:OnLoadData()
    else
      EnvSetData:FullshData()
    end
  end
  self:ShowContentList()
  self.model:SetCurSelectIndex(selectedIndex)
  self:CreateContentList()
  GetInst("UGCCommon"):SendTeachingCourseMsg(22004 + selectedIndex)
  self:HideMenuTips()
end

function GameBaseSettingFrameView:ShowContentList()
  self.widgets.list:setVisible(true)
  self.widgets.branch:setVisible(false)
  self.model:SetCurLayer(GameBaseSettingUtils.Layer.ROOT)
  self:RemoveBranchList()
  self:SetContentListTouchable(true)
  self:HideNumberInput()
  self:CloseColorBoard()
end

function GameBaseSettingFrameView:CreateContentList()
  if self.widgets.list then
    self.widgets.list:removeChildren()
    local contentList = self.model:GetCurContentList()
    if contentList and type(contentList) == "table" and 0 < #contentList then
      for i = 1, #contentList do
        local cfg = self.model:GetCurContentConfigByIndex(i)
        local navi = self.model:GetClass2NavigationByIndex(i)
        local param = {}
        if #contentList == i then
          param.isLastItem = true
        end
        if cfg and navi then
          local item = self.widgets.list:addItemFromPool(cfg.URL)
          self:RefreshListItem(i, item, cfg, navi, param)
        end
      end
      self.widgets.list:scrollToView(0)
    end
  end
end

function GameBaseSettingFrameView:RefreshContentList()
  if self.widgets.list then
    local itemChilds = self.widgets.list:getChildren()
    for i = 1, #itemChilds do
      local item = itemChilds[i]
      local cfg = self.model:GetCurContentConfigByIndex(i)
      local navi = self.model:GetClass2NavigationByIndex(i)
      if item.script and item.script.Refresh and cfg and navi then
        local param = {}
        self:RefreshListItem(i, item, cfg, navi, param)
        item.script:Refresh()
      end
    end
  end
  self:SetContentListTouchable(true)
  self:HideNumberInput()
  self:CloseColorBoard()
end

function GameBaseSettingFrameView:ContentListClickItem(obj, context)
end

function GameBaseSettingFrameView:ShowBranchList()
  self.widgets.list:setVisible(false)
  self.widgets.branch:setVisible(true)
  local branchConfig = self.model:GetCurBranchConfig()
  if self.widgets.list2Title and branchConfig and branchConfig.text then
    self.widgets.list2Title:setText(branchConfig.text)
  end
  if self.widgets.branchOperBtn1 then
    self.widgets.branchOperBtn1:setSelected(false)
    if branchConfig and branchConfig.operateix and branchConfig.operateix == 1 then
      self.widgets.branchOperBtn1:setVisible(true)
    else
      self.widgets.branchOperBtn1:setVisible(false)
    end
  end
  if self.widgets.branchOperBtn2 then
    if branchConfig and branchConfig.operateix and branchConfig.operateix == 2 then
      self.widgets.branchOperBtn2:setVisible(true)
    else
      self.widgets.branchOperBtn2:setVisible(false)
    end
  end
  if self.widgets.restoreBtn then
    if branchConfig and branchConfig.operateix and branchConfig.operateix == 3 then
      self.widgets.restoreBtn:setVisible(true)
    else
      self.widgets.restoreBtn:setVisible(false)
    end
  end
  self:CreateBranchList()
  self:HideNumberInput()
  self:CloseColorBoard()
end

function GameBaseSettingFrameView:CreateBranchList()
  if self.widgets.listBranch then
    self.widgets.listBranch:removeChildren()
    local branchList = self.model:GetCurBranchList()
    if branchList and type(branchList) == "table" and 0 < #branchList then
      self.widgets.listBranch:addItemFromPool("ui://ugc_resourcesidebar/ItemEmpty")
      for i = 1, #branchList do
        local cfg = self.model:GetCurBranchConfigByIndex(i)
        local navi = self.model:GetBranchNavigationByIndex(i)
        local branchparam = self.model:GetCurBranchParam()
        local param = {}
        if branchparam then
          for key, value in pairs(branchparam) do
            param[key] = value
          end
        end
        if #branchList == i then
          param.isLastItem = true
        end
        if cfg and navi then
          local item = self.widgets.listBranch:addItemFromPool(cfg.URL)
          self:RefreshListItem(i, item, cfg, navi, param)
        end
      end
    end
  end
end

function GameBaseSettingFrameView:RemoveBranchList()
  if self.widgets.listBranch then
    local children = self.widgets.listBranch:getChildren()
    for i = 1, #children do
      local item = children[i]
      if item.script and item.script.OnRemove then
        item.script:OnRemove()
      end
    end
    self.widgets.listBranch:removeChildren()
  end
end

function GameBaseSettingFrameView:RefreshBranchList()
  if self.widgets.listBranch then
    local itemChilds = self.widgets.listBranch:getChildren()
    for i = 2, #itemChilds do
      local item = itemChilds[i]
      local cfg = self.model:GetCurBranchConfigByIndex(i - 1)
      local navi = self.model:GetBranchNavigationByIndex(i - 1)
      if item.script and item.script.Refresh and cfg and navi then
        local param = {}
        self:RefreshListItem(i - 1, item, cfg, navi, param)
        item.script:Refresh()
      end
    end
  end
  self:HideNumberInput()
  self:CloseColorBoard()
end

function GameBaseSettingFrameView:BranchListClickItem(obj, context)
end

function GameBaseSettingFrameView:OnRemove()
  local children = self.widgets.list:getChildren()
  for index, child in ipairs(children) do
    if child.script and child.script.OnRemove then
      child.script:OnRemove()
    end
  end
  children = self.widgets.listBranch:getChildren()
  for index, child in ipairs(children) do
    if child.script and child.script.OnRemove then
      child.script:OnRemove()
    end
  end
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.numberInputNode then
    self.numberInputNode:OnRemove()
  end
  if self.menuTips then
    self.menuTips:OnRemove()
  end
  self:UnRegisterEvent()
end

function GameBaseSettingFrameView:OnRemoveListItemEvent()
  local children = self.widgets.list:getChildren()
  for index, child in ipairs(children) do
    if child.script and child.script.OnRemove then
      child.script:OnRemove()
    end
  end
  children = self.widgets.listBranch:getChildren()
  for index, child in ipairs(children) do
    if child.script and child.script.OnRemove then
      child.script:OnRemove()
    end
  end
end

function GameBaseSettingFrameView:UnRegisterEvent()
  if self.evKeyLeftListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftList, self.evKeyLeftListClickItem)
    self.evKeyLeftListClickItem = nil
  end
  if self.evKeyLeftListRightClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftList, self.evKeyLeftListRightClickItem)
    self.evKeyLeftListRightClickItem = nil
  end
  if self.evKeyContentListClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.evKeyContentListClickItem)
    self.evKeyContentListClickItem = nil
  end
  if self.evKeyContentListRightClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.evKeyContentListRightClickItem)
    self.evKeyContentListRightClickItem = nil
  end
  if self.evKeyContentListScroll then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.evKeyContentListScroll)
    self.evKeyContentListScroll = nil
  end
  if self.evKeyListBranchClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.listBranch, self.evKeyListBranchClickItem)
    self.evKeyListBranchClickItem = nil
  end
  if self.evKeyBranchListRightClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.listBranch, self.evKeyBranchListRightClickItem)
    self.evKeyBranchListRightClickItem = nil
  end
  if self.evKeyBackBtnClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.backBtn, self.evKeyBackBtnClickItem)
    self.evKeyBackBtnClickItem = nil
  end
  if self.evKeyMaskBtnClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.maskBtn, self.evKeyMaskBtnClick)
    self.evKeyMaskBtnClick = nil
  end
end

function GameBaseSettingFrameView:ContentListScroll()
  self:HideNumberInput()
  self:CloseColorBoard()
  self:HideMenuTips()
end

function GameBaseSettingFrameView:HideNumberInput()
  if self.numberInputNode and self.numberInputNode:IsVisible() then
    self.numberInputNode:OnHide()
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.NUMBER_CLOSE_RES, {
      uiNode = self.numberInputNode.callUINode
    })
  end
end

function GameBaseSettingFrameView:CloseColorBoard()
  if GetInst("MiniUIManager"):IsShown("ColorBoardAutoGen") then
    GetInst("MiniUIManager"):HideUI("ColorBoardAutoGen")
  end
end

function GameBaseSettingFrameView:ShowMenuTips(param)
  if self.menuTips then
    self.menuTips:OnShow(param)
  end
end

function GameBaseSettingFrameView:HideMenuTips()
  if self.menuTips and self.menuTips:IsVisible() then
    self.menuTips:OnHide()
  end
end

function GameBaseSettingFrameView:ScrollToBottom()
  local curLayer = self.model:GetCurLayer()
  if curLayer == GameBaseSettingUtils.Layer.ROOT then
    local children = self.widgets.list:getChildren()
    local num = #children
    if 0 < num then
      self.widgets.list:scrollToView(num - 1, true)
    end
  else
    local children = self.widgets.listBranch:getChildren()
    local num = #children
    if 0 < num then
      self.widgets.listBranch:scrollToView(num - 1, true)
    end
  end
end

function GameBaseSettingFrameView:OnMaskBtnClicked()
  self:HideNumberInput()
  self:CloseColorBoard()
  self:HideMenuTips()
  self.widgets.maskBtn:setVisible(false)
end

function GameBaseSettingFrameView:SetContentListTouchable(bEnable)
  if self.widgets.list then
    local srollpane = self.widgets.list:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
    end
  end
end

function GameBaseSettingFrameView:SetBranchOperEnable(bEnable)
  self.widgets.branchOperBtn1:setTouchable(bEnable)
  self.widgets.branchOperBtn1:setAlpha(bEnable and 1 or 0.5)
  if false == bEnable then
    self.widgets.branchOperBtn1:setSelected(bEnable)
  end
end
