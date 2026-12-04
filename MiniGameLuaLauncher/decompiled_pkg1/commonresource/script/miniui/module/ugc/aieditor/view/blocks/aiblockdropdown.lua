local AIBlockDropDown = ClassEx("AIBlockDropDown", ClassList.AIEditorScriptNode)

function AIBlockDropDown:Init(data)
  self:CreateUI(data.uiCfg)
end

function AIBlockDropDown:CreateUI(cfg)
  self.uiNode = UIPackage:createObject("ugc_visualcode", "comboBox")
  self.uiNode:setName("comboBox")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.moreIcon = self.uiNode:getChild("moreIcon")
  self.text = self.uiNode:getChild("text")
  self.bgStroke = self.uiNode:getChild("bgStroke")
  self.bgHeight = 40
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.text:setPosition(10, self.bgHeight / 2)
  self:SetBgColor(cc.c3b(238, 73, 57), cc.c3b(190, 50, 46))
  self.isSetDataNow = false
  if cfg.enumid then
    self:SetData(cfg.paramid, cfg.valuetype, cfg.enumid, false, true)
  else
    self:SetData(cfg.paramid, cfg.valuetype, cfg.value, false, true)
  end
  AIBlockDropDown.super.CreateUI(self, cfg)
end

function AIBlockDropDown:SetOwner(owner)
  self.owner = owner
end

function AIBlockDropDown:SetBgColor(color, strokeColor)
  self.strokeColor = strokeColor
end

function AIBlockDropDown:SetSelectedParams(params)
  local cfg = self.cfg
  local oldValue = {}
  oldValue.valuetype = cfg.valuetype
  oldValue.value = cfg.enumid or cfg.value
  local param = {}
  param.uuid = self:GetUUID()
  param.oldValue = oldValue
  param.newValue = params
  ClassList.AIEditorCmdSetParam.new(param):Commit(true)
end

function AIBlockDropDown:SetSelectedParamsEx(params)
  self.cfg.valuetype = params.valuetype
  self.cfg.value = params.value
  self.isSetDataNow = true
  self:SetData(self.cfg.paramid, params.valuetype, params.value)
end

function AIBlockDropDown:SetData(paramid, valuetype, value, isNotSave, isNotAutoRefreshRoot)
  local data = GetInst("VisualCodeDataManager"):GetParamInfo(paramid, valuetype, value)
  data = data or {}
  if data.param ~= nil and not isNotSave then
    self.cfg.enumid = value
  end
  if not isNotSave then
    local tmpValue = data.param == nil and data.value or value
    local project = GetInst("AIProjectManager"):GetCurProject()
    local arg = project:FindNodeFast(self:GetUUID())
    if arg then
      arg:SetArgValue(tmpValue, valuetype)
    end
    self.cfg.value = value
  end
  self.text:setText(data.desc or "")
  if value == nil then
    if self.isTemplate then
      self:SetLeftTipsIcon(false)
    else
      local root = self:GetRoot()
      if root then
        if root:GetBlockType() == VSBlockType.Event or root:GetBlockType() == VSBlockType.TriggerBlock or root:GetBlockType() == VSBlockType.Function then
          self:SetLeftTipsIcon(true, "icon_invalid")
        else
          self:SetLeftTipsIcon(false)
        end
      else
        self:SetLeftTipsIcon(false)
      end
    end
  else
    self:SetLeftTipsIcon(false)
  end
  local size = self.text:getSize()
  local width = 68
  local offsetX = 0
  local left = 10
  if size.width >= 23 then
    width = size.width + 41
  end
  if self.leftTipsIcon and self.leftTipsIcon:isVisible() then
    offsetX = 32
    width = width + offsetX
    self.leftTipsIcon:setPosition(left, self.bgHeight / 2)
    left = left + offsetX
  end
  self.text:setPosition(left, self.bgHeight / 2)
  self:SetSize(width, self.bgHeight)
  self.moreIcon:setPosition(width - 16, self.bgHeight / 2)
  if self.isSelected then
    self.bgStroke:setSize(width + 4, self.bgHeight + 4)
    self.bgStroke:setPosition(-3, -3)
  else
    self.bgStroke:setSize(width, self.bgHeight)
    self.bgStroke:setPosition(-1, -1)
  end
  if self.owner and not isNotAutoRefreshRoot then
    self:AutoRefreshRoot()
  end
end

function AIBlockDropDown:SetLeftTipsIcon(isShow, icon)
  if self.leftTipsIcon then
    self.leftTipsIcon:setVisible(isShow)
    if isShow and icon then
      self.leftTipsIcon:setIcon("ui://ugc_visualcode/" .. icon)
    else
      self.leftTipsIcon:removeFromParent()
      self.leftTipsIcon = nil
    end
  elseif isShow then
    local tips = GLoader:create()
    self.leftTipsIcon = tips
    tips:setIcon("ui://ugc_visualcode/" .. icon)
    self.uiNode:addChild(tips)
    tips:setFill(4)
    tips:setSize(30, 40)
    tips:setPivot(0, 0.5, true)
  end
end

function AIBlockDropDown:SetIsSelected(isSelected)
  if self.isSelected ~= isSelected then
    local size = self:GetSize()
    if isSelected then
      self.bgStroke:setSize(size.width + 4, self.bgHeight + 4)
      self.bgStroke:setPosition(-3, -3)
      self.bgStroke:setIcon("ui://ugc_visualcode/combobox_select")
    else
      self.bgStroke:setIcon("ui://ugc_visualcode/combobox_line")
      self.bgStroke:setSize(size.width, self.bgHeight)
      self.bgStroke:setPosition(-1, -1)
    end
    self.isSelected = isSelected
  end
end

function AIBlockDropDown:GetRoot()
  if not self.owner then
    return
  end
  return self.owner:GetRoot()
end

function AIBlockDropDown:Refresh()
  if not self.isTemplate then
    if self.isSetDataNow then
      self.isSetDataNow = false
    elseif self.cfg.enumid then
      self:SetData(self.cfg.paramid, self.cfg.valuetype, self.cfg.enumid, true, true)
    else
      self:SetData(self.cfg.paramid, self.cfg.valuetype, self.cfg.value, true, true)
    end
  end
end

function AIBlockDropDown:SetParentColor(color, colorStroke)
  if color and colorStroke then
    self:SetBgColor(color, colorStroke)
  end
end

function AIBlockDropDown:OnClick()
  if self.cfg then
    local msg = {
      block = self,
      paramid = self.cfg.paramid,
      valuetype = self.cfg.valuetype,
      value = self:GetValue(),
      leftorright = self.cfg.leftorright
    }
    if self.owner then
      msg.blockCfgID = self.owner:GetBlockCfgID()
    end
    self._msgHandler:dispatcher(AIDefine.msg.CLICK_BLOCK_PARAMS, msg)
  end
end

function AIBlockDropDown:GetValue()
  return self.cfg.value
end

function AIBlockDropDown:GetIsEmpty()
  return self.cfg.valuetype == nil or self.cfg.enumid == nil and self.cfg.value == nil
end

function AIBlockDropDown:IsCanTouchDrag()
  return false
end
