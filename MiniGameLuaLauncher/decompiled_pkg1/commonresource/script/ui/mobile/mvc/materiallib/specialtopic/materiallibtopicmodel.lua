local MaterialLibTopicModel = Class("MaterialLibTopicModel", ClassList.UIBaseModel)

function MaterialLibTopicModel:Create(param)
  return ClassList.MaterialLibTopicModel.new(param)
end

function MaterialLibTopicModel:Init()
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

function MaterialLibTopicModel:SetTopicType(topictype)
  self.data.topictype = topictype
end

function MaterialLibTopicModel:GetTopicType()
  return self.data.topictype
end

function MaterialLibTopicModel:SetSelectTopicIdx(idx)
  self.data.selectTopicIdx = idx
end

function MaterialLibTopicModel:GetSelectTopicIdx()
  return self.data.selectTopicIdx
end

function MaterialLibTopicModel:GetRankAndSortIdx()
  return self.data.rankIdx
end

function MaterialLibTopicModel:SetRankAndSortIdx(rankIdx)
  self.data.rankIdx = rankIdx
end

function MaterialLibTopicModel:GetTopicDataByRankIdx(rankIdx)
  if not rankIdx then
    return self.data.topic[0] or {}
  end
  return self.data.topic[rankIdx - 1] or {}
end

function MaterialLibTopicModel:GetTopicData(isdetail)
  local datalist = self:GetTopicDataByRankIdx(self.data.rankIdx)
  if isdetail then
    local data = datalist[self:GetSelectTopicIdx()] or {}
    datalist = data.list or {}
  end
  return datalist
end
