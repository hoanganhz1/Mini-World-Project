local activityTreasureRemindView = Class("activityTreasureRemindView", ClassList.UIBaseView)

function activityTreasureRemindView:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureRemindView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close02 = self.root:getChild("btn_close02")
  widgets.tip_txt = self.root:getChild("tip_txt")
  widgets.btn_go = self.root:getChild("btn_go")
end

function activityTreasureRemindView:SetTipTxt(tipStr)
  self.widgets.tip_txt:setText(tipStr)
end
