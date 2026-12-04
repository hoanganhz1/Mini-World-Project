local CommentReplyView = Class("CommentReplyView", ClassList.UIBaseView)

function CommentReplyView:Create(param)
  return ClassList.CommentReplyView.new(param)
end

function CommentReplyView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function CommentReplyView:InitView(infoData)
  if infoData then
    self.widgets.replayText:setText(GetS(20609) .. ": " .. infoData.name)
  end
end

function CommentReplyView:GetCommentText()
  return string_trim(self.widgets.commentText:getText())
end
