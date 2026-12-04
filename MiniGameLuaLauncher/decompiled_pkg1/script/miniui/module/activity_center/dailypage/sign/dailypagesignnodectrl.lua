local dailyPageSignNodeCtrl = Class("dailyPageSignNodeCtrl", ClassList.activityMainPageNodeCtrl)
local instance

function dailyPageSignNodeCtrl:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageSignNodeCtrl.instance()
  end
  return instance
end

function dailyPageSignNodeCtrl:CreateObj()
  self.packageName = "daily_check_in"
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in"
  })
  local dailyObject = UIPackage:createObject("activity_center_daily", "contentSign")
  dailyObject:setName("contentSign")
  local viewClass = ClassList.dailyPageSignNodeView:GetInst()
  local modelClass = ClassList.dailyPageSignNodeModel:GetInst()
  return dailyObject, viewClass, modelClass
end

function dailyPageSignNodeCtrl:AddClickEvent()
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local MiniUIComponents = GetInst("MiniUIComponents")
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnRuleY, UIEventType_Click, cc.handler(self, self.BtnRuleYClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnRule, UIEventType_Click, cc.handler(self, self.BtnRuleClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnHelpSure, UIEventType_Click, cc.handler(self, self.BtnHelpSureClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnSundaySign, UIEventType_Click, cc.handler(self, self.BtnSundaySignClick))
  MiniUIEventDispatcher:addEventListener(self.view.widgets.btnSundayReSign, UIEventType_Click, cc.handler(self, self.BtnSundayReSignClick))
  MiniUIComponents:setCallback(self.view.widgets.dayList, "GList.itemRenderer", cc.handler(self, self.DayListItemRenderer))
end

function dailyPageSignNodeCtrl:Refresh()
  self.view.widgets.typeCtrl:setSelectedIndex(1)
  local urlValue = "ui://daily_check_in/signLangImg/homeTitle/" .. get_game_lang()
  self.view.widgets.titleLoder:setURL(urlValue)
  self.view.widgets.dayList:setNumItems(6)
  self:RefreshSunDay()
  self.view.widgets.signText:setText(string.format(GetS(1000913), GetInst("activity_home_patDataMgr"):GetCardNum()))
  self.view.widgets.actTimeTxt:setText(GetS(1000916) .. GetInst("activity_home_patDataMgr"):GetTimeIntervalStr())
  self.view.widgets.signText:setVisible(false)
  self.view.widgets.signImg:setVisible(false)
  if get_game_env() ~= 11 or GetClientInfo():getApiId() ~= 999 then
    self.view.widgets.btnHelpSure:setVisible(false)
  end
  self.view:UpdateBg()
end

function dailyPageSignNodeCtrl:RefreshSunDay()
  local list = activity_home_patDataMgr:GetSignInList()
  print("refresh list is", list)
  local listData = list[7]
  local tex = MiniuiGetItemIconTexture(listData.showId)
  self.view.widgets.sundayIcon:setTexture(tex)
  self.view.widgets.sunDayNum:setText("*" .. listData.showNum)
  if listData.num == 1 then
    self.view.widgets.sunDayNum:setText("")
  end
  local n7Txt = self.view.root:getChildByPath("day7.n22.n1")
  n7Txt:setText(GetS(1000911))
  self.view.widgets.sundayText:setText(GetS(self.define.dayTxt[7]))
  local c1 = self.view.widgets.sundayBtnCtrl
  local iWeekDay = os.date("*t", GetInst("activity_home_patDataMgr"):getServerTime()).wday - 1
  if iWeekDay == 0 then
    iWeekDay = 7
  end
  if 7 < iWeekDay then
    if listData.sign_flag == 1 then
      c1:setSelectedIndex(1)
    else
      c1:setSelectedIndex(2)
    end
  elseif 7 == iWeekDay then
    if listData.sign_flag == 1 then
      c1:setSelectedIndex(1)
    else
      c1:setSelectedIndex(0)
    end
  else
    c1:setSelectedIndex(3)
  end
end

function dailyPageSignNodeCtrl:BtnRuleYClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in",
    "miniui/miniworld/c_daily_check_in"
  })
  GetInst("MiniUIManager"):OpenUI("activity_rules", "miniui/miniworld/daily_check_in", "activity_rulesAutoGen", {showInActivityFrame = true})
  GetInst("MiniUIManager"):PopupUI("activity_rulesAutoGen")
  self:StandbyRule()
end

function dailyPageSignNodeCtrl:BtnRuleClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in",
    "miniui/miniworld/c_daily_check_in"
  })
  GetInst("MiniUIManager"):OpenUI("activity_rules", "miniui/miniworld/daily_check_in", "activity_rulesAutoGen", {showInActivityFrame = true})
  GetInst("MiniUIManager"):PopupUI("activity_rulesAutoGen")
  self:StandbyRule()
end

function dailyPageSignNodeCtrl:BtnHelpSureClick()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("activity_help", "miniui/miniworld/daily_check_in", "activity_home_helpAutoGen")
end

function dailyPageSignNodeCtrl:BtnSundaySignClick()
  local day = 7
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Signinclick", "click", {standby1 = standby, standby2 = day})
  activity_home_patService:GetInst():DailysignReq(day, function(ret)
    self:handleSignrep(ret)
  end)
end

function dailyPageSignNodeCtrl:handleSignrep(rec)
  print("activity_home_patCtrl:handleSignrep get rec is ", rec)
  if rec and rec.ret == 0 then
    rec.showInActivityFrame = true
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_daily_check_in"
    })
    GetInst("MiniUIManager"):OpenUI("activity_reward", "miniui/miniworld/daily_check_in", "activity_rewardAutoGen", rec)
    GetInst("MiniUIManager"):PopupUI("activity_rewardAutoGen")
  end
end

function dailyPageSignNodeCtrl:BtnSundayReSignClick()
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqianbutton", "click", {standby1 = standby, standby2 = 7})
  self:openReVisitByIdx(7)
end

function dailyPageSignNodeCtrl:openReVisitByIdx(idx)
  local cardNum = GetInst("activity_home_patDataMgr"):GetCardNum()
  if cardNum <= 0 then
    ShowGameTips(GetS(1000927))
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/daily_check_in",
      "miniui/miniworld/c_daily_check_in"
    })
    GetInst("MiniUIManager"):OpenUI("activity_revisit", "miniui/miniworld/daily_check_in", "activity_revisitAutoGen", {day = idx, showInActivityFrame = true})
    GetInst("MiniUIManager"):PopupUI("activity_revisitAutoGen")
  end
end

function dailyPageSignNodeCtrl:DayListClickItemBtn(obj, context, day)
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Signinclick", "click", {standby1 = standby, standby2 = day})
  activity_home_patService:GetInst():DailysignReq(day, function(ret)
    self:handleSignrep(ret)
  end)
end

function dailyPageSignNodeCtrl:DayListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local list = activity_home_patDataMgr:GetSignInList()
  self.view:DayListItemRender(item, list, idx)
end

function dailyPageSignNodeCtrl:StandbyRule()
  local reportInfo = {act_id = 1}
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "RuleButton", "click", reportInfo)
end
