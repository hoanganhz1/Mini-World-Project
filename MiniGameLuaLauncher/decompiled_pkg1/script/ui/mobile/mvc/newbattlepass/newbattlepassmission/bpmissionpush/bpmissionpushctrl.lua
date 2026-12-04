local BPMissionPushCtrl = Class("BPMissionPushCtrl", ClassList.UIBaseCtrl)

function BPMissionPushCtrl:Create(param)
  return ClassList.BPMissionPushCtrl.new(param)
end

function BPMissionPushCtrl:Init(param)
  self.define.PushStayTime = 3
  self.define.CurPushTime = 3
end

function BPMissionPushCtrl:Start()
  self.view.root:setUpdateTime(0.05)
end

function BPMissionPushCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  self:InsertPushMissionList(param.t_needPushList)
  self.define.CurPushTime = 3
  self:OnUpdate()
end

function BPMissionPushCtrl:InsertPushMissionList(list)
  self.model:InsertPushList(list)
end

function BPMissionPushCtrl:OnUpdate()
  self.define.CurPushTime = self.define.CurPushTime + 0.05
  if self.define.CurPushTime >= self.define.PushStayTime then
    local missionData = self.model:PopMission()
    if missionData then
      self.view:UpdateMissionPush(missionData)
      self.define.CurPushTime = 0
      self.model:RemoveMission()
      getglobal("BPMissionPushBkg"):SetPoint("top", "BPMissionPush", "top", 0, -36)
    else
      GetInst("UIManager"):Close("BPMissionPush")
    end
  end
  if self.define.CurPushTime > 0 and self.define.CurPushTime < 1 then
    local offsetY = -36 + 45 * self.define.CurPushTime
    getglobal("BPMissionPushBkg"):SetPoint("top", "BPMissionPush", "top", 0, offsetY)
  end
end
