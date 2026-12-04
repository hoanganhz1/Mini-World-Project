local AIBlockInputColor = ClassEx("AIBlockInputColor", ClassList.AIBlockContainer)

function AIBlockInputColor:Init()
end

function AIBlockInputColor:CreateUI(cfg)
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.uiNode = UIPackage:createObject("ugc_visualcode", "block")
  self.bg = self.uiNode:getChild("bgStroke")
  self.bgStroke = self.uiNode:getChild("bg")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.bg:setIcon("ui://ugc_visualcode/param_var")
  self.bgStroke:setIcon("ui://ugc_visualcode/param_var")
  if cfg.value then
    self.bgColor = IntToColor(tonumber(cfg.value))
  end
  if self.bgColor == nil then
    self.bgColor = cc.c3b(255, 255, 255)
  end
  self:SetLocalData(string.format("0x%x", tonumber(cfg.value)), cfg.valuetype)
  self.strokeColor = cc.c3b(255, 255, 255)
  self.bg:setColor(self.bgColor)
  self.bgStroke:setColor(self.strokeColor)
  local width = 64
  local height = 40
  local scale = (height - self.lineWidth * 2) / 40
  self.bg:setSize((width - self.lineWidth * 2) / scale, 40)
  self.bg:setScale(scale, scale)
  self.bg:setPosition(self.lineWidth, self.lineWidth)
  scale = height / 40
  self.bgStroke:setSize(width / scale, 40)
  self.bgStroke:setScale(scale, scale)
  self.bgStroke:setPosition(0, 0)
  self:SetSize(width, height)
  AIBlockInputColor.super.CreateUI(self, cfg)
end

function AIBlockInputColor:OnShowBlock()
  AIBlockInputColor.super.OnShowBlock(self)
  self.bg:setVisible(false)
  self.bgStroke:setVisible(false)
  self:SetIsSelected(false)
end

function AIBlockInputColor:OnHideBlock()
  AIBlockInputColor.super.OnHideBlock(self)
  self.bg:setVisible(true)
  self.bgStroke:setVisible(true)
  self:ResetBg()
  self.isSelected = true
  self:SetIsSelected(false)
end

function AIBlockInputColor:ResetBg()
  local size = self:GetSize()
  self.bgStroke:setSize(size.width, size.height)
  self.bgStroke:setPosition(64, 40)
  self.bgStroke:setScale(1, 1)
end

function AIBlockInputColor:SetSelectedParams(params)
  local endFlg, cmdList = AIBlockInputColor.super.SetSelectedParams(self, params)
  if not endFlg then
    local cfg = self.cfg
    local oldValue = {}
    oldValue.valuetype = cfg.valuetype
    oldValue.value = cfg.value
    local param = {}
    param.uuid = self:GetUUID()
    param.oldValue = oldValue
    param.newValue = AIEditorCmdSetParam
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdSetParam.new(param))
  end
  cmdList:Commit()
end

function AIBlockInputColor:SetSelectedParamsEx(params)
  if tonumber(params.value) == nil then
    return
  end
  self.cfg.valuetype = params.valuetype
  self.cfg.value = string.format("0x%x", tonumber(params.value))
  self.bg:setColor(IntToColor(tonumber(params.value)))
  self:SetLocalData(self.cfg.value, params.valuetype)
end

function AIBlockInputColor:SetIsSelected(isSelected)
  if self.isSelected ~= isSelected then
    if self:IsHasBlock() then
      self.bgStroke:setVisible(isSelected)
      if isSelected then
        local size = self:GetSize()
        local scale = (size.height + 8) / 40
        self.bgStroke:setPosition(-4, -4)
        self.bgStroke:setSize((size.width + 8) / scale, 40)
        self.bgStroke:setScale(scale, scale)
      end
    elseif isSelected then
      self.bgStroke:setSize(72 - self.lineWidth * 2, 48 - self.lineWidth * 2)
      self.bgStroke:setPosition(-self.lineWidth, -self.lineWidth)
      self.bgStroke:setColor(cc.c3b(255, 255, 255))
    else
      self.bgStroke:setSize(64, 40)
      self.bgStroke:setPosition(0, 0)
      self.bgStroke:setColor(self.strokeColor)
    end
    self.isSelected = isSelected
  end
end

function AIBlockInputColor:GetValue()
  return self.value or tostring(self.cfg.value)
end
