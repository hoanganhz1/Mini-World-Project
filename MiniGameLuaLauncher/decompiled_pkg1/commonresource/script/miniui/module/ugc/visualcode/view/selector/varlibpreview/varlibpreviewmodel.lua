local VarlibPreviewModel = Class("VarlibPreviewModel", ClassList.UIBaseModel)

function VarlibPreviewModel:Create(param)
  return ClassList.VarlibPreviewModel.new(param)
end

function VarlibPreviewModel:Init(param)
  self.super:Init(param)
  self.m_Data = nil
end

function VarlibPreviewModel:GetObjData()
  if not self.m_Data then
    local param = self:GetIncomingParam()
    if param.rtype then
      self.m_Data = GetInst("WorldObjDataManager"):GetObjData(param.rtype)
    else
      self.m_Data = {}
    end
  end
  return self.m_Data
end

function VarlibPreviewModel:ClearObjData()
  self.m_Data = nil
end

function VarlibPreviewModel:GetObjCfg()
  local cfg = GetInst("WorldObjDataManager"):GetConfig()
  local param = self:GetIncomingParam()
  if param.rtype then
    return cfg[param.rtype]
  end
  return cfg
end

function VarlibPreviewModel:GetCurTypeId()
  local param = self:GetIncomingParam()
  if param.rtype then
    return param.rtype
  end
end
