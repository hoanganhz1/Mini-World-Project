local UGCMgr = UGCClass("UGCMgr")
local instance

function UGCMgr:GetInst()
  if not instance then
    instance = UGCClassList.UGCMgr.instance()
  end
  return instance
end

function UGCMgr:Init()
  self.lastTime = 0
  self.curWid = 0
  self.mgrList = {}
end

function UGCMgr:InitConfig(luaconf)
  if not luaconf then
    return
  end
  luaconf.stAutoFireConf.iSelectRange = 3600
  luaconf.stAutoFireConf.iMaxDistance = 6400
  luaconf.stAutoFireConf.fMoveUseTimeFact = 0.1
  luaconf.stAutoFireConf.fFireDis = 400
  luaconf.stAutoFireConf.fScaleDis = 1210000
end

function UGCMgr:OnEnterWorld(wid)
  UGCGetInst("UGCRunTime"):ResetHostMark()
  self.curWid = wid
  self:CreateMgr()
  if UGCRuntime:GetInst().IsUGCGame and UGCRuntime:GetInst():IsUGCGame() then
    GetInst("UGCEnvInterface"):OnEnterWorld()
  end
  self:CallMgrApi("OnEnterWorld", wid)
  if utils.env == 1 then
    local fileName = LuaInterface:getStdioRoot() .. "/autotest"
    local f = io.open(fileName, "r")
    if f then
      f:close()
      threadpool:delay(3, function()
        local state = AccountManager:getCurWorldRecordButton()
        if state == false then
          RecordSwitchBtn_OnClick()
        end
      end)
    end
  end
end

function UGCMgr:OnLeaveWorld()
  UGCGetInst("UGCRunTime"):ResetHostMark()
  self:CallMgrApi("OnLeaveWorld")
  if UGCRuntime:GetInst().IsUGCGame and UGCRuntime:GetInst():IsUGCGame() then
    GetInst("UGCEnvInterface"):QuitWorld()
  end
  self:RemoveAllMgrs()
  self.curWid = 0
  if GameVM.ScriptSupportListenMgr then
    GameVM.ScriptSupportListenMgr:OnLeaveWorld()
  end
end

function UGCMgr:OnDestroyWorld()
  self:CallMgrApi("OnDestroyWorld")
end

function UGCMgr:OnFrameUpdate(context)
end

function UGCMgr:OnUpdate(dt)
end

function UGCMgr:OnTick(sec)
  SSMainManager:OnTick(sec)
  if TickSSTimerUI then
    TickSSTimerUI()
  end
  self:CallMgrApi("OnTick", sec)
  self:OnSecondTick()
end

function UGCMgr:OnSecondTick()
  local nowTime = g_curtime
  if nowTime == self.lastTime then
    return
  end
  self.lastTime = nowTime
  self:CallMgrApi("OnSecondTick")
end

function UGCMgr:CreateMgr()
  local rankingMgr = UGCGetInst("RankingMgr")
  self:AddMgrInstance(rankingMgr)
  self:AddMgrInstance(UGCGetInst("GameObjectMgr"))
end

function UGCMgr:AddMgrInstance(instance)
  table.insert(self.mgrList, instance)
end

function UGCMgr:RemoveAllMgrs()
  self.mgrList = {}
end

function UGCMgr:CallMgrApi(func, ...)
  local num = #self.mgrList
  local pFunc
  for i = 1, num do
    pFunc = self.mgrList[i][func]
    if pFunc then
      local ret, msg = pcall(pFunc, self.mgrList[i], ...)
      if not ret then
        MiniLog("pcall err:", msg)
      end
    end
  end
end

function UGCMgr:GetWorldUin(wdesc)
  wdesc = wdesc or AccountManager:getCurWorldDesc()
  return wdesc and wdesc.realowneruin or ""
end

function UGCMgr:IsTempMap(wdesc)
  wdesc = wdesc or AccountManager:getCurWorldDesc()
  if wdesc then
    return wdesc.gwid > 0 or 0 < wdesc.pwid
  end
  return false
end

function UGCMgr:GetCurOwid()
  if AccountManager:getMultiPlayer() == 2 then
    local room = AccountManager:getCurHostRoom()
    if room and room.map_type then
      return tonumber(room.map_type)
    else
      return CurrentCloudRoomFromowid
    end
  else
    local wdesc = AccountManager:getCurWorldDesc()
    if wdesc then
      return wdesc.fromowid == 0 and wdesc.worldid or wdesc.fromowid
    end
  end
end

function UGCMgr:PlayerClipSwitch()
  return false
end

function UGCMgr:IsInternalUgcTest()
  return false
end

_G.UGCLuaMgr = UGCGetInst("UGCMgr")
