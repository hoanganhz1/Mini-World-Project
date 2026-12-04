local ResourceSidebarResListNode = ClassEx("ResourceSidebarResListNode")
local NewEditType = {
  [1] = {
    ID = 1,
    DefaultID = 4094,
    key = "block",
    getdef = function(id)
      return BlockDefCsv:get(id, false)
    end
  },
  [2] = {
    ID = 2,
    DefaultID = 4000,
    key = "actor",
    getdef = function(id)
      return MonsterCsv:get(id)
    end
  },
  [3] = {
    ID = 3,
    DefaultID = nil,
    key = "item",
    getdef = function(id)
      return ItemDefCsv:get(id)
    end
  },
  [4] = "",
  [5] = "customui",
  [6] = {
    ID = 7,
    DefaultID = 1001000,
    key = "status",
    getdef = function(id)
      return DefMgr:getStatusDef(id)
    end
  },
  [7] = {
    ID = 6,
    DefaultID = 4000,
    key = "plot",
    getdef = function(id)
      return ModEditorMgr:getNpcPlotDefById(id) or DefMgr:getNpcPlotDef(id)
    end
  },
  [8] = {
    ID = 4,
    DefaultID = 1000,
    key = "craft",
    getdef = function(id)
      return DefMgr:getCraftingDef(id)
    end
  },
  [9] = {
    ID = 5,
    DefaultID = 100,
    key = "furnace",
    getdef = function(id)
      return DefMgr:getFurnaceDef(id)
    end
  },
  [10] = "modpkg",
  [16] = "object"
}

function ResourceSidebarResListNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function ResourceSidebarResListNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
  self:RefreshLeftList()
  self:RefreshStyleList(false)
  self:RefreshItemList()
  self:RefreshSelectingMode()
  self:onControllerChanged()
  self:RefreshDeleteBlockBtnStatus()
end

function ResourceSidebarResListNode:InitData()
  self.data = {}
  self.data.touchable = true
  self.data.minDragInterval = 20
end

function ResourceSidebarResListNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.leftFrame = self.root:getChildByPath("left")
    self.widgets.leftFrame:setVisible(true)
    self.widgets.typeList = self.widgets.leftFrame:getChild("list")
    self.widgets.resgroup = self.widgets.leftFrame:getChild("group")
    self.widgets.objgroup = self.widgets.leftFrame:getChild("group2")
    self.widgets.tubesBtn = self.widgets.leftFrame:getChild("group"):getChild("tubesBtn")
    self.widgets.searchBtn = self.widgets.resgroup:getChild("searchBtn")
    self.widgets.bagBtn = self.widgets.resgroup:getChild("bagBtn")
    self.widgets.styleList = self.root:getChild("styleList")
    self.widgets.styleList:setVisible(true)
    self.widgets.itemList = self.root:getChild("itemList")
    self.widgets.itemList:setVisible(true)
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.widgets.operation = self.root:getChild("operation")
    self.controller = self.root:getController("c1")
    self.shrinkController = self.widgets.shrinkBtn:getController("c1")
    self.widgets.button_revoke = self.widgets.operation:getChild("button_revoke")
    self.widgets.button_recovery = self.widgets.operation:getChild("button_recovery")
    self:SetRevokeBtnEnabled({back = 0, forward = 0})
    self.widgets.deleteBtn = self.root:getChild("deleteBtn")
    self:RefreshDeleteBlockBtnStatus()
    self.widgets.bg = self.root:getChild("bg")
    self.widgets.bg:setVisible(true)
    self.widgets.listBg = self.root:getChild("listBg")
    self.widgets.listBg:setVisible(true)
    self.widgets.editItem = self.root:getChild("editItem")
    self.widgets.editItem:setVisible(false)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.editItem, UIEventType_Click, function(obj, context)
      if self.OnEditItemDown then
        self:OnEditItemDown()
      end
    end)
    GetInst("MiniUIComponents"):setCallback(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TypeListItemRenderer then
        self:TypeListItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.TypeListClickItem then
        self:TypeListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_RightClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.TypeListClickItem then
        self:TypeListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIComponents"):setCallback(self.widgets.styleList, "GList.itemRenderer", function(comp, idx, obj)
      if self.StyleListItemRenderer then
        self:StyleListItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_ClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.StyleListClickItem then
        self:StyleListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.styleList, UIEventType_RightClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.StyleListClickItem then
        self:StyleListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    self.widgets.itemList:setVirtual()
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.itemList)
    GetInst("MiniUIComponents"):setCallback(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ItemListItemRenderer then
        self:ItemListItemRenderer(comp, idx, obj)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_ClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.ItemListClickItem then
        self:ItemListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.itemList, UIEventType_RightClickItem, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      if self.ItemListClickItem then
        self:ItemListClickItem(obj, context)
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.tubesBtn, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_tubesstate)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchBtn, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      self:RefreshController(0)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_search)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.bagBtn, UIEventType_Click, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_bag)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
      self:UpdateShrinkState()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        self:ShowRevokeTip()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchbegin)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        self:ShowRecoveryTip()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchbegin)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.deleteBtn, UIEventType_Click, function(obj, context)
      local isDelete = self.widgets.deleteBtn:isSelected()
      self:OnDeleteBtnDown(isDelete)
      local param = {}
      if isDelete then
        param.standby1 = 1
      else
        param.standby1 = 2
      end
      GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_FUNCTIONBUTTON", "Delete", "click", param)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.operation, UIEventType_GearStop, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_operation_pos_anim_end)
    end)
  end
  local datalist = self.model:GetResStyleData()
  local index = self.model:GetResSelectedItemIndex()
  self.model:SetResSelectedItemIndex(index)
end

function ResourceSidebarResListNode:ShowRevokeTip()
  if self.revokeVisible == true then
    SetNotHideSceneEditorCenterTip()
    SceneEditorShowCenterTip(GetS(300302), false, nil, true)
  end
end

function ResourceSidebarResListNode:ShowRecoveryTip()
  if self.recoveryVisible == true then
    SetNotHideSceneEditorCenterTip()
    SceneEditorShowCenterTip(GetS(300303), false, nil, true)
  end
end

function ResourceSidebarResListNode:RefreshController(sIndex)
  if self.parent and true == self.parent.isSearching then
    return
  end
  if self.controller then
    local selectedIndex = self.controller:getSelectedIndex()
    if sIndex and sIndex == selectedIndex then
      return
    end
    local index = 0
    if 0 == selectedIndex then
      index = 1
    end
    self.controller:setSelectedIndex(index)
    if self.shrinkController then
      self.shrinkController:setSelectedIndex(index)
    end
    if not self.onSlideThreadpool then
      self.onSlideThreadpool = true
      local _self = self
      threadpool:work(function()
        threadpool:wait(0.15)
        if _self then
          local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
          if tabId == SceneEditorUIDef.MAIN_TAB.TYPE_RES then
            _self:SlideToSelectedIndex(_self.model:GetResSelectedItemIndex())
          end
        end
      end)
    end
    self:onControllerChanged()
  end
end

function ResourceSidebarResListNode:RemoveEffects()
  if self.widgets.itemList then
    self.widgets.itemList:setNumItems(0)
  end
end

function ResourceSidebarResListNode:RefreshLeftList()
  local num = 0
  local config = self.model:GetResTypeConfig()
  if config then
    num = #config
  end
  self.widgets.typeList:setNumItems(num)
  local curTypeId = self.model:GetCurTypeId()
  local index = curTypeId
  if num < index then
    index = num
    self.model:SetCurTypeId(index)
  end
  self.widgets.typeList:setSelectedIndex(index - 1)
end

function ResourceSidebarResListNode:TypeListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    local id = index
    local config = self.model:GetResTypeConfigByIndex(index)
    if config then
      id = config.classifyID
    end
    local normalIcon = item:getChild("normalIcon")
    normalIcon:setIcon(string.format("ui://ugc_resourcesidebar/Image/icon_type_%d_normal", id))
    local selectIcon = item:getChild("selectIcon")
    selectIcon:setIcon(string.format("ui://ugc_resourcesidebar/Image/icon_type_%d_selected", id))
  end
end

function ResourceSidebarResListNode:TypeListClickItem(obj, context)
  local selectedIndex = self.widgets.typeList:getSelectedIndex() + 1
  if selectedIndex == self.model:GetCurTypeId() then
    self:RefreshController()
    return
  end
  self.model:SetCurTypeId(selectedIndex)
  local config = self.model:GetResTypeConfigByIndex(selectedIndex)
  if config and config.classifyString then
    SceneEditorShowCenterTip(config.classifyString, false, nil, true)
  end
  self:RefreshStyleList(true)
  local toolType = GetInst("SceneEditorUIDataCenter"):GetToolType()
  if toolType == SceneEditorUIDef.FUNCTION_BTN.BUILD then
    GetInst("UGCCommon"):SendTeachingCourseMsg(22000 + selectedIndex)
  end
end

function ResourceSidebarResListNode:RefreshStyleList(bFresh)
  local num = 0
  local data = self.model:GetResStyleConfig()
  if data then
    num = #data
  end
  self.widgets.styleList:setNumItems(num)
  local curStyleId = self.model:GetCurStyleId()
  self.widgets.styleList:setSelectedIndex(curStyleId - 1)
  if bFresh then
    self:RefreshItemList()
  end
end

function ResourceSidebarResListNode:StyleListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local config = self.model:GetResStyleConfigByIndex(index)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and config then
    self:UpdateTypeUI(item, config)
  end
end

function ResourceSidebarResListNode:StyleListClickItem(obj, context)
  local selectedIndex = self.widgets.styleList:getSelectedIndex() + 1
  if selectedIndex == self.model:GetCurStyleId() then
    return
  end
  self.model:SetCurStyleId(selectedIndex)
  local data = self.model:GetResStyleData()
  local itemIndex = self.model:GetResSelectedItemIndex()
  self:RefreshItemList(itemIndex, data)
  local config = self.model:GetResStyleConfigByIndex(selectedIndex)
  if config then
    local curTypeId = self.model:GetCurTypeId()
    local tConfig = self.model:GetResTypeConfigByIndex(curTypeId)
    if tConfig and config.classifyString == GetS(4544) then
      local eventTb = {}
      local num = 0
      local data = self.model:GetResStyleData()
      if data then
        num = #data
      end
      eventTb.standby1 = tConfig.classifyID
      eventTb.standby2 = num - 1
      GetInst("UGCCommon"):UGCStandReportEvent("5007", "MINI_ADVANCEDMODECONSTRRCT_LIBRARY", "Custom", "click", eventTb)
    end
  end
  local toolType = GetInst("SceneEditorUIDataCenter"):GetToolType()
  if toolType == SceneEditorUIDef.FUNCTION_BTN.BUILD and 5 <= selectedIndex then
    GetInst("UGCCommon"):SendTeachingCourseMsg(23001 + selectedIndex - 5)
  end
end

function ResourceSidebarResListNode:UpdateTypeUI(item, data)
  if item and data then
    item:setIcon(string.format("ui://ugc_common/icon/icon_style_%d", data.classifyID))
    item:setTitle(data.classifyString)
    local icon = item:getChild("icon")
    icon:setColor({
      r = 101,
      g = 127,
      b = 153
    })
  end
end

function ResourceSidebarResListNode:SlideToSelectedIndex(index)
  self.onSlideThreadpool = false
  self.model:SetResSelectedItemIndex(index)
  if UGCModeMgr and UGCModeMgr:GetToolType() == UGCTOOLTYPE_REMOVEBLOCK then
    self.widgets.itemList:setSelectedIndex(-1)
  else
    self.widgets.itemList:setSelectedIndex(index - 1)
  end
  if index - 1 >= 0 then
    self.widgets.itemList:scrollToView(index - 1, false)
    self.lastItemIndex = index
  end
end

function ResourceSidebarResListNode:RefreshItemList(index, data)
  local num = 0
  local data = data or self.model:GetResStyleData()
  if data then
    num = #data
  end
  self.widgets.itemList:setNumItems(num)
  if index then
    self.model:setCurItemIDByIndex(index)
  else
    index = self.model:GetResSelectedItemIndex()
  end
  if self.model:IsSelectingMode() then
    local id = self.model:GetSelectingId()
    local typeId = self.model:GetCurTypeId()
    local styleId = self.model:GetCurStyleId()
    local secondClassify, firstClassify = GetInst("ResourceLibDataManager"):GetSecondClassifyByResourceID(id, 1)
    local styleId2 = self.model:GetResStyleIdBySecondClassify(secondClassify)
    self:SlideToSelectedIndex(index)
    if firstClassify == typeId and styleId == styleId2 then
    else
      self.widgets.itemList:setSelectedIndex(-1)
    end
  elseif self.model:IsNewSelectingMode() then
    local data = self.model:GetResStyleDataByIndex(index)
    if data and data.resourceID then
      self.model:SetSelectingId(data.resourceID)
      local callback = self.model:GetSelectingCallback()
      if callback then
        callback(data.resourceID)
      end
    end
    if index and 0 < index and 0 < num then
      self:SlideToSelectedIndex(index)
    end
  elseif index and 0 < index and 0 < num then
    self:SlideToSelectedIndex(index)
  end
end

function ResourceSidebarResListNode:ItemListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local data = self.model:GetResStyleDataByIndex(index)
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    local checkState = self.model:GetResSelectedItemIndex() == index
    self:UpdateItemUI(item, data, checkState)
  end
end

function ResourceSidebarResListNode:UpdateItemUI(item, data, checkState)
  if not item or not data then
    return
  end
  local model = item:getChild("model")
  model:setVisible(false)
  local bg2 = item:getChild("model_bg")
  bg2:setVisible(false)
  local bg = item:getChild("bg")
  bg:setColor({
    r = 224,
    g = 233,
    b = 242
  })
  if data.add then
    bg:setColor({
      r = 224,
      g = 233,
      b = 242
    })
    local icon = item:getChild("icon")
    if icon then
      icon:setVisible(false)
    end
    local lock = item:getChild("lock")
    if lock then
      lock:setVisible(false)
    end
    local edit = item:getChild("edit")
    if edit then
      edit:setVisible(false)
    end
    local add = item:getChild("add")
    if add then
      add:setVisible(true)
    end
    local icon_color = item:getChild("color")
    if icon_color then
      icon_color:setVisible(false)
    end
    return
  end
  local add = item:getChild("add")
  if add then
    add:setVisible(false)
  end
  local icon = item:getChild("icon")
  if icon then
    icon:setVisible(true)
  end
  self:RefreshItemIcon(icon, data)
  local title = item:getChild("title")
  if title and data.resourceName then
    title:setText(data.resourceName)
  end
  if bg then
    if data.secondClassify % 10 == 9 then
      bg:setColor({
        r = 188,
        g = 213,
        b = 240
      })
    elseif data.colorId == 2 then
      bg:setColor({
        r = 188,
        g = 213,
        b = 240
      })
    else
      bg:setColor({
        r = 224,
        g = 233,
        b = 242
      })
    end
  end
  local isLock = false
  local isColorBlock = false
  local lock = item:getChild("lock")
  if lock then
    if nil ~= data.needUnlock then
      lock:setVisible(data.needUnlock)
      if bg and data.needUnlock then
        bg:setColor({
          r = 234,
          g = 234,
          b = 234
        })
        isLock = true
      end
    else
      lock:setVisible(false)
    end
  end
  local icon_color = item:getChild("color")
  if icon_color then
    local itemid = data.resourceID
    isColorBlock = IsDyeableBlockLua(itemid)
    if isColorBlock and not isLock then
      icon_color:setVisible(true)
    else
      icon_color:setVisible(false)
    end
  end
  local edit = item:getChild("edit")
  if edit then
    if not isColorBlock and not isLock and checkState and self.model:isEdit(data.resourceID, data) then
      edit:setVisible(true)
    else
      edit:setVisible(false)
    end
  end
  if type(data.resourceIcon) == "string" and string.startswith(data.resourceIcon, "_effects") then
    if icon then
      icon:setVisible(false)
    end
    local effectid = string.sub(data.resourceIcon, 9)
    local modelDef = DefMgr:getParticleDef(tonumber(effectid))
    if model and modelDef then
      model:setVisible(true)
      bg:setColor({
        r = 0,
        g = 0,
        b = 0
      })
      bg2:setVisible(true)
      local fullPath = GetValidEffectPath(modelDef.EffectName)
      if gFunc_isFileExist(fullPath) then
        model:setLoop(true)
        local modelView = model:getOrInitModelView()
        if modelView then
          local lastname = bg2:getCustomData()
          if type(lastname) == "string" and lastname ~= "" then
            modelView:deleteBackgroundEffect(lastname)
          end
          bg2:setCustomData(fullPath)
          modelView:addBackgroundEffect(fullPath, 0, 20, 50)
          item.EffectFullPath = fullPath
          if modelDef.PlayMode ~= 1 and modelDef.Playtime then
            if item.schedulerKey then
              GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
              item.schedulerKey = nil
            end
            item.EffectName = modelDef.EffectName
            item.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
              local model = item:getChild("model")
              if model then
                local modelView = model:getOrInitModelView()
                if modelView and item.EffectName then
                  modelView:playBackgroundEffect(fullPath, item.EffectName)
                end
              end
            end, modelDef.Playtime / 10 + 1, 10000, 0, false)
          elseif item.schedulerKey then
            GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
            item.schedulerKey = nil
          end
          GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Exit, function()
            if item.schedulerKey then
              GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
              item.schedulerKey = nil
            end
            if item.EffectFullPath then
              local model = item:getChild("model")
              if model then
                local modelView = model:getOrInitModelView()
                if modelView then
                  modelView:deleteBackgroundEffect(item.EffectFullPath)
                  item.EffectFullPath = nil
                end
              end
            end
          end)
        end
      end
    end
  else
    model:setVisible(false)
    bg2:setVisible(false)
  end
end

function ResourceSidebarResListNode:RefreshItemIcon(gloaderComponent, itemData)
  if self.parent and self.parent.RefreshItemIcon then
    self.parent:RefreshItemIcon(gloaderComponent, itemData)
  end
end

function ResourceSidebarResListNode:ItemListClickItem(obj, context)
  local index = self.widgets.itemList:getSelectedIndex() + 1
  local data = self.model:GetResStyleDataByIndex(index)
  if not data then
    return
  end
  if self.model:IsSelectingMode() then
    self.model:SetSelectingId(data.resourceID)
  end
  if self.model:IsNewSelectingMode() then
    self.model:SetSelectingId(data.resourceID)
    local callback = self.model:GetSelectingCallback()
    local id = data.resourceID
    if callback and id then
      callback(id)
    end
  end
  if data.add then
    self:AddSelectItem(data)
    if self.lastItemIndex then
      self.widgets.itemList:setSelectedIndex(self.lastItemIndex - 1)
    end
    return
  end
  if data.needUnlock then
    ShowGameTips(GetS(268), 3)
  end
  self.lastItemIndex = index
  local isColorBlock = IsDyeableBlockLua(data.resourceID)
  
  local function selectPaletteCallback(color)
    if color ~= "-1" then
      color = "0x" .. string.upper(color)
      local newBlockID = GetInst("ResourceLibDataManager"):UpdateBlockColor(data.resourceID, tonumber(color, 16))
      if newBlockID and self.model:IsSelectingMode() then
        self.model:SetSelectingId(newBlockID)
      end
      if self.model:IsNewSelectingMode() then
        self.model:SetSelectingId(newBlockID)
        local callback = self.model:GetSelectingCallback()
        local id = newBlockID
        if callback and id then
          callback(id)
        end
      end
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_sidebar_item)
    end
  end
  
  local item = tolua.cast(context:getData(), "miniui.GButton")
  if self.model:GetResSelectedItemIndex() == index then
    if isColorBlock then
      if UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_REMOVEBLOCK and not data.needUnlock then
        ShowPaletteFrame({selecttype = 1, callback = selectPaletteCallback})
      end
    elseif not data.needUnlock and UGCModeMgr:GetToolType() ~= UGCTOOLTYPE_REMOVEBLOCK then
      if item then
        self.m_curEditedItem = item
        self.m_curEditedIndex = index
      end
      self:EditSelectItem(data)
    end
  else
    self.model:SetResSelectedItemIndex(index)
    if isColorBlock and not data.needUnlock and GetInst("ResourceLibDataManager"):CheckTriggerPalette(data.resourceID) then
      ShowPaletteFrame({selecttype = 1, callback = selectPaletteCallback})
    end
    local isShowDetail = true
    if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() then
      local info = self.model:GetResTypeConfigByIndex(self.model:GetCurTypeId())
      if info and info.classifyID == SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.CLASSIFYID_ACTOR_EGG then
        isShowDetail = false
      end
    end
    if data.firstClassify == SceneEditorResourceDef.firstClassType.object then
      isShowDetail = false
    end
    SceneEditorShowCenterTip(data.resourceName, isShowDetail, function()
      self:HideMTipsInfo()
      self:SetMTipsInfo(0, data.resourceID)
    end, true)
    GetInst("UGCCommon"):SendTeachingCourseMsg(data.resourceID, true)
  end
  local children = self.widgets.itemList:getChildren()
  for index, citem in ipairs(children) do
    local edit = citem:getChild("edit")
    if edit then
      edit:setVisible(false)
    end
  end
  if item and not isColorBlock then
    local edit = item:getChild("edit")
    if edit then
      local isLock = false
      if data.needUnlock then
        isLock = true
      end
      if not isLock and data.editAble and data.editAble > 0 and data.editType and 0 < data.editType then
        edit:setVisible(true)
      end
    end
  end
  self:UnCheckDeleteBlockBtn()
end

function ResourceSidebarResListNode:EditSelectItem(itemData)
  if self:IsMultiPlayer() then
    ShowGameTips(GetS(300012), 3)
    return
  end
  if self:IsSinglePlayerOthersMap() then
    ShowGameTips(GetS(300014), 3)
    return
  end
  if not itemData then
    return
  end
  local tempIsBan = itemData.isBan
  if itemData.uuid == nil and type(itemData.resourceID) == "number" then
    tempIsBan = CheckAllServerBan(itemData.resourceID) and AccountManager:getMultiPlayer() > 0
  end
  if not itemData.editType or 0 >= itemData.editType or tempIsBan then
    return
  end
  local EditType = {
    [1] = "block",
    [2] = "actor",
    [3] = "item",
    [4] = "",
    [5] = "customui",
    [6] = "status",
    [7] = "plot",
    [8] = "craft",
    [9] = "furnace",
    [10] = "modpkg",
    [16] = "object"
  }
  local param = {
    type = EditType[itemData.firstClassify],
    id = itemData.resourceID,
    library = 1,
    uuid = itemData.uuid or ""
  }
  if param.type == "actor" then
    if itemData.InvolvedID then
      param.id = itemData.InvolvedID
    else
      param.id = math.floor(itemData.resourceID % 10000)
    end
  elseif param.type == "modpkg" then
    param.status = itemData.resourceStatus
    param.color = itemData.colorId
  elseif param.type == "object" then
    param.hideResourceBag = true
  end
  GetInst("PluginDataManager"):SetEditorFlag(1)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, param)
end

function ResourceSidebarResListNode:AddSelectItem(data)
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(300138), 3)
      return
    end
  end
  local SelectorType = data.firstClassify
  if SelectorType and SelectorType < 10 then
    local uuid = ModMgr:getMapDefaultModUUID()
    local gamemod = ModMgr:getMapModByUUID(uuid)
    local moddesc = ModMgr:getMapModDescByUUID(uuid)
    if gamemod and moddesc then
      ModEditorMgr:requestEditMod(moddesc, gamemod)
    else
      return
    end
  elseif SelectorType == 999 then
    local ModelType = data.secondClassify
    if self.parent and self.parent.ShowAddModel then
      self.parent:ShowAddModel(ModelType)
    end
  end
  local configtype = NewEditType[data.firstClassify]
  if not configtype then
    return
  end
  if data.firstClassify == SceneEditorResourceDef.firstClassType.object then
    self:EnterPrefabEditScene()
    return
  end
  GetInst("ResourceLibDataManager"):ChangeLibrary(1)
  threadpool:work(function()
    SelectorType = configtype.ID
    local EditID
    local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTemp(SelectorType)
    if strType then
      if strType == "selecttemplate" then
        local function filter(data)
          for i, value in ipairs(data) do
            if value.datalist ~= nil then
              local newList = {}
              
              for index, innerData in ipairs(value.datalist) do
                if innerData.def and innerData.def.CopyID <= 0 then
                  table.insert(newList, innerData)
                end
              end
              value.datalist = newList
            end
          end
          return data
        end
        
        local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, true, nil, filter)
        if "ok" == strType then
          EditID = id
        end
      elseif strType == "new" then
        if SelectorType == 3 then
          local param = {}
          
          function param.OnClose(ItemId)
            if ItemId and 0 < ItemId then
              EditID = ItemId
              self:CreatePlugin(EditID, data)
            else
            end
          end
          
          ModsLibItemTypeSelect_Open(param)
        else
          EditID = configtype.DefaultID
        end
      elseif strType == "ok" then
        EditID = id
      end
    end
    if EditID then
      self:CreatePlugin(EditID, data)
    end
  end)
end

function ResourceSidebarResListNode:IsMultiPlayer()
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    return true
  end
  return false
end

function ResourceSidebarResListNode:IsSinglePlayerOthersMap()
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  end
  return false
end

function ResourceSidebarResListNode:CreatePlugin(id, data)
  local cfg = NewEditType[data.firstClassify]
  if id and 0 < id and cfg then
    local def = cfg.getdef(id)
    if def then
      _G.NewInterfaceEditPlugin = true
      GetInst("PluginDataManager"):SetEditorFlag(2)
      SetSingleEditorFrame(cfg.key, def, 0 < id, true)
    end
  end
end

function ResourceSidebarResListNode:RefreshTubesState(state)
  if self.widgets.tubesBtn then
    self.widgets.tubesBtn:setSelected(state)
  end
  if state then
    if self.model:IsSelectingMode() then
      self:ShowSelectingTubeMode()
    end
    SceneEditorShowCenterTip(GetS(300304), false, nil, false)
  else
    SceneEditorHideCenterTip()
    if self.model:IsSelectingMode() then
      self:RefreshController(0)
    end
  end
end

function ResourceSidebarResListNode:RefreshSearchBtn(state)
  if self.widgets.searchBtn then
    self.widgets.searchBtn:setSelected(state)
  end
end

function ResourceSidebarResListNode:RefreshBagBtn(state)
  if self.widgets.bagBtn then
    self.widgets.bagBtn:setSelected(state)
  end
end

function ResourceSidebarResListNode:UpdateItemData()
  if self.m_curEditedItem and self.m_curEditedIndex then
    local data = self.model:GetResStyleDataByIndex(self.m_curEditedIndex)
    local checkState = self.model:GetResSelectedItemIndex() == self.m_curEditedIndex
    self:UpdateItemUI(self.m_curEditedItem, data, checkState)
    self.m_curEditedItem = nil
    self.m_curEditedIndex = nil
  end
  self:RefreshItemList()
end

function ResourceSidebarResListNode:JumpToTubesRes(firstClassify, secondClassify, resourceID, bShowTip)
  local typeId = self.model:GetIndexByFirstClassify(firstClassify)
  if nil == typeId then
    return
  end
  self.model:SetCurTypeId(typeId)
  self:RefreshLeftList()
  self.model:GetResStyleConfig()
  local styleId = self.model:GetResStyleIdBySecondClassify(secondClassify)
  if styleId then
    self.model:SetCurStyleId(styleId)
    self:RefreshStyleList(false)
    self.model:GetResStyleData()
    local index = self.model:GetResDataIndexByResourceID(resourceID)
    self.model:SetResSelectedItemIndex(index)
    self:RefreshItemList(index)
    local data = self.model:GetResStyleData()
    if bShowTip and data and data[index] then
      SceneEditorShowCenterTip(data[index].resourceName, true, function()
        self:HideMTipsInfo()
        self:SetMTipsInfo(0, data[index].resourceID)
      end, true)
    end
  end
end

function ResourceSidebarResListNode:ResetSelectedItemIndex()
  local index = self.model:GetResSelectedItemIndex()
  self.model:SetResSelectedItemIndex(index)
end

function ResourceSidebarResListNode:SetRevokeBtnEnabled(param)
  self.widgets.button_revoke:setAlpha(param.back == 0 and 0.5 or 1)
  self.revokeVisible = param.back ~= 0
  self.widgets.button_recovery:setAlpha(param.forward == 0 and 0.5 or 1)
  self.recoveryVisible = param.forward ~= 0
end

function ResourceSidebarResListNode:RefreshSelectingMode()
  if self.widgets.shrinkBtn then
    self.widgets.shrinkBtn:setVisible(not self.model:IsSelectingMode())
  end
  if self.model:IsSelectingMode() and self.controller then
    self:RefreshController(0)
  end
  if self.widgets.bg then
    if self.model:IsSelectingMode() then
      self.widgets.bg:setIcon("ui://ugc_common/image/bg1")
    else
      self.widgets.bg:setIcon("ui://ugc_common/image/img_sidebar_black")
    end
  end
  if self.widgets.deleteBtn then
    self.widgets.deleteBtn:setVisible(not self.model:IsSelectingMode())
  end
  if self.widgets.operation then
    self.widgets.operation:setVisible(not self.model:IsSelectingMode())
  end
  if self.model:IsSelectingMode() then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_RES)
  end
  self:ShowSelectingTubeUI()
  if GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
  end
  if GetInst("SceneEditorUIDataCenter"):GetIsInObjPlaceMode() or GetInst("SceneEditorUIDataCenter"):GetIsSceneTreeMode() then
    if self.widgets.operation then
      self.widgets.operation:setVisible(false)
    end
    if self.widgets.deleteBtn then
      self.widgets.deleteBtn:setVisible(false)
    end
    if self.widgets.tubesBtn then
      self.widgets.tubesBtn:setVisible(false)
    end
    if self.widgets.bagBtn then
      self.widgets.bagBtn:setVisible(false)
    end
    if self.widgets.searchBtn then
      self.widgets.searchBtn:setPosition(0, 128)
    end
  else
    if self.widgets.tubesBtn then
      self.widgets.tubesBtn:setVisible(true)
    end
    if self.widgets.bagBtn then
      self.widgets.bagBtn:setVisible(true)
    end
    if self.widgets.searchBtn then
      self.widgets.searchBtn:setPosition(0, 0)
    end
  end
end

function ResourceSidebarResListNode:onControllerChanged()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId ~= SceneEditorUIDef.MAIN_TAB.TYPE_RES and tabId ~= SceneEditorUIDef.MAIN_TAB.OBJ_PLACE and tabId ~= SceneEditorUIDef.MAIN_TAB.BASE_NODE then
    return
  else
    local typeId = GetInst("SceneEditorUIDataCenter"):GetToolType()
    if typeId ~= SceneEditorUIDef.FUNCTION_BTN.BUILD and not self.model:IsSelectingMode() then
      return
    end
  end
  local index = self.controller:getSelectedIndex()
  if index == 1 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_SHRINK)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_RES)
  end
end

function ResourceSidebarResListNode:RefreshDeleteBlockBtnStatus()
  if not self.widgets.deleteBtn or not self.widgets.deleteBtn.setSelected then
    return
  end
  local isCheck = UGCModeMgr:GetToolType() == UGCTOOLTYPE_REMOVEBLOCK
  self.widgets.deleteBtn:setSelected(isCheck)
end

function ResourceSidebarResListNode:OnDeleteBtnDown(isDelete)
  local clientGame = ClientGameMgr:getCurGame()
  if not clientGame or not clientGame.setToolMode then
    return
  end
  if isDelete then
    clientGame:setToolMode(UGCTOOLTYPE_REMOVEBLOCK)
    self.widgets.itemList:setSelectedIndex(-1)
    local children = self.widgets.itemList:getChildren()
    for index, citem in ipairs(children) do
      local edit = citem:getChild("edit")
      if edit then
        edit:setVisible(false)
      end
    end
    SceneEditorShowCenterTip(GetS(300301), false, nil, true)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, SceneEditorUIDef.GESTURE.DELETE)
  else
    clientGame:setToolMode(UGCTOOLTYPE_PLACEBLOCK)
    local index = self.model:GetResSelectedItemIndex()
    self.widgets.itemList:setSelectedIndex(index - 1)
    local num = 0
    local data = self.model:GetResStyleData()
    if data then
      num = #data
    end
    self.widgets.itemList:setNumItems(num)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_hide_gesture)
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
end

function ResourceSidebarResListNode:UnCheckDeleteBlockBtn()
  if not self.widgets.deleteBtn or not self.widgets.deleteBtn.setSelected then
    return
  end
  local clientGame = ClientGameMgr:getCurGame()
  if not clientGame or not clientGame.setToolMode then
    return
  end
  local isRemoveBlockMode = UGCModeMgr:GetToolType() == UGCTOOLTYPE_REMOVEBLOCK
  if isRemoveBlockMode then
    clientGame:setToolMode(UGCTOOLTYPE_PLACEBLOCK)
  end
  self.widgets.deleteBtn:setSelected(false)
end

function ResourceSidebarResListNode:DealAdjuster()
  local chaX = self.data.endPos.x - self.data.beginPos.x
  local chaY = self.data.endPos.y - self.data.beginPos.y
  if math.abs(chaX) > self.data.minDragInterval and math.abs(chaX) > math.abs(chaY) then
    if 0 < chaX then
      self:RefreshController(1)
    else
      self:RefreshController(0)
    end
  end
end

function ResourceSidebarResListNode:OnKeyDown(keyCode, ctrlIsDown, isDown)
  if InputKeyCode.SDLK_DELETE == keyCode and isDown then
    local isDelete = self.widgets.deleteBtn:isSelected()
    self.widgets.deleteBtn:setSelected(not isDelete)
    self:OnDeleteBtnDown(not isDelete)
  elseif InputKeyCode.SDLK_b == keyCode and isDown then
    if self.model:IsSelectingMode() then
      self:RefreshController(0)
    else
      self:RefreshController()
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
  elseif InputKeyCode.SDLK_f == keyCode and ctrlIsDown and isDown then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
    self:RefreshController(0)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_search)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
  elseif InputKeyCode.SDLK_i == keyCode and ctrlIsDown and isDown then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_click_tubesstate)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
  end
end

function ResourceSidebarResListNode:ShowSelectingTubeMode()
  self:RefreshController(1)
end

function ResourceSidebarResListNode:ShowSelectingTubeUI()
  self.widgets.bg:setVisible(true)
  self.widgets.leftFrame:setVisible(true)
  self.widgets.listBg:setVisible(true)
  self.widgets.styleList:setVisible(true)
  self.widgets.itemList:setVisible(true)
  self.widgets.editItem:setVisible(false)
  self:RefreshEditItem()
end

function ResourceSidebarResListNode:HideSelectingTubeUI()
  self.widgets.bg:setVisible(false)
  self.widgets.leftFrame:setVisible(false)
  self.widgets.listBg:setVisible(false)
  self.widgets.styleList:setVisible(false)
  self.widgets.itemList:setVisible(false)
  self.widgets.editItem:setVisible(true)
end

function ResourceSidebarResListNode:OnEditItemDown()
  self:Refresh()
  if self.parent then
    self.parent.view:ShowBGMask()
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_cancel_tubesstate)
end

function ResourceSidebarResListNode:RefreshEditItem()
  local icon = self.widgets.editItem:getChild("icon")
  local title = self.widgets.editItem:getChild("title")
  local id = GetInst("UGCCommon"):GetSelectBlock()
  if id then
    MiniuiSetItemIcon(id, icon)
    local def = ModEditorMgr:getBlockItemDefById(id) or ModEditorMgr:getItemDefById(id) or ItemDefCsv:get(id)
    if def and title then
      title:setText(def.Name)
    end
  end
end

function ResourceSidebarResListNode:UpdateDeleteBtnVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  self.widgets.deleteBtn:setVisible(visible)
end

function ResourceSidebarResListNode:GetSidebarShrinkState()
  if not self.shrinkController then
    return -1
  end
  local selectedIndex = self.shrinkController:getSelectedIndex()
  if selectedIndex == 1 then
    return true
  end
  return false
end

function ResourceSidebarResListNode:SetSidebarShrink(state)
  if not self.shrinkController then
    return
  end
  if type(state) ~= "boolean" then
    return
  end
  local selectedIndex = 0
  if state then
    selectedIndex = 1
  end
  self.shrinkController:setSelectedIndex(selectedIndex)
end

function ResourceSidebarResListNode:UpdateShrinkState()
  self:RefreshController()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
end

function ResourceSidebarResListNode:GetOperationX()
  if not self.widgets.operation then
    return -1
  end
  if tolua.type(self.widgets.operation) ~= "miniui.GComponent" then
    return -1
  end
  if not self.widgets.operation.getX then
    return -1
  end
  local globalPos = self.widgets.operation:localToGlobal({x = 0, y = 0})
  return globalPos.x
end

function ResourceSidebarResListNode:GetOperationY()
  if not self.widgets.operation then
    return -1
  end
  if tolua.type(self.widgets.operation) ~= "miniui.GComponent" then
    return -1
  end
  if not self.widgets.operation.getY then
    return -1
  end
  local globalPos = self.widgets.operation:localToGlobal({x = 0, y = 0})
  return globalPos.y
end

function ResourceSidebarResListNode:SetMTipsInfo(grid_index, itemId)
  local param = {
    id = itemId,
    index = grid_index,
    isOutSideCall = false,
    mousePx = 0,
    mousePy = 0
  }
  SetNewTips(param)
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame") then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):ShowCloseBtn()
  end
end

function ResourceSidebarResListNode:HideMTipsInfo()
  if self:IsMTipsInfoShown() and GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown and GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
end

function ResourceSidebarResListNode:IsMTipsInfoShown()
  return GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen")
end

function ResourceSidebarResListNode:EnterPrefabEditScene()
  local sceneEditorInterface = GetInst("SceneTreeInterface")
  if not sceneEditorInterface or type(sceneEditorInterface.CreatePrefabEditScene) ~= "function" then
    return
  end
  sceneEditorInterface:CreatePrefabEditScene()
  sceneEditorInterface:SetClickAddEnterPrefabScene(true)
  local SceneProjectMgr = GetInst("SceneProjectMgr")
  if not (SceneProjectMgr and SceneProjectMgr.CreateEmptyPrefab) or not SceneProjectMgr.GenMapPrefabDir then
    return
  end
  local owID = CurWorld:getOWID()
  local dir = SceneProjectMgr:GenMapPrefabDir(owID)
  local prefab = SceneProjectMgr:CreateEmptyPrefab(dir)
  if not prefab or not prefab.uuid then
    return
  end
  GetInst("SceneEditorUIDataCenter"):SetToolTypeBeforeEditorPrefab(GetInst("SceneEditorUIDataCenter"):GetGameType())
  GetInst("SceneEditorUIDataCenter"):SetShowResourceBagAfterEditorPrefab(false)
  SceneProjectMgr:DoOpenProject(prefab)
  prefab:CreateInstances()
  local root = prefab:GetRoot()
  local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
  local data = {uuid = 0}
  msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
  GetInst("SceneTreeInterface"):SetWaitAddNode(nil)
  local params = {
    mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
  }
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenetree_mode, params)
  ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
  GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECTLIST_CARD", "EditTemplate", "click", {
    standby2 = SceneEditorUIDef.OBJTYPE.NODE
  })
end
