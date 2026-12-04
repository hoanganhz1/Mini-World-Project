local weaponSkinDetailAutoGen = Class("weaponSkinDetailAutoGen", ClassList.MiniUICommonNodeClass)
local weaponSkinDetailCtrl, weaponSkinDetailModel, weaponSkinDetailView = GetInst("MiniUIManager"):GetMVC("weaponSkinDetailAutoGen")

function weaponSkinDetailAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("weaponSkinDetailAutoGen", {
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

function weaponSkinDetailAutoGen:onShow()
  self.ctrl:Refresh()
end

function weaponSkinDetailAutoGen:onHide()
  self.ctrl:Reset()
end

function weaponSkinDetailAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function weaponSkinDetailCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_close, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_empty, UIEventType_Click, function(obj, context)
    if self.Btn_closeClick then
      self:Btn_closeClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_share, UIEventType_Click, function(obj, context)
    if self.Btn_shareClick then
      self:Btn_shareClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_use, UIEventType_Click, function(obj, context)
    if self.Btn_useClick then
      self:Btn_useClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_cancel, UIEventType_Click, function(obj, context)
    if self.Btn_cancelClick then
      self:Btn_cancelClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy1, UIEventType_Click, function(obj, context)
    if self.Btn_buy1Click then
      self:Btn_buy1Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy2, UIEventType_Click, function(obj, context)
    if self.Btn_buy2Click then
      self:Btn_buy2Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_buy3, UIEventType_Click, function(obj, context)
    if self.Btn_buy3Click then
      self:Btn_buy3Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_detail, UIEventType_Click, function(obj, context)
    if self.Btn_detailClick then
      self:Btn_detailClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_shop, UIEventType_Click, function(obj, context)
    if self.Btn_shopClick then
      self:Btn_shopClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_friendgift, UIEventType_Click, function(obj, context)
    if self.Btn_friendgiftClick then
      self:Btn_friendgiftClick(obj, context)
    end
  end)
end

function weaponSkinDetailView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_close = self.root:getChild("btn_close")
  self.widgets.btn_empty = self.root:getChild("btn_empty")
  self.widgets.btn_share = self.root:getChild("btn_share")
  self.widgets.btn_use = self.root:getChild("btn_use")
  self.widgets.btn_cancel = self.root:getChild("btn_cancel")
  self.widgets.btn_buy1 = self.root:getChild("btn_buy1")
  self.widgets.btn_buy2 = self.root:getChild("btn_buy2")
  self.widgets.btn_buy3 = self.root:getChild("btn_buy3")
  self.widgets.btn_detail = self.root:getChild("btn_detail")
  self.widgets.btn_shop = self.root:getChild("btn_shop")
  self.widgets.btn_friendgift = self.root:getChild("btn_friendgift")
  self.widgets.btn_handheld = self.root:getChild("btn_handheld")
  self.widgets.modelview = self.root:getChild("loader3d_weapon")
end
