local main_hbjsAutoGen = Class("main_hbjsAutoGen", ClassList.MiniUICommonNodeClass)
local main_hbjsCtrl, main_hbjsModel, main_hbjsView = GetInst("MiniUIManager"):GetMVC("main_hbjsAutoGen")

function main_hbjsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_hbjsAutoGen", {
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

function main_hbjsAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_hbjsAutoGen:onHide()
  self.ctrl:Reset()
end

function main_hbjsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_hbjsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy_dress, UIEventType_Click, function(obj, context)
    if self.Btn_buy_dressClick then
      self:Btn_buy_dressClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel_dress, UIEventType_Click, function(obj, context)
    if self.Btn_cancle_dressClick then
      self:Btn_cancle_dressClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_use_dress, UIEventType_Click, function(obj, context)
    if self.Btn_use_dressClick then
      self:Btn_use_dressClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_fragment, UIEventType_ClickItem, function(obj, context)
    if self.List_fragmentClickItem then
      self:List_fragmentClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_fragment, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_fragmentItemRenderer then
      self:List_fragmentItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_item, UIEventType_ClickItem, function(obj, context)
    if self.List_itemClickItem then
      self:List_itemClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_item, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_itemItemRenderer then
      self:List_itemItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_item, UIEventType_Click, function(obj, context)
    if self.Btn_itemClick then
      self:Btn_itemClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_fragment, UIEventType_Click, function(obj, context)
    if self.Btn_fragmentClick then
      self:Btn_fragmentClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_dress, UIEventType_Click, function(obj, context)
    if self.Btn_dressClick then
      self:Btn_dressClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.Btn_helpClick then
      self:Btn_helpClick(obj, context)
    end
  end)
end

function main_hbjsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_buy_dress = self.root:getChild("btn_buy_dress")
  self.widgets.btn_cancel_dress = self.root:getChild("btn_cancel_dress")
  self.widgets.btn_use_dress = self.root:getChild("btn_use_dress")
  self.widgets.list_fragment = self.root:getChild("list_fragment")
  self.widgets.list_item = self.root:getChild("list_item")
  self.widgets.btn_item = self.root:getChild("btn_item")
  self.widgets.btn_fragment = self.root:getChild("btn_fragment")
  self.widgets.btn_dress = self.root:getChild("btn_dress")
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_help = self.root:getChild("btn_help")
  self.widgets.ctrl_tap = self.root:getController("c1")
  self.widgets.ctrl_dress = self.root:getController("c2")
  self.widgets.label_time = self.root:getChild("label_time")
  self.widgets.name_dress = self.root:getChild("name_dress")
  self.widgets.content_dress = self.root:getChild("content_dress")
  self.widgets.label_price_dress = self.root:getChildByPath("btn_buy_dress.title")
  self.widgets.label_redBag = self.root:getChildByPath("gp_redBag.r_title_number")
  self.widgets.avatarLoader = self.root:getChild("loader3d_js")
  self.widgets.label_tap_dress1 = self.root:getChildByPath("btn_dress.n1")
  self.widgets.label_tap_fragment1 = self.root:getChildByPath("btn_fragment.n1")
  self.widgets.label_tap_item1 = self.root:getChildByPath("btn_item.n1")
  self.widgets.label_tap_dress2 = self.root:getChildByPath("btn_dress.n3")
  self.widgets.label_tap_fragment2 = self.root:getChildByPath("btn_fragment.n3")
  self.widgets.label_tap_item2 = self.root:getChildByPath("btn_item.n3")
end
