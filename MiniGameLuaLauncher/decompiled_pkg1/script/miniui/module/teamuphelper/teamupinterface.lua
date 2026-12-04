local TeamupInterface = Class("TeamupInterface")
local instance

function TeamupInterface:GetInst()
  if instance == nil then
    instance = ClassList.TeamupInterface.instance()
  end
  return instance
end

function TeamupInterface:UpdateTeamupFriendList()
  if GetInst("MiniUIManager"):IsShown("TeamupFriendlist") then
    GetInst("MiniUIManager"):GetCtrl("TeamupFriendlist"):UpdateTeamupFriendList()
  end
end

function TeamupInterface:OpenTeamupCreatePanel(uin, fromframe)
  UIPackage:addPackage("miniui/miniworld/common")
  GetInst("MiniUIManager"):OpenUI("CreateTeamUi", "miniui/miniworld/TeamupPreSet", "CreateTeamUiAutoGen", {invitedUin = uin, fromFrame = fromframe})
end

function TeamupInterface:CreateTeamAndInviteFriend(invitedUin)
  local leaderName = AccountManager:getNickName()
  local param = {
    member_max = 6,
    is_private = 1,
    gender = ns_playercenter.gender or 0,
    name = leaderName
  }
  GetInst("TeamupPreSetService"):ReqCreateTeamSync(param, invitedUin)
end

function TeamupInterface:OpenTeamupSettingPanel()
  UIPackage:addPackage("miniui/miniworld/common")
  GetInst("MiniUIManager"):OpenUI("CreateTeamUi", "miniui/miniworld/TeamupPreSet", "CreateTeamUiAutoGen", {invitedUin = 0, fromFrame = 3})
end
