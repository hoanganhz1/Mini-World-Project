local StoreFromCommentView = Class("StoreFromCommentView", ClassList.UIBaseView)

function StoreFromCommentView:Create(param)
  return ClassList.StoreFromCommentView.new(param)
end

function StoreFromCommentView:Init(param)
  self.super:Init(param)
end

function StoreFromCommentView:InitView()
  self.addbuttontext = self.widgets.storesAddButton:getChild("name")
end

function StoreFromCommentView:LabelRenderer(obj, Group)
  local name = obj:getChild("name")
  name:setText(Group.GroupName)
end

function StoreFromCommentView:StoreItemRenderer(obj, storeItem)
  local label = obj:getChild("label")
  local Icon = obj:getChild("Icon")
  local num = obj:getChild("num")
  local description = obj:getChild("Description")
  local name = obj:getChild("name")
  local Moneycrl = obj:getController("Moneytype")
  local styletype = obj:getController("styletype")
  local labelCtrl = label:getController("c1")
  local mony1 = obj:getChild("Money1")
  local mony1crl = mony1:getController("c1")
  local mony1num = mony1:getChild("n0")
  local mony2 = obj:getChild("Money2")
  local mony2num = mony2:getChild("n0")
  local mony2crl = mony2:getController("c1")
  local Discount = obj:getChild("Discount")
  local Discountctrl = Discount:getController("c1")
  local Discountnum = Discount:getChild("num")
  if storeItem.CostType == g_DeveloperConfig.Developer.CurrencyType.MiniPointAndMiniCoin then
    Moneycrl:setSelectedIndex(0)
    mony2crl:setSelectedIndex(1)
    mony1crl:setSelectedIndex(0)
    mony2num:setText(tostring(storeItem.MiniPoint))
  else
    Moneycrl:setSelectedIndex(1)
    mony1crl:setSelectedIndex(self:CostTypeToIndex(storeItem.CostType))
  end
  if storeItem.Tag == g_DeveloperConfig.Developer.CurrencyType.Discount then
    styletype:setSelectedIndex(0)
    Discountctrl:setSelectedIndex(self:CostTypeToIndex(storeItem.CostType))
    Discountnum:setText(tostring(storeItem.DiscountCostNum))
  else
    styletype:setSelectedIndex(1)
  end
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(Icon, storeItem.ItemID)
  labelCtrl:setSelectedIndex(storeItem.Tag - 1)
  name:setText(storeItem.Name)
  description:setText(GenerateUBBStr(storeItem.Desc))
  mony1num:setText(tostring(storeItem.CostNum))
end

function StoreFromCommentView:CostTypeToIndex(CurrencyType)
  local index = 0
  if CurrencyType == g_DeveloperConfig.Developer.CurrencyType.Money then
    index = 2
  elseif CurrencyType == g_DeveloperConfig.Developer.CurrencyType.Coin then
    index = 0
  elseif CurrencyType == g_DeveloperConfig.Developer.CurrencyType.MiniPoint then
    index = 1
  end
  return index
end
