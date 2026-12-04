local dailyPageSignNodeView = Class("dailyPageSignNodeView", ClassList.activityMainPageNodeView)
local instance

function dailyPageSignNodeView:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageSignNodeView.instance()
  end
  return instance
end

function dailyPageSignNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.typeCtrl = self.root:getController("m1_typeCtrl")
  widgets.mask = self.root:getChild("n0")
  widgets.boaed_front_page = self.root:getChild("m1_boaed_front_page")
  widgets.board_activity_background = self.root:getChild("m1_board_activity_background")
  widgets.btnRuleY = self.root:getChild("btnRuleY")
  widgets.btnRule = self.root:getChild("btnRule")
  widgets.signText = self.root:getChild("m1_SignText")
  widgets.signImg = self.root:getChild("n37")
  widgets.actTimeTxt = self.root:getChild("m2_ActTimeTxt")
  widgets.sundayBtnCtrl = self.root:getChild("day7"):getController("m1_sundayBtnCtrl")
  widgets.btnSundaySign = self.root:getChildByPath("day7.m2_btnSundaySign")
  widgets.day7N3 = self.root:getChildByPath("day7.n3")
  widgets.btnSundayReSign = self.root:getChildByPath("day7.m2_btnSundayReSign")
  widgets.sundayIcon = self.root:getChildByPath("day7.m2_SundayIcon")
  widgets.sundayText = self.root:getChildByPath("day7.m2_SundayText")
  widgets.sunDayNum = self.root:getChildByPath("day7.m2_SunDayNum")
  widgets.dayList = self.root:getChild("dayList")
  widgets.group = self.root:getChild("m1_group")
  widgets.titleLoder = self.root:getChild("title_loder")
  widgets.btnHelpSure = self.root:getChild("btn_help_sure")
  self.widgets = widgets
end

function dailyPageSignNodeView:UpdateBg()
  self.widgets.board_activity_background:setURL("ui/mobile/texture0/bigtex/board_activity_background.png")
  if self.widgets.boaed_front_page then
    self.widgets.boaed_front_page:setURL("ui/mobile/texture0/bigtex/boaed_front_page.png")
  end
end

function dailyPageSignNodeView:DayListItemRender(item, list, idx)
  local listData = list[idx + 1]
  local c1 = item:getController("c1")
  local icon = item:getChild("n5")
  local signbtn = item:getChild("n2")
  local resignbtn = item:getChild("n3")
  local n7Txt = item:getChildByPath("n7.n1")
  n7Txt:setText(GetS(1000911))
  local tex = MiniuiGetItemIconTexture(listData.showId)
  icon:setTexture(tex)
  local num = item:getChild("n6")
  num:setText("*" .. listData.showNum)
  if listData.num == 1 then
    num:setText("")
  end
  local dayText = item:getChild("n4")
  dayText:setText(GetS(self.define.dayTxt[idx + 1]))
  local iWeekDay = os.date("*t", GetInst("activity_home_patDataMgr"):getServerTime()).wday - 1
  print("iWeekDay is ", iWeekDay)
  if iWeekDay == 0 then
    iWeekDay = 7
  end
  if iWeekDay > idx + 1 then
    if listData.sign_flag == 1 then
      c1:setSelectedIndex(0)
    else
      c1:setSelectedIndex(2)
    end
  elseif idx + 1 == iWeekDay then
    if listData.sign_flag == 1 then
      c1:setSelectedIndex(0)
    else
      c1:setSelectedIndex(1)
    end
  else
    c1:setSelectedIndex(3)
  end
  if not signbtn:getCustomData() then
    GetInst("MiniUIEventDispatcher"):addEventListener(signbtn, UIEventType_Click, function(obj, context)
      local idx = obj:getCustomData()
      self:DayListClickItemBtn(obj, context, idx)
      self:StandbyReportSign(idx)
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(resignbtn, UIEventType_Click, function(obj, context)
      local idx = obj:getCustomData()
      self:DayListClickResignbtn(obj, context, idx)
      self:StandbyReportSign(idx)
    end)
  end
  signbtn:setCustomData(idx + 1)
  resignbtn:setCustomData(idx + 1)
end

function dailyPageSignNodeView:DayListClickItemBtn(obj, context, day)
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Signinclick", "click", {standby1 = standby, standby2 = day})
  activity_home_patService:GetInst():DailysignReq(day, function(ret)
    local dailyCtrl = ClassList.dailyPageSignNodeCtrl:GetInst()
    dailyCtrl:handleSignrep(ret)
  end)
end

function dailyPageSignNodeView:DayListClickResignbtn(obj, context, day)
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqianbutton", "click", {standby1 = standby, standby2 = day})
  local dailyCtrl = ClassList.dailyPageSignNodeCtrl:GetInst()
  dailyCtrl:openReVisitByIdx(day)
end

function dailyPageSignNodeView:StandbyReportSign(idx)
  local signList = activity_home_patDataMgr:GetSignInList()
  local rewardIdStr = ""
  local rewardNumStr = ""
  if not signList[idx]["1"] then
    rewardIdStr = signList[idx].showId
    rewardNumStr = signList[idx].showNum
  else
    local rewardIDTable = {}
    local rewardNumTable = {}
    for i = 1, 3 do
      table.insert(rewardIDTable, signList[idx][tostring(i)].id)
      table.insert(rewardNumTable, signList[idx][tostring(i)].num)
    end
    rewardIdStr = table.concat(rewardIDTable, ",")
    rewardNumStr = table.concat(rewardNumTable, ",")
  end
  local reportInfo = {
    act_id = 2,
    slot = idx,
    standby1 = rewardIdStr,
    standby2 = rewardNumStr
  }
  standReportEvent("21", "NEW_ACTIVITY_CENTER_DAILY_ACT", "Reward", "click", reportInfo)
end
