local UGCSelectorCustomBlock = ClassEx("UGCSelectorCustomBlock")

function UGCSelectorCustomBlock:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.paramType = {
    NUMBER = 1,
    STRING = 2,
    DESC = 3
  }
  self.customParamData = {}
  self._msgHandler = GetInst("UGCSelectorMsgHandler")
  self._EventList = self:EventTab()
  self._editData = nil
  self:LinkUI()
  self:RegisterEvent()
end

function UGCSelectorCustomBlock:OnShow(param)
  self.isNew = false
  self.funcBlockId = param.blockId
  if param.blockId == nil then
    self.isNew = true
    self.data = {}
  else
    self.data = GetInst("VCFunctionMgr"):GetFunctionArgList(param.blockId)
  end
  local fnData
  if self.isNew then
    local newName
    fnData = {
      type = VCFieldType.Label,
      value = newName or GetS(300178)
    }
    self.data[1] = fnData
  else
    fnData = self.data[1]
  end
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self._msgHandler:regByEventTab(self._EventList)
  self:InitBlock(self.data)
  local name = fnData.value or ""
  self:PushChangeNameEvent(name)
  self:SetBlockNameUI(name)
end

function UGCSelectorCustomBlock:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self._msgHandler:unregByEventTab(self._EventList)
  self:ResetCustomBlock()
end

function UGCSelectorCustomBlock:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.addBtn = self.mainPanel:getChildByPath("addBtn")
end

function UGCSelectorCustomBlock:InitBlock(data)
  self.customParamData = {}
  self.curSelectParam = nil
  local num = #data
  for i = 1, num do
    local paramType = self.paramType.DESC
    if data[i].type == VCFieldType.Label then
      paramType = self.paramType.DESC
    elseif data[i].checktype == VCValueType.Number then
      paramType = self.paramType.NUMBER
    elseif data[i].checktype == VCValueType.String then
      paramType = self.paramType.STRING
    end
    self:AddCustomParamUI(paramType, data[i], i == 1)
  end
end

function UGCSelectorCustomBlock:OnSave()
  if self.isNew then
    self._msgHandler:dispatcher(UGCSelectorDef.msg.CREATE_CUSTOM_FUNCTION, self.data)
  else
    self._msgHandler:dispatcher(UGCSelectorDef.msg.SAVE_CUSTOM_FUNCTION, {
      data = self.data,
      funcBlockId = self.funcBlockId
    })
  end
end

function UGCSelectorCustomBlock:SetBlockNameData(name)
  if self.data[1] then
    self.data[1].value = name
  end
end

function UGCSelectorCustomBlock:GetCurName()
  if self.data and self.data[1] then
    return self.data[1].value
  end
end

function UGCSelectorCustomBlock:SetBlockNameUI(name)
  if self.customParamData[1] then
    self.customParamData[1].uiNode.text:setText(name)
    self:RefreshParamsSize(self.customParamData[1].uiNode)
    self:RefreshBlock()
  end
end

function UGCSelectorCustomBlock:PushChangeNameEvent(name)
  self._msgHandler:dispatcher(UGCSelectorDef.msg.CUSTOMBLOCK_NAMECHANGED, {text = name})
end

function UGCSelectorCustomBlock:OnAddBtnClicked(context)
  self:OnPopMenu(nil, context:getInput():getPosition(), false)
end

function UGCSelectorCustomBlock:AddCustomParam(type)
  local desNum = 0
  local allnum = 0
  for _, value in ipairs(self.data) do
    if value.type == VCFieldType.Label then
      desNum = desNum + 1
    end
    allnum = allnum + 1
  end
  desNum = desNum - 1
  if type == self.paramType.DESC then
    if 10 <= desNum then
      ShowGameTipsStrID(301073)
      return
    end
  else
    if desNum < 0 then
      desNum = 0
    end
    if allnum - desNum - 1 >= 10 then
      ShowGameTipsStrID(301073)
      return
    end
  end
  local addData
  if type == self.paramType.DESC then
    local value = self:CreateName(GetS(16221))
    addData = {
      type = VCFieldType.Label,
      value = value
    }
  elseif type == self.paramType.NUMBER then
    local value = self:CreateName(GetS(13056))
    addData = {
      type = VCFieldType.LabelValue,
      value = value,
      checktype = VCValueType.Number
    }
  elseif type == self.paramType.STRING then
    local value = self:CreateName(GetS(13056))
    addData = {
      type = VCFieldType.LabelValue,
      value = value,
      checktype = VCValueType.String
    }
  end
  if addData then
    table.insert(self.data, addData)
    self:AddCustomParamUI(type, addData, false)
  end
end

function UGCSelectorCustomBlock:CreateName(base)
  local name = ""
  local flag = true
  for i = 1, 10000 do
    name = base .. i
    flag = true
    for _, data in ipairs(self.data) do
      if data.value == name then
        flag = false
        break
      end
    end
    if flag then
      return name
    end
  end
  return name
end

function UGCSelectorCustomBlock:DeleteCustomParam(uiNode)
  if not uiNode then
    return
  end
  if self.curSelectParamNode == uiNode then
    self.curSelectParamNode = nil
  end
  local data, index = self:GetParamsIndex(uiNode)
  if not index then
    return
  end
  self:RemoveCustomParamEvent(data.uiNode, data.type)
  self.mainPanel:removeChild(data.uiNode)
  data.uiNode = nil
  table.remove(self.customParamData, index)
  table.remove(self.data, index)
  self:RefreshBlock()
end

function UGCSelectorCustomBlock:AddCustomParamUI(type, paramData, isName)
  local uiNode
  if type ~= self.paramType.DESC then
    uiNode = UIPackage:createObject("ugc_propertiesSelector", "paramBtn")
  else
    uiNode = UIPackage:createObject("ugc_propertiesSelector", "ccNameBtn")
  end
  uiNode:setPivot(0, 0.5, true)
  uiNode.bg = uiNode:getChild("bg")
  uiNode.text = uiNode:getChild("text")
  uiNode:setCustomData(type)
  table.insert(self.customParamData, {
    paramData = paramData,
    uiNode = uiNode,
    type = type,
    isName = isName
  })
  local showValue = paramData.value
  if type == self.paramType.STRING then
    showValue = "\"" .. paramData.value .. "\""
  end
  uiNode.text:setText(showValue)
  self.mainPanel:addChild(uiNode)
  self:AddCustomParamEvent(uiNode, isName)
  self:RefreshParamsSize(uiNode)
  self:RefreshBlock()
end

function UGCSelectorCustomBlock:RefreshParamsSize(node)
  local textSize = node.text:getSize()
  local width = textSize.width + 24
  node.text:setPosition(width / 2, 20)
  node.bg:setSize(width, 40)
  node.bg:setPosition(0, 0)
  node:setSize(width, 40)
end

function UGCSelectorCustomBlock:RefreshBlock()
  local width = 12
  local paramBtnPadding = 10
  if #self.customParamData > 0 then
    for index = 1, #self.customParamData do
      width = width + paramBtnPadding
      self.customParamData[index].uiNode:setPosition(width, 29)
      width = width + self.customParamData[index].uiNode:getWidth()
    end
  end
  width = width + paramBtnPadding + 43
  self.mainPanel:setSize(width, 60)
  self._msgHandler:dispatcher(UGCSelectorDef.msg.CUSTOMNODE_CHANGESIZE, {
    size = {width = width, height = 60}
  })
end

function UGCSelectorCustomBlock:IsVisible()
  return self.mainPanel:isVisible()
end

function UGCSelectorCustomBlock:ResetCustomBlock()
  for index = 1, #self.customParamData do
    self.customParamData[index].uiNode:setCustomData(nil)
    self.mainPanel:removeChild(self.customParamData[index].uiNode)
  end
  self.customParamData = {}
  self._editData = nil
end

function UGCSelectorCustomBlock:GetParamsIndex(node)
  local list = self.customParamData
  for i = 1, #list do
    if list[i].uiNode == node then
      return list[i], i
    end
  end
end

function UGCSelectorCustomBlock:ClearSelectAndMenu()
  self:SetSelect(nil)
  self._msgHandler:dispatcher(UGCSelectorDef.msg.CLOSE_CUSTOMBLOCK_MENU)
end

function UGCSelectorCustomBlock:SetSelect(node)
  if self.curSelectParamNode then
    local size = self.curSelectParamNode:getSize()
    local file = "ui://ugc_propertiesSelector/7"
    if self.curSelectParamNode:getCustomData() == self.paramType.DESC then
      file = "ui://ugc_propertiesSelector/combobox_line"
      self.curSelectParamNode.bg:setPosition(-1, -1)
    else
      self.curSelectParamNode.bg:setPosition(0, 0)
    end
    self.curSelectParamNode.bg:setSize(size.width, size.height)
    self.curSelectParamNode.bg:setIcon(file)
  end
  self.curSelectParamNode = node
  if node and node.bg then
    local file = "ui://ugc_propertiesSelector/input_select"
    local size = node:getSize()
    if node:getCustomData() == self.paramType.DESC then
      file = "ui://ugc_propertiesSelector/combobox_select"
    end
    node.bg:setPosition(-4, -4)
    node.bg:setSize(size.width + 8, size.height + 8)
    node.bg:setIcon(file)
  end
end

function UGCSelectorCustomBlock:EventTab()
  local switch = {
    [UGCSelectorDef.msg.MENU_BTN_ADD_NUMBER_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.NUMBER)
    end,
    [UGCSelectorDef.msg.MENU_BTN_ADD_STRING_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.STRING)
    end,
    [UGCSelectorDef.msg.MENU_BTN_ADD_DESC_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.DESC)
    end,
    [UGCSelectorDef.msg.MENU_BTN_DELETE_PARAM] = function(eventName, param)
      if self.curSelectParamNode then
        self:DeleteCustomParam(self.curSelectParamNode)
      end
    end,
    [UGCSelectorDef.msg.CUSTOMVIEW_NAMECHANGED] = function(eventName, param)
      self:SetBlockNameUI(param)
      self:SetBlockNameData(param)
    end,
    [UGCSelectorDef.msg.CLOSE_CUSTOMBLOCK_MENU] = function(eventName, param)
      if self.mainPanel:isVisible() then
        self:SetSelect(nil)
      end
    end
  }
  return switch
end

function UGCSelectorCustomBlock:RegisterEvent()
  self.widgets.addBtn:addEventListener(UIEventType_Click, function(context)
    _self:OnAddBtnClicked(context)
  end, 100)
end

function UGCSelectorCustomBlock:AddCustomParamEvent(uiNode, isName)
  self.isTouchBegin = false
  local start_pos = {x = 0, y = 0}
  uiNode:addEventListener(UIEventType_TouchBegin, function(context)
    _self.isTouchBegin = true
    start_pos = context:getInput():getPosition()
    _self:ClearSelectAndMenu()
    if not isName then
      _self:OnCustomParamToughBegin(uiNode, context)
    end
  end, 100)
  uiNode:addEventListener(UIEventType_TouchMove, function(context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - start_pos.x
    local deltaY = cur_pos.y - start_pos.y
    if math.abs(deltaX) > 5 or math.abs(deltaY) > 5 then
      _self.isTouchBegin = false
    end
  end, 100)
  uiNode:addEventListener(UIEventType_TouchEnd, function(context)
    if _self.isTouchBegin then
      _self:OnCustomParamToughEnd(uiNode, context, isName)
      _self.isTouchBegin = false
    end
  end, 100)
end

function UGCSelectorCustomBlock:RemoveCustomParamEvent(uiNode, type)
end

function UGCSelectorCustomBlock:OnCustomParamToughBegin(obj, context)
  local uiNode = obj
  if GetClientInfo():isMobile() then
    self:UnRegisterTouchBeginUpdate()
    if uiNode and context then
      self:RegisterTouchBeginUpdate(uiNode, context:getInput():getPosition())
    end
  end
end

function UGCSelectorCustomBlock:OnCustomParamToughEnd(obj, context, isName)
  if not isName and GetClientInfo():isPC() and obj then
    local uiNode = obj
    local isRightClick = context:getInput():getButton() == 1
    if isRightClick then
      self:OnPopMenu(uiNode, context:getInput():getPosition(), true)
      return
    end
  end
  if not self.curSelectParamNode then
    self:OnClick(obj)
  elseif isName then
    self:OnClick(obj)
  end
  self:UnRegisterTouchBeginUpdate()
end

function UGCSelectorCustomBlock:OnClick(node)
  local param = {maxCharLen = 30}
  self._editData = self:GetParamsIndex(node)
  if not self._editData then
    return
  end
  if self._editData.isName then
    param.emptyTips = GetS(300189)
  else
    param.emptyTips = GetS(300190)
  end
  
  function param.callBack(text)
    return self:SetText(text)
  end
  
  param.oldText = self._editData.paramData.value
  GetInst("UGCCommon"):InputTextView(param)
end

function UGCSelectorCustomBlock:SetText(text)
  if self._editData then
    if self._editData.isName then
      if self.data[1].value == text then
        return true
      end
      if self.data[1].value ~= text and not GetInst("VCFunctionMgr"):CanUseFuntionName(text) then
        ShowGameTips(GetS(300188))
        return false
      end
      self:PushChangeNameEvent(text)
    elseif self.paramType.STRING == self._editData.type or self.paramType.NUMBER == self._editData.type then
      for i = 1, #self.customParamData do
        if self.customParamData[i].paramData.value == text then
          if self.customParamData[i].uiNode == self._editData.uiNode then
            return true
          end
          ShowGameTips(GetS(300191))
          return false
        end
      end
    end
    self._editData.paramData.value = text
    if self.paramType.STRING == self._editData.type then
      text = "\"" .. text .. "\""
    end
    self._editData.uiNode.text:setText(text)
    self:RefreshParamsSize(self._editData.uiNode)
    self:RefreshBlock()
  end
  return true
end

function UGCSelectorCustomBlock:OnCustomParamMouseLeave(context)
  self:UnRegisterTouchBeginUpdate()
end

function UGCSelectorCustomBlock:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function UGCSelectorCustomBlock:RegisterTouchBeginUpdate(uiNode, position)
  if not uiNode then
    return
  end
  self:UnRegisterTouchBeginUpdate()
  local dtime = 0
  self.touchBeiginUpdateHandle = GetInst("MiniUIScheduler"):regGloabel(function()
    if not uiNode then
      self:UnRegisterTouchBeginUpdate()
      return
    end
    dtime = dtime + 0.1
    if 0.5 < dtime then
      self:UnRegisterTouchBeginUpdate()
      self:OnPopMenu(uiNode, position, true)
    end
  end, 0.1, -1, 0.1, false)
end

function UGCSelectorCustomBlock:OnPopMenu(uiNode, position, delete)
  if uiNode then
    self:SetSelect(uiNode)
  end
  local paramList = {
    type = UGCSelectorDef.customType.BLOCK,
    pos = position,
    hasDelete = delete
  }
  self._msgHandler:dispatcher(UGCSelectorDef.msg.SHOW_CUSTOMBLOCK_MENU, paramList)
end
