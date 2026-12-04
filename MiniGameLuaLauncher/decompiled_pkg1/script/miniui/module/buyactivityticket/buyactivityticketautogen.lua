local buyActivityTicketAutoGen = Class("buyActivityTicketAutoGen", ClassList.MiniUICommonNodeClass)
local buyActivityTicketCtrl, buyActivityTicketModel, buyActivityTicketView = GetInst("MiniUIManager"):GetMVC("buyActivityTicketAutoGen")

function buyActivityTicketAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("buyActivityTicketAutoGen", {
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

function buyActivityTicketAutoGen:onShow()
  self.ctrl:Refresh()
end

function buyActivityTicketAutoGen:onHide()
  self.ctrl:Reset()
end

function buyActivityTicketAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function buyActivityTicketCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonClose, UIEventType_Click, function(obj, context)
    if self.ButtonCloseClick then
      self:ButtonCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_autoBuy, UIEventType_Click, function(obj, context)
    if self.Btn_autoBuyClick then
      self:Btn_autoBuyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_sub, UIEventType_Click, function(obj, context)
    if self.Btn_subClick then
      self:Btn_subClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_add, UIEventType_Click, function(obj, context)
    if self.Btn_addClick then
      self:Btn_addClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy, UIEventType_Click, function(obj, context)
    if self.Btn_buyClick then
      self:Btn_buyClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.edit_num, UIEventType_LostFocus, function(obj, context)
    if self.change_buyNum then
      self:change_buyNum(obj, context)
    end
  end)
end

function buyActivityTicketView:GetHandleNodes()
  self.widgets = {}
  self.widgets.buttonClose = self.root:getChild("buttonClose")
  self.widgets.btn_autoBuy = self.root:getChild("btn_autoBuy")
  self.widgets.btn_sub = self.root:getChild("btn_sub")
  self.widgets.btn_add = self.root:getChild("btn_add")
  self.widgets.btn_buy = self.root:getChild("btn_buy")
  self.widgets.edit_num = self.root:getChild("edit_num")
end
