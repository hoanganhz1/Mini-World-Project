local ResourceShopKindSelectCtrl = Class("ResourceShopKindSelectCtrl", ClassList.UIBaseCtrl)

function ResourceShopKindSelectCtrl:Create(param)
  return ClassList.ResourceShopKindSelectCtrl.new(param)
end

function ResourceShopKindSelectCtrl:Init()
  self.define.kindType = {model = 1, plugin = 2}
  self.define.kinds = {
    {
      kind = self.define.kindType.model,
      pic = "icon_form_resource",
      nameId = 4709,
      width = 58,
      height = 67
    },
    {
      kind = self.define.kindType.plugin,
      pic = "icon_form_pluginpack",
      nameId = 4058,
      width = 80,
      height = 80
    }
  }
  self.define.startX = 200
  self.define.space = 160
  self.define.curKind = 1
end

function ResourceShopKindSelectCtrl:Start()
end

function ResourceShopKindSelectCtrl:Refresh()
end

function ResourceShopKindSelectCtrl:Show()
end

function ResourceShopKindSelectCtrl:Reset()
end

function ResourceShopKindSelectCtrl:ClosedClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ResourceShopKindSelectCtrl:KindBtnClicked()
  local kind = this:GetClientID()
  self.define.curKind = kind
  self.view:UpdateBtns(kind)
end

function ResourceShopKindSelectCtrl:ConfirmClicked()
  if self.define.curKind == self.define.kindType.model then
    local mineCtrl = GetInst("UIManager"):GetCtrl("ResourceShopMine")
    if mineCtrl then
      mineCtrl:AddItem()
    end
  elseif self.define.curKind == self.define.kindType.plugin then
    GetInst("UIManager"):Open("ResourceShopPluginSelect")
  end
  GetInst("UIManager"):Close(self.define.uiName)
end
