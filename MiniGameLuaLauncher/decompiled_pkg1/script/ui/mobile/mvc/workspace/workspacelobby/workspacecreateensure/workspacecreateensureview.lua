local WorkSpaceCreateEnsureView = Class("WorkSpaceCreateEnsureView", ClassList.UIBaseView)

function WorkSpaceCreateEnsureView:Create(param)
  return ClassList.WorkSpaceCreateEnsureView.new(param)
end

local function getName(subfix)
  local prefix = "WorkSpaceCreateEnsure"
  return prefix .. subfix
end

function WorkSpaceCreateEnsureView:Init(param)
  self.widget = {}
  self.widget.Tips1 = getglobal(getName("BodyTips1"))
  self.widget.Tips2 = getglobal(getName("BodyTips2"))
  self.widget.Tips3 = getglobal(getName("BodyTips3"))
  self.widget.Tips4 = getglobal(getName("BodyTips4"))
  self.widget.Tips2:Hide()
  self.widget.Tips3:Hide()
  self.widget.Tips4:Hide()
  local str = GetS(60110)
  self.widget.Tips1:SetText(str, 101, 116, 118)
end

function WorkSpaceCreateEnsureView:Refresh(param)
end
