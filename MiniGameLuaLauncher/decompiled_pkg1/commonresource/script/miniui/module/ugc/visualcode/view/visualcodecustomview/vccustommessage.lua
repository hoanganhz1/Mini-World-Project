local VCCustomMessage = ClassEx("VCCustomMessage")

function VCCustomMessage:Init(param)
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
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._EventList = self:EventTab()
  self._editData = nil
  self._nameIndex = 2
  self:LinkUI()
  self:RegisterEvent()
end

function VCCustomMessage:OnShow(param)
  self.isNew = false
  if param.isNew ~= nil then
    self.isNew = param.isNew
  end
  local msgStr = {
    type = VCFieldType.Label,
    value = GetS(300422)
  }
  local nameStr = {
    type = VCFieldType.Label,
    value = ""
  }
  self.msgName = ""
  if self.isNew then
    self.data = {}
    self.msgName = GetInst("VCCustomMsgMgr"):CreateMsgName()
    nameStr.value = self.msgName
  else
    self.messageId = param.id
    local msg = GetInst("VCCustomMsgMgr"):GetMsgById(param.id)
    if not msg then
      return
    end
    self.msgName = msg.name
    if msg.argList then
      self.data = UgcDeepCopy(msg.argList)
    else
      self.data = {}
    end
  end
  table.insert(self.data, 1, msgStr)
  table.insert(self.data, 2, nameStr)
  local dmsg = {
    type = VCFieldType.Label,
    value = GetS(300423) .. ":"
  }
  table.insert(self.data, 3, dmsg)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self._msgHandler:regByEventTab(self._EventList)
  self:InitBlock(self.data)
  self:PushChangeNameEvent(self.msgName)
  self:SetBlockNameUI(self.msgName)
end

function VCCustomMessage:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self._msgHandler:unregByEventTab(self._EventList)
  self:ResetCustomBlock()
end

function VCCustomMessage:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.addBtn = self.mainPanel:getChildByPath("addBtn")
end

function VCCustomMessage:InitBlock(data)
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
    self:AddCustomParamUI(paramType, data[i], i == self._nameIndex, i == 1 or i == 3)
  end
end

function VCCustomMessage:OnSave()
  local data = {}
  if #self.data > 3 then
    for i = 4, #self.data do
      table.insert(data, self.data[i])
    end
  end
  local name = self.msgName
  if self.isNew then
    local msg = GetInst("VCCustomMsgMgr"):CreateMsg(name, data)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CREATE_BROADCAST, {name = name, msg = msg})
  else
    local msg = GetInst("VCCustomMsgMgr"):CreateMsg(name, data, self.messageId)
    self._msgHandler:dispatcher(VisualCodeDef.msg.EDIT_BROADCAST, {
      name = name,
      argList = data,
      id = self.messageId,
      msg = msg
    })
  end
end

function VCCustomMessage:SetBlockNameData(name)
  self.msgName = name
end

function VCCustomMessage:GetCurName()
  return self.msgName
end

function VCCustomMessage:SetBlockNameUI(name)
  if self.customParamData[self._nameIndex] then
    self.customParamData[self._nameIndex].uiNode.text:setText(name)
    self:RefreshParamsSize(self.customParamData[self._nameIndex].uiNode)
    self:RefreshBlock()
  end
end

function VCCustomMessage:PushChangeNameEvent(name)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CUSTOMBLOCK_NAMECHANGED, {text = name})
end

function VCCustomMessage:OnAddBtnClicked(context)
  self:OnPopMenu(nil, context:getInput():getPosition(), false)
end

function VCCustomMessage:CreateName(base)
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

function VCCustomMessage:AddCustomParam(type)
  local desNum = 0
  local allnum = 0
  for _, value in ipairs(self.data) do
    if value.type == VCFieldType.Label then
      desNum = desNum + 1
    end
    allnum = allnum + 1
  end
  desNum = desNum - 2
  if type == self.paramType.DESC then
    if 10 <= desNum then
      ShowGameTipsStrID(301073)
      return
    end
  else
    if desNum < 0 then
      desNum = 0
    end
    if allnum - desNum - 2 >= 10 then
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

function VCCustomMessage:DeleteCustomParam(uiNode)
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

function VCCustomMessage:AddCustomParamUI(type, paramData, isName, ignoreTouch)
  local uiNode
  if type ~= self.paramType.DESC then
    uiNode = UIPackage:createObject("ugc_visualcode", "paramBtn")
  else
    uiNode = UIPackage:createObject("ugc_visualcode", "ccNameBtn")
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
  if ignoreTouch then
    if uiNode.bg then
      uiNode.bg:setVisible(false)
    end
  else
    self:AddCustomParamEvent(uiNode, isName)
  end
  self:RefreshParamsSize(uiNode)
  self:RefreshBlock()
end

function VCCustomMessage:RefreshParamsSize(node)
  local textSize = node.text:getSize()
  local width = textSize.width
  if node.bg:isVisible() then
    width = textSize.width + 24
  end
  node.text:setPosition(width / 2, 20)
  node.bg:setSize(width, 40)
  node.bg:setPosition(0, 0)
  node:setSize(width, 40)
end

function VCCustomMessage:RefreshBlock()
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
  self._msgHandler:dispatcher(VisualCodeDef.msg.CUSTOMNODE_CHANGESIZE, {
    size = {width = width, height = 60}
  })
end

function VCCustomMessage:IsVisible()
  return self.mainPanel:isVisible()
end

function VCCustomMessage:ResetCustomBlock()
  for index = 1, #self.customParamData do
    self.customParamData[index].uiNode:setCustomData(nil)
    self.mainPanel:removeChild(self.customParamData[index].uiNode)
  end
  self.customParamData = {}
  self._editData = nil
end

function VCCustomMessage:GetParamsIndex(node)
  local list = self.customParamData
  for i = 1, #list do
    if list[i].uiNode == node then
      return list[i], i
    end
  end
end

function VCCustomMessage:ClearSelectAndMenu()
  self:SetSelect(nil)
  self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_CUSTOMBLOCK_MENU)
end

function VCCustomMessage:SetSelect(node)
  if self.curSelectParamNode and not tolua.isnull(self.curSelectParamNode) then
    local size = self.curSelectParamNode:getSize()
    local file = "ui://ugc_visualcode/7"
    if self.curSelectParamNode:getCustomData() == self.paramType.DESC then
      file = "ui://ugc_visualcode/combobox_line"
      self.curSelectParamNode.bg:setPosition(-1, -1)
    else
      self.curSelectParamNode.bg:setPosition(0, 0)
    end
    self.curSelectParamNode.bg:setSize(size.width, size.height)
    self.curSelectParamNode.bg:setIcon(file)
  end
  self.curSelectParamNode = node
  if node and node.bg then
    local file = "ui://ugc_visualcode/input_select"
    local size = node:getSize()
    if node:getCustomData() == self.paramType.DESC then
      file = "ui://ugc_visualcode/combobox_select"
    end
    node.bg:setPosition(-4, -4)
    node.bg:setSize(size.width + 8, size.height + 8)
    node.bg:setIcon(file)
  end
end

function VCCustomMessage:EventTab()
  local switch = {
    [VisualCodeDef.msg.MENU_BTN_ADD_NUMBER_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.NUMBER)
    end,
    [VisualCodeDef.msg.MENU_BTN_ADD_STRING_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.STRING)
    end,
    [VisualCodeDef.msg.MENU_BTN_ADD_DESC_PARAM] = function(eventName, param)
      self:AddCustomParam(self.paramType.DESC)
    end,
    [VisualCodeDef.msg.MENU_BTN_DELETE_PARAM] = function(eventName, param)
      if self.curSelectParamNode then
        self:DeleteCustomParam(self.curSelectParamNode)
      end
    end,
    [VisualCodeDef.msg.CUSTOMVIEW_NAMECHANGED] = function(eventName, param)
      self:SetBlockNameUI(param)
      self:SetBlockNameData(param)
    end,
    [VisualCodeDef.msg.CLOSE_CUSTOMBLOCK_MENU] = function(eventName, param)
      if self.mainPanel:isVisible() then
        self:SetSelect(nil)
      end
    end
  }
  return switch
end

function VCCustomMessage:RegisterEvent()
  FuiRegEventAutoRecycle(self.widgets.addBtn, UIEventType_Click, cc.handler(self, function(_self, context)
    _self:OnAddBtnClicked(context)
  end))
end

function VCCustomMessage:AddCustomParamEvent(uiNode, isName)
  self.isTouchBegin = false
  local start_pos = {x = 0, y = 0}
  FuiRegEventAutoRecycle(uiNode, UIEventType_TouchBegin, cc.handler(self, function(_self, context)
    _self.isTouchBegin = true
    start_pos = context:getInput():getPosition()
    _self:ClearSelectAndMenu()
    if not isName then
      _self:OnCustomParamToughBegin(uiNode, context)
    end
  end))
  FuiRegEventAutoRecycle(uiNode, UIEventType_TouchMove, cc.handler(self, function(_self, context)
    local cur_pos = context:getInput():getPosition()
    local deltaX = cur_pos.x - start_pos.x
    local deltaY = cur_pos.y - start_pos.y
    if math.abs(deltaX) > 5 or math.abs(deltaY) > 5 then
      _self.isTouchBegin = false
    end
  end))
  FuiRegEventAutoRecycle(uiNode, UIEventType_TouchEnd, cc.handler(self, function(_self, context)
    if _self.isTouchBegin then
      _self:OnCustomParamToughEnd(uiNode, context, isName)
      _self.isTouchBegin = false
    end
  end))
end

function VCCustomMessage:RemoveCustomParamEvent(uiNode, type)
  UnFuiRegisterEvent(uiNode, UIEventType_TouchBegin)
  UnFuiRegisterEvent(uiNode, UIEventType_TouchEnd)
end

function VCCustomMessage:OnCustomParamToughBegin(obj, context)
  local uiNode = obj
  if GetClientInfo():isMobile() then
    self:UnRegisterTouchBeginUpdate()
    if uiNode and context then
      self:RegisterTouchBeginUpdate(uiNode, context:getInput():getPosition())
    end
  end
end

function VCCustomMessage:OnCustomParamToughEnd(obj, context, isName)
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

function VCCustomMessage:OnClick(node)
  local param = {maxCharLen = 30}
  self._editData = self:GetParamsIndex(node)
  if not self._editData then
    return
  end
  if self._editData.isName then
    param.emptyTips = GetS(300425)
    param.oldText = self.msgName
  else
    param.emptyTips = GetS(300190)
    param.oldText = self._editData.paramData.value
  end
  
  function param.callBack(text)
    return self:SetText(text)
  end
  
  GetInst("UGCCommon"):InputTextView(param)
end

function VCCustomMessage:SetText(text)
  if self._editData then
    if self._editData.isName then
      if self.msgName == text then
        return true
      end
      if self.msgName ~= text and not GetInst("VCCustomMsgMgr"):IsMsgNameValid(text) then
        ShowGameTips(GetS(300424))
        return false
      end
      self:SetBlockNameData(text)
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

function VCCustomMessage:OnCustomParamMouseLeave(context)
  self:UnRegisterTouchBeginUpdate()
end

function VCCustomMessage:UnRegisterTouchBeginUpdate()
  if self.touchBeiginUpdateHandle then
    GetInst("MiniUIScheduler"):unreg(self.touchBeiginUpdateHandle)
  end
  self.touchBeiginUpdateHandle = nil
end

function VCCustomMessage:RegisterTouchBeginUpdate(uiNode, position)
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

function VCCustomMessage:OnPopMenu(uiNode, position, delete)
  if uiNode then
    self:SetSelect(uiNode)
  end
  local paramList = {
    type = VisualCodeDef.customType.MESSAGE,
    pos = position,
    hasDelete = delete
  }
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_CUSTOMBLOCK_MENU, paramList)
end
