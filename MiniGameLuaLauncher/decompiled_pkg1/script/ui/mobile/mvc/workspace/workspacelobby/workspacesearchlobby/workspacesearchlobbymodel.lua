local WorkSpaceSearchLobbyModel = Class("WorkSpaceSearchLobbyModel", ClassList.UIBaseModel)

function WorkSpaceSearchLobbyModel:Create(param)
  return ClassList.WorkSpaceSearchLobbyModel.new(param)
end

function WorkSpaceSearchLobbyModel:Init(param)
  self.data.query_page_size = 8
  self.data.query_finished = false
  self.data.query_cache_data = {}
end

function WorkSpaceSearchLobbyModel:SetIncomingParam(param)
  param = param or {}
  self.super.SetIncomingParam(self, param)
end

function WorkSpaceSearchLobbyModel:Refresh()
  self:ResetQueryState()
end

function WorkSpaceSearchLobbyModel:ResetQueryState()
  self.data.query_page_size = 8
  self.data.query_finished = false
  self.data.query_cache_data = {}
end

function WorkSpaceSearchLobbyModel:IsQueryfinished()
  return self.data.query_finished
end

function WorkSpaceSearchLobbyModel:SetQueryfinished(b)
  self.data.query_finished = b
end

function WorkSpaceSearchLobbyModel:GetQueryPageSize()
  return self.data.query_page_size
end

function WorkSpaceSearchLobbyModel:GetQueryCacheData()
  return self.data.query_cache_data
end
