local activity_home_patCtrl = Class("activity_home_patCtrl", ClassList.UIBaseCtrl)

function activity_home_patCtrl:Create(param)
  return ClassList.activity_home_patCtrl.new(param)
end

function activity_home_patCtrl:Init(param)
  self.super:Init(param)
  self.define.dayTxt = {
    1000901,
    1000902,
    1000903,
    1000904,
    1000905,
    1000906,
    1000907
  }
  self.showInActivityFrame = param and param.showInActivityFrame or false
end

function activity_home_patCtrl:Start()
  self.super:Start()
  self.view:UpdateBg()
end

function activity_home_patCtrl:Refresh()
  print("has invoke activity_home_patCtrl refresh")
  self.super:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.showInActivityFrame then
    self.view.widgets.mask:setVisible(false)
    self.view.widgets.mask:removeRelation(self.view.widgets.mask, Width_RelationType)
    self.view.widgets.mask:removeRelation(self.view.widgets.mask, Height_RelationType)
    self.view.widgets.boaed_front_page:removeRelation(self.view.widgets.boaed_front_page, Center_Center_RelationType)
    self.view.widgets.boaed_front_page:removeRelation(self.view.widgets.boaed_front_page, Middle_Middle_RelationType)
    self.view.widgets.group:removeRelation(self.view.widgets.boaed_front_page, Left_Left_RelationType)
    self.view.widgets.group:removeRelation(self.view.widgets.boaed_front_page, Top_Top_RelationType)
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(3)
    self.view.root:setOpaque(false)
    if self.view.widgets.btnClose then
      self.view.widgets.btnClose:setVisible(false)
    end
    self.view.widgets.typeCtrl:setSelectedIndex(1)
  else
    self.view.root:makeFullScreen()
    self.view.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  local urlValue = "ui://daily_check_in/signLangImg/homeTitle/" .. get_game_lang()
  self.view.widgets.titleLoder:setURL(urlValue)
  self.view.widgets.dayList:setNumItems(6)
  self:RefreshSunDay()
  self.view.widgets.actTimeTxt:setText(GetS(1000916) .. GetInst("activity_home_patDataMgr"):GetTimeIntervalStr())
  self.view.widgets.signText:setVisible(false)
  self.view.widgets.signImg:setVisible(false)
  if get_game_env() ~= 11 or GetClientInfo():getApiId() ~= 999 then
    self.view.widgets.btnHelpSure:setVisible(false)
  end
end

function activity_home_patCtrl:Reset()
  self.super:Reset()
end

function activity_home_patCtrl:FGUIHandleEvent(eventName)
end

function activity_home_patCtrl:BtnCloseClick()
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Close", "click", {standby1 = standby})
  GetInst("MiniUIManager"):CloseUI("activity_home_patAutoGen")
end

function activity_home_patCtrl:DayListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local list = activity_home_patDataMgr:GetSignInList()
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
  GetInst("MiniUIEventDispatcher"):addEventListener(signbtn, UIEventType_Click, function(obj, context)
    if self.DayListClickItemBtn then
      self:DayListClickItemBtn(obj, context, idx + 1)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(resignbtn, UIEventType_Click, function(obj, context)
    if self.DayListClickResignbtn then
      self:DayListClickResignbtn(obj, context, idx + 1)
    end
  end)
end

function activity_home_patCtrl:RefreshSunDay()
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
  local baseIconNum = 18
  local baseBg = 12
  local baseNum = 9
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

function activity_home_patCtrl:handleSignrep(rec)
  print("activity_home_patCtrl:handleSignrep get rec is ", rec)
  if rec and rec.ret == 0 then
    rec.showInActivityFrame = self.showInActivityFrame
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/c_daily_check_in"
    })
    GetInst("MiniUIManager"):OpenUI("activity_reward", "miniui/miniworld/daily_check_in", "activity_rewardAutoGen", rec)
    GetInst("MiniUIManager"):PopupUI("activity_rewardAutoGen")
  end
end

function activity_home_patCtrl:DayListClickItemBtn(obj, context, day)
  local list = GetInst("activity_home_patDataMgr"):GetSignInList()
  local listData = list[day]
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Signinclick", "click", {standby1 = standby, standby2 = day})
  activity_home_patService:GetInst():DailysignReq(day, function(ret)
    self:handleSignrep(ret)
  end)
end

function activity_home_patCtrl:DayListClickResignbtn(obj, context, day)
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqianbutton", "click", {standby1 = standby, standby2 = day})
  self:openReVisitByIdx(day)
end

function activity_home_patCtrl:BtnRuleYClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in",
    "miniui/miniworld/c_daily_check_in"
  })
  GetInst("MiniUIManager"):OpenUI("activity_rules", "miniui/miniworld/daily_check_in", "activity_rulesAutoGen", {
    showInActivityFrame = self.showInActivityFrame
  })
  GetInst("MiniUIManager"):PopupUI("activity_rulesAutoGen")
end

function activity_home_patCtrl:BtnRuleClick()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/daily_check_in",
    "miniui/miniworld/c_daily_check_in"
  })
  GetInst("MiniUIManager"):OpenUI("activity_rules", "miniui/miniworld/daily_check_in", "activity_rulesAutoGen", {
    showInActivityFrame = self.showInActivityFrame
  })
  GetInst("MiniUIManager"):PopupUI("activity_rulesAutoGen")
end

function activity_home_patCtrl:BtnSundaySignClick()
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

function activity_home_patCtrl:BtnSundayReSignClick()
  local standby = 0
  if self.showInActivityFrame then
    standby = 1
  end
  standReportEvent("2106", "SIGNIN", "Buqianbutton", "click", {standby1 = standby, standby2 = 7})
  self:openReVisitByIdx(7)
end

function activity_home_patCtrl:BtnHelpSureClick()
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("activity_help", "miniui/miniworld/daily_check_in", "activity_home_helpAutoGen")
end

function activity_home_patCtrl:openReVisitByIdx(idx)
  local cardNum = GetInst("activity_home_patDataMgr"):GetCardNum()
  if cardNum <= 0 then
    ShowGameTips(GetS(1000927))
  else
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/daily_check_in",
      "miniui/miniworld/c_daily_check_in"
    })
    GetInst("MiniUIManager"):OpenUI("activity_revisit", "miniui/miniworld/daily_check_in", "activity_revisitAutoGen", {
      day = idx,
      showInActivityFrame = self.showInActivityFrame
    })
    GetInst("MiniUIManager"):PopupUI("activity_revisitAutoGen")
  end
end
