local shortcut_SelectViewModel = Class("shortcut_SelectViewModel", ClassList.UIBaseModel)

function shortcut_SelectViewModel:Create(param)
  return ClassList.shortcut_SelectViewModel.new(param)
end

function shortcut_SelectViewModel:Init(param)
  self.super:Init(param)
end

function shortcut_SelectViewModel:GetListConfig()
  local list = {
    15271,
    15272,
    15273,
    15274,
    15275,
    15276,
    15277,
    15278,
    15279,
    15282
  }
  return list
end
