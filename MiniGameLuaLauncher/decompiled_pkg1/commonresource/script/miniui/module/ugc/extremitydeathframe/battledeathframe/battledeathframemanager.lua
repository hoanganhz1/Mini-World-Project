local BattleDeathFrameManager = Class("BattleDeathFrameManager")
local instance

function BattleDeathFrameManager:GetInst()
  if instance == nil then
    instance = ClassList.BattleDeathFrameManager.instance()
  end
  return instance
end

function BattleDeathFrameManager:InitUI(param)
  self.param = param or {}
  if not self.eventReged then
    self.eventReged = true
    self.RegEvent()
  end
end

function BattleDeathFrameManager:RegEvent()
  SubscribeGameEvent(nil, GameEventType.PlayerAttrChange, function(context)
    NewEventBridgeOldEvent(GameEventType.PlayerAttrChange, context)
    local arg1 = GameEventType.PlayerAttrChange
    local theCtrl = BattleDeathFrameManager:GetInst():GetCtrl()
    if theCtrl then
      theCtrl:FGUIHandleEvent(arg1)
    end
  end)
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    local arg1 = GameEventType.MainPlayerIde
    if ClientCurGame and ClientCurGame:isInGame() and (ClientCurGame:getGameStage() == 4 or CurMainPlayer ~= nil and CurMainPlayer.getGameResults and CurMainPlayer:getGameResults() > 0) then
      return
    end
    if not CurWorld then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if reviveMode == 1 and ClientCurGame:isInGame() then
      local theCtrl = BattleDeathFrameManager:GetInst():CreateCtrl()
      local param = BattleDeathFrameManager:GetInst().param
      if theCtrl then
        theCtrl.model:SetIncomingParam(param or {})
        theCtrl:FGUIHandleEvent(arg1)
      end
    end
  end)
  SubscribeGameEvent(nil, GameEventType.CustomGameStage, function(context)
    NewEventBridgeOldEvent(GameEventType.CustomGameStage, context)
    local arg1 = GameEventType.CustomGameStage
    local theCtrl = BattleDeathFrameManager:GetInst():GetCtrl()
    if theCtrl then
      theCtrl:FGUIHandleEvent(arg1)
    end
  end)
end

function BattleDeathFrameManager:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("BattleDeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end

function BattleDeathFrameManager:CreateCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("BattleDeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_extremityDeathFrame"
    })
    GetInst("MiniUIManager"):OpenUI("BattleDeathFrame", "miniui/miniworld/ugc_extremityDeathFrame", "BattleDeathFrameAutoGen", {})
    local autogen = GetInst("MiniUIManager"):GetUI("BattleDeathFrameAutoGen")
    if autogen and autogen.ctrl then
      autogen.ctrl:Hide()
      return autogen.ctrl
    end
  end
  return nil
end
