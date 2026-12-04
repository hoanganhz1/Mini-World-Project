local HouseFromCommentAutoGen = Class("HouseFromCommentAutoGen", ClassList.MiniUICommonNodeClass)
local HouseFromCommentCtrl, HouseFromCommentModel, HouseFromCommentView = GetInst("MiniUIManager"):GetMVC("HouseFromCommentAutoGen")

function HouseFromCommentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("HouseFromCommentAutoGen", {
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

function HouseFromCommentAutoGen:onShow()
  self.ctrl:Refresh()
end

function HouseFromCommentAutoGen:onHide()
  self.ctrl:Reset()
end

function HouseFromCommentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function HouseFromCommentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.houseitems, UIEventType_ClickItem, function(obj, context)
    if self.HouseitemsClickItem then
      self:HouseitemsClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.houseitems, "GList.itemRenderer", function(comp, idx, obj)
    if self.HouseitemsItemRenderer then
      self:HouseitemsItemRenderer(comp, idx, obj)
    end
  end)
end

function HouseFromCommentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.houseitems = self.root:getChild("houseitems")
end
