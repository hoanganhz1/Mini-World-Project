local AdvertiseSetFromAutoGen = Class("AdvertiseSetFromAutoGen", ClassList.MiniUICommonNodeClass)
local AdvertiseSetFromCtrl, AdvertiseSetFromModel, AdvertiseSetFromView = GetInst("MiniUIManager"):GetMVC("AdvertiseSetFromAutoGen")

function AdvertiseSetFromAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AdvertiseSetFromAutoGen", {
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

function AdvertiseSetFromAutoGen:onShow()
  self.ctrl:Refresh()
end

function AdvertiseSetFromAutoGen:onHide()
  self.ctrl:Reset()
end

function AdvertiseSetFromAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AdvertiseSetFromCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.btn_help, UIEventType_Click, function(obj, context)
    if self.HelpClick then
      self:HelpClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.close, UIEventType_Click, function(obj, context)
    if self.CloseClick then
      self:CloseClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3N4, UIEventType_Click, function(obj, context)
    if self.N3N4Click then
      self:N3N4Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3N5, UIEventType_Click, function(obj, context)
    if self.N3N5Click then
      self:N3N5Click(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3ItemAddButton, UIEventType_Click, function(obj, context)
    if self.N3ItemAddButtonClick then
      self:N3ItemAddButtonClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n3UpLoadSwitch, UIEventType_Click, function(obj, context)
    if self.N3UpLoadSwitchClick then
      self:N3UpLoadSwitchClick(obj, context)
    end
  end)
end

function AdvertiseSetFromView:GetHandleNodes()
  self.widgets = {}
  self.widgets.btn_help = self.root:getChildByPath("n3.btn_help")
  self.widgets.close = self.root:getChildByPath("n3.n0.m2_close")
  self.widgets.n3N4 = self.root:getChildByPath("n3.n4")
  self.widgets.n3N5 = self.root:getChildByPath("n3.n5")
  self.widgets.n3ItemAddButton = self.root:getChildByPath("n3.Item.AddButton")
  self.widgets.n3UpLoadSwitch = self.root:getChildByPath("n3.UpLoadSwitch")
end
