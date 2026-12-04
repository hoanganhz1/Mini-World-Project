local ShareArchiveTopicModel = Class("ShareArchiveTopicModel", ClassList.UIBaseModel)

function ShareArchiveTopicModel:Create(param)
  return ClassList.ShareArchiveTopicModel.new(param)
end

function ShareArchiveTopicModel:Init()
  self.data.topicList = ns_version.active_hottopic
end

function ShareArchiveTopicModel:Refresh()
  local param = self:GetIncomingParam() or {}
  self.data.topicList = param.topicList or {}
  if #self.data.topicList == 0 then
    self.data.topicList = ns_version.active_hottopic or {}
  end
end

function ShareArchiveTopicModel:GetTopicList()
  return self.data.topicList
end

function ShareArchiveTopicModel:GetTopicInfo(id)
  for i = 1, #self.data.topicList do
    local info = self.data.topicList[i]
    if info.id == id then
      return info
    end
  end
  return nil
end
