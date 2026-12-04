local WorkSpaceApplyListModel = Class("WorkSpaceApplyListModel", ClassList.UIBaseModel)

function WorkSpaceApplyListModel:Create(param)
  return ClassList.WorkSpaceApplyListModel.new(param)
end

function WorkSpaceApplyListModel:Init(param)
  self.data.joinList = {}
  self.data.leaveList = {}
end

function WorkSpaceApplyListModel:SetIncomingParam(param)
  param = param or {}
  param.tabMode = param.tabMode or 1
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceApplyListModel:GetWorkSpaceId()
  return self.data.incomingParam.workSpaceId or 0
end

function WorkSpaceApplyListModel:GetWorkSpaceInfo()
  local data = GetInst("WorkSpaceDataManager"):GetWorkSpaceInfo(self:GetWorkSpaceId())
  return data
end

function WorkSpaceApplyListModel:SetMode(mode)
  if 0 < mode then
    self.data.incomingParam.tabMode = mode
  end
end

function WorkSpaceApplyListModel:GetMode()
  return self.data.incomingParam.tabMode
end

function WorkSpaceApplyListModel:SetJoinList(list)
  if list and 0 < #list then
    self.data.joinList = list
  end
end

function WorkSpaceApplyListModel:GetJoinList()
  return self.data.joinList
end

function WorkSpaceApplyListModel:SetLeaveList(list)
  if list and 0 < #list then
    self.data.leaveList = list
  end
end

function WorkSpaceApplyListModel:GetLeaveList()
  return self.data.leaveList
end

function WorkSpaceApplyListModel:GetData(index)
  local list = {}
  if 1 == self:GetMode() then
    list = self.data.joinList
  end
  if 2 == self:GetMode() then
    list = self.data.leaveList
  end
  return list[index]
end

function WorkSpaceApplyListModel:GetDataList()
  local list = {}
  if 1 == self:GetMode() then
    list = self.data.joinList
  end
  if 2 == self:GetMode() then
    list = self.data.leaveList
  end
  return list
end

function WorkSpaceApplyListModel:SetStatus(mode, uin, status)
  local list = {}
  if 1 == mode then
    list = self.data.joinList
  end
  if 2 == mode then
    list = self.data.leaveList
  end
  for idx, data in pairs(list) do
    if data.uin == uin then
      data.status = status
    end
  end
end
