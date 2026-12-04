local UgcBluePrintListAutoGen = Class("UgcBluePrintListAutoGen", ClassList.MiniUICommonNodeClass)
local UgcBluePrintListCtrl, UgcBluePrintListModel, UgcBluePrintListView = GetInst("MiniUIManager"):GetMVC("UgcBluePrintListAutoGen")

function UgcBluePrintListAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("UgcBluePrintListAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function UgcBluePrintListAutoGen:onShow()
  self.ctrl:Refresh()
end

function UgcBluePrintListAutoGen:onHide()
  self.ctrl:Reset()
end

function UgcBluePrintListAutoGen:onRemove()
  self.ctrl:Reset()
  self.ctrl:UnRegisterUIEvents()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function UgcBluePrintListCtrl:UnRegisterUIEvents()
  if self.customClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.customType, self.customClickHandle)
    self.customClickHandle = nil
  end
  if self.officialClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.officialType, self.officialClickHandle)
    self.officialClickHandle = nil
  end
  if self.btnCloseHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.btnClose, self.btnCloseHandle)
    self.btnCloseHandle = nil
  end
  if self.itemRroviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRroviderHandle)
    self.itemRroviderHandle = nil
  end
  if self.itemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list, self.itemRendererHandle)
    self.itemRendererHandle = nil
  end
  if self.officialItemRroviderHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.officialItemRroviderHandle)
    self.officialItemRroviderHandle = nil
  end
  if self.officialItemRendererHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.officialItemRendererHandle)
    self.officialItemRendererHandle = nil
  end
  if self.searchTextHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.searchText, self.searchTextHandle)
    self.searchTextHandle = nil
  end
  if self.searchTextChangeHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.searchText, self.searchTextChangeHandle)
    self.searchTextChangeHandle = nil
  end
  if self.searchTextFinishHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.searchText, self.searchTextFinishHandle)
    self.searchTextFinishHandle = nil
  end
  if self.styleListItemClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.styleList, self.styleListItemClick)
    self.styleListItemClick = nil
  end
  if self.styleListItemRightClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.styleList, self.styleListItemRightClick)
    self.styleListItemRightClick = nil
  end
  if self.listScrollHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.listScrollHandle)
    self.listScrollHandle = nil
  end
  if self.listScrollEndHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.listScrollEndHandle)
    self.listScrollEndHandle = nil
  end
  if self.listTouchBeginHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.listTouchBeginHandle)
    self.listTouchBeginHandle = nil
  end
  if self.listTouchEndHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.listTouchEndHandle)
    self.listTouchEndHandle = nil
  end
  if self.listMouseWheelHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.list_official, self.listMouseWheelHandle)
    self.listMouseWheelHandle = nil
  end
end

function UgcBluePrintListCtrl:RegisterUIEvents()
  self.customClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.customType, UIEventType_Click, function(obj, context)
    if self.CustomTypeClick then
      self:CustomTypeClick(obj, context)
    end
  end)
  self.officialClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.officialType, UIEventType_Click, function(obj, context)
    if self.OfficialTypeClick then
      self:OfficialTypeClick(obj, context)
    end
  end)
  self.btnCloseHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btnClose, UIEventType_Click, function(obj, context)
    if self.BtnCloseClick then
      self:BtnCloseClick(obj, context)
    end
  end)
  self.resLibHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.resLib, UIEventType_Click, function(obj, context)
    if self.ResLibClick then
      self:ResLibClick(obj, context)
    end
  end)
  self.whiteListHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addBtn, UIEventType_Click, function(obj, context)
    if self.AddBtnClick then
      self:AddBtnClick(obj, context)
    end
  end)
  self.itemRroviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.itemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.officialItemRroviderHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_official, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.officialItemRendererHandle = GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_official, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.searchTextHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchText, UIEventType_LostFocus, function(obj, context)
    if self.InputSearchFinish then
      self:InputSearchFinish(obj, context)
    end
  end)
  self.searchTextChangeHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchText, UIEventType_KeyReturn, function(obj, context)
    if self.InputSearchFinish then
      self:InputSearchFinish(obj, context)
    end
  end)
  self.searchTextFinishHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchText, UIEventType_TextChange, function(obj, context)
    if self.InputTextChange then
      self:InputTextChange(obj, context)
    end
  end)
  self.styleListItemClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.styleList, UIEventType_ClickItem, function(obj, context)
    if self.StyleListItemClick then
      self:StyleListItemClick(obj, context)
    end
  end)
  self.styleListItemRightClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.styleList, UIEventType_RightClickItem, function(obj, context)
    if self.StyleListItemClick then
      self:StyleListItemClick(obj, context)
    end
  end)
  self.listScrollHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_official, UIEventType_Scroll, function(obj, context)
    if self.OnListScroll then
      self:OnListScroll(obj, context)
    end
  end)
  self.listScrollEndHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_official, UIEventType_ScrollEnd, function(obj, context)
    if self.OnListScrollEnd then
      self:OnListScrollEnd(obj, context)
    end
  end)
  self.listTouchBeginHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_official, UIEventType_TouchBegin, cc.handler(self, self.OnListTouchBegin))
  self.listTouchEndHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_official, UIEventType_TouchEnd, cc.handler(self, self.OnListTouchEnd))
  self.listMouseWheelHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_official, UIEventType_MouseWheel, cc.handler(self, self.OnListMouseWheel))
end

function UgcBluePrintListView:GetHandleNodes()
  self.widgets = {}
  self.widgets.customType = self.root:getChildByPath("m2_node.m2_customType")
  self.widgets.officialType = self.root:getChildByPath("m2_node.m2_officialType")
  self.widgets.pageName = self.root:getChildByPath("m2_node.m2_pageName")
  self.widgets.addBtn = self.root:getChildByPath("m2_node.m2_addBtn")
  self.widgets.resLib = self.root:getChildByPath("m2_node.m2_resLib")
  self.widgets.btnClose = self.root:getChildByPath("m2_node.btnClose")
  self.widgets.list = self.root:getChildByPath("m2_node.m2_list")
  self.widgets.list_official = self.root:getChildByPath("m2_node.m2_list_1")
  self.widgets.scrollPane = self.widgets.list_official:getScrollPane()
  self.widgets.searchText = self.root:getChildByPath("m2_node.m2_searchText")
  self.widgets.node = self.root:getChild("m2_node")
  self.widgets.styleList = self.root:getChildByPath("m2_node.styleList")
  self.pageController = self.widgets.node:getController("checked")
end
