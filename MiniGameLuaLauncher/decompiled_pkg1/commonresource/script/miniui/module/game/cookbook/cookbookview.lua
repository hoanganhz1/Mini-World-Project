local CookbookView = Class("CookbookView", ClassList.UIBaseView)

function CookbookView:Create(param)
  return ClassList.CookbookView.new(param)
end

function CookbookView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(501)
end

function CookbookView:InitView()
  self.widgets.form = self.root:getChild("from")
  self.ctrls = {}
  self.ctrls.tabctrl = self.widgets.form:getController("tabctrl")
  self.widgets.composition = self.root:getChildByPath("from.rightinfo.composition")
  self.ctrls.compositionsizecotrl = self.widgets.composition:getController("sizecotrl")
  self.widgets.rightinfo = self.root:getChildByPath("from.rightinfo")
  self.ctrls.compositionshowctrl = self.widgets.rightinfo:getController("showctrl")
end

function CookbookView:GetFoodList()
  return self.widgets.fromFoodN5
end

function CookbookView:SetCompositionNum(num)
  if 0 < num and num < 5 then
    self.widgets.composition:setVisible(true)
    self.ctrls.compositionsizecotrl:setSelectedIndex(num - 1)
  else
    self.widgets.composition:setVisible(false)
  end
end

function CookbookView:SetCompositionShow(isshow)
  if isshow then
    self.ctrls.compositionshowctrl:setSelectedIndex(0)
  else
    self.ctrls.compositionshowctrl:setSelectedIndex(1)
  end
end

function CookbookView:SetTabIndex(index)
  self.ctrls.tabctrl:setSelectedIndex(index)
  self.widgets.fromToptab:setSelectedIndex(index)
  self.widgets.fromToptab:scrollToView(index)
end

function CookbookView:SetTipShow(isshow, num, line, index)
end

function CookbookView:GetItemTex(Itemid)
  if Itemid then
    local tex = MiniuiGetModelIconParams(Itemid)
    tex = tex or MiniuiGetItemIconTexture(Itemid)
    return tex
  end
  return nil
end

function CookbookView:SetCookbookItem(cookbookInfo, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local maskControl = item:getController("massk")
  if cookbookInfo then
    local tex = self:GetItemTex(cookbookInfo.itemid)
    item:setCustomData(cookbookInfo.id)
    icon:setTexture(tex)
    if cookbookInfo.isUnlock then
      maskControl:setSelectedIndex(0)
    else
      maskControl:setSelectedIndex(1)
    end
  else
    icon:setTexture(nil)
    maskControl:setSelectedIndex(0)
    item:setCustomData("")
  end
end

function CookbookView:SetRightCookbookInfo(cookbookinfo, iteminfo)
  self:SetCompositionShow(true)
  local icon = self.widgets.fromRightinfoInfoicon:getChild("icon")
  local tex = self:GetItemTex(cookbookinfo.itemid)
  icon:setTexture(tex)
  self.widgets.fromRightinfoName:setText(iteminfo.name)
  self.widgets.fromRightinfoInfo:setText(iteminfo.showText)
  self.widgets.fromRightinfoAttribute:setText(iteminfo.attributeStr)
  if iteminfo.attributeStr == "" then
    self.widgets.fromRightinfoAtitle:setVisible(false)
  else
    self.widgets.fromRightinfoAtitle:setVisible(true)
  end
  local num = 0
  local Compositions = {
    self.widgets.fromRightinfoCompositionItem1,
    self.widgets.fromRightinfoCompositionItem2,
    self.widgets.fromRightinfoCompositionItem3,
    self.widgets.fromRightinfoCompositionItem4
  }
  local maskControl = self.widgets.fromRightinfoInfoicon:getController("massk")
  if cookbookinfo.isUnlock then
    maskControl:setSelectedIndex(0)
  else
    maskControl:setSelectedIndex(1)
  end
  for key, value in pairs(cookbookinfo.materials) do
    if 0 < key and 0 < value then
      num = num + 1
      if num <= #Compositions then
        local item = Compositions[num]
        local icon = item:getChild("m1_icon")
        local text = item:getChild("text_count")
        local tex = self:GetItemTex(key)
        icon:setTexture(tex)
        text:setText(tostring(value))
        local iconMaskControl = item:getController("mask")
        if cookbookinfo.isUnlock then
          iconMaskControl:setSelectedIndex(0)
          Compositions[num]:setCustomData(key)
        else
          iconMaskControl:setSelectedIndex(1)
          Compositions[num]:setCustomData(0)
        end
      else
        num = num - 1
      end
    end
  end
  self:SetCompositionNum(num)
end

function CookbookView:SetRightFoodInfo(iteminfo)
  self:SetCompositionShow(true)
  local icon = self.widgets.fromRightinfoInfoicon:getChild("icon")
  local maskControl = self.widgets.fromRightinfoInfoicon:getController("massk")
  maskControl:setSelectedIndex(0)
  local tex = self:GetItemTex(iteminfo.id)
  icon:setTexture(tex)
  self.widgets.fromRightinfoName:setText(iteminfo.name)
  self.widgets.fromRightinfoInfo:setText(iteminfo.showText)
  self.widgets.fromRightinfoAttribute:setText(iteminfo.attributeStr)
  if iteminfo.attributeStr == "" then
    self.widgets.fromRightinfoAtitle:setVisible(false)
  else
    self.widgets.fromRightinfoAtitle:setVisible(true)
  end
  self:SetCompositionNum(0)
end

function CookbookView:SetFoodItem(foodinfo, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local name = item:getChild("name")
  if foodinfo then
    item:setCustomData(foodinfo.id)
    local tex = self:GetItemTex(foodinfo.id)
    icon:setTexture(tex)
    name:setText(foodinfo.name)
  else
    icon:setTexture(nil)
    name:setText("")
    item:setCustomData("")
  end
end

function CookbookView:TipListItem(iteminfo, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  if iteminfo then
    local tex = self:GetItemTex(iteminfo.id)
    icon:setTexture(tex)
  else
    icon:setTexture(nil)
  end
end

return CookbookView
