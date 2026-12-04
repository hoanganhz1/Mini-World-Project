local activityCenterMainPageCtrl = Class("activityCenterMainPageCtrl", ClassList.UIBaseCtrl)

function activityCenterMainPageCtrl:Create(param)
  return ClassList[self.className].new(param)
end

function activityCenterMainPageCtrl:Init(param)
  self.super.Init(self, param)
  self.define.firstLable = {
    [2] = {
      name = GetS(55780),
      upImg = "ui://activity_center/img/ec_version_Unselected",
      standStr = "Recommend",
      downImg = "ui://activity_center/img/ec_version_selected",
      ctrl = ClassList.RecommendPageCtrl
    },
    [1] = {
      name = GetS(55782),
      upImg = "ui://activity_center/img/ec_daily_Unselected",
      standStr = "DailyActivity",
      downImg = "ui://activity_center/img/ec_daily_selected",
      ctrl = ClassList.DailPageNodeCtrl
    },
    [3] = {
      name = GetS(55781),
      upImg = "ui://activity_center/img/ec_calendar_Unselected",
      standStr = "Calendar",
      downImg = "ui://activity_center/img/ec_calendar_Selected",
      ctrl = ClassList.CalendarPageNodeCtrl
    }
  }
end

function activityCenterMainPageCtrl:Refresh()
  self.view.widgets.firstLableList:setNumItems(#self.define.firstLable)
  self.view.widgets.firstLableList:setSelectedIndex(0)
  self:ChangeSelectIndex(1)
  self:AdaptScreen()
end

function activityCenterMainPageCtrl:AdaptScreen()
  local screenEdgeOffset = UIFrameMgr:GetScreenEdge() or 0
  if 0 < screenEdgeOffset then
    self.view.widgets.firstLableList:setX(screenEdgeOffset)
    local fScale = UIFrameMgr:GetScreenScale()
    local width = GetScreenWidth() / fScale
    local btnWidth = self.view.widgets.closeBtn:getWidth()
    self.view.widgets.closeBtn:setX(width - screenEdgeOffset - btnWidth)
  end
end

function activityCenterMainPageCtrl:Start()
  self.model:OnStart()
  self.view:OnStart()
end

function activityCenterMainPageCtrl:OnShow()
  standReportEvent("21", "NEW_ACTIVITY_CENTER", "-", "view")
end

function activityCenterMainPageCtrl:onRemove()
  self.view:OnRemove()
  for i, v in ipairs(self.define.firstLable) do
    if v.ctrl then
      local ctrl = v.ctrl:GetInst()
      if ctrl.view then
        ctrl:onRemove(self.view.widgets.content)
      end
    end
  end
end

function activityCenterMainPageCtrl:RegisterUIEvents()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.closeBtn, UIEventType_Click, self.OnClickCloseBtn, self)
  MiniUIEventDispatcher:addEventListener(self.view.widgets.firstLableList, UIEventType_ClickItem, cc.handler(self, self.OnClickFirstLable))
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.firstLableList, "GList.itemRenderer", self.FirstLableRender, self)
end

function activityCenterMainPageCtrl:OnClickCloseBtn()
  if not IsUIFrameShown("NotFuncItemTips") then
    local miniUIManager = GetInst("MiniUIManager")
    miniUIManager:CloseUI("activityCenterMainPageAutoGen")
    standReportEvent("21", "NEW_ACTIVITY_CENTER", "Close", "click")
  end
end

function activityCenterMainPageCtrl:FirstLableRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderFirstLableItem(item, idx)
end

function activityCenterMainPageCtrl:OnClickFirstLable(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local list = tolua.cast(obj, "miniui.GList")
  local luaIdx = list:getChildIndex(item) + 1
  self:ChangeSelectIndex(luaIdx)
end

function activityCenterMainPageCtrl:ChangeSelectIndex(idx)
  self.view:SetBgUrl(nil)
  for i, v in ipairs(self.define.firstLable) do
    if v.ctrl then
      local ctrl = v.ctrl:GetInst()
      if idx == i then
        ctrl:ShowView(self.view.widgets.content)
        standReportEvent("21", "NEW_ACTIVITY_CENTER", v.standStr, "click")
      else
        ctrl:HideView()
      end
    end
  end
end
