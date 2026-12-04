if not SSMgrClassBase then
  assert(false)
  return
end
_G.SSMgrClassGameMode = SSMgrClassBase:Class()
SSMgrClassGameMode.__index = SSMgrClassGameMode
SSMgrClassGameMode.CurGameMode = false

function SSMgrClassGameMode:Instance()
  local ins = SSMgrClassBase.Instance(self)
  return ins
end

function SSMgrClassGameMode:InitData()
  SSMgrClassBase.InitData(self)
end

function SSMgrClassGameMode:EnterWorld()
  self.CurGameMode = WorldMgr and WorldMgr.isAdventureMode and WorldMgr:isAdventureMode() or false
end

function SSMgrClassGameMode:ToRunMode()
  self.CurGameMode = WorldMgr and WorldMgr.isAdventureMode and WorldMgr:isAdventureMode() or false
end

function SSMgrClassGameMode:Clean()
  self.CurGameMode = false
end

function SSMgrClassGameMode:isAdventureMode()
  return self.CurGameMode
end
