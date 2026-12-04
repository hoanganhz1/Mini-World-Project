local LuckSquareGameModel = Class("LuckSquareGameModel", ClassList.UIBaseModel)

function LuckSquareGameModel:Create(param)
  return ClassList.LuckSquareGameModel.new(param)
end

function LuckSquareGameModel:Init()
  self.boxPosTbl = {
    {x = -380, y = 11},
    {x = -131, y = 11},
    {x = 129, y = 11},
    {x = 380, y = 11}
  }
  self.data.buff = {}
end

function LuckSquareGameModel:SetIncomingParam(param)
  self.data.incomingParam = param
  self.itemdataTbl = {}
  for k, v in pairs(param.items or {}) do
    self.itemdataTbl[#self.itemdataTbl + 1] = v
  end
end

function LuckSquareGameModel:addItem(item)
  local bOwned = false
  for k, v in ipairs(self.itemdataTbl) do
    if v.id == item.id then
      v.num = v.num + item.num
      bOwned = true
      break
    end
  end
  if not bOwned then
    self.itemdataTbl[#self.itemdataTbl + 1] = item
    self.data.incomingParam.items[item.id] = item
  end
end

function LuckSquareGameModel:getItemDataTbl()
  return self.itemdataTbl
end

function LuckSquareGameModel:setCurLayer(layer)
  local data = self:GetIncomingParam()
  data.layer = layer
end

function LuckSquareGameModel:getCurLayer()
  local data = self:GetIncomingParam()
  return data.layer
end

function LuckSquareGameModel:getAllRandomItemData(curSelBoxIdx, pick_type, itemdata, nLayer)
  local randomData = {}
  local moneyItem = {id = 10052, num = 1}
  local bOwnedPrayItem = false
  local maxNum = 4
  math.randomseed(os.time())
  
  local function addEmpty(addItemdata)
    while true do
      local rdNum = math.random(maxNum)
      if not randomData[rdNum] then
        randomData[rdNum] = addItemdata
        break
      end
    end
  end
  
  if pick_type == 1 or pick_type == 4 then
    randomData[curSelBoxIdx] = moneyItem
  elseif pick_type == 2 then
    randomData[curSelBoxIdx] = itemdata
    if nLayer % 5 ~= 0 then
      addEmpty(moneyItem)
    end
  elseif pick_type == 3 then
    randomData[curSelBoxIdx] = itemdata
    if nLayer % 5 ~= 0 then
      addEmpty(moneyItem)
    end
    bOwnedPrayItem = true
  end
  while maxNum > table.num_pairs(randomData) do
    local randomItemdata = ns_luck_square_config.activity_rewards[math.random(#ns_luck_square_config.activity_rewards)]
    if self:IsNormalItem(randomItemdata.id) then
      addEmpty(randomItemdata)
    elseif self:IsBuffItem(randomItemdata.id) and not bOwnedPrayItem and nLayer % 5 ~= 0 then
      addEmpty(randomItemdata)
      bOwnedPrayItem = true
    end
  end
  return randomData
end

function LuckSquareGameModel:IsNormalItem(id)
  local notItemID = {
    10052,
    10053,
    10057
  }
  for _, value in ipairs(notItemID) do
    if id == value then
      return false
    end
  end
  return true
end

function LuckSquareGameModel:IsBuffItem(id)
  local buffID = self.define.buffID
  for _, value in ipairs(buffID) do
    if id == value then
      return true
    end
  end
  return false
end

function LuckSquareGameModel:addBuffID(buff_itemid)
  if buff_itemid and self.data.buff[buff_itemid] == nil then
    self.data.buff[buff_itemid] = buff_itemid
  end
end

function LuckSquareGameModel:removeBuffID(buff_itemid)
  if self.data.buff[buff_itemid] then
    self.data.buff[buff_itemid] = nil
  end
end

function LuckSquareGameModel:removeAllBuff()
  self.data.buff = {}
end

function LuckSquareGameModel:getBuff()
  return self.data.buff or {}
end

return LuckSquareGameModel
