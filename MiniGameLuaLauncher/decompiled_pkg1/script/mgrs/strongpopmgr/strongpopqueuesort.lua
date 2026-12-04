local strongPopQueueSort = Class("strongPopQueueSort")

function strongPopQueueSort:Invoke(DealDate, sortType)
  MiniLog("before save ret is", #DealDate)
  self.popQueue = DealDate or {}
  self:Sort()
  self:SetMaxPopNum(sortType)
  self:SaveRet(DealDate)
  MiniLog("after save ret is", #DealDate)
  strongPopQueueMgr:OnSortComplete(sortType)
end

function strongPopQueueSort:PrintSortInfo(sortParam)
  for index, value in ipairs(sortParam) do
    MiniLog("sortBefore value is", value.cfg.id)
  end
end

function strongPopQueueSort:Sort()
  if #self.popQueue <= 1 then
    return
  end
  table.sort(self.popQueue, function(queueMsgA, queueMsgB)
    if queueMsgA.index ~= queueMsgB.index then
      return queueMsgA.index < queueMsgB.index
    end
    if queueMsgA.popType ~= queueMsgB.popType then
      return queueMsgA.popType < queueMsgB.popType
    end
    return queueMsgA.cfg.id > queueMsgB.cfg.id
  end)
  MiniLog("strongPopQueueSort:Sort data is", #self.popQueue)
  self:PrintSortInfo(self.popQueue)
end

function strongPopQueueSort:SetMaxPopNum(sortType)
  if sortType == strongPopQueueCfg.sortType_AllData then
    local retTable = {}
    for i = 1, strongPopQueueCfg.maxPopNum do
      table.insert(retTable, self.popQueue[i])
    end
    self.popQueue = retTable
  end
end

function strongPopQueueSort:SaveRet(retTable)
  local maxLength = math.max(#self.popQueue, #retTable)
  for i = 1, maxLength do
    retTable[i] = self.popQueue[i]
  end
end

if not _G.strongPopQueueSort then
  _G.strongPopQueueSort = strongPopQueueSort.new()
end
