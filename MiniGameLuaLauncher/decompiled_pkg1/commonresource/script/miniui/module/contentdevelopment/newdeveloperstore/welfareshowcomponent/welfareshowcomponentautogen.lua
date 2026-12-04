local WelfareShowComponentAutoGen = Class("WelfareShowComponentAutoGen", ClassList.MiniUICommonNodeClass)
local WelfareShowComponentCtrl, WelfareShowComponentModel, WelfareShowComponentView = GetInst("MiniUIManager"):GetMVC("WelfareShowComponentAutoGen")

function WelfareShowComponentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WelfareShowComponentAutoGen", {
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

function WelfareShowComponentAutoGen:onShow()
  self.ctrl:Refresh()
end

function WelfareShowComponentAutoGen:onHide()
  self.ctrl:Reset()
end

function WelfareShowComponentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WelfareShowComponentCtrl:RegisterUIEvents()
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
end

function WelfareShowComponentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.n0 = self.root:getChild("n0")
end
