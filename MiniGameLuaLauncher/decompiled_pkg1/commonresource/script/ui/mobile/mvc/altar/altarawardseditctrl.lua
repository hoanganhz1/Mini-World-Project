F12_RELOAD("AltarAwardsEdit")
local OBLATION_ID_ERROR = 2031
local OBLATION_COUNT_ERROR = 2032
local AltarAwardsEditCtrl = Class("AltarAwardsEditCtrl", ClassList.UIBaseCtrl)

function AltarAwardsEditCtrl:Create(param)
  return ClassList.AltarAwardsEditCtrl.new(param)
end

function AltarAwardsEditCtrl:Init(param)
end

function AltarAwardsEditCtrl:Start()
  self:AddGameEvent()
end

local function transInt(floatNum)
  local floor = math.floor(floatNum)
  if 0.5 < floatNum - floor then
    return floor + 1
  else
    return floor
  end
end

function AltarAwardsEditCtrl:Refresh()
  self.model:InitData()
  local obId = 0
  local obCount = 0
  if OpenContainer and OpenContainer.getOblationID then
    obId = OpenContainer:getOblationID()
    obCount = OpenContainer:getOblationCount()
  elseif OpenContainer and OpenContainer.getAttrib then
    obId = transInt(OpenContainer:getAttrib(0))
    obCount = transInt(OpenContainer:getAttrib(1))
  end
  print("@@##$$AltarAwardsEditCtrl:Refresh", obId, obCount)
  self.model:SetOblationInfo(obId, obCount)
  self.model:SetByKey("curCount", 0)
  self.view:freshList(self.model:GetData())
end

function AltarAwardsEditCtrl:CloseBtnClicked()
  local index = self.model:GetByKey("index")
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index)
  if itemid ~= 0 and itemCount ~= 0 then
    BackPackAddItem(index, itemCount, 1)
  end
  self.model:SetByKey("curCount", 0)
  GetInst("UIManager"):Close("AltarAwardsEdit")
  if CurMainPlayer then
    CurMainPlayer:closeContainer()
  end
end

function AltarAwardsEditCtrl:PutbackGridMobile(thisIndex)
  local index = thisIndex or self.model:GetByKey("index")
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index)
  if itemid ~= 0 and itemCount ~= 0 then
    BackPackAddItem(index, itemCount, 1)
  end
end

function AltarAwardsEditCtrl:PutinGridMobile(fromGridIndex)
  local itemid = ClientBackpack:getGridItem(fromGridIndex)
  local itemCount = ClientBackpack:getGridNum(fromGridIndex) or 0
  local curCount = self.model:GetByKey("curCount") or 0
  local obId, obCount = self.model:GetOblationInfo()
  if itemid == 0 or itemCount <= 0 or itemid ~= obId then
    ShowGameTipsStrID(OBLATION_ID_ERROR)
    return
  end
  if curCount >= obCount then
    return
  end
  local permitNum = obCount - curCount
  if itemCount < permitNum then
    permitNum = itemCount
  end
  local index = self.model:GetByKey("index")
  if CurMainPlayer then
    if CurWorld and CurWorld:isGodMode() then
      CurMainPlayer:setItemWithoutLimit(obId, index, permitNum + curCount, "")
    else
      CurMainPlayer:moveItem(fromGridIndex, index, permitNum)
    end
  end
end

function AltarAwardsEditCtrl:IsSuitCondition()
  return self.model:GetByKey("obId") ~= 0 and self.model:GetByKey("obCount") == self.model:GetByKey("curCount")
end

function AltarAwardsEditCtrl:SaveBtnClicked()
  if not self:IsSuitCondition() then
    ShowGameTipsStrID(OBLATION_COUNT_ERROR)
    return
  end
  local index = self.model:GetByKey("index")
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index)
  if 0 < itemCount and CurMainPlayer then
    CurMainPlayer:setItemWithoutLimit(itemid, index, 0, "")
    ClientBackpack:removeItem(index, itemCount)
  end
  if OpenContainer and OpenContainer.doLuckyDraw then
    OpenContainer:doLuckyDraw()
  end
  self:CloseBtnClicked()
end

function AltarAwardsEditCtrl:checkReturnItemToBackPack(grid_index)
  local index = grid_index
  if grid_index then
    self.model:SetByKey("index", grid_index)
  else
    index = self.model:GetByKey("index")
  end
  local itemid = ClientBackpack:getGridItem(index)
  local itemCount = ClientBackpack:getGridNum(index) or 0
  if itemid == 0 then
    self.model:SetByKey("curCount", 0)
    return
  end
  local obId, obCount = self.model:GetOblationInfo()
  if itemid ~= obId then
    ShowGameTipsStrID(OBLATION_ID_ERROR)
    BackPackAddItem(index, itemCount, 1)
    self.model:SetByKey("curCount", 0)
  elseif itemCount > obCount then
    BackPackAddItem(index, itemCount - obCount, 1)
    self.model:SetByKey("curCount", obCount)
  else
    self.model:SetByKey("curCount", itemCount)
  end
end

function AltarAwardsEditCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.BackPackChange, function(context)
    NewEventBridgeOldEvent(GameEventType.BackPackChange, context)
    arg1 = GameEventType.BackPackChange
    self:HandleEvent()
  end)
end

function AltarAwardsEditCtrl:HandleEvent()
  local eventData = GameEventQue:getCurEvent()
  local eventName = arg1
  if eventName == "GE_BACKPACK_CHANGE" then
    local grid_index = eventData.body.backpack.grid_index
    if grid_index >= ALTAR_STRAT_INDEX and grid_index < ALTAR_STRAT_INDEX + 1000 then
      self:checkReturnItemToBackPack(grid_index)
      self.view:freshList(self.model:GetData())
    end
  end
end
