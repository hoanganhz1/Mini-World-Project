local musicLibraryAutoGen = Class("musicLibraryAutoGen", ClassList.MiniUICommonNodeClass)
local musicLibraryCtrl, musicLibraryModel, musicLibraryView = GetInst("MiniUIManager"):GetMVC("musicLibraryAutoGen")

function musicLibraryAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("musicLibraryAutoGen", {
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

function musicLibraryAutoGen:onShow()
  self.ctrl:Refresh()
end

function musicLibraryAutoGen:onHide()
  self.ctrl:Reset()
end

function musicLibraryAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function musicLibraryCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_tab, UIEventType_ClickItem, function(obj, context)
    if self.List_tabClickItem then
      self:List_tabClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_tab, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_tabItemRenderer then
      self:List_tabItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_return, UIEventType_Click, function(obj, context)
    if self.Btn_returnClick then
      self:Btn_returnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchButtonSearch, UIEventType_Click, function(obj, context)
    if self.SearchButtonSearchClick then
      self:SearchButtonSearchClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.searchButtonSearchClose, UIEventType_Click, function(obj, context)
    if self.SearchButtonSearchCloseClick then
      self:SearchButtonSearchCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonOrder, UIEventType_Click, function(obj, context)
    if self.ButtonOrderClick then
      self:ButtonOrderClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_save, UIEventType_Click, function(obj, context)
    if self.Btn_saveClick then
      self:Btn_saveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_tick, UIEventType_Click, function(obj, context)
    if self.Btn_tickClick then
      self:Btn_tickClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_presetList, UIEventType_Click, function(obj, context)
    if self.Btn_presetList then
      self:Btn_presetList(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_tipsN22Btn_move, UIEventType_Click, function(obj, context)
    if self.Frame_tipsN22Btn_moveClick then
      self:Frame_tipsN22Btn_moveClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_tipsN22Btn_delete, UIEventType_Click, function(obj, context)
    if self.Frame_tipsN22Btn_deleteClick then
      self:Frame_tipsN22Btn_deleteClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.frame_tipsN23, UIEventType_ClickItem, function(obj, context)
    if self.Frame_tipsN23ClickItem then
      self:Frame_tipsN23ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_emptyClick then
      self:Btn_emptyClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.frame_tipsN23, "GList.itemRenderer", function(comp, idx, obj)
    if self.Frame_tipsN23ItemRenderer then
      self:Frame_tipsN23ItemRenderer(comp, idx, obj)
    end
  end)
end

function musicLibraryView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_tab = self.root:getChild("list_tab")
  self.widgets.btn_return = self.root:getChild("btn_return")
  self.widgets.searchButtonSearch = self.root:getChildByPath("search.buttonSearch")
  self.widgets.searchButtonSearchClose = self.root:getChildByPath("search.buttonSearchClose")
  self.widgets.buttonOrder = self.root:getChild("buttonOrder")
  self.widgets.btn_save = self.root:getChild("btn_save")
  self.widgets.btn_tick = self.root:getChild("btn_tick")
  self.widgets.btn_presetList = self.root:getChild("btn_presetList")
  self.widgets.frame_tipsN22Btn_move = self.root:getChildByPath("frame_tips.n22.btn_move")
  self.widgets.frame_tipsN22Btn_delete = self.root:getChildByPath("frame_tips.n22.btn_delete")
  self.widgets.frame_tipsN23 = self.root:getChildByPath("frame_tips.n23")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
end

return musicLibraryAutoGen
