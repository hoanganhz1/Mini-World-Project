local ComeBackEntranceCtrl = Class("ComeBackEntranceCtrl", ClassList.UIBaseCtrl)

function ComeBackEntranceCtrl:Create(param)
  return ClassList.ComeBackEntranceCtrl.new(param)
end

function ComeBackEntranceCtrl:Init(param)
  self.define.tabInfo = {
    [1] = {
      TabBtnStrId = GetS(35854),
      UIName = "AdventurePanel"
    },
    [2] = {
      TabBtnStrId = GetS(35855),
      UIName = "HotMap"
    },
    [3] = {
      TabBtnStrId = GetS(35856),
      UIName = "NewSkinShop"
    }
  }
  self.timer_gid = 0
end

function ComeBackEntranceCtrl:Start()
end

function ComeBackEntranceCtrl:Reset()
  self:ClosePreTab()
end

function ComeBackEntranceCtrl:Refresh()
  self.model:Refresh()
  self.view:Refresh()
  self:UpdateShowPanel(1)
  self:RefreshPanelTimer()
end

function ComeBackEntranceCtrl:UpdateShowPanel(curIdx)
  self:ClosePreTab()
  self.model:SetCurTabIndex(curIdx)
  self.view:SelectTabsByIndex(curIdx)
  local tabInfo = self.define.tabInfo
  local openpanel = tabInfo[curIdx].UIName
  GetInst("UIManager"):Open(openpanel)
  self:StopComeBackTableReported()
  self:StartReported()
end

function ComeBackEntranceCtrl:ClosePreTab()
  local tabInfo = self.define.tabInfo
  local curTabIndex = self.model:GetCurTabIndex()
  if 0 < curTabIndex then
    GetInst("UIManager"):Close(tabInfo[curTabIndex].UIName)
  end
end

function ComeBackEntranceCtrl:RefreshPanelTimer()
  self:StopComeBackTimer()
  self:ComeBackTimerCtrl()
end

function ComeBackEntranceCtrl:CloseBtn_OnClick()
  local tabInfo = self.define.tabInfo
  local openpanel = tabInfo[1].UIName
  GetInst("UIManager"):GetCtrl(openpanel):StopMissionTimer()
  self:StopComeBackTimer()
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("eventMgr"):dispatch(GameEnum.eEvent.ePageClose, {
    pageName = "ComeBackEntranceCtrl"
  })
end

function ComeBackEntranceCtrl:TabBtn_OnClick()
  self:UpdateShowPanel(this:GetClientID())
  self.view:SelectTabsByIndex(self.model:GetCurTabIndex())
end

function ComeBackEntranceCtrl:HelpBtn_OnClick()
  getglobal("ComeBackHelpFrame"):Show()
  getglobal("ComeBackHelpFrameTitleName"):SetText(GetS(35854))
  getglobal("ComeBackHelpFrameBoxContent"):SetText(GetS(35852), 61, 69, 70)
end

function ComeBackEntranceCtrl:ComeBackTimerCtrl()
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

function ComeBackEntranceCtrl:StopComeBackTimer()
  local timerId = self.model:GetComeBackTimerId()
  if timerId and 0 < timerId then
    threadpool:kick(timerId)
    self.model:SetComeBackTimerId(0)
  end
end

function ComeBackEntranceCtrl:StopComeBackTableReported()
  if self.timer_gid > 0 then
    threadpool:kick(self.timer_gid)
    self.timer_gid = 0
  end
end

function ComeBackEntranceCtrl:StartReported()
  local curTabIndex = self.model:GetCurTabIndex()
  
  local function finish_fun()
    statisticsGameEventNew(1302, tostring(get_game_lang()), curTabIndex)
  end
  
  self.timer_gid = threadpool:delay(1.1, finish_fun)
end
