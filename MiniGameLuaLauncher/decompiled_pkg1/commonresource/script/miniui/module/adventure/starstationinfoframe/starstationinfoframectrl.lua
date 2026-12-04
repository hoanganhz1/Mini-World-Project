local StarStationInfoFrameCtrl = Class("StarStationInfoFrameCtrl", ClassList.UIBaseCtrl)

function StarStationInfoFrameCtrl:Create(param)
  return ClassList.StarStationInfoFrameCtrl.new(param)
end

function StarStationInfoFrameCtrl:Init(param)
  self.super:Init(param)
  self.count = 10
end

function StarStationInfoFrameCtrl:Start()
  self.super:Start()
end

function StarStationInfoFrameCtrl:removeCountdown()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
  end
  self.schedulerKey = nil
end

function StarStationInfoFrameCtrl:OnPlayerLeaveStarStationCabin(status)
  self.model:setStatus(status)
  if status == STARSTATION_TRANSFER_SUCCESS or status == STARSTATION_TRANSFER_FAILED then
    status = STARSTATION_ACTIVATED
    local gCabinPos = GetInst("StarStationManager"):getCabinPos()
    StarStationTransferMgr:updateStarStationCabinStatus(self.model.starStationID, gCabinPos.x, gCabinPos.y, gCabinPos.z, status)
  end
  GetInst("StarStationManager"):closeStarStationView(3)
end

function StarStationInfoFrameCtrl:OnStarStationActivated(starStationID)
  if starStationID and starStationID == self.model.starStationID then
    self.model:setStatus(STARSTATION_ACTIVATED)
    self:Refresh()
  end
end

function StarStationInfoFrameCtrl:OnStarStationConsoleRemoved(starStationID)
  if starStationID and starStationID == self.model.starStationID then
    if self.model.status == STARSTATION_TRANSFERING then
      self.model.status = STARSTATION_TRANSFER_FAILED
    elseif self.model.status == STARSTATION_ACTIVATED then
      self.model.status = STARSTATION_INACTIVE
    end
    self:Refresh()
  end
end

function StarStationInfoFrameCtrl:OnStarStationCabinRemoved(mapID, cabinPosX, cabinPosY, cabinPosZ)
  local curMapId = CurWorld and CurWorld:getCurMapID() or nil
  local gCabinPos = GetInst("StarStationManager"):getCabinPos()
  if mapID and curMapId == mapID and gCabinPos and cabinPosX == gCabinPos.x and cabinPosY == gCabinPos.y and cabinPosZ == gCabinPos.z then
    GetInst("StarStationManager"):closeStarStationView(3)
    GetInst("StarStationManager"):closeStarStationView(2)
    GetInst("StarStationManager"):closeStarStationView(1)
  end
end

function StarStationInfoFrameCtrl:resetCount()
  self.count = 5
  local starStationDef = StarStationTransferMgr:getStarStationDef(self.model.starStationID)
  if starStationDef and starStationDef.mapID ~= self.model.destMapID then
    self.count = 10
  end
end

function StarStationInfoFrameCtrl:startCountdown()
  if self.model:checkCountdown() then
    self:resetCount()
    self:removeCountdown()
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function()
    self:OnUpdate()
  end, 0.5, -1, 0, false)
end

function StarStationInfoFrameCtrl:OnUpdate()
  if not CurMainPlayer or not CurMainPlayer:isSittingInStarStationCabin() then
    GetInst("StarStationManager"):closeStarStationView(3)
    return
  end
  if self.model:checkCountdown() then
    if self.model.status == STARSTATION_TRANSFERING and self.count >= 0 then
      local text = GetS(80023, self.model.destStarStationName)
      if math.floor(self.count) == self.count then
        BattleCountDown(self.count, true)
        self.view:setCountdownText(text, GetS(80024, self.count))
      end
      self.count = self.count - 0.5
    else
      self:removeCountdown()
      if not GetInst("StarStationManager"):checkCabinPos() then
        return
      end
      local gCabinPos = GetInst("StarStationManager"):getCabinPos()
      local cabinPosX, cabinPosY, cabinPosZ = gCabinPos.x, gCabinPos.y, gCabinPos.z
      local ret = StarStationTransferMgr:transferToTargetStarStation(self.model.starStationID, cabinPosX, cabinPosY, cabinPosZ, self.model.destStarStationID, self.model.destMapID)
      if ret == -2 then
        ret = StarStationTransferMgr:transferToTargetStarStation(self.model.starStationID, cabinPosX, cabinPosY, cabinPosZ, 0, self.model.destMapID)
      end
      if ret == 0 then
        self.model:setStatus(STARSTATION_TRANSFER_SUCCESS)
        GetInst("StarStationManager"):closeStarStationView(3)
      else
        self.model:setStatus(STARSTATION_TRANSFER_FAILED)
        self:Refresh()
        StarStationTransferMgr:updateStarStationCabinStatus(self.model.starStationID, cabinPosX, cabinPosY, cabinPosZ, STARSTATION_ACTIVATED)
      end
    end
  end
end

function StarStationInfoFrameCtrl:Refresh()
  self.super:Refresh()
  if not IsUGCEditing() and CurMainPlayer and CurMainPlayer:isSightMode() then
    CurMainPlayer:setSightMode(false)
  end
  if not GetInst("StarStationManager"):checkCabinPos() then
    return
  end
  self.view:InitView()
  self.view:refreshText(self.model)
  self:startCountdown()
end

function StarStationInfoFrameCtrl:Reset()
  self.super:Reset()
  self:removeCountdown()
end

function StarStationInfoFrameCtrl:FGUIHandleEvent(eventName)
end
