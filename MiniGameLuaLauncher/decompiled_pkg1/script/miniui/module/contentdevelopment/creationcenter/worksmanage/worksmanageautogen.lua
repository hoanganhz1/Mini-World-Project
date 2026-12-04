local WorksManageAutoGen = Class("WorksManageAutoGen", ClassList.MiniUICommonNodeClass)
local WorksManageCtrl, WorksManageModel, WorksManageView = GetInst("MiniUIManager"):GetMVC("WorksManageAutoGen")

function WorksManageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WorksManageAutoGen", {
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

function WorksManageAutoGen:onShow()
  self.ctrl:Refresh()
end

function WorksManageAutoGen:onHide()
  self.ctrl:Reset()
end

function WorksManageAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WorksManageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
    if self.TabListClickItem then
      self:TabListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabListItemRenderer then
      self:TabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mapList, UIEventType_ClickItem, function(obj, context)
    if self.MapListClickItem then
      self:MapListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mapList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MapListItemRenderer then
      self:MapListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.expansionBtn, UIEventType_Click, function(obj, context)
    if self.ExpansionBtnClick then
      self:ExpansionBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.uploadBtn, UIEventType_Click, function(obj, context)
    if self.UploadBtnClick then
      self:UploadBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.startCreatBtn, UIEventType_Click, function(obj, context)
    if self.StartCreatBtnClick then
      self:StartCreatBtnClick(obj, context)
    end
  end)
end

function WorksManageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.tabList = self.root:getChild("m2_tabList")
  self.widgets.mapList = self.root:getChild("m2_mapList")
  self.widgets.expansionLbl = self.root:getChild("m2_expansionLbl")
  self.widgets.expansionBtn = self.root:getChild("m2_expansionBtn")
  self.widgets.uploadBtn = self.root:getChild("m2_uploadBtn")
  self.widgets.startCreatBtn = self.root:getChildByPath("m2_noMapUI.m2_startCreatBtn")
  self.widgets.noMapUI = self.root:getChild("m2_noMapUI")
end
