local NRSConnectLostModel = Class("NRSConnectLostModel", ClassList.UIBaseModel)

function NRSConnectLostModel:Create(param)
  return ClassList.NRSConnectLostModel.new(param)
end

function NRSConnectLostModel:Init()
  self:Reset()
end

function NRSConnectLostModel:Reset()
  self:SetIncomingParam({})
end

function NRSConnectLostModel:GetShowType()
  return self:GetIncomingParam().showType or 0
end

function NRSConnectLostModel:GetMapwid()
  return self:GetIncomingParam().mapwid or 0
end

function NRSConnectLostModel:GetHostUin()
  return self:GetIncomingParam().curHostUin or ""
end

function NRSConnectLostModel:GetDesc()
  local cause = self:GetIncomingParam().cause
  local kickertype = self:GetIncomingParam().kickertype
  local showtype = self:GetShowType()
  return GetInst("NRSConnectLostInterface"):GetConnectLostTip(cause, kickertype, showtype, self:GetIncomingParam().tip) or GetS(26008)
end
