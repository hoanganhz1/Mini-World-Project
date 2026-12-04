local ReportPathMgr = Class("ReportPathMgr")
local instance

function ReportPathMgr:GetInst()
  if not _G.ReportPathMgr or not instance then
    instance = ClassList.ReportPathMgr.instance()
    _G.ReportPathMgr = instance
    instance:Init()
  end
  return _G.ReportPathMgr
end

function ReportPathMgr:Init()
  self.game_cloud_data = {}
end

function ReportPathMgr:SetSceneId(sceneId)
  self.scene_id = sceneId
end

function ReportPathMgr:GetSceneId()
  return self.scene_id
end

function ReportPathMgr:SetCardId(cardId)
  self.card_id = cardId
end

function ReportPathMgr:GetCardId()
  return self.card_id
end

function ReportPathMgr:SetLabelId(labelId)
  self.label_id = labelId
end

function ReportPathMgr:GetLabelId()
  return self.label_id
end

function ReportPathMgr:ClearData()
  self.scene_id = nil
  self.card_id = nil
  self.label_id = nil
end

function ReportPathMgr:GetReportStr()
  if self.scene_id and self.card_id and self.label_id then
    return self.scene_id .. "#" .. self.card_id .. "#" .. self.label_id
  end
end

function ReportPathMgr:SetJoinOrLeaveCloudServerData(data)
  self.game_cloud_data = data
end

function ReportPathMgr:GetJoinOrLeaveCloudServerData()
  return self.game_cloud_data
end

function ReportPathMgr:SetFollowUin(uin)
  self.follow_uin = uin
end

function ReportPathMgr:GetFollowUin()
  return self.follow_uin
end

function ReportPathMgr:SetInviteUin(uin)
  self.invite_uin = uin
end

function ReportPathMgr:GetInviteUin(uin)
  return self.invite_uin
end

function ReportPathMgr:ClearFriendInviteInfo()
  self.invite_uin = nil
  self.follow_uin = nil
end

ReportPathMgr:GetInst()
