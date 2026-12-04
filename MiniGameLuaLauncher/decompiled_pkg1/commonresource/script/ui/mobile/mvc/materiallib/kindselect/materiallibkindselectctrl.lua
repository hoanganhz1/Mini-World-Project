local MaterialLibKindSelectCtrl = Class("MaterialLibKindSelectCtrl", ClassList.UIBaseCtrl)

function MaterialLibKindSelectCtrl:Create(param)
  return ClassList.MaterialLibKindSelectCtrl.new(param)
end

function MaterialLibKindSelectCtrl:Init()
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

function MaterialLibKindSelectCtrl:Start()
end

function MaterialLibKindSelectCtrl:Refresh()
end

function MaterialLibKindSelectCtrl:Show()
end

function MaterialLibKindSelectCtrl:Reset()
end

function MaterialLibKindSelectCtrl:ClosedClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function MaterialLibKindSelectCtrl:KindBtnClicked()
  local kind = this:GetClientID()
  self.define.curKind = kind
  self.view:UpdateBtns(kind)
end

function MaterialLibKindSelectCtrl:ConfirmClicked()
  if self.define.curKind == self.define.kindType.model then
    local mineCtrl = GetInst("UIManager"):GetCtrl("MaterialLibMine")
    if mineCtrl then
      mineCtrl:AddItem()
    end
  elseif self.define.curKind == self.define.kindType.plugin then
    GetInst("UIManager"):Open("MaterialLibPluginSelect")
  end
  GetInst("UIManager"):Close(self.define.uiName)
end
