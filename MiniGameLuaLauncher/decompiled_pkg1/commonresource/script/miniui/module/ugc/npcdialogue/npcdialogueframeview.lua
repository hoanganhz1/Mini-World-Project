local npcDialogueFrameView = ClassEx("npcDialogueFrameView", ClassList.UIBaseView)

function npcDialogueFrameView:Create(param)
  return ClassList.npcDialogueFrameView.new(param)
end

function npcDialogueFrameView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(500)
  end
end

function npcDialogueFrameView:InitView()
end

function npcDialogueFrameView:GetHandleNodes()
  self.widgets = {}
  local textFrame = self.root:getChild("text_frame")
  self.widgets.btn_close = textFrame:getChild("btn_close")
  self.widgets.title_up = textFrame:getChild("title_up")
  self.widgets.title_down = textFrame:getChild("title_down")
  local listFrame = self.root:getChild("list_frame")
  self.widgets.listFrame = listFrame
  self.widgets.listView = listFrame:getChild("List")
  self.widgets.arrow = textFrame:getChild("arrow")
end
