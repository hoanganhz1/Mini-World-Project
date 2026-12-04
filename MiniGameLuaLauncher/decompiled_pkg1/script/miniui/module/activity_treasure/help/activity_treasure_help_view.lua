local activityTreasureHelpView = Class("activityTreasureHelpView", ClassList.UIBaseView)

function activityTreasureHelpView:Create(param)
  return ClassList[self.className].new(param)
end

function activityTreasureHelpView:GetHandleNodes()
  self.widgets = {}
  local widgets = self.widgets
  widgets.btn_close02 = self.root:getChild("btn_close02")
  widgets.tip_txt = self.root:getChild("tip_txt")
end

function activityTreasureHelpView:SetTipTxt(tipStr)
  self.widgets.tip_txt:setText(tipStr)
end
