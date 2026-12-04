local shopMountsWarehouseAutoGen = Class("shopMountsWarehouseAutoGen", ClassList.MiniUICommonNodeClass)
local shopMountsWarehouseCtrl, shopMountsWarehouseModel, shopMountsWarehouseView = GetInst("MiniUIManager"):GetMVC("shopMountsWarehouseAutoGen")

function shopMountsWarehouseAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("shopMountsWarehouseAutoGen", {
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

function shopMountsWarehouseAutoGen:onShow()
  self.ctrl:Refresh()
end

function shopMountsWarehouseAutoGen:onHide()
  self.ctrl:Reset()
end

function shopMountsWarehouseAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function shopMountsWarehouseCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.mountsList, UIEventType_ClickItem, function(obj, context)
    if self.MountsListClickItem then
      self:MountsListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.mountsList, "GList.itemRenderer", function(comp, idx, obj)
    if self.MountsListItemRenderer then
      self:MountsListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonSort, UIEventType_Click, function(obj, context)
    if self.ButtonSortClick then
      self:ButtonSortClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortListBtnNone, UIEventType_Click, function(obj, context)
    if self.sortListBtnNoneClick then
      self:sortListBtnNoneClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortListBtnGeneral, UIEventType_Click, function(obj, context)
    if self.sortListBtnGeneralClick then
      self:sortListBtnGeneralClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortListBtnSenior, UIEventType_Click, function(obj, context)
    if self.sortListBtnSeniorClick then
      self:sortListBtnSeniorClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.sortListBtnNumber, UIEventType_Click, function(obj, context)
    if self.sortListBtnNumberClick then
      self:sortListBtnNumberClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonClose, UIEventType_Click, function(obj, context)
    if self.ButtonCloseClick then
      self:ButtonCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonJump, UIEventType_Click, function(obj, context)
    if self.ButtonJumpClick then
      self:ButtonJumpClick(obj, context)
    end
  end)
end

function shopMountsWarehouseView:GetHandleNodes()
  self.widgets = {}
  self.widgets.mountsList = self.root:getChild("mountsList")
  self.widgets.buttonSort = self.root:getChild("buttonSort")
  self.widgets.sortListBtnNone = self.root:getChildByPath("sortList.btnNone")
  self.widgets.sortListBtnGeneral = self.root:getChildByPath("sortList.btnGeneral")
  self.widgets.sortListBtnSenior = self.root:getChildByPath("sortList.btnSenior")
  self.widgets.sortListBtnNumber = self.root:getChildByPath("sortList.btnNumber")
  self.widgets.buttonClose = self.root:getChild("buttonClose")
  self.widgets.buttonJump = self.root:getChild("btn_jump")
  self.widgets.buttonJumpTitle = self.root:getChildByPath("btn_jump.n4")
  self.widgets.sortList = self.root:getChild("sortList")
  self.widgets.arrow = self.root:getChildByPath("buttonSort.arrow")
  self.widgets.txtTitle = self.root:getChildByPath("buttonSort.txtTitle")
  self.widgets.txtNone = self.root:getChildByPath("sortList.btnNone.txt")
  self.widgets.bgNone = self.root:getChildByPath("sortList.btnNone.bg")
  self.widgets.txtGeneral = self.root:getChildByPath("sortList.btnGeneral.txt")
  self.widgets.bgGeneral = self.root:getChildByPath("sortList.btnGeneral.bg")
  self.widgets.txtSenior = self.root:getChildByPath("sortList.btnSenior.txt")
  self.widgets.bgSenior = self.root:getChildByPath("sortList.btnSenior.bg")
  self.widgets.txtNumber = self.root:getChildByPath("sortList.btnNumber.txt")
  self.widgets.bgNumber = self.root:getChildByPath("sortList.btnNumber.bg")
end
