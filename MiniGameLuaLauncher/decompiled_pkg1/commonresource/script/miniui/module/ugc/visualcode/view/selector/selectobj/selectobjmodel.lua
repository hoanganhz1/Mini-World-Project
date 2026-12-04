local SelectObjModel = Class("SelectObjModel", ClassList.UIBaseModel)

function SelectObjModel:Create(param)
  return ClassList.SelectObjModel.new(param)
end

function SelectObjModel:Init(param)
  self.super:Init(param)
  self.m_Data = nil
end

function SelectObjModel:GetObjData()
  if not self.m_Data then
    local param = self:GetIncomingParam()
    if param.rtype then
      self.m_Data = GetInst("WorldObjDataManager"):GetObjData(param.rtype)
    else
      self.m_Data = {}
    end
    if not next(self.m_Data) then
      local strcfg = {
        300210,
        300211,
        300212,
        300213
      }
      table.insert(self.m_Data, {
        add = true,
        resourceName = GetS(strcfg[param.rtype])
      })
    end
  end
  return self.m_Data
end

function SelectObjModel:ClearObjData()
  self.m_Data = nil
end

function SelectObjModel:GetObjCfg()
  local cfg = GetInst("WorldObjDataManager"):GetConfig()
  local param = self:GetIncomingParam()
  if param.rtype then
    return cfg[param.rtype]
  end
  return cfg
end

function SelectObjModel:GetCurTypeId()
  local param = self:GetIncomingParam()
  if param.rtype then
    return param.rtype
  end
end
