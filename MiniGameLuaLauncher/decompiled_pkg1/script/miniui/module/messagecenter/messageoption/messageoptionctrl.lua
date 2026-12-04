local MessageOptionCtrl = Class("MessageOptionCtrl", ClassList.UIBaseCtrl)

function MessageOptionCtrl:Create(param)
  return ClassList.MessageOptionCtrl.new(param)
end

function MessageOptionCtrl:Init(param)
  self.super:Init(param)
  self.define.pageType = {SYS_MSG = 3, INTER_MSG = 4}
  self.define.itemHeight = 128
end

function MessageOptionCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:InitContent()
end

function MessageOptionCtrl:Refresh()
  self.super:Refresh()
  self:InitContent()
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_SETUP_2", "-", "view")
end

function MessageOptionCtrl:Reset()
  self.super:Reset()
end

function MessageOptionCtrl:FGUIHandleEvent(eventName)
end

function MessageOptionCtrl:CloseBtnClick()
  GetInst("MiniUIManager"):CloseUI("MessageOptionAutoGen")
end

function MessageOptionCtrl:InitContent()
  local data = self.model:GetCfgStaticData()
  self.view:InitContent(data)
end

function MessageOptionCtrl:ContentItemRenderer(comp, idx, obj, type)
  local luaIdx = idx + 1
  local itemData, length = self.model:GetTypeStaticDataByIndex(type, luaIdx)
  if not itemData then
    return
  end
  self:ContentItemSwitchEvent(luaIdx, obj, itemData, type)
  self.view:ContentItemRenderer(luaIdx, obj, itemData, length)
end

function MessageOptionCtrl:ContentItemSwitchEvent(idx, sender, itemData, type)
  sender = tolua.cast(sender, "miniui.GComponent")
  local pushSwitch = sender:getChild("pushSwitch")
  local redTipSwitch = sender:getChild("redTipSwitch")
  local redGroup = sender:getChild("redGroup")
  if itemData.switch[1] then
    self:RigisterClickEvent(pushSwitch, function()
      if GetInst("MessageCenterDataMgr"):GetItemValue(itemData.switch[1].id, itemData.switch[1].pos) == 1 then
        MessageBox(28, GetS(9310019), function(btn)
          if btn == "left" then
            self:ItemSwitchClick(pushSwitch, itemData.switch[1], type, function(bVisible)
              redGroup:setVisible(bVisible)
            end)
          elseif btn == "right" then
          end
        end)
      else
        self:ItemSwitchClick(pushSwitch, itemData.switch[1], type, function(bVisible)
          redGroup:setVisible(bVisible)
        end)
      end
    end)
  end
  if itemData.switch[2] then
    self:RigisterClickEvent(redTipSwitch, function()
      self:ItemSwitchClick(redTipSwitch, itemData.switch[2], type)
    end)
  end
end

function MessageOptionCtrl:ItemSwitchClick(sender, switchData, type, call)
  local reverseValue = GetInst("MessageCenterDataMgr"):ReverseItemValue(switchData.id, switchData.pos)
  self.view:SetContentSwitch(sender, reverseValue, call)
  GetInst("MessageCenterDataMgr"):SaveOptionServer()
  local standby1 = GetInst("MessageCenterDataMgr"):GetTabTitle(type)
  local standby2 = GetInst("MessageCenterDataMgr"):GetTabTitle(switchData.id)
  GetInst("MessageCenterDataMgr"):ReportEvent("MAIL_SETUP_2", "SwitchButton", "click", {
    standby1 = standby1,
    standby2 = standby2,
    standby3 = switchData.pos,
    button_state = reverseValue
  })
end
