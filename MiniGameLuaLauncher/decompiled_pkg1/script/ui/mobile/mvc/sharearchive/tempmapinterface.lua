local TempMapInterface = ClassEx("TempMapInterface")

function TempMapInterface:GetInst()
  if TempMapInterface.__instance == nil then
    TempMapInterface.__instance = ClassList.TempMapInterface.instance()
  end
  return TempMapInterface.__instance
end

function TempMapInterface:Init()
  self.m_statisticStruct = {
    where = 1,
    gid = 0,
    pid = 0,
    newMapId = 0,
    flag = 1
  }
  self.m_createResultCallBack = nil
  self.topicFlag = "##"
end

function TempMapInterface:IsTemplateMap(pOwid)
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pOwid)
  if worlddesc then
    local TempType = worlddesc.TempType
    if TempType and 0 < TempType then
      return true
    else
      return false
    end
  else
    return false
  end
end

function TempMapInterface:IsTempMapForCurWorld()
  local owid
  if CurWorld and CurWorld.getOWID then
    owid = CurWorld:getOWID()
  end
  if owid then
    return self:IsTemplateMap(owid)
  else
    return false
  end
end

function TempMapInterface:CanAsTempCreate(pOwid)
  local _myUin = GetMyUin() or -1
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pOwid)
  if worlddesc then
    if worlddesc.realowneruin == _myUin then
      return false
    elseif worlddesc.worldtype == 9 then
      return false
    else
      return self:IsTemplateMap(pOwid)
    end
  else
    return false
  end
end

function TempMapInterface:CreateTempMapName(pOwid)
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pOwid)
  local _tempName = worlddesc.worldname
  local _index = GetInst("SimpleLocalData"):GetTempNameIndexByOwid(pOwid)
  return _tempName .. "_" .. _index + 1
end

function TempMapInterface:CheckCreateTempCondition(pOwid, pResultCall)
  if not self:CanAsTempCreate(pOwid) then
    ShowGameTips(GetS(34435), 3)
    return false
  end
  if GetCreateArchiveNum() >= CreateArchiveMaxNum() then
    ShowGameTips(GetS(34419), 3)
    return false
  end
  GetInst("UIManager"):Open("MiniWorksMapMessageBox", {owid = pOwid, callback = pResultCall})
  return true
end

function TempMapInterface:CheckAndCreateLogic(pOwid, pBegainCreateCall, pCreateResultCall)
  local teamupSer = GetInst("TeamupService")
  if teamupSer and teamupSer:IsInTeam(AccountManager:getUin()) then
    ShowGameTips(GetS(26045))
    return
  end
  
  local function callback(wid, wid2, ts, sign)
    local newwid = wid2
    if pBegainCreateCall then
      pBegainCreateCall()
    end
    local _isOk = true
    self.m_createResultCallBack = pCreateResultCall
    local _result = AccountManager:requestCreateWorldByTemp(pOwid, newwid, self:CreateTempMapName(pOwid), ts, sign)
    if _result == 0 and AccountManager:requestEnterWorld(newwid or 0) then
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
      GetInst("SimpleLocalData"):SetTempNameIndexByOwidAdd(pOwid)
      self:statisticsUseTempResult(newwid)
    else
      _isOk = false
      ShowGameTips(GetS(34441), 3)
    end
    if self.m_createResultCallBack and type(self.m_createResultCallBack) == "function" then
      self.m_createResultCallBack(_isOk)
    end
    self.m_createResultCallBack = nil
  end
  
  return self:CheckCreateTempCondition(pOwid, callback)
end

function TempMapInterface:OnAsyncCreateWorldCall(pOldId, pNewId, pErrorCode)
  HideNoTransparentLoadLoop()
  local _isOk = true
  if 0 < pOldId and 0 < pNewId and pErrorCode == 0 then
    if AccountManager:requestEnterWorld(pNewId) then
      GetInst("UIManager"):HideAll()
      UIFrameMgr:hideAllFrame()
      ShowLoadingFrame()
      GetInst("SimpleLocalData"):SetTempNameIndexByOwidAdd(pOldId)
      self:statisticsUseTempResult(pNewId)
    else
      ShowGameTips(GetS(34441), 3)
      _isOk = false
    end
  else
    ShowGameTips(GetS(34441), 3)
    _isOk = false
  end
  if self.m_createResultCallBack and type(self.m_createResultCallBack) == "function" then
    self.m_createResultCallBack(_isOk)
  end
  self.m_createResultCallBack = nil
end

function TempMapInterface:statisticsUseTempBegin(pWhere, pGowid, pPowid, pTempMapId)
  self.m_statisticStruct.where = pWhere
  self.m_statisticStruct.gid = pGowid
  self.m_statisticStruct.pid = pPowid
  self.m_statisticStruct.newMapId = 0
  self.m_statisticStruct.flag = 1
  self.m_statisticStruct.tempMapId = pTempMapId
  statisticsGameEventNew(1001, self.m_statisticStruct.where, self.m_statisticStruct.gid, self.m_statisticStruct.pid, self.m_statisticStruct.newMapId, self.m_statisticStruct.flag, self.m_statisticStruct.tempMapId)
end

function TempMapInterface:statisticsUseTempResult(pNewOwid)
  local worlddesc = AccountManager:getMyWorldList():findWorldDesc(pNewOwid)
  local _gid = 0
  local _pid = 0
  if worlddesc then
    _gid = worlddesc.gwid
    _pid = worlddesc.pwid
  end
  self.m_statisticStruct.where = self.m_statisticStruct.where or 0
  self.m_statisticStruct.gid = _gid
  self.m_statisticStruct.pid = _pid
  self.m_statisticStruct.newMapId = pNewOwid
  self.m_statisticStruct.flag = 2
  self.m_statisticStruct.tempMapId = 0
  statisticsGameEventNew(1001, self.m_statisticStruct.where, self.m_statisticStruct.gid, self.m_statisticStruct.pid, self.m_statisticStruct.newMapId, self.m_statisticStruct.flag, self.m_statisticStruct.tempMapId)
end

function TempMapInterface:GetTopicFlag()
  return self.topicFlag
end
