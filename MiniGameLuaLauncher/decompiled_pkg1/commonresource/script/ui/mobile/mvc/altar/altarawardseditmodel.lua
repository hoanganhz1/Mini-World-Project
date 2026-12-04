local AltarAwardsEditModel = Class("AltarAwardsEditModel", ClassList.UIBaseModel)

function AltarAwardsEditModel:Create(param)
  return ClassList.AltarAwardsEditModel.new(param)
end

function AltarAwardsEditModel:Init()
  if not self.data then
    self.data = {}
  end
  self:InitData()
end

function AltarAwardsEditModel:InitData()
  self.data = {
    obId = 0,
    obCount = 0,
    index = 40000,
    curCount = 0
  }
end

function AltarAwardsEditModel:GetData()
  return self.data
end

function AltarAwardsEditModel:SetOblationInfo(obId, obCount)
  self.data.obId = obId or 0
  self.data.obCount = obCount or 0
end

function AltarAwardsEditModel:GetOblationInfo()
  return self.data.obId, self.data.obCount
end
