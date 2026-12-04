local TeachingStepFrameNode = ClassEx("TeachingStepFrameNode")

function TeachingStepFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function TeachingStepFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function TeachingStepFrameNode:InitData()
  self.stepsData = {}
  self.totalData = nil
  self.messageId = nil
  self.baseTextHeight = 26
  self.baseRootHeight = 80
end

function TeachingStepFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.tipText = self.root:getChild("tipText")
    self.widgets.pageFrame = self.root:getChild("pageFrame")
    self.widgets.stepPrevBtn = self.root:getChild("stepPrevBtn")
    self.widgets.stepNextBtn = self.root:getChild("stepNextBtn")
  end
  if self.widgets.pageFrame then
    self.dotList = self.widgets.pageFrame:getChild("dotList")
    if self.dotList then
      local srollpane = self.dotList:getScrollPane()
      if srollpane and srollpane.setTouchable then
        srollpane:setTouchable(false)
        srollpane:setMouseWheelEnabled(false)
      end
    end
  end
  self.stepPrevBtnEnable = true
  self.stepNextBtnEnbale = true
  self:RegisterEvents()
  self.currentStepPage = 1
end

function TeachingStepFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.totalData = nil
end

function TeachingStepFrameNode:RegisterEvents()
  if self.widgets.stepPrevBtn then
    self.click_step_prev_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.stepPrevBtn, UIEventType_Click, function(obj, context)
      if not self.stepPrevBtnEnable then
        return
      end
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.data_event.report_step_prev)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.refresh_teaching_content_event, self.totalData, self.currentStepPage - 1)
    end)
  end
  if self.widgets.stepNextBtn then
    self.click_step_next_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.stepNextBtn, UIEventType_Click, function(obj, context)
      if not self.stepNextBtnEnbale then
        return
      end
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.data_event.report_step_next)
      GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.refresh_teaching_content_event, self.totalData, self.currentStepPage + 1)
    end)
  end
  if self.dotList then
    GetInst("MiniUIComponents"):setCallback(self.dotList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ListItemRenderer then
        self:ListItemRenderer(comp, idx, obj)
      end
    end)
  end
end

function TeachingStepFrameNode:UnRegisterEvents()
  if self.widgets.stepNextBtn and self.click_step_next_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.stepNextBtn, self.click_step_next_key)
  end
  if self.widgets.stepPrevBtn and self.click_step_prev_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.stepPrevBtn, self.click_step_prev_key)
  end
end

function TeachingStepFrameNode:SetStepPrevBtn(enbale)
  if self.widgets.stepPrevBtn then
    self.stepPrevBtnEnable = enbale
    local btnIcon = self.widgets.stepPrevBtn:getChild("icon")
    if btnIcon then
      if self.stepPrevBtnEnable then
        btnIcon:setURL("ui://ugc_teaching/image/step_btn_icon")
        btnIcon:setScaleX(-1)
      else
        btnIcon:setURL("ui://ugc_teaching/image/step_btn_icon_gray")
        btnIcon:setScaleX(1)
      end
    end
  end
end

function TeachingStepFrameNode:SetStepNextBtn(enbale)
  if self.widgets.stepNextBtn then
    self.stepNextBtnEnbale = enbale
    local btnIcon = self.widgets.stepNextBtn:getChild("icon")
    if btnIcon then
      if self.stepNextBtnEnbale then
        btnIcon:setURL("ui://ugc_teaching/image/step_btn_icon")
        btnIcon:setScaleX(1)
      else
        btnIcon:setURL("ui://ugc_teaching/image/step_btn_icon_gray")
        btnIcon:setScaleX(-1)
      end
    end
  end
end

function TeachingStepFrameNode:IsShowStepNextBtn(enbale)
  if self.widgets.stepNextBtn then
    self.widgets.stepNextBtn:setVisible(enbale)
  end
end

function TeachingStepFrameNode:IsShowStepPrevBtn(enbale)
  if self.widgets.stepPrevBtn then
    self.widgets.stepPrevBtn:setVisible(enbale)
  end
end

function TeachingStepFrameNode:IsShowStepDot(enbale)
  if self.widgets.pageFrame then
    self.widgets.pageFrame:setVisible(enbale)
  end
end

function TeachingStepFrameNode:RefreshStepDot()
  if self.dotList then
    local dotNum = #self.stepsData
    if self.currentStepPage >= 1 and dotNum >= self.currentStepPage then
      self.dotList:setNumItems(dotNum)
    else
      MiniLog("TeachingStepFrameNode RefreshStepDot : the current step page out of step list length")
    end
  end
end

function TeachingStepFrameNode:ListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  if item then
    local icon = item:getChild("icon")
    if idx + 1 == self.currentStepPage then
      icon:setURL("ui://ugc_teaching/image/dot_white")
    else
      icon:setURL("ui://ugc_teaching/image/dot_gray")
    end
  end
end

function TeachingStepFrameNode:ChangeStepPage(num)
  self.currentStepPage = self.currentStepPage + num
  self:SetStepText()
  self:RefreshStepDot()
  self:IsShowStepDot(true)
  if self.dotList then
    local dotNum = #self.stepsData
    if self.currentStepPage == 1 and dotNum == 1 then
      self:SetStepNextBtn(false)
      self:SetStepPrevBtn(false)
      self:IsShowStepNextBtn(false)
      self:IsShowStepPrevBtn(false)
      self:IsShowStepDot(false)
    elseif self.currentStepPage == 1 and 2 <= dotNum then
      self:SetStepNextBtn(true)
      self:SetStepPrevBtn(false)
      self:IsShowStepNextBtn(true)
      self:IsShowStepPrevBtn(true)
    elseif self.currentStepPage > 1 and dotNum > self.currentStepPage then
      self:SetStepNextBtn(true)
      self:SetStepPrevBtn(true)
      self:IsShowStepNextBtn(true)
      self:IsShowStepPrevBtn(true)
    elseif self.currentStepPage == dotNum then
      self:SetStepNextBtn(false)
      self:SetStepPrevBtn(true)
      self:IsShowStepNextBtn(true)
      self:IsShowStepPrevBtn(true)
    else
      MiniLog("TeachingStepFrameNode ChangeStepPage : the current step page or list item with wrong number")
    end
    if self.currentStepPage >= 1 and dotNum >= self.currentStepPage then
      self.dotList:scrollToView(self.currentStepPage - 1, false)
    end
  end
end

function TeachingStepFrameNode:SetStepText()
  if self.widgets.tipText and self.stepsData[self.currentStepPage] then
    self.widgets.tipText:setText(self.stepsData[self.currentStepPage].tips)
    local size = self.widgets.tipText:getSize()
    if size.height < self.baseTextHeight then
      size.height = self.baseTextHeight
      self.widgets.tipText:setSize(size.width, size.height)
    end
    if self.widgets.stepNextBtn and self.widgets.stepPrevBtn then
      self.widgets.stepPrevBtn:setPosition(self.widgets.stepPrevBtn:getPosition().x, self.widgets.tipText:getPosition().y + size.height / 2)
      self.widgets.stepNextBtn:setPosition(self.widgets.stepNextBtn:getPosition().x, self.widgets.tipText:getPosition().y + size.height / 2)
    end
    local offsetSize = size
    offsetSize.height = size.height - self.baseTextHeight
    offsetSize.width = 0
    if self.root then
      local rootSize = self.root:getSize()
      self.root:setSize(rootSize.width, self.baseRootHeight + offsetSize.height)
    end
    GetInst("TeachingEventHandler"):dispatcher(TeachingDef.ui_event.change_dlg_size, offsetSize)
  end
end

function TeachingStepFrameNode:RefreshStepFrame(data, index)
  self.stepsData = data.course
  self.totalData = data
  self.currentStepPage = index
  self.messageId = data.id
  self:ChangeStepPage(0)
end
