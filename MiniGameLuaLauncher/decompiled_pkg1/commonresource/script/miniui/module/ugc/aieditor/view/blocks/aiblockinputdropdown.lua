local AIBlockInputDropDown = ClassEx("AIBlockInputDropDown", ClassList.AIBlockContainer)

function AIBlockInputDropDown:Init()
end

function AIBlockInputDropDown:CreateUI(cfg)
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
  AIBlockInputDropDown.super.CreateUI(self, cfg)
end

function AIBlockInputDropDown:OnShowBlock()
  AIBlockInputDropDown.super.OnShowBlock(self)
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

function AIBlockInputDropDown:OnHideBlock()
  AIBlockInputDropDown.super.OnHideBlock(self)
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

function AIBlockInputDropDown:SetSelectedParams(params)
  local endFlg, cmdList = AIBlockInputDropDown.super.SetSelectedParams(self, params)
  if not endFlg then
    local cfg = self.cfg
    local oldValue = {}
    oldValue.valuetype = cfg.valuetype
    oldValue.value = cfg.enumid or cfg.value
    oldValue.paramid = cfg.paramid
    local param = {}
    param.uuid = self:GetUUID()
    param.oldValue = oldValue
    param.newValue = params
    cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdSetParam.new(param))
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

function AIBlockInputDropDown:SetSelectedParamsEx(params)
  self.cfg.valuetype = params.valuetype
  self.isSetDataNow = true
  self:SetData(self.cfg.paramid, params.valuetype, params.value)
  self.cfg.value = params.value
end

function AIBlockInputDropDown:Refresh()
  if self.innerBlock then
    AIBlockInputDropDown.super.Refresh(self)
  elseif not self.isTemplate then
    if self.isSetDataNow then
      self.isSetDataNow = false
    else
      self:SetData(nil, nil, nil, true, true)
    end
  end
end

function AIBlockInputDropDown:SetData(paramid, valuetype, value, isRefesh, isNotAutoRefreshRoot, isInit)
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
      self:SetLocalData(value, valuetype)
    else
      self.cfg.enumid = value
      self:SetLocalData(value, valuetype)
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

function AIBlockInputDropDown:SetLeftTipsIcon(isShow, icon)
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

function AIBlockInputDropDown:RefreshData(isNotRefesh)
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

function AIBlockInputDropDown:ClearData()
  self:SetData(self.cfg.paramid, self.cfg.valuetype, nil)
  self.cfg.value = nil
end

function AIBlockInputDropDown:ResetBg()
  local size = self:GetSize()
  self.bg:setSize(size.width, size.height)
  self.bg:setPosition(0, 0)
  self.bg:setScale(1, 1)
end

function AIBlockInputDropDown:SetIsSelected(isSelected, mustReset)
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

function AIBlockInputDropDown:ReSetMessageBlock(msgId)
  if not self.owner or not self.owner.cfg then
    return
  end
  local block, oldMsgList = self:ModifyCustomMsgDef(msgId, self.owner.cfg.uuid, self.owner.cfg.ID)
  if not block then
    self:Refresh()
    return
  end
  local tab = block:ToTable()
  local uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(tab)
  self.owner:RefreshParams(uiCfg)
  if next(oldMsgList) and block.BlockType == AIDefine.AIBlockType.Event then
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.DELETE_BROADCAST_EVENTBLOCK, {paramID = 1090, refids = oldMsgList})
  end
end

function AIBlockInputDropDown:ModifyCustomMsgDef(msgId, blockId, baseCfgID, isInit)
  local project = GetInst("AIProjectManager"):GetCurProject()
  if not project then
    return
  end
  local msginfo = GetInst("VCCustomMsgMgr"):GetMsgById(msgId)
  local block = project:FindNode(blockId) or project:FindNodeFast(blockId)
  local oldMsgList = {}
  local baseCfg = GetInst("AIBlockCfgMgr"):GetBlocDataByID(baseCfgID)
  if not (baseCfg and block and block.messages) or not block.messages.args then
    return
  end
  local msgIndex = -1
  for i = #block.messages.args, 1, -1 do
    if block.messages.args[i].CheckId == 1090 then
      msgIndex = i
    elseif block.messages.args[i].referId then
      oldMsgList[block.messages.args[i].referId] = block.messages.args[i]
      table.remove(block.messages.args, i)
    end
  end
  block.messages.msg = baseCfg.messages.msg
  if 0 < msgIndex and msginfo and msginfo.argList and 0 < #msginfo.argList then
    local msg = block.messages.msg
    local msgArgNum = #msginfo.argList
    local baseArgNum = #block.messages.args
    if msgIndex < baseArgNum then
      for i = baseArgNum, msgIndex + 1, -1 do
        msg = string.gsub(msg, "%%" .. i, "%%" .. i + msgArgNum, 1)
      end
    end
    local len = string.len("%" .. msgIndex)
    local inf = string.find(msg, "%%" .. msgIndex) + len
    local msgLen = string.len(msg)
    local str = GetS(300423) .. ":"
    local sp = "%"
    if inf < msgLen then
      sp = "%%"
    end
    for i = 1, msgArgNum do
      str = str .. sp .. i + msgIndex
    end
    if inf < msgLen then
      str = "%%" .. msgIndex .. str
      block.messages.msg = string.gsub(msg, "%%" .. msgIndex, str)
    else
      block.messages.msg = msg .. str
    end
    for index, arg in ipairs(msginfo.argList) do
      local tref = "msg_" .. msginfo.id .. "_" .. arg.id
      if oldMsgList[tref] then
        table.insert(block.messages.args, msgIndex + index, oldMsgList[tref])
        block.messages.args[msgIndex + index].Name = msginfo.name .. "_" .. msginfo.argList[index].value
        oldMsgList[tref] = nil
      else
        local argData = {}
        argData = GetInst("VCCustomMsgMgr"):MsgAIActionArgTemp(index, msginfo, block.BlockType == 1)
        local tmcfg = self:TransfromAiDataCfg(argData)
        local node = block.messages.NewArgument()
        if node then
          node:InitFromTable(tmcfg, AIDefine.ProjectCopyMode.Init)
          node:SetArgValue(tmcfg.Value, tmcfg.ParamType)
          table.insert(block.messages.args, node)
          project:AddNodeToNodeDB(node)
        end
      end
    end
  end
  if msginfo == nil and 0 < msgIndex then
    block.messages.args[msgIndex].value = nil
  end
  local keys = {}
  for key, value in pairs(oldMsgList) do
    project:DeleteNodeByUUID(value.uuid)
    table.insert(keys, key)
  end
  return block, keys
end

function AIBlockInputDropDown:TransfromAiDataCfg(argCfg)
  local desc = {}
  desc.Name = argCfg.value
  desc.paramid = argCfg.paramid
  desc.CheckId = argCfg.paramid
  if argCfg.paramid == 1005 then
    desc.Value = 0
    desc.ValueType = AIDefine.ValueType.Number
  end
  if argCfg.paramid == 1010 then
    desc.Value = GetS(300198)
    desc.ValueType = AIDefine.ValueType.String
  end
  desc.Type = AIDefine.NodeType.Argument
  desc.LeftOrRight = argCfg.leftorright
  desc.LeftOrRight = argCfg.leftorright
  if argCfg.type == "input_value" then
    desc.referId = argCfg.referId
    desc.ParamType = AIDefine.ParamType.Input
    desc.InputType = AIDefine.InputType.Value
  else
    desc.referId = argCfg.referId
    desc.ParamType = AIDefine.ParamType.TranParam
    desc.InputType = AIDefine.InputType.Undefine
    desc.BlockType = AIDefine.AIBlockType.CusArg
  end
  return desc
end
