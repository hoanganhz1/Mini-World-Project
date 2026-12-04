local VisualCodeInputDropDown = ClassEx("VisualCodeInputDropDown", ClassList.VisualCodeContainer)

function VisualCodeInputDropDown:Init()
end

function VisualCodeInputDropDown:CreateNode(cfg)
  self.uiNode = UIPackage:createObject("ugc_visualcode", "inputComboBoxIcon")
  self.uiNode:setName("inputComboBoxIcon")
  self.bg = self.uiNode:getChild("bg")
  self.icon = self.uiNode:getChild("icon")
  self.moreIcon = self.uiNode:getChild("moreIcon")
  self.text = self.uiNode:getChild("text")
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.bg:setPosition(0, 0)
  self.bgHeight = 40
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.isHasIcon = false
  self.isSetDataNow = false
  self.isBool = cfg.check == VisualCodeDef.blockUIDef.BOOL_TYPE or cfg.check == VisualCodeDef.blockUIDef.BOOL_GROUP_TYPE
  if self.isBool then
    self.bg:setIcon("ui://ugc_visualcode/1")
  end
  if cfg.enumid then
    self:SetData(cfg.paramid, cfg.valuetype, cfg.enumid, false, false, true)
  else
    self:SetData(cfg.paramid, cfg.valuetype, cfg.value, false, false, true)
  end
  VisualCodeInputDropDown.super.CreateNode(self, cfg)
end

function VisualCodeInputDropDown:OnShowBlock()
  VisualCodeInputDropDown.super.OnShowBlock(self)
  self.bg:setVisible(false)
  self.moreIcon:setVisible(false)
  self.text:setVisible(false)
  if self.leftTipsIcon then
    self.leftTipsIcon:setVisible(false)
  end
  if self.isHasIcon then
    self.icon:setVisible(false)
  end
  self:SetIsSelected(false)
end

function VisualCodeInputDropDown:OnHideBlock()
  VisualCodeInputDropDown.super.OnHideBlock(self)
  self.bg:setVisible(true)
  self.text:setVisible(true)
  if self.leftTipsIcon then
    self.leftTipsIcon:setVisible(true)
  end
  if self.cfg.valuetype == VisualCodeDef.ParamType.Input then
    self.moreIcon:setVisible(false)
  else
    self.moreIcon:setVisible(true)
  end
  if self.isHasIcon then
    self.icon:setVisible(true)
  end
  self:ResetBg()
  self.isSelected = true
  self:SetIsSelected(false)
end

function VisualCodeInputDropDown:SetSelectedParams(params)
  local endFlg, cmdList = VisualCodeInputDropDown.super.SetSelectedParams(self, params)
  if not endFlg then
    local cfg = self.cfg
    local oldValue = {}
    oldValue.valuetype = cfg.valuetype
    oldValue.value = cfg.enumid or cfg.value
    oldValue.paramid = cfg.paramid
    local param = {}
    param.id = self:GetId()
    param.oldValue = oldValue
    param.newValue = params
    cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdSetParam.new(param))
    if self.setDataCallback then
      local cmds = self.setDataCallback(nil, params)
      if cmds then
        for _, cmd in ipairs(cmds) do
          cmdList:AddAndExecteSubCmd(cmd)
        end
      end
    end
  end
  cmdList:Commit()
end

function VisualCodeInputDropDown:SetSelectedParamsEx(params)
  self.cfg.valuetype = params.valuetype
  self.isSetDataNow = true
  self:SetData(self.cfg.paramid, params.valuetype, params.value)
  self.cfg.value = params.value
end

function VisualCodeInputDropDown:Refresh()
  if self.innerBlock then
    VisualCodeInputDropDown.super.Refresh(self)
  elseif not self.isTemplate then
    if self.isSetDataNow then
      self.isSetDataNow = false
    else
      self:SetData(nil, nil, nil, true, true)
    end
  end
end

function VisualCodeInputDropDown:SetData(paramid, valuetype, value, isRefesh, isNotAutoRefreshRoot, isInit)
  if isRefesh then
    paramid = self.cfg.paramid
    valuetype = self.cfg.valuetype
    if self.cfg.enumid then
      value = self.cfg.enumid
    else
      value = self.cfg.value
    end
  end
  local data = GetInst("VisualCodeDataManager"):GetParamInfo(paramid, valuetype, value)
  data = data or {}
  if not isRefesh then
    if data.param == nil then
      local info = VisualCodeApiProxy:GetEnumFuncInfo(value)
      if info then
        self.cfg.enumid = value
      end
      self:SetLocalData(value, nil, valuetype)
    else
      self.cfg.enumid = value
      self:SetLocalData(data.param, value, valuetype)
    end
    if isInit then
      self.cfg.value = value
    end
    if not isInit and self.cfg.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE and (value ~= nil or self.cfg.value ~= nil) then
      self:ReSetMessageBlock(value)
      return
    end
  end
  if self:GetCheck() == VisualCodeDef.blockUIDef.STRING_TYPE and value ~= nil then
    data.desc = "\"" .. data.desc .. "\""
  end
  self.text:setText(data.desc)
  if self.previewData and value then
    if self.cfg.check == VisualCodeDef.blockUIDef.BROADCAST_TYPE then
      if self.previewData.msgInfo[value] then
        self.text:setText(self.previewData.msgInfo[value].name)
      end
    elseif self.cfg.check == VisualCodeDef.blockUIDef.TRIGGER_TYPE and self.previewData.events[value] then
      self.text:setText(self.previewData.events[value])
    end
  end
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
    if data.libType then
      if data.libType == VisualCodeDef.selectorResource.codeObject then
        local brief = GetInst("CodeActorMgr"):GetOneWorkSpace(value)
        if brief and brief.VCEnterEnv then
          self.isHasIcon = true
          GetInst("VisualCodeUIHelper"):RefreshItemIconByCodeObjectType(self.icon, brief.VCEnterEnv)
        end
      else
        value = GetInst("VisualCodeDataManager"):TransfomOrigin2Current(paramid, value)
        self.isHasIcon = GetInst("UGCCommon"):RefItemIcon(self.icon, data.libType, value)
      end
    else
      self.isHasIcon = false
    end
  end
  local size = self.text:getSize()
  local width = 70
  local left = 16
  local offsetX = 0
  if 0 < size.width then
    width = size.width + 70
  end
  if self.isBool then
    width = width + 5
    left = left + 5
  end
  if self.leftTipsIcon and self.leftTipsIcon:isVisible() then
    offsetX = 32
    width = width + offsetX
    self.leftTipsIcon:setPosition(left - 3, self.bgHeight / 2)
  end
  if self.isHasIcon then
    self.icon:setVisible(true)
    self.icon:setSize(24, 24)
    self.icon:setPosition(21, self.bgHeight / 2)
    self.text:setPosition(left + 22 + offsetX, self.bgHeight / 2)
  else
    self.icon:setVisible(false)
    self.text:setPosition(left + offsetX, self.bgHeight / 2)
    width = width - 19
  end
  if valuetype == VisualCodeDef.ParamType.Input then
    self.moreIcon:setVisible(false)
    width = width - 8
    self.text:setPosition(width / 2 - size.width / 2 + offsetX, self.bgHeight / 2)
  else
    self.moreIcon:setVisible(true)
    self.moreIcon:setPosition(width - 18, self.bgHeight / 2)
  end
  self:SetSize(width, self.bgHeight)
  if self.isSelected then
    self.bg:setSize(width + 8, self.bgHeight + 8)
  else
    self.bg:setSize(width, self.bgHeight)
  end
  if self.owner and not isNotAutoRefreshRoot then
    self:AutoRefreshRoot()
  end
end

function VisualCodeInputDropDown:SetLeftTipsIcon(isShow, icon)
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

function VisualCodeInputDropDown:RefreshData(isNotRefesh)
  if isNotRefesh then
    local value = self.cfg.value
    if self.cfg.enumid then
      value = self.cfg.enumid
    end
    self:SetData(self.cfg.paramid, self.cfg.valuetype, value)
  else
    self:SetData(nil, nil, nil, true)
  end
end

function VisualCodeInputDropDown:ClearData()
  self:SetData(self.cfg.paramid, self.cfg.valuetype, nil)
  self.cfg.value = nil
end

function VisualCodeInputDropDown:ResetBg()
  local size = self:GetSize()
  self.bg:setSize(size.width, size.height)
  self.bg:setPosition(0, 0)
  self.bg:setScale(1, 1)
end

function VisualCodeInputDropDown:SetIsSelected(isSelected, mustReset)
  if self.isSelected ~= isSelected or mustReset then
    local size = self:GetSize()
    if self:IsHasBlock() then
      self.bg:setVisible(isSelected)
      if isSelected then
        if self.isBool then
          self.bg:setIcon("ui://ugc_visualcode/bool_select")
          local scale = (size.height + 8) / 48
          self.bg:setPosition(-4, -4)
          self.bg:setSize((size.width + 8) / scale, 48)
          self.bg:setScale(scale, scale)
        else
          self.bg:setIcon("ui://ugc_visualcode/input_select")
          local scale = (size.height + 8) / 48
          self.bg:setPosition(-4, -4)
          self.bg:setSize((size.width + 8) / scale, 48)
          self.bg:setScale(scale, scale)
        end
      end
    elseif isSelected then
      if self.isBool then
        self.bg:setIcon("ui://ugc_visualcode/bool_select")
        self.bg:setPosition(-5, -4)
        self.bg:setSize(size.width + 10, size.height + 8)
      else
        self.bg:setIcon("ui://ugc_visualcode/input_select")
        self.bg:setPosition(-4, -4)
        self.bg:setSize(size.width + 8, size.height + 8)
      end
    else
      if self.isBool then
        self.bg:setIcon("ui://ugc_visualcode/1")
      else
        self.bg:setIcon("ui://ugc_visualcode/7")
      end
      self.bg:setSize(size.width, size.height)
      self.bg:setPosition(0, 0)
    end
    self.isSelected = isSelected
  end
end

function VisualCodeInputDropDown:ReSetMessageBlock(msgId)
  if not (self.owner and self.owner.cfg) or not self.owner.RsetParams then
    return
  end
  local isSelect = false
  if GetInst("VisualCodeUIHelper"):GetSelectedNode() == self then
    isSelect = true
  end
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:ModifyCustomMsgDef(msgId, self.owner.cfg.id, self.owner.cfg.ID)
  if not block then
    self:Refresh()
    return
  end
  local tab = block:ToTable()
  local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(tab)
  self.owner:RsetParams(uiCfg)
  if isSelect then
    local list = self.owner:GetParamsByCheck(VisualCodeDef.blockUIDef.BROADCAST_TYPE)
    if list and list[1] then
      list[1]:OnClick()
    end
  end
end
