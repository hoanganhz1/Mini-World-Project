local DailPageNodeView = Class("DailPageNodeView", ClassList.activityMainPageNodeView)
local instance

function DailPageNodeView:GetInst()
  if instance == nil then
    instance = ClassList.DailPageNodeView.instance()
  end
  return instance
end

function DailPageNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.secondList = self.root:getChild("secondList")
  widgets.content = self.root:getChild("content")
  self.widgets = widgets
end

function DailPageNodeView:RenderSecondListItem(item, idx)
  local itemInfo = self.define.pageInfo[idx]
  local name = GetS(itemInfo.StringId)
  local upTxt = item:getChild("upTxt")
  local downTxt = item:getChild("downTxt")
  upTxt:setText(name)
  downTxt:setText(name)
end
