local MapEditRightFuncFrameNode = ClassEx("MapEditRightFuncFrameNode")

function MapEditRightFuncFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function MapEditRightFuncFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function MapEditRightFuncFrameNode:InitData()
  self.isShowAdjustmentProgress = false
end

function MapEditRightFuncFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.AdjustmentProgress = self.root:getChild("AdjustmentProgress")
    if self.widgets.AdjustmentProgress then
      self.widgets.progressBar = self.widgets.AdjustmentProgress:getChild("progress")
      self.widgets.numText = self.widgets.AdjustmentProgress:getChild("numText")
    end
    self.widgets.AdjustmentBtn = self.root:getChild("AdjustmentBtn")
    self.widgets.RevokeBtn = self.root:getChild("RevokeBtn")
    self.widgets.RevocationBtn = self.root:getChild("RevocationBtn")
  end
  self:RegisterEvents()
  self:OnAdjustmentBtnClicked()
end

function MapEditRightFuncFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function MapEditRightFuncFrameNode:RegisterEvents()
  if self.widgets.AdjustmentBtn then
    self.click_AdjustmentBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.AdjustmentBtn, UIEventType_Click, function(obj, context)
      self:OnAdjustmentBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.progressBar then
    self.progressBarKey = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.progressBar, UIEventType_Changed, function(obj, context)
      local dataValue = context:getDataValue()
      local adjustmentBarConfig = self.model.adjustmentBarConfig
      local progressVal = adjustmentBarConfig.distanceMin + math.floor(obj:getValue() / 100 * (adjustmentBarConfig.distanceMax - adjustmentBarConfig.distanceMin) + 0.5)
      self:UpdateAdjustmentProgressVal(progressVal)
      context:stopPropagation()
    end)
  end
  if self.widgets.RevokeBtn then
    self.click_RevokeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.RevokeBtn, UIEventType_Click, function(obj, context)
      self:OnRevokeBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.RevocationBtn then
    self.click_RevocationBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.RevocationBtn, UIEventType_Click, function(obj, context)
      self:OnRevocationBtnClicked()
      context:stopPropagation()
    end)
  end
end

function MapEditRightFuncFrameNode:UnRegisterEvents()
  if self.widgets.AdjustmentBtn and self.click_AdjustmentBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.AdjustmentBtn, self.click_AdjustmentBtn_key)
    self.click_AdjustmentBtn_key = nil
  end
  if self.widgets.RevokeBtn and self.click_RevokeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.RevokeBtn, self.click_RevokeBtn_key)
    self.click_RevokeBtn_key = nil
  end
  if self.widgets.RevocationBtn and self.click_RevocationBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.RevocationBtn, self.click_RevocationBtn_key)
    self.click_RevocationBtn_key = nil
  end
end

function MapEditRightFuncFrameNode:OnAdjustmentBtnClicked()
  if self.widgets.AdjustmentProgress then
    if self.isShowAdjustmentProgress then
      self.isShowAdjustmentProgress = false
      self.widgets.AdjustmentProgress:setVisible(false)
    else
      self.isShowAdjustmentProgress = true
      self.widgets.AdjustmentProgress:setVisible(true)
      local param = self.model:GetMapEditParam()
      if param then
        self:UpdateAdjustmentProgressVal(param.extraParam.distance)
      end
    end
  end
end

function MapEditRightFuncFrameNode:OnRevokeBtnClicked()
  local isSuceess = MapEditManager:RevokeCmd()
  if isSuceess then
    ShowGameTips(GetS(25056))
  end
  self:UpdateUnRevokeBtnState()
end

function MapEditRightFuncFrameNode:OnRevocationBtnClicked()
  local isSuceess = MapEditManager:RecoverCmd()
  if isSuceess then
    ShowGameTips(GetS(25055))
  end
  self:UpdateUnRevokeBtnState()
end

function MapEditRightFuncFrameNode:UpdateUnRevokeBtnState()
  if self.widgets.RevokeBtn then
    local bg = self.widgets.RevokeBtn:getChild("bg")
    local bg_forbidden = self.widgets.RevokeBtn:getChild("bg_forbidden")
    if MapEditManager:CanRevokeCmd() then
      if bg then
        bg:setVisible(true)
      end
      if bg_forbidden then
        bg_forbidden:setVisible(false)
      end
      self.widgets.RevokeBtn:setTouchable(true)
    else
      if bg then
        bg:setVisible(false)
      end
      if bg_forbidden then
        bg_forbidden:setVisible(true)
      end
      self.widgets.RevokeBtn:setTouchable(false)
    end
  end
  if self.widgets.RevocationBtn then
    local bg = self.widgets.RevocationBtn:getChild("bg")
    local bg_forbidden = self.widgets.RevocationBtn:getChild("bg_forbidden")
    if MapEditManager:CanRecoverCmd() then
      if bg then
        bg:setVisible(true)
      end
      if bg_forbidden then
        bg_forbidden:setVisible(false)
      end
      self.widgets.RevocationBtn:setTouchable(true)
    else
      if bg then
        bg:setVisible(false)
      end
      if bg_forbidden then
        bg_forbidden:setVisible(true)
      end
      self.widgets.RevocationBtn:setTouchable(false)
    end
  end
end

function MapEditRightFuncFrameNode:UpdateAdjustmentProgressVal(val)
  if not val or type(val) ~= "number" then
    return
  end
  local adjustmentBarConfig = self.model.adjustmentBarConfig
  if not adjustmentBarConfig then
    return
  end
  local progressValue
  if adjustmentBarConfig.distanceMax and adjustmentBarConfig.distanceMin then
    if val > adjustmentBarConfig.distanceMax then
      val = adjustmentBarConfig.distanceMax
    elseif val < adjustmentBarConfig.distanceMin then
      val = adjustmentBarConfig.distanceMin
    end
    progressValue = math.floor((val - adjustmentBarConfig.distanceMin) / (adjustmentBarConfig.distanceMax - adjustmentBarConfig.distanceMin) * 100 + 0.5)
  end
  if self.widgets.numText then
    self.widgets.numText:setText(tostring(val))
  end
  if self.widgets.progressBar and progressValue then
    self.widgets.progressBar:setValue(progressValue)
  end
  local param = self.model:GetMapEditParam()
  if param then
    param.extraParam.distance = val
    self.parent:TryRefreshEditParam(param)
  end
end

function MapEditRightFuncFrameNode:WheelSetAdjustmentBar(val)
  if not val or type(val) ~= "number" then
    return
  end
  local adjustmentBarConfig = self.model.adjustmentBarConfig
  if not adjustmentBarConfig then
    return
  end
  local param = self.model:GetMapEditParam()
  if not param then
    return
  end
  val = param.extraParam.distance + val
  local progressValue
  if adjustmentBarConfig.distanceMax and adjustmentBarConfig.distanceMin then
    if val > adjustmentBarConfig.distanceMax then
      val = adjustmentBarConfig.distanceMax
    elseif val < adjustmentBarConfig.distanceMin then
      val = adjustmentBarConfig.distanceMin
    end
    progressValue = math.floor((val - adjustmentBarConfig.distanceMin) / (adjustmentBarConfig.distanceMax - adjustmentBarConfig.distanceMin) * 100 + 0.5)
  end
  param.extraParam.distance = val
  self.parent:TryRefreshEditParam(param)
  if self.widgets.numText then
    self.widgets.numText:setText(tostring(val))
  end
  if self.widgets.progressBar and progressValue then
    self.widgets.progressBar:setValue(progressValue)
  end
end
