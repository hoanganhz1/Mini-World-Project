local MapEditAreaLeftFrameNode = ClassEx("MapEditAreaLeftFrameNode")

function MapEditAreaLeftFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function MapEditAreaLeftFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function MapEditAreaLeftFrameNode:InitData()
end

function MapEditAreaLeftFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.cancelAreaBtn = self.root:getChild("cancelAreaBtn")
    self.widgets.cancelEndpointBtn = self.root:getChild("cancelEndpointBtn")
    self.widgets.longNumText = self.root:getChild("longNum")
    self.widgets.widthNumText = self.root:getChild("widthNum")
    self.widgets.heightNumText = self.root:getChild("heightNum")
  end
  self:RegisterEvents()
end

function MapEditAreaLeftFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
end

function MapEditAreaLeftFrameNode:RegisterEvents()
  if self.widgets.cancelAreaBtn then
    self.click_cancelAreaBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cancelAreaBtn, UIEventType_Click, function(obj, context)
      self:CancelAreaBtnClicked()
      context:stopPropagation()
    end)
  end
  if self.widgets.cancelEndpointBtn then
    self.click_cancelEndpointBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cancelEndpointBtn, UIEventType_Click, function(obj, context)
      self:CancelEndpointBtnClicked()
      context:stopPropagation()
    end)
  end
end

function MapEditAreaLeftFrameNode:UnRegisterEvents()
  if self.widgets.cancelAreaBtn and self.click_cancelAreaBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cancelAreaBtn, self.click_cancelAreaBtn_key)
    self.click_cancelAreaBtn_key = nil
  end
  if self.widgets.cancelEndpointBtn and self.click_cancelEndpointBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cancelEndpointBtn, self.click_cancelEndpointBtn_key)
    self.click_cancelEndpointBtn_key = nil
  end
end

function MapEditAreaLeftFrameNode:RefreshAreaPage(length, width, height)
  if self.widgets.longNumText then
    self.widgets.longNumText:setText(tostring(length))
  end
  if self.widgets.widthNumText then
    self.widgets.widthNumText:setText(tostring(width))
  end
  if self.widgets.heightNumText then
    self.widgets.heightNumText:setText(tostring(height))
  end
end

function MapEditAreaLeftFrameNode:CancelAreaBtnClicked()
  local isSuceess = MapEditManager:CancelSelectArea()
  if isSuceess then
    ShowGameTips(GetS(25049))
  end
  self.parent:ResetFunctionBtnState()
end

function MapEditAreaLeftFrameNode:CancelEndpointBtnClicked()
  MapEditManager:CancelSelectEndPos()
  self.parent:ResetFunctionBtnState()
end
