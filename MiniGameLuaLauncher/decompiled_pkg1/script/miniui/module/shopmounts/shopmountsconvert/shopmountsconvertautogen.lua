local shopMountsConvertAutoGen = Class("shopMountsConvertAutoGen", ClassList.MiniUICommonNodeClass)
local shopMountsConvertCtrl, shopMountsConvertModel, shopMountsConvertView = GetInst("MiniUIManager"):GetMVC("shopMountsConvertAutoGen")

function shopMountsConvertAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("shopMountsConvertAutoGen", {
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

function shopMountsConvertAutoGen:onShow()
  self.ctrl:Refresh()
end

function shopMountsConvertAutoGen:onHide()
  self.ctrl:Reset()
end

function shopMountsConvertAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function shopMountsConvertCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonClose, UIEventType_Click, function(obj, context)
    if self.ButtonCloseClick then
      self:ButtonCloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.fragmentList, UIEventType_ClickItem, function(obj, context)
    if self.FragmentListClickItem then
      self:FragmentListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.fragmentList, "GList.itemRenderer", function(comp, idx, obj)
    if self.FragmentListItemRenderer then
      self:FragmentListItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.okBtn, UIEventType_Click, function(obj, context)
    if self.OkBtnClick then
      self:OkBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonHelp, UIEventType_Click, function(obj, context)
    if self.ButtonHelpClick then
      self:ButtonHelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.buttonJump, UIEventType_Click, function(obj, context)
    if self.ButtonJumpClick then
      self:ButtonJumpClick(obj, context)
    end
  end)
end

function shopMountsConvertView:GetHandleNodes()
  self.widgets = {}
  self.widgets.buttonClose = self.root:getChild("buttonClose")
  self.widgets.fragmentList = self.root:getChild("fragmentList")
  self.widgets.okBtn = self.root:getChild("okBtn")
  self.widgets.buttonHelp = self.root:getChild("buttonHelp")
  self.widgets.buttonJump = self.root:getChild("btn_jump")
  self.widgets.okBtnTitle = self.root:getChildByPath("okBtn.title")
  self.widgets.buttonJumpTitle = self.root:getChildByPath("btn_jump.n4")
  self.widgets.convertNum = self.root:getChild("itemNum")
  self.widgets.itemIcon = self.root:getChild("itemIcon")
  self.widgets.itemName = self.root:getChild("itemName")
  self.widgets.itemDes = self.root:getChild("itemDes")
end
