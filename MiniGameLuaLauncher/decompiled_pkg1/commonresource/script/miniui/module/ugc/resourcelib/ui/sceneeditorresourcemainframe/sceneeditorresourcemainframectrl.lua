local SceneEditorResourceMainFrameCtrl = Class("SceneEditorResourceMainFrameCtrl", ClassList.UIBaseCtrl)

function SceneEditorResourceMainFrameCtrl:Create(param)
  return ClassList.SceneEditorResourceMainFrameCtrl.new(param)
end

function SceneEditorResourceMainFrameCtrl:Init(param)
  self.super:Init(param)
  self.msgHandler = GetInst("SceneEditorMsgHandler")
  GetInst("SceneEditorResourceUIHelp"):LoadResourceData()
end

function SceneEditorResourceMainFrameCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitChildNode()
  local param = {
    view = self.view,
    mask = self.view.widgets.mask
  }
  self.searchPanelNode = ClassList.SceneEditorResourceSearchMain.new(param)
end

function SceneEditorResourceMainFrameCtrl:Refresh()
  self.super:Refresh()
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorCmdDestoryBlock", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorCmdPlaceBlock", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceMain", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceList", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceItemManage", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceSetting", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceSearchList", true)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceAddModel", true)
  SceneEditorUIInterface:HotFixMvcClass("UGCMapResource", true)
  SceneEditorUIInterface:HotFixMvcClass("UGCMapResourceMgr", true)
  GetInst("UGCCommon"):HotFixMvcClass("SceneEditorResourceImport")
  UGCBluePrintMgrIns:SortBluePrints(CustomBluePrint)
  GetInst("ResourceLibDataManager"):LoadBluePrint(1)
  self.view:RefreshUI()
  for index, value in ipairs(self.define.ChildNodeList) do
    if value.Refresh then
      value:Refresh()
    end
  end
  self._callFuncTab = self:EventTab()
  self.msgHandler:regByEventTab(self._callFuncTab)
  local previewVisible = self.define.childNode.itemList:GetIsShowPreview()
  if previewVisible and self.view.widgets.preview then
    local previewGearVisible = self.view.widgets.preview:getInternalVisible()
    local param = {}
    self:CreateOrDestoryPreview(previewGearVisible, {
      incomingParam = param,
      root = self.view.widgets.preview
    })
  end
  self.view:OnMaskDown()
  if self.model:GetIsSearching() then
    self.view:OnCloseSearch()
  end
  self.isHideResourceBag = false
end

function SceneEditorResourceMainFrameCtrl:Reset()
  self.super:Reset()
  for index, value in ipairs(self.define.ChildNodeList) do
    if value.Reset then
      value:Reset()
    end
  end
  self.msgHandler:unregByEventTab(self._callFuncTab)
  self:DestroyPreviewMvc()
  self.view:DropMousePickItem()
  local OldUiTipsHackItem = getglobal("OldUITipsHackItem")
  if OldUiTipsHackItem then
    OldUiTipsHackItem:Hide()
  end
end

function SceneEditorResourceMainFrameCtrl:OnRemove()
  for index, value in ipairs(self.define.ChildNodeList) do
    if value.OnRemove then
      value:OnRemove()
    end
  end
  if self.searchPanelNode then
    self.searchPanelNode:OnRemove()
  end
end

function SceneEditorResourceMainFrameCtrl:FGUIHandleEvent(eventName)
end

function SceneEditorResourceMainFrameCtrl:MainCloseClick(notOpenBagFlag)
  self.msgHandler:dispatcher(SceneEditorUIDef.common.close_resource_pool)
  if self.isHideResourceBag then
    self.isHideResourceBag = false
    self.msgHandler:dispatcher(SceneEditorUIDef.common.show_resource_shortcut, {fromResourcePool = true, notOpenBagFlag = notOpenBagFlag})
  end
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Close", "click", {standby1 = 1})
  end
  GetInst("UgcBluePrintUIHelper"):SetOpenBluePrintCB(nil)
end

function SceneEditorResourceMainFrameCtrl:InitChildNode()
  self.define.childNode = {}
  local param = {
    ctrl = self,
    model = self.model,
    view = self.view,
    nodeList = self.define.childNode
  }
  self.define.childNode.main = ClassList.SceneEditorResourceMain.new(param)
  self.define.childNode.itemList = ClassList.SceneEditorResourceList.new(param)
  self.define.childNode.itemManage = ClassList.SceneEditorResourceItemManage.new(param)
  self.define.childNode.setting = ClassList.SceneEditorResourceSetting.new(param)
  self.define.childNode.searchList = ClassList.SceneEditorResourceSearchList.new(param)
  self.define.childNode.addModel = ClassList.SceneEditorResourceAddModel.new(param)
  self.define.ChildNodeList = {}
  table.insert(self.define.ChildNodeList, self.define.childNode.main)
  table.insert(self.define.ChildNodeList, self.define.childNode.itemList)
  table.insert(self.define.ChildNodeList, self.define.childNode.itemManage)
  table.insert(self.define.ChildNodeList, self.define.childNode.setting)
  table.insert(self.define.ChildNodeList, self.define.childNode.searchList)
  table.insert(self.define.ChildNodeList, self.define.childNode.addModel)
  if not check_apiid_ver_conditions(ns_version.resource_import_model, false) then
    self.define.childNode.addModel:SetImportButtonVisible(false)
  end
end

function SceneEditorResourceMainFrameCtrl:managerClick()
  local status = GetInst("SceneEditorResourceUIHelp"):GetManageModelStatus()
  if status then
    GetInst("SceneEditorResourceUIHelp"):StopManage()
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_OPERATION", "Unmanage", "click")
  else
    GetInst("SceneEditorResourceUIHelp"):StartManage()
    CurMainPlayer:setItem(0, MOUSE_PICKITEM_INDEX, 0)
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Manage", "click", {
      standby1 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceMainFrameCtrl:libBtnRefresh(libType)
  self.view:RefreshlibBtn(libType)
end

function SceneEditorResourceMainFrameCtrl:EventTab()
  local switch = {
    [SceneEditorResourceDef.event.show_map_lib] = function()
      local curLib = self.model:GetCurLib()
      if curLib == SceneEditorResourceDef.showlib.map then
        return
      end
      GetInst("SceneEditorResourceUIHelp"):StopManage()
      self.model:SetCurLib(SceneEditorResourceDef.showlib.map)
      self:libBtnRefresh(SceneEditorResourceDef.showlib.map)
      local isSearching = self.model:GetIsSearching()
      if isSearching then
        self:OnSearch()
      end
    end,
    [SceneEditorResourceDef.event.show_res_lib] = function()
      local curLib = self.model:GetCurLib()
      if curLib == SceneEditorResourceDef.showlib.res then
        return
      end
      GetInst("SceneEditorResourceUIHelp"):StopManage()
      self.model:SetCurLib(SceneEditorResourceDef.showlib.res)
      self:libBtnRefresh(SceneEditorResourceDef.showlib.res)
      local isSearching = self.model:GetIsSearching()
      if isSearching then
        self:OnSearch()
      end
    end,
    [SceneEditorUIDef.common.show_resource_list_popup] = function(eventName, param)
      self.view:ShowRightListTip(param)
    end,
    [SceneEditorUIDef.common.open_preview] = function()
      self:OnOpenOrClosePreview(true)
    end,
    [SceneEditorUIDef.common.close_preview] = function()
      self:OnOpenOrClosePreview(false)
    end,
    [SceneEditorUIDef.common.switch_preview] = function(eventName, param)
      if self.define.childNode.itemList then
        self.define.childNode.itemList:SetIsShowPreview(param)
        self.define.childNode.itemList:RefreshMidlistWithoutParam()
      end
    end,
    [SceneEditorUIDef.common.refresh_resource_pool] = function(eventName, param)
      local isVisible = true
      local libType = self.model:GetCurLib()
      param.viewMenu = self:GetCurViewMenu(libType, param.firstClassifyID)
      if param.viewMenu and param.viewMenu[1] then
        isVisible = param.viewMenu[1] ~= 0
      end
      self.view:SetButtonEyeVisible(isVisible)
    end,
    [SceneEditorUIDef.common.show_add_model] = function()
      local lib = GetInst("ResourceLibDataManager"):GetLibrary()
      self.view:OpenAddModel()
      if self.define.childNode.addModel then
        self.define.childNode.addModel:ShowType(lib, 1)
      end
    end,
    [SceneEditorUIDef.common.show_add_action] = function()
      local lib = GetInst("ResourceLibDataManager"):GetLibrary()
      self.view:OpenAddModel()
      if self.define.childNode.addModel then
        self.define.childNode.addModel:ShowType(lib, 2)
      end
    end,
    [SceneEditorUIDef.common.show_import_view] = function()
      self.view:ShowMask(true)
    end,
    [SceneEditorUIDef.common.close_import_view] = function()
      self.view:OnMaskDown()
    end,
    [SceneEditorUIDef.common.open_model_introduction] = function(eventName, param)
      self:OnAddModelClose()
      self:MainCloseClick(true)
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.recover_resource_shortcut)
    end,
    [SceneEditorResourceDef.event.show_search_result] = function(eventName, param)
      self.view:RefreshSearchText(param.SearchText)
      self.view:ShowSearchList()
      if self.define.childNode.searchList then
        self.define.childNode.searchList:RefreshUI(param)
      end
      self.lastEyeVisible = self.view:GetButtonEyeVisible()
      self.view:SetButtonEyeVisible(false)
      self.model:SetIsSearching(true)
    end,
    [SceneEditorResourceDef.event.close_show_search] = function()
      self.view:RefreshSearchText(nil)
      self.view:ShowItemList()
      self.view:SetButtonEyeVisible(self.lastEyeVisible)
      self.model:SetIsSearching(false)
    end,
    [SceneEditorResourceDef.event.import_model] = function()
      self:OnAddModelClose()
      self:MainCloseClick(true)
    end,
    [SceneEditorResourceDef.event.setting_ui_sort] = function(eventName, param)
      self:ChangeButtonEye(param)
    end,
    [SceneEditorResourceDef.event.setting_pluginpkg_changed] = function(eventName, param)
      self:ChangeButtonEye(param)
    end,
    [SceneEditorResourceDef.event.setting_model_changed] = function(eventName, param)
      self:ChangeButtonEye(param)
    end,
    [SceneEditorResourceDef.event.setting_action_changed] = function(eventName, param)
      self:ChangeButtonEye(param)
    end,
    [SceneEditorResourceDef.event.show_first_classify] = function()
      local controller = self.view:GetButtonEyeController()
      if controller then
        controller:setSelectedPage("close")
      end
      if self.define.childNode.setting then
        self.define.childNode.setting:ResetData()
      end
    end,
    [SceneEditorResourceDef.event.show_list_page] = function()
      local controller = self.view:GetButtonEyeController()
      if controller then
        controller:setSelectedPage("close")
      end
      if self.define.childNode.setting then
        self.define.childNode.setting:ResetData()
      end
    end,
    [SceneEditorResourceDef.event.open_manager_model] = function()
      self.view:ShowBkg()
    end,
    [SceneEditorResourceDef.event.close_manager_model] = function()
      self.view:HideBkg()
    end
  }
  return switch
end

function SceneEditorResourceMainFrameCtrl:PreviewBtnClick(obj, context)
  if self.define.childNode.setting then
    local param = {}
    param.value = {}
    param.value[1] = 1
    param.value[2] = 1
    param.value[3] = 1
    param.value[4] = 1
    param.value[5] = true
    if self.define.childNode.itemList then
      local _pageIndex, _firstClassifyID, _secondClassifyID = self.define.childNode.itemList:GetPageIndexAndFirstClassifyAndSecondClassify()
      local libType = self.model:GetCurLib()
      param.viewMenu = self:GetCurViewMenu(libType, _firstClassifyID)
      param.pageIndex = _pageIndex
      param.firstClassifyID = _firstClassifyID
      param.secondClassifyID = _secondClassifyID
      local status = self.define.childNode.itemList:GetListControlStatus()
      if 0 == status or 1 == status then
        param.value[5] = false
      end
      param.value[6] = GetInst("ResourceLibDataManager"):GetUploadResourceTips(_firstClassifyID)
    end
    self.view:OpenSettiing()
    self.define.childNode.setting:ShowUI(param)
    if GetInst("UGCCommon") then
      GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Setting", "click")
    end
  end
end

function SceneEditorResourceMainFrameCtrl:GetCurViewMenu(libType, firstClassifyID)
  local viewMenu = {}
  if firstClassifyID == 1 then
    viewMenu = {5}
  elseif firstClassifyID == 2 then
    viewMenu = {5}
  elseif firstClassifyID == 3 then
    viewMenu = {5}
  elseif firstClassifyID == 4 then
    viewMenu = {5}
  elseif firstClassifyID == 5 then
    viewMenu = {1}
  elseif firstClassifyID == 6 then
    viewMenu = {5}
  elseif firstClassifyID == 7 then
    viewMenu = {5}
  elseif firstClassifyID == 8 then
    viewMenu = {5}
  elseif firstClassifyID == 9 then
    viewMenu = {5}
  elseif firstClassifyID == 10 then
    if libType == SceneEditorResourceDef.showlib.map then
      viewMenu = {2}
    elseif libType == SceneEditorResourceDef.showlib.res then
      viewMenu = {2, 6}
    end
  elseif firstClassifyID == 11 then
    if libType == SceneEditorResourceDef.showlib.map then
      viewMenu = {3, 5}
    elseif libType == SceneEditorResourceDef.showlib.res then
      viewMenu = {
        3,
        5,
        6
      }
    end
  elseif firstClassifyID == 12 then
    if libType == SceneEditorResourceDef.showlib.map then
      viewMenu = {4, 5}
    elseif libType == SceneEditorResourceDef.showlib.res then
      viewMenu = {
        4,
        5,
        6
      }
    end
  elseif firstClassifyID == 13 then
    if libType == SceneEditorResourceDef.showlib.map then
      viewMenu = {5}
    elseif libType == SceneEditorResourceDef.showlib.res then
      viewMenu = {5, 6}
    end
  elseif firstClassifyID == 14 then
    viewMenu = {5}
  elseif firstClassifyID == 15 then
    viewMenu = {0}
  elseif firstClassifyID == 16 then
    viewMenu = {0}
  end
  return viewMenu
end

function SceneEditorResourceMainFrameCtrl:SearchBtnClick(obj, context)
  SceneEditorUIInterface:HotFixMvcClass("SceneEditorResourceSearchMain", true)
  if not self.searchPanelNode then
    local param = {
      view = self.view,
      mask = self.view.widgets.mask
    }
    self.searchPanelNode = ClassList.SceneEditorResourceSearchMain.new(param)
  end
  self.searchPanelNode:OnShow()
  self.view:DropMousePickItem()
  if GetInst("UGCCommon") then
    GetInst("UGCCommon"):StandReportEventUGCResourcePool("RESOURCE_BACKPACK_MANAGEMENTBAR", "Search", "click", {
      standby1 = GetInst("ResourceLibDataManager"):GetLibrary()
    })
  end
end

function SceneEditorResourceMainFrameCtrl:OnSearch()
  if self.searchPanelNode then
    self.searchPanelNode:OnSearch()
  end
end

function SceneEditorResourceMainFrameCtrl:OnOpenOrClosePreview(bOpen)
  if self.view.widgets.preview then
    local previewGearVisible = self.view.widgets.preview:getInternalVisible()
    local previewVisible = self.view.widgets.preview:isVisible()
    local param = {}
    self:CreateOrDestoryPreview(previewGearVisible, {
      incomingParam = param,
      root = self.view.widgets.preview
    })
  end
end

function SceneEditorResourceMainFrameCtrl:CreateOrDestoryPreview(visible, param)
  if visible then
    if self.previewCtrlInst == nil then
      self:InitPreviewMVC(param)
    end
    self.previewModelInst:OnShow()
    self.previewViewInst:OnShow()
    self.previewCtrlInst:OnShow()
  else
    if self.previewCtrlInst then
      self.previewCtrlInst:OnHide()
    end
    if self.previewModelInst then
      self.previewModelInst:OnHide()
    end
    if self.previewViewInst then
      self.previewViewInst:OnHide()
    end
  end
end

function SceneEditorResourceMainFrameCtrl:InitPreviewMVC(param)
  local SceneEditorResourcePreviewCtrl = ClassList.SceneEditorResourcePreviewCtrl
  local SceneEditorResourcePreviewModel = ClassList.SceneEditorResourcePreviewModel
  local SceneEditorResourcePreviewView = ClassList.SceneEditorResourcePreviewView
  if not (SceneEditorResourcePreviewCtrl and SceneEditorResourcePreviewModel) or not SceneEditorResourcePreviewView then
    print("error not found class")
    return
  end
  self.previewCtrlInst = SceneEditorResourcePreviewCtrl:Create({
    incomingParam = param.incomingParam,
    parasiticCls = self
  })
  self.previewModelInst = SceneEditorResourcePreviewModel:Create({
    define = self.previewCtrlInst.define,
    incomingParam = param.incomingParam
  })
  self.previewViewInst = SceneEditorResourcePreviewView:Create({
    define = self.previewCtrlInst.define,
    root = param.root
  })
end

function SceneEditorResourceMainFrameCtrl:DestroyPreviewMvc()
  if self.previewCtrlInst then
    self.previewCtrlInst:OnHide()
    self.previewCtrlInst:OnDestroy()
    self.previewCtrlInst = nil
  end
  if self.previewModelInst then
    self.previewModelInst:OnHide()
    self.previewModelInst:OnDestroy()
    self.previewModelInst = nil
  end
  if self.previewViewInst then
    self.previewViewInst:OnHide()
    self.previewViewInst:OnDestroy()
    self.previewViewInst = nil
  end
end

function SceneEditorResourceMainFrameCtrl:OnPreviewTouchBegin()
  UIEndDrag("MousePickItem")
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.pc_throw_item)
end

function SceneEditorResourceMainFrameCtrl:OnAddModelClose()
  self.view:OnMaskDown()
end

function SceneEditorResourceMainFrameCtrl:GetCurLib()
  return self.model:GetCurLib()
end

function SceneEditorResourceMainFrameCtrl:IsSearchPanelVisible()
  if not self.view.root:isVisible() then
    return false
  end
  if self.searchPanelNode and self.searchPanelNode:IsUIVisible() then
    return true
  end
  return false
end

function SceneEditorResourceMainFrameCtrl:ShowCenterTips(name, callback)
  self.view:ShowCenterTips(name, callback)
end

function SceneEditorResourceMainFrameCtrl:ShowItemListByParam(lib, pageIndex, firstClassifyID, id)
  if lib then
    local libraryType = GetInst("ResourceLibDataManager"):GetLibraryTypeConfig()
    if lib == libraryType.RES then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_res_lib)
    elseif lib == libraryType.MAP then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.show_map_lib)
    end
    if self.define.childNode.itemList and pageIndex then
      self.define.childNode.itemList:PageTo(pageIndex, false)
      if firstClassifyID then
        self.define.childNode.itemList:SelectLeftListItem(pageIndex, firstClassifyID)
        if id then
          self.define.childNode.itemList:SelectMidListModelItem(id)
        end
      end
    end
  end
end

function SceneEditorResourceMainFrameCtrl:ChangeButtonEye(param)
  if param and param.type then
    local controller = self.view:GetButtonEyeController()
    if controller then
      if param.type == 1 then
        controller:setSelectedPage("close")
      else
        controller:setSelectedPage("open")
      end
    end
  end
end

function SceneEditorResourceMainFrameCtrl:IsSearching()
  return self.model:GetIsSearching()
end

function SceneEditorResourceMainFrameCtrl:ShowMask(state, alpha)
  self.view:ShowMask(state, alpha)
end

function SceneEditorResourceMainFrameCtrl:SetHideResourceBag(flag)
  self.isHideResourceBag = flag
end
