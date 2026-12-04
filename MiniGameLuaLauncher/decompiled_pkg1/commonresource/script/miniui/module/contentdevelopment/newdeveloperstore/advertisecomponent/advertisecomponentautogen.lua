local AdvertiseComponentAutoGen = Class("AdvertiseComponentAutoGen", ClassList.MiniUICommonNodeClass)
local AdvertiseComponentCtrl, AdvertiseComponentModel, AdvertiseComponentView = GetInst("MiniUIManager"):GetMVC("AdvertiseComponentAutoGen")

function AdvertiseComponentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("AdvertiseComponentAutoGen", {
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

function AdvertiseComponentAutoGen:onShow()
  self.ctrl:Refresh()
end

function AdvertiseComponentAutoGen:onHide()
  self.ctrl:Reset()
end

function AdvertiseComponentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function AdvertiseComponentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.n0, UIEventType_ClickItem, function(obj, context)
    if self.N0ClickItem then
      self:N0ClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.n0, "GList.itemRenderer", function(comp, idx, obj)
    if self.N0ItemRenderer then
      self:N0ItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.addButton, UIEventType_Click, function(obj, context)
    if self.AddButtonClick then
      self:AddButtonClick(obj, context)
    end
  end)
end

function AdvertiseComponentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.addButton = self.root:getChild("AddButton")
end
