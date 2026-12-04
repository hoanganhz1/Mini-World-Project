local MiniUIChannelBindModel = Class("MiniUIChannelBindModel")

function MiniUIChannelBindModel:init(param)
  self.data = {}
  self.data.curSelIndex = param.selIndex or 1
  self.data.uinList = param.uinList or {}
  self:setCurrentUinData(self.data.curSelIndex)
end

function MiniUIChannelBindModel:setCurrentUinData(idx)
  self.data.curSelIndex = idx or 1
  if self.data.curSelIndex > 0 then
    self.data.currentUinData = self.data.uinList[self.data.curSelIndex] or {}
  end
end

function MiniUIChannelBindModel:getCurrentUinData()
  return self.data.currentUinData
end

function MiniUIChannelBindModel:setUinList(list)
  self.data.uinList = list or {}
end

function MiniUIChannelBindModel:getUinList()
  return self.data.uinList
end

function MiniUIChannelBindModel:getCurSelIndex()
  return self.data.curSelIndex
end
