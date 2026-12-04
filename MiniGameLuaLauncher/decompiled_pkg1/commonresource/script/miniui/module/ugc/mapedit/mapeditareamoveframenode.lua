local MapEditAreaMoveFrameNode = ClassEx("MapEditAreaMoveFrameNode")

function MapEditAreaMoveFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function MapEditAreaMoveFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function MapEditAreaMoveFrameNode:InitData()
  self.progressItemKeys = {}
end

function MapEditAreaMoveFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.progressX = self.root:getChild("progressX")
    self.widgets.progressY = self.root:getChild("progressY")
    self.widgets.progressZ = self.root:getChild("progressZ")
    self.widgets.clockwiseBtn = self.root:getChild("clockwiseBtn")
    self.widgets.anticlockwiseBtn = self.root:getChild("anticlockwiseBtn")
    self.widgets.okBtn = self.root:getChild("okBtn")
    self.widgets.cancelBtn = self.root:getChild("cancelBtn")
  end
  self:RegisterEvents()
end

function MapEditAreaMoveFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function MapEditAreaMoveFrameNode:RegisterEvents()
  if self.widgets.clockwiseBtn then
    self.click_clockwiseBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.clockwiseBtn, UIEventType_Click, function(obj, context)
      self:OnClockwiseBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.anticlockwiseBtn then
    self.click_anticlockwiseBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.anticlockwiseBtn, UIEventType_Click, function(obj, context)
      self:OnAnticlockwiseBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.okBtn then
    self.click_okBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.okBtn, UIEventType_Click, function(obj, context)
      self:OnSureBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.cancelBtn then
    self.click_cancelBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cancelBtn, UIEventType_Click, function(obj, context)
      self:OnCancelBtnClicked()
      context:stopPropagation()
    end)
  end
  self:RegisterProgressItem(self.widgets.progressX, self.model.area.moveDefaultParam.bar1)
  self:RegisterProgressItem(self.widgets.progressY, self.model.area.moveDefaultParam.bar2)
  self:RegisterProgressItem(self.widgets.progressZ, self.model.area.moveDefaultParam.bar3)
end

function MapEditAreaMoveFrameNode:UnRegisterEvents()
  if self.widgets.clockwiseBtn and self.click_clockwiseBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.clockwiseBtn, self.click_clockwiseBtn_key)
    self.click_clockwiseBtn_key = nil
  end
  if self.widgets.anticlockwiseBtn and self.click_anticlockwiseBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.anticlockwiseBtn, self.click_anticlockwiseBtn_key)
    self.click_anticlockwiseBtn_key = nil
  end
  if self.widgets.okBtn and self.click_okBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.okBtn, self.click_okBtn_key)
    self.click_okBtn_key = nil
  end
  if self.widgets.cancelBtn and self.click_cancelBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cancelBtn, self.click_cancelBtn_key)
    self.click_cancelBtn_key = nil
  end
  for key, value in pairs(self.progressItemKeys) do
    if type(value) == "table" then
      for k, v in pairs(value) do
        GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
      end
    end
  end
  self.progressItemKeys = {}
end

function MapEditAreaMoveFrameNode:RefreshAreaMovePage()
  local paramData = self.model:GetMapEditParam()
  self:UpdateProgressItemVal(self.widgets.progressX, paramData.extraParam.offsetX)
  self:UpdateProgressItemVal(self.widgets.progressY, paramData.extraParam.offsetY)
  self:UpdateProgressItemVal(self.widgets.progressZ, paramData.extraParam.offsetZ)
end

function MapEditAreaMoveFrameNode:OnClockwiseBtnClicked()
  self.parent:ClockwiseRotateBtnClicked()
end

function MapEditAreaMoveFrameNode:OnAnticlockwiseBtnClicked()
  self.parent:CounterClockwiseRotateBtnClicked()
end

function MapEditAreaMoveFrameNode:OnSureBtnClicked()
  self.parent:ConfirmBtnClicked()
end

function MapEditAreaMoveFrameNode:OnCancelBtnClicked()
  self.parent:CancelBtnClicked()
end

function MapEditAreaMoveFrameNode:RegisterProgressItem(item, itemData)
  if not item or not itemData then
    return
  end
  self:UnRegisterProgressItem(item)
  item:setCustomData(itemData)
  self.progressItemKeys[item] = {}
  local nameText = item:getChild("lbl_name")
  if nameText then
    if itemData.name then
      nameText:setText(itemData.name)
    else
      nameText:setText("")
    end
  end
  local progressBar = item:getChild("progressBar")
  if progressBar then
    self.progressItemKeys[item][progressBar] = GetInst("MiniUIEventDispatcher"):addEventListener(progressBar, UIEventType_Changed, function(obj, context)
      local dataValue = context:getDataValue()
      local progressVal = itemData.minVal + math.floor(obj:getValue() / 100 * (itemData.maxVal - itemData.minVal) + 0.5)
      self:UpdateProgressItemVal(item, progressVal)
      context:stopPropagation()
    end)
  end
  local leftBtn = item:getChild("btn_left")
  if leftBtn then
    self.progressItemKeys[item][leftBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(leftBtn, UIEventType_Click, function(obj, context)
      local param = self.model:GetMapEditParam()
      if param and itemData.type then
        self:UpdateProgressItemVal(item, param.extraParam[itemData.type] - 1)
      end
      context:stopPropagation()
    end)
  end
  local rightBtn = item:getChild("btn_right")
  if rightBtn then
    self.progressItemKeys[item][rightBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(rightBtn, UIEventType_Click, function(obj, context)
      local param = self.model:GetMapEditParam()
      if param and itemData.type then
        self:UpdateProgressItemVal(item, param.extraParam[itemData.type] + 1)
      end
      context:stopPropagation()
    end)
  end
  local param = self.model:GetMapEditParam()
  if param and itemData.type then
    self:UpdateProgressItemVal(item, param.extraParam[itemData.type])
  end
end

function MapEditAreaMoveFrameNode:UpdateProgressItemVal(item, val)
  if not item or not val then
    return
  end
  local itemData = item:getCustomData()
  if not itemData then
    return
  end
  local progressValue
  if itemData.maxVal and itemData.minVal then
    if val > itemData.maxVal then
      val = itemData.maxVal
    elseif val < itemData.minVal then
      val = itemData.minVal
    end
    progressValue = math.floor((val - itemData.minVal) / (itemData.maxVal - itemData.minVal) * 100 + 0.5)
  end
  local numText = item:getChild("lbl_num")
  if numText then
    numText:setText(tostring(val))
  end
  local progressBar = item:getChild("progressBar")
  if progressBar and progressValue then
    progressBar:setValue(progressValue)
  end
  local param = self.model:GetMapEditParam()
  if param and itemData.type then
    param.extraParam[itemData.type] = val
    self.parent:TryRefreshEditParam(param)
  end
end

function MapEditAreaMoveFrameNode:UnRegisterProgressItem(item)
  if not item then
    return
  end
  if not self.progressItemKeys[item] then
    return
  end
  local progressBar = item:getChild("progressBar")
  if progressBar and self.progressItemKeys[item][progressBar] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(progressBar, self.progressItemKeys[item][progressBar])
  end
  local leftBtn = item:getChild("btn_left")
  if leftBtn and self.progressItemKeys[item][leftBtn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(leftBtn, self.progressItemKeys[item][leftBtn])
  end
  local rightBtn = item:getChild("btn_right")
  if rightBtn and self.progressItemKeys[item][rightBtn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(rightBtn, self.progressItemKeys[item][rightBtn])
  end
  self.progressItemKeys[item] = nil
end
