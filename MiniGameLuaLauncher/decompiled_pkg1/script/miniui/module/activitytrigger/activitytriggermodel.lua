local ActivityTriggerModel = Class("ActivityTriggerModel")

function ActivityTriggerModel:init(param)
end

function ActivityTriggerModel:ResetModel(param)
  self.data = {}
  self.data.incomingParam = nil
  self.data.CurPackageId = 0
  self.data.PackageIdList = {}
  self:SetIncomingParam(param)
  self:InitData(param)
end

function ActivityTriggerModel:SetIncomingParam(param)
  self.data.incomingParam = param
end

function ActivityTriggerModel:GetIncomingParam()
  return self.data.incomingParam
end

function ActivityTriggerModel:InitData(param)
  if not param then
    return
  end
  local i, info = 0, {}
  for key, value in pairs(param) do
    i = i + 1
    info[i] = {id = key, timer = value}
  end
  table.sort(info, function(a, b)
    return a.timer < b.timer
  end)
  self.data.PackageIdList = info
end

function ActivityTriggerModel:GetPackageIdList()
  if self.data.PackageIdList and self.data.PackageIdList then
    return self.data.PackageIdList
  end
  return nil
end

function ActivityTriggerModel:GetPackageIdByIndex(index)
  if self.data.PackageIdList and self.data.PackageIdList[index] then
    return self.data.PackageIdList[index].id
  end
  return 0
end

function ActivityTriggerModel:GetPackageTimeById(id)
  if self.data.incomingParam and self.data.incomingParam[id] then
    return self.data.incomingParam[id]
  end
  return nil
end

function ActivityTriggerModel:GetPackageList()
  return self.data.incomingParam
end

function ActivityTriggerModel:SetCurPackageId(id)
  self.data.CurPackageId = id
end

function ActivityTriggerModel:GetCurPackageId()
  return self.data.CurPackageId
end
