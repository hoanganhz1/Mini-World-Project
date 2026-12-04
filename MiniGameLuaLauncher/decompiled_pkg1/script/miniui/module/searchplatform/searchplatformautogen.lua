local SearchPlatformAutoGen = Class("SearchPlatformAutoGen", ClassList.MiniUICommonNodeClass)
local SearchPlatformCtrl, SearchPlatformModel, SearchPlatformView = GetInst("MiniUIManager"):GetMVC("SearchPlatformAutoGen")

function SearchPlatformAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("SearchPlatformAutoGen", {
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

function SearchPlatformAutoGen:onShow()
  self.ctrl:Refresh()
end

function SearchPlatformAutoGen:onHide()
  self.ctrl:Reset()
end

function SearchPlatformAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function SearchPlatformCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_return, UIEventType_Click, function(obj, context)
    if self.Btn_returnClick then
      self:Btn_returnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_search, UIEventType_Click, function(obj, context)
    if self.Btn_searchClick then
      self:Btn_searchClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabListItemRenderer then
      self:TabListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.commonResultList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CommonResultListItemRenderer then
      self:CommonResultListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabResultList, "GList.itemRenderer", function(comp, idx, obj)
    if self.TabResultListItemRenderer then
      self:TabResultListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_refresh, UIEventType_Click, function(obj, context)
    if self.Btn_refreshClick then
      self:Btn_refreshClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_delete, UIEventType_Click, function(obj, context)
    if self.Btn_deleteClick then
      self:Btn_deleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_clear, UIEventType_Click, function(obj, context)
    if self.Btn_clearClick then
      self:Btn_clearClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.recommendList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecommendListItemRenderer then
      self:RecommendListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.historyList, "GList.itemRenderer", function(comp, idx, obj)
    if self.HistoryListItemRenderer then
      self:HistoryListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.editbox, UIEventType_LostFocus, function(obj, context)
    if self.Editbox_LostFocus then
      self:Editbox_LostFocus(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.editbox, UIEventType_TextChange, function(obj, context)
    if self.Editbox_TextChange then
      self:Editbox_TextChange(obj, context)
    end
  end)
end

function SearchPlatformView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_return = self.root:getChild("btn_return")
  self.widgets.btn_search = self.root:getChild("btn_search")
  self.widgets.tabList = self.root:getChild("tabList")
  self.widgets.commonResultList = self.root:getChild("commonResultList")
  self.widgets.tabResultList = self.root:getChild("tabResultList")
  self.widgets.btn_refresh = self.root:getChild("btn_refresh")
  self.widgets.btn_delete = self.root:getChild("btn_delete")
  self.widgets.btn_clear = self.root:getChild("btn_clear")
  self.widgets.recommendList = self.root:getChild("recommendList")
  self.widgets.historyList = self.root:getChild("historyList")
  self.widgets.editbox = self.root:getChild("editbox")
  self.ctrl_tab = self.root:getController("c1")
  self.ctrl_isResultNull = self.root:getController("c2")
  self.ctrl_isHomePage = self.root:getController("c3")
end
