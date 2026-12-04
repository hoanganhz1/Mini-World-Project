local ActivityConcertPaperCtrl = Class("ActivityConcertPaperCtrl", ClassList.UIBaseCtrl)

function ActivityConcertPaperCtrl:Create(params)
  local obj = ClassList.ActivityConcertPaperCtrl.new(params)
  obj:AfterInit()
  return obj
end

function ActivityConcertPaperCtrl:Init(params)
  self.super:Init(params)
end

function ActivityConcertPaperCtrl:AfterInit()
  print("=======ActivityConcertPaperCtrl:AfterInit()=======")
  self.initModelViewAngle = 0
  self.define.update_tick = 0.05
  self.isFirstShow = true
  self.endMsgBoxShowed = false
end

function ActivityConcertPaperCtrl:FuncHandler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function ActivityConcertPaperCtrl:Start()
  self.view.root:setUpdateTime(self.define.update_tick)
end

function ActivityConcertPaperCtrl:Refresh()
  if self.isFirstShow then
    self:PlayMusic()
  end
  self.view:Refresh()
  self.isFirstShow = false
  self.endMsgBoxShowed = false
end

function ActivityConcertPaperCtrl:Reset()
  self.super:Reset()
end

function ActivityConcertPaperCtrl:OnUpdate()
  self.view:OnUpdate(self.define.update_tick)
  if not ActivityConcertMgr:CheckIsInActivityPeroid() and not self.endMsgBoxShowed and self.view.root:IsShown() then
    self.endMsgBoxShowed = true
    local uiname = self.define.uiName
    local playerToken = self:GetMusicPlayerToken()
    MessageBox(4, "\230\188\148\229\148\177\228\188\154\231\187\147\230\157\159\229\149\166\239\188\140\228\184\139\230\172\161\232\174\176\229\190\151\230\151\169\231\130\185\230\157\165\229\147\166", function(btn)
      if btn == "center" then
        GetInst("UIManager"):Close(uiname)
        if LobbyMusicPlayer:CheckPlayerListToken(playerToken) then
          LobbyMusicPlayer:StopPlay()
        end
      end
    end)
  end
end

function ActivityConcertPaperCtrl:CloseView_OnClick()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ActivityConcertPaperCtrl:Join_OnClick()
  if ActivityConcertMgr:CheckIsInConcertJoinPeroid() then
    ActivityConcertMgr:ReqJoinActivityRoom()
  else
    ShowGameTips("#c00f3ff\230\180\187\229\138\168\230\156\170\229\188\128\229\144\175")
  end
end

function ActivityConcertPaperCtrl:DModelRotate_OnMouseDown()
  self.initModelViewAngle = self.view:GetDModelRotateAngle()
end

function ActivityConcertPaperCtrl:DModelRotate_OnMouseMove()
  local angle = (arg1 - arg3) * 1
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + self.initModelViewAngle
  self.view:SetDModelRotateAngle(angle)
end

function ActivityConcertPaperCtrl:MusicPlayer_OnClick()
  if LobbyMusicPlayer:CheckPlayerListToken(self:GetMusicPlayerToken()) then
    if LobbyMusicPlayer:GetPlayerState() == LobbyMusicPlayer.Define_PlayerState.playing then
      if LobbyMusicPlayer:IsPaused() then
        LobbyMusicPlayer:ResumePlayingMusic()
      else
        LobbyMusicPlayer:PausePlayingMusic()
      end
    else
      self:PlayMusic()
    end
  else
    self:PlayMusic()
  end
end

function ActivityConcertPaperCtrl:GetMusicPlayerToken()
  return ActivityConcertMgr:GetActivityKey()
end

function ActivityConcertPaperCtrl:PlayMusic()
  local cb = self:FuncHandler(self, ActivityConcertPaperCtrl.ActivityMusicPlayerListener)
  LobbyMusicPlayer:PlayMusicByQQMusicIds(ActivityConcertMgr:GetMusicIds(), self:GetMusicPlayerToken(), cb, ActivityConcertMgr:GetWhiteSongDurationLimit())
end

function ActivityConcertPaperCtrl:PauseMusic()
  LobbyMusicPlayer:PausePlayingMusic()
end

function ActivityConcertPaperCtrl:ActivityMusicPlayerListener(token, playerState, songState, detail)
  if token ~= self:GetMusicPlayerToken() then
    self.view:MusicPlayerStoped()
    return
  end
  local tip
  if detail then
    tip = detail.song_name
    if detail.singer_name then
      tip = tip and tip .. "-" .. detail.singer_name or detail.singer_name
    end
  end
  if playerState == LobbyMusicPlayer.Define_PlayerState.playing then
    if songState == LobbyMusicPlayer.Define_SongState.playing then
      self.view:MusicPlayerPlaying(tip)
    elseif songState == LobbyMusicPlayer.Define_SongState.paused then
      self.view:MusicPlayerPaused(tip)
    else
      self.view:MusicPlayerLoading(tip)
    end
  elseif playerState == LobbyMusicPlayer.Define_PlayerState.loading then
    self.view:MusicPlayerLoading(tip)
  else
    self.view:MusicPlayerStoped(tip)
  end
end
