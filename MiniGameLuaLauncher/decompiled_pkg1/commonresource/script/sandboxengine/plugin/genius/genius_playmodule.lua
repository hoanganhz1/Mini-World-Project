local Genius_PlayModule = IModuleBase("Genius_PlayModule")

local function handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function Genius_PlayModule:OnAwake()
  return true
end

function Genius_PlayModule:OnUpdate(dtime)
  return true
end

function Genius_PlayModule:OnFixedTick()
  return true
end

function Genius_PlayModule:OnShut()
  return true
end

function Genius_PlayModule:OnInit()
  self.define = {}
  self._events = {
    {
      name = "GeniusSystem_GENIUS_VALUE",
      callback = handler(self, self.GeniusSystem_GENIUS_VALUE)
    },
    {
      name = "GeniusSystem_GENIUS_TYPE",
      callback = handler(self, self.GeniusSystem_GENIUS_TYPE)
    },
    {
      name = "RespEquipGenius",
      callback = handler(self, self.GeniusSystem_EQUIP_GENIUS)
    },
    {
      name = "RespDemountGenius",
      callback = handler(self, self.GeniusSystem_DISMOUNT_GENIUS)
    },
    {
      name = "RespItemExchange",
      callback = handler(self, self.GeniusSystem_EXCHANGE_GENIUS_CHIPS)
    },
    {
      name = "RespGetCurGenius",
      callback = handler(self, self.GeniusSystem_ON_GET_PLAYER_GENIUS)
    },
    {
      name = "GeniusSystem_GET_ROLE_MODEL_ID",
      callback = handler(self, self.GeniusSystem_GET_ROLE_MODEL_ID)
    },
    {
      name = "GeniusSystem_IS_NEW_GENIUS_VALID",
      callback = handler(self, self.GeniusSystem_IS_NEW_GENIUS_VALID)
    }
  }
  self:SubscibeModuleEvents()
  self.helper = Genius_Helper
  return true
end

function Genius_PlayModule:GeniusSystem_GENIUS_VALUE(params)
  local uin = params.uin
  local geniusType = params.geniusType
  local geniusIdx = params.geniusIdx
  local val = self.helper:GetGeniusVal(uin, geniusType, geniusIdx)
  return MNSandbox.SandboxResult(nil, true):SetData_Number("geniusVal", val)
end

function Genius_PlayModule:GeniusSystem_GENIUS_TYPE(params)
  local val = self.helper:GetGeniusType(params.uin)
  return MNSandbox.SandboxResult(nil, true):SetData_Number("geniusType", val)
end

function Genius_PlayModule:GeniusSystem_EQUIP_GENIUS(params)
  if AccountManager:getMultiPlayer() <= 0 then
    self.helper:RefreshPlayerGenius(params.uin, params.curGeniusID)
  elseif AccountManager:getMultiPlayer() > 0 then
    self.helper:ReqUpdatePlayerGenius(params.uin)
  end
end

function Genius_PlayModule:GeniusSystem_DISMOUNT_GENIUS(params)
  if AccountManager:getMultiPlayer() <= 0 then
    self.helper:RefreshPlayerGenius(params.uin, 0)
  elseif AccountManager:getMultiPlayer() > 0 then
    self.helper:ReqUpdatePlayerGenius(params.uin)
  end
end

function Genius_PlayModule:GeniusSystem_ON_GET_PLAYER_GENIUS(params)
  local code = params.code
  self.helper:RefreshPlayerGenius(params.uin, params.curGeniusID)
  if AccountManager:getMultiPlayer() > 0 and CurWorld and not CurWorld:isRemoteMode() then
    self.helper:BroadcastPlayerGenius(params.uin, params.curGeniusID)
  end
end

function Genius_PlayModule:GeniusSystem_EXCHANGE_GENIUS_CHIPS(params)
  local code = params.code
  local itemId = params.itemId
  local itemNum = params.itemNum
  local listStr = params.listStr
  local stb1 = listStr
  local stb2 = "1"
  local stb3 = itemId .. "_" .. itemNum
  if code == 0 then
    stb2 = "1"
    SetGameRewardFrameInfo(GetS(102501), {
      {id = itemId, num = itemNum}
    }, "")
  else
    stb2 = "2"
    if t_ErrorCodeToString then
      ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
  MiniUI_main_Exchange.CloseUI()
  SandboxLua.eventDispatcher:Emit(nil, "SANDBOX_EVENT_UPDATE_WAREHOUSE", MNSandbox.SandboxContext())
  standReportEvent(702, "CHANGE_ALL_POPOVERS", "Change", "click", {
    standby1 = stb1,
    standby2 = stb2,
    standby3 = stb3
  })
end

function Genius_PlayModule:GeniusSystem_GET_ROLE_MODEL_ID(params)
  if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
    MNSandbox.SandboxResult(nil, false)
  end
  local roleId = self.helper:GetOldRoleID(params.skinid)
  if roleId then
    local def = DefMgr:getRoleDef(roleId)
    if def then
      return MNSandbox.SandboxResult(nil, true):SetData_Number("modelID", def.Model)
    end
  end
  return MNSandbox.SandboxResult(nil, false)
end

function Genius_PlayModule:GeniusSystem_IS_NEW_GENIUS_VALID(params)
  return MNSandbox.SandboxResult(nil, true):SetData_Number("geniusValidFlag", self.helper:GetPlayerNewGeniusValidFlag(params.uin))
end

function Genius_PlayModule:SubscibeModuleEvents()
  self._events = self._events or {}
  for _, eventInfo in pairs(self._events) do
    local eventName = eventInfo.name
    local callback = eventInfo.callback
    if not eventName or not callback then
      return
    end
    SandboxLua.eventDispatcher:CreateEvent(nil, eventName)
    SandboxLua.eventDispatcher:SubscribeEvent(nil, eventName, function(context)
      local param = context:GetParamData()
      if not param then
        return
      end
      return callback(param)
    end)
  end
end

_G.Genius_PlayModule = Genius_PlayModule
