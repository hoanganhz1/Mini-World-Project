local BuffIconFramePageAutoGen = Class("BuffIconFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local BuffIconFramePageCtrl, BuffIconFramePageModel, BuffIconFramePageView = GetInst("MiniUIManager"):GetMVC("BuffIconFramePageAutoGen")

function BuffIconFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("BuffIconFramePageAutoGen", {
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

function BuffIconFramePageAutoGen:onShow()
  self.ctrl:Refresh()
end

function BuffIconFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function BuffIconFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function BuffIconFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.list_BuffList, UIEventType_ClickItem, function(obj, context)
    if self.List_BuffListClickItem then
      self:List_BuffListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.list_BuffList, "GList.itemRenderer", function(comp, idx, obj)
    if self.List_BuffListItemRenderer then
      self:List_BuffListItemRenderer(comp, idx, obj)
    end
  end)
end

function BuffIconFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.list_BuffList = self.root:getChild("list_BuffList")
end
