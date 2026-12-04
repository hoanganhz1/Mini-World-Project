local main_weaponCtrl = Class("main_weaponCtrl", ClassList.UIBaseCtrl)

function main_weaponCtrl:handler(obj, method)
  return function(...)
    return method(obj, ...)
  end
end

function main_weaponCtrl:Create(param)
  return ClassList.main_weaponCtrl.new(param)
end

function main_weaponCtrl:Init(param)
  self.super:Init(param)
  self.define.tabType = {
    none = 0,
    weaponSkinLib = 1,
    ownedWeaponSkinLib = 2,
    empowerWeaponSkinLib = 3
  }
  self.define.weapon = {
    weaponTypes = {
      {
        index = 1,
        weaponType = 2,
        nameID = 4576,
        icon = "icon_custom_gun_s.png",
        howTipsID = 120310
      },
      {
        index = 2,
        weaponType = 3,
        nameID = 4578,
        icon = "icon_custom_gun_hm.png",
        howTipsID = 120310
      },
      {
        index = 3,
        weaponType = 4,
        nameID = 4577,
        icon = "icon_custom_gun_sn.png",
        howTipsID = 120310
      },
      {
        index = 4,
        weaponType = 1,
        nameID = 4575,
        icon = "icon_custom_pistol.png",
        howTipsID = 120310
      },
      {
        index = 5,
        weaponType = 5,
        nameID = 120233,
        icon = "icon_custom_knife.png",
        howTipsID = 120311
      },
      {
        index = 6,
        weaponType = 6,
        nameID = 120284,
        icon = "icon_custom_gun_ld.png",
        howTipsID = 120312
      },
      {
        index = 7,
        weaponType = 7,
        nameID = 120285,
        icon = "icon_custom_gun_ft.png",
        howTipsID = 120312
      },
      {
        index = 8,
        weaponType = 8,
        nameID = 120286,
        icon = "icon_custom_gun_tc.png",
        howTipsID = 120319
      }
    },
    listHeight = 275
  }
  self.define.weaponCellBg = {
    "img_icon_custom",
    "img_icon_custom_zs",
    "img_icon_custom_hs",
    "img_icon_custom_cs"
  }
  self.define.useWeaponSuccess = 615
  self.define.cancelUseWeapon = 614
  self.t_weaponTypeList = {}
  self.selectOwnWeaponType = 1
end

function main_weaponCtrl:Start()
  self.super:Start()
  self.view:InitView()
  self.model:OrganizeOwnedWeaponInfo()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.weaponAvater, UIEventType_TouchBegin, function(obj, context)
    if self.modelviewTouchBegin then
      self:modelviewTouchBegin(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.weaponAvater, UIEventType_TouchMove, function(obj, context)
    if self.modelviewTouchMove then
      self:modelviewTouchMove(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.weaponAvater, UIEventType_TouchEnd, function(obj, context)
    if self.modelviewTouchEnd then
      self:modelviewTouchEnd()
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.maskbtn, UIEventType_TouchBegin, function(obj, context)
    if self.MaskbtnClick then
      self:MaskbtnClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.ownWeaponList, UIEventType_Scroll, function(obj, context)
    local num = obj:getNumItems()
    if 1 < num then
      local scroll = obj:getScrollPane()
      local size = scroll:getContentSize()
      local y = scroll:getScrollingPosY()
      local nums = self.view.widgets.ownWeaponList:getNumItems()
      local scollY = size.height
      if size.height - y == scroll:getViewSize().height then
        self:SetWeaponTypeTabSel(nums)
      else
        for i = nums, 1, -1 do
          local itemObj = self.view.widgets.ownWeaponList:getChildAt(i - 1)
          scollY = scollY - itemObj:getHeight()
          if y >= scollY - itemObj:getHeight() / 2 then
            self:SetWeaponTypeTabSel(i)
            break
          end
        end
      end
    end
  end)
end

function main_weaponCtrl:Refresh()
  self.super:Refresh()
  self.model:OrganizeOwnedWeaponInfo()
  self:ChangeTab()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:WeaponRotateBtnUpdate()
  end, nil, nil, nil, false)
end

function main_weaponCtrl:Reset()
  self.super:Reset()
  self.view:DetachWeaponModle()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function main_weaponCtrl:ChangeTab(tab)
  tab = tab or self.model:GetIncomingParam().tabType
  if tab == self.define.tabType.ownedWeaponSkinLib then
    self:RefreshWeaponTypeList()
    self.view.root:getController("c1"):setSelectedIndex(0)
  else
    self:RefreshWeaponStrengthenList()
    self.view.root:getController("c1"):setSelectedIndex(1)
    standReportEvent("22", "SHOP_GUN_STRENG_SHOP", "-", "view")
  end
end

function main_weaponCtrl:RemoveListener(btn)
  local keydata = btn:getCustomData() or nil
  if keydata then
    GetInst("MiniUIEventDispatcher"):removeEventListener(btn, keydata.eventKey)
  end
end

function main_weaponCtrl:RefreshWeaponTypeList()
  local defs = self.model:GetOwnerWeaponSkinTypeDefsByIndex() or {}
  if 0 < #defs then
    self.view.root:getController("ownTips"):setSelectedIndex(1)
  else
    self.view.root:getController("ownTips"):setSelectedIndex(0)
  end
  self.view.widgets.ownWeaponList:setNumItems(#defs)
  self.view.widgets.weaponTypeTabList:setNumItems(#defs)
end

function main_weaponCtrl:WeaponTypeTabListItemRenderer(comp, index, obj)
  index = index + 1
  local defs = self.model:GetOwnerWeaponSkinTypeDefsByIndex()
  self.view:WeaponTypeTabListItemRenderer(obj, index, defs[index], self.selectOwnWeaponType)
end

function main_weaponCtrl:WeaponTypeTabListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.weaponTypeTabList
  local gird_index = TabList:getChildIndex(item)
  self.view.widgets.ownWeaponList:scrollToView(gird_index)
  self.selectOwnWeaponType = gird_index + 1
  self.view:WeaponTypeTabListClickItem(obj, context)
end

function main_weaponCtrl:OwnWeaponListItemRenderer(comp, index, obj)
  index = index + 1
  local weaponDefs = self.model:GetOwnerWeaponSkinTypeDefsByIndex()
  local weaponDate = weaponDefs[index] or {}
  local weaponType = weaponDate[1].EffectType
  local item = tolua.cast(obj, "miniui.GComponent")
  local weaponList = item:getChild("weaponList")
  local btn_help = item:getChild("btn_help")
  local tips = item:getChild("tips")
  self.t_weaponTypeList[weaponType] = weaponList
  GetInst("MiniUIComponents"):setCallback(weaponList, "GList.itemRenderer", function(comp, idx, obj)
    if self.WeaponListItemRenderer then
      self:WeaponListItemRenderer(comp, idx, obj, weaponType)
    end
  end)
  self:SetWeaponTypeListHeight(weaponType)
  weaponList:setNumItems(#weaponDate)
  self:RemoveListener(btn_help)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(btn_help, UIEventType_Click, function(obj, context)
    self:Btn_helpWeaponTypeClick(tips)
  end)
  btn_help:setCustomData({
    eventKey = tonumber(key)
  })
  local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local proficiencyInfo = skinProficiency[weaponType] or {value = 0, tag = 0}
  local curTag = proficiencyInfo and proficiencyInfo.tag or 0
  local maxValue = self.model:GetWeaponSkinCurProficiency(weaponType, proficiencyInfo.tag)
  proficiencyInfo.maxValue = maxValue
  self.view:OwnWeaponListItemRenderer(obj, weaponType, proficiencyInfo)
end

function main_weaponCtrl:WeaponListItemRenderer(comp, index, obj, weaponType)
  index = index + 1
  local weaponDefs = self.model:GetOwnerWeaponSkinTypeDefs()
  local weaponDate = weaponDefs[weaponType] or {}
  if not weaponDate or next(weaponDate) == nil then
    return
  end
  local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local curTag = skinProficiency[weaponType] and skinProficiency[weaponType].tag or 0
  self.view:WeaponListItemRenderer(obj, weaponDate[index], curTag)
  local item = tolua.cast(obj, "miniui.GComponent")
  local cancelBtn = item:getChild("cancelBtn")
  local UseBtn = item:getChild("UseBtn")
  local detailbtn = item:getChild("detailbtn")
  self:RemoveListener(cancelBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(cancelBtn, UIEventType_Click, function(obj, context)
    self:WeaponUseBtnClicked(2, index, weaponType)
  end)
  cancelBtn:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(UseBtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(UseBtn, UIEventType_Click, function(obj, context)
    self:WeaponUseBtnClicked(1, index, weaponType)
  end)
  UseBtn:setCustomData({
    eventKey = tonumber(key)
  })
  self:RemoveListener(detailbtn)
  local key = GetInst("MiniUIEventDispatcher"):addEventListener(detailbtn, UIEventType_Click, function(obj, context)
    GetInst("MiniUIManager"):AddPackage({
      "miniui/miniworld/common",
      "miniui/miniworld/common_comp",
      "miniui/miniworld/c_shop"
    })
    GetInst("MiniUIManager"):OpenUI("weaponSkinDetail", "miniui/miniworld/weaponskinDetail", "weaponSkinDetailAutoGen", {
      weaponDef = weaponDate[index]
    })
  end)
  detailbtn:setCustomData({
    eventKey = tonumber(key)
  })
end

function main_weaponCtrl:SetWeaponTypeListHeight(weaponType)
  local list = self.t_weaponTypeList[weaponType]
  local weaponDefs = self.model:GetOwnerWeaponSkinTypeDefs()
  local weaponDate = weaponDefs[weaponType] or {}
  local len = #weaponDate
  local num = math.ceil(len / 5)
  list:setHeight(self.define.weapon.listHeight * num)
end

function main_weaponCtrl:Btn_helpWeaponTypeClick(item)
  item:setVisible(not item:isVisible())
  self.view.widgets.maskbtn:setVisible(item:isVisible())
end

function main_weaponCtrl:WeaponUseBtnClicked(useType, weaponIndex, curWeaponType)
  local weaponDefs = self.model:GetOwnerWeaponSkinTypeDefs()
  local curWeaponDef = weaponDefs[curWeaponType]
  if curWeaponDef and next(curWeaponDef) ~= nil then
    self:UseWeapon(useType, curWeaponDef[weaponIndex], curWeaponType)
  end
end

function main_weaponCtrl:UseWeapon(useType, curWeaponDef, weaponType)
  if curWeaponDef then
    local function call_back()
      if useType == 2 then
        ShowGameTipsWithoutFilter(GetS(self.define.cancelUseWeapon))
      elseif useType == 1 then
        ShowGameTipsWithoutFilter(GetS(self.define.useWeaponSuccess, curWeaponDef.Name))
      end
      self.model:OrganizeOwnedWeaponInfo()
      local weaponDefs = self.model:GetOwnerWeaponSkinTypeDefs()
      local weaponDate = weaponDefs[weaponType] or {}
      self.t_weaponTypeList[weaponType]:setNumItems(#weaponDate)
    end
    
    GetInst("ShopService"):ReqUseWeaponSkin(useType, curWeaponDef.SkinID, curWeaponDef.EffectType, call_back)
  end
end

function main_weaponCtrl:SetWeaponTypeTabSel(index)
  local item = self.view.widgets.weaponTypeTabList:getChildAt(index - 1)
  self.selectOwnWeaponType = index
  local items = self.view.widgets.weaponTypeTabList:getChildren()
  for j, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    if j == index then
      obj:getController("c1"):setSelectedIndex(1)
    else
      obj:getController("c1"):setSelectedIndex(0)
    end
  end
end

function main_weaponCtrl:HideOwnWeaponListTip()
  local nums = self.view.widgets.ownWeaponList:getNumItems()
  for i = 1, nums do
    local itemObj = self.view.widgets.ownWeaponList:getChildAt(i - 1)
    local tips = itemObj:getChild("tips")
    tips:setVisible(false)
  end
end

function main_weaponCtrl:MaskbtnClick(obj, context)
  self:HideOwnWeaponListTip()
  self.view.widgets.maskbtn:setVisible(false)
end

function main_weaponCtrl:TipsMaskbtnClick(obj, context)
  self.view.widgets.tips:setVisible(not self.view.widgets.tips:isVisible())
end

local start_angle = 0
local start_pos = {x = 0, y = 0}
local isMoveing = false

function main_weaponCtrl:modelviewTouchBegin(obj, context)
  start_pos = context:getInput():getPosition()
  context:captureTouch()
  local viewUI = self.view:GetActorView()
  start_angle = viewUI:getRotateAngle(0)
  isMoveing = true
end

function main_weaponCtrl:modelviewTouchMove(obj, context)
  local cur_pos = context:getInput():getPosition()
  local viewUI = self.view:GetActorView()
  local deltaX = cur_pos.x - start_pos.x
  local cur_angle = start_angle - deltaX
  viewUI:setRotateAngle(cur_angle)
end

function main_weaponCtrl:modelviewTouchEnd(obj, context)
  isMoveing = false
end

function main_weaponCtrl:WeaponRotateBtnUpdate()
  if isMoveing then
    return
  end
  local viewUI = self.view:GetActorView()
  viewUI:setRotateAngle(viewUI:getRotateAngle(0) - 1)
end

function main_weaponCtrl:RefreshWeaponStrengthenList()
  local skins = self.model:GetOwnerWeaponSkinDefs()
  self.view.widgets.ironWeaponList:setNumItems(#skins)
  self.propertyItemSelect = 1
  if self.view.widgets.ironWeaponList:getNumItems() > 0 then
    if not self.skindata then
      self.skindata = skins[1]
      self.view:RefreshWeaponStrengthenListSelect(1)
    end
    self.view:RefreshWeaponStrengthenView(self.skindata)
  else
    self.view.root:getController("strengthen"):setSelectedIndex(0)
    self.view.root:getController("buttonPos"):setSelectedIndex(2)
  end
  self.view.root:getController("c_pos"):setSelectedIndex(self.propertyItemSelect - 1)
  self.view:RefreshPropertyListSelect(self.propertyItemSelect, self.skindata)
  self.view:RefreshStrengthenBtnShow(self.skindata, self.propertyItemSelect)
  self.view:RefreshWeaponStrengthenCostView(self.propertyItemSelect, self.skindata)
end

function main_weaponCtrl:IronWeaponListItemRenderer(comp, index, obj)
  index = index + 1
  local skins = self.model:GetOwnerWeaponSkinDefs()
  self.view:IronWeaponListItemRenderer(obj, index, skins[index])
end

function main_weaponCtrl:IronWeaponListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.ironWeaponList
  local index = TabList:getChildIndex(item)
  self.propertyItemSelect = 1
  local skins = self.model:GetOwnerWeaponSkinDefs()
  self.view:IronWeaponListClickItem(obj, context)
  self.skindata = skins[index + 1]
  self.view:RefreshWeaponStrengthenView(self.skindata)
  self.view.root:getController("c_pos"):setSelectedIndex(self.propertyItemSelect - 1)
  self.view:RefreshPropertyListSelect(self.propertyItemSelect, self.skindata)
  self.view:RefreshWeaponStrengthenCostView(self.propertyItemSelect, self.skindata)
  self.view:RefreshWeaponStrengthenListSelect(index + 1)
  self.view:RefreshStrengthenBtnShow(self.skindata, self.propertyItemSelect)
end

function main_weaponCtrl:PropertyList1ClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.propertyList1
  local index = TabList:getChildIndex(item)
  self.propertyItemSelect = index + 1
  self.view:RefreshPropertyListSelect(self.propertyItemSelect, self.skindata)
  self.view.root:getController("c_pos"):setSelectedIndex(self.propertyItemSelect - 1)
  self.view:RefreshStrengthenBtnShow(self.skindata, self.propertyItemSelect)
  self.view:RefreshWeaponStrengthenCostView(self.propertyItemSelect, self.skindata)
end

function main_weaponCtrl:PropertyList2ClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.view.widgets.propertyList2
  local index = TabList:getChildIndex(item)
  self.propertyItemSelect = index + 1
  self.view:RefreshPropertyListSelect(self.propertyItemSelect, self.skindata)
  self.view.root:getController("c_pos"):setSelectedIndex(self.propertyItemSelect - 1)
  self.view:RefreshStrengthenBtnShow(self.skindata, self.propertyItemSelect)
  self.view:RefreshWeaponStrengthenCostView(self.propertyItemSelect, self.skindata)
end

function main_weaponCtrl:PropertyList1ItemRenderer(comp, index, obj)
  index = index + 1
  self.view:PropertyList1ItemRenderer(obj, index, self.skindata)
end

function main_weaponCtrl:PropertyList2ItemRenderer(comp, index, obj)
  index = index + 1
  self.view:PropertyList2ItemRenderer(obj, index, self.skindata)
end

function main_weaponCtrl:Btn_helpClick(obj, context)
  self.view.widgets.tips:setVisible(not self.view.widgets.tips:isVisible())
  standReportEvent("22", "SHOP_GUN_STRENG_SHOP", "ProbabilityButton", "click")
end

function main_weaponCtrl:Btn_saveClick(obj, context)
  if not self.skindata then
    return
  end
  local weapon_type = self.skindata.EffectType
  local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local curTag = skinProficiency[weapon_type] and skinProficiency[weapon_type].tag or 0
  local trough = self.propertyItemSelect
  local weapon_id = self.skindata.SkinID
  standReportEvent("22", "SHOP_GUN_STRENG_SHOP", "RetainButton", "click", {standby1 = weapon_id, standby2 = curTag})
  if curTag < trough then
    ShowGameTipsWithoutFilter(string.format(GetS(120298), trough))
    return
  end
  WeaponSkin_HelperModule:ReqWeaponSaveWeaponAttr(trough, weapon_id, function()
    if not GetInst("MiniUIManager"):IsShown("main_weapon") then
      return
    end
    self.view:RefreshWashListView(self.skindata)
    local skins = self.model:GetOwnerWeaponSkinDefs()
    self.view.widgets.ironWeaponList:setNumItems(#skins)
    self.view:RefreshStrengthenBtnShow(self.skindata, self.propertyItemSelect)
  end)
end

function main_weaponCtrl:Btn_strengthen1Click(obj, context)
  if not self.skindata then
    return
  end
  self.view.widgets.btn_strengthen1:setTouchable(false)
  threadpool:delay(0.8, function()
    self.view.widgets.btn_strengthen1:setTouchable(true)
  end)
  local weaponDef = self.skindata
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  local trough = self.propertyItemSelect
  local conf = GetWeaponStrengthenCost(self.propertyItemSelect, self.skindata)
  local num = 0
  if conf then
    num = conf.wash_cost_num
  end
  
  local function strengthenFunc()
    local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
    local weapon_type = self.skindata.EffectType
    local weapon_id = self.skindata.SkinID
    local curTag = skinProficiency[weapon_type] and skinProficiency[weapon_type].tag or 0
    standReportEvent("22", "SHOP_GUN_STRENG_SHOP", "StrengButton", "click", {
      standby1 = weapon_id,
      standby2 = curTag,
      standby3 = num
    })
    if curTag < trough then
      ShowGameTipsWithoutFilter(string.format(GetS(120298), trough))
      return
    end
    WeaponSkin_HelperModule:ReqWeaponSkinWashAttr(weapon_type, trough, weapon_id, function()
      if not GetInst("MiniUIManager"):IsShown("main_weapon") then
        return
      end
      self.view:ShowWashingEffect(self.skindata, trough, function()
        if not GetInst("MiniUIManager"):IsShown("main_weapon") then
          return
        end
        self.view:RefreshWashListView(weaponDef)
        local skins = self.model:GetOwnerWeaponSkinDefs()
        self.view.widgets.ironWeaponList:setNumItems(#skins)
        self.view:RefreshStrengthenBtnShow(weaponDef, self.propertyItemSelect)
      end)
    end)
  end
  
  if conf then
    local costNum = 0
    local stringId = 41013
    if conf.wash_cost_id == 10000 then
      costNum = AccountManager:getAccountData():getMiniBean()
      stringId = 41013
    else
      costNum = AccountManager:getAccountData():getMiniCoin()
      stringId = 456
    end
    if costNum < conf.wash_cost_num then
      ShowGameTipsWithoutFilter(GetS(stringId))
      return
    end
  end
  if skinWashingInfo and skinWashingInfo.washing and skinWashingInfo.washing[self.skindata.SkinID] and skinWashingInfo.washing[self.skindata.SkinID][trough] then
    if skinWashingInfo.washing[self.skindata.SkinID][trough].quality >= 3 then
      MessageBoxFrame2:Open(2, GetS(120313), GetS(120314), function(btn)
        if btn == "right" then
          strengthenFunc()
        else
        end
      end)
    else
      strengthenFunc()
    end
  else
    strengthenFunc()
  end
end
