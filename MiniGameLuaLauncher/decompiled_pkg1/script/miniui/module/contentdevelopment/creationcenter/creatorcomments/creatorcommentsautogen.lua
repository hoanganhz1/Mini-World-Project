local CreatorCommentsAutoGen = Class("CreatorCommentsAutoGen", ClassList.MiniUICommonNodeClass)
local CreatorCommentsCtrl, CreatorCommentsModel, CreatorCommentsView = GetInst("MiniUIManager"):GetMVC("CreatorCommentsAutoGen")

function CreatorCommentsAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreatorCommentsAutoGen", {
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

function CreatorCommentsAutoGen:onShow()
  self.ctrl:Refresh()
end

function CreatorCommentsAutoGen:onHide()
  self.ctrl:Reset()
end

function CreatorCommentsAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreatorCommentsCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.ReturnBtnClick then
      self:ReturnBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.commentList, UIEventType_ClickItem, function(obj, context)
    if self.CommentListClickItem then
      self:CommentListClickItem(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.commentList, "GList.itemRenderer", function(comp, idx, obj)
    if self.CommentListItemRenderer then
      self:CommentListItemRenderer(comp, idx, obj)
    end
  end)
end

function CreatorCommentsView:GetHandleNodes()
  self.widgets = {}
  self.widgets.returnBtn = self.root:getChild("m2_returnBtn")
  self.widgets.commentList = self.root:getChild("m2_commentList")
end
