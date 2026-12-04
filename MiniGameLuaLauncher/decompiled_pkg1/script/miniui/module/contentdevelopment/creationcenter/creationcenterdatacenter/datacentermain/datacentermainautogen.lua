local DataCenterMainAutoGen = Class("DataCenterMainAutoGen", ClassList.MiniUICommonNodeClass)
local DataCenterMainCtrl, DataCenterMainModel, DataCenterMainView = GetInst("MiniUIManager"):GetMVC("DataCenterMainAutoGen")

function DataCenterMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("DataCenterMainAutoGen", {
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

function DataCenterMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function DataCenterMainAutoGen:onHide()
  self.ctrl:Reset()
end

function DataCenterMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function DataCenterMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnTab0, UIEventType_Click, function(obj, context)
    if self.M_btnTab0Click then
      self:M_btnTab0Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnTab1, UIEventType_Click, function(obj, context)
    if self.M_btnTab1Click then
      self:M_btnTab1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_workList, UIEventType_ClickItem, function(obj, context)
    if self.M_workListClickItem then
      self:M_workListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_workList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_workListItemRenderer then
      self:M_workListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnDrop, UIEventType_Click, function(obj, context)
    if self.M_btnDropClick then
      self:M_btnDropClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnDrop, UIEventType_Changed, function(obj, context)
    if self.M_btnDropChanged then
      self:M_btnDropChanged(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_plateformBtn, UIEventType_Click, function(obj, context)
    if self.M_plateformBtnClick then
      self:M_plateformBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_btnHelp, UIEventType_Click, function(obj, context)
    if self.M_btnHelpClick then
      self:M_btnHelpClick(obj, context)
    end
  end)
end

function DataCenterMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_btnTab0 = self.root:getChild("m_btnTab0")
  self.widgets.m_btnTab1 = self.root:getChild("m_btnTab1")
  self.widgets.m_workList = self.root:getChild("m_workList")
  self.widgets.m_btnDrop = self.root:getChild("m_btnDrop")
  self.widgets.m_plateformBtn = self.root:getChild("m_plateformBtn")
  self.widgets.m_btnHelp = self.root:getChild("m_btnHelp")
end
