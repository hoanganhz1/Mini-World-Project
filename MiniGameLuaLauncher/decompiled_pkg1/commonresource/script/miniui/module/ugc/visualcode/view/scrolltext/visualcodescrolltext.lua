local VisualCodeScrollText = ClassEx("VisualCodeScrollText")

function VisualCodeScrollText:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.widthFromText = param.widthFromText
    self:InitUI()
  end
end

function VisualCodeScrollText:InitUI()
  self.widget = {}
  if self.rootNode then
    self.widget.scrollList = self.rootNode:getChild("list")
    if self.widget.scrollList then
      self.widget.scrollListItem = self.widget.scrollList:getChildAt(0)
      self.widget.name = self.widget.scrollListItem:getChild("title")
    end
    self.enable = false
    if not self.schedulerKey then
      self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
        self:DealScrollText()
      end, 0.1, 1000000, nil, false)
    end
    self.scrollTextSpeed = 0.8
    self.scrollTextDirection = 0
    self.scrollTextTime = 0
    GetInst("MiniUIEventDispatcher"):addEventListener(self.rootNode, UIEventType_Exit, function()
      if self.schedulerKey then
        GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
        self.schedulerKey = nil
      end
    end)
  end
end

function VisualCodeScrollText:SetText(nameTxt)
  if self.widget.name then
    self.widget.name:setText(nameTxt)
  end
  self:DealScrollTextAlign()
end

function VisualCodeScrollText:SetEnable(bEn)
  self.enable = bEn
end

function VisualCodeScrollText:DealScrollText()
  if self.enable and self.widget.scrollListItem then
    local width = self.widget.scrollListItem:getWidth()
    if self.widthFromText then
      width = self.widget.name:getWidth()
    end
    local listwidth = self.widget.scrollList:getWidth()
    if width < listwidth then
      return
    end
    if self.scrollTextTime > 0 then
      self.scrollTextTime = self.scrollTextTime - 1
      return
    end
    local pos = self.widget.scrollListItem:getPosition()
    local x = pos.x
    if self.scrollTextDirection == 0 then
      x = pos.x - self.scrollTextSpeed
    else
      x = pos.x + self.scrollTextSpeed
    end
    if x <= listwidth - width then
      self.scrollTextDirection = 1
      self.scrollTextTime = 15
      x = listwidth - width
    elseif 0 <= x then
      self.scrollTextDirection = 0
      self.scrollTextTime = 15
      x = 0
    end
    self.widget.scrollListItem:setPosition(x, pos.y)
  end
end

function VisualCodeScrollText:DealScrollTextAlign()
  if self.widget.scrollListItem then
    self.widget.scrollListItem:setPosition(0, 0)
    local width = self.widget.scrollListItem:getWidth()
    local listwidth = self.widget.scrollList:getWidth()
    if width < listwidth then
      if 1 ~= self.widget.scrollList:getAlign() then
        self.widget.scrollList:setAlign(1)
      end
    else
      if 0 ~= self.widget.scrollList:getAlign() then
        self.widget.scrollList:setAlign(0)
      end
      self.scrollTextSpeed = 1 * width / listwidth
    end
  end
end

function VisualCodeScrollText:OnRemove()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end
