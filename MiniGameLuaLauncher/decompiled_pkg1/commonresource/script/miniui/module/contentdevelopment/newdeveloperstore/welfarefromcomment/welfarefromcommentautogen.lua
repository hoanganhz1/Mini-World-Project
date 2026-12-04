local WelfareFromCommentAutoGen = Class("WelfareFromCommentAutoGen", ClassList.MiniUICommonNodeClass)
local WelfareFromCommentCtrl, WelfareFromCommentModel, WelfareFromCommentView = GetInst("MiniUIManager"):GetMVC("WelfareFromCommentAutoGen")

function WelfareFromCommentAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("WelfareFromCommentAutoGen", {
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

function WelfareFromCommentAutoGen:onShow()
  self.ctrl:Refresh()
end

function WelfareFromCommentAutoGen:onHide()
  self.ctrl:Reset()
end

function WelfareFromCommentAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function WelfareFromCommentCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.toplist, UIEventType_ClickItem, function(obj, context)
    if self.ToplistClickItem then
      self:ToplistClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.toplist, "GList.itemRenderer", function(comp, idx, obj)
    if self.ToplistItemRenderer then
      self:ToplistItemRenderer(comp, idx, obj)
    end
  end)
end

function WelfareFromCommentView:GetHandleNodes()
  self.widgets = {}
  self.widgets.toplist = self.root:getChildByPath("n0.m2_toplist")
  self.widgets.backcomponent = self.root:getChildByPath("n0.m2_backcomponent")
end
