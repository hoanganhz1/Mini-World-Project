local CreateTeamUiCtrl = Class("CreateTeamUiCtrl", ClassList.UIBaseCtrl)

function CreateTeamUiCtrl:Create(param)
  return ClassList.CreateTeamUiCtrl.new(param)
end

function CreateTeamUiCtrl:Init(param)
  self.super:Init(param)
  self.define.fromFrame = {
    friendchat = 1,
    teamplay = 2,
    teamplay_setting = 3
  }
end

function CreateTeamUiCtrl:Start()
  self.super:Start()
  self.curfromFrame = self.define.fromFrame.friendchat
  local incomingParam = self.model:GetIncomingParam() or {}
  if incomingParam then
    self.curfromFrame = incomingParam.fromFrame or self.define.fromFrame.friendchat
  end
  if self.curfromFrame == self.define.fromFrame.teamplay_setting then
    local serviceInst = GetInst("TeamupService")
    local teamName = serviceInst:GetTeamName()
    local playerIdx = serviceInst:GetTeamMaxMemberIdx()
    local isPublic = serviceInst:getIsPublicTeam()
    self.model.CreateTeamData.playerNum = tonumber(serviceInst:GetTeamMemberMaxNum())
    self.model.CreateTeamData.isPublic = isPublic
    self.view:UpdateView(teamName, playerIdx, isPublic)
  else
    self.view:InitView()
  end
  self.view:SetFrameType(self.curfromFrame)
end

function CreateTeamUiCtrl:Refresh()
  self.super:Refresh()
  self:ReportViewEvent()
end

function CreateTeamUiCtrl:Reset()
  self.super:Reset()
end

function CreateTeamUiCtrl:FGUIHandleEvent(eventName)
end

function CreateTeamUiCtrl:CUi_backBtnClick(obj, context)
  self:DoStandReportEvent("Close", "click")
  GetInst("MiniUIManager"):CloseUI("CreateTeamUiAutoGen")
end

function CreateTeamUiCtrl:CUi_createBtnClick(obj, context)
  local incomingParam = self.model:GetIncomingParam() or {}
  local inviteUin = tonumber(incomingParam.invitedUin)
  self:DoStandReportEvent("TeamCreatButton", "click", {
    standby1 = self.curfromFrame,
    standby2 = incomingParam.invitedUin
  })
  if self.curfromFrame == self.define.fromFrame.teamplay_setting then
    local param = {
      member_max = self.model.CreateTeamData.playerNum,
      is_private = self.model.CreateTeamData.isPublic and 0 or 1
    }
    
    local function callback()
      GetInst("MiniUIManager"):CloseUI("CreateTeamUiAutoGen")
    end
    
    GetInst("TeamupPreSetService"):ReqTeamInfoUpdate(param, callback)
  else
    local param = {
      member_max = self.model.CreateTeamData.playerNum,
      is_private = self.model.CreateTeamData.isPublic and 0 or 1,
      gender = ns_playercenter.gender or 0,
      name = AccountManager:getNickName()
    }
    if inviteUin then
      GetInst("TeamupPreSetService"):ReqCreateTeamSync(param, inviteUin)
    else
      GetInst("TeamupPreSetService"):ReqCreateTeamSync(param)
    end
  end
end

function CreateTeamUiCtrl:CUi_tabBtn1Click(obj, context)
  self.model.CreateTeamData.playerNum = 2
  self:DoStandReportEvent("TeamMember", "click", {standby1 = 2})
end

function CreateTeamUiCtrl:CUi_tabBtn2Click(obj, context)
  self.model.CreateTeamData.playerNum = 3
  self:DoStandReportEvent("TeamMember", "click", {standby1 = 3})
end

function CreateTeamUiCtrl:CUi_tabBtn3Click(obj, context)
  self.model.CreateTeamData.playerNum = 4
  self:DoStandReportEvent("TeamMember", "click", {standby1 = 4})
end

function CreateTeamUiCtrl:CUi_tabBtn4Click(obj, context)
  self.model.CreateTeamData.playerNum = 5
  self:DoStandReportEvent("TeamMember", "click", {standby1 = 5})
end

function CreateTeamUiCtrl:CUi_tabBtn5Click(obj, context)
  self.model.CreateTeamData.playerNum = 6
  self:DoStandReportEvent("TeamMember", "click", {standby1 = 6})
end

function CreateTeamUiCtrl:CUi_publicBtnClick(obj, context)
  local btn = self.view.widgets.cUi_publicBtn
  if btn then
    btn:setSelected(not self.model.CreateTeamData.isPublic)
    self.model.CreateTeamData.isPublic = btn:isSelected()
  end
  local state = self.model.CreateTeamData.isPublic and 0 or 1
  self:DoStandReportEvent("TeamPrivacy", "click", {button_state = state})
end

function CreateTeamUiCtrl:DoStandReportEvent(oID, event, eventTb)
  standReportEvent("1008", "TEAM_SETTINGS", oID, event, eventTb)
end

function CreateTeamUiCtrl:ReportViewEvent()
  self:DoStandReportEvent("-", "view", {
    standby1 = self.curfromFrame
  })
  self:DoStandReportEvent("Close", "view")
  self:DoStandReportEvent("TeamName", "view")
  self:DoStandReportEvent("TeamMember", "view")
  self:DoStandReportEvent("TeamPrivacy", "view")
  self:DoStandReportEvent("TeamCreatButton", "view", {
    standby1 = self.curfromFrame
  })
end
