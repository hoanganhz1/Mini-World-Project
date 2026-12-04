local LobbyMapArchive_BubbleModel = Class("LobbyMapArchive_BubbleModel")

function LobbyMapArchive_BubbleModel:init(param)
  self.data = {}
  self:setIncomingParam(param)
end

function LobbyMapArchive_BubbleModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function LobbyMapArchive_BubbleModel:getIncomingParam()
  return self.data.incomingParam
end
