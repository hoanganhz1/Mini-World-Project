local VisualCodeBranchBlock = ClassEx("VisualCodeBranchBlock", ClassList.VisualCodeBlock)
local blockInv = VisualCodeDef.blockUIDef.BLOCKINV

function VisualCodeBranchBlock:Init(data)
  self.isBranch = true
end

function VisualCodeBranchBlock:OnInit()
  self.branchNodeList = {}
  self.paramNodeZOrder = 1000
  self.bgZOrder = 100
end

function VisualCodeBranchBlock:RsetParams(cfg)
  if cfg.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP and self.cfg.ID == cfg.ID then
    self.cfg = cfg
    if self.paramNodeList then
      for _, list1 in ipairs(self.paramNodeList) do
        for _, param in ipairs(list1) do
          for _, v in ipairs(param) do
            if v.innerBlock then
              v.innerBlock:RemoveNode()
            end
            if v.RemoveNode then
              v:RemoveNode()
            end
            v:RemoveFromParent()
          end
        end
      end
    end
    self.paramNodeList = {}
    self.specialParams = {}
    if cfg.params then
      local index = 1
      local paramNodes = {}
      local paramsLine = cfg.params[1].param
      for j = 1, #paramsLine do
        local visualNodeLine = {}
        for m = 1, #paramsLine[j] do
          local visualNode = self.visualCodeCreater:CreateNodeByParam(self.uiNode, paramsLine[j][m], self.isTemplate, self.isNew, self.previewData)
          if visualNode then
            visualNode:GetUiNode():setSortingOrder(self.paramNodeZOrder)
            if visualNode.SetOwner then
              visualNode:SetOwner(self)
            end
            if visualNode.SetParentColor then
              visualNode:SetParentColor(self.color, self.strokeColor)
            end
            table.insert(visualNodeLine, visualNode)
          end
        end
        table.insert(paramNodes, visualNodeLine)
      end
      table.insert(self.paramNodeList, index, paramNodes)
    end
    local flg = self:GetKeyVal(VisualCodeDef.blockFlgKey.touchDrag)
    self:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, flg)
  end
end

function VisualCodeBranchBlock:SetInvalid(bInvalid, isOnlyEffect)
  self.super.SetInvalid(self, bInvalid, isOnlyEffect)
  if bInvalid == nil then
    bInvalid = false
  end
  self:SetChildSwitchUI(not bInvalid)
end

function VisualCodeBranchBlock:CreateNode(cfg)
  self.paramNodeList = {}
  self.uiNode = UIPackage:createObject("ugc_visualcode", "elseifBlock")
  self.uiNode:setPivot(0, 0, true)
  self.uiNode:setName(cfg.name or "theBlock" .. self:GetId())
  self:InitColor(cfg)
  if self._parentUiNode then
    self._parentUiNode:addChild(self.uiNode)
  end
  self.topBlock = self.uiNode:getChild("topBlock")
  self.left_1 = self.uiNode:getChild("left_1")
  self.left_1:setIcon("ui://ugc_visualcode/left")
  self.topBlock:setColor(self.color)
  self.left_1:setColor(self.color)
  local data = {
    left = self.left_1,
    branchBg = self.topBlock
  }
  table.insert(self.branchNodeList, data)
  if cfg.type == VSBlockType.ConditionElse then
    if self.isTemplate ~= 1 then
      self.addBranchBtn = UIPackage:createObject("ugc_visualcode", "btnAddBranch")
      self.uiNode:addChild(self.addBranchBtn)
      self.addBranchBtn:setSortingOrder(self.paramNodeZOrder)
      self:RegisterBranchAddEvent(self.addBranchBtn, self.AddBranchCmd)
    end
    self.branchBtnList = {}
  else
    self.loopIcon = GLoader:create()
    self.uiNode:addChild(self.loopIcon)
    self.loopIcon:setIcon("ui://ugc_visualcode/loop_icon")
    self.loopIcon:setSize(16, 16)
    self.loopIcon:setSortingOrder(self.paramNodeZOrder)
  end
  if cfg.params then
    local paramsSize = #cfg.params
    for i = 1, paramsSize do
      self:CreateParamNodes(cfg.params[i], i)
      if 1 < i then
        self:AddBranchBgUI()
      end
    end
    if 2 < paramsSize then
      for i = 1, paramsSize - 2 do
        self:AddBranchRemoveBtn()
      end
    elseif paramsSize == 2 then
      self:AddBranchRemoveBtn()
    end
  end
  if self.isTemplate == true and self.branchNodeList and #self.branchNodeList <= 1 then
    self.left_1:setVisible(false)
  end
  if cfg.nextBlock then
    self.nextNode = self.visualCodeCreater:CreateNodeByParam(self.uiNode, cfg.nextBlock, self.isTemplate, self.isNew, self.previewData)
    self.nextNode:SetPreNode(self)
  end
  if cfg.temp then
    self.topBlock:setColor({
      r = 0,
      g = 0,
      b = 0
    })
    self.left_1:setColor({
      r = 0,
      g = 0,
      b = 0
    })
    self.tempLine = GLoader:create()
    self.tempLine:setFill(4)
    self.tempLine:setIcon("ui://ugc_visualcode/block_line")
    self.tempLine:setPosition(-8, -8)
    self.tempLine:setSortingOrder(2000)
    self.uiNode:addChild(self.tempLine)
    self.tempLine:setSize(500, 20)
  end
  self:Refresh()
end

function VisualCodeBranchBlock:CreateParamNodes(params, index)
  local paramNodes = {}
  local paramsLine = params.param
  for j = 1, #paramsLine do
    local visualNodeLine = {}
    for m = 1, #paramsLine[j] do
      local visualNode = self.visualCodeCreater:CreateNodeByParam(self.uiNode, paramsLine[j][m], self.isTemplate, self.isNew, self.previewData)
      if visualNode then
        visualNode:GetUiNode():setSortingOrder(self.paramNodeZOrder)
        if visualNode.SetOwner then
          visualNode:SetOwner(self)
        end
        if visualNode.SetParentColor then
          visualNode:SetParentColor(self.color, self.strokeColor)
        end
        table.insert(visualNodeLine, visualNode)
      end
    end
    table.insert(paramNodes, visualNodeLine)
  end
  table.insert(self.paramNodeList, index, paramNodes)
  table.insert(self.children, index, {
    childParentId = params.childParentId
  })
  if params.child then
    local child = self.visualCodeCreater:CreateNodeByParam(self.uiNode, params.child, self.isTemplate, self.isNew, self.previewData)
    child:GetUiNode():setSortingOrder(10000)
    if child then
      self.children[index].child = child
      child:SetParent(self)
    end
  end
  return paramNodes
end

function VisualCodeBranchBlock:GetIsHasEmpyParam()
  local block
  for i = 1, #self.paramNodeList do
    for j = 1, #self.paramNodeList[i] do
      for m = 1, #self.paramNodeList[i][j] do
        block = self.paramNodeList[i][j][m]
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
  end
  return false
end

function VisualCodeBranchBlock:DealAllParams(DealFn)
  if DealFn then
    for i = 1, #self.paramNodeList do
      for j = 1, #self.paramNodeList[i] do
        for m = 1, #self.paramNodeList[i][j] do
          local param = self.paramNodeList[i][j][m]
          if DealFn(param) then
            break
          end
        end
      end
    end
  end
end

function VisualCodeBranchBlock:SetChildSwitchUI(bSwitch)
  if self.children then
    for i = 1, #self.children do
      if self.children[i].child then
        self.children[i].child:SetSwitchUI(bSwitch)
      end
    end
  end
end

function VisualCodeBranchBlock:SetGrayed(isGrayed)
  if self.loopIcon then
    self:SetNodeGrayed(self.loopIcon, isGrayed)
  end
  for i = 1, #self.branchNodeList do
    self:SetBranchGrayed(self.branchNodeList[i])
  end
  if self.branchBtnList then
    for i = 1, #self.branchBtnList do
      self:SetNodeGrayed(self.branchBtnList[i], isGrayed)
    end
  end
end

function VisualCodeBranchBlock:SetBranchGrayed(branch, isGrayed)
  self:SetNodeGrayed(branch.left, isGrayed)
  self:SetNodeGrayed(branch.branchBg, isGrayed)
end

function VisualCodeBranchBlock:SetParamsSwitchUI(bSwitch)
  local param
  for i = 1, #self.paramNodeList do
    for j = 1, #self.paramNodeList[i] do
      for m = 1, #self.paramNodeList[i][j] do
        param = self.paramNodeList[i][j][m]
        if param.GetInnerBlock then
          local block = param:GetInnerBlock()
          if block then
            block:SetSwitchUI(bSwitch)
          end
        end
      end
    end
  end
end

function VisualCodeBranchBlock:AddBranchRemoveBtn()
  local btnRemoveBranch = UIPackage:createObject("ugc_visualcode", "btnRemoveBranch")
  self.uiNode:addChild(btnRemoveBranch)
  btnRemoveBranch:setSortingOrder(self.paramNodeZOrder)
  self:SetNodeGrayed(btnRemoveBranch)
  table.insert(self.branchBtnList, btnRemoveBranch)
  self:RegisterBranchAddEvent(btnRemoveBranch, self.RemoveBranchCmd)
end

function VisualCodeBranchBlock:RegisterBranchAddEvent(btn, fn)
  if self.isTemplate or self.previewData then
    return
  end
  FuiRegEventAutoRecycle(btn, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
  end))
  FuiRegEventAutoRecycle(btn, UIEventType_TouchEnd, cc.handler(self, function(this, context)
    if fn then
      fn(this, btn.index)
    end
  end))
end

function VisualCodeBranchBlock:AddBranchCmd()
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local index = #self.branchNodeList == 1 and #self.paramNodeList + 1 or #self.paramNodeList
  local messageIndex = index * 2 - 1
  local argId = VCGenUUIDString()
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      print("AddBranchCmd executeFunc", messageIndex)
      self:AddBranch(messageIndex, argId)
    end,
    revokeFunc = function()
      self:RemoveBranch(index - 1)
      print("AddBranchCmd revokeFunc", index - 1)
    end
  }))
  cmdList:Commit()
end

function VisualCodeBranchBlock:RemoveBranchCmd(index)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local vcCreater = GetInst("VisualCodeCreater")
  local cmdMG = GetInst("VisualCodeCmdManager")
  local cmdList = cmdMG:NewCmdBranch()
  local argId
  local tempParam = self.paramNodeList[index + 1]
  if tempParam and tempParam[1] and tempParam[1][2] then
    local container = tempParam[1][2]
    argId = container:GetId()
    if container.innerBlock then
      local blockId = container.innerBlock:GetId()
      local luaBlock = vcCreater:GetLuaNode(blockId)
      local vcBlock = MainWorkspace:GetBlockById(blockId)
      if vcBlock and luaBlock then
        local nodeData = self.branchNodeList[index + 1]
        if nodeData then
          local oldNextNode = nodeData.branchBg
          local posTab = {
            oldNextNode:localToGlobal({
              x = oldNextNode:getSize().width,
              y = oldNextNode:getSize().height / 2
            })
          }
          GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = posTab})
          cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId))
          cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(blockId, posTab[1].x, posTab[1].y))
        end
      end
    end
  end
  if self.children[index + 1] and self.children[index + 1].child then
    local child = self.children[index + 1].child
    local blockId = child:GetId()
    local luaBlock = vcCreater:GetLuaNode(blockId)
    local vcBlock = MainWorkspace:GetBlockById(blockId)
    if vcBlock and luaBlock then
      local nodeData = self.branchNodeList[index + 1]
      if nodeData then
        local oldNextNode = nodeData.branchBg
        local posTab = {
          oldNextNode:localToGlobal({
            x = oldNextNode:getSize().width,
            y = oldNextNode:getSize().height + 20
          })
        }
        GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {tab = posTab})
        cmdList:AddAndExecteSubCmd(cmdMG:PickUpBlock(blockId))
        cmdList:AddAndExecteSubCmd(cmdMG:BeTopBlock(blockId, posTab[1].x, posTab[1].y))
      end
    end
  end
  cmdList:AddAndExecteSubCmd(ClassList.VisualCodeCmdFunc.new({
    executeFunc = function()
      print("RemoveBranchCmd executeFunc", index)
      self:RemoveBranch(index)
    end,
    revokeFunc = function()
      self:AddBranch(index * 2 + 1, argId)
      print("RemoveBranchCmd revokeFunc", index + 1)
    end
  }))
  cmdList:Commit()
end

function VisualCodeBranchBlock:AddBranch(index, argId)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local newBaseCfg = MainWorkspace:IfBlockAddMsg(self:GetId(), index, argId)
  if not newBaseCfg then
    return
  end
  local msg = GetInst("VisualCodeDataManager"):ChangeBranchMsg(newBaseCfg)
  if msg[1] then
    local size = #self.branchNodeList
    local paramNodes = self:CreateParamNodes(msg[1], math.floor(index / 2) + 1)
    if paramNodes then
      for _, list1 in ipairs(paramNodes) do
        for _, val in ipairs(list1) do
          if val.SetKeyVal then
            val:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
            if val.innerBlock then
              val.innerBlock:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
            end
          else
            for _, block in pairs(val) do
              block:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
              if block.innerBlock then
                block.innerBlock:SetKeyVal(VisualCodeDef.blockFlgKey.touchDrag, true)
              end
            end
          end
        end
      end
    end
    if size ~= 2 then
      self:AddBranchRemoveBtn()
    end
    self:AddBranchBgUI()
    self:AutoRefreshRoot()
  end
end

function VisualCodeBranchBlock:RemoveBranch(index)
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  MainWorkspace:IfBlockDeleteMsg(self:GetId(), index * 2 + 1)
  if self.paramNodeList[index + 1] then
    local params = table.remove(self.paramNodeList, index + 1)
    for key, tb in pairs(params) do
      for _, visualNode in pairs(tb) do
        visualNode:RemoveFromParent()
      end
    end
  end
  local size = #self.branchNodeList
  if self.branchBtnList[index] and size ~= 3 then
    local btn = table.remove(self.branchBtnList, index)
    btn:removeFromParent()
  end
  if self.branchNodeList[index + 1] then
    local branch = table.remove(self.branchNodeList, index + 1)
    branch.left:removeFromParent()
    branch.branchBg:removeFromParent()
    if branch.virtualBlock then
      branch.virtualBlock:removeFromParent()
    end
  end
  if self.children[index + 1] then
    table.remove(self.children, index + 1)
  end
  self:AutoRefreshRoot()
end

function VisualCodeBranchBlock:AddBranchBgUI()
  local left = GLoader:create()
  left:setIcon("ui://ugc_visualcode/left")
  left:setColor(self.color)
  local branchBg = GLoader:create()
  branchBg:setIcon("ui://ugc_visualcode/mid")
  branchBg:setColor(self.color)
  left:setFill(4)
  branchBg:setFill(4)
  self.uiNode:addChild(left)
  self.uiNode:addChild(branchBg)
  local data = {left = left, branchBg = branchBg}
  self:SetBranchGrayed(data, not self:GetSwitchUI())
  table.insert(self.branchNodeList, data)
  return data
end

function VisualCodeBranchBlock:GetTopMiniHeight()
  return 56
end

function VisualCodeBranchBlock:GetLeftWidth()
  return 16
end

function VisualCodeBranchBlock:GetAllBlock(tab)
  if tab then
    table.insert(tab, self)
    if self.children then
      for i = 1, #self.children do
        if self.children[i].child then
          self.children[i].child:GetAllBlock(tab)
        end
      end
    end
    local innerBlocks = self:GetAllInnerBlock()
    for i = 1, #innerBlocks do
      innerBlocks[i]:GetAllBlock(tab)
    end
    if self.nextNode then
      self.nextNode:GetAllBlock(tab)
    end
  end
end

function VisualCodeBranchBlock:Refresh()
  local btnWidth = 30
  local endInv = 20
  local minTopWidth, minTopHeight = 100, 56
  local midMinWidth, midMinHeight = 100, 56
  local beginY = blockInv
  local childMiniHeight = 24
  local maxWidth = 0
  local maxHeight = beginY
  local leftWidth = self:GetLeftWidth()
  local posX = 16 + blockInv
  local childHeight = 0
  local childWidth = 0
  local width = 0
  local height = 0
  local minWidth = 0
  local minHeight = 0
  local branchSize = #self.branchNodeList
  local paramListNum = #self.paramNodeList
  if paramListNum == 0 and self.cfg.temp then
    paramListNum = 1
    minTopWidth = self.cfg.temp.width
  end
  for i = 1, paramListNum do
    if i == 1 then
      minWidth = minTopWidth
      minHeight = minTopHeight
    else
      minWidth = midMinWidth
      minHeight = midMinHeight
    end
    beginY = maxHeight
    width, height = self:SetLineParam(self.paramNodeList[i], posX, maxHeight, minHeight)
    if branchSize == 1 and self.addBranchBtn then
      self.addBranchBtn:setPosition(width + 12, beginY + height / 2 - 12)
      width = width + btnWidth + 4
    end
    maxHeight = maxHeight + height
    childHeight = childMiniHeight
    if paramListNum == i then
      childHeight = 40
    end
    childWidth = 0
    local tmpChildSize = {width = 0, height = 0}
    local isBranchBlock = false
    if self.tempChilds[i] then
      isBranchBlock = self.tempChilds[i].isBranch
      tmpChildSize = self.tempChilds[i]:GetSize()
      tmpChildSize.height = tmpChildSize.height
      self.tempChilds[i]:SetPosition(leftWidth, maxHeight)
      childHeight = tmpChildSize.height + blockInv
    elseif self.tempBlockLeft1Height then
      childHeight = self.tempBlockLeft1Height
    else
      childHeight = self.cfg.temp and self.cfg.temp.height or childHeight
    end
    if self.isSelected then
      childHeight = self.virtualBlockHeight + blockInv
    end
    if self.children[i] then
      local child = self.children[i].child
      if child then
        if isBranchBlock then
          child:RefreshLink(leftWidth * 2, maxHeight + blockInv + minTopHeight)
        else
          if self.isSelected then
            child:RefreshLink(leftWidth, maxHeight + self.virtualBlockHeight + blockInv)
            childHeight = child:GetLinkHeight() + self.virtualBlockHeight + blockInv
          else
            child:RefreshLink(leftWidth, maxHeight + tmpChildSize.height)
            childHeight = child:GetLinkHeight() + tmpChildSize.height
          end
          childWidth = child:GetLinkWidth() + leftWidth + blockInv
        end
      end
    end
    if i ~= paramListNum then
      childHeight = childHeight + blockInv
    end
    maxHeight = maxHeight + childHeight
    if maxWidth < childWidth then
      maxWidth = childWidth
    end
    if self.branchNodeList[i] then
      if self.branchNodeList[i].virtualBlock then
        self.branchNodeList[i].virtualBlock:setPosition(leftWidth + blockInv, beginY + height + blockInv)
        self.branchNodeList[i].virtualBlock.index = i
      end
      local bgWidth = width
      local sizeH = 4
      if i == paramListNum then
        self.branchNodeList[i].left:setIcon("ui://ugc_visualcode/left_bom")
        sizeH = 2
      else
        self.branchNodeList[i].left:setIcon("ui://ugc_visualcode/left")
      end
      if i == 1 then
        bgWidth = width + endInv
        self.branchNodeList[i].branchBg:setPosition(0, beginY - blockInv)
      else
        self.branchNodeList[i].branchBg:setPosition(0, beginY - blockInv)
        if branchSize == 2 then
          bgWidth = width + btnWidth * 2 + endInv
        else
          bgWidth = width + btnWidth + endInv
        end
        if minWidth > bgWidth then
          bgWidth = minWidth
        end
        if branchSize == 1 then
        elseif branchSize == 2 then
          if self.addBranchBtn then
            self.addBranchBtn:setPosition(bgWidth - btnWidth - 4, beginY + height / 2 - 12)
          end
          if self.branchBtnList[i - 1] then
            self.branchBtnList[i - 1].index = i - 1
            self.branchBtnList[i - 1]:setPosition(bgWidth - btnWidth * 2 - 4, beginY + height / 2 - 12)
          end
        elseif self.branchBtnList[i - 1] then
          self.branchBtnList[i - 1].index = i - 1
          self.branchBtnList[i - 1]:setPosition(bgWidth - btnWidth - 4, beginY + height / 2 - 12)
        elseif self.addBranchBtn then
          self.addBranchBtn:setPosition(bgWidth - btnWidth - 4, beginY + height / 2 - 12)
        end
      end
      if minWidth > bgWidth then
        bgWidth = minWidth
      end
      if maxWidth < bgWidth then
        maxWidth = bgWidth
      end
      self.branchNodeList[i].topWidth = bgWidth
      self.branchNodeList[i].topHeight = height + blockInv * 2
      self.branchNodeList[i].childHeight = childHeight
      self.branchNodeList[i].branchBg:setSize(bgWidth, height + blockInv * 2)
      self.branchNodeList[i].left:setSize(leftWidth + blockInv, childHeight + sizeH)
      self.branchNodeList[i].left:setPosition(0, beginY + height - 2)
      self.branchNodeList[i].rectPos = self.branchNodeList[i].rectPos or cc.p(0, 0)
      self.branchNodeList[i].rectPos.x = leftWidth
      self.branchNodeList[i].rectPos.y = beginY + height
    end
  end
  if self.loopIcon then
    self.loopIcon:setPosition(2, maxHeight - 20)
  end
  maxHeight = maxHeight + blockInv
  local oldSize = self:GetSize()
  local deltaW = maxWidth - oldSize.width
  local deltaH = maxHeight - oldSize.height
  self:SetSize(maxWidth, maxHeight)
  if self.commentsInst then
    self.commentsInst:OnRefresh(maxWidth, maxHeight, deltaW, deltaH)
  end
  return maxWidth, maxHeight
end

function VisualCodeBranchBlock:GetBranchTopWidth(index, isHasLeft)
  if self.branchNodeList and self.branchNodeList[index] and self.branchNodeList[index].topWidth then
    if isHasLeft then
      return self.branchNodeList[index].topWidth
    else
      return self.branchNodeList[index].topWidth - self:GetLeftWidth()
    end
  end
  return 0
end

function VisualCodeBranchBlock:OnClick()
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_BLOCK, {block = self})
end

function VisualCodeBranchBlock:GetFirstVirtualBlock()
  if self.branchNodeList[1] then
    return self.branchNodeList[1].virtualBlock
  end
end

function VisualCodeBranchBlock:SetIsSelected(isSelected)
  if self.isSelected == isSelected then
    return
  end
  self.virtualBlockSelected = nil
  if isSelected then
    if not self.nextVirtualBlock then
      self.nextVirtualBlock = self:AddVirtualBlock()
      self.nextVirtualBlock.isNext = true
    end
    for i = 1, #self.branchNodeList do
      self.branchNodeList[i].virtualBlock = self:AddVirtualBlock()
    end
  else
    if self.nextVirtualBlock then
      if not tolua.isnull(self.nextVirtualBlock) then
        self.nextVirtualBlock:removeFromParent()
      end
      self.nextVirtualBlock = nil
    end
    for i = 1, #self.branchNodeList do
      if self.branchNodeList[i].virtualBlock then
        self.branchNodeList[i].virtualBlock:removeFromParent()
        self.branchNodeList[i].virtualBlock = nil
      end
    end
  end
  self.isSelected = isSelected
  self:AutoRefreshRoot()
end

function VisualCodeBranchBlock:OpenSelected(virtualBlock, icon)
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
  local msg = {virtualBlock = virtualBlock, isTrigger = false}
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLICK_TRIGGER_BLOCK_PARAMS, msg)
end

function VisualCodeBranchBlock:SetSelectedParams(params)
  if params and self.virtualBlockSelected and params.blockCfg then
    local cmdMG = GetInst("VisualCodeCmdManager")
    local cmdList = cmdMG:NewCmdBranch()
    local blockId = VCGenUUIDString()
    cmdList:AddAndExecteSubCmd(cmdMG:NewBlock(params.blockCfg, blockId))
    if self.virtualBlockSelected.virtualBlock.isNext then
      cmdList:AddAndExecteSubCmd(cmdMG:BeNext(self:GetId(), blockId))
    else
      local index = self.virtualBlockSelected.virtualBlock.index
      if index then
        cmdList:AddAndExecteSubCmd(cmdMG:BeChild(self:GetId(), blockId, index))
      end
    end
    cmdList:Commit()
    local block = self.visualCodeCreater:GetLuaNode(blockId)
    if block then
      block:OnClick()
      block:OpenSelected(block.nextVirtualBlock, "ui://ugc_visualcode/action_")
    end
    GetInst("VisualCodeUIHelper"):ReportAddCodeEvent(params.blockCfg)
  end
end

function VisualCodeBranchBlock:SetTempHeight(topHeight)
  self.tempBlockLeft1Height = topHeight
end

function VisualCodeBranchBlock:GetTempCfg()
  local cfg = VisualCodeBranchBlock.super.GetTempCfg(self)
  if self.branchNodeList and self.branchNodeList[1] and self.branchNodeList[1].childHeight then
    cfg.temp.height = self.branchNodeList[1].childHeight
    cfg.temp.topHeight = self.branchNodeList[1].topHeight
    cfg.temp.width = self.branchNodeList[1].topWidth
  end
  return cfg
end

function VisualCodeBranchBlock:PrepareTriggerRect()
  VisualCodeBranchBlock.super.PrepareTriggerRect(self)
  local iWidth, iHegiht = self:GetTriggerWidthHeight()
  local xOffset = self:GetTriggerOffsetX()
  local size = self:GetSize()
  local cfgType = self.blockType
  if cfgType == VSBlockType.Condition or cfgType == VSBlockType.ConditionElse then
    if nil == self.preNode and nil == self.parent then
      local inputRect = {
        {
          x = xOffset,
          y = -iHegiht
        },
        {
          x = xOffset + iWidth,
          y = 0
        }
      }
      self.triggerInfo.inputRect = inputRect
    end
    local outputRect = {
      {
        x = xOffset + 16,
        y = size.height
      },
      {
        x = xOffset + 16 + iWidth + 50,
        y = size.height + iHegiht
      }
    }
    self.triggerInfo.outputRect = outputRect
  end
  self.triggerInfo.children = {}
  for i = 1, #self.branchNodeList do
    local childRect = {
      {
        x = self.branchNodeList[i].rectPos.x,
        y = self.branchNodeList[i].rectPos.y - 10
      },
      {
        x = self.branchNodeList[i].rectPos.x + iWidth + 10,
        y = self.branchNodeList[i].rectPos.y + iHegiht - 10
      }
    }
    table.insert(self.triggerInfo.children, childRect)
  end
  self:localToGlobal(self.triggerInfo)
  self._msgHandler:dispatcher(VisualCodeDef.msg.TO_STAGELAYER_POS, {
    tab = self.triggerInfo
  })
end

function VisualCodeBranchBlock:GlobalDrageTriggerRect()
  self.drgeTriggerInfo = self.drgeTriggerInfo or {
    rect = {}
  }
  if not self.drgeTriggerInfo.rectInit then
    local iWidth, iHegiht = self:GetTriggerWidthHeight()
    local xOffset = self:GetTriggerOffsetX()
    local cfgType = self.blockType
    local pos = {x = 0, y = 0}
    local endLuaNode = self:GetLinkEnd()
    if endLuaNode ~= self then
      pos = endLuaNode.uiNode:localToGlobal({x = 0, y = 0})
      pos = self.uiNode:globalToLocal({
        x = pos.x,
        y = pos.y
      })
    end
    if cfgType == VSBlockType.Condition or cfgType == VSBlockType.ConditionElse then
      local beginRect = {
        {x = xOffset, y = 0},
        {
          x = xOffset + iWidth,
          y = iHegiht
        }
      }
      local size = endLuaNode:GetSize()
      local endRect = {
        {
          x = xOffset,
          y = pos.y + size.height - iHegiht / 2
        },
        {
          x = xOffset + iWidth,
          y = pos.y + size.height
        }
      }
      self.drgeTriggerInfo.rect.beginRect = beginRect
      self.drgeTriggerInfo.rect.endRect = endRect
      if not self.children[1] or not self.children[1].child then
        local childRect = {
          {x = xOffset, y = 0},
          {
            x = xOffset + iWidth + 10,
            y = self:GetSize().height - iHegiht / 2
          }
        }
        self.drgeTriggerInfo.rect.getChildRect = childRect
      end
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

function VisualCodeBranchBlock:ReSetForEachGroupMessageBlock(inerid, paramids)
  if self.cfg.ID == VisualCodeDef.blockUIDef.FOREACH_GROUP then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local block = MainWorkspace:ModifyForEachGroupDef(inerid, self.cfg.id, self.cfg.ID, paramids)
    if not block then
      self:Refresh()
    end
    local tab = block:ToTable()
    local uiCfg = GetInst("VisualCodeDataManager"):ChangeBlockCfg(tab)
    self:RsetParams(uiCfg)
    self:Refresh()
    if self:GetRoot() then
      self:GetRoot():PrepareTriggerRect()
    end
  end
end
