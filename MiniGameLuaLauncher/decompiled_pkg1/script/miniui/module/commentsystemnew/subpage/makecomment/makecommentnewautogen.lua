local MakeCommentNewAutoGen = Class("MakeCommentNewAutoGen", ClassList.MiniUICommonNodeClass)
local MakeCommentNewCtrl, MakeCommentNewModel, MakeCommentNewView = GetInst("MiniUIManager"):GetMVC("MakeCommentNewAutoGen")

function MakeCommentNewAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("MakeCommentNewAutoGen", {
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

function MakeCommentNewAutoGen:onShow()
  self.ctrl:Refresh()
end

function MakeCommentNewAutoGen:onHide()
  self.ctrl:Reset()
end

function MakeCommentNewAutoGen:onRemove()
  self.ctrl:Reset()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function MakeCommentNewCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.CloseBtnClick then
      self:CloseBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.likeTgl, UIEventType_Click, function(obj, context)
    if self.LikeTglClick then
      self:LikeTglClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.dislikeTgl, UIEventType_Click, function(obj, context)
    if self.DislikeTglClick then
      self:DislikeTglClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.choiceTglBtn, UIEventType_Click, function(obj, context)
    if self.ChoiceTglBtnClick then
      self:ChoiceTglBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.voteBtn, UIEventType_Click, function(obj, context)
    if self.VoteBtnClick then
      self:VoteBtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.submitBtn, UIEventType_Click, function(obj, context)
    if self.SubmitBtnClick then
      self:SubmitBtnClick(obj, context)
    end
  end)
end

function MakeCommentNewView:GetHandleNodes()
  self.widgets = {}
  self.widgets.closeBtn = self.root:getChildByPath("frame.m2_closeBtn")
  self.widgets.likeTgl = self.root:getChild("likeTgl")
  self.widgets.dislikeTgl = self.root:getChild("dislikeTgl")
  self.widgets.youFeel = self.root:getChild("m2_youFeel")
  self.widgets.voteNum = self.root:getChild("m2_voteNum")
  self.widgets.choicelLbl = self.root:getChild("m2_choicelLbl")
  self.widgets.commentText = self.root:getChild("m2_commentText")
  self.widgets.choiceTglBtn = self.root:getChild("m2_choiceTglBtn")
  self.widgets.voteBtn = self.root:getChild("m2_voteBtn")
  self.widgets.submitBtn = self.root:getChild("m2_submitBtn")
end
