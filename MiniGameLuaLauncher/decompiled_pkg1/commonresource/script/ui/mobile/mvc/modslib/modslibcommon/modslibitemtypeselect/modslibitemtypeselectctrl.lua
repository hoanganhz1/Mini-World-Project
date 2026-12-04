local ModsLibItemTypeSelectCtrl = Class("ModsLibItemTypeSelectCtrl", ClassList.UIBaseCtrl)

function ModsLibItemTypeSelectCtrl:Create(param)
  return ClassList.ModsLibItemTypeSelectCtrl.new(param)
end

function ModsLibItemTypeSelectCtrl:Init(param)
  self.define.maxTypeBtnCount = 10
  self.define.TypeBtnConfig = {
    {
      ItemId = 10100,
      TipStringId = 4480,
      Icon = "icon_form_mess.png"
    },
    {
      ItemId = 10101,
      TipStringId = 4481,
      Icon = "icon_form_tool.png"
    },
    {
      ItemId = 10102,
      TipStringId = 4485,
      Icon = "icon_form_bow.png"
    },
    {
      ItemId = 10103,
      TipStringId = 4486,
      Icon = "icon_form_missile.png"
    },
    {
      ItemId = 10104,
      TipStringId = 4488,
      Icon = "icon_form_gun.png"
    },
    {
      ItemId = 10110,
      TipStringId = 4489,
      Icon = "icon_form_food.png"
    },
    {
      ItemId = 10111,
      TipStringId = 21754,
      Icon = "icon_form_package.png"
    },
    {
      ItemId = 10114,
      TipStringId = 3013,
      Icon = "icon_form_equipment.png"
    }
  }
end

function ModsLibItemTypeSelectCtrl:Start()
end

function ModsLibItemTypeSelectCtrl:Refresh()
  self.model:SetByKey("curIndex", 0)
  self.view:Layout()
  self.view:UpdateCheckedState(0)
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if ctrl and ctrl.ShowMask then
    ctrl:ShowMask(true, 0)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if ctrl and ctrl.ShowOldUIMask then
    ctrl:ShowOldUIMask(true)
  end
end

function ModsLibItemTypeSelectCtrl:CloseBtnOnClick()
  self.model:SetByKey("curIndex", 0)
  GetInst("UIManager"):Close(self.define.uiName)
  self:OnClose(0)
end

function ModsLibItemTypeSelectCtrl:TypeBtnOnClick()
  local index = this:GetClientID()
  self.model:SetByKey("curIndex", index)
  self.view:UpdateCheckedState(index)
  UpdateTipsFrame(GetS(self.define.TypeBtnConfig[index].TipStringId), 0)
end

function ModsLibItemTypeSelectCtrl:OkBtnOnClick()
  local index = self.model:GetByKey("curIndex")
  if 0 < index then
    local node = self.define.TypeBtnConfig[index]
    local ItemId = node.ItemId
    GetInst("UIManager"):Close(self.define.uiName)
    self:OnClose(ItemId)
  end
end

function ModsLibItemTypeSelectCtrl:OnClose(ItemId)
  local incomingParam = self.model:GetIncomingParam()
  local ctrl = GetInst("MiniUIManager"):GetCtrl("SceneEditorResourceMainFrame")
  if ctrl and ctrl.ShowMask then
    ctrl:ShowMask(false)
  end
  local ctrl = GetInst("MiniUIManager"):GetCtrl("ResourceBagMain")
  if ctrl and ctrl.ShowOldUIMask then
    ctrl:ShowOldUIMask(false)
  end
  if incomingParam and incomingParam.OnClose then
    incomingParam.OnClose(ItemId)
  end
end
