local StoveFrameView = Class("StoveFrameView", ClassList.UIBaseView)

function StoveFrameView:Create(param)
  return ClassList.StoveFrameView.new(param)
end

function StoveFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(501)
end

function StoveFrameView:InitView()
  self.widgets.subFurnaceBtn = self.widgets.furnace:getChild("furnacesub")
  self.widgets.duration = self.widgets.potItem:getChild("duration_bar")
  self.widgets.makingctrl = self.widgets.potItem:getController("make")
  self.widgets.heatmakingctrl = self.widgets.furnace:getController("makeing")
  self.widgets.heatduration = self.widgets.furnace:getChild("duration_bar")
end

function StoveFrameView:SetView(blockdef)
  self.widgets.leftfurnaceTitle:setText(GetS(2111))
  self.widgets.craftTitle:setText(GetS(1231))
end

function StoveFrameView:GetItemTex(Itemid)
  if Itemid then
    local tex = MiniuiGetModelIconParams(Itemid)
    tex = tex or MiniuiGetItemIconTexture(Itemid)
    return tex
  end
  return nil
end

function StoveFrameView:SetCraftListItem(groupid, iteminfo, items, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  item:setCustomData(groupid)
  local icon = item:getChild("icon")
  local maskControl = item:getController("maskctrl")
  local tex = self:GetItemTex(groupid)
  if iteminfo or groupid ~= nil then
    icon:setTexture(tex)
  else
    icon:setTexture(nil)
  end
  if items.enough > 0 then
    maskControl:setSelectedIndex(0)
  else
    maskControl:setSelectedIndex(1)
  end
end

function StoveFrameView:SetTipInfoAndShow(visble, num, index, line)
  if visble then
    self.widgets.lineposctrl:setSelectedIndex(line + 1)
    self.widgets.arrCtrl:setSelectedIndex(index)
    if 4 < num then
      self.widgets.tipnumctrl:setSelectedIndex(1)
    else
      self.widgets.tipnumctrl:setSelectedIndex(0)
    end
    self.widgets.craftTipList:setNumItems(num)
  else
    self.widgets.lineposctrl:setSelectedIndex(0)
  end
end

function StoveFrameView:SetTipItemInfo(iteminfo, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local maskCtrl = item:getController("mask")
  local isBanCtrl = item:getController("ban")
  if iteminfo then
    item:setCustomData(iteminfo.crafid)
    local tex = self:GetItemTex(iteminfo.itemid)
    icon:setTexture(tex)
    if not iteminfo.isUnlock then
      maskCtrl:setSelectedIndex(2)
    elseif iteminfo.enough > 0 then
      maskCtrl:setSelectedIndex(0)
    else
      maskCtrl:setSelectedIndex(1)
    end
  else
    isBanCtrl:setSelectedIndex(0)
    icon:setTexture(nil)
  end
  isBanCtrl:setSelectedIndex(0)
end

function StoveFrameView:SetUpListItem(iteminfo, comp, idx, obj, noshowCount)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local durbar = item:getChild("duration_bar")
  local ban = item:getChild("icon_ban")
  local num = item:getChild("num_text")
  local makeCtrl = item:getController("make")
  local maskControl = item:getController("maskControl")
  local isActivateCtrl = item:getController("isActivate")
  local isBanCtrl = item:getController("isBan")
  if iteminfo then
    item:setCustomData(iteminfo.itemid)
    local tex = self:GetItemTex(iteminfo.itemid)
    icon:setTexture(tex)
    durbar:setVisible(false)
    num:setVisible(true)
    if noshowCount then
      local str = tostring(iteminfo.num)
      num:setText(str)
    elseif iteminfo.enough == 1 then
      local str = GenerateUBBStr("#c01C210" .. iteminfo.num .. "#n/" .. iteminfo.count)
      num:setText(str)
    elseif iteminfo.enough == 0 then
      local str = GenerateUBBStr("#c01C210" .. iteminfo.num .. "#n/" .. iteminfo.count)
      num:setText(str)
    else
      local str = GenerateUBBStr("#cf02011" .. iteminfo.num .. "#n/" .. iteminfo.count)
      num:setText(str)
    end
    ban:setVisible(false)
  else
    icon:setTexture(nil)
    durbar:setVisible(false)
    num:setVisible(false)
    ban:setVisible(false)
    item:setCustomData(nil)
  end
  makeCtrl:setSelectedIndex(0)
  maskControl:setSelectedIndex(0)
  isActivateCtrl:setSelectedIndex(0)
  isBanCtrl:setSelectedIndex(0)
end

function StoveFrameView:FurnaceListItemRenderer(iteminfo, comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  local num = item:getChild("num_text")
  local durbar = item:getChild("duration_bar")
  local ban = item:getChild("icon_ban")
  if iteminfo then
    item:setCustomData(iteminfo.gridindex)
    local tex = self:GetItemTex(iteminfo.itemId)
    icon:setTexture(tex)
    local str = "" .. iteminfo.count
    num:setVisible(true)
    num:setText(str)
    local itemdef = DefMgr:getItemDef(iteminfo.itemId)
    if itemdef then
      local text = item:getChild("text")
      text:setText(itemdef.Name)
    end
    durbar:setVisible(false)
    ban:setVisible(false)
  else
    item:setCustomData(nil)
    icon:setTexture(nil)
    num:setVisible(false)
    durbar:setVisible(false)
    ban:setVisible(false)
  end
end

function StoveFrameView:SetFurnaceVisible(isShow)
  if isShow then
    self.widgets.c1:setSelectedIndex(1)
  else
    self.widgets.c1:setSelectedIndex(0)
  end
end

function StoveFrameView:FurnaceSubVisible(isShow)
  local ctrl = self.widgets.furnace:getController("subctrl")
  if isShow then
    ctrl:setSelectedIndex(1)
  else
    ctrl:setSelectedIndex(0)
  end
end

function StoveFrameView:SetFurnaceItemInfo(iteminfo)
  local icon = self.widgets.furnace:getChild("icon")
  local num = self.widgets.furnace:getChild("text_count")
  local addctrl = self.widgets.furnace:getController("addctrl")
  if iteminfo and next(iteminfo) ~= nil then
    local tex = self:GetItemTex(iteminfo.itemid)
    icon:setTexture(tex)
    local str = "" .. iteminfo.count
    num:setText(str)
    num:setVisible(true)
    addctrl:setSelectedIndex(0)
  else
    num:setVisible(false)
    icon:setTexture(nil)
    num:setText("")
    addctrl:setSelectedIndex(1)
  end
end

function StoveFrameView:SetMakeItem(iteminfo)
  local item = self.widgets.potItem
  local icon = item:getChild("icon")
  local text = item:getChild("text")
  local durbar = item:getChild("duration_bar")
  local ban = item:getChild("icon_ban")
  if iteminfo and next(iteminfo) ~= nil then
    local tex = self:GetItemTex(iteminfo.itemid)
    icon:setTexture(tex)
    if iteminfo.enough then
      text:setVisible(false)
      text:setText("")
      durbar:setVisible(false)
    else
      text:setVisible(true)
      text:setText(tostring(iteminfo.count))
    end
    icon:setGrayed(false)
    ban:setVisible(false)
  else
    text:setText("")
    icon:setTexture(nil)
    icon:setGrayed(false)
  end
  local makeCtrl = item:getController("make")
  local maskControl = item:getController("maskControl")
  local isActivateCtrl = item:getController("isActivate")
  local isBanCtrl = item:getController("isBan")
  makeCtrl:setSelectedIndex(0)
  maskControl:setSelectedIndex(0)
  isActivateCtrl:setSelectedIndex(0)
  isBanCtrl:setSelectedIndex(0)
end

function StoveFrameView:SetHeatProcess(process)
  if 0 < process then
    self.widgets.heatduration:setVisible(true)
    self.widgets.heatduration:setMax(100)
    self.widgets.heatduration:setMin(0)
    self.widgets.heatmakingctrl:setSelectedIndex(1)
    self.widgets.heatduration:setValue(process)
  else
    self.widgets.heatduration:setVisible(false)
    self.widgets.heatmakingctrl:setSelectedIndex(0)
  end
end

function StoveFrameView:SetStoveCreatNum(num)
  self.widgets.numInputtext:setText(num)
end

function StoveFrameView:GetStoveCreatNum()
  return tonumber(self.widgets.numInputtext:getText())
end

function StoveFrameView:SetProcessVisible(visible)
  self.widgets.duration:setVisible(visible)
  if visible then
    self.widgets.duration:setMax(100)
    self.widgets.duration:setMin(0)
    self.widgets.makingctrl:setSelectedIndex(1)
  else
    self.widgets.makingctrl:setSelectedIndex(0)
  end
end

function StoveFrameView:SetProcess(process)
  self.widgets.duration:setValue(process)
end

function StoveFrameView:SetCreateButtonType(isEnable)
  self.widgets.btn_Creat:setGrayed(not isEnable)
  self.widgets.btn_Creat:setTouchable(isEnable)
end

function StoveFrameView:SetCreateButtonType(isEnable)
end

function StoveFrameView:GetCraftlist()
  return self.widgets.craftList
end
