local GameInfoCtrl = Class("GameInfoCtrl")

function GameInfoCtrl:GetInst()
  if not _G.GameInfoCtrl then
    _G.GameInfoCtrl = ClassList.GameInfoCtrl.instance()
  end
  return _G.GameInfoCtrl
end

function GameInfoCtrl:OnGetLastPing(pingValue)
  if GameInfoModel:GetLastPing() == -1 or GameInfoModel:GetLastPing() == 0 then
    GameInfoModel:SaveLastPing(pingValue)
  else
    GameInfoModel:SaveLastPing(pingValue)
  end
end

function GameInfoCtrl:GetLastPing()
  return GameInfoModel:GetLastPing()
end

function GameInfoCtrl:OnEnterGame()
  GameInfoModel:OnEnterGame()
end

function GameInfoCtrl:OnExitGame()
  GameInfoModel:OnExitGame()
end

function GameInfoCtrl:AddGameInfo()
end

function GameInfoCtrl:UpdateFps()
end

GameInfoCtrl:GetInst()
