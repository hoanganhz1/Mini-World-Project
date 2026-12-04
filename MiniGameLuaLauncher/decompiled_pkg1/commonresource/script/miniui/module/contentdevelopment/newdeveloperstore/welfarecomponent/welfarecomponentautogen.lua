local WelfareComponentAutoGen = Class("WelfareComponentAutoGen", ClassList.MiniUICommonNodeClass)
local WelfareComponentCtrl, WelfareComponentModel, WelfareComponentView = GetInst("MiniUIManager"):GetMVC("WelfareComponentAutoGen")

function WelfareComponentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WelfareComponentAutoGen", {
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

function WelfareComponentAutoGen:onShow()
  self.ctrl:Refresh()
end

function WelfareComponentAutoGen:onHide()
  self.ctrl:Reset()
end

function WelfareComponentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WelfareComponentCtrl:RegisterUIEvents()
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

function WelfareComponentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
  self.widgets.addButton = self.root:getChild("AddButton")
end
