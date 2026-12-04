local raceDetailMainAutoGen = Class("raceDetailMainAutoGen", ClassList.MiniUICommonNodeClass)
local raceDetailMainCtrl, raceDetailMainModel, raceDetailMainView = GetInst("MiniUIManager"):GetMVC("raceDetailMainAutoGen")

function raceDetailMainAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("raceDetailMainAutoGen", {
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

function raceDetailMainAutoGen:onShow()
  self.ctrl:Refresh()
end

function raceDetailMainAutoGen:onHide()
  self.ctrl:Reset()
end

function raceDetailMainAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function raceDetailMainCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_closeBtn, UIEventType_Click, function(obj, context)
    if self.M_closeBtnClick then
      self:M_closeBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_shareBtn, UIEventType_Click, function(obj, context)
    if self.M_shareBtnClick then
      self:M_shareBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_tabBtnList, UIEventType_ClickItem, function(obj, context)
    if self.M_tabBtnListClickItem then
      self:M_tabBtnListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_tabBtnList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_tabBtnListItemRenderer then
      self:M_tabBtnListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_dropMenu, UIEventType_Click, function(obj, context)
    if self.M_dropMenuClick then
      self:M_dropMenuClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_dropMenu, UIEventType_Changed, function(obj, context)
    if self.M_dropMenuChanged then
      self:M_dropMenuChanged(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_worskList, UIEventType_ClickItem, function(obj, context)
    if self.M_worskListClickItem then
      self:M_worskListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.m_worskList, "GList.itemRenderer", function(comp, idx, obj)
    if self.M_worskListItemRenderer then
      self:M_worskListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.m_ctrBtn, UIEventType_Click, function(obj, context)
    if self.M_ctrBtnClick then
      self:M_ctrBtnClick(obj, context)
    end
  end)
end

function raceDetailMainView:GetHandleNodes()
  self.widgets = {}
  self.widgets.m_closeBtn = self.root:getChild("m_closeBtn")
  self.widgets.m_shareBtn = self.root:getChild("m_shareBtn")
  self.widgets.m_tabBtnList = self.root:getChild("m_tabBtnList")
  self.widgets.m_dropMenu = self.root:getChild("m_dropMenu")
  self.widgets.m_worskList = self.root:getChild("m_worskList")
  self.widgets.m_ctrBtn = self.root:getChild("m_ctrBtn")
end
