local AdvertiseSetFromView = Class("AdvertiseSetFromView", ClassList.UIBaseView)

function AdvertiseSetFromView:Create(param)
  return ClassList.AdvertiseSetFromView.new(param)
end

function AdvertiseSetFromView:Init(param)
  self.super:Init(param)
  self.currentitemId = 0
end

function AdvertiseSetFromView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2000)
  self.widgets.priceNum = self.root:getChildByPath("n3.priceNum.n1")
  self.widgets.priceNum = tolua.cast(self.widgets.priceNum, "miniui.GTextInput")
  self.widgets.priceNum:setKeyboardType(8192)
  self.widgets.priceNumLeftButton = self.root:getChildByPath("n3.priceNum.leftbutton")
  self.widgets.priceNumRightButton = self.root:getChildByPath("n3.priceNum.rightbutton")
  self.widgets.itemnum = self.root:getChildByPath("n3.itemnum.n1")
  self.widgets.itemnum = tolua.cast(self.widgets.itemnum, "miniui.GTextInput")
  self.widgets.itemnum:setKeyboardType(8192)
  self.widgets.itemnumLeftButton = self.root:getChildByPath("n3.itemnum.leftbutton")
  self.widgets.itemnumRightButton = self.root:getChildByPath("n3.itemnum.rightbutton")
  self.widgets.name = self.root:getChildByPath("n3.Item.Itemname")
  self.widgets.desc = self.root:getChildByPath("n3.Item.Description")
  self.widgets.Ico = self.widgets.n3ItemAddButton:getChild("icon")
  self.widgets.IcoCtr = self.widgets.n3ItemAddButton:getController("c1")
  self.widgets.submitText = self.widgets.n3N5:getChild("title")
  self.widgets.submitText:setText(GetS(23080))
  self.widgets.Ctr = self.root:getChild("n3"):getController("c1")
end

function AdvertiseSetFromView:SetParam(para)
  if para then
    self.widgets.IcoCtr:setSelectedIndex(1)
    self:SetItem(para.item_id)
    self.widgets.itemnum:setText(tostring(para.item_num))
    self.widgets.priceNum:setText(para.cost_num .. "")
    if para.open == 1 then
      self.widgets.n3UpLoadSwitch:setSelected(true)
    else
      self.widgets.n3UpLoadSwitch:setSelected(false)
    end
    self.widgets.Ctr:setSelectedIndex(1)
  else
    self.widgets.Ctr:setSelectedIndex(0)
    self.widgets.IcoCtr:setSelectedIndex(0)
    self.widgets.n3UpLoadSwitch:setSelected(true)
    self.widgets.priceNum:setText("5")
    self.widgets.n3N5:setGrayed(true)
    self.widgets.n3N5:setTouchable(false)
  end
end

function AdvertiseSetFromView:SetItem(ItemId)
  self.currentitemId = ItemId
  self.widgets.IcoCtr:setSelectedIndex(1)
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(self.widgets.Ico, ItemId)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(ItemId)
  desc = GenerateUBBStr(desc)
  self.widgets.name:setText(name)
  if not desc or desc == "" then
    local txt = "#c646464" .. GetS(23184) .. "#n"
    self.widgets.desc:setText(GenerateUBBStr(txt))
  else
    self.widgets.desc:setText(GenerateUBBStr(desc))
  end
  if self.widgets.n3N5:isGrayed() then
    self.widgets.n3N5:setGrayed(false)
    self.widgets.n3N5:setTouchable(true)
  end
end

function AdvertiseSetFromView:GetPara()
  local itemnum = tonumber(self.widgets.itemnum:getText())
  local cost_num = tonumber(self.widgets.priceNum:getText())
  local open = 2
  if self.widgets.n3UpLoadSwitch:isSelected() then
    open = 1
  end
  return itemnum, cost_num, open, self.currentitemId
end
