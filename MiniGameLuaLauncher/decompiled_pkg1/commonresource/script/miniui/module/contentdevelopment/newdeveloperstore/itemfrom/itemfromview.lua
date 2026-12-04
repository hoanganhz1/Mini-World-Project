local ItemFromView = Class("ItemFromView", ClassList.UIBaseView)

function ItemFromView:Create(param)
  return ClassList.ItemFromView.new(param)
end

function ItemFromView:Init(param)
  self.super:Init(param)
end

function ItemFromView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2001)
end

function ItemFromView:SetParam(itemId)
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(self.widgets.icon, itemId)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(itemId)
  desc = GenerateUBBStr(desc)
  name = GetInst("NewDeveloperStoreInterface"):DealShowItemNmae(name)
  self.widgets.desc:setText(desc)
  self.widgets.name:setText(name)
end
