local GuideCondition = Class("GuideCondition")
local instance
GuidePage = {
  HomePage = "homepage",
  MyWorlds = "mywords",
  Multiplay = "multiplay",
  MoreWords = "morewords"
}
EventType = {
  ExitSurvival = "exitsurvival",
  ExitMultiSurvival = "exitmultisurvival",
  ExitMiniGame = "exitminigame"
}

local function _DebugGuideLog(...)
  DebugGuideLog("GuideCondition", ...)
end

local function _initGuideCondition(self)
  self.createcurvival_key = "CreateSurvivalTimes"
  self.playminigames_key = "PlayMiniGameTimes"
  self.playcurvival_key = "PlaySurvivalTimes"
  self.downloadmap_key = "DownloadMapTimes"
  self.lastevent_key = "GuideLastEvent"
end

function GuideCondition:GetInst()
  if instance == nil then
    instance = ClassList.GuideCondition.instance()
    _initGuideCondition(instance)
  end
  return instance
end

function GuideCondition:SetViewPageTimes(key)
  local times = getkv(key) or 0
  setkv(key, times + 1)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\232\174\190\231\189\174\229\136\176\232\190\190\230\159\144\233\161\181\233\157\162\231\154\132\230\172\161\230\149\176 key=", key, ",times=", times + 1)
end

function GuideCondition:GetViewPageTimes(key)
  local times = getkv(key) or 0
  return times
end

function GuideCondition:SetDownloadMapTimes()
  local times = getkv(self.downloadmap_key) or 0
  setkv(self.downloadmap_key, times + 1)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\232\174\190\231\189\174\229\156\176\229\155\190\228\184\139\232\189\189\230\172\161\230\149\176 key=", self.downloadmap_key, ",times=", times + 1)
end

function GuideCondition:GetDownloadMapTimes()
  local times = getkv(self.downloadmap_key) or 0
  return times
end

function GuideCondition:SetCreateSurvivalTimes()
  local times = getkv(self.createcurvival_key) or 0
  setkv(self.createcurvival_key, times + 1)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\232\174\190\231\189\174\229\136\155\229\187\186\231\148\159\229\173\152\229\156\176\229\155\190\231\154\132\230\172\161\230\149\176 key=", self.createcurvival_key, ",times=", times + 1)
end

function GuideCondition:GetCreateSurvivalTimes()
  local times = getkv(self.createcurvival_key) or 0
  return times
end

function GuideCondition:SetPlayMinigameTimes()
  local times = getkv(self.playminigames_key) or 0
  setkv(self.playminigames_key, times + 1)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\232\174\190\231\189\174\231\142\169\229\176\143\230\184\184\230\136\143\231\154\132\229\177\128\230\149\176 key=", self.playminigames_key, ",times=", times + 1)
end

function GuideCondition:GetPlayMinigameTimes()
  local times = getkv(self.playminigames_key) or 0
  return times
end

function GuideCondition:SetPlaySurvivalTimes()
  local times = getkv(self.playcurvival_key) or 0
  setkv(self.playcurvival_key, times + 1)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\232\174\190\231\189\174\231\142\169\231\148\159\229\173\152\229\136\155\233\128\160\232\129\148\230\156\186\231\154\132\229\177\128\230\149\176 key=", self.playcurvival_key, ",times=", times + 1)
end

function GuideCondition:GetPlaySurvivalTimes()
  local times = getkv(self.playcurvival_key) or 0
  return times
end

function GuideCondition:SetLastEvent(event)
  setkv(self.lastevent_key, event)
  _DebugGuideLog("\230\157\161\228\187\182\232\174\190\231\189\174-\228\184\138\230\172\161\233\128\128\229\135\186\231\154\132\228\186\139\228\187\182 event=", event)
end

function GuideCondition:GetLastEvent()
  return getkv(self.lastevent_key) or ""
end

function GuideConditionIsConform(condition)
  if condition then
    local self = GetInst("GuideCondition")
    local bFinishstep, bPagetimes, bDownload, bCreatesurvival, bLastevent, bMultisurvivalcount, bMinigamecount, bPlaydur, bAppdur = false
    if condition.finishstep then
      local finished = true
      local finishedList = GetInst("GuideStatus"):GetFinishStepList()
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform] condition.finishstep=", condition.finishstep)
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform] finishedList=", finishedList)
      for i, v in ipairs(condition.finishstep) do
        if finishedList and not finishedList["Step_" .. tostring(v)] then
          finished = false
          break
        end
      end
      bFinishstep = finished
    else
      bFinishstep = true
    end
    if not bFinishstep then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step2 bFinishstep=", bFinishstep)
    end
    if condition.pagetimes then
      local times = self:GetViewPageTimes(condition.pagetimes.page)
      if times >= condition.pagetimes.times then
        bPagetimes = true
      end
    else
      bPagetimes = true
    end
    if not bPagetimes then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step3 bPagetimes=", bPagetimes)
    end
    if condition.downloadmap then
      local times = self:GetDownloadMapTimes()
      if times >= condition.downloadmap then
        bDownload = true
      end
    else
      bDownload = true
    end
    if not bDownload then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step4 bDownload=", bDownload)
    end
    if condition.createsurvival then
      local times = self:GetCreateSurvivalTimes()
      if times >= condition.createsurvival then
        bCreatesurvival = true
      end
    else
      bCreatesurvival = true
    end
    if not bCreatesurvival then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step5 bCreatesurvival=", bCreatesurvival)
    end
    if condition.lastevent then
      local event = self:GetLastEvent(self.lastevent_key)
      if event == condition.lastevent then
        bLastevent = true
      end
    else
      bLastevent = true
    end
    if not bLastevent then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step6 bLastevent=", bLastevent)
    end
    if condition.multisurvivalcount then
      local times = self:GetPlaySurvivalTimes()
      if times >= condition.multisurvivalcount then
        bMultisurvivalcount = true
      end
    else
      bMultisurvivalcount = true
    end
    if condition.minigamecount then
      local times = self:GetPlayMinigameTimes()
      if times >= condition.minigamecount then
        bMinigamecount = true
      end
    else
      bMinigamecount = true
    end
    if not bMinigamecount then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step7 bMinigamecount=", bMinigamecount)
    end
    if condition.playdur then
    else
      bPlaydur = true
    end
    if not bPlaydur then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step8 bPlaydur=", bPlaydur)
    end
    if condition.appdur then
    else
      bAppdur = true
    end
    if not bAppdur then
      _DebugGuideLog("\230\181\139\232\175\149\230\157\161\228\187\182[GuideConditionIsConform]step9 bAppdur=", bAppdur)
    end
    return bFinishstep and bPagetimes and bDownload and bCreatesurvival and bLastevent and bMultisurvivalcount and bMinigamecount and bPlaydur and bAppdur
  end
  return true
end

function CheckGamesEvent()
  local inst = GetInst("GuideConfig")
  if inst and not inst:IsUseOldConfig() then
    local condition = GetInst("GuideCondition")
    local pathMgr = GetInst("ReportPathMgr")
    local sceneid = pathMgr and pathMgr:GetSceneId() or 0
    if sceneid == 10 then
      local cardid = pathMgr and pathMgr:GetCardId() or ""
      if cardid == "Adventure_Create" then
        condition:SetPlaySurvivalTimes()
        condition:SetLastEvent(EventType.ExitMultiSurvival)
      end
      if cardid == "Smallgame" then
        condition:SetPlayMinigameTimes()
        condition:SetLastEvent(EventType.ExitMiniGame)
      end
    end
    if (sceneid == 0 or sceneid == 4) and CurWorld then
      local isGameMaker = CurWorld:isGameMakerRunMode()
      local isOwn = WorldMgr:getWorldOwnerUin() == AccountManager:getUin()
      if isOwn then
        if isGameMaker then
          if WorldMgr:getWorldId() == AccountManager:getUin() then
            condition:SetLastEvent(EventType.ExitSurvival)
          end
        else
          condition:SetLastEvent(EventType.ExitSurvival)
        end
      else
      end
    else
    end
  end
end

return GuideCondition
