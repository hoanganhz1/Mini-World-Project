local NpcTaskView = ClassEx("NpcTaskView", ClassList.UIBaseView)

function NpcTaskView:Create(param)
  return ClassList.NpcTaskView.new(param)
end

function NpcTaskView:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(1000)
  end
end

function NpcTaskView:GetHandleNodes()
  self.title = self.root:getChildByPath("title.BkgName")
  self.closeBtn = self.root:getChildByPath("title.CloseBtn")
  self.cancelBtn = self.root:getChild("cancelBtn")
  self.confirmBtn = self.root:getChild("confirmBtn")
  self.detailName = self.root:getChildByPath("Detail.Name")
  self.detailContent = self.root:getChildByPath("Detail.Content")
  self.ScheduleTitle = self.root:getChildByPath("Detail.ScheduleTitle")
  self.Schedule = self.root:getChildByPath("Detail.Schedule")
  self.RewardTitle = self.root:getChildByPath("Detail.RewardTitle")
  self.TargetTitle = self.root:getChildByPath("Detail.TargetTitle")
  self.Target = self.root:getChildByPath("Detail.Target")
  self.RewardBtns = {}
  for i = 1, 4 do
    self.RewardBtns[i] = self.root:getChildByPath("Detail.RewardBtn" .. i)
  end
end
