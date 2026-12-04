local NewComeBackEntranceCtrl = Class("NewComeBackEntranceCtrl", ClassList.UIBaseCtrl)

function NewComeBackEntranceCtrl:Create(param)
  return ClassList.NewComeBackEntranceCtrl.new(param)
end

function NewComeBackEntranceCtrl:Init(param)
  self.define.tabInfo = {
    [1] = {
      TabBtnStrId = GetS(35854),
      UIName = "NewComeBackTask",
      eventName = "AdventureTab"
    },
    [2] = {
      TabBtnStrId = GetS(35855),
      UIName = "NewHotMap",
      eventName = "MapTab"
    },
    [3] = {
      TabBtnStrId = GetS(35856),
      UIName = "NewNewSkinShop",
      eventName = "ShoppingTab"
    }
  }
  self.timer_gid = 0
  self.data = {}
  self.data.NextDayRefreshScheduleSeq = 0
  self.enableEscapeClose = true
end

function NewComeBackEntranceCtrl:Start()
end

function NewComeBackEntranceCtrl:Reset()
  self:ClosePreTab()
end

function NewComeBackEntranceCtrl:Refresh()
  self.model:Refresh()
  self.view:Refresh()
  self:UpdateShowPanel()
  self:RefreshPanelTimer()
  standReportEvent(14, "RETURNSYSTEM_CONTAINER", "-", "view")
end

function NewComeBackEntranceCtrl:UpdateShowPanel(_curIdx)
  local curIdx = _curIdx or 1
  self:ClosePreTab()
  self.model:SetCurTabIndex(curIdx)
  local tabInfo = self.define.tabInfo
  local openpanel = tabInfo[curIdx].UIName
  local eventName = tabInfo[curIdx].eventName
  if _curIdx then
    standReportEvent(14, "RETURNSYSTEM_CONTAINER", eventName, "click")
  end
  GetInst("UIManager"):Open(openpanel)
  self:StopComeBackTableReported()
  self:StartReported()
end

function NewComeBackEntranceCtrl:ClosePreTab()
  local tabInfo = self.define.tabInfo
  local curTabIndex = self.model:GetCurTabIndex()
  if 0 < curTabIndex then
    GetInst("UIManager"):Close(tabInfo[curTabIndex].UIName)
  end
end

function NewComeBackEntranceCtrl:RefreshPanelTimer()
  self:StopComeBackTimer()
  self:ComeBackTimerCtrl()
end

function NewComeBackEntranceCtrl:CloseBtn_OnClick()
  local tabInfo = self.define.tabInfo
  local openpanel = tabInfo[1].UIName
  self.view:Refresh()
  GetInst("UIManager"):GetCtrl(openpanel):StopMissionTimer()
  self:StopComeBackTimer()
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewComeBackEntranceCtrl:TabBtnClicked()
  local index = this:GetClientID()
  self:UpdateShowPanel(index)
  self.view:UpdatePanelUI(index)
end

function NewComeBackEntranceCtrl:CloseBtnClicked()
  self:Close()
end

function NewComeBackEntranceCtrl:Close()
  if self.data.NextDayRefreshScheduleSeq > 0 and threadpool.kick then
    threadpool:kick(self.data.NextDayRefreshScheduleSeq)
    self.data.NextDayRefreshScheduleSeq = 0
  end
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewComeBackEntranceCtrl:HelpBtn_OnClick()
  getglobal("ComeBackHelpFrame"):Show()
  getglobal("ComeBackHelpFrameTitleName"):SetText(GetS(35854))
  getglobal("ComeBackHelpFrameBoxContent"):SetText(GetS(35852), 61, 69, 70)
end

function NewComeBackEntranceCtrl:ComeBackTimerCtrl()
  local HOUR24 = 86400
  local HOUR = 3600
  local MINUTE = 60
  local ComeBackTime = GetInst("ComeBackSysConfig"):GetCfgByKey("showdays") or 0
  if ComeBackTime > HOUR24 + HOUR then
    local str = math.floor(ComeBackTime / HOUR24)
    str = string.format("\239\188\136%s#c0aba1d%d%s#n\239\188\137", GetS(35853), str, GetS(35890))
    self.view:SetComeBackTime(str)
  elseif 0 < ComeBackTime then
    local timerId = threadpool:timer(ComeBackTime, 1, function()
      ComeBackTime = ComeBackTime - 1
      if ComeBackTime > HOUR24 then
        local str = math.floor(ComeBackTime / HOUR24)
        str = string.format("\239\188\136%s#c0aba1d%d%s#n\239\188\137", GetS(35853), str, GetS(35890))
        self.view:SetComeBackTime(str)
      elseif 0 < ComeBackTime then
        local hh = math.floor(ComeBackTime / HOUR)
        local mm = math.floor(ComeBackTime % HOUR / MINUTE)
        local ss = ComeBackTime % MINUTE
        local str = string.format("\239\188\136%s#c0ABA1D%02d:%02d:%02d#n\239\188\137", GetS(35853), hh, mm, ss)
        self.view:SetComeBackTime(str)
      else
        self.view:SetComeBackTime("")
        self:StopComeBackTimer()
      end
    end, nil)
    self.model:SetComeBackTimerId(timerId)
  else
    self.view:SetComeBackTime("")
  end
end

function NewComeBackEntranceCtrl:StopComeBackTimer()
  local timerId = self.model:GetComeBackTimerId()
  if timerId and 0 < timerId then
    threadpool:kick(timerId)
    self.model:SetComeBackTimerId(0)
  end
end

function NewComeBackEntranceCtrl:StopComeBackTableReported()
  if self.timer_gid > 0 then
    threadpool:kick(self.timer_gid)
    self.timer_gid = 0
  end
end

function NewComeBackEntranceCtrl:StartReported()
  local curTabIndex = self.model:GetCurTabIndex()
  
  local function finish_fun()
    statisticsGameEventNew(1302, tostring(get_game_lang()), curTabIndex)
  end
  
  self.timer_gid = threadpool:delay(1.1, finish_fun)
end

function NewComeBackEntranceCtrl:OnHide()
  threadpool:delay(0.1, function()
    strongPopQueueSet:AddInfo()
  end)
end
