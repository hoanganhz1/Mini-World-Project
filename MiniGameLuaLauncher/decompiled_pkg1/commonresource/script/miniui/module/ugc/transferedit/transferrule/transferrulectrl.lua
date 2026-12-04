local TransferRuleCtrl = Class("TransferRuleCtrl", ClassList.UIBaseCtrl)

function TransferRuleCtrl:Create(param)
  return ClassList.TransferRuleCtrl.new(param)
end

function TransferRuleCtrl:Init(param)
  self.curDef = nil
  self.idx = nil
  self.callback = nil
  self.edit_dirty = false
  self.selectItems = nil
  if param and param.def then
    self.curDef = param.def
  end
  if param and param.idx then
    self.idx = param.idx
  end
  if param and param.callback then
    self.callback = param.callback
  end
end

function TransferRuleCtrl:Start()
end

function TransferRuleCtrl:Refresh()
  if self.curDef and self.idx then
    local num = self.curDef:getConditionSize()
    MiniLog(string.format("block transfer idx:%d num:%d", self.idx, num))
    if self.idx < 0 or num <= self.idx then
      return
    end
    local conditionDef = self.curDef:getConditionStruct(self.idx)
    if not conditionDef then
      return
    end
    local targetDef = TransferMgr:getTransferDef(conditionDef.TransferID)
    if not targetDef then
      return
    end
    self.view:SetRuleTitle(self.curDef.TransferName, targetDef.TransferName)
    if conditionDef then
      self.model.TransferRuleSetDef.Init(conditionDef)
      self:ResetListData()
    end
  end
end

function TransferRuleCtrl:Reset()
end

function TransferRuleCtrl:FGUIHandleEvent(eventName)
end

function TransferRuleCtrl:CloseClick()
  if self.edit_dirty then
    local callbacks = {
      [1] = function()
        GetInst("MiniUIManager"):CloseUI("TransferRuleAutoGen")
        self.edit_dirty = false
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end,
      [2] = function()
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end
    }
    GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", GetS(21493), nil, nil, callbacks)
  else
    GetInst("MiniUIManager"):CloseUI("TransferRuleAutoGen")
  end
end

function TransferRuleCtrl:DeleteClick()
  if self.curDef and self.idx then
    local num = self.curDef:getConditionSize()
    if self.idx < 0 or num <= self.idx then
      return
    end
    local conditionDef = self.curDef:getConditionStruct(self.idx)
    if not conditionDef then
      return
    end
    local targetDef = TransferMgr:getTransferDef(conditionDef.TransferID)
    if not targetDef then
      return
    end
    local desid = targetDef.ID
    local callbacks = {
      [1] = function()
        TransferMgr:deleteTransferRecord(self.curDef.ID, desid)
        ShowGameTips(GetS(3992))
        GetInst("MiniUIManager"):CloseUI("TransferRuleAutoGen")
        if self.callback then
          self.callback("DeleteRule")
        end
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end,
      [2] = function()
        GetInst("MiniUIManager"):CloseUI("TransferRuleAutoGen")
        GetInst("MINIUIMessageBox"):ReleaseMessageBox()
      end
    }
    GetInst("MINIUIMessageBox"):ShowMessageBox(2, "", GetS(21522), nil, nil, callbacks)
  end
end

function TransferRuleCtrl:ConfirmClick()
  if self.curDef and self.idx then
    local num = self.curDef:getConditionSize()
    if self.idx < 0 or num <= self.idx then
      return
    end
    local conditionDef = self.curDef:getConditionStruct(self.idx)
    if not conditionDef then
      return
    end
    local targetDef = TransferMgr:getTransferDef(conditionDef.TransferID)
    if not targetDef then
      return
    end
    local desid = targetDef.ID
    local t_attr = self.model.TransferRuleSetDef.Attr
    local t_json = {}
    for i = 1, #self.model.t_name do
      local name = self.model.t_name[i]
      if t_attr[name].Save then
        print("nnnn", t_attr[name].Name, t_attr[name].CurVal)
        t_attr[name].Save(0, t_attr[name], t_json)
      end
      t_json.id = self.curDef.ID
      t_json.desid = desid
      t_json.name = self.curDef.TransferName
    end
    local dataStr = JSON:encode(t_json)
    local success = TransferMgr:updateTransferRecord(dataStr)
    if success then
      ShowGameTips(GetS(9251))
      GetInst("MiniUIManager"):CloseUI("TransferRuleAutoGen")
      self.edit_dirty = 0
      if self.callback then
        self.callback("ConfirmRule")
      end
    else
      ShowGameTips(GetS(3941))
    end
  end
end

function TransferRuleCtrl:ResetListData()
  self.listResource = {
    [0] = {
      index = self.model.ruleIdxs.teamCheck,
      res = "ui://ugc_transferEdit/teamCheck"
    },
    [1] = {
      index = self.model.ruleIdxs.itemCheck,
      res = "ui://ugc_transferEdit/itemCheck"
    },
    [2] = {
      index = self.model.ruleIdxs.expandItem,
      res = "ui://ugc_transferEdit/itemExpend"
    },
    [3] = {
      index = self.model.ruleIdxs.forbidItem,
      res = "ui://ugc_transferEdit/itemForbid"
    }
  }
  local attr = self.model.TransferRuleSetDef.Attr
  if 0 >= attr.PassItemID.CurVal then
    table.remove(self.listResource, 2)
  end
  self.view:SetNumItems(#self.listResource + 1)
end

function TransferRuleCtrl:ListItemProvider(comp, i)
  local itemResource = "ui://ugc_transferEdit/teamCheck"
  local idx = self.listResource[i].index
  if idx and self.listResource[i] then
    itemResource = self.listResource[i].res
  end
  return itemResource
end

function TransferRuleCtrl:SetSwitchBtnStatus(btn, isOpen)
  local controller = btn:getController("button")
  local lblTitle = btn:getChild("title")
  if isOpen then
    lblTitle:setText(GetS(21742))
    controller:setSelectedIndex(1)
  else
    lblTitle:setText(GetS(21743))
    controller:setSelectedIndex(0)
  end
end

function TransferRuleCtrl:RegisterRollOutEvent(lbl, item, text, height)
  if not lbl then
    return
  end
  if not GetClientInfo():isPC() then
    return
  end
  if lbl.tipsRollOverHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(lbl, lbl.tipsRollOverHandle)
    lbl.tipsRollOverHandle = nil
  end
  if lbl.tipsRollOutHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(lbl, lbl.tipsRollOutHandle)
    lbl.tipsRollOutHandle = nil
  end
  lbl.tipsRollOverHandle = GetInst("MiniUIEventDispatcher"):addEventListener(lbl, UIEventType_RollOver, function(obj, context)
    GetInst("transferUIHelper"):AddTipsText(item, lbl, text, height)
  end)
  lbl.tipsRollOutHandle = GetInst("MiniUIEventDispatcher"):addEventListener(lbl, UIEventType_RollOut, function(obj, context)
    GetInst("transferUIHelper"):DeleteTipsText(item)
  end)
end

function TransferRuleCtrl:RegisterSwitchBtnEvent(btn, t_attr)
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    self.edit_dirty = true
    if t_attr.TeamColor.CurVal > 0 then
      t_attr.TeamColor.IsShown = false
      t_attr.TeamColor.CurVal = 0
    elseif t_attr.TeamColor.IsShown then
      t_attr.TeamColor.IsShown = false
      t_attr.TeamColor.CurVal = 0
    else
      t_attr.TeamColor.IsShown = true
      t_attr.TeamColor.CurVal = 63
    end
    self:ResetListData()
  end)
end

function TransferRuleCtrl:RegisterTeamSwitchBtnEvent(btn, idx)
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    self.edit_dirty = true
    local t_team = {
      1,
      2,
      4,
      8,
      16,
      32
    }
    local t_attr = self.model.TransferRuleSetDef.Attr
    if LuaInterface:band(t_attr.TeamColor.CurVal, t_team[idx]) == 0 then
      t_attr.TeamColor.CurVal = t_attr.TeamColor.CurVal + t_team[idx]
    else
      t_attr.TeamColor.CurVal = t_attr.TeamColor.CurVal - t_team[idx]
    end
  end)
end

function TransferRuleCtrl:RefreshItemByTeamCheck(comp, j, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local switchBtn = item:getChild("btnActiveSwitch")
  local controller = item:getController("status")
  local lblTips = item:getChild("tips")
  local t_attr = self.model.TransferRuleSetDef.Attr
  if t_attr.TeamColor.CurVal > 0 then
    controller:setSelectedIndex(0)
    item:setSize(556, 188)
    self:SetSwitchBtnStatus(switchBtn, true)
    self:RegisterSwitchBtnEvent(switchBtn, t_attr)
    local teamConfig = {
      {
        b = 1,
        tex = "icon_team_red"
      },
      {
        b = 2,
        tex = "icon_team_blue"
      },
      {
        b = 4,
        tex = "icon_team_green"
      },
      {
        b = 8,
        tex = "icon_team_yellow"
      },
      {
        b = 16,
        tex = "icon_team_orange"
      },
      {
        b = 32,
        tex = "icon_team_purple"
      }
    }
    for i = 1, 6 do
      local team = item:getChild("team" .. i)
      local gloader = team:getChild("glIcon")
      gloader:setURL(string.format("ui://ugc_transferEdit/%s", teamConfig[i].tex))
      local btn = team:getChild("btn")
      if LuaInterface:band(t_attr.TeamColor.CurVal, teamConfig[i].b) == 0 then
        btn:setSelected(true)
      else
        btn:setSelected(false)
      end
      self:RegisterTeamSwitchBtnEvent(btn, i)
    end
  else
    controller:setSelectedIndex(1)
    item:setSize(556, 132)
    self:SetSwitchBtnStatus(switchBtn, false)
    self:RegisterSwitchBtnEvent(switchBtn, t_attr)
  end
  self:RegisterRollOutEvent(lblTips, item, GetS(21530), 68)
end

function TransferRuleCtrl:RegisterAddItemByItemCheck(btnAdd, btnDel, gloader, attr)
  if btnAdd.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnAdd, btnAdd.handle)
    btnAdd.handle = nil
  end
  btnAdd.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btnAdd, UIEventType_Click, function(obj, context)
    local frameParam = {}
    frameParam.titleName = GetS(3659)
    frameParam.tabListData = self:GetSelectItemData()
    frameParam.disableOperateUI = true
    
    function frameParam.okCallBack(param)
      if param and param.blockID and type(param.blockID) == "number" then
        attr.PassItemID.CurVal = param.blockID
        attr.PassItemNum.CurVal = 0
        attr.PassItemNum.IsShown = true
        attr.IsExpendable.CurVal = false
        attr.IsExpendable.IsShown = false
        self.edit_dirty = true
        btnDel:setVisible(true)
        gloader:setVisible(true)
        MiniuiSetItemIcon(attr.PassItemID.CurVal, gloader)
        self:ResetListData()
      end
    end
    
    function frameParam.cancelCallBack()
    end
    
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_pluginChooseDlg"
    })
    GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", frameParam)
  end)
end

function TransferRuleCtrl:RegisterDelItemByItemCheck(btnDel, gloader, attr)
  if btnDel.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnDel, btnDel.handle)
    btnDel.handle = nil
  end
  btnDel.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btnDel, UIEventType_Click, function(obj, context)
    attr.PassItemID.CurVal = 0
    attr.PassItemID.IsShown = true
    attr.PassItemNum.CurVal = 0
    attr.PassItemNum.IsShown = false
    attr.IsExpendable.CurVal = false
    attr.IsExpendable.IsShown = false
    self.edit_dirty = true
    btnDel:setVisible(false)
    gloader:setVisible(false)
    self:ResetListData()
  end)
end

function TransferRuleCtrl:RegisterItemCheckSwitchBtnEvent(btn, t_attr)
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if t_attr.PassItemID.CurVal > 0 then
      t_attr.PassItemID.IsShown = false
      t_attr.PassItemID.CurVal = 0
    elseif t_attr.PassItemID.IsShown then
      t_attr.PassItemID.IsShown = false
      t_attr.PassItemID.CurVal = 0
    else
      t_attr.PassItemID.IsShown = true
      t_attr.PassItemID.CurVal = 0
    end
    self.edit_dirty = true
    self:ResetListData()
  end)
end

function TransferRuleCtrl:RefreshItemByItemCheck(comp, j, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local switchBtn = item:getChild("btnActiveSwitch")
  local controller = item:getController("status")
  local gloader = item:getChildByPath("itemSelect.icon")
  local btnAdd = item:getChildByPath("itemSelect.AddBtn")
  local btnDel = item:getChildByPath("itemSelect.delBtn")
  local lblName = item:getChild("name")
  if not (switchBtn and controller and gloader and btnAdd and btnDel) or not lblName then
    return
  end
  lblName:setText(GenerateUBBStr(GetS(21520)))
  self:RegisterRollOutEvent(lblName, item, GetS(21531), 68)
  local t_attr = self.model.TransferRuleSetDef.Attr
  if t_attr.PassItemID.CurVal > 0 or t_attr.PassItemID.IsShown then
    controller:setSelectedIndex(0)
    item:setSize(556, 227)
    self:SetSwitchBtnStatus(switchBtn, true)
    self:RegisterItemCheckSwitchBtnEvent(switchBtn, t_attr)
    if t_attr.PassItemID.CurVal <= 0 then
      btnDel:setVisible(false)
      gloader:setVisible(false)
    else
      btnDel:setVisible(true)
      gloader:setVisible(true)
      MiniuiSetItemIcon(t_attr.PassItemID.CurVal, gloader)
    end
    self:RegisterAddItemByItemCheck(btnAdd, btnDel, gloader, t_attr)
    self:RegisterDelItemByItemCheck(btnDel, gloader, t_attr)
  else
    controller:setSelectedIndex(1)
    item:setSize(556, 112)
    self:SetSwitchBtnStatus(switchBtn, false)
    self:RegisterItemCheckSwitchBtnEvent(switchBtn, t_attr)
  end
end

function TransferRuleCtrl:RegisterBtnExpandEvent(btn, t_attr)
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if t_attr.PassItemID.CurVal ~= 0 and 0 < t_attr.PassItemNum.CurVal then
      t_attr.PassItemNum.CurVal = 0
      t_attr.IsExpendable.CurVal = false
      t_attr.IsExpendable.IsShown = false
    else
      t_attr.PassItemNum.CurVal = 1
      t_attr.IsExpendable.CurVal = true
      t_attr.IsExpendable.IsShown = true
    end
    self.edit_dirty = true
    self:ResetListData()
  end)
end

local function Clamp(v, min, max)
  if v < min then
    return min
  end
  if max < v then
    return max
  end
  return v
end

function TransferRuleCtrl:RegisterExpandBtnByLeft(btn, item, t_attr)
  if not (btn and item) or not t_attr then
    return
  end
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    local curValue = t_attr.PassItemNum.CurVal
    if not curValue or type(curValue) ~= "number" then
      return
    end
    curValue = Clamp(curValue - 1, 1, 64)
    t_attr.PassItemNum.CurVal = curValue
    local progress = item:getChild("slider")
    local lblNum = item:getChild("num")
    if not progress or not lblNum then
      return
    end
    self.edit_dirty = true
    progress:setValue(curValue)
    lblNum:setText(tostring(curValue))
  end)
end

function TransferRuleCtrl:RegisterExpandBtnByRight(btn, item, t_attr)
  if not (btn and item) or not t_attr then
    return
  end
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    local curValue = t_attr.PassItemNum.CurVal
    if not curValue or type(curValue) ~= "number" then
      return
    end
    curValue = Clamp(curValue + 1, 1, 64)
    t_attr.PassItemNum.CurVal = curValue
    local progress = item:getChild("slider")
    local lblNum = item:getChild("num")
    if not progress or not lblNum then
      return
    end
    self.edit_dirty = true
    progress:setValue(curValue)
    lblNum:setText(tostring(curValue))
  end)
end

function TransferRuleCtrl:RegisterExpandProgressEvent(progress, item, t_attr)
  if not (progress and item) or not t_attr then
    return
  end
  if progress.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(progress, progress.handle)
    progress.handle = nil
  end
  progress.handle = GetInst("MiniUIEventDispatcher"):addEventListener(progress, UIEventType_Changed, function(obj, context)
    local dataValue = context:getDataValue()
    if type(dataValue) ~= "boolean" or dataValue == false then
      return
    end
    local curValue = progress:getValue()
    if type(curValue) ~= "number" then
      return
    end
    if curValue < progress:getMin() or curValue > progress:getMax() then
      return
    end
    self.edit_dirty = true
    t_attr.PassItemNum.CurVal = math.floor(curValue)
    local lblNum = item:getChild("num")
    lblNum:setText(tostring(math.floor(curValue)))
  end)
end

function TransferRuleCtrl:RefreshItemByExpand(comp, j, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local controller = item:getController("status")
  local btnSwitch = item:getChild("btnActiveSwitch")
  local lblNum = item:getChild("num")
  local progress = item:getChildByPath("slider")
  local btnLeft = item:getChild("left")
  local btnRight = item:getChild("right")
  if not (btnSwitch and lblNum and progress and btnLeft) or not btnRight then
    return
  end
  local t_attr = self.model.TransferRuleSetDef.Attr
  if t_attr.PassItemNum.CurVal > 0 then
    controller:setSelectedIndex(0)
    item:setSize(556, 130)
    self:SetSwitchBtnStatus(btnSwitch, true)
    self:RegisterBtnExpandEvent(btnSwitch, t_attr)
    lblNum:setText(tostring(t_attr.PassItemNum.CurVal))
    self:RegisterExpandBtnByLeft(btnLeft, item, t_attr)
    self:RegisterExpandBtnByRight(btnRight, item, t_attr)
    progress:setValue(t_attr.PassItemNum.CurVal)
    self:RegisterExpandProgressEvent(progress, item, t_attr)
  else
    controller:setSelectedIndex(1)
    item:setSize(556, 60)
    self:SetSwitchBtnStatus(btnSwitch, false)
    self:RegisterBtnExpandEvent(btnSwitch, t_attr)
  end
end

function TransferRuleCtrl:RegisterForbidSwitchBtnEvent(btn, item, t_attr)
  if not (btn and item) or not t_attr then
    return
  end
  if btn.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, btn.handle)
    btn.handle = nil
  end
  btn.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if t_attr.ForbidItemID.CurVal > 0 then
      t_attr.ForbidItemID.IsShown = false
    elseif t_attr.ForbidItemID.IsShown then
      t_attr.ForbidItemID.IsShown = false
    else
      t_attr.ForbidItemID.IsShown = true
    end
    t_attr.ForbidItemID.CurVal = 0
    self.edit_dirty = true
    self:ResetListData()
  end)
end

function TransferRuleCtrl:RegisterAddItemByForbidCheck(btnAdd, btnDel, gloader, attr)
  if btnAdd.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnAdd, btnAdd.handle)
    btnAdd.handle = nil
  end
  btnAdd.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btnAdd, UIEventType_Click, function(obj, context)
    local frameParam = {}
    frameParam.titleName = GetS(3659)
    frameParam.disableOperateUI = true
    frameParam.tabListData = self:GetSelectItemData()
    
    function frameParam.okCallBack(param)
      if param and param.blockID and type(param.blockID) == "number" then
        attr.ForbidItemID.CurVal = param.blockID
        self.edit_dirty = true
        btnDel:setVisible(true)
        gloader:setVisible(true)
        MiniuiSetItemIcon(attr.ForbidItemID.CurVal, gloader)
      end
    end
    
    function frameParam.cancelCallBack()
    end
    
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/ugc_pluginChooseDlg"
    })
    GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", frameParam)
  end)
end

function TransferRuleCtrl:RegisterDelItemByForbidCheck(btnDel, gloader, attr)
  if btnDel.handle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnDel, btnDel.handle)
    btnDel.handle = nil
  end
  btnDel.handle = GetInst("MiniUIEventDispatcher"):addEventListener(btnDel, UIEventType_Click, function(obj, context)
    attr.ForbidItemID.CurVal = 0
    self.edit_dirty = true
    btnDel:setVisible(false)
    gloader:setVisible(false)
  end)
end

function TransferRuleCtrl:RefreshItemByForbid(comp, j, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local controller = item:getController("status")
  local lblTitle = item:getChild("title")
  local btnSwitch = item:getChild("btnActiveSwitch")
  local btnAdd = item:getChildByPath("itemSelect.AddBtn")
  local btnDel = item:getChildByPath("itemSelect.delBtn")
  local gloader = item:getChildByPath("itemSelect.icon")
  if not (item and controller and lblTitle and btnSwitch and btnAdd and btnDel) or not gloader then
    return
  end
  local t_attr = self.model.TransferRuleSetDef.Attr
  if t_attr.ForbidItemID.CurVal > 0 or t_attr.ForbidItemID.IsShown then
    controller:setSelectedIndex(0)
    item:setSize(556, 178)
    self:SetSwitchBtnStatus(btnSwitch, true)
    self:RegisterAddItemByForbidCheck(btnAdd, btnDel, gloader, t_attr)
    self:RegisterDelItemByForbidCheck(btnDel, gloader, t_attr)
    if t_attr.ForbidItemID.CurVal > 0 then
      gloader:setVisible(true)
      btnDel:setVisible(true)
      MiniuiSetItemIcon(t_attr.ForbidItemID.CurVal, gloader)
    else
      gloader:setVisible(false)
      btnDel:setVisible(false)
    end
  else
    controller:setSelectedIndex(1)
    item:setSize(556, 80)
    self:SetSwitchBtnStatus(btnSwitch, false)
    gloader:setVisible(false)
    btnDel:setVisible(false)
  end
  lblTitle:setText(GenerateUBBStr(GetS(21521)))
  self:RegisterRollOutEvent(lblTitle, item, GetS(21531), 68)
  self:RegisterForbidSwitchBtnEvent(btnSwitch, item, t_attr)
end

function TransferRuleCtrl:ListItemRenderer(comp, j, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local controller = item:getController("status")
  if not controller then
    return
  end
  if not self.listResource[j] or not self.listResource[j].index then
    return
  end
  local idx = self.listResource[j].index
  if idx == self.model.ruleIdxs.teamCheck then
    self:RefreshItemByTeamCheck(comp, j, obj)
  elseif idx == self.model.ruleIdxs.itemCheck then
    self:RefreshItemByItemCheck(comp, j, obj)
  elseif idx == self.model.ruleIdxs.expandItem then
    self:RefreshItemByExpand(comp, j, obj)
  else
    self:RefreshItemByForbid(comp, j, obj)
  end
end

function TransferRuleCtrl:GetSelectItemData()
  if self.selectItems then
    return self.selectItems
  end
  local typeString = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803
  }
  local items = {}
  local iNum = ItemDefCsv:getNum()
  for i = 1, iNum do
    local def = ItemDefCsv:get(i - 1)
    if def then
      table.insert(items, {
        Type = def.DropType,
        Def = def
      })
    end
  end
  local iNum = ModMgr:getItemCount()
  for i = 1, iNum do
    local def = ModMgr:tryGetItemDefByIndex(i - 1)
    if def and ModMgr:tryGetItemDef(def.ID) then
      def = ModMgr:tryGetItemDef(def.ID)
      if def.CopyID > 0 then
        table.insert(items, {Type = 5, Def = def})
      end
    end
  end
  local filterItems = {}
  
  local function FindTable2EditType(editType)
    for i = 1, #filterItems do
      if editType == filterItems[i].EditType then
        return filterItems[i].BlockList
      end
    end
    return nil
  end
  
  for i, item in ipairs(items or {}) do
    local def = item.Def
    local type = item.Type
    if def and 0 < type and type and typeString[type] then
      local t = FindTable2EditType(type)
      if t == nil then
        table.insert(filterItems, {
          EditType = type,
          tabName = typeString[type],
          BlockList = {Type = type, Def = def}
        })
      else
        table.insert(t, {Type = type, Def = def})
      end
    end
  end
  table.sort(filterItems, function(a, b)
    return a.EditType < b.EditType
  end)
  self.selectItems = filterItems
  return self.selectItems
end
