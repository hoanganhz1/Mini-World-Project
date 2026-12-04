local TriggerAdInMapFrameNode = ClassEx("TriggerAdInMapFrameNode")

function TriggerAdInMapFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TriggerAdInMapFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TriggerAdInMapFrameNode:InitData()
  self.incomingParam = nil
  self.m_lastClickTime = nil
  self.intervalTime = 2
end

function TriggerAdInMapFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.descText = self.root:getChild("desc")
    self.widgets.timeText = self.root:getChild("time")
    self.widgets.closeBtn = self.root:getChild("closeBtn")
    self.widgets.sureBtn = self.root:getChild("sureBtn")
    if self.widgets.sureBtn then
      self.widgets.yText = self.widgets.sureBtn:getChild("y")
      self.widgets.yBg = self.widgets.sureBtn:getChild("yBg")
      self.widgets.sureBtnText = self.widgets.sureBtn:getChild("text")
    end
  end
  self.incomingParam = self.model:GetIncomingParam()
  self:RegisterEvents()
end

function TriggerAdInMapFrameNode:OnRemove()
  self:UnRegisterEvents()
  self:UnRegisterTimeUpdate()
  self.inited = false
  self.widgets = {}
  self.m_lastClickTime = nil
  self.incomingParam = nil
end

function TriggerAdInMapFrameNode:RegisterEvents()
  if self.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
  end
  if self.widgets.sureBtn then
    self.click_sureBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.sureBtn, UIEventType_Click, function(obj, context)
      self:EnsureBtnOnClick()
    end)
  end
end

function TriggerAdInMapFrameNode:UnRegisterEvents()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.click_closeBtn_key)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.sureBtn, self.click_sureBtn_key)
end

function TriggerAdInMapFrameNode:EnsureBtnOnClick()
  if self:ClickIntervalTips() then
    return
  end
  self.parent:CloseUI()
  local param = self.model:GetIncomingParam()
  if param and param.okCall then
    param.okCall()
  end
end

function TriggerAdInMapFrameNode:CloseBtnClicked()
  self:DoCancelCallBack()
  self.parent:HideDlg()
end

function TriggerAdInMapFrameNode:DoCancelCallBack()
  local param = self.model:GetIncomingParam()
  if param and param.cancelCall then
    param.cancelCall()
  end
end

function TriggerAdInMapFrameNode:OnShow()
  local isPc = GetClientInfo():isPC()
  if not isPc then
    self:SetYVisible(false)
  else
    self:SetYVisible(true)
  end
  local param = self.model:GetIncomingParam()
  local timeSwitch = true
  local timeval = self.model:GetDefaultTimeOut()
  if ns_version and ns_version.ad_trigger_tips_time then
    local val = tonumber(ns_version.ad_trigger_tips_time)
    if val then
      if val == 0 then
        timeSwitch = false
      end
      timeval = val
    end
  end
  self.model:SetTimeSwitchOn(timeSwitch)
  local adName = param and param.adname or ""
  self.model:SetTimeVal(timeval)
  if self.widgets.descText then
    self.widgets.descText:setText(GetS(32001, GenerateUBBStr(adName)))
  end
  self:SetTimeValue(timeval)
  if not timeSwitch then
    self:SetTimeVisible(false)
  else
    self:SetTimeVisible(true)
    self:RegisterTimeUpdate()
  end
end

function TriggerAdInMapFrameNode:OnHide()
  self:UnRegisterTimeUpdate()
end

function TriggerAdInMapFrameNode:SetYVisible(visiable)
  if self.widgets.yText then
    self.widgets.yText:setVisible(visiable)
  end
  if self.widgets.yBg then
    self.widgets.yBg:setVisible(visiable)
  end
  if self.widgets.sureBtn and self.widgets.sureBtnText then
    local sureBtnTextPos = self.widgets.sureBtnText:getPosition()
    if visiable then
      self.widgets.sureBtnText:setPosition(80, sureBtnTextPos.y)
    else
      local btnSize = self.widgets.sureBtn:getSize()
      local sureBtnTextSize = self.widgets.sureBtnText:getSize()
      self.widgets.sureBtnText:setPosition(btnSize.width / 2 - sureBtnTextSize.width / 2, sureBtnTextPos.y)
    end
  end
end

function TriggerAdInMapFrameNode:SetTimeVisible(visiable)
  if self.widgets.timeText then
    self.widgets.timeText:setVisible(visiable)
  end
end

function TriggerAdInMapFrameNode:SetTimeValue(time)
  if self.widgets.timeText then
    self.widgets.timeText:setText("(" .. tostring(time) .. "s)")
  end
end

function TriggerAdInMapFrameNode:UnRegisterTimeUpdate()
  if self.timeUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.timeUpdateHandle)
    self.timeUpdateHandle = nil
  end
end

function TriggerAdInMapFrameNode:RegisterTimeUpdate()
  self:UnRegisterTimeUpdate()
  self.timeUpdateHandle = GetInst("MiniUIScheduler"):regPrivate(self.root, function()
    local timeOut = self.model:GetTimeVal() - 1
    self.model:SetTimeVal(timeOut)
    self:SetTimeValue(timeOut)
    if timeOut <= 0 then
      self:UnRegisterTimeUpdate()
      self:CloseBtnClicked()
    end
  end, 1, self.model:GetTimeVal(), 0, false)
end

function TriggerAdInMapFrameNode:ClickIntervalTips()
  if self.m_lastClickTime == nil then
    self.m_lastClickTime = 0
  end
  local nowTime = AccountManager:getSvrTime()
  local time = nowTime - self.m_lastClickTime
  if time < self.intervalTime then
    local leftTime = self.intervalTime - time
    ShowGameTips(GetS(16350, leftTime))
    return true
  end
  self.m_lastClickTime = nowTime
  return false
end
