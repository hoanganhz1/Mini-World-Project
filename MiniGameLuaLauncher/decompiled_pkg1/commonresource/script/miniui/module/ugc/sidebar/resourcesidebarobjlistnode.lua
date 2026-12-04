local ResourceSidebarObjListNode = ClassEx("ResourceSidebarObjListNode")

function ResourceSidebarObjListNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self.eventkeys = {}
  self:InitData()
  self:InitUI()
  self:Refresh()
end

function ResourceSidebarObjListNode:Refresh()
  self:ReSetMode()
  self:RefreshItemData()
  self:RefreshItemList()
  self:onControllerChanged()
  self:ResetPos()
  self:RefreshSelect()
end

function ResourceSidebarObjListNode:InitData()
end

function ResourceSidebarObjListNode:RefreshItemData()
  self.model:RefreshObjData()
end

function ResourceSidebarObjListNode:ReSetMode()
  self.isSelectMode = GetInst("SceneEditorUIDataCenter"):GetIsObjSelectMode()
  self.objSelectType = nil
  self:HideObjInpectorView()
  self.widgets.objListGroup:setVisible(true)
  self.objSearch:Hide()
  if self.isSelectMode then
    local params = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
    if params then
      self.objSelectType = params.objSelectType
    end
  end
  self.widgets.btnSelectFinsh:setVisible(false)
  if self.isSelectMode then
    self.btnFilterCtrl:setSelectedIndex(2)
    local cfg = self.model:GetFilterCfg()
    for i = 1, #cfg do
      if cfg[i].menuType == self.objSelectType then
        self.widgets.btnObjFilterTile:setText(cfg[i].name)
        break
      end
    end
  else
    self.btnFilterCtrl:setSelectedIndex(0)
    if self.objFilterPanel then
      self:RefreshFilterData()
    end
  end
end

function ResourceSidebarObjListNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.itemList = self.root:getChild("itemList")
    self.widgets.btnObjSearch = self.root:getChild("btnObjSearch")
    self.widgets.triggernew = self.root:getChild("triggernew")
    self.widgets.btnAddObj = self.root:getChild("btnAddObj")
    self.widgets.btnObjSwitch = self.root:getChild("btnObjSwitch")
    self.widgets.btnObjFilter = self.root:getChild("btnObjFilter")
    self.widgets.btnObjFilterTile = self.widgets.btnObjFilter:getChild("tile")
    self.widgets.btnObjFilterTile:setText(GetS(300340))
    self.widgets.btnSelectFinsh = self.root:getChild("btnSelectFinsh")
    self.btnFilterCtrl = self.widgets.btnObjFilter:getController("switch")
    self.btnFilterCtrl:setSelectedIndex(0)
    self.widgets.objListGroup = self.root:getChild("objListGroup")
    self.widgets.objSearch = self.root:getChild("objSearch")
    self.objSearch = ClassList.ResourceObjSearch.new(self.widgets.objSearch)
    self.objSearch:Hide()
    self.objSearch:SetModel(self.model)
    local accordionSearchMenu = self.objSearch:GetSerachMenu()
    accordionSearchMenu:SetResUrl("ui://ugc_resourcesidebar/ObjMenu", "ui://ugc_resourcesidebar/ObjItem")
    accordionSearchMenu:SetMenuRender(cc.handler(self, self.MenuRender))
    accordionSearchMenu:SetItemRender(cc.handler(self, self.ItemRender))
    accordionSearchMenu:SetOnMenuClick(cc.handler(self, self.OnMenuClick))
    accordionSearchMenu:SetOnItemClick(cc.handler(self, self.OnSearchItemClick))
    accordionSearchMenu:SetOnSelect(cc.handler(self, self.OnSelect))
    accordionSearchMenu:SetMenuIsHaveSelectState(false)
    accordionSearchMenu:SetMultiSelect(true)
    local key = FuiRegisterEvent(self.widgets.btnObjSearch, UIEventType_Click, cc.handler(self, function(this, obj, context)
      this.widgets.objListGroup:setVisible(false)
      GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODEACTOR_OBJSEARCH", "ObjSearchButton", "click")
      this.objSearch:Show()
      this.objSearch:SetCloseCallBakc(function()
        this.widgets.objListGroup:setVisible(true)
      end)
    end))
    table.insert(self.eventkeys, key)
    key = FuiRegisterEvent(self.widgets.btnObjFilter, UIEventType_Click, cc.handler(self, function(this, obj, context)
      if this.isSelectMode then
        return
      end
      this.objFilterPanel:setVisible(not this.objFilterPanel:isVisible())
      if this.objFilterPanel:isVisible() then
        this:ShowObjFilterPanel()
      else
        this.btnFilterCtrl:setSelectedIndex(0)
      end
    end))
    table.insert(self.eventkeys, key)
    self.accordionMenu = ClassList.AccordionMenu.new(self.widgets.itemList)
    self.accordionMenu:SetResUrl("ui://ugc_resourcesidebar/ObjMenu", "ui://ugc_resourcesidebar/ObjItem")
    self.accordionMenu:SetMenuRender(cc.handler(self, self.MenuRender))
    self.accordionMenu:SetItemRender(cc.handler(self, self.ItemRender))
    self.accordionMenu:SetOnMenuClick(cc.handler(self, self.OnMenuClick))
    self.accordionMenu:SetOnItemClick(cc.handler(self, self.OnItemClick))
    self.accordionMenu:SetOnSelect(cc.handler(self, self.OnSelect))
    self.accordionMenu:SetMenuIsHaveSelectState(false)
    self.accordionMenu:SetMultiSelect(true)
    self.widgets.shrinkBtn = self.root:getChild("shrinkBtn")
    self.controller = self.root:getController("c1")
    self.widgets.objEdit = self.root:getChild("objEdit")
    self.widgets.objEditIcon = self.widgets.objEdit:getChild("icon")
    self.widgets.objEditBtnLogic = self.widgets.objEdit:getChild("btn1")
    self.widgets.objEditBtnAttri = self.widgets.objEdit:getChild("btn2")
    self.widgets.objEditBtnDisplayboard = self.widgets.objEdit:getChild("btn3")
    self.widgets.objEditBtnChange = self.widgets.objEdit:getChild("btn4")
    local operation = self.root:getChild("operation")
    self.widgets.button_revoke = operation:getChild("button_revoke")
    self.widgets.button_recovery = operation:getChild("button_recovery")
    self:SetRevokeBtnEnabled({back = 0, forward = 0})
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.shrinkBtn, UIEventType_Click, function(obj, context)
      self:RefreshController()
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.triggernew, UIEventType_Click, function(obj, context)
      self:AddObj()
    end)
    table.insert(self.eventkeys, key)
    key = FuiRegisterEvent(self.widgets.btnAddObj, UIEventType_Click, cc.handler(self, function(this, obj, context)
      this:AddObj()
    end))
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        self:ShowRevokeTip()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchbegin)
      end
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_revoke, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_revoke_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchBegin, function(obj, context)
      if not GetInst("VisualCodeInterface"):GetMouseIsRightButton(context) then
        self:ShowRecoveryTip()
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchbegin)
      end
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.button_recovery, UIEventType_TouchEnd, function(obj, context)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_recovery_touchend)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_obj_changed_pos)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.objEditBtnLogic, UIEventType_Click, function(obj, context)
      self:OnBtnEditLogicClicked()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.objEditBtnAttri, UIEventType_Click, function(obj, context)
      self:OnBtnEditInspectorClicked()
    end)
    table.insert(self.eventkeys, key)
    key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.objEditBtnDisplayboard, UIEventType_Click, function(obj, context)
      self:OnBtnDisplayboardClicked()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_shrink_toolbtns)
      GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_BAR", "Edit", "click", {
        standby2 = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD
      })
    end)
    table.insert(self.eventkeys, key)
    key = FuiRegisterEvent(self.widgets.objEditBtnChange, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      if self.Inpector and self.Inpector.objId then
        if self.Inpector.curType == "dropItem" then
          ClientGameMgr:getCurGame():DropItemToItemTool(self.Inpector.objId)
        elseif self.Inpector.curType == "actor" then
          ClientGameMgr:getCurGame():AddLivingToolByObjid(self.Inpector.objId)
        end
        this:RefreshController(0)
      end
    end))
    table.insert(self.eventkeys, key)
    key = FuiRegisterEvent(self.widgets.btnObjSwitch, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      this:RefreshController()
    end))
    table.insert(self.eventkeys, key)
    key = FuiRegisterEvent(self.widgets.btnSelectFinsh, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      local param = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
      if param and param.mode == SceneEditorUIDef.EDIT_MODE.OBJ_SELECT then
        this.objSearch:Hide()
        if param.callback then
          param.callback(self.selectItemData)
        end
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.quit_objSelect_mode)
      end
    end))
    table.insert(self.eventkeys, key)
  end
end

function ResourceSidebarObjListNode:SetObjFilterPanel(objFilterPanel)
  self.objFilterPanel = objFilterPanel
  self:InitFilterUI()
end

function ResourceSidebarObjListNode:ShowObjFilterPanel()
  self.btnFilterCtrl:setSelectedIndex(1)
  self:RefreshFilterData()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_show_mask, true)
end

function ResourceSidebarObjListNode:ResetPos()
  if self.objFilterPanel then
    local pos = self.widgets.btnObjFilter:localToGlobal({x = 0, y = 0})
    pos.x = pos.x - math.abs(self.widgets.btnObjFilter:getWidth() - self.objFilterPanel:getWidth()) / 2
    pos.y = pos.y + self.widgets.btnObjFilter:getHeight() + 24
    self.objFilterPanel:setPosition(pos.x, pos.y)
  end
end

function ResourceSidebarObjListNode:InitFilterUI()
  self.objFilterPanel:setVisible(false)
  self.btnFilterCtrl:setSelectedIndex(0)
  local cfg = self.model:GetFilterCfg()
  self.filterItemList = {}
  for i = 1, 6 do
    local item = self.objFilterPanel:getChild("item_" .. i)
    if cfg[i] then
      local btnFilter = item:getChild("btnFilter")
      local btnShow = item:getChild("btnShow")
      local text = item:getChild("text")
      text:setText(cfg[i].name)
      self.filterItemList[cfg[i].menuType] = {btnFilter = btnFilter, btnShow = btnShow}
      local key = FuiRegisterEvent(btnFilter, UIEventType_Click, cc.handler(self, function(this, obj, context)
        this:ChangeFilter(cfg[i].menuType)
      end))
      table.insert(self.eventkeys, key)
      key = FuiRegisterEvent(btnShow, UIEventType_Click, cc.handler(self, function(this, obj, context)
        this:ChangeItemShow(cfg[i].menuType)
      end))
      table.insert(self.eventkeys, key)
    else
      item:setVisible(false)
    end
  end
end

function ResourceSidebarObjListNode:RefreshFilterData()
  if self.isSelectMode then
    return
  end
  local filterMenuData = self.model:GetFilterData()
  local filterShowData = self.model:GetFilterShowData()
  local isMenuShowAll = true
  for key, value in pairs(self.filterItemList) do
    local ctrl = value.btnFilter:getController("check")
    if filterMenuData[key] then
      ctrl:setSelectedIndex(0)
    else
      isMenuShowAll = false
      ctrl:setSelectedIndex(1)
    end
    local sCtrl = value.btnShow:getController("check")
    if filterShowData[key] then
      sCtrl:setSelectedIndex(0)
    else
      sCtrl:setSelectedIndex(1)
    end
  end
  if isMenuShowAll then
    self.widgets.btnObjFilterTile:setText(GetS(300340))
  else
    self.widgets.btnObjFilterTile:setText(GetS(300341))
  end
end

function ResourceSidebarObjListNode:CloseObjFilterMenu()
  self.objFilterPanel:setVisible(false)
  self.btnFilterCtrl:setSelectedIndex(0)
end

function ResourceSidebarObjListNode:ChangeFilter(menuType)
  local filterMenuData = self.model:GetFilterData()
  self.model:SetFilter(menuType, not filterMenuData[menuType])
  self:RefreshFilterData()
  self:RefreshItemList()
end

function ResourceSidebarObjListNode:ChangeItemShow(menuType)
  local filterShowData = self.model:GetFilterShowData()
  self.model:SetFilterShow(menuType, not filterShowData[menuType])
  self:RefreshFilterData()
end

function ResourceSidebarObjListNode:MenuRender(obj, data, menuIndex)
  local title = obj:getChild("title")
  title:setText(data.name)
  local icon = obj:getChild("icon")
  if icon then
    if data.menuType == SceneEditorUIDef.OBJTYPE.ACTOR_EGG then
      if data.itemType and LivingToolMgr then
        MiniuiSetActorIcon(icon, data.itemType)
      end
    elseif data.menuType == SceneEditorUIDef.OBJTYPE.ITEM then
      if data.itemType and LivingToolMgr then
        MiniuiSetItemIcon(data.itemType, icon)
      end
    elseif data.menuType == SceneEditorUIDef.OBJTYPE.NODE then
      icon:setIcon("ui://ugc_resourcesidebar/Image/icon_entity")
    else
      icon:setIcon("ui://ugc_resourcesidebar/Image/" .. data.iconup)
    end
  end
  local btn_arrow = obj:getChild("btn_arrow")
  local faceCtl = btn_arrow:getController("face")
  if faceCtl then
    if data.isExpand then
      faceCtl:setSelectedIndex(1)
    else
      faceCtl:setSelectedIndex(0)
    end
  end
end

function ResourceSidebarObjListNode:ItemRender(obj, data, menuIndex, itemIndex)
  obj:setPosition(24, 0)
  local title = obj:getChild("title")
  local titleText = DefMgr:filterString(data.resourceName)
  title:setText(titleText)
  local menuset = obj:getChild("menuset")
  local btnIcon = obj:getChild("btnIcon")
  local btnSceneTree = obj:getChild("btnTree")
  local iconTree = obj:getChild("n35")
  if data.menuType == SceneEditorUIDef.OBJTYPE.NODE then
    btnSceneTree:setVisible(true)
    iconTree:setVisible(true)
    btnIcon:setPosition(210, 18)
    local key = FuiRegisterEvent(btnSceneTree, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      local msgHandler = GetInst("UgcMsgHandler"):GetSceneTree()
      msgHandler:dispatcher(SceneTreeDefine.common.show_scenetree, data)
      local params = {
        mode = SceneEditorUIDef.EDIT_MODE.SCENE_TREE
      }
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_scenetree_mode, params)
      GetInst("UGCCommon"):SendTeachingCourseMsg(21103)
    end))
    table.insert(self.eventkeys, key)
    local key2 = FuiRegisterEvent(menuset, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      if obj then
        local offx = menuset:getWidth()
        local pos = menuset:localToGlobal({
          x = offx,
          y = menuset:getHeight()
        })
        this.model:SetObjSelectNode(obj)
        this:OpenTriggerObjMenu(pos, data, data.menuType, menuset)
      end
    end))
    table.insert(self.eventkeys, key2)
  else
    btnSceneTree:setVisible(false)
    iconTree:setVisible(false)
    btnIcon:setPosition(252, 18)
    local key = FuiRegisterEvent(menuset, UIEventType_Click, cc.handler(self, function(this, clickObj, context)
      if obj then
        local offx = menuset:getWidth()
        local pos = menuset:localToGlobal({
          x = offx,
          y = menuset:getHeight()
        })
        this.model:SetObjSelectNode(obj)
        this:OpenTriggerObjMenu(pos, data, data.menuType, menuset)
      end
    end))
    table.insert(self.eventkeys, key)
  end
end

function ResourceSidebarObjListNode:OnMenuClick(item, data, menuIndex)
end

function ResourceSidebarObjListNode:OnSearchItemClick(item, data, menuIndex, itemIndex, isEnableMulti)
  self.objSearch:SetItemClickData(data)
  self:OnItemClick(item, data, menuIndex, itemIndex, isEnableMulti)
end

function ResourceSidebarObjListNode:OnItemClick(item, data, menuIndex, itemIndex, isEnableMulti)
  if data.menuType == SceneEditorUIDef.OBJTYPE.NODE then
    GetInst("WorldObjDataManager"):SetCuritemSelectObj(data, true, isEnableMulti)
  else
    ClientGameMgr:getCurGame():SetCurSelectTriggerObj(-1, 0)
    GetInst("WorldObjDataManager"):SetCuritemSelectObj(data, true)
  end
end

function ResourceSidebarObjListNode:OnSelect(item, isSelect, data, isMenu)
  if not item or tolua.isnull(item) then
    return
  end
  if isMenu then
    local btn_arrow = item:getChild("btn_arrow")
    local faceCtl = btn_arrow:getController("face")
    if faceCtl then
      if data.isExpand then
        faceCtl:setSelectedIndex(1)
      else
        faceCtl:setSelectedIndex(0)
      end
    end
  else
    local controller = item:getController("c1")
    if controller then
      if isSelect then
        controller:setSelectedIndex(1)
      else
        controller:setSelectedIndex(0)
      end
    end
  end
end

function ResourceSidebarObjListNode:AddObj()
  local params = {
    mode = SceneEditorUIDef.EDIT_MODE.OBJ_PLACE
  }
  if self.isSelectMode then
    params.from = SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_SELECT
    params.menufilter = {}
    if self.objSelectType == SceneEditorUIDef.OBJTYPE.ACTOR_EGG then
      params.menufilter[2] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL
    elseif self.objSelectType == SceneEditorUIDef.OBJTYPE.AREA then
      params.menufilter[4] = {
        [43] = {10116}
      }
    elseif self.objSelectType == SceneEditorUIDef.OBJTYPE.POS then
      params.menufilter[4] = {
        [43] = {10117}
      }
    elseif self.objSelectType == SceneEditorUIDef.OBJTYPE.DISPLAYBOARD then
      params.menufilter[4] = {
        [43] = {10118}
      }
    elseif self.objSelectType == SceneEditorUIDef.OBJTYPE.ITEM then
      params.menufilter[3] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL
    end
    params.selectTabIndex = 1
    local selectModeParams = GetInst("SceneEditorUIDataCenter"):GetSpecialModeParams()
    
    function params.callback()
      GetInst("SceneTreeInterface"):OpenSelectEffect()
      GetInst("SceneEditorUIDataCenter"):SetSpecialMode(selectModeParams)
    end
  else
    params.menufilter = {
      [2] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL,
      [3] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL,
      [4] = {
        [43] = true
      },
      [16] = SceneEditorUIDef.OBJTYPE_ADDMODE_PARAM.ALL
    }
    params.from = SceneEditorUIDef.PLAY_OBJMODE_FROM.OBJLIST_NORMAL
  end
  GetInst("SceneTreeInterface"):CloseSelectEffect()
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.enter_objplace_mode, params)
end

function ResourceSidebarObjListNode:RefreshController(sIndex)
  if self.controller then
    local selectedIndex = self.controller:getSelectedIndex()
    local index = 0
    if 0 == selectedIndex then
      index = 1
    end
    if sIndex and sIndex == selectedIndex then
      return
    end
    self.controller:setSelectedIndex(index)
    GetInst("ResourceSidebarUIHelper"):SetObjListStatus(index)
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_obj_changed_pos)
    self:onControllerChanged()
  end
end

function ResourceSidebarObjListNode:OpenTriggerObjMenu(pos, data, curTypeId, btn)
  local param = {}
  param.x = pos.x
  param.y = pos.y
  param.btn = btn
  param.data = data
  param.type = curTypeId
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.sidebar_open_objmenu, param)
end

function ResourceSidebarObjListNode:RefreshItemList()
  if self.objSearch:IsOpen() then
    self.objSearch:Refresh()
  end
  self:RefreshObjItemList()
end

function ResourceSidebarObjListNode:RefreshObjItemList()
  local data
  if self.objSelectType then
    data = self.model:GetObjDataByType(self.objSelectType)
  else
    data = self.model:GetFilterObjData()
  end
  if data == nil or #data == 0 then
    self.widgets.btnAddObj:setVisible(true)
    self.widgets.itemList:setVisible(false)
  else
    self.widgets.btnAddObj:setVisible(false)
    self.widgets.itemList:setVisible(true)
    self.accordionMenu:SetData(data)
    self.accordionMenu:Refresh()
  end
end

function ResourceSidebarObjListNode:ObjRename(data)
  local selectNode = self.model:GetObjSelectNode()
  if not tolua.isnull(selectNode) then
    local title = selectNode:getChild("title")
    if title and data.resourceName then
      title:setText(data.resourceName)
    end
  end
  if self.objSearch:IsOpen() then
    self:RefreshObjItemList()
  end
end

function ResourceSidebarObjListNode:SetRevokeBtnEnabled(param)
  self.widgets.button_revoke:setAlpha(param.back == 0 and 0.5 or 1)
  self.revokeVisible = param.back ~= 0
  self.widgets.button_recovery:setAlpha(param.forward == 0 and 0.5 or 1)
  self.recoveryVisible = param.forward ~= 0
end

function ResourceSidebarObjListNode:ShowObjInpectorBtn(params)
  if self.isSelectMode then
    return
  end
  self.Inpector = {}
  self.Inpector.curType = params.choiceType
  self.Inpector.curId = params.choiceId
  self.Inpector.mapId = params.mapId
  if params.objId then
    self.Inpector.objId = tonumber(params.objId)
  end
  if self.widgets.objEdit then
    self.widgets.objEdit:setVisible(true)
    local controller = self.widgets.objEdit:getController("c1")
    if self.widgets.objEditIcon and params and params.choiceId then
      if params.choiceType == "displayboard" then
        controller:setSelectedIndex(1)
        self.widgets.objEditIcon:setIcon("ui://ugc_resourcesidebar/Image/icon_display_2")
      elseif params.choiceType == "actor" then
        controller:setSelectedIndex(2)
        MiniuiSetActorIcon(self.widgets.objEditIcon, params.choiceId)
      elseif params.choiceType == "creature" then
        local creatureData = LivingToolMgr:getLivingTool(params.choiceId)
        if creatureData and creatureData.monsterid then
          controller:setSelectedIndex(0)
          MiniuiSetActorIcon(self.widgets.objEditIcon, creatureData.monsterid)
        end
      elseif params.choiceType == "dropItem" then
        controller:setSelectedIndex(2)
        MiniuiSetItemIcon(params.choiceId, self.widgets.objEditIcon)
      elseif params.choiceType == "dropItemPoint" then
        local data = TriggerObjLibMgr:getDropItemByUuid(params.choiceId)
        if data and data.itemid then
          controller:setSelectedIndex(0)
          MiniuiSetItemIcon(data.itemid, self.widgets.objEditIcon)
        end
      else
        controller:setSelectedIndex(0)
        local def = ItemDefCsv:get(params.choiceId)
        if def then
          local srcId = GetBlockSrcID(def.ID)
          if IsDyeableBlockLua(srcId) then
            local defaultid = GetDefaultBlockId2(srcId)
            MiniuiSetItemIcon(defaultid or srcId, self.widgets.objEditIcon)
            local tempr = 255
            local tempg = 255
            local tempb = 255
            local color = params.blockData and GetColorFromBlockInfo(srcId, params.blockData) or 0
            if color ~= -1 or color ~= 0 then
              tempb = color % 256
              tempg = color / 256 % 256
              tempr = color / 65536 % 256
            end
            self.widgets.objEditIcon:setColor({
              r = tempr,
              g = tempg,
              b = tempb
            })
          else
            MiniuiSetItemIcon(def.ID, self.widgets.objEditIcon)
            self.widgets.objEditIcon:setColor({
              r = 255,
              g = 255,
              b = 255
            })
          end
        end
      end
    end
  end
  if params.needShrink and params.choiceId then
    local menuType = self:ChangeTyoeEnum(params.choiceType)
    if menuType == 0 then
      return
    end
    local data = self.model:GetDataByTypeUUID(menuType, params.choiceId, self.model:GetAllObjData())
    if data then
      self:RefreshController(0)
    else
      self.widgets.btnSelectFinsh:setVisible(false)
    end
  end
end

function ResourceSidebarObjListNode:ChangeTyoeEnum(choiceType)
  local menuType = 0
  if choiceType == "area" then
    menuType = SceneEditorUIDef.OBJTYPE.AREA
  elseif choiceType == "position" then
    menuType = SceneEditorUIDef.OBJTYPE.POS
  elseif choiceType == "creature" then
    menuType = SceneEditorUIDef.OBJTYPE.ACTOR_EGG
  elseif choiceType == "displayboard" then
    menuType = SceneEditorUIDef.OBJTYPE.DISPLAYBOARD
  elseif choiceType == "dropItemPoint" then
    menuType = SceneEditorUIDef.OBJTYPE.ITEM
  elseif choiceType == "emptyNode" or choiceType == "comboNode" or choiceType == "multiNode" then
    menuType = SceneEditorUIDef.OBJTYPE.NODE
  end
  return menuType
end

function ResourceSidebarObjListNode:ChangeObjInpector(params)
  self.lastParams = params
  if params.choiceType == "none" or params.choiceType == "multitype" then
    if self.accordionMenu then
      self.accordionMenu:CancelSelect()
    end
    if self.objSelectType then
      self.selectItemData = nil
      self.widgets.btnSelectFinsh:setVisible(false)
    end
    return
  end
  local menuType = self:ChangeTyoeEnum(params.choiceType)
  if menuType == 0 then
    self.accordionMenu:CancelSelect()
    if self.objSelectType then
      self.selectItemData = nil
      self.widgets.btnSelectFinsh:setVisible(false)
    end
    return
  end
  if self.objSearch:GetItemClickData() == nil then
    self.objSearch:Hide()
  end
  if not self.objSearch:IsOpen() then
    self.widgets.objListGroup:setVisible(true)
  end
  if menuType == SceneEditorUIDef.OBJTYPE.POS or menuType == SceneEditorUIDef.OBJTYPE.AREA then
    self:RefreshController(0)
  end
  if not self.isSelectMode and not self.model:GetIsFilter(menuType) then
    self.model:SetFilter(menuType, true)
    self:RefreshFilterData()
    self:RefreshItemList()
  end
  local srcData
  if self.objSelectType then
    srcData = self.model:GetObjDataByType(self.objSelectType)
  end
  local itemData, menuIndex, itemIndex
  if menuType == SceneEditorUIDef.OBJTYPE.NODE then
    self.accordionMenu:CancelSelect()
    local listNodes = {}
    local proj = GetInst("SceneProjectMgr"):GetCurProject()
    if proj then
      local arraySelectNode = ClientGameMgr:getCurGame():GetSelectSceneNode()
      local size = arraySelectNode:size()
      for index = 0, size - 1 do
        local value = arraySelectNode[index]
        local id = value.objid or 0
        itemData, menuIndex, itemIndex = self.model:GetDataByTypeInstanceid(menuType, id, srcData)
        self.selectItemData = itemData
        if itemData then
          if self.isSelectMode then
            self.widgets.btnSelectFinsh:setVisible(true)
          end
          local isScroll = index == size - 1
          self.accordionMenu:SetSelect(menuIndex - 1, itemIndex - 1, false, isScroll, true, true)
        else
          self.widgets.btnSelectFinsh:setVisible(false)
          self.accordionMenu:CancelSelect()
        end
      end
    end
  else
    itemData, menuIndex, itemIndex = self.model:GetDataByTypeUUID(menuType, params.choiceId, srcData)
    self.selectItemData = itemData
    if itemData then
      if self.isSelectMode then
        self.widgets.btnSelectFinsh:setVisible(true)
      end
      self.accordionMenu:SetSelect(menuIndex - 1, itemIndex - 1, false, true, true)
    else
      self.widgets.btnSelectFinsh:setVisible(false)
      self.accordionMenu:CancelSelect()
    end
  end
end

function ResourceSidebarObjListNode:RefreshSelect()
  if self.lastParams then
    self:ChangeObjInpector(self.lastParams)
  end
end

function ResourceSidebarObjListNode:HideObjInpectorView()
  self.Inpector = nil
  if self.widgets.objEdit then
    self.widgets.objEdit:setVisible(false)
  end
end

function ResourceSidebarObjListNode:OnBtnEditInspectorClicked()
  local param
  if self.Inpector.curType and self.Inpector.curType == "creature" then
    local creatureData = LivingToolMgr:getLivingTool(self.Inpector.curId)
    if creatureData and creatureData.monsterid then
      param = {
        type = "actor",
        id = creatureData.monsterid
      }
    end
  elseif self.Inpector.curType and self.Inpector.curType == "dropItemPoint" then
    local data = TriggerObjLibMgr:getDropItemByUuid(self.Inpector.curId)
    if data and data.itemid then
      param = {
        type = "item",
        id = data.itemid
      }
    end
  elseif self.Inpector.curType and self.Inpector.curType == "dropItem" then
    param = {
      type = "item",
      id = self.Inpector.curId
    }
  else
    param = {
      type = self.Inpector.curType,
      id = self.Inpector.curId
    }
  end
  if param then
    if not self.model:isEdit(param.id, nil, param.type) then
      ShowGameTips(GetS(300050), 3)
      return
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, param)
  end
end

function ResourceSidebarObjListNode:OnBtnEditLogicClicked()
  if not self.Inpector then
    return
  end
  local param
  if self.Inpector.curType and self.Inpector.curType == "actor" then
    local def = ModEditorMgr:getMonsterDefById(self.Inpector.curId) or MonsterCsv:get(self.Inpector.curId)
    if def then
      param = {
        actorClass = self.Inpector.curType,
        actorDefId = self.Inpector.curId,
        actorDefType = def.Type,
        actorName = def.Name,
        callback = function()
        end
      }
    end
  elseif self.Inpector.curType and self.Inpector.curType == "creature" then
    local creatureData = LivingToolMgr:getLivingTool(self.Inpector.curId)
    if creatureData and creatureData.monsterid then
      local def = ModEditorMgr:getMonsterDefById(creatureData.monsterid) or MonsterCsv:get(creatureData.monsterid)
      if def then
        param = {
          actorClass = "actor",
          actorDefId = creatureData.monsterid,
          actorDefType = def.Type,
          actorName = def.Name,
          callback = function()
          end
        }
      end
    end
  elseif self.Inpector.curType and self.Inpector.curType == "dropItem" then
    local def = ModEditorMgr:getItemDefById(self.Inpector.curId) or ItemDefCsv:get(self.Inpector.curId)
    if def then
      if def.EnglishName and def.EnglishName == "" then
        ShowGameTips(GetS(300050), 3)
        return
      end
      param = {
        actorClass = "item",
        actorDefId = self.Inpector.curId,
        actorDefType = def.Type,
        actorName = def.Name,
        callback = function()
        end
      }
    end
  elseif self.Inpector.curType and self.Inpector.curType == "dropItemPoint" then
    local data = TriggerObjLibMgr:getDropItemByUuid(self.Inpector.curId)
    if data and data.itemid then
      local def = ModEditorMgr:getItemDefById(data.itemid) or ItemDefCsv:get(data.itemid)
      if def then
        if def.EnglishName and def.EnglishName == "" then
          ShowGameTips(GetS(300050), 3)
          return
        end
        param = {
          actorClass = "item",
          actorDefId = data.itemid,
          actorDefType = def.Type,
          actorName = def.Name,
          callback = function()
          end
        }
      end
    end
  elseif self.Inpector.curId and self.Inpector.curType then
    local blockdef = BlockDefCsv:get(self.Inpector.curId)
    if blockdef then
      param = {
        actorClass = self.Inpector.curType,
        actorDefId = self.Inpector.curId,
        actorDefType = blockdef.Type,
        actorName = blockdef.Name,
        callback = function()
        end
      }
    end
  end
  if param then
    if not self.model:isEdit(param.actorDefId, nil, param.actorClass) then
      ShowGameTips(GetS(300050), 3)
      return
    end
    GetInst("VisualCodeInterface"):OpenVisualCode(param)
  end
end

function ResourceSidebarObjListNode:OnBtnDisplayboardClicked()
  if self.Inpector and self.Inpector.mapId and self.Inpector.curId then
    local mapid = self.Inpector.mapId
    local uuid = self.Inpector.curId
    OpenDisplayBoardPropertyView(mapid, uuid)
  end
end

function ResourceSidebarObjListNode:OnKeyDown(keyCode, ctrlIsDown, isDown)
  if InputKeyCode.SDLK_c == keyCode and ctrlIsDown and isDown then
  elseif InputKeyCode.SDLK_b == keyCode and isDown then
    self:RefreshController()
  end
end

function ResourceSidebarObjListNode:GetRevokeButtonPos()
  local pos = self.widgets.button_revoke:localToGlobal(self.widgets.button_revoke:getPosition())
  pos.x = pos.x - self.widgets.button_revoke:getWidth() / 2
  return pos
end

function ResourceSidebarObjListNode:onControllerChanged()
  local tabId = GetInst("SceneEditorUIDataCenter"):GetTabId()
  if tabId ~= SceneEditorUIDef.MAIN_TAB.TYPE_RES and tabId ~= SceneEditorUIDef.MAIN_TAB.TYPE_OBJECT then
    return
  end
  local index = self.controller:getSelectedIndex()
  if index == 1 then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.DEFAULT)
  else
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.SIDEBAR_OBJ)
  end
end

function ResourceSidebarObjListNode:ShowRevokeTip()
  if self.revokeVisible == true then
    SetNotHideSceneEditorCenterTip()
    SceneEditorShowCenterTip(GetS(300302), false, nil, true)
  end
end

function ResourceSidebarObjListNode:ShowRecoveryTip()
  if self.recoveryVisible == true then
    SetNotHideSceneEditorCenterTip()
    SceneEditorShowCenterTip(GetS(300303), false, nil, true)
  end
end

function ResourceSidebarObjListNode:OnRemove()
  local dispatcher = GetInst("MiniUIEventDispatcher")
  if dispatcher then
    for i = 1, #self.eventkeys do
      dispatcher:clearCallback(self.eventkeys[i])
    end
  end
  self.eventkeys = {}
  self.accordionMenu:OnRemove()
  self.accordionMenu = nil
  self.objSearch:OnRemove()
  self.objSearch = nil
end
