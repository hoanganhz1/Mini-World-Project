local AIEditorNodeContent = ClassEx("AIEditorNodeContent")

function AIEditorNodeContent:Init(data)
  self._msgHandler = GetInst("UgcMsgHandler"):GetAIEditor()
  self.parentNode = data.parent
  self.uiNode = data.root
  self.cfg = data.cfg
  self._isCfgNode = data.isCfgNode
  self.paramNodeList = {}
  self.beginHeight = 11
  self:CreateUI()
end

function AIEditorNodeContent:CreateUI()
  self.bg = self.uiNode:getChild("bg")
  self.icon = self.uiNode:getChild("icon")
  self.nameNode = self.uiNode:getChild("cfgName")
  self.desc = self.uiNode:getChild("desc")
  self.blockValue = self.uiNode:getChild("blockValue")
  self.orderBg = self.uiNode:getChild("orderBg")
  self.orderNumber = self.uiNode:getChild("orderNumber")
  self.textBaseHeight = self.desc:getTextSize().height
  self.bg:setIcon(self:GetBgUrl())
  self.icon:setIcon(self:GetNodeIcon())
  self.nameNode:setText(self.cfg.Name)
  if self._isCfgNode then
    self.nameNode:setFontSize(22)
  end
  if self.cfg.Type == AIDefine.NodeType.Root then
    self:SetDesc(GetS(9402000))
  else
    self:SetDesc(self.cfg.Desc)
    self:SetBlockValue()
  end
  self:CreateParams(self.cfg)
  self:RefreshIndex()
  self:RefreshUILayout()
end

function AIEditorNodeContent:RegisetEvent()
  if self.cfg.BlockType == AIDefine.AIBlockType.Decorator then
    self.uiNode:setTouchable(true)
  else
    self.uiNode:setTouchable(false)
  end
end

function AIEditorNodeContent:RefreshIndex()
  if self.cfg.Type == AIDefine.NodeType.Root then
    if self.parentNode and #self.parentNode._childScriptNodes > 0 then
      self.cfg.RunSort = 1
    else
      self.cfg.RunSort = 0
    end
  end
  if self.cfg.RunSort and 0 < self.cfg.RunSort then
    self.orderNumber:setText(self.cfg.RunSort)
    self.orderNumber:setVisible(true)
  else
    self.orderNumber:setVisible(false)
  end
end

function AIEditorNodeContent:HideOrderBg()
  self.orderBg:setVisible(false)
  self.orderNumber:setVisible(false)
end

function AIEditorNodeContent:RefreshUILayout()
  local size
  local posY = 0
  local maxWidth = 180
  local baseHeight = 144
  if self.cfg.Type == AIDefine.NodeType.Root then
    self.blockValue:setVisible(false)
    posY = 72
  elseif 0 < #self.paramNodeList then
    self.nameNode:setVisible(false)
    local width, height, firstLineY = self:RefreshParams()
    self.icon:setY(firstLineY - self.icon:getHeight() / 2)
    local allWidth = width + 20
    maxWidth = math.max(allWidth, maxWidth)
    baseHeight = baseHeight + height - 50
    posY = self.beginHeight * 2 + height
  end
  if not self.desc:isVisible() or self.desc:getText() == "" then
    baseHeight = baseHeight - 36
  else
    size = self.desc:getSize()
    maxWidth = math.max(size.width + 32, maxWidth)
    self.desc:setY(posY)
    posY = posY + 36
  end
  if not self.blockValue:isVisible() or self.blockValue:getText() == "" then
    baseHeight = baseHeight - 36
  else
    size = self.blockValue:getSize()
    maxWidth = math.max(size.width + 32, maxWidth)
    self.blockValue:setY(posY)
  end
  self.uiNode:setSize(maxWidth, baseHeight)
end

function AIEditorNodeContent:RefreshParams()
  local beginX = 64
  local minWidth = 116
  local minHeight = 40
  local paramsInv = 5
  local lineInv = 5
  local width = beginX
  local height = lineInv
  local paramNodeList = self.paramNodeList
  local lineNum = #paramNodeList
  local lineHeight = {}
  for i = 1, lineNum do
    lineHeight[i] = 0
    for j = 1, #paramNodeList[i] do
      paramNodeList[i][j]:Refresh()
      lineHeight[i] = math.max(lineHeight[i], paramNodeList[i][j]:GetSize().height)
    end
    if lineNum == 1 and lineHeight[i] < minHeight - lineInv * 2 then
      lineHeight[i] = minHeight - lineInv * 2
      height = minHeight
    else
      height = height + lineHeight[i] + lineInv
    end
  end
  local firstLineY
  local h = self.beginHeight + lineInv
  for i = 1, lineNum do
    local lineWidth = beginX
    for j = 1, #paramNodeList[i] do
      local size = paramNodeList[i][j]:GetSize()
      paramNodeList[i][j]:SetPosition(lineWidth, h + lineHeight[i] / 2 - size.height / 2)
      lineWidth = lineWidth + size.width + paramsInv
    end
    firstLineY = firstLineY or h + lineHeight[1] / 2
    lineWidth = lineWidth - paramsInv
    h = h + lineHeight[i] + lineInv
    if width < lineWidth then
      width = lineWidth
    end
  end
  height = minHeight > height and minHeight or height
  width = minWidth > width and minWidth or width
  return width, height, firstLineY
end

function AIEditorNodeContent:SetDesc(value)
  value = value or ""
  self.desc:setText(value)
end

function AIEditorNodeContent:SetBlockValue(value)
  value = value or ""
  self.blockValue:setText(value)
end

function AIEditorNodeContent:GetBlockCfgID()
  return self.cfg.ID
end

function AIEditorNodeContent:GetSize()
  return self.uiNode:getSize()
end

function AIEditorNodeContent:SetPosition(x, y)
  self.uiNode:setPosition(x, y)
end

function AIEditorNodeContent:SetWidth(width)
  self.uiNode:setWidth(width)
end

function AIEditorNodeContent:SetSize(width, height)
  self.uiNode:setSize(width, height)
end

function AIEditorNodeContent:GetBgUrl()
  local blockType = self.cfg.BlockType
  local Type = self.cfg.Type
  local icon = "node_color1"
  if Type == AIDefine.NodeType.Root then
    icon = "node_color1"
  elseif blockType == AIDefine.AIBlockType.Event then
    icon = "node_color2"
  elseif blockType == AIDefine.AIBlockType.Decorator then
    icon = "node_color5"
  elseif blockType == AIDefine.AIBlockType.Combine then
    icon = "node_color3"
  elseif blockType == AIDefine.AIBlockType.Condition then
    icon = "node_color4"
  elseif blockType == AIDefine.AIBlockType.Action then
    icon = "node_color6"
  end
  return "ui://ugc_aieditor/" .. icon
end

function AIEditorNodeContent:GetNodeIcon()
  local blockType = self.cfg.BlockType
  local Type = self.cfg.Type
  local icon = "node_type_root"
  if self.cfg.Icon then
    local icon = "ui://ugc_visualcode/e_icon_"
    if blockType ~= AIDefine.AIBlockType.Event then
      icon = "ui://ugc_visualcode/a_icon_"
    end
    return icon .. tostring(self.cfg.Icon)
  elseif Type == AIDefine.NodeType.Root then
    icon = "node_type_root"
  elseif blockType == AIDefine.AIBlockType.Event then
    icon = "node_type_event"
  elseif blockType == AIDefine.AIBlockType.Decorator then
    icon = "node_type_decorator"
  elseif blockType == AIDefine.AIBlockType.Combine then
    icon = "node_type_combin"
  elseif blockType == AIDefine.AIBlockType.Condition then
    icon = "node_type_condition"
  elseif blockType == AIDefine.AIBlockType.Action then
    icon = "node_type_action"
  end
  return "ui://ugc_aieditor/" .. icon
end

function AIEditorNodeContent:GetRoot()
  return self.parentNode
end

function AIEditorNodeContent:CreateParams(cfg)
  if cfg.params then
    for i = 1, #cfg.params do
      local paramNodes = {}
      for j = 1, #cfg.params[i] do
        local data = {
          parentNode = self.uiNode,
          uiCfg = cfg.params[i][j],
          isCfgNode = self._isCfgNode
        }
        local paramid = data.uiCfg.paramid or 0
        if not GetInst("AIBlockCfgMgr"):IsNecessaryParam(paramid) then
          local visualNode = GetInst("AIEditorFactory"):CreateNode(data)
          if visualNode then
            if visualNode.SetOwner then
              visualNode:SetOwner(self.parentNode)
            end
            if visualNode.SetParentColor then
              visualNode:SetParentColor(self.color, self.strokeColor)
            end
            table.insert(paramNodes, visualNode)
          end
        end
      end
      table.insert(self.paramNodeList, paramNodes)
    end
  end
end

function AIEditorNodeContent:MergeWith(...)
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

function AIEditorNodeContent:PrepareTriggerRect()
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

function AIEditorNodeContent:RemoveNode()
  if self.paramNodeList then
    for _, list1 in ipairs(self.paramNodeList) do
      for _, value in pairs(list1) do
        value:RemoveNode()
      end
    end
  end
end

function AIEditorNodeContent:RsetParams(cfg)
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
  self:CreateParams(cfg)
end
