local CreationCenterMainModel = Class("CreationCenterMainModel", ClassList.UIBaseModel)

function CreationCenterMainModel:Create(param)
  return ClassList.CreationCenterMainModel.new(param)
end

function CreationCenterMainModel:Init(param)
  self.super:Init(param)
end

function CreationCenterMainModel:InitData()
  local ltData = GetInst("CreationCenterDataMgr"):GetTabData()
  table.sort(ltData, function(a, b)
    return a.index < b.index
  end)
  self.leftTabData = ltData
end

function CreationCenterMainModel:GetLeftTabData()
  return self.leftTabData
end

function CreationCenterMainModel:GetTabClassNameByCmpId(cmpId)
  local cfg = GetInst("CreationCenterDataMgr"):GetTabClassNameCfg()
  if cfg then
    return cfg[cmpId]
  end
  return nil
end

function CreationCenterMainModel:GetTabInfoByInx(idx)
  return self.leftTabData[idx]
end
