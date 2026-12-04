local WorkSpaceApplyJoinModel = Class("WorkSpaceApplyJoinModel", ClassList.UIBaseModel)

function WorkSpaceApplyJoinModel:Create(param)
  return ClassList.WorkSpaceApplyJoinModel.new(param)
end

function WorkSpaceApplyJoinModel:Init(param)
end

function WorkSpaceApplyJoinModel:SetIncomingParam(param)
  param = param or {}
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceApplyJoinModel:GetWorkSpaceInfo()
  local data = GetInst("WorkSpaceDataManager"):GetWorkSpaceInfo(self.data.incomingParam.workSpaceId)
  return data
end
