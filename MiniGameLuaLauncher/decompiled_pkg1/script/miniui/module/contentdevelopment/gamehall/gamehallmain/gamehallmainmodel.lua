local GameHallMainModel = Class("GameHallMainModel", ClassList.UIBaseModel)

function GameHallMainModel:Create(param)
  return ClassList.GameHallMainModel.new(param)
end

function GameHallMainModel:Init(param)
  self.super:Init(param)
end

function GameHallMainModel:InitData()
  self.leftTabData = GetInst("GameHallDataManager"):GetTabData()
  local funcShowState = GetInst("GameHallDataManager"):GetFuncShow()
  self.funcShowData = {}
  self.funcShowData.showCreate = 1 == funcShowState.createRoom
  self.funcShowData.showTeam = 1 == funcShowState.teamUp
  self.funcShowData.showRecently = 1 == funcShowState.lastTime
  self.funcShowData.showScan = 1 == funcShowState.scan
end

function GameHallMainModel:GetLeftTabData()
  return self.leftTabData
end

function GameHallMainModel:GetTabInfoByInx(idx)
  return self.leftTabData[idx]
end

function GameHallMainModel:GetFuncShowData()
  return self.funcShowData or {}
end
