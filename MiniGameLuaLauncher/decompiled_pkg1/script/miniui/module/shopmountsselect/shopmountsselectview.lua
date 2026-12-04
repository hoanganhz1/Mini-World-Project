local shopMountsSelectView = Class("shopMountsSelectView", ClassList.UIBaseView)

function shopMountsSelectView:Create(param)
  return ClassList.shopMountsSelectView.new(param)
end

function shopMountsSelectView:Init(param)
  self.super:Init(param)
  local fream_select = self.root:getChild("fream_select")
  self.fream_sort = fream_select:getChild("fream_sort")
  self.bg_selectNum = self.fream_sort:getChild("bg_selectNum")
  self.bg_selectTime = self.fream_sort:getChild("bg_selectTime")
  self.txt_selectNum = self.fream_sort:getChild("txt_selectNum")
  self.txt_selectTime = self.fream_sort:getChild("txt_selectTime")
  self.titleTxt = self.root:getChildByPath("fream_select.titleTxt")
  self.txt_sort = self.root:getChildByPath("fream_select.btn_showSort.txt_sort")
  self.titleTxt:setText(GetS(70744))
  self.txt_sort:setText(GetS(70745))
  self.txt_selectNum:setText(GetS(70745))
  self.txt_selectTime:setText(GetS(70746))
  self.ProgressLength = 101
end

function shopMountsSelectView:showFream()
  local fream_select = self.root:getChild("fream_select")
  local rootWidth = self.root:getViewWidth()
  local selectWidth = fream_select:getViewWidth()
  GTween:to(rootWidth, rootWidth - selectWidth, 0.3):setTarget(fream_select, X_TweenPropType):setRepeat(0)
end

function shopMountsSelectView:showFreamSort()
  self.fream_sort:setVisible(not self.fream_sort:isVisible())
end

function shopMountsSelectView:changeSelectState(isByNum)
  self.bg_selectNum:setVisible(isByNum)
  self.bg_selectTime:setVisible(not isByNum)
  if isByNum then
    self.txt_sort:setText(GetS(70745))
    self.txt_selectNum:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    self.txt_selectTime:setColor({
      r = 111,
      g = 146,
      b = 188
    })
  else
    self.txt_sort:setText(GetS(70746))
    self.txt_selectNum:setColor({
      r = 111,
      g = 146,
      b = 188
    })
    self.txt_selectTime:setColor({
      r = 255,
      g = 255,
      b = 255
    })
  end
end

function shopMountsSelectView:MountsListItemRenderer(obj, idx, horseId, selectIndex)
  local item = tolua.cast(obj, "miniui.GButton")
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 0 or level
  local icon = item:getChild("icon")
  local sel_icon = item:getChild("sel_icon")
  local txt_name = item:getChild("txt_name")
  local txt_progresss = item:getChild("txt_progresss")
  local img_progress = item:getChild("img_progress")
  local img_progressBg = item:getChild("n25")
  if idx == selectIndex then
    sel_icon:setVisible(true)
  else
    sel_icon:setVisible(false)
  end
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
  local monsterDef = MonsterCsv:get(horseId + level + 1)
  if storeHorseDef ~= nil and monsterDef ~= nil then
    icon:setIcon("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
    txt_name:setText(monsterDef.Name)
    local needNum = storeHorseDef.UnlockNum
    local ItemID = storeHorseDef.UnlockItemID
    local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(ItemID)
    if needNum < hasNum then
      hasNum = needNum
    end
    txt_progresss:setText(hasNum .. "/" .. needNum)
    txt_progresss:setColor({
      r = 255,
      g = 255,
      b = 255
    })
    img_progress:setSize(self.ProgressLength * (hasNum / needNum), 29)
    img_progress:setVisible(true)
    img_progressBg:setVisible(true)
  else
    storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
    local monsterDef = MonsterCsv:get(horseId + level)
    if storeHorseDef ~= nil and monsterDef ~= nil then
      icon:setIcon("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
      txt_name:setText(monsterDef.Name)
      txt_progresss:setText(GetS(8008))
      txt_progresss:setColor({
        r = 126,
        g = 169,
        b = 111
      })
      img_progress:setVisible(false)
      img_progressBg:setVisible(false)
    end
  end
end

function shopMountsSelectView:MountsListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local mountsList = self.widgets.fream_selectMountsList
  local gird_index = mountsList:getChildIndex(item) + 1
  local itemname = mountsList:getSelectedIndex()
  local grid_index = tonumber(itemname)
  local items = mountsList:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    local selIcon = obj:getChild("sel_icon")
    if gird_index == i then
      selIcon:setVisible(true)
    else
      selIcon:setVisible(false)
    end
  end
end
