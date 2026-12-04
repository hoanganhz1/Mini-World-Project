local GuideComponent_ClickMask = Class("GuideComponent_ClickMask")

local function _DebugGuideLog(...)
  DebugGuideLog("GuideComponent_ClickMask", ...)
end

function GuideComponent_ClickMask:IsAllowClick()
  local current = os.time()
  if self.clickTime and current <= self.clickTime + 1 then
    return false
  end
  self.clickTime = current
  return true
end

function GuideComponent_ClickMask:InitComponent(container, componentNode, content)
  self.clickTime = nil
  if not componentNode then
    _DebugGuideLog("rootNode\228\184\186\231\169\186")
    return
  end
  self.owner = container.owner
  self.stepData = self.owner.stepData
  self.component = componentNode
  self.content = content
  self.rootNode = container:GetRoot()
  self.listenerKey = {}
  local btn_clickMask = self.component
  if btn_clickMask then
    if self.content.forceStatus == 1 then
      _DebugGuideLog("\228\184\141\231\169\191\233\128\143\239\188\140\229\188\186\229\136\182\231\130\185\229\135\187clickarea\229\140\186\229\159\159\239\188\140mask\229\140\186\229\159\159\231\130\185\229\135\187\230\151\160\230\149\136")
      btn_clickMask:setTouchable(true)
      btn_clickMask:setClickPass(false)
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_clickMask, UIEventType_Click, function(obj, context)
        if not self:IsAllowClick() then
          _DebugGuideLog("\229\128\146\232\174\161\230\151\182\229\134\133\231\166\129\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187")
          return
        end
        _DebugGuideLog("\231\130\185\229\135\187\233\129\174\231\189\169\229\140\186\229\159\159-\230\139\166\230\136\170")
      end)
      table.insert(self.listenerKey, {key = key, obj = btn_clickMask})
      return
    end
    if self.content.clickPassStatus == 1 then
      _DebugGuideLog("\233\128\143\228\188\160\229\136\176\228\184\139\230\150\185UI")
      btn_clickMask:setTouchable(false)
      btn_clickMask:setClickPass(true)
    else
      btn_clickMask:setTouchable(true)
      btn_clickMask:setClickPass(false)
      local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_clickMask, UIEventType_Click, function(obj, context)
        if not self:IsAllowClick() then
          _DebugGuideLog("\229\128\146\232\174\161\230\151\182\229\134\133\231\166\129\230\173\162\233\135\141\229\164\141\231\130\185\229\135\187")
          return
        end
        _DebugGuideLog("\231\130\185\229\135\187\233\129\174\231\189\169\229\140\186\229\159\159")
        local tb = {}
        tb.standby1 = self.stepData.meta.type
        tb.standby3 = 2
        if self.owner then
          local guideReport = GetInst("GuideReport")
          if self.content.clickSkipStatus == 1 then
            _DebugGuideLog("\232\183\179\232\191\135")
            tb.standby2 = self.stepData.stepIndex
            guideReport:ReportData("Skip", "click", tb)
            guideReport:ReportData("SkipGuide", "active", tb)
            self.owner:Skip()
            return
          end
          guideReport:ReportData("Next", "click", {
            standby1 = self.stepData.meta.type,
            standby2 = self.stepData.stepIndex
          })
          if container.DoFinish then
            _DebugGuideLog("\231\137\185\230\174\138\229\164\132\231\144\134\229\174\140\230\136\144")
            container:DoFinish()
          else
            _DebugGuideLog("\229\174\140\230\136\144")
            self.owner:Finish()
          end
        end
      end)
      table.insert(self.listenerKey, {key = key, obj = btn_clickMask})
    end
  else
    _DebugGuideLog("btn_mask \230\137\190\228\184\141\229\136\176", componentNode)
  end
end

function GuideComponent_ClickMask:Display()
  if self.component then
    self.component:setVisible(true)
  end
end

function GuideComponent_ClickMask:OnExitGuide()
  if self.listenerKey then
    for i, v in ipairs(self.listenerKey) do
      GetInst("MiniUIEventDispatcher"):removeEventListener(v.obj, v.key)
    end
  end
end
