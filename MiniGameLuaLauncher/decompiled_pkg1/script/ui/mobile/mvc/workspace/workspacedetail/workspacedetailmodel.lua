local WorkSpaceDetailModel = Class("WorkSpaceDetailModel", ClassList.UIBaseModel)

function WorkSpaceDetailModel:Create(param)
  return ClassList.WorkSpaceDetailModel.new(param)
end

function WorkSpaceDetailModel:Init(param)
end

function WorkSpaceDetailModel:SetIncomingParam(param)
  print("WorkSpaceDetailModelSetIncomingParam", param)
  param = param or {}
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceDetailModel:GetWorkSpaceId()
  return self.data.incomingParam.workSpaceId or 0
end

function WorkSpaceDetailModel:GetEntryType()
  return self.data.incomingParam.nEntryType or WORKSPACE_ENTRY_TYPE.DETAIL_VISITOR
end

function WorkSpaceDetailModel:GetViewType()
  return self.data.incomingParam.viewType or 2
end

function WorkSpaceDetailModel:GetOperations()
  return self.data.incomingParam.operations or {}
end

function WorkSpaceDetailModel:GetWorkSpaceInfo()
  if self.data[self.define.adjustKey] then
    local data = GetInst("WorkSpaceDataManager"):GetWorkSpaceInfo(self:GetWorkSpaceId())
    return data
  else
    return {}
  end
end

function WorkSpaceDetailModel:GetMapListData()
  if self.data[self.define.adjustKey] then
    return GetInst("WorkSpaceDataManager"):GetMapList(self:GetWorkSpaceId())
  else
    return {}
  end
end

function WorkSpaceDetailModel:GetMapListNum()
  if self.data[self.define.adjustKey] then
    return GetInst("WorkSpaceDataManager"):GetReadyMapNum(self:GetWorkSpaceId())
  else
    return 0
  end
end

function WorkSpaceDetailModel:SetCurShowMapNum(num)
  self.data.curShowMapNum = num
end

function WorkSpaceDetailModel:GetCurShowMapNum()
  return self.data.curShowMapNum
end

function WorkSpaceDetailModel:GetMemberData()
  if self.data[self.define.adjustKey] then
    return GetInst("WorkSpaceDataManager"):GetMemberList(self:GetWorkSpaceId())
  else
    return {}
  end
end

function WorkSpaceDetailModel:GetMemberListNum()
  if self.data[self.define.adjustKey] then
    return GetInst("WorkSpaceDataManager"):GetReadyMemberNum(self:GetWorkSpaceId())
  else
    return 0
  end
end

function WorkSpaceDetailModel:SetCurShowMemberNum(num)
  self.data.curShowMemberNum = num
end

function WorkSpaceDetailModel:GetCurShowMemberNum()
  return self.data.curShowMemberNum
end
