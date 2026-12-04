local VisualCodeBlock = ClassEx("VisualCodeBlock", ClassList.VisualCodeScriptNode)
local EventAllParamBlockIDs = {
  [40003] = true,
  [40005] = true,
  [40006] = true,
  [40007] = true,
  [40009] = true,
  [40011] = true,
  [40012] = true,
  [40013] = true,
  [40014] = true,
  [40015] = true,
  [40017] = true,
  [40019] = true,
  [40020] = true,
  [40021] = true,
  [60009] = true,
  [60010] = true,
  [80006] = true,
  [80007] = true,
  [80008] = true,
  [80009] = true,
  [90014] = true,
  [90015] = true,
  [90016] = true,
  [90017] = true
}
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

function VisualCodeBlock:Init(data)
  self.paramNodeList = {}
  self.children = {}
  self.preNode = nil
  self.nextNode = nil
  self.container = nil
  self.parent = nil
  self.bg = nil
  self.isBlock = true
  self.blockType = data.cfg.type
  self.tempNextNode = nil
  self.tempPreNode = nil
  self.tempChilds = {}
  self.tempParent = nil
  self.specialParams = nil
  self.isInvalidEventBlock = false
  self.nextVirtualBlock = nil
  self.lineWidth = VisualCodeDef.blockUIDef.LINEWIDTH
  self.pointHeight = 4
  self.virtualBlockHeight = 56
  self._endWidth = 0
  self.visualCodeCreater = GetInst("VisualCodeCreater")
  self:OnInit()
  self:CreateNode(data.cfg)
  self:InitUiNode()
  if self.cfg.comments and self.cfg.comments.status ~= nil then
    local commentsInst = ClassList.CommentsNode.new()
    self:SetCommentsInst(commentsInst)
    commentsInst:InitData({
      id = self.id,
      typ = VisualCodeDef.CommentsType.blockComments,
      root = self:GetUiNode(),
      blockType = self:GetBlockType(),
      isPreview = self.previewData ~= nil
    })
    commentsInst:loadCommentsFromDB(self.cfg.comments)
  end
end

function VisualCodeBlock:InitColor(cfg)
  local color, strokeColor
  if cfg.menuType then
    color, strokeColor = GetInst("VisualCodeDataManager"):GetToolColor(cfg.menuType)
  elseif self.cfg.ID then
    local paramCsvDef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", self.cfg.ID)
    if paramCsvDef and paramCsvDef.Type then
      cfg.menuType = paramCsvDef.Type
      color, strokeColor = GetInst("VisualCodeDataManager"):GetToolColor(cfg.menuType)
    end
  end
  self.color = color or cc.c3b(0, 0, 0)
  self.strokeColor = strokeColor or cc.c3b(255, 255, 255)
end

function VisualCodeBlock:OnInit()
end

function VisualCodeBlock:GetBlockCfgID()
  return self.cfg.ID
end

function VisualCodeBlock:GetFnID()
  return self.cfg.referId
end

function VisualCodeBlock:SetNextNode(nextNode, isNotSetData)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  if nextNode == nil then
    if not isNotSetData and self.nextNode then
      MainWorkspace:BlockUnPlugStack(self.nextNode:GetId())
    end
    if self.nextNode then
      self.nextNode:SetSwitchUI(true)
    end
    self.nextNode = nil
    return
  end
  if self.nextNode then
    local tmpNextNode = nextNode:GetLinkEnd()
    tmpNextNode:SetNextNode(self.nextNode, true)
  end
  if not isNotSetData then
    MainWorkspace:BlockPlugStack(nextNode:GetId(), self:GetId())
  end
  self.nextNode = nextNode
  nextNode:SetSwitchUI(self:GetSwitchUI())
  nextNode:SetPreNode(self)
  nextNode:ChangeParent(self.uiNode)
end

function VisualCodeBlock:GetNextNode()
  return self.nextNode
end

function VisualCodeBlock:GetPreNode()
  return self.preNode
end

function VisualCodeBlock:SetPreNode(preNode)
  self.preNode = preNode
end

function VisualCodeBlock:SetParent(parent)
  self.parent = parent
end

function VisualCodeBlock:RemoveChild(child)
  if child then
    for key, value in pairs(self.children) do
      if value.child == child then
        value.child:SetSwitchUI(true)
        value.child = nil
        local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
        MainWorkspace:BlockUnPlugStack(child:GetId())
        break
      end
    end
  end
end

function VisualCodeBlock:SetChild(child, index)
  if index <= 0 then
    return
  end
  if child and self.children[index] then
    if self.children[index].child then
      child:GetLinkEnd():SetNextNode(self.children[index].child)
    end
    child:SetSwitchUI(self:GetSwitchUI())
    self.children[index].child = child
    child:ChangeParent(self.uiNode)
    child:SetParent(self)
    child:GetUiNode():setSortingOrder(10000)
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    MainWorkspace:BlockPlugStack(child:GetId(), self.children[index].childParentId)
  end
end

function VisualCodeBlock:GetChildIdx(child)
  local childId = child:GetId()
  for index, value in ipairs(self.children) do
    if value.child and childId == value.child:GetId() then
      return index
    end
  end
  return 0
end

function VisualCodeBlock:GetChildByIdx(index)
  if self.children[index] then
    return self.children[index].child
  end
end

function VisualCodeBlock:SetTempNextNode(tmpBlock)
  if self.tempNextNode == tmpBlock then
    return
  end
  if self.tempNextNode then
    self.tempNextNode:RemoveFromParent()
  end
  self.tempNextNode = tmpBlock
  if tmpBlock then
    if tmpBlock.isBranch and self.nextNode then
      tmpBlock:SetTempHeight(self.nextNode:GetLinkHeight())
      tmpBlock:Refresh()
    end
    tmpBlock:AddTo(self.uiNode)
  end
  local root = self:GetRoot()
  root:RefreshLink()
  root:OnRefreshBlockRoot()
end

function VisualCodeBlock:SetTempPreNode(tmpBlock)
  if self.tempPreNode == tmpBlock then
    return
  end
  if self.tempPreNode then
    self.tempPreNode:RemoveFromParent()
  end
  self.tempPreNode = tmpBlock
  if tmpBlock then
    tmpBlock:AddTo(self.uiNode)
    local offsetX, offsetY = tmpBlock:GetLinkOffset()
    tmpBlock:SetPosition(-offsetX, -tmpBlock:GetSize().height - offsetY)
    if self.cfg.type == VSBlockType.ConditionElse or self.cfg.type == VSBlockType.Condition then
      local width = self:GetBranchTopWidth(1, true)
      tmpBlock:PlayPreTempAnimation(width, offsetX, tmpBlock:GetSize().height - 12)
    else
      tmpBlock:PlayPreTempAnimation(self:GetSize().width, offsetX, tmpBlock:GetSize().height - 12)
    end
  end
end

function VisualCodeBlock:SetTempChild(idx, tmpBlock)
  if not idx and not tmpBlock then
    for key, value in pairs(self.tempChilds) do
      value:RemoveFromParent()
    end
    self.tempChilds = {}
    local root = self:GetRoot()
    root:RefreshLink()
    root:OnRefreshBlockRoot()
    return
  end
  if self.tempChilds[idx] == tmpBlock then
    return
  end
  if self.tempChilds[idx] then
    self.tempChilds[idx]:RemoveFromParent()
  end
  self.tempChilds[idx] = tmpBlock
  if tmpBlock then
    if tmpBlock.isBranch and self.children[idx].child then
      tmpBlock:SetTempHeight(self.children[idx].child:GetLinkHeight())
      tmpBlock:Refresh()
    end
    tmpBlock:GetUiNode():setSortingOrder(10000)
    tmpBlock:AddTo(self.uiNode)
    if self.cfg.type == VSBlockType.ConditionElse or self.cfg.type == VSBlockType.Condition then
      local width = self:GetBranchTopWidth(idx, false)
      tmpBlock:PlayPreTempAnimation(width)
    end
  end
  local root = self:GetRoot()
  root:RefreshLink()
  root:OnRefreshBlockRoot()
end

function VisualCodeBlock:SetTempParent(tmpBlock)
  if self.tempParent == tmpBlock then
    return
  end
  if self.tempParent then
    self.tempParent:RemoveFromParent()
  end
  self.tempParent = tmpBlock
  if tmpBlock and tmpBlock.SetTempHeight then
    tmpBlock:SetTempHeight(self:GetLinkHeight())
    tmpBlock:Refresh()
    tmpBlock:AddTo(self.uiNode)
    tmpBlock:SetPosition(-16, -56)
    if tmpBlock.cfg.type == VSBlockType.ConditionElse or tmpBlock.cfg.type == VSBlockType.Condition then
      if self.cfg.type == VSBlockType.ConditionElse or self.cfg.type == VSBlockType.Condition then
        local width = self:GetBranchTopWidth(1, true)
        tmpBlock:PlayPreTempAnimation(width, self:GetLeftWidth(), tmpBlock.cfg.temp.topHeight - 12)
      else
        tmpBlock:PlayPreTempAnimation(self:GetSize().width, tmpBlock:GetLeftWidth(), self:GetSize().height - 12)
      end
    end
  end
end

function VisualCodeBlock:SetContainer(container)
  self.container = container
end

function VisualCodeBlock:GetContainer()
  return self.container
end

function VisualCodeBlock:PickUp()
  local root = self:GetRoot()
  if self.preNode then
    self.preNode:SetNextNode(nil)
    self.preNode = nil
  end
  if self.container then
    self.container:SetInnerBlock(nil)
    self.container = nil
  end
  self:GetUiNode():setSortingOrder(0)
  if self.parent then
    self.parent:RemoveChild(self)
    self.parent = nil
  end
  if root ~= self then
    root:RefreshLink()
    root:OnRefreshBlockRoot()
  end
  root:SyncStageLayerRect()
  root:PrepareTriggerRect()
end

function VisualCodeBlock:PickUpCmdParam()
  local pickInfo = {}
  if self.preNode then
    pickInfo.mergeType = VisualCodeDef.merge.BE_NEXT
    pickInfo.targetBlockId = self.preNode:GetId()
  elseif self.container then
    pickInfo.mergeType = VisualCodeDef.merge.BE_PARAM
    pickInfo.targetBlockId = self.container:GetId()
    if self.container.cfg and self.container.cfg.check == VisualCodeDef.blockUIDef.ANYGROUP_TYPE and self.container.owner and self.container.owner.cfg and self.container.owner.cfg.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP then
      pickInfo.foreachgroupnode = self.container.owner
    end
    if self.cfg and self.cfg.name == VCBlockName.ForeachGroupArg then
      pickInfo.referId = self.cfg.referId
    end
  elseif self.parent and self.parent:GetBlockType() == VSBlockType.TriggerBlock then
    pickInfo.mergeType = VisualCodeDef.merge.BE_TRIGGER_CHILD
    pickInfo.targetBlockId = self.parent:GetId()
    local groupIdx, childIdx = self.parent:GetChildIdxByBlockId(self:GetId())
    pickInfo.groupIdx = groupIdx
    pickInfo.childIdx = childIdx
  elseif self.parent then
    pickInfo.mergeType = VisualCodeDef.merge.BE_CHILD
    pickInfo.targetBlockId = self.parent:GetId()
    pickInfo.extendParam = self.parent:GetChildIdx(self)
  else
    pickInfo.stageLayerPos = self:GetPosition()
  end
  return pickInfo
end

function VisualCodeBlock:GetLinkEnd()
  local tmpNextNode = self.nextNode
  if tmpNextNode then
    while true do
      if not tmpNextNode.nextNode then
        return tmpNextNode
      else
        tmpNextNode = tmpNextNode.nextNode
      end
    end
  end
  return self
end

function VisualCodeBlock:GetLinkBegin()
  local tmpNode = self.preNode
  if tmpNode then
    while true do
      if not tmpNode.preNode then
        return tmpNode
      else
        tmpNode = tmpNode.preNode
      end
    end
  end
  return self
end

function VisualCodeBlock:RsetParams(cfg)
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
  if GetInst("VCBlockMgr"):IsFuncCallStatement(self.cfg) then
    self:SetSwitchUI(true)
  elseif self.cfg.switch == false then
    self:SetSwitchUI(false)
  end
  self:AutoRefreshRoot()
end

function VisualCodeBlock:CreateNode(cfg)
  if cfg.type == VSBlockType.Function then
    self.uiNode = UIPackage:createObject("ugc_visualcode", "blockFunction")
  elseif cfg.type == VSBlockType.Event then
    self.uiNode = UIPackage:createObject("ugc_visualcode", "blockEvent")
  elseif cfg.type == VSBlockType.Action or cfg.type == VSBlockType.Return then
    self.uiNode = UIPackage:createObject("ugc_visualcode", "blockIcon")
  else
    self.uiNode = UIPackage:createObject("ugc_visualcode", "block")
  end
  self.uiNode:setPivot(0, 0, true)
  self.uiNode:setName(string.format("%d_%d_%s", cfg.com or 1, cfg.type or 1, self:GetId() or ""))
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
    self.tempLine = GLoader:create()
    self.tempLine:setFill(4)
    self.tempLine:setIcon("ui://ugc_visualcode/block_line")
    self.tempLine:setPosition(-8, -8)
    self.tempLine:setSortingOrder(2000)
    self.uiNode:addChild(self.tempLine)
    self.tempLine:setSize(500, 20)
  end
  if cfg.nextBlock then
    self.nextNode = self.visualCodeCreater:CreateNodeByParam(self.uiNode, cfg.nextBlock, self.isTemplate, self.isNew, self.previewData)
    self.nextNode:SetPreNode(self)
  end
  self:OnCreate(cfg)
  if GetInst("VCBlockMgr"):IsFuncCallStatement(self.cfg) then
    self:SetSwitchUI(true)
  elseif self.cfg.switch == false then
    self:SetSwitchUI(false)
  end
  if self.cfg.invalid then
    self:SetInvalid(self.cfg.invalid, true)
  end
  if self:IsNeedAddBtn() then
    self.addBtn = UIPackage:createObject("ugc_visualcode", "btnAddBranch")
    self.uiNode:addChild(self.addBtn)
    self.addBtn:setSortingOrder(10)
    self:RegisterBranchAddEvent(self.addBtn, self.AddParamCmd)
    self.deleteBtn = UIPackage:createObject("ugc_visualcode", "btnRemoveBranch")
    self.uiNode:addChild(self.deleteBtn)
    self.deleteBtn:setSortingOrder(10)
    self:RegisterBranchAddEvent(self.deleteBtn, self.RemoveParamCmd)
  end
  self:Refresh()
end

function VisualCodeBlock:IsNeedAddBtn()
  if self.isTemplate then
    return false
  end
  return self.cfg.ID == 20020 or self.cfg.ID == 2010020 or self.cfg.ID == 2010019 or self.cfg.ID == 10011
end

function VisualCodeBlock:GetParamNum()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(self.cfg.id)
  if block and block.messages and block.messages[1] and block.messages[1].args then
    if self.cfg.ID == 20020 then
      return (#block.messages[1].args + 1) / 2
    elseif #block.messages[1].args then
      return #block.messages[1].args
    end
  end
  return 0
end

function VisualCodeBlock:GetIsNeedAddBtn()
  if self:IsNeedAddBtn() and self:GetParamNum() < 10 then
    return true
  end
  return false
end

function VisualCodeBlock:GetIsNeedRemoveeBtn()
  if self:IsNeedAddBtn() and self:GetParamNum() > 2 then
    return true
  end
  return false
end

function VisualCodeBlock:AddParamCmd()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local datas = {}
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      datas = self:AddParam(datas)
    end,
    revokeFunc = function()
      self:RemoveParam()
    end
  }))
  cmdList:Commit()
end

function VisualCodeBlock:RemoveParamCmd()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcCreater = GetInst("VisualCodeCreater")
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local vblock = MainWorkspace:GetBlockById(self.cfg.id)
  local insertBlockId = -1
  local argNum = #vblock.messages[1].args
  if vblock.messages[1].args[argNum].innerBlock then
    insertBlockId = vblock.messages[1].args[argNum].innerBlock.id
  end
  local luaBlock = vcCreater:GetLuaNode(insertBlockId)
  local vcBlock = MainWorkspace:GetBlockById(insertBlockId)
  if vcBlock and luaBlock and luaBlock.bg then
    local posTab = {
      luaBlock.bg:localToGlobal({
        x = luaBlock.bg:getPosition().x + 100,
        y = 0
      })
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = posTab})
    cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(insertBlockId))
    cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(insertBlockId, posTab[1].x, posTab[1].y))
  end
  local datas = {}
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      datas = self:RemoveParam()
    end,
    revokeFunc = function()
      self:AddParam(datas)
    end
  }))
  cmdList:Commit()
end

function VisualCodeBlock:AddParam(datas)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_EMPTY)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(self.cfg.id)
  datas = datas or {}
  datas[1] = datas[1] or {}
  if self.cfg.ID == 20020 then
    local argsNum = #block.messages[1].args
    block.messages[1].msg = block.messages[1].msg + "%" .. tostring(argsNum + 1) .. "%" .. tostring(argsNum + 2)
    local arg = {}
    arg.type = VCFieldType.DropDown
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
  local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(tab)
  self:RsetParams(uiCfg)
  return datas
end

function VisualCodeBlock:RemoveParam()
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local block = MainWorkspace:GetBlockById(self.cfg.id)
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
  local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(tab)
  self:RsetParams(uiCfg)
  return datas
end

function VisualCodeBlock:RegisterBranchAddEvent(btn, fn)
  if self.isTemplate or self.previewData then
    return
  end
  FuiRegEventAutoRecycle(btn, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(btn, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if fn then
      fn(this)
    end
  end))
end

function VisualCodeBlock:OnCreate(cfg)
end

function VisualCodeBlock:CreateParams(cfg)
  if SpecialCfg[cfg.ID] then
    self.specialParams = {}
  else
    self.specialParams = nil
  end
  if cfg.params then
    for i = 1, #cfg.params do
      local paramNodes = {}
      for j = 1, #cfg.params[i] do
        local visualNode = self.visualCodeCreater:CreateNodeByParam(self.uiNode, cfg.params[i][j], self.isTemplate, self.isNew, self.previewData)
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
    if VisualCodeDef.blockUIDef.JUDGE_UI_ID == self.cfg.ID then
      local nodeList = self:GetParamsByCheck(VisualCodeDef.blockUIDef.UINODE_TYPE)
      if nodeList and nodeList[1] then
        nodeList[1]:SetCheckSpecialBlockFn(cc.handler(self, self.CheckUIBlockSpecial))
      end
    end
  end
end

function VisualCodeBlock:GetIsHasEmpyParam()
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

function VisualCodeBlock:DealSpecial(visualNode)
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
    if visualNode.SetSetDataCallback then
      if check == VisualCodeDef.blockUIDef.UILAYER_TYPE then
        visualNode:SetSetDataCallback(cc.handler(self, self.DoAfterSetUILayer))
      end
      if check == VisualCodeDef.blockUIDef.CODE_OBJECT then
        visualNode:SetSetDataCallback(cc.handler(self, self.DoAfterSetCodeObject))
      end
    end
  end
end

function VisualCodeBlock:DealAllParams(DealFn)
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

function VisualCodeBlock:GetParamsByCheck(check)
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

function VisualCodeBlock:CheckUIBlock(triggerBlock, container)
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

function VisualCodeBlock:CheckUIBlockSpecial(triggerBlock, container)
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

function VisualCodeBlock:DoAfterSetUILayer(blockCfg, params)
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

function VisualCodeBlock:DoAfterSetCodeObject(blockCfg, params)
  if not params.actorType or not params.actorId then
    return {}
  end
  local codeCanvasList = self:GetParamsByCheck(VisualCodeDef.blockUIDef.CODE_CANVAS)
  if codeCanvasList and 0 < #codeCanvasList then
    local workspaceId = codeCanvasList[1].cfg.value
    if not workspaceId then
      return {}
    end
    local brief = GetInst("CodeActorMgr"):GetOneWorkSpace(workspaceId)
    if not brief then
      return {}
    end
    if brief.VCEnterEnv.actorType ~= params.actorType or brief.VCEnterEnv.actorId ~= params.actorId then
      local cmds = {}
      local cmd = codeCanvasList[1]:GetClearDataCmd()
      if cmd then
        table.insert(cmds, cmd)
      end
      local cmdPick, cmdRemove = codeCanvasList[1]:GetClearInnerBlockCmd()
      if cmdPick and cmdRemove then
        table.insert(cmds, cmdPick)
        table.insert(cmds, cmdRemove)
      end
      return cmds
    end
  end
  return {}
end

function VisualCodeBlock:GetCanInputBlockIDList(container)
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

function VisualCodeBlock:CheckSpecialBlock(triggerBlock, container)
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

function VisualCodeBlock:SetBgColor(color, strokeColor, isNotConverData)
  if self.bg then
    if not isNotConverData then
      self.color = color
    end
    self.bg:setColor(color)
    if self.left then
      self.left:setColor(color)
    end
    if strokeColor and self.bgStroke then
      if not isNotConverData then
        self.strokeColor = strokeColor
      end
      self.bgStroke:setColor(strokeColor)
    end
  end
end

function VisualCodeBlock:SetSwitch(bSwitch, bSwitchUI, isFromTrigger)
  if self.triggerFn and not isFromTrigger then
    self.triggerFn(self, nil, nil, bSwitch)
    return true
  end
  local isCanSet = true
  local fnID = self:GetFnID()
  if fnID then
    local switch = GetInst("VCFunctionMgr"):GetFuncDefSwitchState(fnID)
    if switch == false then
      isCanSet = false
    end
  end
  if isCanSet then
    self:SetSwitchData(bSwitch)
  end
  if bSwitchUI == nil then
    bSwitchUI = bSwitch
  end
  self:SetSwitchUI(bSwitchUI)
end

function VisualCodeBlock:SetSwitchData(bSwitch)
  self.cfg.switch = bSwitch
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:SetBlockSwitch(self.cfg.id, bSwitch)
end

function VisualCodeBlock:GetSwitch()
  return self.cfg.switch
end

function VisualCodeBlock:SetInvalid(bInvalid, isOnlyEffect)
  if bInvalid == nil then
    bInvalid = false
  end
  if not isOnlyEffect then
    self.cfg.invalid = bInvalid
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    MainWorkspace:SetInvalid(self.cfg.id, bInvalid)
  end
  if bInvalid then
    self:SetGrayed(bInvalid)
    self:SetParamsSwitchUI(not bInvalid)
  else
    self:SetSwitchUI(self.switchUI)
  end
end

function VisualCodeBlock:GetInvalid()
  return self.cfg.invalid
end

function VisualCodeBlock:SetSWitchByDef(bSwitch)
  if self.parent and self.parent.GetActionBlockIsActive then
    if not bSwitch or self.parent:GetActionBlockIsActive(self) then
      self:SetSwitchData(bSwitch)
    end
  else
    self:SetSwitchData(bSwitch)
  end
end

function VisualCodeBlock:SetSwitchUI(bSwitch, delFuncCall)
  self.switchUI = bSwitch
  if self.isTemplate then
    self.switchUI = true
  end
  if not self:GetInvalid() then
    local funcNotDef = false
    local fnID = self:GetFnID()
    if fnID and GetInst("VCBlockMgr"):IsFuncCallStatement(self:GetCfg()) then
      local declare = GetInst("VCFunctionMgr"):GetFuncDeclareById(fnID)
      if not declare then
        funcNotDef = true
      end
    end
    if delFuncCall then
      funcNotDef = true
    end
    self:SetGrayed(not self.switchUI or funcNotDef)
    if funcNotDef then
      self:SetParamsSwitchUI(false)
    else
      self:SetParamsSwitchUI(self.switchUI)
    end
  end
  if self.nextNode then
    self.nextNode:SetSwitchUI(bSwitch)
  end
  self:SetChildSwitchUI(self.switchUI)
end

function VisualCodeBlock:GetSwitchUI()
  return self.switchUI
end

function VisualCodeBlock:SetChildSwitchUI(bSwitch)
end

function VisualCodeBlock:SetParamsSwitchUI(bSwitch)
  local param
  for i = 1, #self.paramNodeList do
    for j = 1, #self.paramNodeList[i] do
      param = self.paramNodeList[i][j]
      if param.GetInnerBlock then
        local block = param:GetInnerBlock()
        if block then
          block:SetSwitchUI(bSwitch)
        end
      end
    end
  end
end

function VisualCodeBlock:SetGrayed(isGrayed)
  self:SetNodeGrayed(self.bg, isGrayed)
  if self.bgStroke then
    self:SetNodeGrayed(self.bgStroke, isGrayed)
  end
  if self.icon then
    self:SetNodeGrayed(self.icon, isGrayed)
  end
  if self.left then
    self:SetNodeGrayed(self.left, isGrayed)
  end
end

function VisualCodeBlock:SetNodeGrayed(node, isGrayed)
  if isGrayed == nil then
    isGrayed = not self:GetSwitchUI()
  end
  node:setGrayed(isGrayed)
end

function VisualCodeBlock:InitBg(cfg)
  self.bg = self.uiNode:getChild("bg")
  if cfg.type == VSBlockType.Event then
    self:SetBg("ui://ugc_visualcode/event")
    self.icon = self.uiNode:getChild("icon")
    self.left = self.uiNode:getChild("left")
    local icon = "ui://ugc_visualcode/e_icon_"
    if cfg.icon then
      self.icon:setIcon(icon .. tostring(cfg.icon))
      self.icon:setVisible(true)
    else
      self.icon:setVisible(false)
    end
    self:SetBgColor(self.color)
  elseif cfg.type == VSBlockType.Action then
    self:SetBg("ui://ugc_visualcode/action")
    self.icon = self.uiNode:getChild("icon")
    local icon = "ui://ugc_visualcode/a_icon_"
    if cfg.icon then
      icon = icon .. cfg.icon
    else
      icon = icon .. "14"
    end
    self.icon:setIcon(icon)
    self:SetBgColor(self.color)
  elseif cfg.type == VSBlockType.Return then
    self:SetBg("ui://ugc_visualcode/action")
    self.icon = self.uiNode:getChild("icon")
    self:SetBgColor(self.color)
    local icon = "ui://ugc_visualcode/a_icon_"
    if cfg.icon then
      self.icon:setIcon(icon .. tostring(cfg.icon))
      self.icon:setVisible(true)
    else
      self.icon:setVisible(false)
    end
  elseif cfg.type == VSBlockType.Boolean then
    self.bgStroke = self.uiNode:getChild("bgStroke")
    self:SetBg("ui://ugc_visualcode/10")
    self:SetBgColor(self.strokeColor, self.color)
  elseif cfg.type == VSBlockType.Variable then
    self.bgStroke = self.uiNode:getChild("bgStroke")
    self:SetBg("ui://ugc_visualcode/12")
    self:SetBgColor(self.strokeColor, self.color)
  end
  self.bg:setVisible(true)
end

function VisualCodeBlock:SetBg(icon, bgIcon)
  if self.bg then
    self.bg:setIcon(icon)
  end
  if self.bgStroke then
    self.bgStroke:setIcon(bgIcon or icon)
  end
end

function VisualCodeBlock:RefreshLine(paramNodeList, beginX, beginHeight, minWidth, minHeight, endInv)
  local width, height = self:SetLineParam(paramNodeList, beginX, beginHeight, minHeight)
  endInv = endInv or 20
  width = width + endInv
  if minWidth > width then
    width = minWidth
  end
  return width, height
end

function VisualCodeBlock:SetLineParam(paramNodeList, beginX, beginHeight, minHeight)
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

function VisualCodeBlock:OnRefreshBlockRoot()
  ClassList.VisualCodeScriptNode.OnRefreshBlockRoot(self)
  if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
    local height = self:GetLinkHeight()
    if self.left and self.left:isVisible() then
      local scale = self.bg:getScaleY()
      self.left:setSize(20, height - 87 * scale + 2)
    end
  end
end

function VisualCodeBlock:RefreshTopBg()
  if not self.left then
    return false
  end
  local isShow = false
  local bg = "ui://ugc_visualcode/event"
  if self.nextNode or self.tempNextNode then
    self.left:setVisible(true)
    isShow = true
    bg = "ui://ugc_visualcode/event_m"
  else
    self.left:setVisible(false)
    if self.parent then
      bg = "ui://ugc_visualcode/event_in"
    end
  end
  if self.oldBgPath ~= bg then
    self.oldBgPath = bg
    self:SetBg(bg)
  end
  return isShow
end

function VisualCodeBlock:Refresh()
  local beginWidth, beginHeight = self:GetBegin()
  local minWidth, minHeight = self:GetMinSize()
  local endWidth
  local blockType = self.cfg.type
  if blockType == VSBlockType.Variable or blockType == VSBlockType.Boolean then
    endWidth = beginWidth
  end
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
  if blockType == VSBlockType.Boolean then
    if self.parent then
      parentIsTrigger = self.parent:GetBlockType() == VSBlockType.TriggerBlock
    end
    if self._parentIsTrigger == nil then
      self._parentIsTrigger = false
    end
    if parentIsTrigger then
      beginWidth = 10
      endWidth = endWidth - 20
    end
    if parentIsTrigger ~= self._parentIsTrigger then
      self.bg:setVisible(not parentIsTrigger)
      if parentIsTrigger then
        self.bgStroke:setIcon("ui://ugc_visualcode/block_c")
        self.bgStroke:setColor(cc.c3b(106, 169, 77))
      else
        self.bgStroke:setIcon("ui://ugc_visualcode/10")
        self.bgStroke:setColor(self.strokeColor)
      end
      self._parentIsTrigger = parentIsTrigger
    end
  end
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
  height = height + beginHeight + self:GetEndHeight()
  if blockType == VSBlockType.Event or blockType == VSBlockType.Function then
    local scale = height / 90
    if self:RefreshTopBg() then
      self.left:setPosition(0, 87 * scale - 2)
    end
    self._endWidth = 39 * scale
    self.bg:setSize(width / scale, 90)
    self.bg:setScale(scale, scale)
    self.bg:setPosition(0, 0)
    if self.icon then
      self.icon:setPosition(36, height / 2)
    end
    if self.iconText then
      self.iconText:setPosition(35, height / 2)
    end
  elseif blockType == VSBlockType.Action then
    self.bg:setSize(width, height)
    self.bg:setPosition(0, 0)
    if self.icon then
      self.icon:setPosition(16, height / 2 - 16)
    end
  elseif blockType == VSBlockType.Return then
    self.bg:setSize(width, height)
    self.bg:setPosition(0, 0)
    if self.icon then
      self.icon:setPosition(16, height / 2 - 16)
    end
  elseif blockType == VSBlockType.Boolean then
    local imgH = 96
    local scale = 0
    if parentIsTrigger then
      imgH = 87
      scale = (height - blockInv * 2) / imgH
    else
      scale = (height - self.lineWidth * 2) / imgH
    end
    local offsetX = beginWidth * (scale - 1)
    if not parentIsTrigger then
      width = width + offsetX * 2
    end
    if self.bgStroke then
      self.bgStroke:setSize((width - self.lineWidth * 2) / scale, imgH)
      self.bgStroke:setScale(scale, scale)
      self.bgStroke:setPosition(self.lineWidth, self.lineWidth)
    end
    self._endWidth = 45 * scale
    if not parentIsTrigger then
      self.bg:setPosition(0, 0)
      scale = height / 96
      self.bg:setSize(width / scale, 96)
      self.bg:setScale(scale, scale)
      self:SetOffsetXLine(offsetX, self.paramNodeList)
    end
  elseif blockType == VSBlockType.Variable then
    if not self.isTemplate then
      self:RefreshEventParam()
    end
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
  end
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
  self:CheckActionIsInLoopBlock()
  return width, height
end

function VisualCodeBlock:GetEndWidth()
  return self._endWidth or 0
end

function VisualCodeBlock:GetIsInvalidEventBlock()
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

function VisualCodeBlock:RefreshEventParam()
  if EventAllParamBlockIDs[self.cfg.ID] then
    local root = self:GetRoot()
    if root then
      if root:GetBlockType() == VSBlockType.Event then
        if root:GetNextNode() == nil or root == self then
          self.isInvalidEventBlock = false
          self:SetLeftTipsIcon(false)
          return
        end
        local tranParam = root:GetCfg().TranParam
        if tranParam then
          for i = 1, #tranParam do
            if tranParam[i] == self.cfg.ID then
              self.isInvalidEventBlock = false
              self:SetLeftTipsIcon(false)
              return
            end
          end
        end
        self.isInvalidEventBlock = true
        self:SetLeftTipsIcon(true, "icon_warn")
      elseif root:GetBlockType() == VSBlockType.TriggerBlock then
        local events = root:GetEventBlock()
        if events then
          for i = 1, #events do
            if events[i].block then
              local tranParam = events[i].block:GetCfg().TranParam
              if tranParam then
                for j = 1, #tranParam do
                  if tranParam[j] == self.cfg.ID then
                    self.isInvalidEventBlock = false
                    self:SetLeftTipsIcon(false)
                    return
                  end
                end
              end
            end
          end
        end
        self.isInvalidEventBlock = true
        self:SetLeftTipsIcon(true, "icon_warn")
      else
        self.isInvalidEventBlock = false
        self:SetLeftTipsIcon(false)
      end
    end
  end
end

function VisualCodeBlock:GetAllInnerBlock()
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

function VisualCodeBlock:GetAllBlock(tab)
  if tab then
    table.insert(tab, self)
    local innerBlocks = self:GetAllInnerBlock()
    for i = 1, #innerBlocks do
      innerBlocks[i]:GetAllBlock(tab)
    end
    if self.nextNode then
      self.nextNode:GetAllBlock(tab)
    end
  end
end

function VisualCodeBlock:SetLeftTipsIcon(isShow, icon)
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

function VisualCodeBlock:ShowTips()
end

function VisualCodeBlock:SetParamsFontColor(color)
  self:DealAllParams(function(param)
    if param.SetTextColor then
      param:SetTextColor(color)
    end
  end)
end

function VisualCodeBlock:SetOffsetXLine(offsetX, paramNodeList)
  for i = 1, #paramNodeList do
    for j = 1, #paramNodeList[i] do
      local pos = paramNodeList[i][j]:GetPosition()
      paramNodeList[i][j]:SetPosition(pos.x + offsetX, pos.y)
    end
  end
end

function VisualCodeBlock:GetLinkHeight()
  local _, offsetY = self:GetLinkOffset()
  local height = self:GetSize().height + offsetY
  if self.tempNextNode then
    local _, offsetYTemp = self.tempNextNode:GetLinkOffset()
    height = height + self.tempNextNode:GetSize().height + offsetYTemp
    if self.tempNextNode.isBranch then
      return height
    end
  end
  if self.isSelected then
    height = height + self.virtualBlockHeight
  end
  if self.nextNode then
    return height + self.nextNode:GetLinkHeight()
  else
    return height
  end
end

function VisualCodeBlock:GetLinkWidth(preOffsetX)
  preOffsetX = preOffsetX or 0
  local offsetX, _ = self:GetLinkOffset()
  local width = self:GetSize().width + offsetX + preOffsetX
  local nextWidth = 0
  if self.nextNode then
    nextWidth = self.nextNode:GetLinkWidth(offsetX + preOffsetX)
  end
  if width > nextWidth then
    return width
  else
    return nextWidth
  end
end

function VisualCodeBlock:CancelPreTempAnimation()
  if self.animHandlerPreTemp then
    GetInst("MiniUIScheduler"):unreg(self.animHandlerPreTemp)
    self.animHandlerPreTemp = nil
  end
  if self.exitkeyPreTemp then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.tempLine, self.exitkeyPreTemp)
    self.exitkeyPreTemp = nil
  end
end

function VisualCodeBlock:PlayPreTempAnimation(width, x, y)
  self:CancelPreTempAnimation()
  local beginWidth = 32
  if self.tempLine then
    self.tempLine:setSize(beginWidth, 20)
    self.tempLine:setPosition(x and x - 8 or -8, y or -8)
  else
    return
  end
  local t = 0
  local a = 35000
  local w = beginWidth
  self.animHandlerPreTemp = GetInst("MiniUIScheduler"):regGloabel(function()
    t = t + 0.02
    w = beginWidth + a * t * t * 0.5
    if w >= width + 6 then
      self.tempLine:setSize(width + 6, 20)
      self:CancelAnimation()
    else
      self.tempLine:setSize(w, 20)
    end
  end, 0.02)
  self.exitkeyPreTemp = GetInst("MiniUIEventDispatcher"):addEventListener(self.tempLine, UIEventType_Exit, cc.handler(self, function(this)
    this:CancelPreTempAnimation()
  end), 104)
end

function VisualCodeBlock:RefreshLink(x, y)
  local width, height = self:Refresh()
  local offsetX, offsetY = self:GetLinkOffset()
  if self.tempNextNode then
    self.tempNextNode:RefreshLink(offsetX, height + offsetY)
    local lineWidth = width
    if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
      lineWidth = width - offsetX - self._endWidth
    elseif self.cfg.type == VSBlockType.ConditionElse or self.cfg.type == VSBlockType.Condition then
      lineWidth = self.tempNextNode:GetSize().width
    end
    self.tempNextNode:PlayPreTempAnimation(lineWidth)
    local _, offsetYTemp = self.tempNextNode:GetLinkOffset()
    if self.tempNextNode.isBranch then
      offsetX = offsetX + self.tempNextNode:GetLeftWidth()
      height = height + self.tempNextNode:GetTopMiniHeight()
    else
      height = height + self.tempNextNode:GetSize().height + offsetYTemp
    end
  end
  local h = height + offsetY
  if self.isSelected and self.nextVirtualBlock then
    self.nextVirtualBlock:setPosition(offsetX + blockInv, h + blockInv)
    h = h + self.virtualBlockHeight + blockInv
  end
  if self.nextNode then
    local nextOffsetx, nexth = self.nextNode:RefreshLink(offsetX, h)
    h = h + nexth
    offsetX = offsetX + nextOffsetx
  end
  if x and y then
    self:SetPosition(x, y)
  end
  return offsetX, h
end

function VisualCodeBlock:GetLinkOffset()
  if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
    return 16 + blockInv, -blockInv
  end
  return 0, -blockInv
end

function VisualCodeBlock:GetBegin()
  if self.cfg.type == VSBlockType.Event then
    return 73, blockInv
  elseif self.cfg.type == VSBlockType.Action then
    return 58, blockInv
  elseif self.cfg.type == VSBlockType.Return then
    return 58, 0
  elseif self.cfg.type == VSBlockType.Boolean then
    return 48, 0
  elseif self.cfg.type == VSBlockType.Variable then
    return 43, 0
  end
  return 40, 0
end

function VisualCodeBlock:GetEndHeight()
  if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
    return blockInv
  elseif self.cfg.type == VSBlockType.Action then
    return blockInv
  end
  return 0
end

function VisualCodeBlock:GetMinSize()
  if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
    return 128, 60
  elseif self.cfg.type == VSBlockType.Action then
    return 80, 60
  elseif self.cfg.type == VSBlockType.Return then
    return 80, 56
  elseif self.cfg.type == VSBlockType.Boolean then
    return 76, 56
  elseif self.cfg.type == VSBlockType.Variable then
    return 50, 56
  end
  return 61, 56
end

function VisualCodeBlock:RefreshRoot()
  local root = self:GetRoot()
  root:RefreshLink()
  root:OnRefreshBlockRoot()
end

function VisualCodeBlock:GetRoot()
  if self.preNode then
    return self.preNode:GetRoot()
  elseif self.parent then
    return self.parent:GetRoot()
  elseif self.container then
    return self.container:GetRoot()
  else
    return self
  end
end

function VisualCodeBlock:SetInTriggerFn(fn)
  self.triggerFn = fn
end

function VisualCodeBlock:OnClick()
  if self.container then
    self.container:OnClick()
  else
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BLOCK, {block = self})
  end
end

function VisualCodeBlock:SetIsSelected(isSelected)
  if self.triggerFn then
    self.triggerFn(self, isSelected)
    return
  end
  if self.isSelected == isSelected then
    return
  end
  self.isSelected = isSelected
  self.virtualBlockSelected = nil
  if self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function or self.cfg.type == VSBlockType.Action then
    if isSelected then
      if not self.nextVirtualBlock then
        self.nextVirtualBlock = self:AddVirtualBlock()
      end
    elseif self.nextVirtualBlock then
      self.nextVirtualBlock:removeFromParent()
      self.nextVirtualBlock = nil
    end
    self:AutoRefreshRoot()
  end
end

function VisualCodeBlock:AddVirtualBlock()
  local virtualBlock = GLoader:create()
  virtualBlock:setIcon("ui://ugc_visualcode/action_add")
  self.uiNode:addChild(virtualBlock)
  virtualBlock:setSize(160, 56)
  virtualBlock:setTouchable(true)
  virtualBlock:setSortingOrder(20000)
  self:RegisterBlockAddEvent(virtualBlock, "ui://ugc_visualcode/action_")
  return virtualBlock
end

function VisualCodeBlock:RegisterBlockAddEvent(virtualBlock, icon)
  self.virtualBlock = virtualBlock
  self.iconUrl = icon
  FuiRegEventAutoRecycle(virtualBlock, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(virtualBlock, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    this:OpenSelected(virtualBlock, self.iconUrl)
  end))
end

function VisualCodeBlock:OpenSelectedExt()
  if self.virtualBlock and self.iconUrl then
    self:OpenSelected(self.virtualBlock, self.iconUrl)
  end
end

function VisualCodeBlock:OpenSelected(virtualBlock, icon)
  if virtualBlock == nil then
    return
  end
  if self.virtualBlockSelected then
    if self.virtualBlockSelected.virtualBlock ~= virtualBlock then
      self.virtualBlockSelected.virtualBlock:setIcon(self.virtualBlockSelected.icon .. "add")
      local pos = self.virtualBlockSelected.virtualBlock:getPosition()
      self.virtualBlockSelected.virtualBlock:setPosition(pos.x, pos.y)
      self.virtualBlockSelected = nil
    else
      return
    end
  end
  self.virtualBlockSelected = {virtualBlock = virtualBlock, icon = icon}
  virtualBlock:setIcon(icon .. "select")
  local pos = virtualBlock:getPosition()
  virtualBlock:setPosition(pos.x, pos.y)
  local msg = {
    virtualBlock = virtualBlock,
    isTrigger = false,
    triggerGroup = VisualCodeDef.triggerGroup.action
  }
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS, msg)
end

function VisualCodeBlock:SetSelectedParams(params)
  if params then
    if self.triggerFn then
      self.triggerFn(nil, nil, params)
      return
    end
    if self.virtualBlockSelected and params.blockCfg then
      local cmdMG = GetInst("VisualCodeCmdManager")
      local cmdList = cmdMG:NewCmdBranch()
      local blockId = VCGenUUIDString()
      cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(params.blockCfg, blockId))
      cmdList:AddAndExecteSubCmd(cmdMG:BeNext(self:GetId(), blockId, true))
      cmdList:Commit()
      local block = self.visualCodeCreater:GetLuaNode(blockId)
      if block then
        block:OnClick()
        if block:GetBlockType() == VSBlockType.ConditionElse or block:GetBlockType() == VSBlockType.Condition then
          block:OpenSelected(block:GetFirstVirtualBlock(), "ui://ugc_visualcode/action_")
        else
          block:OpenSelected(block.nextVirtualBlock, "ui://ugc_visualcode/action_")
        end
      end
      GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(params.blockCfg)
    end
  end
end

function VisualCodeBlock:SetKeyVal(key, value)
  VisualCodeBlock.super.SetKeyVal(self, key, value)
  if self.nextNode then
    self.nextNode:SetKeyVal(key, value)
  end
  self:SetParamsKeyVal(key, value)
  if self.children then
    for _, block in ipairs(self.children) do
      if block.child then
        block.child:SetKeyVal(key, value)
      end
    end
  end
end

function VisualCodeBlock:SetParamsKeyVal(key, value)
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

function VisualCodeBlock:SyncStageLayerRect()
  local root = self:GetRoot()
  if root == self then
    local pos = self:GetPosition()
    local rect = self:GetBlockRect()
    local param = {
      {
        x = pos.x + rect.x,
        y = pos.y + rect.y
      },
      {
        x = pos.x + rect.x + rect.width,
        y = pos.y + rect.y + rect.height
      }
    }
    self.rangRect = param
    self._msgHandler:dispatcher(VisualCodeDef.msg.SYNC_BLOCK_RECT)
  else
    root:SyncStageLayerRect()
  end
end

function VisualCodeBlock:PrepareTriggerRect()
  VisualCodeBlock.super.PrepareTriggerRect(self)
  self.drgeTriggerInfo = {
    rect = {}
  }
  local iWidth, iHegiht = self:GetTriggerWidthHeight()
  local xOffset = self:GetTriggerOffsetX()
  local size = self:GetSize()
  local cfgType = self.blockType
  local parentIsTrigger = self.parent and self.parent:GetBlockType() == VSBlockType.TriggerBlock
  if cfgType == VSBlockType.Event or cfgType == VSBlockType.Function or cfgType == VSBlockType.Action then
    local rect = {
      {
        x = xOffset,
        y = size.height
      },
      {
        x = xOffset + iWidth,
        y = size.height + iHegiht
      }
    }
    if cfgType == VSBlockType.Event or cfgType == VSBlockType.Function then
      rect[2].x = rect[2].x + 70
    else
      rect[2].x = rect[2].x + 50
      rect[1].x = rect[1].x + 16
    end
    if parentIsTrigger then
      self.triggerInfo.nextChildRect = rect
    else
      self.triggerInfo.outputRect = rect
    end
  elseif parentIsTrigger and self.cfg.type == VSBlockType.Boolean then
    local rect = {
      {
        x = xOffset,
        y = size.height
      },
      {
        x = xOffset + iWidth,
        y = size.height + iHegiht
      }
    }
    self.triggerInfo.nextChildRect = rect
  end
  if cfgType == VSBlockType.Action and nil == self.preNode and nil == self.parent then
    local rect = {
      {
        x = xOffset,
        y = -iHegiht
      },
      {
        x = xOffset + iWidth,
        y = 0
      }
    }
    self.triggerInfo.inputRect = rect
  end
  self:localToGlobal(self.triggerInfo)
  self._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
  local offsetX, offsetY = self:GetLinkOffset()
  local width = self:GetSize().width + offsetX
  local height = self:GetSize().height + offsetY
  if cfgType == VSBlockType.Action or cfgType == VSBlockType.Event or cfgType == VSBlockType.Function then
    local inputRect = self.triggerInfo.inputRect
    local outputRect = self.triggerInfo.outputRect or self.triggerInfo.nextChildRect
    if inputRect then
      self.triggerInfo.stayerRect = {
        {
          x = inputRect[1].x,
          y = inputRect[1].y
        },
        {
          x = inputRect[1].x + width,
          y = outputRect[2].y
        }
      }
    else
      self.triggerInfo.stayerRect = {
        {
          x = outputRect[1].x,
          y = outputRect[1].y - height
        },
        {
          x = outputRect[1].x + width,
          y = outputRect[2].y
        }
      }
    end
  end
  if self.nextNode then
    self.nextNode:PrepareTriggerRect()
  end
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
  if self.children then
    for _, value in ipairs(self.children) do
      if value.child then
        value.child:PrepareTriggerRect()
      end
    end
  end
  self:RefreshBlockName()
end

function VisualCodeBlock:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
  if not self.drgeTriggerInfo.rectInit then
    local iWidth, iHegiht = self:GetTriggerWidthHeight()
    local xOffset = 0
    local endLuaNode = self:GetLinkEnd()
    if self.cfg.type == VSBlockType.Action or self.cfg.type == VSBlockType.Return then
      local rect = {
        {x = xOffset, y = 0},
        {
          x = xOffset + iWidth,
          y = iHegiht
        }
      }
      local pos = {x = 0, y = 0}
      if endLuaNode ~= self then
        pos = endLuaNode.uiNode:localToGlobal({x = 0, y = 0})
        pos = self.uiNode:globalToLocal({
          x = pos.x,
          y = pos.y
        })
      end
      local size = endLuaNode:GetSize()
      local endRect = {
        {
          x = xOffset,
          y = pos.y + size.height - iHegiht
        },
        {
          x = xOffset + iWidth,
          y = pos.y + size.height
        }
      }
      self.drgeTriggerInfo.rect.beginRect = rect
      self.drgeTriggerInfo.rect.endRect = endRect
    elseif self.cfg.type == VSBlockType.Event or self.cfg.type == VSBlockType.Function then
      local pos = {x = 0, y = 0}
      if endLuaNode ~= self then
        pos = endLuaNode.uiNode:localToGlobal({x = 0, y = 0})
        pos = self.uiNode:globalToLocal({
          x = pos.x,
          y = pos.y
        })
      end
      local size = endLuaNode:GetSize()
      local endRect = {
        {
          x = xOffset,
          y = pos.y + size.height - iHegiht
        },
        {
          x = xOffset + iWidth + 70,
          y = pos.y + size.height
        }
      }
      self.drgeTriggerInfo.rect.endRect = endRect
    elseif self.cfg.type == VSBlockType.Boolean or self.cfg.type == VSBlockType.Variable or self.cfg.type == VSBlockType.CustomVar then
      local size = endLuaNode:GetSize()
      local endRect = {
        {x = 0, y = 0},
        {
          x = iWidth,
          y = size.height
        }
      }
      self.drgeTriggerInfo.rect.insertRect = endRect
    end
    self.drgeTriggerInfo.originRect = table.clone(self.drgeTriggerInfo.rect)
    self.drgeTriggerInfo.rectInit = true
    self.drgeTriggerInfo.beginLuaNode = self
    self.drgeTriggerInfo.endLuaNode = endLuaNode
  end
  self.drgeTriggerInfo.rect = table.clone(self.drgeTriggerInfo.originRect)
  self:localToGlobal(self.drgeTriggerInfo.rect)
  self._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {
    tab = self.drgeTriggerInfo.rect
  })
  self.drgeTriggerInfo.range = GetInst("VisualCodeInterface"):CalRange(self.drgeTriggerInfo.rect)
end

function VisualCodeBlock:MergeWith(...)
  if self.children then
    for _, value in ipairs(self.children) do
      if value.child and value.child:MergeWith(...) then
        return true
      end
    end
  end
  if self.nextNode and self.nextNode:MergeWith(...) then
    return true
  end
  local windRect = GetInst("VisualCodeUIHelper"):GetWindowRect()
  if self.paramNodeList and self.triggerInfo and self.triggerInfo and self.triggerInfo.stayerRect and not self:TriggerRectCheck(windRect, self.triggerInfo.stayerRect) then
    return false
  end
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
  return VisualCodeBlock.super.MergeWith(self, ...)
end

function VisualCodeBlock:CreateTempBlock(dragInfo)
  if not (dragInfo and dragInfo.ctrlLuaBlock) or dragInfo.targetLuaBlock ~= self then
    return
  end
  if dragInfo.mergeType == VisualCodeDef.merge.BE_NEXT then
    if nil == self.tempNextNode then
      local tmpNode = dragInfo.ctrlLuaBlock:GetTempNode()
      if tmpNode then
        local dragBlock = dragInfo.ctrlLuaBlock
        if dragBlock.isBranch then
          if dragBlock.children[1] and dragBlock.children[1].child then
            tmpNode.isBranch = false
          else
            tmpNode.isBranch = true
          end
        end
        self:SetTempNextNode(tmpNode)
      else
        print("create tmp node return empty!!!")
      end
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PRE then
    if nil == self.tempPreNode then
      local tmpNode = dragInfo.ctrlLuaBlock:GetTempNode()
      if tmpNode then
        self:SetTempPreNode(tmpNode)
      else
        print("create tmp node return empty!!!")
      end
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_CHILD then
    if nil == self.tempChilds[dragInfo.extendParam] then
      local tmpNode = dragInfo.ctrlLuaBlock:GetTempNode()
      if tmpNode then
        local dragBlock = dragInfo.ctrlLuaBlock
        if dragBlock.isBranch then
          if dragBlock.children[1] and dragBlock.children[1].child then
            tmpNode.isBranch = false
          else
            tmpNode.isBranch = true
          end
        end
        self:SetTempChild(dragInfo.extendParam, tmpNode)
      else
        print("create tmp node return empty!!!")
      end
    end
  elseif dragInfo.mergeType == VisualCodeDef.merge.BE_PARENT and nil == self.tempParent then
    local tmpNode = dragInfo.ctrlLuaBlock:GetTempNode()
    if tmpNode then
      self:SetTempParent(tmpNode)
    else
      print("create tmp node return empty!!!")
    end
  end
end

function VisualCodeBlock:ClearTempBlock()
  self:SetTempNextNode(nil)
  self:SetTempPreNode(nil)
  self:SetTempChild(nil, nil)
  self:SetTempParent(nil)
end

function VisualCodeBlock:RemoveNode()
  GetInst("VisualCodeCreater"):RemoveBlock(self:GetId())
  if self.nextNode then
    self.nextNode:RemoveNode()
  end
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
  if self.children then
    for _, value in ipairs(self.children) do
      if value.child then
        value.child:RemoveNode()
      end
    end
  end
end

function VisualCodeBlock:PopUp()
  local rootParent = self:GetRoot():GetParent()
  if rootParent then
    rootParent:childSortingOrderChanged(self:GetRoot().uiNode, 0, 0)
  end
end

function VisualCodeBlock:FindActionParentBlock(fn)
  if not fn then
    return false
  end
  local beginBlock = self:GetLinkBegin()
  if beginBlock.parent then
    if fn(beginBlock.parent) then
      return true
    end
    return beginBlock.parent:FindActionParentBlock(fn)
  end
  return false
end

function VisualCodeBlock:CheckActionIsInLoopBlock()
  if self.cfg.ID == 5000004 then
    if self:GetPreNode() or self.parent then
      local flag = self:FindActionParentBlock(function(block)
        if block and block.cfg and (block.cfg.ID == 5000001 or block.cfg.ID == 5000002 or block.cfg.ID == 5000003) then
          return true
        end
        return false
      end)
      self:SetInvalid(not flag)
    elseif self:GetInvalid() then
      self:SetInvalid(false)
    end
  end
end
