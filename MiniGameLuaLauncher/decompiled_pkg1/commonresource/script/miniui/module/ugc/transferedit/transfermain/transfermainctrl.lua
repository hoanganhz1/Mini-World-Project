local TransferMainCtrl = Class("TransferMainCtrl", ClassList.UIBaseCtrl)

function TransferMainCtrl:Create(param)
  return ClassList.TransferMainCtrl.new(param)
end

function TransferMainCtrl:Init(param)
  self.transferDB = {}
  self.curSelectId = -1
  self.curDef = nil
  self.param = param
  self.super:Init(param)
  self.isOpenDetail = true
end

function TransferMainCtrl:Start()
  self.super:Start()
end

function TransferMainCtrl:Refresh()
  self.super:Refresh()
  self.view:InitView()
  if self.param and self.param.id then
    self:SetSelectTabList(self.param.id)
  end
end

function TransferMainCtrl:Reset()
  self.super:Reset()
end

function TransferMainCtrl:FGUIHandleEvent(eventName)
end

function TransferMainCtrl:GetIdx(id)
  for i = 1, #self.transferDB do
    if id == self.transferDB[i].id then
      return i
    end
  end
  return -1
end

function TransferMainCtrl:GetDef(id)
  for i = 1, #self.transferDB do
    if id == self.transferDB[i].id then
      return self.transferDB[i].def
    end
  end
  return nil
end

function TransferMainCtrl:CloseClick()
  GetInst("MiniUIManager"):CloseUI("TransferMainAutoGen")
end

function TransferMainCtrl:DetailBtnClick(obj, context)
  if self.isOpenDetail then
    self.isOpenDetail = false
  else
    self.isOpenDetail = true
  end
  self.view:SetTransferTypeBtn(self.isOpenDetail)
  if self.curDef then
    self:RefreshTransferRuleList()
  end
end

function TransferMainCtrl:ActiveSwitchClick(obj, context)
  local state = GetVisualState()
  if state then
    SetVisualState(false)
  else
    SetVisualState(true)
  end
  self.view:SetTransferSwitchBtn(GetVisualState())
  self.view.widgets.btnActiveSwitch:setSelected(GetVisualState())
end

function TransferMainCtrl:ConfirmClick(obj, context)
  local teleport_id = -1
  if self.curDef and self.curDef.ID then
    teleport_id = self.curDef.ID
  elseif #self.transferDB > 0 then
    teleport_id = self.transferDB[1].def.ID
  end
  local success = TransferMgr:writeToJsonFile(teleport_id, false)
  if not success then
    MiniLog("write to json file failed!!!")
    ShowGameTips(GetS(3941))
  end
  GetInst("MiniUIManager"):CloseUI("TransferMainAutoGen")
end

function TransferMainCtrl:SetSelectTabList(id)
  self.curSelectId = id
  local num = TransferMgr:getTransferDefNum()
  self.transferDB = {}
  for i = 1, num do
    TransferDef = TransferMgr:getTransferDef(i - 1, true)
    if TransferDef then
      if TransferDef.TransferName == "" then
        TransferMgr:updateTransferCoreInfo(TransferDef.ID, GetS(21523) .. tostring(TransferDef.ID), TransferDef.TransferTip, TransferDef.ShowName)
        TransferDef.TransferName = GetS(21523) .. tostring(TransferDef.ID)
      end
      table.insert(self.transferDB, {
        def = TransferDef,
        id = TransferDef.ID,
        name = TransferDef.TransferName
      })
    else
      break
    end
  end
  local idx = self:GetIdx(self.curSelectId)
  if 0 < idx and self.transferDB[idx] and self.transferDB[idx].def then
    self.curDef = self.transferDB[idx].def
    self:RefreshTransferList()
    self:RefreshSelectInfo()
    self:RefreshTransferRuleList()
  end
end

function TransferMainCtrl:RefreshSelectInfo()
  local idx = self:GetIdx(self.curSelectId)
  if 0 < idx and self.curDef then
    self.view:SetTransferInfoSelectIndex(idx - 1)
    self.view:SetMainTitleInfo(self.curDef)
    self.view:SetTransferSwitchBtn(GetVisualState())
    self.view.widgets.btnActiveSwitch:setSelected(GetVisualState())
  end
end

function TransferMainCtrl:RefreshTransferList()
  if self.transferDB then
    self.view:SetTransferInfoListNum(#self.transferDB)
  end
end

function TransferMainCtrl:TransferInfoItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  if not (idx and type(idx) == "number" and self.transferDB[idx]) or not self.transferDB[idx].id then
    return
  end
  self.curSelectId = self.transferDB[idx].id
  local idx = self:GetIdx(self.curSelectId)
  if 0 < idx and self.transferDB[idx] and self.transferDB[idx].def then
    self.curDef = self.transferDB[idx].def
    self:RefreshTransferRuleList()
    self:RefreshSelectInfo()
  end
end

function TransferMainCtrl:TransferItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local btn = item:getChild("btn")
  local icon = item:getChild("icon")
  local lblName = item:getChild("name")
  local i = idx + 1
  local def = self.transferDB[i].def
  item:setCustomData(i)
  DefMgr:filterStringDirect(self.transferDB[i].name)
  lblName:setText(self.transferDB[i].name)
  if LuaInterface:band(def.Status, 8) == 0 then
    icon:setURL("ui://ugc_transferEdit/icon_activation_n")
  else
    icon:setURL("ui://ugc_transferEdit/icon_activation_h")
  end
end

function TransferMainCtrl:SetInputTitle(obj, context)
  local text = self.view.widgets.ilbName:getText()
  text = DefMgr:filterString(text, false)
  self.view.widgets.ilbName:setText(text)
  if not self.curDef then
    return
  end
  if self.curDef.TransferName == text then
    return
  end
  TransferMgr:updateTransferCoreInfo(self.curDef.ID, text, self.curDef.TransferTip, self.curDef.ShowName)
  local idx = self:GetIdx(self.curSelectId)
  local childs = self.view.widgets.listTransferInfo:getChildren()
  if 0 < idx and idx <= #childs then
    local item = tolua.cast(childs[idx], "miniui.GButton")
    local lblName = item:getChild("name")
    lblName:setText(text)
  end
end

function TransferMainCtrl:InputTitleReturn(obj, context)
end

function TransferMainCtrl:InputTitleChange(obj, context)
end

function TransferMainCtrl:InputTitleLostFocus(obj, context)
  self:SetInputTitle(obj, context)
end

function TransferMainCtrl:SetInputTips(obj, context)
  local text = self.view.widgets.ilbTipsContent:getText()
  text = DefMgr:filterString(text, false)
  self.view.widgets.ilbTipsContent:setText(text)
  if self.curDef then
    TransferMgr:updateTransferCoreInfo(self.curDef.ID, self.curDef.TransferName, text, self.curDef.ShowName)
  end
end

function TransferMainCtrl:InputTipsContentReturn(obj, context)
end

function TransferMainCtrl:InputTipsContentChange(obj, context)
end

function TransferMainCtrl:InputTipsContentLostFocus(obj, context)
  self:SetInputTips(obj, context)
end

function TransferMainCtrl:RichTipsRollOver()
  GetInst("transferUIHelper"):AddTipsText(self.view.widgets.detail, self.view.widgets.rlbTips, GetS(21528), 40)
end

function TransferMainCtrl:RichTipsRollOut()
  GetInst("transferUIHelper"):DeleteTipsText(self.view.widgets.detail)
end

function TransferMainCtrl:RichActiveRollOver()
  GetInst("transferUIHelper"):AddTipsText(self.view.widgets.detail, self.view.widgets.rlbActive, GetS(21529), 68)
end

function TransferMainCtrl:RichActiveRollOut()
  GetInst("transferUIHelper"):DeleteTipsText(self.view.widgets.detail)
end

function TransferMainCtrl:RefreshTransferRuleList()
  local num = self.curDef:getConditionSize()
  self.view:SetTransferRuleListNum(num + 1)
end

function TransferMainCtrl:ItemTransferRuleRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setCustomData(idx)
  local num = self.curDef:getConditionSize()
  if idx >= num then
    return
  end
  local condition = self.curDef:getConditionStruct(idx)
  if not condition then
    return
  end
  local targetDef = TransferMgr:getTransferDef(condition.TransferID)
  if not targetDef then
    return
  end
  local lblName = item:getChild("lblName")
  lblName:setText(targetDef.TransferName)
  local btnRule = item:getChild("btnDetail")
  if btnRule.RuleClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btnRule, item.RuleClickHandle)
    item.RuleClickHandle = nil
  end
  btnRule.RuleClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(btnRule, UIEventType_Click, function(obj, context)
    if GetInst("MiniUIManager"):IsShown("TransferRuleAutoGen") then
      return
    end
    local customIdx = item:getCustomData()
    MiniLog(string.format(">>>> TransferRule idx:%d customIdx:%d", idx, customIdx))
    if customIdx and type(customIdx) == "number" then
      GetInst("MiniUIManager"):OpenUI("transferRule", "miniui/miniworld/ugc_transferEdit", "TransferRuleAutoGen", {
        def = self.curDef,
        idx = customIdx,
        callback = function()
          self:RefreshTransferRuleList()
        end
      })
    end
  end)
  if self.isOpenDetail then
    local controller = item:getController("passItem")
    if condition.PassItemID ~= 0 then
      controller:setSelectedIndex(1)
      local gloader = item:getChild("glPassIcon")
      if gloader then
        gloader = tolua.cast(gloader, "miniui.GLoader")
        MiniuiSetItemIcon(condition.PassItemID, gloader)
      end
    else
      controller:setSelectedIndex(0)
    end
    local controllerLimit = item:getController("limitItem")
    if condition.ForbidItemID ~= 0 then
      controllerLimit:setSelectedIndex(1)
      local gloader = item:getChild("glLimitIcon")
      if gloader then
        gloader = tolua.cast(gloader, "miniui.GLoader")
        MiniuiSetItemIcon(condition.ForbidItemID, gloader)
      end
    else
      controllerLimit:setSelectedIndex(0)
    end
    local controllerPrice = item:getController("priceItem")
    if condition.PassItemNum ~= 0 then
      controllerPrice:setSelectedIndex(0)
      local lblPrice = item:getChild("price")
      lblPrice:setText(tostring(condition.PassItemNum))
    else
      controllerPrice:setSelectedIndex(1)
    end
    local controllerActive = item:getController("activeStatus")
    if LuaInterface:band(targetDef.Status, 8) == 0 then
      controllerActive:setSelectedIndex(0)
    else
      controllerActive:setSelectedIndex(1)
    end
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
    local gloaders = {}
    for index = 1, 6 do
      local gloader = item:getChild("glTeam" .. index)
      table.insert(gloaders, tolua.cast(gloader, "miniui.GLoader"))
    end
    local lblNoTeamPass = item:getChild("lblNoTeamPass")
    if condition.TeamColor ~= 63 then
      local count = 0
      for p = 1, 6 do
        if LuaInterface:band(condition.TeamColor, teamConfig[p].b) == 0 then
          count = count + 1
          gloaders[count]:setVisible(true)
          gloaders[count]:setURL(string.format("ui://ugc_transferEdit/%s", teamConfig[p].tex))
        end
      end
      for q = count + 1, 6 do
        gloaders[q]:setVisible(false)
      end
      lblNoTeamPass:setVisible(false)
    else
      for j = 1, 6 do
        gloaders[j]:setVisible(false)
      end
      lblNoTeamPass:setVisible(true)
    end
  end
end

function TransferMainCtrl:ItemTransferRuleProvider(comp, idx)
  local num = self.curDef:getConditionSize()
  if self.isOpenDetail then
    if num == idx then
      return "ui://ugc_transferEdit/detailAddBtn"
    else
      return "ui://ugc_transferEdit/transferDetailBtn"
    end
  elseif num == idx then
    return "ui://ugc_transferEdit/briefAddBtn"
  else
    return "ui://ugc_transferEdit/transferBriefBtn"
  end
end

function TransferMainCtrl:ItemTransferRuleClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  local num = self.curDef:getConditionSize()
  if idx == num then
    local targetTransfers = {}
    for i = 1, #self.transferDB do
      local state = 1
      if self.transferDB[i].id == self.curDef.ID then
        state = 0
      else
        for j = 1, num do
          local condition = self.curDef:getConditionStruct(j - 1)
          if condition and self.transferDB[i].id == condition.TransferID then
            state = 0
            break
          else
            state = 1
          end
        end
      end
      if state == 1 then
        table.insert(targetTransfers, {
          def = self.transferDB[i].def,
          id = self.transferDB[i].id,
          name = self.transferDB[i].name
        })
      end
    end
    if GetInst("MiniUIManager"):IsShown("TransferSelectAutoGen") then
      return
    end
    GetInst("MiniUIManager"):OpenUI("transferSelect", "miniui/miniworld/ugc_transferEdit", "TransferSelectAutoGen", {
      name = "SelectTargetTransfer",
      transferData = targetTransfers,
      def = self.curDef,
      callback = function()
        self:RefreshTransferRuleList()
      end
    })
  end
end
