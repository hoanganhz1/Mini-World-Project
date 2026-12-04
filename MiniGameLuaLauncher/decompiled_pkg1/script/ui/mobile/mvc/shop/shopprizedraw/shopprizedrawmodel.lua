local ShopPrizeDrawModel = Class("ShopPrizeDrawModel", ClassList.UIBaseModel)

function ShopPrizeDrawModel:Create(param)
  return ClassList.ShopPrizeDrawModel.new(param)
end

function ShopPrizeDrawModel:SetLeftTabBtSelected(selected)
  self.data.selected = selected
end

function ShopPrizeDrawModel:GetLeftTabBtSelected()
  return self.data.selected
end

function ShopPrizeDrawModel:GetSkinAngle()
  return self.data.skinAngle
end

function ShopPrizeDrawModel:SetSkinAngle(angle)
  self.data.skinAngle = angle
end

function ShopPrizeDrawModel:SetUserClipCount(count)
  self.data.clipCount = count
end

function ShopPrizeDrawModel:GetUserClipCount()
  return self.data.clipCount
end

function ShopPrizeDrawModel:GetSkinClipCost(id)
  return self.data._fragmentConfig[id].cost
end

function ShopPrizeDrawModel:GetItemId(id)
  return self.data._prizeDrawConfig.itemList[id].itemId
end

function ShopPrizeDrawModel:GetCurItemId(id)
  return self.data._prizeDrawConfig.itemList[self.data.selected].itemId
end

function ShopPrizeDrawModel:GetGoldCost(id)
  return self.data._prizeDrawConfig.cost[id].num
end

function ShopPrizeDrawModel:GetLeftTabItemId(id)
  local itemList = self.data._prizeDrawConfig.itemList
  for i = 1, #itemList do
    if id == itemList[i].Exhibition then
      return itemList[i].itemId
    end
  end
end

function ShopPrizeDrawModel:GetLeftTabItemByID(id)
  return self.data._leftTabItemConfig.itemList[id]
end

function ShopPrizeDrawModel:GetGroupByID(id)
  return self.data._groupItemConfig[id]
end

function ShopPrizeDrawModel:GetGroupCost(id)
  local group = self:GetGroupByID(id)
  if not group then
    return
  end
  local cost = 0
  local avatarList = _G.ItemUseSkinDef
  for i = 1, #group do
    if group[i] and group[i].itemId and group[i].num then
      local item = group[i]
      local partID = avatarList[group[i].itemId].ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes.ownedTime ~= -1 then
        local convertmap = self.data.convertMap[item.itemId .. "&" .. item.num]
        if convertmap then
          cost = cost + convertmap.cost
        end
      end
    end
  end
  return cost
end

function ShopPrizeDrawModel:GetGroupConvert(id)
  local group = self:GetGroupByID(id)
  if not group then
    return
  end
  local groupConvert = {}
  local avatarList = _G.ItemUseSkinDef
  for i = 1, #group do
    if group[i] and group[i].itemId and group[i].num then
      local item = group[i]
      local partID = avatarList[group[i].itemId].ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes.ownedTime ~= -1 then
        local convertmap = self.data.convertMap[item.itemId .. "&" .. item.num]
        groupConvert[item.itemId .. "&" .. item.num] = convertmap
      end
    end
  end
  return groupConvert
end

function ShopPrizeDrawModel:FragmentConfig()
  return self.data._fragmentConfig or {}
end

function ShopPrizeDrawModel:PrizeDrawConfig()
  return self.data._prizeDrawConfig or {}
end

function ShopPrizeDrawModel:LeftTabConfig()
  return self.data._leftTabItemConfig or {}
end

function ShopPrizeDrawModel:GroupConfig()
  return self.data._groupItemConfig or {}
end

function ShopPrizeDrawModel:InitGroupConfig()
  self.data._groupItemConfig = {}
  local config = self.data._groupItemConfig
  local itemList = self.data._prizeDrawConfig.itemList
  for k = 1, 3 do
    config[k] = {}
    for i = 1, #itemList do
      if k == itemList[i].groupId then
        table.insert(config[k], itemList[i])
      end
    end
  end
end

function ShopPrizeDrawModel:InitTabConfig()
  self.data._leftTabItemConfig = {}
  local config = self.data._leftTabItemConfig
  local itemList = self.data._prizeDrawConfig.itemList
  config.itemList = {}
  for k = 1, 3 do
    for i = 1, #itemList do
      if k == itemList[i].exhibition then
        table.insert(config.itemList, itemList[i])
      end
    end
  end
  if #config.itemList ~= 3 then
    for k = 1, 3 do
      table.insert(config.itemList, itemList[k])
    end
  end
end

function ShopPrizeDrawModel:OrangizeListData()
  self.data.listData = {}
  for i, item in ipairs(self.data._prizeDrawConfig.itemList) do
    self.data.listData[item.itemId .. "&" .. item.num] = item
  end
  for i, item in ipairs(self.data._fragmentConfig) do
    self.data.convertMap[item.itemId .. "&" .. item.count] = {
      show = true,
      cost = item.cost
    }
  end
end

function ShopPrizeDrawModel:AppendListData(data)
  if data == nil or data.itemId == nil or self.data.listData[data.itemId .. "&" .. data.itemNum] == nil then
    return
  end
  self.data.winnerDataNum = self.data.winnerDataNum + 1
  self.data.winnerList[self.data.winnerDataNum] = data
end

function ShopPrizeDrawModel:ClearWinnerList()
  self.data.curIndex = 1
  self.data.winnerList = {
    self.data.winnerList[5],
    self.data.winnerList[6],
    self.data.winnerList[7],
    self.data.winnerList[8]
  }
  self.data.winnerDataNum = #self.data.winnerList
end

function ShopPrizeDrawModel:WinnerListItemCount()
  return self.data.winnerDataNum
end

function ShopPrizeDrawModel:ListData(id)
  return self.data.listData
end

function ShopPrizeDrawModel:GetWinnerNameListRefreshTime()
  return self.data.refreshTime
end

function ShopPrizeDrawModel:SetWinnerNameListRefreshTime(time)
  self.data.refreshTime = time
end

function ShopPrizeDrawModel:GetLevelByItemId(id)
  if self.data.listData[id] == nil then
    return 3
  end
  return self.data.listData[id].level
end

function ShopPrizeDrawModel:SetIsPrizing(doing)
  self.data.doing = doing
end

function ShopPrizeDrawModel:GetIsPrizing(doing)
  return self.data.doing
end

function ShopPrizeDrawModel:GetNextWinnerListItem()
  local data = self.data.winnerList[curIndex]
  if data == nil then
    data = self.data.winnerList[1]
    curIndex = 1
  end
  curIndex = curIndex + 1
  return data
end

function ShopPrizeDrawModel:SetNextWinnerListItem(data)
  self.data.winnerList[curIndex] = data
end

function ShopPrizeDrawModel:GetCurWinnerListItemIndex()
  return self.data.cellIndex
end

function ShopPrizeDrawModel:SetCurWinnerListItemIndex(index)
  self.data.cellIndex = index
end

function ShopPrizeDrawModel:GetCurList()
  return self.data.listIds[2]
end

function ShopPrizeDrawModel:NextList()
  local v = self.data.listIds[1]
  self.data.listIds[1] = self.data.listIds[2]
  self.data.listIds[2] = v
  return self.data.listIds[2]
end

function ShopPrizeDrawModel:GetAheadPrizeWinnerListPos()
  return self.data.listPos[self.data.listIds[1]]
end

function ShopPrizeDrawModel:SetAheadPrizeWinnerListPos(pos)
  self.data.listPos[self.data.listIds[1]] = pos
end

function ShopPrizeDrawModel:GetBheadPrizeWinnerListPos()
  return self.data.listPos[self.data.listIds[2]]
end

function ShopPrizeDrawModel:SetBheadPrizeWinnerListPos(pos)
  self.data.listPos[self.data.listIds[2]] = pos
end

function ShopPrizeDrawModel:GetAheadPrizeWinnerList()
  return self.data.listIds[1]
end

function ShopPrizeDrawModel:GetBheadPrizeWinnerList()
  return self.data.listIds[2]
end

function ShopPrizeDrawModel:AppendUserPrizeList(data)
  if data == nil then
    return
  end
  self.data.userPrizeNum = self.data.userPrizeNum + 1
  self.data.userPrize[self.data.userPrizeNum] = data
end

function ShopPrizeDrawModel:HasUserPrizeData()
  return self.data.userPrizeNum > 0
end

function ShopPrizeDrawModel:GetUserPrizeList(data)
  if self.data.userPrizeNum <= 0 then
    return nil
  end
  local ret = self.data.userPrize[1]
  table.remove(self.data.userPrize, 1)
  self.data.userPrizeNum = self.data.userPrizeNum - 1
  return ret
end

function ShopPrizeDrawModel:GetUnlockDoing()
  return self.data.unlockDoing
end

function ShopPrizeDrawModel:SetUnlockDoing(doing)
  self.data.unlockDoing = doing
end

function ShopPrizeDrawModel:ShouldUpdateClipCount()
  return self.data.updateClip
end

function ShopPrizeDrawModel:SetUpdateClipCountChange(doing)
  self.data.updateClip = doing
end

function ShopPrizeDrawModel:GetConvert(id)
  return self.data.convertMap[id]
end

function ShopPrizeDrawModel:Init(param)
  self.data.listPos = {0, 0}
  self.data.refreshTime = 0
  self.data.doing = false
  self.data.unlockDoing = false
  self.data.unlockAvatar = false
  self.data._fragmentConfig = GetInst("ShopConfig"):GetCfgByKey("fragment")
  self.data._prizeDrawConfig = GetInst("ShopConfig"):GetCfgByKey("prizeDraw")
  self.data._leftTabItemConfig = {}
  self.data._groupItemConfig = {}
  self.data.curIndex = 1
  self.data.cellIndex = 0
  self.data.listIds = {1, 2}
  self.data.winnerList = {}
  self.data.winnerDataNum = 0
  self.data.userPrize = {}
  self.data.userPrizeNum = 0
  self.data.updateClip = false
  self.data.convertMap = {}
  self:OrangizeListData()
  self:InitTabConfig()
  self:InitGroupConfig()
end
