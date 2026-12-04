local this = Class("BattlePassRedTagClass")
local hasRegisterEvent = false
local battlePassRedTagInfoType = {week = 0}
local instance

function this:GetInst()
  if instance == nil then
    instance = ClassList.BattlePassRedTagClass.instance()
  end
  return instance
end

function this:RegisterEvent()
  hasRegisterEvent = true
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.MiniLobby_OnShowPushTask, self.OnGetInfo, self)
  eventMgr:register(EnumGameEvent.BattlePass_OnGetRewardInfo, self.OnGetInfo, self)
  eventMgr:register(EnumGameEvent.BattlePass_OnMissionChange, self.OnGetInfo, self)
end

function this:SetRedTag()
  if not hasRegisterEvent then
    self:RegisterEvent()
  end
  GetInst("NewBattlePassService"):GetBPPlayerSeasonRewardInfo()
  self:ReqMissionInfo()
end

function this:OnGetInfo()
  print("MiniLobbyFrameOnGetBattlePassData")
  if self:GetCanShow() then
    getglobal("MiniLobbyFrameBottomBattlePassRedTag"):Show()
  else
    getglobal("MiniLobbyFrameBottomBattlePassRedTag"):Hide()
  end
end

function this:ReqMissionInfo()
  ReqBattlePassMissionStatusInfos(function()
    self:OnGetInfo()
  end, {}, true)
end

function this:GetCanShow()
  if not self:IsUseRedTag() then
    print("not MiniLobbyFrameGetUseBattlePassRedTag()")
    return false
  end
  print("AccountManager.conn.isnewuser", AccountManager.conn.isnewuser)
  if self.hasCreatePlayer then
    print("not MiniLobbyFrameBattlePassFirstLogin()")
    return false
  end
  if not self:HasBPReceive() then
    print("not MiniLobbyFrameBattlePassHasRedInfo()")
    return false
  end
  return true
end

function this:IsUseRedTag()
  local battlePassCfg = ns_battle_pass_conf.battle_pass
  if battlePassCfg and battlePassCfg.RedTag and battlePassCfg.RedTag.useRedTag then
    if check_apiid_ver_conditions(battlePassCfg.RedTag) then
      return battlePassCfg.RedTag
    else
      return false
    end
  end
  return false
end

function this:HasBPReceive()
  local hasMissionComplete = GetInst("BPMissionCfg"):CheckHasFinishedMissionAllType()
  if hasMissionComplete then
    return true
  end
  local isCanReceive = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardList()
  local hasRewardComplete = isCanReceive and next(isCanReceive)
  if hasRewardComplete then
    return true
  end
  return false
end

function this:HasBPReceive()
  local hasMissionComplete = GetInst("BPMissionCfg"):CheckHasFinishedMissionAllType()
  if hasMissionComplete then
    return true
  end
  local isCanReceive = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardList()
  local hasRewardComplete = isCanReceive and next(isCanReceive)
  if hasRewardComplete then
    return true
  end
  return false
end

_G.BattlePassRedTagClass = this:GetInst()
