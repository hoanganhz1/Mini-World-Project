local TransferSelectCtrl = Class("TransferSelectCtrl", ClassList.UIBaseCtrl)

function TransferSelectCtrl:Create(param)
  return ClassList.TransferSelectCtrl.new(param)
end

function TransferSelectCtrl:Init(param)
  if param and param.name then
    self.name = param.name
  end
  if param and param.transferData then
    self.transferDB = param.transferData
  end
  if param and param.callback then
    self.callback = param.callback
  end
  if param and param.def then
    self.curDef = param.def
  end
  self.curSelect = nil
  self.selectedRecord = {}
end

function TransferSelectCtrl:Start()
end

function TransferSelectCtrl:Refresh()
  local main = self.view.root:getChild("main")
  local controller = main:getController("status")
  if self:IsSelectTragetStatus() then
    if #self.transferDB == 0 then
      controller:setSelectedIndex(0)
    else
      controller:setSelectedIndex(1)
    end
    self.view:SetTitle(GetS(21512))
  else
    controller:setSelectedIndex(2)
    if self.curDef then
      self.view:SetTitle(self.curDef.TransferName)
    end
  end
  self.view:SetAllBtn()
  self.view:SetNumItems(#self.transferDB)
end

function TransferSelectCtrl:Reset()
end

function TransferSelectCtrl:FGUIHandleEvent(eventName)
end

function TransferSelectCtrl:IsSelectTragetStatus()
  local result = false
  if self.name == "SelectTargetTransfer" then
    result = true
  end
  return result
end

function TransferSelectCtrl:TransferClick()
  if self:IsSelectTragetStatus() then
    return
  end
  if not self.curSelect then
    ShowGameTips(GetS(21491))
    GetInst("MiniUIManager"):CloseUI("TransferSelectAutoGen")
    return
  end
  local idx = self.curSelect + 1
  if not self.transferDB[idx] then
    return
  end
  if not self.transferDB[idx].id or self.transferDB[idx].id == 0 then
    return
  end
  local id = self.transferDB[idx].id
  local EndDef = TransferMgr:getTransferDef(id)
  if not EndDef then
    return
  end
  local conditionDef = self.transferDB[idx].conditionDef
  if not TransferMgr:getTransferDef(id) then
    ShowGameTips(GetS(21494))
    GetInst("MiniUIManager"):CloseUI("TransferSelectAutoGen")
    return
  end
  if LuaInterface:band(EndDef.Status, 8) == 0 and CurWorld:isGameMakerRunMode() then
    ShowGameTips(GetS(21687, EndDef.TransferName))
    return
  end
  if not TransferRuleTips(conditionDef) then
    return
  end
  local success = TransferMgr:transferToTargetPos(self.curDef.ID, id)
  if not success then
    ShowGameTips(GetS(21494))
  else
    local text = EndDef.TransferTip
    if text == "" then
      text = GetS(21492, EndDef.TransferName)
    end
    ShowGameTips(text, nil, nil, nil, nil, true)
    if CurMainPlayer:getSpectatorMode() ~= 1 and CurMainPlayer:getSpectatorMode() ~= 2 and conditionDef.PassItemID ~= 0 and 0 < conditionDef.PassItemNum then
      local itemDef = ItemDefCsv:get(conditionDef.PassItemID)
      if itemDef then
        ShowGameTips(GetS(21591, itemDef.Name, "X" .. tostring(conditionDef.PassItemNum)))
      end
    end
    GetInst("MiniUIManager"):CloseUI("TransferSelectAutoGen")
  end
end

function TransferSelectCtrl:ConfirmClick()
  if not self:IsSelectTragetStatus() or not self.curDef then
    return
  end
  if #self.selectedRecord == 0 then
    ShowGameTips(GetS(21491))
    return
  end
  local state = 0
  local t_json = {}
  t_json.id = self.curDef.ID
  t_json.name = self.curDef.TransferName
  t_json.desid = 0
  t_json.teamcolor = 0
  t_json.passitemid = 0
  t_json.passitemnum = 0
  t_json.forbiditemid = 0
  t_json.isexpendable = false
  for i = 1, #self.selectedRecord do
    if not TransferMgr:getTransferDef(self.selectedRecord[i].id) then
      ShowGameTips(GetS(21486, self.selectedRecord[i].name))
    else
      t_json.desid = self.selectedRecord[i].id
    end
    local dataStr = JSON:encode(t_json)
    local success = TransferMgr:updateTransferRecord(dataStr)
    if success then
      state = 1
    else
      ShowGameTips(GetS(21496))
    end
  end
  if state == 1 then
    ShowGameTips(GetS(21495))
  end
  self:CloseClick()
end

function TransferSelectCtrl:AllClick()
  if not self:IsSelectTragetStatus() then
    return
  end
  self.selectedRecord = {}
  for idx, transfer in ipairs(self.transferDB or {}) do
    table.insert(self.selectedRecord, {
      id = transfer.id,
      name = transfer.name
    })
  end
  local childs = self.view.widgets.list:getChildren()
  for _, item in ipairs(childs) do
    local selected = item:getChild("selected")
    selected:setVisible(true)
  end
end

function TransferSelectCtrl:CloseClick()
  if self:IsSelectTragetStatus() and self.callback then
    self.callback()
  end
  GetInst("MiniUIManager"):CloseUI("TransferSelectAutoGen")
end

function TransferSelectCtrl:ItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  if not (idx and type(idx) == "number" and self.transferDB[idx + 1]) or not self.transferDB[idx + 1].id then
    return
  end
  if self:IsSelectTragetStatus() then
    local isExits = false
    for i, transfer in ipairs(self.selectedRecord or {}) do
      if transfer.id == self.transferDB[idx + 1].id then
        isExits = true
        table.remove(self.selectedRecord, i)
        break
      end
    end
    if not isExits then
      table.insert(self.selectedRecord, {
        id = self.transferDB[idx + 1].id,
        name = self.transferDB[idx + 1].name
      })
    end
    local selected = item:getChild("selected")
    if isExits then
      selected:setVisible(false)
    else
      selected:setVisible(true)
    end
  else
    self.curSelect = idx
    local childs = self.view.widgets.list:getChildren()
    for i, item in ipairs(childs) do
      local selected = item:getChild("selected")
      if self.curSelect + 1 == i then
        selected:setVisible(true)
      else
        selected:setVisible(false)
      end
    end
  end
end

function TransferSelectCtrl:ItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setCustomData(idx)
  local icon = item:getChild("icon")
  local name = item:getChild("name")
  local selected = item:getChild("selected")
  local targetData = self.transferDB[idx + 1]
  if targetData then
    if LuaInterface:band(targetData.def.Status, 8) == 0 then
      icon:setURL("ui://ugc_transferEdit/icon_activation_n")
    else
      icon:setURL("ui://ugc_transferEdit/icon_activation_h")
    end
    name:setText(targetData.name)
    selected:setVisible(false)
  end
end
