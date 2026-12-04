local BuySkinMsgBoxAutoGen = Class("BuySkinMsgBoxAutoGen", ClassList.MiniUICommonNodeClass)
local BuySkinMsgBoxCtrl, BuySkinMsgBoxModel, BuySkinMsgBoxView = GetInst("MiniUIManager"):GetMVC("BuySkinMsgBoxAutoGen")

function BuySkinMsgBoxAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BuySkinMsgBoxAutoGen", {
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

function BuySkinMsgBoxAutoGen:onShow()
  self.ctrl:Refresh()
end

function BuySkinMsgBoxAutoGen:onHide()
  self.ctrl:Reset()
end

function BuySkinMsgBoxAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BuySkinMsgBoxCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_close, UIEventType_Click, function(obj, context)
    if self.Button_closeClick then
      self:Button_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_cancel, UIEventType_Click, function(obj, context)
    if self.Button_cancelClick then
      self:Button_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_combobox, UIEventType_Click, function(obj, context)
    if self.Button_comboboxClick then
      self:Button_comboboxClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_discount, UIEventType_Click, function(obj, context)
    if self.Button_discountClick then
      self:Button_discountClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.button_sure, UIEventType_Click, function(obj, context)
    if self.Button_sureClick then
      self:Button_sureClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.comboxboxList, UIEventType_ClickItem, function(obj, context)
    if self.ComboxboxListClickItem then
      self:ComboxboxListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.comboxboxList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ComboxboxListItemRenderer then
      self:ComboxboxListItemRenderer(comp, idx, obj)
    end
  end)
end

function BuySkinMsgBoxView:GetHandleNodes()
  self.root:SetFrameLevel(5011)
  self.widgets = {}
  self.widgets.button_close = self.root:getChild("button_close")
  self.widgets.button_cancel = self.root:getChild("button_cancel")
  self.widgets.button_combobox = self.root:getChild("button_combobox")
  self.widgets.button_discount = self.root:getChild("button_discount")
  self.widgets.button_sure = self.root:getChild("button_sure")
  self.widgets.comboxbox = self.root:getChild("comboxbox")
  self.widgets.comboxboxList = self.root:getChildByPath("comboxbox.list")
  self.widgets.bg = self.root:getChild("bg")
  self.widgets.title = self.root:getChild("title")
  self.widgets.content = self.root:getChild("content")
  self.widgets.cost_num = self.root:getChildByPath("button_sure.cost_num")
  self.widgets.sure_icon = self.root:getChildByPath("button_sure.loader_icon")
  self.widgets.discount_num = self.root:getChildByPath("button_sure.discount_num")
  self.widgets.comboxboxTxt = self.root:getChildByPath("button_combobox.title")
  self.widgets.comboxboxIcon = self.root:getChildByPath("button_combobox.icon_arrow")
end
