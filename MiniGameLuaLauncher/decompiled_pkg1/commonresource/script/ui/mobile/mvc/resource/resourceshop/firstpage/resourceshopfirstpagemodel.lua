local ResourceShopFirstPageModel = Class("ResourceShopFirstPageModel", ClassList.UIBaseModel)

function ResourceShopFirstPageModel:Create(param)
  return ClassList.ResourceShopFirstPageModel.new(param)
end

function ResourceShopFirstPageModel:Init()
  self.data.curPicIndex = 0
  self.data.choiceList = {}
  self.data.officialGoodsList = {}
  self.data.playerGoodsList = {}
  self.data.curChoiceList = {}
  self.data.curOfficialListIndex = 1
  self.data.curPlayerListIndex = 1
end

function ResourceShopFirstPageModel:GetTopicConfig()
  local config = {}
  config = GetInst("ResourceService"):GetData("shop", "topic")
  return config
end

function ResourceShopFirstPageModel:GetPicParam(nType, index)
  local config = self:GetTopicConfig()
  if nType == 1 then
    if config and config.first_page and config.first_page.loop and config.first_page.loop[index] then
      return config.first_page.loop[index]
    end
  elseif config and config.first_page and config.first_page.static and config.first_page.static[index] then
    return config.first_page.static[index]
  end
  return nil
end

function ResourceShopFirstPageModel:GetLoopPicCount()
  local config = self:GetTopicConfig()
  if config and config.first_page and config.first_page.loop then
    return #config.first_page.loop
  end
  return 0
end

function ResourceShopFirstPageModel:GetCurPicIndex()
  return self.data.curPicIndex
end

function ResourceShopFirstPageModel:SetCurPicIndex(curPicIndex)
  if curPicIndex then
    self.data.curPicIndex = curPicIndex
  end
end

function ResourceShopFirstPageModel:SetChoiceList(choiceList)
  self.data.choiceList = choiceList
  local validOfficial = {}
  local validplayer = {}
  for i = 1, #choiceList do
    for j = 1, #self.data.officialGoodsList do
      local officialGoods = self.data.officialGoodsList[j]
      if officialGoods == choiceList[i] then
        table.insert(validOfficial, officialGoods)
        break
      end
    end
    for k = 1, #self.data.playerGoodsList do
      local playerGoods = self.data.playerGoodsList[k]
      if playerGoods == choiceList[i] then
        table.insert(validplayer, playerGoods)
        break
      end
    end
  end
  self.data.officialGoodsList = {}
  self.data.playerGoodsList = {}
  self.data.officialGoodsList = validOfficial
  self.data.playerGoodsList = validplayer
  self.data.curChoiceList = {}
end

function ResourceShopFirstPageModel:GetChoiceList()
  return self.data.choiceList
end

function ResourceShopFirstPageModel:GetOfficialGoodsList()
  return self.data.officialGoodsList
end

function ResourceShopFirstPageModel:GetPlayerGoodsList()
  return self.data.playerGoodsList
end

function ResourceShopFirstPageModel:GetNextBatchChoiceList()
  local count = self.define.choiceItemCount
  local officialTotalCount = #self.data.officialGoodsList
  local playerTotalCount = #self.data.playerGoodsList
  local sum = playerTotalCount + officialTotalCount
  if count >= sum then
    self.data.curChoiceList = nil
    self.data.curChoiceList = {}
    self.data.curChoiceList = self.data.choiceList
  else
    self:getRequestShopID(self.data.officialGoodsList, self.data.playerGoodsList)
  end
  return self.data.curChoiceList
end

function ResourceShopFirstPageModel:getRequestShopID(officialGoodsList, playerGoodsList)
  local officialIndex = self.data.curOfficialListIndex
  local playerIndex = self.data.curPlayerListIndex
  self.data.curChoiceList = {}
  local officialCount = #officialGoodsList
  local playerCount = #playerGoodsList
  local officialConfigCount = show_resourcefirstpage_officialNum()
  if officialCount < officialConfigCount then
    officialConfigCount = officialCount
  end
  local officialIndexTab = self:GetRandomCount(1, self.define.choiceItemCount, officialConfigCount)
  for i = 1, self.define.choiceItemCount do
    local isOfficial = false
    for j = 1, officialConfigCount do
      if i == officialIndexTab[j] then
        officialIndex = (officialIndex - 1) % officialCount + 1
        table.insert(self.data.curChoiceList, i, officialGoodsList[officialIndex])
        officialIndex = officialIndex + 1
        isOfficial = true
      end
    end
    if isOfficial == false then
      playerIndex = (playerIndex - 1) % playerCount + 1
      table.insert(self.data.curChoiceList, i, playerGoodsList[playerIndex])
      playerIndex = playerIndex + 1
    end
  end
  self.data.curOfficialListIndex = officialIndex
  self.data.curPlayerListIndex = playerIndex
  return self.data.curChoiceList
end

function ResourceShopFirstPageModel:GetRandomCount(m, n, count)
  local randomTable = {}
  if count > n - m + 1 then
    return randomTable
  end
  local tempTable = {}
  math.randomseed(os.time())
  while 0 < count do
    local x = math.random(m, n)
    if not tempTable[x] then
      randomTable[#randomTable + 1] = x
      tempTable[x] = 1
      count = count - 1
    end
  end
  return randomTable
end

function ResourceShopFirstPageModel:GetCurChoiceList()
  return self.data.curChoiceList
end

function ResourceShopFirstPageModel:GetGoodsIDByIndex(itemIndex)
  if self.data.choiceList[itemIndex] then
    local whole_id = self.data.curChoiceList[itemIndex] or 0
    return whole_id
  end
end

function ResourceShopFirstPageModel:GetIndexByGoodsID(goodsId)
  for i = 1, #self.data.curChoiceList do
    if self.data.curChoiceList[i] == goodsId then
      return i
    end
  end
  return 0
end

function ResourceShopFirstPageModel:DeleteGoodsById(goodsId)
  if goodsId then
    for i = 1, #self.data.choiceList do
      if self.data.choiceList[i] == goodsId then
        table.remove(self.data.choiceList, i)
      end
    end
    for i = 1, #self.data.curChoiceList do
      if self.data.curChoiceList[i] == goodsId then
        table.remove(self.data.curChoiceList, i)
      end
    end
  end
end
