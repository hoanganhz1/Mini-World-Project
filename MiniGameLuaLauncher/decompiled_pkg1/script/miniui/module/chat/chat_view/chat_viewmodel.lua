local chat_viewModel = Class("chat_viewModel", ClassList.UIBaseModel)

function chat_viewModel:Create(param)
  return ClassList.chat_viewModel.new(param)
end

function chat_viewModel:Init(param)
  self.super:Init(param)
  self.tblFriends = {}
end

function chat_viewModel:ClearTblFriends()
  self.tblFriends = {}
end

function chat_viewModel:GetTblFriends()
  return self.tblFriends
end
