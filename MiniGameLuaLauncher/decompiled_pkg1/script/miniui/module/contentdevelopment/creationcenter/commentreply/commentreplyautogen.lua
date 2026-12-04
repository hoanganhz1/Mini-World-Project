local CommentReplyAutoGen = Class("CommentReplyAutoGen", ClassList.MiniUICommonNodeClass)
local CommentReplyCtrl, CommentReplyModel, CommentReplyView = GetInst("MiniUIManager"):GetMVC("CommentReplyAutoGen")

function CommentReplyAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CommentReplyAutoGen", {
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

function CommentReplyAutoGen:onShow()
  self.ctrl:Refresh()
end

function CommentReplyAutoGen:onHide()
  self.ctrl:Reset()
end

function CommentReplyAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CommentReplyCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.replyBtn, UIEventType_Click, function(obj, context)
    if self.ReplyBtnClick then
      self:ReplyBtnClick(obj, context)
    end
  end)
end

function CommentReplyView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.replyBtn = self.root:getChild("m2_replyBtn")
  self.widgets.replayText = self.root:getChild("m2_replayText")
  self.widgets.commentText = self.root:getChild("m2_commentText")
end
