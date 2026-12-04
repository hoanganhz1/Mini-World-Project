local WeekendGiftCtrl = Class("WeekendGiftCtrl", ClassList.UIBaseCtrl)

function WeekendGiftCtrl:Create(param)
  return ClassList.WeekendGiftCtrl.new(param)
end

function WeekendGiftCtrl:Init(param)
end

function WeekendGiftCtrl:Start()
  self.view:UpdateBg()
end

function WeekendGiftCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if param and param.showInActivityFrame then
    self.view.root:SetFrameStrata(FS_HIGH)
    self.view.root:SetFrameLevel(5000)
    self.view.root:setOpaque(false)
    self.view.widgets.btnClose:setVisible(false)
    self.view.widgets.bgLoader:setPosition(412, 132)
    self.view.root:getChild("m1_mask"):setVisible(false)
    self.view.root:getController("c3"):setSelectedIndex(1)
  end
  standReportEvent("2105", "MAINPAGE", "", "view", self:GetStandByParam())
  for i = 1, #GetInst("WeekendGiftDataMgr").drawRewardIDs do
    self.view.widgets["btnGift" .. i]:getChild("n7"):setTexture(MiniuiGetItemIconTexture(GetInst("WeekendGiftDataMgr").drawRewardIDs[i].id))
    if GetInst("WeekendGiftDataMgr").haveGetReward[i] then
      self.view.widgets["btnGift" .. i]:getController("c2"):setSelectedIndex(2)
    else
      self.view.widgets["btnGift" .. i]:getController("c2"):setSelectedIndex(0)
    end
  end
  self.view.widgets.timeText:setText(string.format("\229\137\169\228\189\153\230\138\189\229\165\150\230\156\186\228\188\154\239\188\154[color=#FD5E51]%d [/color]\230\172\161", GetInst("WeekendGiftDataMgr").drawTimes))
  if GetInst("WeekendGiftDataMgr").registerStatus == 0 then
    self.view.widgets.btnRegister:getChild("n1"):setVisible(false)
  else
    self.view.widgets.btnRegister:getChild("n1"):setVisible(true)
  end
  if GetInst("WeekendGiftDataMgr").subscribe_award == 0 then
    self.view.root:getChild("n29"):setVisible(false)
    self.view.root:getChild("n30"):setVisible(false)
  else
    self.view.root:getChild("n29"):setVisible(true)
    self.view.root:getChild("n30"):setVisible(true)
  end
  if GetInst("WeekendGiftDataMgr").subscribe_award == 0 and GetInst("WeekendGiftDataMgr").registerStatus == 1 then
    self.view.root:getChild("n52"):setVisible(true)
  else
    self.view.root:getChild("n52"):setVisible(false)
  end
  if GetInst("WeekendGiftDataMgr").registerStatus == 0 then
    self.view.root:getChild("n48"):setVisible(true)
    self.view.root:getChild("n47"):setVisible(true)
  else
    self.view.root:getChild("n48"):setVisible(false)
    self.view.root:getChild("n47"):setVisible(false)
  end
  if getglobal("WeekendGiftBtnRedTag") then
    if 0 < GetInst("WeekendGiftDataMgr").drawTimes then
      getglobal("WeekendGiftBtnRedTag"):Show()
    else
      getglobal("WeekendGiftBtnRedTag"):Hide()
    end
  end
end

function WeekendGiftCtrl:onShow()
  self:Refresh()
end

function WeekendGiftCtrl:Reset()
end

function WeekendGiftReqGiftStatus(callback)
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_status")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function WeekendGiftReqRotate(callback)
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_rotate")
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function WeekendGiftGetPrize(callback, param)
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_subscribe_getaward", param)
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function WeekendGiftSetSubscribeStatus(callback, param)
  local url = GetInst("WeekendGiftService"):getRequireUrl("weekend_gift_subscribe", param)
  ns_http.func.rpc_string_raw_ex(url, callback, nil, nil, true)
end

function WeekendGiftCtrl:FGUIHandleEvent(eventName)
end

function WeekendGiftCtrl:BtnCloseClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("WeekendGiftAutoGen")
end

function WeekendGiftCtrl:GetStandByParam()
  local standby = {}
  local param = self.model:GetIncomingParam()
  if param then
    param.from = param.from or ""
    if param.showInActivityFrame then
      standby.standby1 = 2
    else
      standby.standby1 = 1
    end
    if param.from == "deeplink" then
      standby.standby2 = 1
    elseif param.from == "mail" then
      standby.standby2 = 2
    elseif param.from == "" then
      standby.standby2 = 3
    end
  end
  return standby
end

function WeekendGiftCtrl:BtnRuleClick(obj, context)
  standReportEvent("2105", "MAINPAGE", "RuleButton", "click", self:GetStandByParam())
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/weekend_package",
    "miniui/miniworld/c_weekend_package"
  })
  GetInst("MiniUIManager"):OpenUI("GameRule", "miniui/miniworld/weekend_package", "GameRuleAutoGen", self.model:GetIncomingParam())
end

function WeekendGiftCtrl:WeekendGiftSubscribeStatusCallback(msg)
  GetInst("WeekendGiftDataMgr"):SetRegisterStatus(msg.status.subscribe_status)
  self:Refresh()
end

function WeekendGiftCtrl:ReqSetSubscribeStatus(status)
  WeekendGiftSetSubscribeStatus(function(retstr)
    local ret = safe_string2table(retstr)
    print("WeekendGiftSetSubscribeStatus retstr ", ret)
    if ret.ret ~= 0 then
      if ret.msg == "operate repeated" then
        ShowGameTipsWithoutFilter(GetS(1000213))
        return
      end
      if type(ret.msg) == "string" then
        ShowGameTipsWithoutFilter(ret.msg)
      end
      return
    elseif GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen") then
      GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen").ctrl:WeekendGiftSubscribeStatusCallback(ret.msg)
    end
  end, {operate = status})
end

function WeekendGiftCtrl:BtnRegisterClick(obj, context)
  standReportEvent("2105", "MAINPAGE", "SetupButton", "click", self:GetStandByParam())
  local status = GetInst("WeekendGiftDataMgr").registerStatus
  if status == 0 then
    status = 1
  elseif status == 1 then
    status = 0
  end
  if GetClientInfo():isPC() then
    ShowGameTipsWithoutFilter(GetS(1000214))
    return
  end
  if status == 0 then
    self:ReqSetSubscribeStatus(status)
    return
  end
  SdkManager:startToSubscribe()
  if GetClientInfo():isAndroid() then
    threadpool:work(function()
      InvocationBuilder():setClassName("org/appplay/lib/ClientMethodCommonApi"):setMethodName("startToSubscribe"):setSignature("()V"):build():invokeStatic()
    end)
  end
end

function WeekendGiftCtrl:BtnWeekGiftClick()
  if GetInst("WeekendGiftDataMgr").subscribe_award == 1 then
    return
  end
  if GetInst("WeekendGiftDataMgr").registerStatus == 0 then
    local _trans = self.view.root:getTransition("mobile_effect")
    GetInst("MiniUIComponents"):run(_trans, "Transition.play")
    return
  end
  SdkManager:startToSubscribe()
  WeekendGiftGetPrize(function(retstr)
    local ret = safe_string2table(retstr)
    print("WeekendGiftReqRotate retstr ", ret)
    if ret.ret ~= 0 then
      if ret.msg == "day error" then
        ShowGameTipsWithoutFilter(GetS(1000215))
      else
        ShowGameTipsWithoutFilter(ret.msg)
      end
      return
    end
    if GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen") then
      GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen").ctrl:WeekendGiftCallback(ret.msg)
    end
  end)
end

function WeekendGiftCtrl:WeekendGiftCallback(msg)
  self:ShowReward(msg.award[1].id, msg.award[1].num)
  GetInst("WeekendGiftDataMgr"):SetSubscribeAward(msg.status.subscribe_award)
  self:Refresh()
end

function WeekendGiftCtrl:BtnGift1Click()
  SetMTipsInfo(-1, "", false, GetInst("WeekendGiftDataMgr").drawRewardIDs[1].id)
end

function WeekendGiftCtrl:BtnGift2Click()
  SetMTipsInfo(-1, "", false, GetInst("WeekendGiftDataMgr").drawRewardIDs[2].id)
end

function WeekendGiftCtrl:BtnGift3Click()
  SetMTipsInfo(-1, "", false, GetInst("WeekendGiftDataMgr").drawRewardIDs[3].id)
end

function WeekendGiftCtrl:ShowReward(itemId, itemNum)
  local param = self.model:GetIncomingParam() or {}
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/weekend_package",
    "miniui/miniworld/c_weekend_package",
    "miniui/miniworld/common"
  })
  GetInst("MiniUIManager"):OpenUI("GameRewardWithShare", "miniui/miniworld/weekend_package", "GameRewardWithShareAutoGen", {
    itemId = itemId,
    itemNum = itemNum,
    showInActivityFrame = param.showInActivityFrame
  })
end

function WeekendGiftCtrl:BtnDrawClick()
  standReportEvent("2105", "MAINPAGE", "GetButton", "click", self:GetStandByParam())
  WeekendGiftReqRotate(function(retstr)
    local ret = safe_string2table(retstr)
    print("WeekendGiftReqRotate retstr ", ret)
    if ret.ret == 0 then
      if GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen") then
        GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen").ctrl:DrawCallback(ret.msg)
      end
    elseif ret.msg == "not rotate time" then
      ShowGameTipsWithoutFilter(GetS(1000216))
    elseif ret.msg == "rotate count is zero" then
      ShowGameTipsWithoutFilter(GetS(1000217))
    elseif ret.msg == "rotate day error" then
      ShowGameTipsWithoutFilter(GetS(1000216))
      return
    end
  end)
end

function WeekendGiftCtrl:DrawCallback(msg)
  local rewardIndex = 1
  GetInst("WeekendGiftDataMgr"):SetRegisterStatus(msg.status.subscribe_status)
  GetInst("WeekendGiftDataMgr"):SetDrawTimes(msg.status.rotate_count)
  threadpool:work(function()
    local time = 0.2
    local effectTime = 1
    local cnt = 0
    local controller = {}
    local rewards = {}
    for i, v in ipairs(GetInst("WeekendGiftDataMgr").haveGetReward) do
      if not v then
        table.insert(controller, self.view.widgets["btnGift" .. i])
        table.insert(rewards, GetInst("WeekendGiftDataMgr").drawRewardIDs[i])
      end
    end
    for i, v in ipairs(rewards) do
      if v.id == msg.award[1].id then
        rewardIndex = i
      end
    end
    if #controller ~= 1 then
      threadpool:work(function()
        local time = 0.2
        local effectTime = 1
        local cnt = 0
        while true do
          if 1 < cnt then
            break
          end
          local rdm = math.random(1, #controller + 1)
          for i, v in ipairs(controller) do
            if i == rdm then
              v:getController("c2"):setSelectedIndex(1)
            else
              v:getController("c2"):setSelectedIndex(0)
            end
          end
          threadpool:wait(time)
          cnt = cnt + time
        end
        cnt = 0
        while true do
          if 1 < cnt then
            break
          end
          local rdm = math.random(1, #controller + 1)
          for i, v in ipairs(controller) do
            if i == rdm then
              v:getController("c2"):setSelectedIndex(1)
            else
              v:getController("c2"):setSelectedIndex(0)
            end
          end
          threadpool:wait(time)
          cnt = cnt + time
          time = time + 0.1
        end
        for i, v in ipairs(controller) do
          if i == rewardIndex then
            v:getController("c2"):setSelectedIndex(1)
          else
            v:getController("c2"):setSelectedIndex(0)
          end
        end
        threadpool:wait(0.5)
        self:ShowReward(msg.award[1].id, msg.award[1].num)
        GetInst("WeekendGiftDataMgr"):SetHaveGotReward(msg.status.rotate_award_record)
        self:Refresh()
      end)
    else
      self:ShowReward(msg.award[1].id, msg.award[1].num)
      GetInst("WeekendGiftDataMgr"):SetHaveGotReward(msg.status.rotate_award_record)
      self:Refresh()
    end
  end)
end

function WeekendSubscribeSDKCallback(param)
  if GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen") then
    GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen").ctrl:ReqSetSubscribeStatus(param)
    local standby = GetInst("MiniUIManager"):GetUI("WeekendGiftAutoGen").ctrl:GetStandByParam()
    standby.standby3 = param
    standReportEvent("2105", "MAINPAGE", "Gift", "click", standby)
  else
    local data = GetInst("WeekendPackagev2DataManager"):GetData()
    if data ~= tonumber(param) then
      WeekendGiftReqGiftSetOptionV2(data.subscribe_push, tonumber(param), Time_limited_giftOptionCallback)
    end
    if tonumber(param) == 0 then
      standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 2})
    else
      standReportEvent("2105", "REMIND", "CalendarBox", "click", {standby1 = 1})
    end
  end
end
