local ExtremityDeathFrameManager = Class("ExtremityDeathFrameManager")
local instance

function ExtremityDeathFrameManager:GetInst()
  if instance == nil then
    instance = ClassList.ExtremityDeathFrameManager.instance()
  end
  return instance
end

function ExtremityDeathFrameManager:InitUI(param)
  self.param = param or {}
  if not self.eventReged then
    self.eventReged = true
    self.RegEvent()
  end
end

function ExtremityDeathFrameManager:RegEvent()
  SubscribeGameEvent(nil, GameEventType.MainPlayerIde, function(context)
    NewEventBridgeOldEvent(GameEventType.MainPlayerIde, context)
    local arg1 = GameEventType.MainPlayerIde
    if not CurWorld then
      return
    end
    local s = 0
    local reviveMode = 0
    reviveMode, s = CurWorld:getReviveMode(s)
    if CurWorld:isExtremityMode() and reviveMode == 0 then
      local theCtrl = ExtremityDeathFrameManager:GetInst():CreateCtrl()
      local param = ExtremityDeathFrameManager:GetInst().param
      if theCtrl then
        theCtrl.model:SetIncomingParam(param or {})
        theCtrl:FGUIHandleEvent(arg1)
      end
    end
  end)
end

function ExtremityDeathFrameManager:CreateCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("ExtremityDeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_extremityDeathFrame"
    })
    GetInst("MiniUIManager"):OpenUI("ExtremityDeathFrame", "miniui/miniworld/ugc_extremityDeathFrame", "ExtremityDeathFrameAutoGen", {})
    local autogen = GetInst("MiniUIManager"):GetUI("ExtremityDeathFrameAutoGen")
    if autogen and autogen.ctrl then
      autogen.ctrl:Hide()
      return autogen.ctrl
    end
  end
  return nil
end

function ExtremityDeathFrameManager:GetCtrl()
  local autogen = GetInst("MiniUIManager"):GetUI("ExtremityDeathFrameAutoGen")
  if autogen and autogen.ctrl then
    return autogen.ctrl
  end
  return nil
end
