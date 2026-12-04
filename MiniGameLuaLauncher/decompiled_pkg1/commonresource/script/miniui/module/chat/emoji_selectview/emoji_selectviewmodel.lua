local emoji_SelectViewModel = Class("emoji_SelectViewModel", ClassList.UIBaseModel)

function emoji_SelectViewModel:Create(param)
  return ClassList.emoji_SelectViewModel.new(param)
end

function emoji_SelectViewModel:Init(param)
  self.super:Init(param)
end
