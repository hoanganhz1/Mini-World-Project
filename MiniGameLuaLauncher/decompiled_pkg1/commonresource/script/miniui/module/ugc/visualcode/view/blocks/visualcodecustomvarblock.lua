local VisualCodeCustomVarBlock = ClassEx("VisualCodeCustomVarBlock", ClassList.VisualCodeBlock)

function VisualCodeCustomVarBlock:Init()
end

function VisualCodeCustomVarBlock:OnInit()
  self.outputIsBool = false
  self.iscloud = false
  self.isPrivate = false
  self.isPrivateParent = false
end

function VisualCodeCustomVarBlock:CreateNode(cfg)
  if cfg.output ~= nil then
    self.outputIsBool = cfg.output == VisualCodeDef.blockUIDef.BOOL_TYPE or cfg.output == VisualCodeDef.blockUIDef.BOOL_GROUP_TYPE
  end
  if cfg.value then
    if self.previewData then
      if self.previewData.varInfo[tostring(cfg.value)] and cfg.params[1] then
        cfg.params[1][1].value = self.previewData.varInfo[tostring(cfg.value)].name
      end
      VisualCodeCustomVarBlock.super.CreateNode(self, cfg)
      return
    end
    local varData = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(cfg.value)
    if varData then
      self.varName = varData.name
      self.iscloud = varData.iscloud
      self.isPrivate = varData.scope
      self.checktype = varData.checktype
      if self.iscloud == nil then
        self.iscloud = false
      end
      if cfg.params[1] then
        cfg.params[1][1].value = varData.name
      end
    end
  else
    self.isPrivateParent = true
    if cfg.tempVarId and self.isTemplate then
      local varData = GetInst("VisualCodeSelectorVarlibData"):GetVarlibDef(cfg.tempVarId)
      if varData then
        self.iscloud = varData.iscloud
        if self.iscloud == nil then
          self.iscloud = false
        end
      end
    end
  end
  VisualCodeCustomVarBlock.super.CreateNode(self, cfg)
end

function VisualCodeCustomVarBlock:OnCreate(cfg)
  if self.iscloud then
    self.couldIcon = GLoader:create()
    self.couldIcon:setIcon("ui://ugc_visualcode/flag_var_cloud")
    self.couldIcon:setSize(24, 24)
    self.couldIcon:setPivot(1, 0.5, true)
    self.uiNode:addChild(self.couldIcon)
  end
end

function VisualCodeCustomVarBlock:DealSpecial(visualNode)
  if self.isPrivateParent and visualNode.SetCheckSpecialBlockFn and visualNode.GetCheck and visualNode:GetCheck() == VisualCodeDef.blockUIDef.PRIVATE_VAR_TYPE then
    visualNode:SetCheckSpecialBlockFn(cc.handler(self, self.CheckSpecialBlock))
  end
end

function VisualCodeCustomVarBlock:GetPrivateCheckType()
  return self.checktype
end

function VisualCodeCustomVarBlock:CheckSpecialBlock(triggerBlock, container)
  if triggerBlock then
    if triggerBlock.GetPrivateCheckType then
      local checktype = triggerBlock:GetPrivateCheckType()
      return checktype == self.cfg.output
    end
  else
    return nil
  end
  return false
end

function VisualCodeCustomVarBlock:GetIsPrivate()
  return self.isPrivate
end

function VisualCodeCustomVarBlock:SetVarName(name)
  if self.paramNodeList and self.paramNodeList[1] and self.paramNodeList[1][1] and self.paramNodeList[1][1].SetText then
    self.paramNodeList[1][1]:SetText(name)
    self:AutoRefreshRoot()
  end
end

function VisualCodeCustomVarBlock:SetIscloud(iscloud)
  self.iscloud = iscloud
  if self.couldIcon then
    self.couldIcon:setVisible(iscloud)
  elseif iscloud then
    self:OnCreate()
    self:Refresh()
  end
end

function VisualCodeCustomVarBlock:InitBg(cfg)
  self.bg = self.uiNode:getChild("bg")
  self.bgStroke = self.uiNode:getChild("bgStroke")
  if self.outputIsBool then
    self:SetBg("ui://ugc_visualcode/10")
    self:SetBgColor(self.strokeColor, self.color)
  else
    self:SetBg("ui://ugc_visualcode/12")
    self:SetBgColor(self.strokeColor, self.color)
  end
end

function VisualCodeCustomVarBlock:Refresh()
  local beginWidth, beginHeight = self:GetBegin()
  local minWidth, minHeight = self:GetMinSize()
  local endWidth = beginWidth
  local width, height = self:RefreshLine(self.paramNodeList, beginWidth, beginHeight, minWidth, minHeight, endWidth)
  if self.iscloud then
    width = width + 34
  end
  if self.cfg.temp and self.cfg.temp.width and self.cfg.temp.height then
    width = self.cfg.temp.width
    height = self.cfg.temp.height
    if self.icon then
      self.icon:setVisible(false)
    end
  end
  height = height + beginHeight + self:GetEndHeight()
  local scale = (height - self.lineWidth * 2) / 96
  local offsetX = beginWidth * (scale - 1)
  if self.outputIsBool then
    width = width + offsetX * 2
    self.bgStroke:setSize((width - self.lineWidth * 2) / scale, 96)
    self.bgStroke:setScale(scale, scale)
    self.bgStroke:setPosition(self.lineWidth, self.lineWidth)
    self.bg:setPosition(0, 0)
    scale = height / 96
    self.bg:setSize(width / scale, 96)
    self.bg:setScale(scale, scale)
    self:SetOffsetXLine(offsetX, self.paramNodeList)
  else
    width = width + offsetX * 2
    self.bgStroke:setSize((width - self.lineWidth * 2) / scale, 96)
    self.bgStroke:setScale(scale, scale)
    self.bgStroke:setPosition(self.lineWidth, self.lineWidth)
    scale = height / 96
    self.bg:setSize(width / scale, 96)
    self.bg:setScale(scale, scale)
    self.bg:setPosition(0, 0)
    self:SetOffsetXLine(offsetX, self.paramNodeList)
  end
  if self.couldIcon then
    self.couldIcon:setPosition(width + offsetX, height / 2)
    self.couldIcon:setVisible(self.iscloud)
  end
  self:SetSize(width, height)
  return width, height
end

function VisualCodeCustomVarBlock:GetBegin()
  if self.outputIsBool then
    return 48, 0
  else
    return 43, 0
  end
end

function VisualCodeCustomVarBlock:GetMinSize()
  if self.outputIsBool then
    return 76, 56
  else
    return 50, 56
  end
end

function VisualCodeCustomVarBlock:GetVarID()
  return self.cfg.value
end
