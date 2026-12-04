local GameInfoModel = Class("GameInfoModel")

function GameInfoModel:GetInst()
  if not _G.GameInfoModel then
    _G.GameInfoModel = ClassList.GameInfoModel.instance()
  end
  return _G.GameInfoModel
end

function GameInfoModel:SaveLastPing(pingValue)
  if not IsRoomClient() then
    self.lastPing = 0
  else
    self.lastPing = pingValue
  end
end

function GameInfoModel:GetLastPing()
  return self.lastPing
end

function GameInfoModel:OnEnterGame()
  self:SaveLastPing(0)
  self.isInGame = true
end

function GameInfoModel:OnExitGame()
  self.isInGame = false
end

function GameInfoModel:GetInGame()
  return self.isInGame
end

function GameInfoModel:SetFpsValue(fpsValue)
  self.fpsValue = fpsValue
end

function GameInfoModel:GetFPSValue()
  return self.fpsValue
end

GameInfoModel:GetInst()
