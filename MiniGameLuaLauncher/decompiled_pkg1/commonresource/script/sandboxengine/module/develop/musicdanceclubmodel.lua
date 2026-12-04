local __MusicDanceClubManager = Class("__MusicDanceClubManager")

local function __onTick(context)
  MusicDanceClubManager:OnFixedTick()
end

function __MusicDanceClubManager:constructor()
end

function __MusicDanceClubManager:destructor()
  if self.callback then
    SandboxLua.eventDispatcher:UnsubscribeEvent(nil, "Tick", self.callback)
    self.callback = nil
  end
end

function __MusicDanceClubManager:OnFixedTick()
  if DealMusicClubIns and DealMusicClubIns.tick then
    DealMusicClubIns:tick()
  end
end

_G.MusicDanceClubManager = ClassList.__MusicDanceClubManager:new()
