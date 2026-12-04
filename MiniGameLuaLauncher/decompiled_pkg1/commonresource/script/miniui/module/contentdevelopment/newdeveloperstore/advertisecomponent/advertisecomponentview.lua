local AdvertiseComponentView = Class("AdvertiseComponentView", ClassList.UIBaseView)

function AdvertiseComponentView:Create(param)
  return ClassList.AdvertiseComponentView.new(param)
end

function AdvertiseComponentView:Init(param)
  self.super:Init(param)
end

function AdvertiseComponentView:InitView()
  self.widgets.ctrl = self.root:getController("c1")
end

function AdvertiseComponentView:SetParam(Param)
  if 0 < #Param then
    if #Param >= GetInst("NewDeveloperStoreInterface"):GetAdLimit() then
      self.widgets.addButton:setVisible(false)
    else
      self.widgets.addButton:setVisible(true)
    end
    self.widgets.ctrl:setSelectedIndex(0)
    self.widgets.n0:setNumItems(#Param)
  else
    self.widgets.ctrl:setSelectedIndex(1)
    self.widgets.addButton:setVisible(true)
  end
end

function AdvertiseComponentView:ItemRenderer(comp, idx, obj, ads)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(ads.item_id)
  local item = tolua.cast(obj, "miniui.GComponent")
  local label = item:getChild("n4")
  local labelctrl = label:getController("c1")
  local upbtn = item:getChild("n5")
  local upbtnctrl = upbtn:getController("c1")
  local nametext = item:getChild("name")
  local seetext = item:getChild("seeNum")
  local icon = item:getChild("Icon")
  local num = item:getChild("num")
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(icon, ads.item_id)
  name = GetInst("NewDeveloperStoreInterface"):DealShowItemNmae(name)
  nametext:setText(name)
  num:setText("X" .. ads.item_num)
  seetext:setText(GetS(23093, ads.cost_num))
  if ads.open == 1 then
    labelctrl:setSelectedIndex(0)
    upbtnctrl:setSelectedIndex(0)
  else
    labelctrl:setSelectedIndex(1)
    upbtnctrl:setSelectedIndex(1)
  end
end
