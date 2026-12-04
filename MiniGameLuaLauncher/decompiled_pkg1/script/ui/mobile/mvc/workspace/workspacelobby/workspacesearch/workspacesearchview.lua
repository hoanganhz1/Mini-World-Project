local WorkSpaceSearchView = Class("WorkSpaceSearchView", ClassList.UIBaseView)

function WorkSpaceSearchView:Create(param)
  return ClassList.WorkSpaceSearchView.new(param)
end

local function getName(subfix)
  local prefix = "WorkSpaceSearch"
  return prefix .. subfix
end

function WorkSpaceSearchView:Init(param)
  self.widget = {}
  self.widget.SearchEdit = getglobal(getName("BodyEdit"))
end

function WorkSpaceSearchView:Refresh()
  self.widget.SearchEdit:SetText("")
end

function WorkSpaceSearchView:GetSearchEditContent()
  return self.widget.SearchEdit:GetText()
end
