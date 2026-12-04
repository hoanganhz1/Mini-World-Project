local VisualCodeInput = ClassEx("VisualCodeInput", ClassList.VisualCodeContainer)

function VisualCodeInput:Init()
end

function VisualCodeInput:SetText(strText)
  if self.text then
    if type(strText) == "string" then
      strText = "\"" .. strText .. "\""
    end
    self.text:setText(strText or "")
    self:ChangeText()
  end
end

function VisualCodeInput:CreateNode(cfg)
  self.uiNode = UIPackage:createObject("ugc_visualcode", "inputBase")
  self.uiNode:setName(cfg.name or "")
  self.uiNode:setPivot(0, 0, true)
  self.text = self.uiNode:getChild("text")
  self.inputBg = self.uiNode:getChild("inputBg")
  self.bgHeight = self:GetSize().height
  self.inputBg:setPosition(0, 0)
  local text = cfg.value
  self:SetText(text)
  VisualCodeInput.super.CreateNode(self, cfg)
end

function VisualCodeInput:ChangeText()
  if not self.text:isVisible() then
    return
  end
  local size = self.text:getSize()
  local width = 48
  if size.width >= 12 then
    width = size.width + 36
  end
  self:SetSize(width, self.bgHeight)
  self.text:setPosition(width / 2, self.bgHeight / 2)
  if self.isSelected then
    self.inputBg:setSize(width + 8, self.bgHeight + 8)
  else
    self.inputBg:setSize(width, self.bgHeight)
  end
  if self.owner then
    self:AutoRefreshRoot()
  end
end

function VisualCodeInput:OnShowBlock()
  VisualCodeInput.super.OnShowBlock(self)
  self.text:setVisible(false)
  self.inputBg:setVisible(false)
  self:SetIsSelected(false)
end

function VisualCodeInput:OnHideBlock()
  VisualCodeInput.super.OnHideBlock(self)
  self.inputBg:setVisible(true)
  self.text:setVisible(true)
  self:ResetBg()
  self.isSelected = true
  self:SetIsSelected(false)
end

function VisualCodeInput:ResetBg()
  local size = self:GetSize()
  self.inputBg:setSize(size.width, size.height)
  self.inputBg:setPosition(0, 0)
  self.inputBg:setScale(1, 1)
end

function VisualCodeInput:SetSelectedParams(params)
  if not VisualCodeInput.super.SetSelectedParams(self, params) then
    local data = GetInst("VisualCodeDataManager"):GetParamInfo(self.cfg.paramid, params.valuetype, params.value)
    self:SetText(data.desc)
    self.value = data.desc
    if data.param == nil then
      self:SetLocalData(params.value, nil, params.valuetype)
    else
      self:SetLocalData(data.param, params.value, params.valuetype)
    end
  end
end

function VisualCodeInput:SetIsSelected(isSelected)
  if self.isSelected ~= isSelected then
    local size = self:GetSize()
    if self:IsHasBlock() then
      self.inputBg:setVisible(isSelected)
      if isSelected then
        self.inputBg:setIcon("ui://ugc_visualcode/input_select")
        local scale = (size.height + 8) / 48
        self.inputBg:setPosition(-4, -4)
        self.inputBg:setSize((size.width + 8) / scale, 48)
        self.inputBg:setScale(scale, scale)
      end
    else
      if isSelected then
        self.inputBg:setIcon("ui://ugc_visualcode/input_select")
        self.inputBg:setSize(size.width + 8, self.bgHeight + 8)
        self.inputBg:setPosition(-4, -4)
      else
        self.inputBg:setIcon("ui://ugc_visualcode/7")
        self.inputBg:setSize(size.width, self.bgHeight)
        self.inputBg:setPosition(0, 0)
      end
      self.inputBg:setScale(1, 1)
    end
    self.isSelected = isSelected
  end
end
