local SettingMenuTips = ClassEx("SettingMenuTips")

function SettingMenuTips:Create(param)
  return ClassList.SettingMenuTips.new(param)
end

function SettingMenuTips:Init(param)
  self.parent = param.parent
  self.mask = param.mask
  self.padding = 16
  self.onelineSize = {
    width = 392 - self.padding * 2,
    height = 30
  }
  self:RegisetEvent()
  self:CreateFuiNode()
  self:LinkUI()
end

function SettingMenuTips:OnShow(param)
  if not param then
    return
  end
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:UpdateText(param.text)
  self:UpdateUI(param.pos)
  if self.mask then
    self.mask:setVisible(true)
  end
end

function SettingMenuTips:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  if self.mask then
    self.mask:setVisible(false)
  end
end

function SettingMenuTips:OnRemove()
  self:UnRegisetEvent()
end

function SettingMenuTips:SetTipsType(ty)
  self._tipsType = ty
end

function SettingMenuTips:CreateFuiNode()
  local menuTips = UIPackage:createObject("ugc_resourcesidebar", "menuTips")
  self.mainPanel = menuTips
  if self.parent then
    self.parent:addChild(menuTips)
  end
  self.mainPanel:setName("settingMenuTips")
  self.mainPanel:setVisible(false)
end

function SettingMenuTips:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.text = self.mainPanel:getChild("title")
  self.widgets.hackText = self.mainPanel:getChild("widthHacker")
  self.widgets.triImg = self.mainPanel:getChild("triImg")
end

function SettingMenuTips:UpdateText(text)
  self.widgets.hackText:setText(text)
  local oneLineSize = self.widgets.hackText:getSize()
  local lineNum = math.ceil(oneLineSize.width / self.onelineSize.width)
  local textHeight = lineNum * self.onelineSize.height
  local realOneLineWidth = self.onelineSize.width
  if lineNum == 1 then
    realOneLineWidth = oneLineSize.width
  end
  self.mainPanel:setSize(self.padding * 2 + realOneLineWidth, self.padding * 2 + textHeight)
  self.widgets.text:setText(text)
  self.widgets.text:setSize(realOneLineWidth, textHeight)
  self.widgets.text:setPosition(self.padding, self.padding)
end

function SettingMenuTips:UpdateUI(pos)
  local size = self.mainPanel:getSize()
  local triSize = self.widgets.triImg:getSize()
  local padding = 0
  local top = pos.y - size.height - triSize.height - padding
  local resPos = {x = 0, y = 0}
  local resTriPos = {x = 0, y = 0}
  if 0 < top then
    resPos = {
      x = pos.x - size.width / 2,
      y = top
    }
    resTriPos = {
      x = size.width / 2,
      y = size.height
    }
    self.widgets.triImg:setRotation(90)
  else
    resPos = {
      x = pos.x - size.width / 2,
      y = pos.y + padding + triSize.height / 2
    }
    resTriPos = {
      x = size.width / 2,
      y = 0
    }
    self.widgets.triImg:setRotation(270)
  end
  if self.parent then
    local pivotFlag = self.parent:isPivotAsAnchor()
    if pivotFlag then
      self.parent:setPivotAsAnchor(false)
    end
    resPos = self.parent:globalToLocal(resPos)
    self.parent:setPivotAsAnchor(pivotFlag)
  end
  self.mainPanel:setPosition(resPos.x, resPos.y)
  self.widgets.triImg:setPosition(resTriPos.x, resTriPos.y)
end

function SettingMenuTips:RegisetEvent()
  self.eveKeyMainPanelClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.mainPanel, UIEventType_Click, function(obj, context)
    self:OnMainPanelClick(obj, context)
  end)
end

function SettingMenuTips:UnRegisetEvent()
  if self.eveKeyMainPanelClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.mainPanel, self.eveKeyMainPanelClick)
    self.eveKeyMainPanelClick = nil
  end
end

function SettingMenuTips:IsVisible()
  if self.mainPanel then
    return self.mainPanel:isVisible()
  end
  return false
end

function SettingMenuTips:OnMainPanelClick(obj, context)
  self:OnHide()
end
