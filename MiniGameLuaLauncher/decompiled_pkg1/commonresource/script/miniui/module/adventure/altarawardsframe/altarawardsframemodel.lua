local AltarAwardsFrameModel = Class("AltarAwardsFrameModel", ClassList.UIBaseModel)

function AltarAwardsFrameModel:Create(param)
  return ClassList.AltarAwardsFrameModel.new(param)
end

function AltarAwardsFrameModel:Init(param)
  self.super:Init(param)
end

function AltarAwardsFrameModel:Init()
  if not self.data then
    self.data = {}
  end
  self:InitData()
end

function AltarAwardsFrameModel:InitData()
  self.data = {
    obId = 0,
    obCount = 0,
    index = 40000,
    curCount = 0
  }
end

function AltarAwardsFrameModel:GetData()
  return self.data
end

function AltarAwardsFrameModel:SetOblationInfo(obId, obCount)
  self.data.obId = obId or 0
  self.data.obCount = obCount or 0
end

function AltarAwardsFrameModel:GetOblationInfo()
  return self.data.obId, self.data.obCount
end
