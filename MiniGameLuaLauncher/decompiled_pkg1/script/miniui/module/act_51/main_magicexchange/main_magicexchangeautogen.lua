local main_magicExchangeAutoGen = Class("main_magicExchangeAutoGen", ClassList.MiniUICommonNodeClass)
local main_magicExchangeCtrl, main_magicExchangeModel, main_magicExchangeView = GetInst("MiniUIManager"):GetMVC("main_magicExchangeAutoGen")

function main_magicExchangeAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("main_magicExchangeAutoGen", {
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

function main_magicExchangeAutoGen:onShow()
  self.ctrl:Refresh()
end

function main_magicExchangeAutoGen:onHide()
  self.ctrl:Reset()
end

function main_magicExchangeAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function main_magicExchangeCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_props, UIEventType_ClickItem, function(obj, context)
    if self.List_propsClickItem then
      self:List_propsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_props, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_propsItemRenderer then
      self:List_propsItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy, UIEventType_Click, function(obj, context)
    if self.Btn_buyClick then
      self:Btn_buyClick(obj, context)
    end
  end)
end

function main_magicExchangeView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.list_props = self.root:getChild("list_props")
  self.widgets.btn_buy = self.root:getChild("btn_buy")
  self.widgets.loader_model = self.root:getChild("loader_model")
  self.widgets.loader_icon = self.root:getChild("loader_icon")
  self.widgets.title_rabit = self.root:getChild("title_rabit")
  self.widgets.title_desc = self.root:getChild("title_desc")
  self.widgets.title_amount_dh = self.root:getChild("title_amount_dh")
end
