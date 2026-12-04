local ArchiveUseActionModel = Class("ArchiveUseActionModel", ClassList.UIBaseModel)

function ArchiveUseActionModel:Create(param)
  return ClassList.ArchiveUseActionModel.new(param)
end

function ArchiveUseActionModel:Init(param)
  self.data = {}
  self.data.actionSeatInfo = {}
  self.data.curUsedSeat = {}
  self.data.helpContentStr = ""
end

function ArchiveUseActionModel:GetItemCount()
  return self.data.actionSeatInfo and #self.data.actionSeatInfo or 0
end

function ArchiveUseActionModel:OrganizeActionSeatInfo()
  self.data.actionSeatInfo = {}
  self.data.curUsedSeat = {}
  local OwnSeatCount = ARMotionCapture:GetDataByKey("OwnSeatCount")
  local SeatConfig = ARMotionCapture:GetDataByKey("SeatConfig")
  local Uin = AccountManager:getUin()
  local SeatDatas = ARMotionCapture:GetDataByKey("SeatData")[Uin] or {}
  for k, v in pairsByKeys(SeatDatas) do
    local curSeatData = v
    curSeatData.itemType = self.define.ItemType.none
    curSeatData.seatid = k
    table.insert(self.data.actionSeatInfo, curSeatData)
    if curSeatData.isUsed then
      self.data.curUsedSeat = curSeatData
    end
  end
  if OwnSeatCount > #self.data.actionSeatInfo then
    table.insert(self.data.actionSeatInfo, {
      itemType = self.define.ItemType.add,
      restNum = OwnSeatCount - #self.data.actionSeatInfo
    })
  end
  if OwnSeatCount < #SeatConfig then
    table.insert(self.data.actionSeatInfo, {
      itemType = self.define.ItemType.unlock,
      seatConfig = SeatConfig[OwnSeatCount + 1]
    })
  end
end

function ArchiveUseActionModel:GetActionSeatInfo()
  return self.data.actionSeatInfo
end

function ArchiveUseActionModel:GetCurUsedSeat()
  return self.data.curUsedSeat
end

function ArchiveUseActionModel:GetHelpContentStr()
  if #self.data.helpContentStr <= 0 then
    local skinName = ""
    local num = RoleSkinCsv:getNum()
    for i = 1, num do
      local skinDef = RoleSkinCsv:getByIndex(i - 1)
      if skinDef and skinDef.Name and skinDef.Arbody == 1 then
        skinName = skinName .. "," .. skinDef.Name
      end
    end
    self.data.helpContentStr = GetS(20376, skinName)
  end
  return self.data.helpContentStr
end
