local npcDialogueFrameView = ClassEx("npcDialogueFrameView", ClassList.UIBaseView)

function npcDialogueFrameView:Create(param)
  return ClassList.npcDialogueFrameView.new(param)
end

function npcDialogueFrameView:Init(param)
  self.super:Init(param)
end

function npcDialogueFrameView:InitView()
end
