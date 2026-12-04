local RecommendPageCtrl = Class("RecommendPageCtrl", ClassList.activityMainPageNodeCtrl)
local packageName = "activity_center_recommend"
local instance

function RecommendPageCtrl:GetInst()
  if instance == nil then
    instance = ClassList.RecommendPageCtrl.instance()
  end
  return instance
end

function RecommendPageCtrl:CreateObj()
  self.packageName = packageName
  local MiniUIManager = GetInst("MiniUIManager")
  MiniUIManager:AddPackage({
    MiniUIManager:GetPagePathByName(packageName)
  })
  local dailyObject = UIPackage:createObject(packageName, "recommendView")
  dailyObject:setName("recommendPage")
  local viewClass = ClassList.RecommendPageNodeView:GetInst()
  local modelClass = ClassList.RecommendPageNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function RecommendPageCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.secondList, UIEventType_ClickItem, cc.handler(self, self.OnClickSecondList))
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.shareBtn, UIEventType_Click, self.OnCilckShareBtn, self)
  MiniUIEventDispatcher:addEventListenerWithCaller(self.view.widgets.joinBtn, UIEventType_Click, self.OnClickJoinBtn, self)
  MiniUIComponents:setCallbackWithCaller(self.view.widgets.secondList, "GList.itemRenderer", self.SecondListRender, self)
end

function RecommendPageCtrl:Refresh()
  self.view.widgets.secondList:setNumItems(#self.define.ShowBtnInfo)
  self.view.widgets.secondList:setSelectedIndex(0)
  self:ChangeSelectIndex(1)
  self:AdaptScreen()
end

function RecommendPageCtrl:AdaptScreen()
  local screenEdgeOffset = UIFrameMgr:GetScreenEdge() or 0
  if 0 < screenEdgeOffset then
    local fScale = UIFrameMgr:GetScreenScale()
    local width = GetScreenWidth() / fScale
    local offset = GetInst("MiniUIManager"):GetCtrl("activityCenterMainPage").view.widgets.content:getX()
    width = width - offset
    local btnWidth = self.view.widgets.joinBtn:getWidth()
    self.view.widgets.joinBtn:setX(width - btnWidth - screenEdgeOffset)
  end
end

function RecommendPageCtrl:OnClickSecondList(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local list = tolua.cast(obj, "miniui.GList")
  local luaIdx = list:getChildIndex(item) + 1
  self:ChangeSelectIndex(luaIdx)
  self:ReportClickSecondList(luaIdx)
end

function RecommendPageCtrl:SecondListRender(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GComponent")
  self.view:RenderSecondListItem(item, idx)
end

function RecommendPageCtrl:OnCilckShareBtn()
  MiniLog("\231\130\185\229\135\187\228\186\134\229\136\134\228\186\171\230\140\137\233\146\174")
  self.currentIndex = self.currentIndex or 1
  self:ReportClickShare()
end

function RecommendPageCtrl:OnClickJoinBtn()
  self.currentIndex = self.currentIndex or 1
  self:ReportClickJoin()
  local info = self.define.ShowBtnInfo[self.currentIndex]
  local clickFunc = g_jump_ui_switch[tonumber(info.click)]
  if clickFunc then
    clickFunc(info.click_param)
    local miniUIManager = GetInst("MiniUIManager")
    miniUIManager:CloseUI("activityCenterMainPageAutoGen")
  end
end

function RecommendPageCtrl:ChangeSelectIndex(idx)
  self.currentIndex = idx
  local miniUIManager = GetInst("MiniUIManager")
  local mainView = miniUIManager:GetUI("activityCenterMainPageAutoGen").ctrl.view
  local info = self.define.ShowBtnInfo[idx]
  if not info then
    mainView:SetBgUrl(nil)
    self.view.widgets.joinBtn:setVisible(false)
    self.view.widgets.shareBtn:setVisible(false)
    return
  end
  if not info.click or info.click == "" then
    self.view.widgets.joinBtn:setVisible(false)
  else
    self.view.widgets.joinBtn:setVisible(true)
  end
  if info.share == "1" then
    self.view.widgets.shareBtn:setVisible(true)
  else
    self.view.widgets.shareBtn:setVisible(false)
  end
  if not info.url then
    mainView:SetBgUrl(nil)
    return
  end
  if not info.url[tostring(get_game_lang())] and info.url["0"] then
    mainView:SetBgUrl(info.url["0"])
    return
  end
  mainView:SetBgUrl(info.url[tostring(get_game_lang())])
end

function RecommendPageCtrl:ReportClickSecondList(luaIdx)
  local info = self.define.ShowBtnInfo[luaIdx]
  local reportInfo = {
    act_id = info.id,
    slot = luaIdx
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_REC", "Activity", "click", reportInfo)
end

function RecommendPageCtrl:ReportClickJoin()
  local luaIdx = self.currentIndex
  local info = self.define.ShowBtnInfo[luaIdx]
  local reportInfo = {
    act_id = info.id,
    slot = luaIdx
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_REC", "JoinActivity", "click", reportInfo)
end

function RecommendPageCtrl:ReportClickShare()
  local luaIdx = self.currentIndex
  local info = self.define.ShowBtnInfo[luaIdx]
  local reportInfo = {
    act_id = info.id,
    slot = luaIdx
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_REC", "Share", "click", reportInfo)
end
