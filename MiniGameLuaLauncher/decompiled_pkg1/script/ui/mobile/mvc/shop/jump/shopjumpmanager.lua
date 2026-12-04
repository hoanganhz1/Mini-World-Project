local mgr = Class("ShopJumpManager")
local instance

function mgr:GetInst()
  if instance == nil then
    instance = ClassList.ShopJumpManager.instance()
  end
  return instance
end

function mgr:OnGetCfg()
  MiniLog("we get ns_shop_config2", table2json(ns_shop_config2))
  ShopJumpData:SaveCfg()
end

function mgr:OnJumpClick(eventName, skinId, pageType)
  local stringId, jumpId = ShopJumpData:GetCfg(skinId, pageType)
  MiniLog("Invoke on click ", jumpId)
  if jumpId then
    GetInst("UIManager"):Close("Shop")
    if not ClientCurGame:isInGame() then
      ShowMiniLobby()
    end
    global_jump_ui(jumpId)
  end
end

function mgr:AddEvent()
  local eventMgr = GetInst("eventMgr")
  eventMgr:register(EnumGameEvent.CfgGet_ShopCfg2, self.OnGetCfg, self)
  eventMgr:register(EnumGameEvent.ShopJump_OnJumpClick, self.OnJumpClick, self)
end

if not _G.ShopJumpManager then
  _G.ShopJumpManager = mgr.GetInst()
  _G.ShopJumpManager:AddEvent()
end
