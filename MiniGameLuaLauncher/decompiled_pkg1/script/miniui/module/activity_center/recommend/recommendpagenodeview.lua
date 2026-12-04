local RecommendPageNodeView = Class("RecommendPageNodeView", ClassList.activityMainPageNodeView)
local instance

function RecommendPageNodeView:GetInst()
  if instance == nil then
    instance = ClassList.RecommendPageNodeView.instance()
  end
  return instance
end

function RecommendPageNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.secondList = self.root:getChild("secondList")
  widgets.shareBtn = self.root:getChild("shareBtn")
  widgets.joinBtn = self.root:getChild("joinBtn")
  self.widgets = widgets
end

function RecommendPageNodeView:RenderSecondListItem(item, idx)
  local itemInfo = self.define.ShowBtnInfo[idx]
  local name = itemInfo.name[tostring(get_game_lang())]
  name = name or itemInfo.name["0"] or "no default name"
  local startTime = TimerApi.getLocalTime("%Y/%m/%d", itemInfo.start_time)
  local endTime = TimerApi.getLocalTime("%Y/%m/%d", itemInfo.finish_time)
  local timeStr = string.format("%s-%s", startTime, endTime)
  local upTimeTxt = item:getChild("upTimeTxt")
  local downTimeTxt = item:getChild("downTimeTxt")
  local upNameTxt = item:getChild("upNameTxt")
  local downNameTxt = item:getChild("downNameTxt")
  upNameTxt:setText(name)
  downNameTxt:setText(name)
  upTimeTxt:setText(timeStr)
  downTimeTxt:setText(timeStr)
end
