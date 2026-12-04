local PLAYER_MOTION_TO_HOST = "PLAYER_MOTION_TO_HOST"
local PLAYER_MOTION_TO_CLIENT = "PLAYER_MOTION_TO_CLIENT"
local SkinIllusionManager = IModuleBase("SkinIllusionManager")
_G.SkinIllusionManager = SkinIllusionManager

function SkinIllusionManager:OnInit()
  self:InitEvent()
  return true
end

function SkinIllusionManager:OnAwake()
  return true
end

function SkinIllusionManager:OnShut()
  return true
end

function SkinIllusionManager:OnUpdate(dtime)
  return true
end

function SkinIllusionManager:OnFixedTick()
  return true
end

local schedulerKey

function SkinIllusionManager:Init()
  self.IllusionEffect = nil
end

function SkinIllusionManager:InitEvent()
  SandboxLua.eventDispatcher:CreateEvent(nil, "ENTER_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "ENTER_WORLD", function(context)
    threadpool:delay(3, function()
      self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
        self:notifyMiniMapChange()
      end, 1, nil, nil, false)
    end)
  end)
  SandboxLua.eventDispatcher:CreateEvent(nil, "LEAVE_WORLD")
  SandboxLua.eventDispatcher:SubscribeEvent(nil, "LEAVE_WORLD", function(context)
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
  end)
  SandboxLuaMsg:SubscibeMsgHandle(PLAYER_MOTION_TO_HOST, function(content)
    SandboxLuaMsg.sendBroadCast(PLAYER_MOTION_TO_CLIENT, content)
    self:PlayStopMotion(content.uin, content.IllusionEffect, content.play, content.objid)
  end)
  SandboxLuaMsg:SubscibeMsgHandle(PLAYER_MOTION_TO_CLIENT, function(content)
    self:PlayStopMotion(content.uin, content.IllusionEffect, content.play, content.objid)
  end)
end

local function LightConditionCheck(curlight, lightConditionStr)
  local lightConditions = string.split(lightConditionStr, ",")
  for i, light in pairs(lightConditions) do
    if tostring(light) == tostring(curlight) then
      return true
    end
  end
  return false
end

function SkinIllusionManager:Reset()
  if schedulerKey then
    GetInst("MiniUIScheduler"):unreg(schedulerKey)
    schedulerKey = nil
  end
end

function SkinIllusionManager:UseSkin(skinID)
  threadpool:work(function()
    if CurMainPlayer then
      local model = AccountManager:getRoleModel()
      local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), skinID)
      CurMainPlayer:changePlayerModel(index, CurMainPlayer:getBody():getMutateMob())
      local sceneID = ""
      if IsRoomOwner() or AccountManager:getMultiPlayer() == 0 then
        sceneID = "1003"
      else
        sceneID = "1001"
      end
      standReportEvent(sceneID, "MINI_SOUND_Illusion", "GameRoomSkinIllusion", "view", {standby1 = skinID})
    end
  end)
end

function SkinIllusionManager:PlayStopMotion(uin, IllusionEffect, play, objid)
  if CurWorld then
    local player = CurWorld:getActorMgr():findActorByWID(objid)
    if player then
      if play then
        if uin == AccountManager:getUin() and CurMainPlayer:getViewMode() == 0 then
          return
        end
        ActorComponentCallModule(player, "EffectComponent", "playBodyEffect", IllusionEffect)
      else
        ActorComponentCallModule(player, "EffectComponent", "stopBodyEffect", IllusionEffect)
      end
    end
  end
end

function SkinIllusionManager:SyncPlayMotion(IllusionEffect, play)
  if not CurWorld or not CurMainPlayer then
    return
  end
  local params = {
    uin = AccountManager:getUin(),
    IllusionEffect = IllusionEffect,
    play = play,
    objid = CurMainPlayer:getObjId()
  }
  if not CurWorld:isRemoteMode() then
    self:PlayStopMotion(AccountManager:getUin(), IllusionEffect, play, CurMainPlayer:getObjId())
    SandboxLuaMsg.sendBroadCast(PLAYER_MOTION_TO_CLIENT, params)
  else
    SandboxLuaMsg.sendToHost(PLAYER_MOTION_TO_HOST, params)
  end
end

function SkinIllusionManager:notifyMiniMapChange()
  if not CurWorld then
    if self.schedulerKey then
      GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
      self.schedulerKey = nil
    end
    return
  end
  if CurMainPlayer then
    local skinDef
    local curSkinModel = GetMyInMapCurSkinId()
    if curSkinModel and 0 < curSkinModel then
      skinDef = RoleSkinCsv:get(curSkinModel)
    end
    if not skinDef then
      return
    end
    local linkSkin = {}
    if skinDef and skinDef.ChangeSkinID and skinDef.ChangeSkinID ~= "" then
      local changeSkinTab = split(skinDef.ChangeSkinID, ",")
      for _, value in ipairs(changeSkinTab) do
        local splitData = split(value, "_")
        local _index = 0
        local _skinID = 0
        if next(splitData) and splitData[1] and splitData[2] then
          _index = tonumber(splitData[1]) or 0
          _skinID = tonumber(splitData[2]) or 0
        end
        table.insert(linkSkin, {index = _index, skinID = _skinID})
      end
    end
    if 0 < #linkSkin and skinDef.IllusionEffect and skinDef.IllusionEffect ~= "" then
      local lightStr = CurMainPlayer:getBlockLight()
      if not LightConditionCheck(lightStr, skinDef.LightCondition) and not schedulerKey then
        self.IllusionEffect = skinDef.IllusionEffect
        self:SyncPlayMotion(self.IllusionEffect, true)
        schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
          if self.IllusionEffect then
            self:SyncPlayMotion(self.IllusionEffect, false)
          end
          self.IllusionEffect = nil
          self:UseSkin(linkSkin[1].skinID)
          schedulerKey = nil
          UpdataActionShow()
        end, skinDef.IllusionPre, 0, nil, false)
      elseif not LightConditionCheck(lightStr, skinDef.LightCondition) then
      else
        if self.IllusionEffect then
          CurMainPlayer:getBody():stopMotion(self.IllusionEffect)
          self.IllusionEffect = nil
        end
        if schedulerKey then
          GetInst("MiniUIScheduler"):unreg(schedulerKey)
          schedulerKey = nil
        end
      end
    end
  end
end
