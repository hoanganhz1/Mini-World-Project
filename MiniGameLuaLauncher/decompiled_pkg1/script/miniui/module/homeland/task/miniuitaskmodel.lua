local MiniUITaskModel = Class("MiniUITaskModel")

function MiniUITaskModel:init(param)
  self.data = {}
  self.data.listData = {}
  self:setIncomingParam(param)
end

function MiniUITaskModel:setIncomingParam(param)
  self.data.incomingParam = param
end

function MiniUITaskModel:getIncomingParam()
  return self.data.incomingParam
end

function MiniUITaskModel:setListData(data)
  self.data.listData = data
end

function MiniUITaskModel:getListData()
  return self.data.listData
end
