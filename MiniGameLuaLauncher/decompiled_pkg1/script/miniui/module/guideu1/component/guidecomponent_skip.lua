local GuideComponent_Skip = Class("GuideComponent_Skip")
F12_RELOAD("GuideComponent_Skip")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_Skip", ...)
end

function GuideComponent_Skip:InitComponent(container, componentNode, content)
  self.isClose = false
  self.component = nil
  if not componentNode then
    _DebugGuideLog("\231\187\132\228\187\182\233\133\141\231\189\174\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = componentNode
  self.progress_val = self.rootNode:getChildByPath("progress")
  self.progress_val:setVisible(false)
  self.btn_jump = self.rootNode:getChildByPath("btn_jump")
  self.component:setSortingOrder(2000)
  self:registerUIEvent()
end

function GuideComponent_Skip:registerUIEvent()
  self.listenerList = {}
  local key2 = GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_jump, UIEventType_TouchBegin, function()
    if not self:IsValid() then
      return
    end
    self:OnJumpBtnTouchBegin()
  end)
  table.insert(self.listenerList, {
    key = key2,
    obj = self.btn_jump
  })
  local key3 = GetInst("MiniUIEventDispatcher"):addEventListener(self.btn_jump, UIEventType_TouchEnd, function()
    if not self:IsValid() then
      return
    end
    self:OnJumpBtnTouchEnd()
  end)
  table.insert(self.listenerList, {
    key = key3,
    obj = self.btn_jump
  })
end

function GuideComponent_Skip:OnJumpBtnTouchBegin()
  self:SetJumpProgressState(true)
  self:SetJumpProgressValue(0)
  self.progressvalue = 0
  self.scheduler = GetInst("MiniUIScheduler"):regGloabel(function()
    if not self:IsValid() then
      return
    end
    self.progressvalue = self.progressvalue + 5
    self:SetJumpProgressValue(self.progressvalue)
    if self.progressvalue >= 100 then
      self.progressvalue = 0
      
      local function callback()
        if not self:IsValid() then
          return
        end
        local tb = {}
        tb.standby1 = self.stepData.meta.type
        local guideReport = GetInst("GuideReport")
        tb.standby2 = self.stepData.stepIndex
        tb.standby3 = 1
        guideReport:ReportData("Skip", "click", tb)
        _DebugGuideLog("\232\183\179\232\191\135\230\140\137\233\146\174\232\147\132\229\138\155\229\155\158\232\176\131")
        if self.content.skipStatus == "skipstep" then
          GetInst("MiniUIGuideMgr"):SkipCurGuideStep()
        elseif self.content.skipStatus == "skipguide" then
          GetInst("MiniUIGuideMgr"):SkipAllGuideStep()
        end
      end
      
      self.stepData.param.confirm = {callback = callback}
      GetInst("MiniUIManager"):OpenUI("GuideSkipDialog", "miniui/miniworld/guideu1", "GuideSkipDialogCtrl", self.stepData.param)
    end
  end, 0.1, 999, nil, false)
end

function GuideComponent_Skip:OnJumpBtnTouchEnd()
  self:SetJumpProgressState(false)
  GetInst("MiniUIScheduler"):unreg(self.scheduler)
end

function GuideComponent_Skip:IsValid()
  if self.isClose then
    GetInst("MiniUIScheduler"):unreg(self.scheduler)
    return false
  end
  return true
end

function GuideComponent_Skip:OnFinish()
  self.isClose = true
end

function GuideComponent_Skip:OnSkip()
  self.isClose = true
end

function GuideComponent_Skip:SetJumpProgressState(state)
  self.progress_val:setVisible(state)
end

function GuideComponent_Skip:SetJumpProgressValue(value)
  self.progress_val:setValue(value)
end

function GuideComponent_Skip:OnExitGuide()
  self.isClose = true
  if self.listenerList then
    for i, v in ipairs(self.listenerList) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
    self.listenerList = nil
  end
end
