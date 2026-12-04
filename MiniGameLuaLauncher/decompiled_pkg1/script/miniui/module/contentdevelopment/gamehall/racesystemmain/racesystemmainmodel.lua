local RaceSystemMainModel = Class("RaceSystemMainModel", ClassList.UIBaseModel)

function RaceSystemMainModel:Create(param)
  return ClassList.RaceSystemMainModel.new(param)
end

function RaceSystemMainModel:Init(param)
  self.super:Init(param)
  self:InitData()
end

function RaceSystemMainModel:InitData()
  self.leftTabData = {}
  self.leftTabData = GetInst("RaceSystemServer"):GetLefeTable() or {}
end

function RaceSystemMainModel:GetLeftTabData()
  return self.leftTabData
end

function RaceSystemMainModel:GetTabInfoByInx(idx)
  return self.leftTabData[idx]
end
