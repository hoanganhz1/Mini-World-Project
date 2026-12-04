local DailPageNodeCtrl = Class("DailPageNodeCtrl", ClassList.activityMainPageNodeCtrl)
local instance

function DailPageNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.DailPageNodeCtrl.instance()
  end
  return instance
end

function DailPageNodeCtrl:CreateObj()
  self.packageName = "activity_center_daily"
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/activity_center_daily"
  })
  local dailyObject = UIPackage:createObject("activity_center_daily", "dailyView")
  dailyObject:setName("dailyPage")
  local viewClass = ClassList.DailPageNodeView:GetInst()
  local modelClass = ClassList.DailyPageNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function DailPageNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.secondList, UIEventType_ClickItem, cc.handler(self, self.OnClickSecondList))
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.secondList, "GList.itemRenderer", self.SecondListRender, self)
end

function DailPageNodeCtrl:Refresh()
  self.model:Refresh()
  self.view.widgets.secondList:setNumItems(#self.define.pageInfo)
  self.view.widgets.secondList:setSelectedIndex(0)
  self:ChangeSelectIndex(1)
end

function DailPageNodeCtrl:OnClickSecondList(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local list = tolua.cast(obj, "miniui.GList")
  local luaIdx = list:getChildIndex(item) + 1
  self:ChangeSelectIndex(luaIdx)
  self:standReportClickList(luaIdx)
end

function DailPageNodeCtrl:SecondListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderSecondListItem(item, idx)
end

function DailPageNodeCtrl:ChangeSelectIndex(idx)
  for i, v in ipairs(self.define.pageInfo) do
    if v.pageCtrl then
      local ctrl = v.pageCtrl:GetInst()
      if i == idx then
        ctrl:ShowView(self.view.widgets.content)
      else
        ctrl:HideView()
      end
    end
  end
end

function DailPageNodeCtrl:onRemove()
  self.super.onRemove(self)
  for i, v in ipairs(self.define.pageInfo) do
    if v.pageCtrl then
      local ctrl = v.pageCtrl:GetInst()
      if ctrl.view then
        ctrl:onRemove()
      end
    end
  end
end

function DailPageNodeCtrl:standReportClickList(idx)
  local info = self.define.pageInfo[idx]
  local reportInfo = {
    act_id = info.standId,
    slot = idx
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAI", "Activity", "click", reportInfo)
end
