local VehicleDriveModeCtrl = Class("VehicleDriveModeCtrl", ClassList.UIBaseCtrl)

function VehicleDriveModeCtrl:Create(param)
  return ClassList.VehicleDriveModeCtrl.new(param)
end

function VehicleDriveModeCtrl:Init(param)
  self.define.MAX_FIRST_LINE_NUM = 16
  self.define.MAX_KEY_NUM = 21
  self.define.keyValueToId = {
    [87] = 1,
    [65] = 2,
    [83] = 3,
    [68] = 4,
    [49] = 5,
    [50] = 6,
    [51] = 7,
    [52] = 8,
    [53] = 9,
    [54] = 10,
    [55] = 11,
    [56] = 12,
    [2] = 13,
    [81] = 14,
    [82] = 15,
    [69] = 16,
    [16] = 17,
    [90] = 18,
    [17] = 19,
    [32] = 20,
    [1] = 21
  }
  self.define.KeyIdToName = {
    "W",
    "A",
    "S",
    "D",
    "1",
    "2",
    "3",
    "4",
    "5",
    "6",
    "7",
    "8",
    GetS(12011),
    "Q",
    "R",
    "E",
    "Shift",
    "Z",
    "Ctrl",
    "Space",
    GetS(12010)
  }
  self.define.MobileHideKey = {
    BLOCK_VEHICLEENGINE,
    BLOCK_INFINITEENGINE,
    BLOCK_FRONT_LEFT_WHEEL,
    BLOCK_REAR_LEFT_WHEEL,
    BLOCK_FRONT_RIGHT_WHEEL
  }
  getglobal("VehicleDriveMode"):setUpdateTime(0.1)
  self.jsonstr = ""
  self.LinkParts = {}
end

function VehicleDriveModeCtrl:Refresh(...)
  self.model:InitData()
  if not CurMainPlayer then
    return
  end
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if vehicle then
    local uin = AccountManager:getUin()
    local jsonstr = vehicle:getDriverSeatKeyData(uin) or nil
    if jsonstr and jsonstr ~= "" and jsonstr ~= self.jsonstr then
      self.jsonstr = jsonstr
      self.LinkParts = {}
      local nodes = JSON:decode(jsonstr)
      local NodeData = nodes.nodes
      for i = 1, #NodeData do
        local isContinue = false
        if GetClientInfo():isMobile() then
          for idx = 1, #self.define.MobileHideKey do
            if NodeData[i].blockid == self.define.MobileHideKey[idx] then
              isContinue = true
              break
            end
          end
        end
        if isContinue == false then
          table.insert(self.LinkParts, {
            keyid = NodeData[i].keyid,
            blockid = NodeData[i].blockid,
            x = NodeData[i].x,
            y = NodeData[i].y,
            z = NodeData[i].z,
            index = NodeData[i].index,
            heatpercent = NodeData[i].heatpercent,
            isthreshold = NodeData[i].isthreshold,
            powerpercent = NodeData[i].powerpercent
          })
        end
      end
    end
    if #self.LinkParts <= 0 then
      return
    end
    self.model:Refresh(self.LinkParts)
    local data = self.model:GetKeysData()
    if data then
      self.view:Refresh(data)
      self.view:UpdateSTrusterSpeedUI(data, self.model:GetSThrusterParts())
      self.view:UpdateOverheatUI(data, self.model:GetoverheatParts())
    end
  end
end

function VehicleDriveModeCtrl:OnUpdate(...)
  self:Refresh()
end

function VehicleDriveModeCtrl:KeyBtnUpdate(...)
  local idx = this:GetClientID()
  local keydata = self.model:GetKeyDataByIdx(idx)
  local btndata = self.view:GetBtnByIndex(idx)
  local overheatparts = self.model:GetoverheatParts()
  local blink = false
  if overheatparts[idx] and keydata[overheatparts[idx]] and keydata[overheatparts[idx]].isThreshold == true and (not AnimMgr.playing or not next(AnimMgr.playing)) then
    AnimMgr:playBlink(btndata.Process:GetName(), 1, 0.5)
    AnimMgr:playBlink(btndata.CircleBar:GetName(), 1, 0.5)
  end
end

function VehicleDriveModeCtrl:KeyBtnClicked(...)
  local idx = this:GetClientID()
  print("VehicleDriveModeCtrl KeyBtnClicked:", idx)
  self:KeyTrigger(idx, 1, true)
end

function VehicleDriveModeCtrl:KeyBtnMouseDown(...)
  local idx = this:GetClientID()
  print("VehicleDriveModeCtrl KeyBtnMouseDown:", idx)
  self:KeyTrigger(idx, 0, true)
end

function VehicleDriveModeCtrl:KeyBtnMouseUp(...)
  local idx = this:GetClientID()
  print("VehicleDriveModeCtrl KeyBtnMouseUp:", idx)
  self:KeyTrigger(idx, 0, false)
end

function VehicleDriveModeCtrl:KeyTrigger(keyidx, Triggertype, active)
  if not CurMainPlayer then
    return
  end
  local vehicle = CurMainPlayer:getDrivingVehicle()
  if not vehicle then
    return
  end
  local keydata = self.model:GetKeyDataByIdx(keyidx)
  if keydata and 0 < #keydata then
    vehicle:TriggerControlKeys(AccountManager:getUin(), keyidx, Triggertype, active)
  end
end
