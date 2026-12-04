local MapUploadDetailsAutoGen = Class("MapUploadDetailsAutoGen", ClassList.MiniUICommonNodeClass)
local MapUploadDetailsCtrl, MapUploadDetailsModel, MapUploadDetailsView = GetInst("MiniUIManager"):GetMVC("MapUploadDetailsAutoGen")

function MapUploadDetailsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MapUploadDetailsAutoGen", {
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
  self.enableEscapeClose = true
end

function MapUploadDetailsAutoGen:onShow()
  self.ctrl:Refresh()
end

function MapUploadDetailsAutoGen:onHide()
  self.ctrl:Reset()
end

function MapUploadDetailsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MapUploadDetailsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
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
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.statusBtn, UIEventType_Click, function(obj, context)
    if self.StatusBtnClick then
      self:StatusBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.statusUI, UIEventType_Click, function(obj, context)
    if self.StatusUIClick then
      self:StatusUIClick(obj, context)
    end
  end)
end

function MapUploadDetailsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChildByPath("frame.m2_returnBtn")
  self.widgets.tabList = self.root:getChild("m2_tabList")
  self.widgets.statusBtn = self.root:getChild("m2_statusBtn")
  self.widgets.statusUI = self.root:getChild("m2_statusUI")
  self.widgets.noMapUI = self.root:getChild("m2_noMapUI")
end
