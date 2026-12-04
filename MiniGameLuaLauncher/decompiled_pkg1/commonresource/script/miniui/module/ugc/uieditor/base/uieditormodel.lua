local UIEditorModel = ClassEx("UIEditorModel")

function UIEditorModel:Init(param)
  param = param or {}
  self.data = {}
  self.data.syncCplusOnTime = true
  UICOMPONENT_INPUT = UICOMPONENT_INPUT or 7
  self.data.nameIndex = {
    [UICOMPONENT_LABEL] = 1,
    [UICOMPONENT_TEXTURE] = 1,
    [UICOMPONENT_BUTTON] = 1,
    [UICOMPONENT_INPUT] = 1
  }
  self.data.isNewProject = false
  self.data.authorUin = ""
  self.data.author = ""
  self.data.name = ""
  self.data.uiid = nil
  self.data.uiRecord = {}
  self.data.nodeCount = 1
  self.data.pUIProject = nil
  self.data.path = ""
  self.data.createTime = 0
  self.data.modifyTime = 0
  self.data.layerType = 1
  self.data.maskSwitch = false
  self.data.maskTouchSwitch = true
  self.data.isTemplete = false
  self.data.openShowMouse = false
  self.data.openOtherCloseMe = false
  self.data.layerLevel = 0
  self.data.uiMainVisible = {}
  self.data.uiMainRecord = {}
  self.data.currentNodeData = nil
  self.data.notDepthLoop = param.noDepth
  self.data.libIndex = param.index
  self.data.keyBind = {}
  self.data.setVal = {}
  self.data.MultNode = nil
  self.msgHandler = GetInst("UgcMsgHandler"):GetUIEditor()
end

function UIEditorModel:clearData()
  local removeParnet
  
  function removeParnet(nodeData)
    nodeData.parent = nil
    nodeData.pComponentNode = nil
    nodeData.pDevUINode = nil
    for index, child in ipairs(nodeData.children or {}) do
      removeParnet(child)
    end
    nodeData.children = nil
  end
  
  removeParnet(self.data.uiRecord)
end

function UIEditorModel:fillModelFromUIProject(project, owid, isNew)
  self.data.isNewProject = isNew
  self:loadInfoFromProject(project, owid)
  if not self.data.notDepthLoop then
    local pRootDevUINode = project:GetRootNode()
    self.rootController = pRootDevUINode:GetComponentController()
    if self.rootController then
      local index = self.rootController:GetCurPageIndexForEditor()
      self.rootController:SetCurPageIndex(index)
      self.data.currentState = index + 1
    end
    if isNew then
    end
    self:loadModelDataFromRoot(pRootDevUINode)
    if not self.rootController then
      pRootDevUINode:AddComponent(UICOMPONENT_CONTROLLER)
      self.rootController = pRootDevUINode:GetComponentController()
      self.rootController:AddPage(-1, GetS(9550) .. "1")
    end
    local size = self.rootController:GetPageCount()
    for index = 0, size - 1 do
      table.insert(self.data.states, {
        name = self.rootController:GetPageName(index)
      })
      if not isNew then
        self:MakeStateInfoCache(index + 1)
      end
    end
  end
  return self
end

function UIEditorModel:depthLoopData()
  self.data.notDepthLoop = true
  local pRootDevUINode = self.data.pUIProject:GetRootNode()
  self:loadModelDataFromRoot(pRootDevUINode)
end

function UIEditorModel:loadInfoFromProject(project, owid)
  self.data.pUIProject = project
  self.data.authorUin = project:GetAuthorUin()
  self.data.author = project:GetAuthorName()
  self.data.uiid = project:GetId()
  self.data.name = project:GetName()
  self.data.path = project:GetPath()
  self.data.createTime = project:GetCreateTime()
  self.data.modifyTime = project:GetModifyTime()
  self.data.fromId = project:GetFromId()
  self.data.size = project:GetDirSize()
  self.data.layerLevel = project:GetFrameLevel()
  self.data.maskSwitch = project:GetFrameMaskSwitch()
  self.data.maskTouchSwitch = project:GetFrameMaskTouchSwitch()
  self.data.isTemplete = project:GetAttributeSwitchState(DEVUI_PROJECT_ATTR_TEMPLATE)
  self.data.openShowMouse = project:GetAttributeSwitchState(DEVUI_PROJECT_ATTR_OPERATEMOUSE)
  self.data.openOtherCloseMe = project:GetAttributeSwitchState(DEVUI_PROJECT_ATTR_AUTOCLOSE)
  local allVisible = false
  local toprightVisible = false
  local statusVisible = false
  local newOperationVisible = false
  local newScoreVisible = false
  self.toprightList = {}
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.MAP] = 1
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.SHOP] = 1
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.INVITE] = 1
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.CHAT] = 1
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.CAMERA] = 1
  self.toprightList[UIEditorDef.TREE_ITEM_TYPE.REDPAPER] = 1
  self.statusList = {}
  self.statusList[UIEditorDef.TREE_ITEM_TYPE.HPBAR] = 1
  self.statusList[UIEditorDef.TREE_ITEM_TYPE.HUNGER] = 1
  self.statusList[UIEditorDef.TREE_ITEM_TYPE.BUFF] = 1
  self.statusList[UIEditorDef.TREE_ITEM_TYPE.OXYGEN] = 1
  self.operationList = {}
  self.operationList[UIEditorDef.TREE_ITEM_TYPE.MOUNT] = 1
  self.operationList[UIEditorDef.TREE_ITEM_TYPE.ROCKER] = 1
  self.operationList[UIEditorDef.TREE_ITEM_TYPE.JUMP] = 1
  self.operationList[UIEditorDef.TREE_ITEM_TYPE.SNEAK] = 1
  self.operationList[UIEditorDef.TREE_ITEM_TYPE.ACTION] = 1
  self.scoreList = {}
  self.scoreList[UIEditorDef.TREE_ITEM_TYPE.POINTS] = 1
  self.scoreList[UIEditorDef.TREE_ITEM_TYPE.TIME] = 1
  local oldBloodVisible = project:GetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.BLOOD)
  local oldOpitonVisible = project:GetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.OPERATION)
  local oldScore = project:GetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.SCORE)
  for index, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
    if value < 31 then
      if value == UIEditorDef.TREE_ITEM_TYPE.CHAT and owid and 0 ~= owid then
        local hadChat = GetInst("UGCCommon"):GetWorldDescExKeyValue("UIEditorTreeItemHadChat", owid)
        if not hadChat then
          GetInst("UGCCommon"):SetWorldDescExKeyValue("UIEditorTreeItemHadChat", 1, owid)
          local bVisible = project:GetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.MAP)
          project:SetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.CHAT, bVisible)
        end
      end
      if value == UIEditorDef.TREE_ITEM_TYPE.CAMERA and owid and 0 ~= owid then
        local hadCamera = GetInst("UGCCommon"):GetWorldDescExKeyValue("UIEditorTreeItemHadCamera", owid)
        if not hadCamera then
          GetInst("UGCCommon"):SetWorldDescExKeyValue("UIEditorTreeItemHadCamera", 1, owid)
          local bVisible = project:GetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.MAP)
          project:SetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.CAMERA, bVisible)
        end
      end
      if value == UIEditorDef.TREE_ITEM_TYPE.BLOOD or value == UIEditorDef.TREE_ITEM_TYPE.OPERATION then
        self.data.uiMainVisible[value] = true
        project:SetGameElementStateEx(value, true)
      elseif value == UIEditorDef.TREE_ITEM_TYPE.HPBAR or value == UIEditorDef.TREE_ITEM_TYPE.HUNGER or value == UIEditorDef.TREE_ITEM_TYPE.BUFF then
        self.data.uiMainVisible[value] = oldBloodVisible and project:GetGameElementStateEx(value)
        project:SetGameElementStateEx(value, self.data.uiMainVisible[value])
      elseif value == UIEditorDef.TREE_ITEM_TYPE.ROCKER or value == UIEditorDef.TREE_ITEM_TYPE.JUMP or value == UIEditorDef.TREE_ITEM_TYPE.SNEAK or value == UIEditorDef.TREE_ITEM_TYPE.ACTION then
        self.data.uiMainVisible[value] = oldOpitonVisible and project:GetGameElementStateEx(value)
        project:SetGameElementStateEx(value, self.data.uiMainVisible[value])
      else
        self.data.uiMainVisible[value] = project:GetGameElementStateEx(value)
      end
      if self.data.uiMainVisible[value] and value ~= UIEditorDef.TREE_ITEM_TYPE.BLOOD and value ~= UIEditorDef.TREE_ITEM_TYPE.OPERATION and value ~= UIEditorDef.TREE_ITEM_TYPE.POINTS and value ~= UIEditorDef.TREE_ITEM_TYPE.TIME then
        allVisible = true
      end
      if self.toprightList[value] and self.data.uiMainVisible[value] then
        toprightVisible = true
      end
      if self.statusList[value] and self.data.uiMainVisible[value] then
        statusVisible = true
      end
      if self.operationList[value] and self.data.uiMainVisible[value] then
        newOperationVisible = true
      end
    end
  end
  self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.MAIN] = allVisible
  self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT] = toprightVisible
  self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.STATUS] = statusVisible
  self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION] = newOperationVisible
  self.data.currentState = 1
  self.data.states = {}
  self.data.stateDatas = {}
  local strKeyBind = project:GetKeyBindStr()
  local tabKeyBind = json2table(strKeyBind)
  for _, value in ipairs(tabKeyBind) do
    local pos = string.find(value, "#")
    local nodeid = string.sub(value, 1, pos - 1)
    local keyCode = tonumber(string.sub(value, pos + 1))
    if 65 <= keyCode and keyCode <= 90 then
      keyCode = keyCode + 32
    end
    self.data.keyBind[nodeid] = keyCode
  end
  local printInfo = {
    isTemplete = self.data.isTemplete,
    openShowMouse = self.data.openShowMouse,
    openOtherCloseMe = self.data.openOtherCloseMe
  }
  for _, key in pairs(UIEditorDef.SET_VAL_KEY) do
    local val = project:GetLuaValue(key)
    if val then
      self.data.setVal[key] = val
    end
  end
end

function UIEditorModel:loadModelDataFromRoot(pRootDevUINode)
  local tmpRootNodeData = self:fillNodeDataFromDevUINode(pRootDevUINode)
  self.data.uiRecord = tmpRootNodeData
  self:depthLoopChildren(tmpRootNodeData, pRootDevUINode)
  self.data.uiMainRecord = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.MAIN)
end

function UIEditorModel:depthLoopChildren(rootNodeData, pRootDevUINode)
  local func
  
  function func(tmpNodeData, tmpDevUINode)
    local num = tmpDevUINode:GetChildrenCount()
    for index = 1, num do
      local pTmpDevUINode = tmpDevUINode:GetChildByIndex(index)
      if pTmpDevUINode then
        local tmpChildNodeData = self:fillNodeDataFromDevUINode(pTmpDevUINode, tmpNodeData)
        table.insert(tmpNodeData.children, tmpChildNodeData)
        func(tmpChildNodeData, pTmpDevUINode)
      else
        break
      end
    end
  end
  
  func(rootNodeData, pRootDevUINode)
end

function UIEditorModel:fillNodeDataFromDevUINode(devNode, parentNodeData, nodeData)
  local tmpNodeData = nodeData or ClassList.UIEditorNodeData.new({
    id = devNode:GetId()
  })
  tmpNodeData:SetDevUINode(devNode)
  tmpNodeData.pDevUINode = devNode
  tmpNodeData.id = devNode:GetId()
  tmpNodeData.children = tmpNodeData.children or {}
  tmpNodeData.parent = parentNodeData
  tmpNodeData.name = devNode:GetName()
  local nodeType = devNode:GetControlType()
  local attrs = self:getDefaultAttrs(nodeType)
  local r, g, b = 0, 0, 0
  local component
  if nodeType == UICOMPONENT_LABEL then
    component = devNode:GetComponentLabel()
    attrs.text = component:GetTitle()
    attrs.fontSize = component:GetFontSize()
    r, g, b = component:GetTitleColor(r, g, b)
    attrs.color = {
      r = r,
      g = g,
      b = b
    }
  elseif nodeType == UICOMPONENT_INPUT then
    component = devNode:GetComponentInput()
    attrs.text = component:GetTitle()
    attrs.fontSize = component:GetFontSize()
    attrs.keyboardType = component:GetKeyboardType()
    r, g, b = component:GetTitleColor(r, g, b)
    attrs.color = {
      r = r,
      g = g,
      b = b
    }
  elseif nodeType == UICOMPONENT_TEXTURE then
    component = devNode:GetComponentTexture()
    attrs.resId = component:GetResourceId()
    attrs.flip = component:GetFlip()
    r, g, b = component:GetColor(r, g, b)
    attrs.color = {
      r = r,
      g = g,
      b = b
    }
    attrs.scale9GridSwitch = component:GetScale9GridSwitch()
    local x = 0
    local y = 0
    local w = 0
    local h = 0
    x, y, w, h = component:GetScale9Grid(x, y, w, h)
    attrs.scale9GridX = x
    attrs.scale9GridY = y
    attrs.scale9GridWidth = w
    attrs.scale9GridHeight = h
  elseif nodeType == UICOMPONENT_BUTTON then
    component = devNode:GetComponentButton()
    attrs.resId = component:GetBkgResId()
    attrs.text = component:GetTitle()
    attrs.fontSize = component:GetFontSize()
    attrs.flip = component:GetFlip()
    r, g, b = component:GetTitleColor(r, g, b)
    attrs.color = {
      r = r,
      g = g,
      b = b
    }
    attrs.scale9GridSwitch = component:GetScale9GridSwitch()
    local x = 0
    local y = 0
    local w = 0
    local h = 0
    x, y, w, h = component:GetScale9Grid(x, y, w, h)
    attrs.scale9GridX = x
    attrs.scale9GridY = y
    attrs.scale9GridWidth = w
    attrs.scale9GridHeight = h
  end
  if nodeType == UICOMPONENT_LABEL or nodeType == UICOMPONENT_INPUT then
    attrs.horizontalAlign = component:GetTextAlignHorizontal()
    attrs.verticalAlign = component:GetTextAlignVertical()
    attrs.autoSizeType = component:GetAutoSizeType()
    attrs.enableOutline = component:GetOutlineEnable()
    attrs.outlineSize = component:GetOutlineSize()
    r, g, b = component:GetOutlineColor(r, g, b)
    attrs.outlineColor = {
      r = r,
      g = g,
      b = b
    }
    attrs.enableShadow = component:GetShadowEnable()
    r, g, b = component:GetShadowColor(r, g, b)
    attrs.shadowColor = {
      r = r,
      g = g,
      b = b
    }
    local angle = 0
    local length = 0
    angle, length = component:GetShadowOffset(angle, length)
    attrs.shadowOffsetAngle = angle
    attrs.shadowOffsetLength = length
  end
  tmpNodeData.uiType = nodeType
  attrs.x = devNode:GetX()
  attrs.y = devNode:GetY()
  attrs.width = devNode:GetWidth()
  attrs.height = devNode:GetHeight()
  attrs.scale = devNode:GetScale()
  attrs.angle = devNode:GetRotation()
  attrs.alpha = devNode:GetAlpha()
  attrs.visible = devNode:GetVisible()
  attrs.overflowType = devNode:GetOverflow()
  local pivotX = 0
  local pivotY = 0
  pivotX, pivotY = devNode:GetPivot(pivotX, pivotY)
  attrs.pivotX = pivotX
  attrs.pivotY = pivotY
  attrs.sizeRelation = devNode:GetSizeRelation()
  attrs.widthIsPer = devNode:GetWidthIsPer()
  attrs.heightIsPer = devNode:GetHeightIsPer()
  attrs.posXIsPer = devNode:GetPosXIsPer()
  attrs.posYIsPer = devNode:GetPosYIsPer()
  attrs.relation = {}
  attrs.relation[1] = GetInst("UIEditorFunction"):relationTypeToIdx(devNode:GetRelationType(0))
  attrs.relation[2] = GetInst("UIEditorFunction"):relationTypeToIdx(devNode:GetRelationType(1))
  attrs.platformShow = GetInst("UIEditorFunction"):platformTypeToIdx(devNode.GetPlatformType and devNode:GetPlatformType() or 1)
  attrs.widthToParentPer = 0
  attrs.widthToParentValue = 0
  attrs.heightToParentPer = 0
  attrs.heightToParentValue = 0
  attrs.posXToParentPer = 0
  attrs.posXToParentValue = 0
  attrs.posYToParentPer = 0
  attrs.posYToParentValue = 0
  tmpNodeData.attrs = attrs
  self:countNameIdx(tmpNodeData.name, nodeType)
  return tmpNodeData
end

function UIEditorModel:InitMainNodeData(_type)
  local tempNode = {
    uiType = _type,
    id = _type,
    BMainUI = true,
    name = self:GetNameByType(_type),
    attrs = {
      visible = self:getMainUIVisible(_type)
    }
  }
  if _type == UIEditorDef.TREE_ITEM_TYPE.MAIN then
    local topright = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT)
    local statusNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.STATUS)
    local objectNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.OBJECT)
    local operationNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION)
    local scoreNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.SCORE)
    local sightNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.SIGHT)
    tempNode.tree = {}
    tempNode.tree.havechild = true
    tempNode.children = {}
    table.insert(tempNode.children, topright)
    table.insert(tempNode.children, statusNode)
    table.insert(tempNode.children, objectNode)
    table.insert(tempNode.children, operationNode)
    table.insert(tempNode.children, scoreNode)
    table.insert(tempNode.children, sightNode)
  end
  if _type == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT then
    local shopNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.SHOP)
    local inviteNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.INVITE)
    local mapNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.MAP)
    local chatNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.CHAT)
    local cameraNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.CAMERA)
    local redpaperNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.REDPAPER)
    tempNode.tree = {}
    tempNode.tree.havechild = true
    tempNode.children = {}
    table.insert(tempNode.children, shopNode)
    table.insert(tempNode.children, inviteNode)
    table.insert(tempNode.children, mapNode)
    table.insert(tempNode.children, chatNode)
    table.insert(tempNode.children, cameraNode)
    table.insert(tempNode.children, redpaperNode)
  end
  if _type == UIEditorDef.TREE_ITEM_TYPE.STATUS then
    local hpNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.HPBAR)
    local hungerNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.HUNGER)
    local buffNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.BUFF)
    local oxygenNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.OXYGEN)
    tempNode.tree = {}
    tempNode.tree.havechild = true
    tempNode.children = {}
    table.insert(tempNode.children, hpNode)
    table.insert(tempNode.children, hungerNode)
    table.insert(tempNode.children, buffNode)
    table.insert(tempNode.children, oxygenNode)
  end
  if _type == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION then
    local mountNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.MOUNT)
    local rockerNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.ROCKER)
    local jumpNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.JUMP)
    local sneakNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.SNEAK)
    local actionNode = self:InitMainNodeData(UIEditorDef.TREE_ITEM_TYPE.ACTION)
    tempNode.tree = {}
    tempNode.tree.havechild = true
    tempNode.children = {}
    table.insert(tempNode.children, mountNode)
    table.insert(tempNode.children, rockerNode)
    table.insert(tempNode.children, jumpNode)
    table.insert(tempNode.children, sneakNode)
    table.insert(tempNode.children, actionNode)
  end
  return tempNode
end

function UIEditorModel:GetNameByType(_type)
  if _type == UIEditorDef.TREE_ITEM_TYPE.MAIN then
    return GetS(100995)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT then
    return GetS(100981)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.MAP then
    return GetS(101020)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.SHOP then
    return GetS(20112) .. GetS(3745)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.INVITE then
    return GetS(305001)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.SCORE then
    return GetS(305121)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.NEWSCORE then
    return GetS(305121)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.BLOOD then
    return GetS(101019)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.OBJECT then
    return GetS(101021)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.OPERATION then
    return GetS(101022)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION then
    return GetS(101022)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.MOUNT then
    return GetS(305118)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.CHAT then
    return GetS(305002)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.CAMERA then
    return GetS(305003)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.REDPAPER then
    return GetS(305005)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.STATUS then
    return GetS(305105)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.HPBAR then
    return GetS(305106)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.HUNGER then
    return GetS(305108)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.BUFF then
    return GetS(305107)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.OXYGEN then
    return GetS(305109)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.ROCKER then
    return GetS(305114)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.JUMP then
    return GetS(305115)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.SNEAK then
    return GetS(305116)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.ACTION then
    return GetS(305117)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.SIGHT then
    return GetS(305119)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.POINTS then
    return GetS(305120)
  elseif _type == UIEditorDef.TREE_ITEM_TYPE.TIME then
    return GetS(305122)
  end
end

function UIEditorModel:countNameIdx(name, nodeType)
  local ret = 1
  if not name or name == "" or nodeType <= UICOMPONENT_COMPONENT then
    return
  end
  local checkName = self:getUITypeName(nodeType)
  local index = 0
  local pos = string.find(name, checkName)
  index = pos and tonumber(string.sub(name, pos + string.len(checkName))) or index
  if index and self.data.nameIndex[nodeType] then
    if index >= self.data.nameIndex[nodeType] then
      self.data.nameIndex[nodeType] = index + 1
    end
  else
    print("name, nodeType, index", name, nodeType, index)
    assert(false, "error!!" .. (name or "nil") .. "," .. (nodeType or "nil") .. "," .. (index or "nil"))
  end
end

function UIEditorModel:getNewNodeName(uiType)
  local index = self.data.nameIndex[uiType]
  self.data.nameIndex[uiType] = self.data.nameIndex[uiType] + 1
  return self:getUITypeName(uiType) .. index
end

function UIEditorModel:getUITypeName(uiType)
  local retName = ""
  if uiType == UICOMPONENT_LABEL then
    retName = UIEditorDef.labName
  elseif uiType == UICOMPONENT_TEXTURE then
    retName = UIEditorDef.textureName
  elseif uiType == UICOMPONENT_BUTTON then
    retName = UIEditorDef.btnName
  elseif uiType == UICOMPONENT_INPUT then
    retName = UIEditorDef.editBoxName
  end
  return retName
end

function UIEditorModel:SetMultNode(multNode)
  self.data.multNode = multNode
end

function UIEditorModel:GetMultNode()
  return self.data.multNode
end

function UIEditorModel:getUiid()
  return self.data.uiid
end

function UIEditorModel:getPicPath()
  return self.data.path .. "/showPic.png_"
end

function UIEditorModel:getFilePath()
  return self.data.path
end

function UIEditorModel:getAuthorUin()
  return self.data.authorUin
end

function UIEditorModel:getAuthorName()
  return self.data.author
end

function UIEditorModel:getName()
  return self.data.name
end

function UIEditorModel:getCreateTime()
  return self.data.createTime
end

function UIEditorModel:getModifyTime()
  return self.data.modifyTime
end

function UIEditorModel:getFromId()
  return self.data.fromId
end

function UIEditorModel:getDirSize()
  return self.data.size
end

function UIEditorModel:getIstemplete()
  return self.data.isTemplete
end

function UIEditorModel:getOpenShowMouse()
  return self.data.openShowMouse
end

function UIEditorModel:getOpenOtherCloseMe()
  return self.data.openOtherCloseMe
end

function UIEditorModel:getMainUIVisible(uiType)
  if nil ~= self.data.uiMainVisible[uiType] then
    return self.data.uiMainVisible[uiType]
  end
  return false
end

function UIEditorModel:getLayerLevel()
  return self.data.layerLevel
end

function UIEditorModel:getMaskSwitch()
  return self.data.maskSwitch
end

function UIEditorModel:getMaskTouchSwitch()
  return self.data.maskTouchSwitch
end

function UIEditorModel:getSetVal(key)
  return self.data.setVal[key]
end

function UIEditorModel:getIsVisible(param)
  if param.id then
    local nodeData = self:getNodeById(param.id)
    if nodeData then
      return nodeData.attrs.visible
    else
      return false
    end
  end
end

function UIEditorModel:getUINodeData()
  return self.data.uiRecord
end

function UIEditorModel:getNodeById(nodeId)
  local root = self:getUINodeData()
  if root.id == nodeId then
    return root
  end
  local func
  
  function func(children)
    for index, nodeData in ipairs(children or {}) do
      if nodeData.id == nodeId then
        return nodeData
      else
        local ret = func(nodeData.children)
        if ret then
          return ret
        end
      end
    end
  end
  
  return func(root.children)
end

function UIEditorModel:getMainUINodeData()
  return self.data.uiMainRecord
end

function UIEditorModel:getMainUINodeById(nodeId)
  local root = self:getMainUINodeData()
  if root.id == nodeId then
    return root
  end
  local func
  
  function func(children)
    for index, nodeData in ipairs(children or {}) do
      if nodeData.id == nodeId then
        return nodeData
      else
        local ret = func(nodeData.children)
        if ret then
          return ret
        end
      end
    end
  end
  
  return func(root.children)
end

function UIEditorModel:isMainUI(nodeId)
  local node = self:getMainUINodeById(nodeId)
  return node ~= nil
end

function UIEditorModel:getChildIndex(parentNodeData, childId)
  if not parentNodeData or not childId then
    return -1
  end
  for index, value in ipairs(parentNodeData.children) do
    if value.id == childId then
      return index
    end
  end
  return -1
end

function UIEditorModel:getNodeBindKey(nodeId)
  return self.data.keyBind[nodeId] or 0
end

function UIEditorModel:setCurrentNode(nodeId)
  self.data.currentNodeData = nodeId and self:getNodeById(nodeId)
end

function UIEditorModel:getCurrentNodeData()
  return self.data.currentNodeData
end

function UIEditorModel:addNewNode(param, id)
  local tmpNodeData = self:getCurrentNodeData()
  if not param.baddchild then
    tmpNodeData = self:getUINodeData()
  end
  if not tmpNodeData then
    tmpNodeData = self:getUINodeData()
  else
  end
  local pDevUINode = UIEditorMgr:CreateNode(tmpNodeData.pDevUINode, id)
  local newUiType = param.uiType
  if pDevUINode:AddComponent(newUiType) then
    local newNodeData = self:attrsCreateComponent(param, tmpNodeData, pDevUINode)
    tmpNodeData.pComponentNode:createChildNode(newNodeData, true)
    newNodeData:SetWidth(newNodeData.attrs.width)
    newNodeData:SetHeight(newNodeData.attrs.height)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = newNodeData.id,
      disableCanvasOpMove = true
    })
    pDevUINode:SyncPageGearAll()
    self:AddNodeStates(newNodeData, tmpNodeData.id)
    return newNodeData
  else
    print("\229\136\155\229\187\186\229\133\131\228\187\182\229\164\177\232\180\165", newUiType)
  end
end

function UIEditorModel:addTemplateModel(params)
  local projectId = params.projectId
  if not projectId then
    return
  end
  local midPos
  local tmpNodeData = self:getCurrentNodeData()
  if not tmpNodeData or params.isAddToRoot then
    tmpNodeData = self:getUINodeData()
    midPos = params.midPos
  end
  local newDevUINode = UIEditorMgr:AddNodeByTemplate(tmpNodeData.pDevUINode, projectId)
  if newDevUINode then
    print("AddTemplateModel ok:")
    local tmpRootNodeData = self:fillNodeDataFromDevUINode(newDevUINode, tmpNodeData)
    self:depthLoopChildren(tmpRootNodeData, tmpRootNodeData.pDevUINode)
    table.insert(tmpNodeData.children, tmpRootNodeData)
    tmpNodeData.pComponentNode:createChildNode(tmpRootNodeData)
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
      id = tmpRootNodeData.id
    })
    local newX = midPos and midPos.x or tmpRootNodeData.attrs.width / 2
    local newY = midPos and midPos.y or tmpRootNodeData.attrs.height / 2
    tmpRootNodeData:SetPositionX(newX)
    tmpRootNodeData:SetPositionY(newY)
    tmpRootNodeData.pComponentNode:setPosition(newX, newY)
    tmpRootNodeData.pComponentNode:changeSelPos()
    self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos, {x = newX, y = newY})
    local targetTemplateProject = GetInst("UIEditorModelManager"):getTemplateModel(projectId)
    if not targetTemplateProject then
      targetTemplateProject = GetInst("UIEditorModelManager"):getOfficialModel(projectId)
    else
      targetTemplateProject:saveProject()
      targetTemplateProject.data.modifyTime = targetTemplateProject.data.pUIProject:GetModifyTime()
    end
    if targetTemplateProject then
      local name = targetTemplateProject:getName()
      tmpRootNodeData:SetName(name)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name, name)
    end
    tmpRootNodeData.pDevUINode:SyncPageGearAll()
    local roomDesc = AccountManager:getCurWorldDesc()
    if roomDesc and roomDesc.editorSceneSwitch and roomDesc.editorSceneSwitch == 1 then
      self:addTemplateBlock(projectId, tmpRootNodeData.pDevUINode, params.isOfficial)
    end
    return tmpRootNodeData
  end
end

function UIEditorModel:addTemplateBlock(projectId, devUINode, isOfficial)
  if not projectId or not devUINode then
    return
  end
  local rootDir = UIEditorDef.TEMPLATE_USER_PATH .. projectId .. "/block"
  local tempType = UILIBTYPE_TEMP_USER
  if isOfficial then
    tempType = UILIBTYPE_TEMP_OFFICIAL
    rootDir = UIEditorDef.TEMPLATE_OFFICIAL_PATH .. projectId .. "/block"
  end
  if not gFunc_isStdioFileExist(rootDir) then
    return
  end
  local pObj = UIProjectLibMgr:GetProjcet(tempType, projectId)
  local oldPDevUINode = pObj:GetRootNode()
  local oldIdTb = {}
  local newIdTb = {0}
  self:depthLoopChildrenToTable(oldIdTb, oldPDevUINode)
  self:depthLoopChildrenToTable(newIdTb, devUINode)
  if oldIdTb[2] then
    local index = string.find(oldIdTb[2], "_")
    if index and 1 < index then
      oldIdTb[1] = string.sub(oldIdTb[2], 1, index - 1)
    end
  end
  if newIdTb[2] then
    local index = string.find(newIdTb[2], "_")
    if index and 1 < index then
      newIdTb[1] = string.sub(newIdTb[2], 1, index - 1)
    end
  end
  local uiIdRef = {}
  for i = 1, #oldIdTb do
    uiIdRef[oldIdTb[i]] = newIdTb[i]
  end
  local uid = GetInst("UIEditorModelManager"):getCurOpenUiid()
  local param = {
    uiid = uid,
    notReport = true,
    actorType = VisualCodeDef.ActorType.UI
  }
  GetInst("VisualCodeUIHelper"):OnEnter(param)
  GetInst("VisualCodeDataManager"):CreateUIAllBlockGroupData(rootDir, uiIdRef)
  GetInst("VCActorMgr"):ExitSelect()
end

function UIEditorModel:depthLoopChildrenToTable(tb, pRootDevUINode)
  local func
  
  function func(tmpTb, tmpDevUINode)
    local num = tmpDevUINode:GetChildrenCount()
    for index = 1, num do
      local pTmpDevUINode = tmpDevUINode:GetChildByIndex(index)
      if pTmpDevUINode then
        table.insert(tmpTb, pTmpDevUINode:GetId())
        func(tmpTb, pTmpDevUINode)
      else
        break
      end
    end
  end
  
  table.insert(tb, pRootDevUINode:GetId())
  func(tb, pRootDevUINode)
end

function UIEditorModel:copyNode(id)
  local tmpNodeData = self:getCurrentNodeData()
  if tmpNodeData and tmpNodeData.parent then
    local parentDataNode = tmpNodeData.parent
    local newPDevUINode = UIEditorMgr:CopyNode2Add(parentDataNode.pDevUINode, tmpNodeData.pDevUINode)
    if newPDevUINode then
      local tmpRootNodeData = self:fillNodeDataFromDevUINode(newPDevUINode, parentDataNode)
      self:depthLoopChildren(tmpRootNodeData, tmpRootNodeData.pDevUINode)
      parentDataNode:AddNewChild(tmpRootNodeData, true)
      local oldName = tmpRootNodeData.name
      local newName = oldName .. UIEditorDef.copyNameTemp .. "1"
      local pos = string.find(oldName, UIEditorDef.copyNameTemp)
      local pos2 = pos and string.find(oldName, UIEditorDef.copyNameTemp, pos + string.len(UIEditorDef.copyNameTemp))
      pos = pos2 or pos
      if pos then
        local numStr = string.sub(oldName, pos + string.len(UIEditorDef.copyNameTemp), string.len(oldName))
        local num = tonumber(numStr)
        if num then
          num = num + 1
          newName = string.sub(oldName, 1, pos - 1) .. UIEditorDef.copyNameTemp .. num
        end
      end
      tmpRootNodeData.name = newName
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.select_ui, {
        id = tmpRootNodeData.id
      })
      local newX = tmpRootNodeData.attrs.x + 20
      local newY = tmpRootNodeData.attrs.y + 20
      tmpRootNodeData:SetPositionX(newX)
      tmpRootNodeData:SetPositionY(newY)
      tmpRootNodeData.pComponentNode:setPosition(newX, newY)
      tmpRootNodeData.pComponentNode:changeSelPos()
      tmpRootNodeData:SyncToRelativePos()
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_name, newName)
      self.msgHandler:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_attr_pos, {x = newX, y = newY})
      tmpRootNodeData.pDevUINode:SyncPageGearAll()
      return tmpRootNodeData
    end
  end
end

function UIEditorModel:getChangeParentParam(moveUiid, toUiid, op)
  op = op or 3
  if op < 1 or 3 < op then
    return
  end
  if moveUiid == toUiid then
    return
  end
  local moveNodeData = self:getNodeById(moveUiid)
  local toNodeData = self:getNodeById(toUiid)
  if moveNodeData and toNodeData then
    local oldMoveParentNodeData = moveNodeData.parent
    local toNodeParentData = toNodeData.parent
    if not oldMoveParentNodeData or not toNodeParentData then
      return
    end
    local targetNodeData = toNodeData
    local newIndex = #toNodeData.children
    local curIndex = oldMoveParentNodeData.pDevUINode:GetChildIndex(moveNodeData.pDevUINode)
    if op == 1 or op == 2 then
      targetNodeData = toNodeParentData
      newIndex = targetNodeData.pDevUINode:GetChildIndex(toNodeData.pDevUINode)
      newIndex = op == 1 and newIndex or op == 2 and newIndex + 1
      if oldMoveParentNodeData.id == targetNodeData.id then
        if newIndex == curIndex + 1 and op == 1 then
          return
        end
        if newIndex == curIndex and op == 2 then
          return
        end
        if curIndex < newIndex then
          newIndex = newIndex - 1
        end
      end
    elseif op == 3 and oldMoveParentNodeData.id == targetNodeData.id then
      if curIndex + 1 == newIndex then
        return
      end
      newIndex = newIndex - 1
    end
    return targetNodeData.id, newIndex, oldMoveParentNodeData.id, curIndex
  end
end

function UIEditorModel:changeParent(moveUiid, toUiid, newIndex)
  if moveUiid == toUiid then
    return
  end
  local moveNodeData = self:getNodeById(moveUiid)
  local toNodeData = self:getNodeById(toUiid)
  local moveParentNodeData = moveNodeData.parent
  local curIndex = moveParentNodeData.pDevUINode:GetChildIndex(moveNodeData.pDevUINode)
  toNodeData.pDevUINode:AddChildAt(moveNodeData.pDevUINode, newIndex)
  table.remove(moveNodeData.parent.children, curIndex + 1)
  moveNodeData.parent = toNodeData
  table.insert(toNodeData.children, newIndex + 1, moveNodeData)
  local newPos = moveNodeData.pComponentNode:moveTo(toNodeData.pComponentNode, newIndex)
  moveNodeData:SetPositionX(newPos.x)
  moveNodeData:SetPositionY(newPos.y)
  moveNodeData.pComponentNode:setPosition(newPos.x, newPos.y)
  moveNodeData.pComponentNode:changeSelPos()
  moveNodeData.pDevUINode:SyncPageGearByType(DEVUI_GEAR_TYPE_XY)
  moveNodeData:SyncToRelativePos()
end

function UIEditorModel:attrsCreateComponent(param, parentNodeData, tmpDevUINode)
  local newNodeData = ClassList.UIEditorNodeData.new({
    id = tmpDevUINode:GetId()
  })
  newNodeData:SetDevUINode(tmpDevUINode)
  newNodeData:SetUIType(param.uiType)
  newNodeData:SetAttrs(self:getDefaultAttrs(param.uiType))
  newNodeData:SetParent(parentNodeData)
  parentNodeData:AddNewChild(newNodeData)
  newNodeData:SetName(self:getNewNodeName(param.uiType))
  local setAttr = GetInst("UIEditorComponentDef"):getAttrByCreateInfo(param)
  local x = param.midPos and param.midPos.x or setAttr.x or parentNodeData.attrs.width / 2
  local y = param.midPos and param.midPos.y or setAttr.y or parentNodeData.attrs.height / 2
  if x ~= 0 then
    newNodeData:SetPositionX(x)
  end
  if y ~= 0 then
    newNodeData:SetPositionY(y)
  end
  if setAttr.resId then
    newNodeData:SetIcon(setAttr.resId)
  end
  if setAttr.width then
    newNodeData:SetWidth(setAttr.width)
  end
  if setAttr.height then
    newNodeData:SetHeight(setAttr.height)
  end
  if setAttr.scale then
    newNodeData:SetScale(setAttr.scale)
  end
  if setAttr.text then
    newNodeData:SetText(setAttr.text)
  end
  if setAttr.fontSize then
    newNodeData:SetFontSize(setAttr.fontSize)
  end
  if setAttr.visible then
    newNodeData:SetNodeVisible(setAttr.visible)
  end
  if setAttr.color then
    newNodeData:SetColor(setAttr.color)
  end
  if setAttr.alpha then
    newNodeData:SetAlpha(setAttr.alpha)
  end
  if setAttr.angle then
    newNodeData:SetRotation(setAttr.angle)
  end
  if setAttr.relation then
    for idx, chooseIndex in ipairs(setAttr.relation) do
      newNodeData:SetRelation(idx, chooseIndex)
    end
  end
  if setAttr.sizeRelation then
    newNodeData:SetSizeRelation(setAttr.sizeRelation)
  end
  if setAttr.platformShow then
    newNodeData:SetPlatformShow(setAttr.platformShow)
  end
  if setAttr.pivotX and setAttr.pivotY then
    newNodeData:SetNodePivot(setAttr.pivotX, setAttr.pivotY)
  end
  if setAttr.horizontalAlign and setAttr.verticalAlign then
    newNodeData:SetTextAlign(setAttr.horizontalAlign, setAttr.verticalAlign)
  end
  if setAttr.autoSizeType then
    newNodeData:SetAutoSizeType(setAttr.autoSizeType)
  end
  if setAttr.enableOutline ~= nil and setAttr.outlineColor and setAttr.outlineSize then
    newNodeData:SetTextOutline(setAttr.enableOutline, setAttr.outlineColor, setAttr.outlineSize)
  end
  if setAttr.enableShadow ~= nil and setAttr.shadowColor and setAttr.angle and setAttr.distance then
    newNodeData:SetTextShadow(setAttr.enableShadow, setAttr.shadowColor, setAttr.angle, setAttr.distance)
  end
  if setAttr.flip then
    newNodeData:SetFlip(setAttr.flip)
  end
  if setAttr.scale9GridSwitch ~= nil and type(setAttr.scale9GridSwitch) == "number" then
    newNodeData:SetScale9GridSwitch(setAttr.scale9GridSwitch)
  end
  if param.extra and param.extra.labelAttrs then
    local attrs = param.extra.labelAttrs
    if param.uiType == UICOMPONENT_LABEL or param.uiType == UICOMPONENT_INPUT then
      if attrs.name then
        newNodeData:SetName(attrs.name)
      end
      if attrs.title then
        newNodeData:SetText(attrs.title)
      end
      if attrs.titleColor then
        newNodeData:SetColor(attrs.titleColor)
      end
      if attrs.titleSize then
        newNodeData:SetFontSize(attrs.titleSize)
      end
      if attrs.width then
        newNodeData:SetWidth(attrs.width)
      end
      if attrs.height then
        newNodeData:SetHeight(attrs.height)
      end
      if attrs.alpha then
        newNodeData:SetAlpha(attrs.alpha)
      end
      if attrs.titleHorizontal and attrs.titleVertical then
        newNodeData:SetTextAlign(attrs.titleHorizontal, attrs.titleVertical)
      end
      if attrs.outlineEnable and attrs.outlineColor and attrs.outlineSize then
        newNodeData:SetTextOutline(attrs.outlineEnable, attrs.outlineColor, attrs.outlineSize)
      end
      if attrs.shadowEnable and attrs.shadowColor and attrs.angle and attrs.distance then
        newNodeData:SetTextShadow(attrs.shadowEnable, attrs.shadowColor, attrs.angle, attrs.distance)
      end
    end
  else
    if setAttr.flip then
      newNodeData:SetFlip(setAttr.flip)
    end
    if setAttr.scale9GridX and setAttr.scale9GridY and setAttr.scale9GridWidth and setAttr.scale9GridHeight then
      newNodeData:SetScale9Grid(setAttr.scale9GridX, setAttr.scale9GridY, setAttr.scale9GridWidth, setAttr.scale9GridHeight)
    end
  end
  return newNodeData
end

function UIEditorModel:getDefaultAttrs(nodeType)
  local sizeChangeMode_ = GetInst("UIEditorModelManager"):GetLastSizeChangeMode()
  if nodeType == UICOMPONENT_LABEL or nodeType == UICOMPONENT_INPUT then
    sizeChangeMode_ = 0
  end
  return {
    x = 0,
    y = 0,
    width = 0,
    height = 0,
    scale = 1,
    relation = {},
    platformShow = 0,
    temp_sizeChangeMode = sizeChangeMode_,
    overflowType = VISIBLE_OverflowType,
    keyboardType = UGCENUM.KEYBOARDTYPE.KT_ANY
  }
end

function UIEditorModel:saveProject()
  if self.data.pUIProject then
    self.data.pUIProject:Save()
  end
end

function UIEditorModel:delNode(nodeId)
  local nodeData = nodeId and self:getNodeById(nodeId) or self:getCurrentNodeData()
  nodeId = nodeId or nodeData.id
  if nodeData and nodeData.parent then
    self:MakeStateInfoCache(self.data.currentState)
    local parent = nodeData.parent
    nodeData.parent = nil
    UIEditorMgr:DeleteNode(nodeData.id)
    local index = 1
    for idx, nodeData in ipairs(parent.children) do
      if nodeData.id == nodeId then
        table.remove(parent.children, idx)
        index = idx
        break
      end
    end
    return index, self:RemoveNodeStates(nodeData.id), parent.id
  end
end

function UIEditorModel:setSizeChangeMode(index)
  local tarNodeData = self:getCurrentNodeData()
  if tarNodeData then
    tarNodeData.attrs.temp_sizeChangeMode = index
    GetInst("UIEditorModelManager"):RecordLastSizeChangeMode(index)
  end
end

function UIEditorModel:setProjectName(name)
  self.data.name = name
  if self.data.pUIProject then
    self.data.pUIProject:SetName(name)
  end
end

function UIEditorModel:setProjectUIType(index)
  if self.data.pUIProject then
    self:setIsTemplete(index == 1)
  end
end

function UIEditorModel:setMainUIVisible(uiType, visable)
  if nil ~= self.data.uiMainVisible[uiType] then
    self.data.uiMainVisible[uiType] = visable
    if uiType < 31 then
      self.data.pUIProject:SetGameElementStateEx(uiType, visable)
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.MAIN then
      for key, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
        if value < 31 then
          self.data.uiMainVisible[value] = visable
          self.data.pUIProject:SetGameElementStateEx(value, visable)
        end
      end
      self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.BLOOD] = true
      self.data.pUIProject:SetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.BLOOD, true)
      self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.OPERATION] = true
      self.data.pUIProject:SetGameElementStateEx(UIEditorDef.TREE_ITEM_TYPE.OPERATION, true)
      self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT] = visable
      self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.STATUS] = visable
      self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION] = visable
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT then
      for key, value in pairs(self.toprightList) do
        self.data.uiMainVisible[key] = visable
        self.data.pUIProject:SetGameElementStateEx(key, visable)
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.STATUS then
      for key, value in pairs(self.statusList) do
        self.data.uiMainVisible[key] = visable
        self.data.pUIProject:SetGameElementStateEx(key, visable)
      end
    elseif uiType == UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION then
      for key, value in pairs(self.operationList) do
        self.data.uiMainVisible[key] = visable
        self.data.pUIProject:SetGameElementStateEx(key, visable)
      end
    end
  end
  if uiType ~= UIEditorDef.TREE_ITEM_TYPE.MAIN then
    local allVisible = false
    local toprightVisible = false
    local statusVisible = false
    local newOperationVisible = false
    for index, value in pairs(UIEditorDef.TREE_ITEM_TYPE) do
      if self.data.uiMainVisible[value] and value ~= UIEditorDef.TREE_ITEM_TYPE.BLOOD and value ~= UIEditorDef.TREE_ITEM_TYPE.OPERATION and value ~= UIEditorDef.TREE_ITEM_TYPE.POINTS and value ~= UIEditorDef.TREE_ITEM_TYPE.TIME and value ~= UIEditorDef.TREE_ITEM_TYPE.NEWSCORE and value ~= UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION and value ~= UIEditorDef.TREE_ITEM_TYPE.STATUS and value ~= UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT and value ~= UIEditorDef.TREE_ITEM_TYPE.MAIN then
        allVisible = true
      end
      if self.toprightList[value] and self.data.uiMainVisible[value] then
        toprightVisible = true
      end
      if self.statusList[value] and self.data.uiMainVisible[value] then
        statusVisible = true
      end
      if self.operationList[value] and self.data.uiMainVisible[value] then
        newOperationVisible = true
      end
    end
    self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.MAIN] = allVisible
    self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.TOPRIGHT] = toprightVisible
    self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.STATUS] = statusVisible
    self.data.uiMainVisible[UIEditorDef.TREE_ITEM_TYPE.NEWOPERATION] = newOperationVisible
  end
end

function UIEditorModel:setIsTemplete(visable)
  self.data.isTemplete = visable
  self.data.pUIProject:SetAttributeSwitchState(DEVUI_PROJECT_ATTR_TEMPLATE, visable)
end

function UIEditorModel:setOpenShowMouse(visable)
  self.data.openShowMouse = visable
  self.data.pUIProject:SetAttributeSwitchState(DEVUI_PROJECT_ATTR_OPERATEMOUSE, visable)
end

function UIEditorModel:setOpenOherCloseMe(visable)
  self.data.openOtherCloseMe = visable
  self.data.pUIProject:SetAttributeSwitchState(DEVUI_PROJECT_ATTR_AUTOCLOSE, visable)
end

function UIEditorModel:setKeyBind(keyCode)
  local tarNodeData = self:getCurrentNodeData()
  if tarNodeData then
    keyCode = keyCode < InputKeyCode.SDLK_a and 0 or keyCode
    keyCode = keyCode > InputKeyCode.SDLK_z and 0 or keyCode
    self.data.keyBind[tarNodeData.id] = keyCode
    self.data.pUIProject:SetKeyBind(tarNodeData.id, keyCode)
  end
end

function UIEditorModel:setLayerLevel(val)
  self.data.layerLevel = val
  self.data.pUIProject:SetFrameLevel(val)
end

function UIEditorModel:setMaskSwitch(val)
  self.data.maskSwitch = val
  self.data.pUIProject:SetFrameMaskSwitch(val)
end

function UIEditorModel:setMaskTouchSwitch(val)
  self.data.maskTouchSwitch = val
  self.data.pUIProject:SetFrameMaskTouchSwitch(val)
end

function UIEditorModel:setKeyVal(key, value)
  value = value or ""
  if value ~= "" then
    self.data.setVal[key] = value
  else
    self.data.setVal[key] = nil
  end
  self.data.pUIProject:SetLuaValue(key, tostring(value))
end

function UIEditorModel:CopyPageState(stateIndex)
  if stateIndex < 1 or not self.data.states[stateIndex] then
    return
  end
  local name = self.data.states[stateIndex].name
  local len = string.len(name)
  if 21 < len then
    name = string.sub(name, 1, 21)
  end
  name = self:CreateNewStateName(name)
  if self.rootController:AddPage(stateIndex - 1, name) then
    table.insert(self.data.states, {
      name = self.rootController:GetPageName(self.rootController:GetPageCount() - 1)
    })
    local index = #self.data.states
    self:MakeStateInfoCache(index)
    return index
  end
end

function UIEditorModel:CreateNewStateName(baseName)
  for i = 1, 50 do
    local name = GetS(9550) .. tostring(i + 1)
    if not self:IsHasState(name) then
      return name
    end
  end
end

function UIEditorModel:IsHasState(name)
  for index, value in ipairs(self.data.states) do
    if value.name == name then
      return true
    end
  end
  return false
end

function UIEditorModel:DeletePageState(stateIndex, newIndex)
  if stateIndex < 2 then
    return false
  end
  self:MakeStateInfoCache(stateIndex)
  if self.rootController:DeletePage(stateIndex - 1) then
    local removeInfo = table.remove(self.data.states, stateIndex)
    if newIndex and newIndex <= #self.data.states then
      self:SetPageState(newIndex)
    else
      self:SetPageState(stateIndex - 1)
    end
    return table.remove(self.data.stateDatas, stateIndex), removeInfo
  end
end

function UIEditorModel:PageStateRename(stateIndex, name)
  if self.data.states[stateIndex] then
    self.rootController:SetPageName(stateIndex - 1, name)
    self.data.states[stateIndex].name = name
  end
end

function UIEditorModel:SetPageState(stateIndex)
  if stateIndex == nil or self.data.currentState == stateIndex then
    return
  end
  self:MakeStateInfoCache(self.data.currentState)
  self.rootController:BeginSelectPage(stateIndex - 1)
  local func
  
  function func(tmpNodeData)
    if tmpNodeData == nil then
      return
    end
    self:fillNodeDataFromDevUINode(tmpNodeData.pDevUINode, tmpNodeData.parent, tmpNodeData)
    if tmpNodeData.pComponentNode then
      tmpNodeData.pComponentNode:ReSetRootNodeData()
    end
    if tmpNodeData.children then
      for index = 1, #tmpNodeData.children do
        local tmpChildNodeData = tmpNodeData.children[index]
        if tmpChildNodeData then
          func(tmpChildNodeData)
        end
      end
    end
  end
  
  func(self.data.uiRecord)
  self.data.currentState = stateIndex
  self.rootController:EndSelectPage()
  self.rootController:SetCurPageIndexForEditor(stateIndex - 1)
  local curNodeData = self:getCurrentNodeData()
  if curNodeData and curNodeData.pComponentNode then
    curNodeData.pComponentNode:removeChoose()
  end
  self:setCurrentNode()
  self.data.uiRecord.pComponentNode:CalGlobalRect()
end

function UIEditorModel:GetCurrentState()
  return self.data.currentState
end

function UIEditorModel:GetAllStates()
  return self.data.states
end

function UIEditorModel:GetStateName(index)
  return self.data.states[index] and self.data.states[index].name or ""
end

function UIEditorModel:SynCurrentNodeState(id)
  local node = self:getNodeById(id)
  if node and node.pDevUINode then
    node.pDevUINode:SyncPageGearAll()
    return self:SyncNodeAllState(node.id)
  end
end

function UIEditorModel:MakeStateInfoCache(stateIndex)
  local tmpRootNodeData
  if self.data.currentState == stateIndex then
    tmpRootNodeData = self:NodeDataClone(self.data.uiRecord)
  else
    self.rootController:BeginSelectPage(stateIndex - 1)
    tmpRootNodeData = self:fillNodeDataFromDevUINode(self.data.uiRecord.pDevUINode)
    self:depthLoopChildren(tmpRootNodeData, self.data.uiRecord.pDevUINode)
    self.rootController:EndSelectPage()
    self.rootController:SetCurPageIndex(self.data.currentState - 1)
  end
  self.data.stateDatas[stateIndex] = tmpRootNodeData
end

function UIEditorModel:AddNodeStates(nodeData, parentId)
  for key, value in pairs(self.data.stateDatas) do
    local node = self:GetNodeStateById(parentId, value)
    if node then
      table.insert(node.children, self:NodeDataClone(nodeData))
    end
  end
end

function UIEditorModel:SyncNodeAllState(nodeId)
  local currStateIndex = self:GetCurrentState()
  if not self.data.stateDatas[currStateIndex] then
    return
  end
  local cache = {}
  local currStateNode = self:GetNodeStateById(nodeId, self.data.stateDatas[currStateIndex])
  for stateIndex, root in pairs(self.data.stateDatas) do
    local node = self:GetNodeStateById(nodeId, root)
    cache[stateIndex] = self:NodeDataClone(currStateNode)
  end
  return cache
end

function UIEditorModel:RenewState(stateIndex, otherInfo, data)
  if self.rootController:AddPage(0, otherInfo.name, stateIndex - 1) then
    table.insert(self.data.states, stateIndex, {
      name = otherInfo.name
    })
    self.data.stateDatas[stateIndex] = data
    self.rootController:SetCurPageIndex(stateIndex - 1)
    local func
    
    function func(stateData)
      local nodeData = self:getNodeById(stateData.id)
      if nodeData then
        self:RenewNodeState(stateData, nodeData.pDevUINode)
      end
      if stateData.children then
        for index, value in ipairs(stateData.children) do
          func(value)
        end
      end
    end
    
    func(data)
    self.rootController:SetCurPageIndex(self.data.currentState - 1)
  end
end

function UIEditorModel:RenewNodeAllState(states, nodeId, ignoreIndex)
  local nodeData = self:getNodeById(nodeId)
  for index, data in pairs(states) do
    if index ~= ignoreIndex then
      self.rootController:SetCurPageIndex(index - 1)
      self:RenewNodeState(data, nodeData.pDevUINode)
    end
  end
  self.rootController:SetCurPageIndex(self.data.currentState - 1)
  if self.data.currentState ~= ignoreIndex and states[self.data.currentState] then
    for key, value in pairs(states[self.data.currentState].attrs) do
      nodeData.attrs[key] = self:NodeDataClone(value)
    end
    if nodeData.pComponentNode then
      nodeData.pComponentNode:ReSetRootNodeData()
    end
  end
end

function UIEditorModel:RenewNodeState(data, pDevUINode)
  local nodeType = data.uiType
  local attrs = data.attrs
  local component
  if nodeType == UICOMPONENT_LABEL then
    component = pDevUINode:GetComponentLabel()
    component:SetTitle(attrs.text)
    component:SetFontSize(attrs.fontSize)
    component:SetTitleColor(attrs.color.r, attrs.color.g, attrs.color.b)
    component:SetTextAlign(attrs.horizontalAlign, attrs.verticalAlign)
    component:SetAutoSizeType(attrs.autoSizeType)
    component:SetOutlineEnable(attrs.enableOutline)
    component:SetOutlineColor(attrs.outlineColor.r, attrs.outlineColor.g, attrs.outlineColor.b)
    component:SetOutlineSize(attrs.outlineSize)
    component:SetShadowEnable(attrs.enableShadow)
    component:SetShadowColor(attrs.shadowColor.r, attrs.shadowColor.g, attrs.shadowColor.b)
    component:SetShadowOffset(attrs.shadowOffsetAngle, attrs.shadowOffsetLength)
  elseif nodeType == UICOMPONENT_INPUT then
    component = pDevUINode:GetComponentInput()
    component:SetTitle(attrs.text)
    component:SetFontSize(attrs.fontSize)
    component:SetTitleColor(attrs.color.r, attrs.color.g, attrs.color.b)
    component:SetTextAlign(attrs.horizontalAlign, attrs.verticalAlign)
    component:SetAutoSizeType(attrs.autoSizeType)
    component:SetOutlineEnable(attrs.enableOutline)
    component:SetOutlineColor(attrs.outlineColor.r, attrs.outlineColor.g, attrs.outlineColor.b)
    component:SetOutlineSize(attrs.outlineSize)
    component:SetShadowEnable(attrs.enableShadow)
    component:SetShadowColor(attrs.shadowColor.r, attrs.shadowColor.g, attrs.shadowColor.b)
    component:SetShadowOffset(attrs.shadowOffsetAngle, attrs.shadowOffsetLength)
  elseif nodeType == UICOMPONENT_TEXTURE then
    component = pDevUINode:GetComponentTexture()
    component:SetResourceId(attrs.resId)
    component:SetColor(attrs.color.r, attrs.color.g, attrs.color.b)
    component:SetFlip(attrs.flip)
    component:SetScale9GridSwitch(attrs.scale9GridSwitch)
    component:SetScale9Grid(attrs.scale9GridX, attrs.scale9GridY, attrs.scale9GridWidth, attrs.scale9GridHeight)
  elseif nodeType == UICOMPONENT_BUTTON then
    component = pDevUINode:GetComponentButton()
    component:SetTitle(attrs.text)
    component:SetFontSize(attrs.fontSize)
    component:SetBkgResId(attrs.resId)
    component:SetTitleColor(attrs.color.r, attrs.color.g, attrs.color.b)
    component:SetFlip(attrs.flip)
    component:SetScale9GridSwitch(attrs.scale9GridSwitch)
    component:SetScale9Grid(attrs.scale9GridX, attrs.scale9GridY, attrs.scale9GridWidth, attrs.scale9GridHeight)
  end
  pDevUINode:SetX(attrs.x)
  pDevUINode:SetY(attrs.y)
  pDevUINode:SetWidth(attrs.width)
  pDevUINode:SetHeight(attrs.height)
  pDevUINode:SetScale(attrs.scale)
  pDevUINode:SetRotation(attrs.angle)
  pDevUINode:SetAlpha(attrs.alpha)
  pDevUINode:SetVisible(attrs.visible)
  pDevUINode:SetRelationType(0, GetInst("UIEditorFunction"):relationIdxToType(true, attrs.relation[1]))
  pDevUINode:SetRelationType(1, GetInst("UIEditorFunction"):relationIdxToType(false, attrs.relation[2]))
  pDevUINode:SetSizeRelation(attrs.sizeRelation)
  pDevUINode:SetPivot(attrs.pivotX, attrs.pivotY)
  pDevUINode:SetWidthIsPer(attrs.widthIsPer)
  pDevUINode:SetHeightIsPer(attrs.heightIsPer)
  pDevUINode:SetPosXIsPer(attrs.posXIsPer)
  pDevUINode:SetPosYIsPer(attrs.posYIsPer)
  pDevUINode:SetOverflow(attrs.overflowType)
end

function UIEditorModel:GetNodeStateById(nodeId, root)
  if root.id == nodeId then
    return root
  end
  local func
  
  function func(parent)
    for index, nodeData in ipairs(parent.children or {}) do
      if nodeData.id == nodeId then
        return nodeData, parent, index
      else
        local ret = func(nodeData)
        if ret then
          return ret
        end
      end
    end
  end
  
  return func(root)
end

function UIEditorModel:CopyNodeInfoToPasteboard(id)
  local node = self:getCurrentNodeData()
  if id then
    node = self:getNodeById(id)
  end
  self:MakeStateInfoCache(self:GetCurrentState())
  if node and node.parent then
    self.pasteboardInfo = {}
    self.pasteboardInfo.parentId = node.parent.id
    self.pasteboardInfo.childIndex = 1
    self.pasteboardInfo.nodeStates = {}
    for key, value in pairs(self.data.stateDatas) do
      local findNode, parent, index = self:GetNodeStateById(node.id, value)
      if index then
        self.pasteboardInfo.childIndex = index
      end
      self.pasteboardInfo.nodeStates[key] = self:NodeDataClone(findNode)
    end
    return true
  else
    self.pasteboardInfo = nil
    return false
  end
end

function UIEditorModel:GetPasteboardData()
  return self.pasteboardInfo
end

function UIEditorModel:PasteNode(state, parentId)
  local nowStateData
  local parent = self:getNodeById(parentId)
  local isNeedToCenter = false
  if not parent then
    parent = self:getUINodeData()
    isNeedToCenter = true
    parentId = parent.id
  end
  if state and parent then
    local func
    
    function func(nowStateData, parent)
      nowStateData.pDevUINode = UIEditorMgr:CreateNode(parent.pDevUINode)
      nowStateData.id = nowStateData.pDevUINode:GetId()
      nowStateData.pDevUINode:AddComponent(nowStateData.uiType)
      nowStateData.pDevUINode:SetName(nowStateData.name)
      nowStateData.pDevUINode:SetPlatformType(GetInst("UIEditorFunction"):platformTypeIdxToType(nowStateData.attrs.platformShow))
      self:RenewNodeState(nowStateData, nowStateData.pDevUINode)
      nowStateData.pDevUINode:SyncPageGearAll()
      nowStateData.parent = parent
      if nowStateData.children then
        for index, nodeData in ipairs(nowStateData.children) do
          func(nodeData, nowStateData)
        end
      end
    end
    
    nowStateData = self:NodeDataClone(state)
    table.insert(parent.children, nowStateData)
    if isNeedToCenter then
      nowStateData.attrs.x = parent.attrs.width / 2
      nowStateData.attrs.y = parent.attrs.height / 2
    else
      nowStateData.attrs.x = nowStateData.attrs.x + 20
      nowStateData.attrs.y = nowStateData.attrs.y + 20
    end
    func(nowStateData, parent)
    self:AddNodeStates(nowStateData, parentId)
    parent.pComponentNode:createChildNode(nowStateData)
  end
  return nowStateData
end

function UIEditorModel:RemoveNodeStates(nodeId)
  local states = {}
  for key, value in pairs(self.data.stateDatas) do
    local node, parent, index = self:GetNodeStateById(nodeId, value)
    if parent and index then
      table.remove(parent.children, index)
    end
    states[key] = node
  end
  return states
end

function UIEditorModel:RenewNode(parentIndex, nodeStates, parentId)
  local nowStateData
  local state = nodeStates[self:GetCurrentState()]
  local parent = self:getNodeById(parentId)
  if state and parent then
    local func
    
    function func(nowStateData, parent)
      nowStateData.pDevUINode = UIEditorMgr:CreateNode(parent.pDevUINode, nowStateData.id)
      nowStateData.pDevUINode:AddComponent(nowStateData.uiType)
      nowStateData.pDevUINode:SetName(nowStateData.name)
      nowStateData.pDevUINode:SetPlatformType(GetInst("UIEditorFunction"):platformTypeIdxToType(nowStateData.attrs.platformShow))
      self:RenewNodeState(nowStateData, nowStateData.pDevUINode)
      nowStateData.pDevUINode:SyncPageGearAll()
      nowStateData.parent = parent
      if nowStateData.children then
        for index, nodeData in ipairs(nowStateData.children) do
          func(nodeData, nowStateData)
        end
      end
    end
    
    nowStateData = self:NodeDataClone(state)
    table.insert(parent.children, parentIndex, nowStateData)
    func(nowStateData, parent)
    parent.pDevUINode:SetChildIndex(nowStateData.pDevUINode, parentIndex - 1)
    parent.pComponentNode:createChildNode(nowStateData)
    parent.pComponentNode:CalGlobalRect()
    for idx, nodeData in ipairs(parent.children) do
      if parent.pComponentNode.rootNode and nodeData.pComponentNode and nodeData.pComponentNode.rootNode then
        parent.pComponentNode.rootNode:setChildIndex(nodeData.pComponentNode.rootNode, idx)
      end
    end
  end
  for index, _ in ipairs(self.data.stateDatas) do
    local value = nodeStates[index]
    local parentNode = self:GetNodeStateById(parentId, self.data.stateDatas[index])
    value = value or self:NodeDataClone(nodeStates[self:GetCurrentState()])
    if parentNode.children then
      table.insert(parentNode.children, parentIndex, value)
    end
    if index ~= self:GetCurrentState() then
      self.rootController:SetCurPageIndex(index - 1)
      local func
      
      function func(stateData)
        local nodeData = self:getNodeById(stateData.id)
        if nodeData then
          self:RenewNodeState(stateData, nodeData.pDevUINode)
        end
        if stateData.children then
          for _, child in ipairs(stateData.children) do
            func(child)
          end
        end
      end
      
      func(value)
    end
  end
  self.rootController:SetCurPageIndex(self.data.currentState - 1)
end

function UIEditorModel:NodeDataClone(nodeData)
  if not nodeData then
    return
  end
  return nodeData:Clone()
end
