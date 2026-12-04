local AIBlock = ClassEx("AIBlock", ClassList.AIEditorScriptNode)
local SpecialCfg = {
  [3180001] = true,
  [3180003] = true,
  [3180007] = true,
  [10033] = true,
  [10034] = true,
  [3180005] = true,
  [3180009] = true,
  [3180010] = true,
  [3180011] = true,
  [3180012] = true,
  [3180013] = true,
  [3180014] = true
}
local AnyBlockCfg = {
  [VisualCodeDef.blockUIDef.ANY_TYPE] = {
    [10025] = 10029,
    [10026] = 10030,
    [10027] = 10031,
    [10028] = 0,
    [50035] = 50038,
    [50036] = 0,
    [70015] = 70019,
    [70016] = 0,
    [70020] = 70018,
    [90009] = 90012,
    [100011] = 100014,
    [100012] = 100015,
    [100013] = 100016,
    [120002] = 120003,
    [140001] = 140002
  },
  [VisualCodeDef.blockUIDef.ANYGROUP_TYPE] = {
    [10029] = 10025,
    [10030] = 10026,
    [10031] = 10027,
    [50038] = 50035,
    [70019] = 70015,
    [70018] = 70020,
    [90012] = 90009,
    [100014] = 100011,
    [100015] = 100012,
    [100016] = 100013,
    [120003] = 120002,
    [140002] = 140001
  }
}
local blockInv = VisualCodeDef.blockUIDef.BLOCKINV

function AIBlock:Init(data)
  self.paramNodeList = {}
  self.container = nil
  self.bg = nil
  self.isBlock = true
  self.blockType = data.uiCfg.BlockType
  self.specialParams = nil
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.pointHeight = 4
  self._endWidth = 0
  self.factory = GetInst("AIEditorFactory")
  self:CreateUI(data.uiCfg)
  if data.uiCfg.comments and data.uiCfg.comments.status ~= nil and not GetInst("AIEditorFunction"):IsRunMode() then
    local commentsInst = ClassList.AIEditorCommentsNode.new()
    self:SetCommentsInst(commentsInst)
    commentsInst:InitData({
      id = self.cfg.uuid,
      typ = VisualCodeDef.CommentsType.blockComments,
      root = self:GetUiNode(),
      blockType = self:GetBlockType(),
      isPreview = self.previewData ~= nil
    })
    commentsInst:loadCommentsFromDB(data.uiCfg.comments)
  end
end

function AIBlock:InitColor(cfg)
  local color, strokeColor
  if not cfg.BlockType and self.cfg.ID then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", self.cfg.ID)
    if paramCsvDef and paramCsvDef.Type then
      cfg.BlockType = paramCsvDef.Type
    end
  end
  if cfg.BlockType == AIDefine.AIBlockType.Variable or cfg.BlockType == AIDefine.AIBlockType.MapVar then
    color, strokeColor = cc.c3b(236, 129, 70), cc.c3b(189, 103, 56)
  elseif cfg.BlockType then
    local ix = cfg.BlockType == AIDefine.AIBlockType.CusArg and 1 or cfg.BlockType
    color, strokeColor = GetInst("AIDataAdapter"):GetToolColor(ix)
  end
  self.color = color or cc.c3b(0, 0, 0)
  self.strokeColor = strokeColor or cc.c3b(255, 255, 255)
end

function AIBlock:GetBlockCfgID()
  return self.cfg.ID
end

function AIBlock:GetFnID()
  return self.cfg.referId
end

function AIBlock:GetOutputType()
  return self.cfg and self.cfg.output
end

function AIBlock:SetContainer(container)
  self.container = container
end

function AIBlock:GetContainer()
  return self.container
end

function AIBlock:PickUp()
  local root = self:GetRoot()
  if self.container then
    self.container:SetInnerBlock(nil)
    self.container = nil
  end
  self:GetUiNode():setSortingOrder(0)
  if root ~= self then
    root:AutoRefreshRoot()
  end
  root:SyncStageLayerRect()
  root:PrepareTriggerRect()
end

function AIBlock:PickUpCmdParam()
  local pickInfo = {}
  if self.container then
    pickInfo.mergeType = AIDefine.merge.Be_param
    pickInfo.targetBlockId = self.container:GetUUID()
  else
    pickInfo.stageLayerPos = self:GetPosition()
  end
  return pickInfo
end

function AIBlock:RsetParams(cfg)
  self.cfg = cfg
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, param in ipairs(list1) do
        if param.innerBlock then
          param.innerBlock:RemoveNode()
        end
        if param.RemoveNode then
          param:RemoveNode()
        end
        param:RemoveFromParent()
      end
    end
  end
  self.paramNodeList = {}
  self.specialParams = {}
  self:CreateParams(cfg)
  for key, value in pairs(self._keyValueData) do
    self:SetParamsKeyVal(key, value)
  end
  self:AutoRefreshRoot()
end

function AIBlock:CreateUI(cfg)
  self.uiNode = UIPackage:createObject("ugc_aieditor", "block")
  self.uiNode:setPivot(0, 0, true)
  self.uiNode:setName(string.format("%d_%s_%s", cfg.com or 1, cfg.type or "1", self:GetId() or ""))
  if self._parentUiNode and not self.uiNode:getParent() then
    self._parentUiNode:addChild(self.uiNode)
  end
  self:InitColor(cfg)
  self:InitBg(cfg)
  self:CreateParams(cfg)
  if cfg.temp then
    self.bg:setColor({
      r = 0,
      g = 0,
      b = 0
    })
    if self.bgStroke then
      self.bgStroke:setColor({
        r = 0,
        g = 0,
        b = 0
      })
    end
  end
  self:OnCreate(cfg)
  self:Refresh()
  AIBlock.super.CreateUI(self)
end

function AIBlock:GetParamNum()
  local project = GetInst("AIProjectManager"):GetCurProject()
  local block = project:FindNodeFast(self.cfg.uuid)
  if block and block.messages and block.messages[1] and block.messages[1].args then
    if self.cfg.ID == 20020 then
      return (#block.messages[1].args + 1) / 2
    elseif #block.messages[1].args then
      return #block.messages[1].args
    end
  end
  return 0
end

function AIBlock:GetIsNeedAddBtn()
  if self:IsNeedAddBtn() and self:GetParamNum() < 10 then
    return true
  end
  return false
end

function AIBlock:GetIsNeedRemoveeBtn()
  if self:IsNeedAddBtn() and self:GetParamNum() > 2 then
    return true
  end
  return false
end

function AIBlock:AddParamCmd()
  self._msgHandler:dispatcher(AIDefine.msg.CLICK_EMPTY)
  local cmdMG = GetInst("AIEditorCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local datas = {}
  cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdFunc.new({
    executeFunc = function()
      datas = self:AddParam(datas)
    end,
    revokeFunc = function()
      self:RemoveParam()
    end
  }))
  cmdList:Commit()
end

function AIBlock:RemoveParamCmd()
  local project = GetInst("AIProjectManager"):GetCurProject()
  local block = project:FindNodeFast(self.cfg.uuid)
  local cmdMG = GetInst("AIEditorCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local vblock = project:FindNodeFast(self.cfg.uuid)
  local insertBlockId = -1
  local argNum = #vblock.messages[1].args
  if vblock.messages[1].args[argNum].innerBlock then
    insertBlockId = vblock.messages[1].args[argNum].innerBlock.uuid
  end
  local luaBlock = self.factory:GetLuaNode(insertBlockId)
  local vcBlock = project:FindNodeFast(insertBlockId)
  if vcBlock and luaBlock and luaBlock.bg then
    local posTab = {
      luaBlock.bg:localToGlobal({
        x = luaBlock.bg:getPosition().x + 100,
        y = 0
      })
    }
    self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {tab = posTab})
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(insertBlockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(insertBlockId, posTab[1].x, posTab[1].y))
  end
  local datas = {}
  cmdList:AddAndExecteSubCmd(ClassList.AIEditorCmdFunc.new({
    executeFunc = function()
      datas = self:RemoveParam()
    end,
    revokeFunc = function()
      self:AddParam(datas)
    end
  }))
  cmdList:Commit()
end

function AIBlock:AddParam(datas)
  self._msgHandler:dispatcher(AIDefine.msg.CLICK_EMPTY)
  local project = GetInst("AIProjectManager"):GetCurProject()
  local block = project:FindNodeFast(self.cfg.id)
  datas = datas or {}
  datas[1] = datas[1] or {}
  if self.cfg.ID == 20020 then
    local argsNum = #block.messages[1].args
    block.messages[1].msg = block.messages[1].msg + "%" .. tostring(argsNum + 1) .. "%" .. tostring(argsNum + 2)
    local arg = {}
    arg.InputType = AIDefine.InputType.LabelDropdown
    arg.value = datas[1] and datas[1].value or "+"
    arg.check = block.messages[1].args[2].check
    arg.valuetype = 5
    arg.leftorright = 1
    arg.paramid = block.messages[1].args[2].paramid
    arg.enumid = datas[1] and datas[1].enumid or 130001
    arg.id = datas[1] and datas[1].id
    local arg2 = {}
    arg2.type = VCInputType.InputValue
    arg2.value = datas[2] and datas[2].value or 0
    arg2.check = block.messages[1].args[1].check
    arg2.valuetype = 1
    arg2.leftorright = 1
    arg2.paramid = block.messages[1].args[1].paramid
    arg2.id = datas[2] and datas[2].id
    local argblock1 = block:AddArg(1, argsNum + 1, arg, true)
    local argblock2 = block:AddArg(1, argsNum + 2, arg2, true)
    datas[2] = datas[2] or {}
    datas[1].id = argblock1 and argblock1.id
    datas[2].id = argblock2 and argblock2.id
  elseif self.cfg.ID == 2010020 then
    local argsNum = #block.messages[1].args
    block.messages[1].msg = block.messages[1].msg .. GetS(300433) .. "%" .. tostring(argsNum + 1)
    local arg = {}
    arg.type = VCInputType.InputDropDown
    arg.checktype = VCValueType.Boolean
    arg.value = datas[1] and datas[1].value or "true"
    arg.check = block.messages[1].args[1].check
    arg.valuetype = 5
    arg.leftorright = 1
    arg.paramid = block.messages[1].args[1].paramid
    arg.enumid = datas[1] and datas[1].enumid or 320001
    arg.id = datas[1] and datas[1].id
    local argblock = block:AddArg(1, argsNum + 1, arg, true)
    datas[1].id = argblock and argblock.id
  elseif self.cfg.ID == 2010019 then
    local line = #block.messages
    local argsNum = #block.messages[line].args
    block.messages[line].msg = block.messages[line].msg .. GetS(300434) .. "%" .. tostring(argsNum + 1)
    local arg = {}
    arg.type = VCInputType.InputDropDown
    arg.checktype = VCValueType.Boolean
    arg.value = datas[1] and datas[1].value or "true"
    arg.check = block.messages[1].args[1].check
    arg.valuetype = 5
    arg.leftorright = 1
    arg.paramid = block.messages[1].args[1].paramid
    arg.enumid = datas[1] and datas[1].enumid or 320001
    arg.id = datas[1] and datas[1].id
    local argblock = block:AddArg(line, argsNum + 1, arg, true)
    datas[1].id = argblock and argblock.id
  elseif self.cfg.ID == 10011 then
    local argsNum = #block.messages[1].args
    block.messages[1].msg = block.messages[1].msg .. GetS(300435) .. "%" .. tostring(argsNum + 1)
    local arg = {}
    arg.type = VCInputType.InputValue
    arg.checktype = VCValueType.String
    arg.value = datas[1] and datas[1].value or ""
    arg.check = block.messages[1].args[1].check
    arg.valuetype = 1
    arg.leftorright = 1
    arg.paramid = block.messages[1].args[1].paramid
    arg.id = datas[1] and datas[1].id
    local argblock = block:AddArg(1, argsNum + 1, arg, true)
    datas[1].id = argblock and argblock.id
  end
  local tab = block:ToTable()
  local uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(tab)
  self:RsetParams(uiCfg)
  return datas
end

function AIBlock:RemoveParam()
  local project = GetInst("AIProjectManager"):GetCurProject()
  local block = project:FindNodeFast(self.cfg.id)
  local num = #block.messages[1].args
  local datas = {}
  datas[1] = {}
  if self.cfg.ID == 20020 then
    block.messages[1].msg = string.gsub(block.messages[1].msg, "%%" .. num, "", 1)
    block.messages[1].msg = string.gsub(block.messages[1].msg, "%%" .. num - 1, "", 1)
    datas[2] = {}
    datas[1].id = block.messages[1].args[num - 1].id
    datas[1].value = block.messages[1].args[num - 1].value
    datas[1].enumid = block.messages[1].args[num - 1].enumid
    datas[2].id = block.messages[1].args[num].id
    datas[2].value = block.messages[1].args[num].value
    datas[2].enumid = block.messages[1].args[num].enumid
    table.remove(block.messages[1].args, num)
    table.remove(block.messages[1].args, num - 1)
  else
    local st = GetS(300433) .. "%%"
    if self.cfg.ID == 2010019 then
      st = GetS(300434) .. "%%"
    elseif self.cfg.ID == 10011 then
      st = GetS(300435) .. "%%"
    end
    datas[1].id = block.messages[1].args[num].id
    datas[1].value = block.messages[1].args[num].value
    datas[1].enumid = block.messages[1].args[num].enumid
    block.messages[1].msg = string.gsub(block.messages[1].msg, st .. num, "", 1)
    table.remove(block.messages[1].args, num)
  end
  local tab = block:ToTable()
  local uiCfg = GetInst("AIDataAdapter"):ConvertNodeCfgToUI(tab)
  self:RsetParams(uiCfg)
  return datas
end

function AIBlock:RegisterBranchAddEvent(btn, fn)
  if self.isTemplate then
    return
  end
  btn:addEventListener(UIEventType_TouchBegin, function(context)
    context:stopPropagation()
  end, 101)
  btn:addEventListener(UIEventType_TouchEnd, function(context)
    if fn then
      fn(self)
    end
  end)
end

function AIBlock:OnCreate(cfg)
end

function AIBlock:CreateParams(cfg)
  if SpecialCfg[cfg.ID] then
    self.specialParams = {}
  else
    self.specialParams = nil
  end
  if cfg.params then
    for i = 1, #cfg.params do
      local paramNodes = {}
      for j = 1, #cfg.params[i] do
        local data = {
          parentNode = self.uiNode,
          uiCfg = cfg.params[i][j],
          isCfgNode = self._isCfgNode
        }
        local visualNode = self.factory:CreateNode(data)
        if visualNode then
          if visualNode.SetOwner then
            visualNode:SetOwner(self)
          end
          if visualNode.SetParentColor then
            visualNode:SetParentColor(self.color, self.strokeColor)
          end
          self:DealSpecial(visualNode)
          table.insert(paramNodes, visualNode)
        end
      end
      table.insert(self.paramNodeList, paramNodes)
    end
  end
end

function AIBlock:GetIsHasEmpyParam()
  local block
  for i = 1, #self.paramNodeList do
    for j = 1, #self.paramNodeList[i] do
      block = self.paramNodeList[i][j]
      if block.GetIsEmpty then
        if block.GetInnerBlock then
          local innerBlock = block:GetInnerBlock()
          if innerBlock then
            if innerBlock:GetIsHasEmpyParam() then
              return true
            end
          elseif block:GetIsEmpty() then
            return true
          end
        elseif block:GetIsEmpty() then
          return true
        end
      end
    end
  end
  return false
end

function AIBlock:DealSpecial(visualNode)
  if visualNode.GetCheck then
    local check = visualNode:GetCheck()
    if visualNode.SetCheckSpecialBlockFn then
      if self.specialParams then
        if check == VisualCodeDef.blockUIDef.ANY_TYPE or check == VisualCodeDef.blockUIDef.ANYGROUP_TYPE then
          visualNode:SetCheckSpecialBlockFn(cc.handler(self, self.CheckSpecialBlock))
          table.insert(self.specialParams, visualNode)
        end
      elseif check == VisualCodeDef.blockUIDef.UINODE_TYPE or check == VisualCodeDef.blockUIDef.UISTATE_TYPE then
        visualNode:SetCheckSpecialBlockFn(cc.handler(self, self.CheckUIBlock))
      end
    end
    if visualNode.SetSetDataCallback and check == VisualCodeDef.blockUIDef.UILAYER_TYPE then
      visualNode:SetSetDataCallback(cc.handler(self, self.DoAfterSetUILayer))
    end
  end
end

function AIBlock:DealAllParams(DealFn)
  if DealFn then
    for i = 1, #self.paramNodeList do
      for j = 1, #self.paramNodeList[i] do
        local param = self.paramNodeList[i][j]
        if DealFn(param) then
          break
        end
      end
    end
  end
end

function AIBlock:GetParamsByCheck(check)
  local list = {}
  for i = 1, #self.paramNodeList do
    for j = 1, #self.paramNodeList[i] do
      local param = self.paramNodeList[i][j]
      if param.GetCheck and check == param:GetCheck() then
        table.insert(list, param)
      end
    end
  end
  return list
end

function AIBlock:CheckUIBlock(triggerBlock, container)
  local list = self:GetParamsByCheck(VisualCodeDef.blockUIDef.UILAYER_TYPE)
  if list and list[1] then
    local inner = list[1]:GetInnerBlock()
    if triggerBlock then
      if triggerBlock:GetBlockCfgID() == VisualCodeDef.blockUIDef.EVENT_UI_ID and inner and inner:GetBlockCfgID() == VisualCodeDef.blockUIDef.EVENT_UI_LAYER_ID then
        return true
      end
      return false
    else
      local msg
      if inner then
        msg = {}
        msg.projectID = inner:GetBlockCfgID()
      else
        local value = list[1]:GetValue()
        if value == nil then
          msg = GetS(300253)
        else
          msg = {}
          msg.projectID = value
        end
      end
      return msg
    end
  end
end

function AIBlock:CheckUIBlockSpecial(triggerBlock, container)
  if triggerBlock then
    if triggerBlock:GetBlockCfgID() == VisualCodeDef.blockUIDef.EVENT_UI_ID then
      return true
    else
      return false
    end
  else
    local msg = {}
    msg.projectID = VisualCodeDef.blockUIDef.EVENT_UI_LAYER_ID
    return msg
  end
end

function AIBlock:DoAfterSetUILayer(blockCfg, params)
  local nodeList = self:GetParamsByCheck(VisualCodeDef.blockUIDef.UINODE_TYPE)
  local list = self:GetParamsByCheck(VisualCodeDef.blockUIDef.UISTATE_TYPE)
  local cmds = {}
  for i = 1, #nodeList do
    local cmd = nodeList[i]:GetClearDataCmd()
    if cmd then
      table.insert(cmds, cmd)
    end
    local cmdPick, cmdRemove = nodeList[i]:GetClearInnerBlockCmd()
    if cmdPick and cmdRemove then
      table.insert(cmds, cmdPick)
      table.insert(cmds, cmdRemove)
    end
  end
  for i = 1, #list do
    local cmd = list[i]:GetClearDataCmd()
    if cmd then
      table.insert(cmds, cmd)
    end
    local cmdPick, cmdRemove = list[i]:GetClearInnerBlockCmd()
    if cmdPick and cmdRemove then
      table.insert(cmds, cmdPick)
      table.insert(cmds, cmdRemove)
    end
  end
  return cmds
end

function AIBlock:DoAfterSetCodeObject(blockCfg, params)
  if not params.actorType or not params.actorId then
    return {}
  end
  return {}
end

function AIBlock:GetCanInputBlockIDList(container)
  local list = {}
  if not container then
    return list
  end
  local check = container:GetCheck()
  local firstID, firstCheck
  local flag = false
  if self.specialParams then
    for _, param in ipairs(self.specialParams) do
      local innerBlock = param:GetInnerBlock()
      if innerBlock then
        if firstID ~= nil then
          flag = false
          break
        end
        firstCheck = param:GetCheck()
        firstID = innerBlock:GetBlockCfgID()
        if param == container then
          flag = true
          break
        end
      end
    end
  end
  if flag or firstID == nil then
    local cfg = AnyBlockCfg[check]
    if cfg then
      for key, _ in pairs(cfg) do
        table.insert(list, key)
      end
    end
  elseif firstCheck == check then
    table.insert(list, firstID)
  else
    local cfg = AnyBlockCfg[firstCheck]
    local id = cfg[firstID]
    if id and id ~= 0 then
      table.insert(list, id)
    end
  end
  return list
end

function AIBlock:CheckSpecialBlock(triggerBlock, container)
  if triggerBlock then
    local ID = triggerBlock:GetBlockCfgID()
    local list = self:GetCanInputBlockIDList(container)
    for i = 1, #list do
      if ID == list[i] then
        return true
      end
    end
  else
    return {
      specialIDList = self:GetCanInputBlockIDList(container)
    }
  end
  return false
end

function AIBlock:SetBgColor(color, strokeColor, isNotConverData)
  if self.bg then
    if not isNotConverData then
      self.color = color
    end
    self.bg:setColor(color)
    if strokeColor and self.bgStroke then
      if not isNotConverData then
        self.strokeColor = strokeColor
      end
      self.bgStroke:setColor(strokeColor)
    end
  end
end

function AIBlock:InitBg(cfg)
  self.bg = self.uiNode:getChild("bg")
  self.bgStroke = self.uiNode:getChild("bgStroke")
  self:SetBg("ui://ugc_aieditor/12")
  self:SetBgColor(self.strokeColor, self.color)
  self.bg:setVisible(true)
end

function AIBlock:SetBg(icon, bgIcon)
  if self.bg then
    self.bg:setIcon(icon)
  end
  if self.bgStroke then
    self.bgStroke:setIcon(bgIcon or icon)
  end
end

function AIBlock:RefreshLine(paramNodeList, beginX, beginHeight, minWidth, minHeight, endInv)
  local width, height = self:SetLineParam(paramNodeList, beginX, beginHeight, minHeight)
  endInv = endInv or 20
  width = width + endInv
  if minWidth > width then
    width = minWidth
  end
  return width, height
end

function AIBlock:SetLineParam(paramNodeList, beginX, beginHeight, minHeight)
  if paramNodeList == nil then
    return beginX, minHeight
  end
  local width = beginX
  local lineHeight = {}
  local paramsInv = 5
  local lineInv = 5
  local height = lineInv
  local lineNum = #paramNodeList
  for i = 1, lineNum do
    lineHeight[i] = 0
    for j = 1, #paramNodeList[i] do
      paramNodeList[i][j]:Refresh()
      if lineHeight[i] < paramNodeList[i][j]:GetSize().height then
        lineHeight[i] = paramNodeList[i][j]:GetSize().height
      end
    end
    if lineNum == 1 and lineHeight[i] < minHeight - lineInv * 2 then
      lineHeight[i] = minHeight - lineInv * 2
      height = minHeight
    else
      height = height + lineHeight[i] + lineInv
    end
  end
  local h = beginHeight + lineInv
  for i = 1, lineNum do
    local lineWidth = beginX
    for j = 1, #paramNodeList[i] do
      local size = paramNodeList[i][j]:GetSize()
      paramNodeList[i][j]:SetPosition(lineWidth, h + lineHeight[i] / 2 - size.height / 2)
      lineWidth = lineWidth + size.width + paramsInv
    end
    lineWidth = lineWidth - paramsInv
    h = h + lineHeight[i] + lineInv
    if width < lineWidth then
      width = lineWidth
    end
  end
  if minHeight > height then
    height = minHeight
  end
  return width, height
end

function AIBlock:Refresh()
  local beginWidth, beginHeight = self:GetBegin()
  local minWidth, minHeight = self:GetMinSize()
  local endWidth = beginWidth
  local blockType = self.cfg.BlockType
  if self.addBtn then
    if self:GetIsNeedAddBtn() then
      self.addBtn:setVisible(true)
      endWidth = endWidth + 40
    else
      self.addBtn:setVisible(false)
    end
  end
  if self.deleteBtn then
    if self:GetIsNeedRemoveeBtn() then
      self.deleteBtn:setVisible(true)
      endWidth = endWidth + 40
    else
      self.deleteBtn:setVisible(false)
    end
  end
  local parentIsTrigger = false
  local width, height = self:RefreshLine(self.paramNodeList, beginWidth, beginHeight, minWidth, minHeight, endWidth)
  if self.cfg.temp and self.cfg.temp.width and self.cfg.temp.height then
    width = self.cfg.temp.width
    height = self.cfg.temp.height
    if self.icon then
      self.icon:setVisible(false)
    end
    if self.iconText then
      self.iconText:setVisible(false)
    end
  end
  height = height + beginHeight
  local apline = 2
  local releaBgHeight = height + apline * 2
  local scale = (releaBgHeight - self.lineWidth * 2) / 100
  local offsetX = beginWidth * (scale - 1)
  width = width + offsetX * 2
  if self.leftTipsIcon and self.leftTipsIcon:isVisible() then
    width = width + 32
    self.leftTipsIcon:setPosition(beginWidth + offsetX - 3, height / 2)
    offsetX = offsetX + 32
  end
  if self.bgStroke then
    self.bgStroke:setSize((width - self.lineWidth * 2) / scale, 100)
    self.bgStroke:setScale(scale, scale)
    self.bgStroke:setPosition(self.lineWidth, self.lineWidth - apline)
  end
  scale = releaBgHeight / 100
  self.bg:setSize(width / scale, 100)
  self.bg:setScale(scale, scale)
  self.bg:setPosition(0, -apline)
  self:SetOffsetXLine(offsetX, self.paramNodeList)
  if self.addBtn and self.addBtn:isVisible() then
    local x = width - endWidth + 32
    if self.deleteBtn and self.deleteBtn:isVisible() then
      x = x + 40
    end
    self.addBtn:setPosition(x, height / 2 - 12)
  end
  if self.deleteBtn and self.deleteBtn:isVisible() then
    local x = width - endWidth + 32
    self.deleteBtn:setPosition(x, height / 2 - 12)
  end
  local oldSize = self:GetSize()
  local deltaW = width - oldSize.width
  local deltaH = height - oldSize.height
  self:SetSize(width, height)
  if self.commentsInst then
    self.commentsInst:OnRefresh(width, height, deltaW, deltaH)
  end
  return width, height
end

function AIBlock:GetEndWidth()
  return self._endWidth or 0
end

function AIBlock:GetIsInvalidEventBlock()
  if self.isInvalidEventBlock then
    return true
  else
    local flag = false
    self:DealAllParams(function(param)
      if param.GetInnerBlock then
        local block = param:GetInnerBlock()
        if block and block:GetIsInvalidEventBlock() then
          flag = true
          return true
        end
      end
    end)
    return flag
  end
end

function AIBlock:GetAllInnerBlock()
  local tab = {}
  self:DealAllParams(function(param)
    if param.GetInnerBlock then
      local block = param:GetInnerBlock()
      if block then
        table.insert(tab, block)
      end
    end
  end)
  return tab
end

function AIBlock:GetAllBlock(tab)
  if tab then
    table.insert(tab, self)
    local innerBlocks = self:GetAllInnerBlock()
    for i = 1, #innerBlocks do
      innerBlocks[i]:GetAllBlock(tab)
    end
  end
end

function AIBlock:SetLeftTipsIcon(isShow, icon)
  if self.leftTipsIcon then
    self.leftTipsIcon:setVisible(isShow)
    if isShow and icon then
      self.leftTipsIcon:setIcon("ui://ugc_visualcode/" .. icon)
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

function AIBlock:ShowTips()
end

function AIBlock:SetParamsFontColor(color)
  self:DealAllParams(function(param)
    if param.SetTextColor then
      param:SetTextColor(color)
    end
  end)
end

function AIBlock:SetOffsetXLine(offsetX, paramNodeList)
  for i = 1, #paramNodeList do
    for j = 1, #paramNodeList[i] do
      local pos = paramNodeList[i][j]:GetPosition()
      paramNodeList[i][j]:SetPosition(pos.x + offsetX, pos.y)
    end
  end
end

function AIBlock:GetLinkHeight()
  local _, offsetY = 0, -blockInv
  local height = self:GetSize().height + offsetY
  if self.isSelected then
    height = height + self.virtualBlockHeight
  end
  return height
end

function AIBlock:GetLinkWidth(preOffsetX)
  preOffsetX = preOffsetX or 0
  local offsetX, _ = self:GetLinkOffset()
  local width = self:GetSize().width + offsetX + preOffsetX
  local nextWidth = 0
  if width > nextWidth then
    return width
  else
    return nextWidth
  end
end

function AIBlock:RefreshLink(x, y)
  local width, height = self:Refresh()
  local offsetX, offsetY = 0, -blockInv
  local h = height + offsetY
  if x and y then
    self:SetPosition(x, y)
  end
  return offsetX, h
end

function AIBlock:GetBegin()
  if self.cfg.BlockType == AIDefine.AIBlockType.Value then
    return 43, 0
  end
  return 40, 0
end

function AIBlock:GetMinSize()
  if self.cfg.BlockType == AIDefine.AIBlockType.Value then
    return 50, 56
  end
  return 61, 56
end

function AIBlock:GetRoot()
  if self.container then
    return self.container:GetRoot()
  else
    return self
  end
end

function AIBlock:OnClick()
  if self.container then
    self.container:OnClick()
  else
    self._msgHandler:dispatcher(AIDefine.msg.CLICK_BLOCK, {block = self})
  end
end

function AIBlock:SetIsSelected(isSelected)
  if self.isSelected == isSelected then
    return
  end
  self.isSelected = isSelected
  self.virtualBlockSelected = nil
end

function AIBlock:SetSelectedParams(params)
  if params and self.virtualBlockSelected and params.blockCfg then
    local cmdMG = GetInst("AIEditorCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local blockId = GetInst("AIUUIDManager"):GenNodeUUID()
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(params.blockCfg, blockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeNext(self:GetId(), blockId, true))
    cmdList:Commit()
    local block = self.factory:GetLuaNode(blockId)
    if block then
      block:OnClick()
    end
    local eventTab = {
      standby1 = params.blockCfg.ID or 10000,
      standby2 = params.blockCfg.BlockType
    }
    GetInst("AIEditorInterface"):StandReportEventEditor("AITREE_MAININTERFACE", "AddNode", "place", eventTab)
  end
end

function AIBlock:SetKeyVal(key, value)
  AIBlock.super.SetKeyVal(self, key, value)
  self:SetParamsKeyVal(key, value)
end

function AIBlock:SetParamsKeyVal(key, value)
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, val in ipairs(list1) do
        if val.SetKeyVal then
          val:SetKeyVal(key, value)
          if val.innerBlock then
            val.innerBlock:SetKeyVal(key, value)
          end
        else
          for _, block in pairs(val) do
            block:SetKeyVal(key, value)
            if block.innerBlock then
              block.innerBlock:SetKeyVal(key, value)
            end
          end
        end
      end
    end
  end
end

function AIBlock:SyncStageLayerRect()
  local root = self:GetRoot()
  if root == self then
    local rect = self:GetBlockRect()
    rect = self:GetBlockCommnetsRect(rect)
    local param = {
      {
        x = rect.x,
        y = rect.y
      },
      {
        x = rect.x + rect.width,
        y = rect.y + rect.height
      }
    }
    self.rangRect = param
    self._msgHandler:dispatcher(AIDefine.msg.SYNC_BLOCK_RECT)
  else
    root:SyncStageLayerRect()
  end
end

function AIBlock:PrepareTriggerRect()
  AIBlock.super.PrepareTriggerRect(self)
  self.drgeTriggerInfo = {
    rect = {}
  }
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, value in pairs(list1) do
        if value.PrepareTriggerRect then
          value:PrepareTriggerRect()
        else
          for _, block in pairs(value) do
            block:PrepareTriggerRect()
          end
        end
      end
    end
  end
end

function AIBlock:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
  if not self.drgeTriggerInfo.rectInit then
    local iWidth, iHegiht = self:GetTriggerWidthHeight()
    local xOffset = 0
    local BlockType = self.cfg.BlockType
    local size = self:GetSize()
    local endRect = {
      {x = 0, y = 0},
      {
        x = iWidth,
        y = size.height
      }
    }
    self.drgeTriggerInfo.rect.insertRect = endRect
    self.drgeTriggerInfo.originRect = table.clone(self.drgeTriggerInfo.rect)
    self.drgeTriggerInfo.rectInit = true
  end
  self.drgeTriggerInfo.rect = table.clone(self.drgeTriggerInfo.originRect)
  self:localToGlobal(self.drgeTriggerInfo.rect)
  self._msgHandler:dispatcher(AIDefine.msg.TO_STAGELAYER_POS, {
    tab = self.drgeTriggerInfo.rect
  })
  self.drgeTriggerInfo.range = GetInst("AIEditorFunction"):CalRange(self.drgeTriggerInfo.rect)
end

function AIBlock:MergeWith(...)
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, value in pairs(list1) do
        if value.MergeWith then
          if value:MergeWith(...) then
            return true
          end
        else
          for _, block in pairs(value) do
            if block:MergeWith(...) then
              return true
            end
          end
        end
      end
    end
  end
  return AIBlock.super.MergeWith(self, ...)
end

function AIBlock:RemoveNode()
  self.factory:RemoveLuaNode(self:GetUUID())
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, value in pairs(list1) do
        if value.RemoveNode then
          value:RemoveNode()
        else
          for _, block in pairs(value) do
            block:RemoveNode()
          end
        end
      end
    end
  end
end

function AIBlock:PopUp()
  local rootParent = self:GetRoot():GetParent()
  if rootParent then
    rootParent:childSortingOrderChanged(self:GetRoot().uiNode, 0, 0)
  end
end
