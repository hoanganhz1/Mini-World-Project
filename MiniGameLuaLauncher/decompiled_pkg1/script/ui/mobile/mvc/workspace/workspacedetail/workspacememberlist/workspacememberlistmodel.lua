local WorkSpaceMemberListModel = Class("WorkSpaceMemberListModel", ClassList.UIBaseModel)

function WorkSpaceMemberListModel:Create(param)
  return ClassList.WorkSpaceMemberListModel.new(param)
end

function WorkSpaceMemberListModel:Init(param)
end

function WorkSpaceMemberListModel:SetIncomingParam(param)
  param = param or {}
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceMemberListModel:GetWorkSpaceId()
  return self.data.incomingParam.workSpaceId or 0
end

function WorkSpaceMemberListModel:GetViewType()
  return self.data.incomingParam.viewType or 2
end

function WorkSpaceMemberListModel:GetOperations()
  return self.data.incomingParam.operations or {}
end

function WorkSpaceMemberListModel:GetMemberData()
  return GetInst("WorkSpaceDataManager"):GetMemberList(self:GetWorkSpaceId())
end

function WorkSpaceMemberListModel:GetMemberListNum()
  return GetInst("WorkSpaceDataManager"):GetReadyMemberNum(self:GetWorkSpaceId())
end

function WorkSpaceMemberListModel:GetRequestListNum()
  return GetInst("WorkSpaceDataManager"):GetRequestListNum(self:GetWorkSpaceId())
end

function WorkSpaceMemberListModel:SetCurShowMemberNum(num)
  self.data.curShowMemberNum = num
end

function WorkSpaceMemberListModel:GetCurShowMemberNum()
  return self.data.curShowMemberNum
end
