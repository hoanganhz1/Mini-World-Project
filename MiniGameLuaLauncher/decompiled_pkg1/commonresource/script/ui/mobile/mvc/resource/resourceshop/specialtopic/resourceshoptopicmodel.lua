local ResourceShopTopicModel = Class("ResourceShopTopicModel", ClassList.UIBaseModel)

function ResourceShopTopicModel:Create(param)
  return ClassList.ResourceShopTopicModel.new(param)
end

function ResourceShopTopicModel:Init()
  self.data.topictype = 0
  self.data.selectTopicIdx = 1
  self.data.rankIdx = 1
  self.data.topic = {}
  if GetInst("ResourceService"):GetData("shop", "topic").topic then
    local topic = GetInst("ResourceService"):GetData("shop", "topic").topic
    self.data.topic[0] = topic
    for _, v in ipairs(topic) do
      local type = v.type
      if 0 >= v.type then
        type = 1
      end
      if not self.data.topic[type] then
        self.data.topic[type] = {}
      end
      table.insert(self.data.topic[type], v)
    end
  end
end

function ResourceShopTopicModel:SetTopicType(topictype)
  self.data.topictype = topictype
end

function ResourceShopTopicModel:GetTopicType()
  return self.data.topictype
end

function ResourceShopTopicModel:SetSelectTopicIdx(idx)
  self.data.selectTopicIdx = idx
end

function ResourceShopTopicModel:GetSelectTopicIdx()
  return self.data.selectTopicIdx
end

function ResourceShopTopicModel:GetRankAndSortIdx()
  return self.data.rankIdx
end

function ResourceShopTopicModel:SetRankAndSortIdx(rankIdx)
  self.data.rankIdx = rankIdx
end

function ResourceShopTopicModel:GetTopicDataByRankIdx(rankIdx)
  if not rankIdx then
    return self.data.topic[0] or {}
  end
  return self.data.topic[rankIdx - 1] or {}
end

function ResourceShopTopicModel:GetTopicData(isdetail)
  local datalist = self:GetTopicDataByRankIdx(self.data.rankIdx)
  if isdetail then
    local data = datalist[self:GetSelectTopicIdx()] or {}
    datalist = data.list or {}
  end
  return datalist
end
