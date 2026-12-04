local VisualCodeSelectorLeftTriggerList = ClassEx("VisualCodeSelectorLeftTriggerList")

function VisualCodeSelectorLeftTriggerList:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.m_Data = nil
  self:LinkUI()
end

function VisualCodeSelectorLeftTriggerList:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self:RegisterEvent()
  if isInit then
    self.m_comdata = param
    self:SetCurSelectType(param.itype)
  end
end

function VisualCodeSelectorLeftTriggerList:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftTriggerList:OnRemove()
end

function VisualCodeSelectorLeftTriggerList:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.mainlist = tolua.cast(self.mainPanel:getChild("triggerlist"), "miniui.GTree")
end

function VisualCodeSelectorLeftTriggerList:GetResult()
  return self.result
end

function VisualCodeSelectorLeftTriggerList:RegisterEvent()
  self.m_render = FuiRegCallBack(self.widgets.mainlist, "GTree.treeNodeRender", function(comp, node, obj)
    if self.OnTypeTabRenderer then
      self:OnTypeTabRenderer(comp, node, obj)
    end
  end)
  self.m_event = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mainlist, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
end

function VisualCodeSelectorLeftTriggerList:UnRegisterEvent()
  if self.m_render then
    FuiUnRegCallBack(self.widgets.mainlist, self.m_render)
  end
  if self.m_event then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mainlist, self.m_event)
  end
  self.m_render = nil
  self.m_event = nil
end

function VisualCodeSelectorLeftTriggerList:OnTypeTabRenderer(comp, uiNode, objj)
  local cell = uiNode:getCell()
  local title = cell:getChild("title")
  local curController = cell:getController("group")
  local curController2 = cell:getController("leaf")
  if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
    curController2:setSelectedIndex(1)
  else
    curController2:setSelectedIndex(0)
  end
  local data = uiNode:getData()
  local gropix = math.floor(data / 10000)
  local itemix = data % 10000
  local def = {}
  local selectItem2 = cell:getChild("selectItem2")
  cell:setTouchable(true)
  if itemix == 0 then
    def = {
      name = self.m_Data[gropix].name
    }
    curController:setSelectedIndex(0)
    if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
      local icount = self.widgets.mainlist:numChildren()
      for i = 1, icount do
        local treeNode = self.widgets.mainlist:getChildAt(i - 1)
        if treeNode then
          local node = treeNode:getChild("selectItem2")
          if node:isVisible() then
            node:setSelected(false)
          end
        end
      end
      cell:getChild("selectItem2"):setVisible(true)
    end
    title:setColor({
      r = 0,
      g = 0,
      b = 0
    })
  else
    def = self.m_Data[gropix][itemix]
    cell:getChild("selectItem2"):setVisible(false)
    if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
      cell:setTouchable(false)
      title:setColor({
        r = 128,
        g = 128,
        b = 128
      })
      curController:setSelectedIndex(2)
    else
      title:setColor({
        r = 0,
        g = 0,
        b = 0
      })
      curController:setSelectedIndex(1)
    end
  end
  if title then
    title:setText(def.name or GetS(15460))
  end
end

function VisualCodeSelectorLeftTriggerList:OnItemClick(obj, context)
  local paramList
  local item = tolua.cast(context:getData(), "miniui.GButton"):treeNode()
  if item then
    local data = item:getData()
    local gropix = math.floor(data / 10000)
    local itemix = data % 10000
    if itemix == 0 then
      if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
        self:OnItemSelectItem2Click(gropix)
      end
      return
    else
      paramList = {
        paramid = self.m_comdata.paramId,
        valuetype = self.m_comdata.valueType,
        value = self.m_Data[gropix][itemix].id
      }
      GetInst("BlockRefsMgr"):OnSetTriggerParam(self.m_Data[gropix].groupid)
    end
  elseif self.m_comdata.defaultValue then
    paramList = {
      paramid = self.m_comdata.paramId,
      valuetype = self.m_comdata.valueType,
      value = self.m_comdata.defaultValue
    }
  end
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftTriggerList:OnItemSelectItem2Click(gropix)
  local ix = 0
  local icount = self.widgets.mainlist:numChildren()
  for i = 1, icount do
    local cell = self.widgets.mainlist:getChildAt(i - 1)
    if cell then
      local node = cell:getChild("selectItem2")
      if node:isVisible() then
        ix = ix + 1
        node:setSelected(gropix == ix)
      end
    end
  end
  if self.m_selectlib ~= VisualCodeDef.selectorResource.triggergroup then
    return
  end
  local paramList = {
    paramid = self.m_comdata.paramId,
    valuetype = self.m_comdata.valueType,
    value = self.m_Data[gropix].groupid
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftTriggerList:AddTreeNode(nodeData, root, bexpand)
  local isroot = false
  if not root then
    isroot = true
    root = self.widgets.mainlist:getRootNode()
  end
  local topNode = GTreeNode:create(true)
  topNode:setData(nodeData.ix)
  root:addChild(topNode)
  for j = 1, #nodeData do
    self:AddTreeNode(nodeData[j], topNode, false)
  end
  topNode:setExpaned(bexpand)
end

function VisualCodeSelectorLeftTriggerList:GetTriggerList()
  local datalist = GetInst("VCTriggerMgr"):GetTriggerBlockDB(true)
  if datalist then
    self.m_Data = {}
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    for k = #datalist, 1, -1 do
      local a = #datalist - k + 1
      local v = datalist[k]
      table.insert(self.m_Data, {
        name = v.name or "new",
        ix = a * 10000,
        groupid = v.id
      })
      local len = #self.m_Data
      local data = v.triggers
      for i = 1, #data do
        local name = data[i].messages[1].msg
        local vcBlock = MainWorkspace:GetBlockById(data[i].referId)
        if vcBlock and vcBlock.GetExtraParam then
          name = vcBlock:GetExtraParam(VisualCodeDef.ExtraParamKey.Name)
        end
        table.insert(self.m_Data[len], {
          name = name,
          ix = a * 10000 + i,
          id = data[i].referId
        })
      end
    end
  end
end

function VisualCodeSelectorLeftTriggerList:GetTriggerListByCourse()
  self.m_Data = {}
  local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
  local containerBlock = MainWorkspace:GetBlockById(self.m_comdata.blockId)
  local blockData = MainWorkspace:GetBlockById(containerBlock.parentId)
  local args = blockData.messages[1].args[1]
  local luaNode = GetInst("VisualCodeCreater"):GetLuaNode(blockData.id)
  local codeObjList = luaNode:GetParamsByCheck(VisualCodeDef.blockUIDef.CODE_OBJECT)
  if codeObjList and 0 < #codeObjList then
    local workspaceId = codeObjList[1].cfg.value
    if not workspaceId then
      return
    end
    local workspace = GetInst("CodeActorMgr"):GetOneWorkSpace(workspaceId)
    if workspace then
      local actorType = workspace.VCEnterEnv.actorType
      local actorId = workspace.VCEnterEnv.actorId
      if actorType == VisualCodeDef.ActorType.UI then
        actorId = workspace.VCEnterEnv.uiid
      end
      local triggerDB = GetInst("CodeActorMgr"):GetTriggerBlockDB(actorType, actorId)
      for idx, triggerBlock in ipairs(triggerDB or {}) do
        table.insert(self.m_Data, {
          ix = idx * 10000,
          groupid = triggerBlock.id,
          name = triggerBlock.name or "new"
        })
        local len = #self.m_Data
        local triggers = triggerBlock.triggers
        for i = 1, #triggers do
          table.insert(self.m_Data[len], {
            name = triggers[i],
            ix = idx * 10000 + i
          })
        end
      end
    end
  end
end

function VisualCodeSelectorLeftTriggerList:SetCurSelectType(itype)
  self.m_selectlib = itype
  local useCourseCanvas = false
  if self.m_comdata.blockId then
    local MainWorkspace = GetInst("VCWorkSpaceMgr"):GetMainWorkspace()
    local contrinerBlock = MainWorkspace:GetBlockById(self.m_comdata.blockId)
    if contrinerBlock and contrinerBlock.parentId then
      local blockData = MainWorkspace:GetBlockById(contrinerBlock.parentId)
      if blockData and (blockData.ID == 2140002 or blockData.ID == 2140003) then
        useCourseCanvas = true
      end
    end
  end
  if useCourseCanvas then
    self:GetTriggerListByCourse()
  else
    self:GetTriggerList()
  end
  local curController = self.mainPanel:getController("c1")
  curController:setSelectedIndex(next(self.m_Data) and 0 or 1)
  local folder = 0
  local ix = 0
  local bfind = false
  if self.m_comdata.defaultValue then
    if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
      for i = 1, #self.m_Data do
        folder = folder + 1
        ix = ix + 1
        if self.m_comdata.defaultValue == self.m_Data[i].groupid then
          bfind = true
          break
        end
      end
    else
      for i = 1, #self.m_Data do
        folder = folder + 1
        ix = ix + 1
        local six = 0
        for j = 1, #self.m_Data[i] do
          six = six + 1
          if self.m_comdata.defaultValue == self.m_Data[i][j].id then
            bfind = true
            ix = ix + six
            break
          end
        end
        if bfind then
          break
        end
      end
    end
  end
  folder = folder == 0 and 1 or folder
  self.widgets.mainlist:removeChildrenToPool()
  for i = 1, #self.m_Data do
    self:AddTreeNode(self.m_Data[i], nil, folder == i)
  end
  if bfind then
    self.widgets.mainlist:setSelectedIndex(ix - 1)
    if self.m_selectlib == VisualCodeDef.selectorResource.triggergroup then
      local icount = self.widgets.mainlist:numChildren()
      for i = 1, icount do
        local cell = self.widgets.mainlist:getChildAt(i - 1)
        if cell then
          local node = cell:getChild("selectItem2")
          if node:isVisible() and i == ix then
            node:setSelected(true)
          else
            node:setSelected(false)
          end
        end
      end
    end
  end
end

function VisualCodeSelectorLeftTriggerList:IsVisible()
  return self.mainPanel:isVisible()
end
