local CookbookCtrl = Class("CookbookCtrl", ClassList.UIBaseCtrl)

function CookbookCtrl:Create(param)
  return ClassList.CookbookCtrl.new(param)
end

function CookbookCtrl:Init(param)
  self.super:Init(param)
  self.define.tabs = {cookbook = 0, food = 1}
end

function CookbookCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self:Rigevent()
end

function CookbookCtrl:Refresh()
  self.super:Refresh()
  self.view.widgets.fromToptab:setNumItems(2)
  self:setSelectTab(0)
  self.view:SetCompositionShow(false)
end

function CookbookCtrl:Reset()
  self.super:Reset()
end

function CookbookCtrl:Remove()
  self.super:Reset()
end

function CookbookCtrl:Rigevent()
  local Compositions = {
    self.view.widgets.fromRightinfoCompositionItem1,
    self.view.widgets.fromRightinfoCompositionItem2,
    self.view.widgets.fromRightinfoCompositionItem3,
    self.view.widgets.fromRightinfoCompositionItem4
  }
  for key, value in ipairs(Compositions) do
    GetInst("MiniUIEventDispatcher"):addEventListener(value, UIEventType_RollOver, function(obj, context)
      if obj then
        local id = obj:getCustomData()
        self:RollOver(id)
      end
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(value, UIEventType_RollOut, function(obj, context)
      self:RollOut()
    end)
  end
end

function CookbookCtrl:FGUIHandleEvent(eventName)
end

function CookbookCtrl:FromGp_HeadBtn_closeClick(obj, context)
  RoleAttrFrameCloseBtn_OnClick()
end

function CookbookCtrl:Btn_maskClick(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromRightinfoCompositionItem1Click(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromRightinfoCompositionItem2Click(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromRightinfoCompositionItem3Click(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromRightinfoCompositionItem4Click(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromRightinfoCompositionItem5Click(obj, context)
  self:RemoveTip()
end

function CookbookCtrl:FromToptabClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  self:setSelectTab(index)
  self:RemoveTip()
end

function CookbookCtrl:FromToptabItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local title = item:getChild("title")
  if idx == 0 then
    title:setText(GetS(9403006))
  elseif idx == 1 then
    title:setText(GetS(9403007))
  end
end

function CookbookCtrl:FromCookbookClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  local cookbookitem = self.model:GetCookBookByindex(index + 1)
  if cookbookitem then
    local iteminfo = self.model:GetItemInfo(cookbookitem.itemid)
    if iteminfo then
      tablist:setSelectedIndex(index)
      tablist:scrollToView(index)
      self.view:SetRightCookbookInfo(cookbookitem, iteminfo)
      return
    end
  end
  self.view:SetCompositionShow(false)
end

function CookbookCtrl:FromCookbookItemRenderer(comp, idx, obj)
  local cookbookitem = self.model:GetCookBookByindex(idx + 1)
  self.view:SetCookbookItem(cookbookitem, comp, idx, obj)
end

function CookbookCtrl:FromFoodTipListClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  local iteminfo = self.model:GetFoodItemInfo(self.currentgroupid, index + 1)
  self.view:SetRightFoodInfo(iteminfo)
  self.view:SetTipShow(false)
end

function CookbookCtrl:FromFoodTipListItemRenderer(comp, idx, obj)
  local iteminfo = self.model:GetFoodItemInfo(self.currentgroupid, idx + 1)
  self.view:TipListItem(iteminfo, comp, idx, obj)
end

function CookbookCtrl:FromFoodItemRenderer(comp, idx, obj)
  local line = comp:getCustomData()
  local fooditem = self.model:GetFoodGroupInfoByindex(line * 5 + idx + 1)
  self.view:SetFoodItem(fooditem, comp, idx, obj)
end

function CookbookCtrl:FromFoodListClickItem(obj, context)
  local itemNode = tolua.cast(context:getData(), "miniui.GObject")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(itemNode)
  local groupid = itemNode:getCustomData()
  local line = tablist:getCustomData()
  if type(groupid) == "number" then
    local num = self.model:GetFoodGroupNum(groupid)
    self.currentgroupid = groupid
    self:setFoodTip(num, line, index)
    tablist:setSelectedIndex(index)
  end
end

function CookbookCtrl:setCookBook()
  self.model:InitCookBookData()
  local num = self.model:GetCookBookNum()
  self.view.widgets.fromCookbook:setNumItems(num)
end

function CookbookCtrl:setFood()
  self.model:InitFoodData()
  local num = self.model:GetFoodNum()
  self:setFoodNum(num)
end

function CookbookCtrl:setSelectTab(tabindex)
  self.view:SetTabIndex(tabindex)
  if tabindex == self.define.tabs.cookbook then
    self:setCookBook()
  elseif tabindex == self.define.tabs.food then
    self:setFood()
  end
end

function CookbookCtrl:RollOver(id)
  self.TimeRecipeId = GetInst("MiniUIScheduler"):regGloabel(function()
    if 0 < id then
      local param = {
        id = id,
        index = 0,
        isOutSideCall = false,
        mousePx = 0,
        mousePy = 0
      }
      if not GetClientInfo():isPC() then
        param.isOutSideCall = true
      end
      SetNewTips(param)
    end
  end, 0.5, 0)
end

function CookbookCtrl:RollOut()
  if not self.isAltKeyDown then
    HideMTipsInfo()
  end
  if GetInst("MiniUIManager"):IsShown("newItemTipsFrameAutoGen") and not GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame").altKeyDown then
    GetInst("MiniUIManager"):GetCtrl("newItemTipsFrame"):onClose()
  end
  if self.TimeRecipeId then
    GetInst("MiniUIScheduler"):unreg(self.TimeRecipeId)
    self.TimeRecipeId = nil
  end
end

function CookbookCtrl:clearList(list)
  local count = list:getNumItems()
  for i = 1, count do
    local item = list:getChildAt(0)
    if item then
      list:removeChildAt(0)
    end
  end
end

function CookbookCtrl:setFoodNum(num)
  local foodlist = self.view:GetFoodList()
  self:clearList(foodlist)
  local listcont = math.floor(num / 5)
  local lastcont = num % 5
  local count = listcont
  local needsetLast = false
  if 0 < lastcont then
    count = count + 1
    needsetLast = true
  end
  for i = 1, count do
    local obj = foodlist:getFromPool(self.model:GetFoodItemUrl())
    local list = obj:getChild("list")
    list:setCustomData(i - 1)
    GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_ClickItem, function(obj, context)
      self:FromFoodListClickItem(obj, context)
    end)
    GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
      self:FromFoodItemRenderer(comp, idx, obj)
    end)
    foodlist:addChildAt(obj, i - 1)
    if i < count then
      list:setNumItems(5)
    elseif needsetLast then
      list:setNumItems(lastcont)
    else
      list:setNumItems(5)
    end
  end
end

function CookbookCtrl:Btn_emptyClick()
  self:RemoveTip()
end

function CookbookCtrl:setFoodTip(num, line, index)
  self:RemoveTip()
  self.foodline = line
  local foodlist = self.view:GetFoodList()
  local obj = foodlist:getFromPool(self.model:GetTipUrl())
  local list = obj:getChild("list")
  local back = obj:getChild("bg_BackGround")
  local arr = obj:getChild("n0")
  local topctrl = obj:getController("topctrl")
  local numctrltrl = obj:getController("topctrl")
  GetInst("MiniUIEventDispatcher"):addEventListener(list, UIEventType_ClickItem, function(obj, context)
    self:FromFoodTipListClickItem(obj, context)
  end)
  GetInst("MiniUIComponents"):setCallback(list, "GList.itemRenderer", function(comp, idx, obj)
    self:FromFoodTipListItemRenderer(comp, idx, obj)
    if idx + 1 == 1 then
      local iteminfo = self.model:GetFoodItemInfo(self.currentgroupid, 1)
      if iteminfo then
        obj:setSelected(true)
        self.view:SetRightFoodInfo(iteminfo)
        self.view:SetTipShow(false)
      end
    end
  end)
  if num <= 7 then
    obj:setHeight(117)
    list:setHeight(102)
    back:setHeight(102)
    list:setWidth(667)
  elseif 7 < num and num <= 14 then
    obj:setHeight(197)
    list:setHeight(183)
    back:setHeight(183)
    list:setWidth(667)
  else
    obj:setHeight(280)
    list:setHeight(267)
    back:setHeight(267)
    list:setWidth(667)
  end
  foodlist:addChildAt(obj, line + 1)
  list:setNumItems(num)
  topctrl:setSelectedIndex(index)
end

function CookbookCtrl:RemoveTip()
  if self.foodline and self.foodline >= 0 then
    local foodlist = self.view:GetFoodList()
    local numChildren = foodlist:numChildren()
    if numChildren > self.foodline then
      local obj = foodlist:getChildAt(self.foodline)
      if obj then
        local list = obj:getChild("list")
        list:setSelectedIndex(-1)
      end
    end
    if numChildren > self.foodline + 1 then
      local tip = foodlist:getChildAt(self.foodline + 1)
      if tip then
        foodlist:removeChildAt(self.foodline + 1)
      end
    end
    self.foodline = -1
  end
end

return CookbookCtrl
