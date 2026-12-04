local ItemTypeSelectCtrl = ClassEx("ItemTypeSelectCtrl", ClassList.UIBaseCtrl)

function ItemTypeSelectCtrl:Create(param)
  return ClassList.ItemTypeSelectCtrl.new(param)
end

function ItemTypeSelectCtrl:Init(param)
  self.super:Init(param)
  self.define.TypeBtnConfig = {
    {
      ItemId = 10100,
      TipStringId = 4480,
      Icon = "ui://c_miniwork/icon_form_mess"
    },
    {
      ItemId = 10101,
      TipStringId = 4481,
      Icon = "ui://c_miniwork/icon_form_tool"
    },
    {
      ItemId = 10102,
      TipStringId = 4485,
      Icon = "ui://c_miniwork/icon_form_bow"
    },
    {
      ItemId = 10103,
      TipStringId = 4486,
      Icon = "ui://c_miniwork/icon_form_missile"
    },
    {
      ItemId = 10104,
      TipStringId = 4488,
      Icon = "ui://c_miniwork/icon_form_gun"
    },
    {
      ItemId = 10110,
      TipStringId = 4489,
      Icon = "ui://c_miniwork/icon_form_food"
    },
    {
      ItemId = 10111,
      TipStringId = 21754,
      Icon = "ui://c_miniwork/icon_form_package"
    },
    {
      ItemId = 10114,
      TipStringId = 3013,
      Icon = "ui://c_miniwork/icon_form_equipment"
    }
  }
end

function ItemTypeSelectCtrl:Start()
  self.super:Start()
end

function ItemTypeSelectCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.okBtn, UIEventType_Click, function(obj, context)
      self:OKBtnOnClick()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.box, "GList.itemRenderer", function(comp, idx, obj)
      self.view:UpdateItem(idx + 1, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.box, UIEventType_ClickItem, function(obj, context)
      local index = self.view.box:getSelectedIndex() + 1
      self:TypeBtnOnClick(index)
    end)
  end
end

function ItemTypeSelectCtrl:Reset()
  self.super:Reset()
end

function ItemTypeSelectCtrl:OnRemove()
end

function ItemTypeSelectCtrl:FGUIHandleEvent(eventName)
end

function ItemTypeSelectCtrl:Refresh()
  self.view.box:setNumItems(#self.define.TypeBtnConfig)
end

function ItemTypeSelectCtrl:CloseBtnClicked()
  self:OnClose(0)
  GetInst("MiniUIManager"):CloseUI("ItemTypeSelectAutoGen")
end

function ItemTypeSelectCtrl:TypeBtnOnClick(index)
  UpdateTipsFrame(GetS(self.define.TypeBtnConfig[index].TipStringId), 0)
end

function ItemTypeSelectCtrl:OKBtnOnClick()
  local index = self.view.box:getSelectedIndex() + 1
  if 0 < index then
    local node = self.define.TypeBtnConfig[index]
    local ItemId = node.ItemId
    self:OnClose(ItemId)
    GetInst("MiniUIManager"):CloseUI("ItemTypeSelectAutoGen")
  end
end

function ItemTypeSelectCtrl:OnClose(ItemId)
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    incomingParam.OnClose(ItemId)
  end
end
