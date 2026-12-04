local WorkSpaceLobbyModel = Class("WorkSpaceLobbyModel", ClassList.UIBaseModel)

function WorkSpaceLobbyModel:Create(param)
  return ClassList.WorkSpaceLobbyModel.new(param)
end

function WorkSpaceLobbyModel:Init()
  self.data.query_page_size = 6
  self.data.query_finished = false
  self.data.query_cache_data = {}
end

function WorkSpaceLobbyModel:Refresh()
  self:ResetQueryState()
end

function WorkSpaceLobbyModel:ResetQueryState()
  self.data.query_page_size = 6
  self.data.query_finished = false
  self.data.query_cache_data = {}
end

function WorkSpaceLobbyModel:IsQueryfinished()
  return self.data.query_finished
end

function WorkSpaceLobbyModel:SetQueryfinished(b)
  self.data.query_finished = b
end

function WorkSpaceLobbyModel:GetQueryPageSize()
  return self.data.query_page_size
end

function WorkSpaceLobbyModel:GetQueryCacheData()
  return self.data.query_cache_data
end

function WorkSpaceLobbyModel:ExitWorkSpace()
  local index = 1
  if self.data.incomingParam.nEntryType == 2 then
    self.data.incomingParam.nEntryType = 5
  end
end
