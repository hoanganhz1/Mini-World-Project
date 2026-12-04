local AdvantureNoteView = ClassEx("AdvantureNoteView", ClassList.UIBaseView)

function AdvantureNoteView:Create(param)
  return ClassList.AdvantureNoteView.new(param)
end

function AdvantureNoteView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(1000)
  end
end

function AdvantureNoteView:GetHandleNodes()
  self.title = self.root:getChildByPath("Title.BkgName")
  self.closeBtn = self.root:getChildByPath("Title.CloseBtn")
  self.nullTitle = self.root:getChild("NullTitle")
  self.nullBg = self.root:getChild("NullBg")
  self.content = self.root:getChild("Detail")
  self.tabList = self.root:getChild("TaskList")
  self.detailName = self.root:getChildByPath("Detail.Name")
  self.detailContent = self.root:getChildByPath("Detail.Content")
  self.ScheduleTitle = self.root:getChildByPath("Detail.ScheduleTitle")
  self.Schedule = self.root:getChildByPath("Detail.Schedule")
  self.RewardTitle = self.root:getChildByPath("Detail.RewardTitle")
  self.TargetTitle = self.root:getChildByPath("Detail.TargetTitle")
  self.Target = self.root:getChildByPath("Detail.Target")
  self.DeleteBtn = self.root:getChildByPath("Detail.DeleteBtn")
  self.DeleteBtn:setVisible(true)
  self.RewardBtns = {}
  for i = 1, 4 do
    self.RewardBtns[i] = self.root:getChildByPath("Detail.RewardBtn" .. i)
  end
end
