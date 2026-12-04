local main_weaponView = Class("main_weaponView", ClassList.UIBaseView)

function main_weaponView:Create(param)
  return ClassList.main_weaponView.new(param)
end

function main_weaponView:Init(param)
  self.super:Init(param)
  self.define.weaponView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      0,
      400
    },
    actorRotateAngle = 155,
    actorScale = 1,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360,
    actorScale1 = 1.6,
    actorPosition1 = {
      0,
      -30,
      0
    },
    actorRotateAngle1 = -25,
    actorScale2 = 2.6
  }
  self.define.defaultModelItemID = {
    [1] = 15000,
    [2] = 15005,
    [3] = 15004,
    [4] = 15002,
    [5] = 12005,
    [6] = 11015,
    [7] = 11005,
    [8] = 11024
  }
end

function main_weaponView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2599)
  self.widgets.tips:setVisible(false)
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/img_bg_weapon.png")
  if ns_business_config and ns_business_config.weapon_base and ns_business_config.weapon_base[1] then
    local rates = string.split(ns_business_config.weapon_base[1].quality_rate, "|")
    for i = 1, 4 do
      self.widgets["tipsCount" .. i]:setText(tostring(rates[i]) .. "%")
    end
  end
  self.widgets.maskbtn:setVisible(false)
  self:HideWashingEffect()
  self.effectAnis = {
    {
      self.widgets.aniputong,
      1
    },
    {
      self.widgets.anilanse,
      1.2
    },
    {
      self.widgets.anizise,
      1.2
    },
    {
      self.widgets.anichuanshuo,
      1.2
    }
  }
end

function main_weaponView:WeaponTypeTabListItemRenderer(obj, index, defs, selIndex)
  local item = tolua.cast(obj, "miniui.GComponent")
  local aPartName = item:getChild("Name")
  local aPartIcon = item:getChild("Icon")
  local aPartType
  local i = 0
  for key, value in pairs(self.define.weapon.weaponTypes) do
    if defs[1].EffectType == value.weaponType then
      aPartType = value
      i = key
      break
    end
  end
  aPartName:setText(GetS(aPartType.nameID))
  if index == selIndex then
    item:getController("c1"):setSelectedIndex(1)
  end
  if 1 <= i and i <= 8 then
    item:getController("c2"):setSelectedIndex(i - 1)
  else
    item:getController("c2"):setSelectedIndex(0)
  end
end

function main_weaponView:WeaponTypeTabListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.widgets.weaponTypeTabList
  local gird_index = TabList:getChildIndex(item) + 1
  local items = TabList:getChildren()
  for i, v in ipairs(items or {}) do
    local obj = tolua.cast(v, "miniui.GButton")
    if gird_index == i then
      obj:getController("c1"):setSelectedIndex(1)
    else
      obj:getController("c1"):setSelectedIndex(0)
    end
  end
end

function main_weaponView:OwnWeaponListItemRenderer(obj, weaponType, weaponInfo)
  local item = tolua.cast(obj, "miniui.GComponent")
  local aPartName = item:getChild("weaponTypeName")
  local aPartLevel = item:getChild("weaponProgressLevel")
  local aPartProgress = item:getChild("weaponProgress")
  local aPartprogressText = item:getChild("progressText")
  local tips = item:getChild("tips")
  local aPartType
  for key, value in pairs(self.define.weapon.weaponTypes) do
    if weaponType == value.weaponType then
      aPartType = value
      break
    end
  end
  aPartName:setText(GetS(aPartType.nameID))
  if weaponInfo.maxValue > 0 then
    aPartprogressText:setText(string.format("%d/%d", weaponInfo.value, weaponInfo.maxValue))
    aPartProgress:setValue(weaponInfo.value / weaponInfo.maxValue * 100)
  else
    aPartprogressText:setText(string.format("Max"))
    aPartProgress:setValue(100)
  end
  aPartLevel:setText(string.format("\231\134\159\231\187\131\229\186\166Lv%d", weaponInfo.tag))
  item:getController("c1"):setSelectedIndex(weaponInfo.tag)
  local text_why = tips:getChild("text_why")
  text_why:setText(GetS(aPartType.howTipsID))
end

function main_weaponView:WeaponListItemRenderer(obj, weaponDef, curTag)
  local item = tolua.cast(obj, "miniui.GComponent")
  local bg = item:getChild("Bg")
  local icon = item:getChild("Icon")
  local useBtn = item:getChild("UseBtn")
  local cancelBtn = item:getChild("cancelBtn")
  local experienceLimit = item:getChild("ExperienceLimit")
  curTag = 3 < curTag and 3 or curTag
  for i = 1, 3 do
    item:getChild("star" .. i):setVisible(false)
  end
  item:getController("c2"):setSelectedIndex(curTag)
  if weaponDef then
    if 1 <= weaponDef.Level and weaponDef.Level <= 4 then
      item:getController("c1"):setSelectedIndex(weaponDef.Level - 1)
    else
      item:getController("c1"):setSelectedIndex(0)
    end
    local path = string.format("ui/gunicons/%d.png", weaponDef.Photo)
    icon:setURL(path)
    local hasUseWeaponSkin = GetInst("ShopDataManager"):HasUseWeaponSkin(weaponDef.SkinID, weaponDef.EffectType)
    if hasUseWeaponSkin then
      cancelBtn:setVisible(true)
      useBtn:setVisible(false)
    else
      useBtn:setVisible(true)
      cancelBtn:setVisible(false)
    end
    local SkinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
    if SkinWashingInfo.data and SkinWashingInfo.data[weaponDef.SkinID] then
      local num = #SkinWashingInfo.data[weaponDef.SkinID]
      for i = 1, 3 do
        item:getChild("star" .. i):setVisible(SkinWashingInfo.data[weaponDef.SkinID][i] ~= nil)
      end
    end
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
    if 0 < weaponSkinTime then
      local leftTime = weaponSkinTime - AccountManager:getSvrTime()
      if 0 < leftTime then
        experienceLimit:setVisible(true)
        item:getController("c2"):setSelectedIndex(0)
      else
        experienceLimit:setVisible(false)
      end
    else
      experienceLimit:setVisible(false)
    end
  end
end

function main_weaponView:GetWeaponView()
  return self:GetActorView()
end

function main_weaponView:GetActorView()
  return self.widgets.weaponAvater:getOrInitModelView()
end

function main_weaponView:HideWashingEffect()
  self.widgets.aniputong:setVisible(false)
  self.widgets.anilanse:setVisible(false)
  self.widgets.anichuanshuo:setVisible(false)
  self.widgets.anizise:setVisible(false)
end

function main_weaponView:ShowWashingEffect(weaponDef, trough, callback)
  self:HideWashingEffect()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  if skinWashingInfo and skinWashingInfo.washing and skinWashingInfo.washing[weaponDef.SkinID] and skinWashingInfo.washing[weaponDef.SkinID][trough] then
    local aniNode = self.effectAnis[skinWashingInfo.washing[weaponDef.SkinID][trough].quality][1]
    local time = self.effectAnis[skinWashingInfo.washing[weaponDef.SkinID][trough].quality][2]
    if aniNode then
      aniNode:setFrame(1)
      aniNode:setVisible(true)
      aniNode:setPlaying(true)
      threadpool:delay(time, function()
        if not tolua.isnull(aniNode) then
          aniNode:setPlaying(false)
          aniNode:setVisible(false)
        end
        if callback then
          callback()
        end
      end)
    end
  end
end

function main_weaponView:ShowWeaponModel(weaponDef)
  local weaponModelview = self:GetActorView()
  if not weaponModelview then
    return
  end
  if weaponDef and weaponDef.SkinID then
    local zipPath = string.format("data/http/weapon/2000_%d.zip", weaponDef.SkinID)
    local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
    local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
    local resPath = string.format("2000_%d/%d.ent", weaponDef.SkinID, weaponDef.SkinID)
    local actor = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    if not gFunc_isStdioFileExist(zipPath) then
      local itemId = self.define.defaultModelItemID[weaponDef.EffectType] or 0
      actor = UIActorBodyManager:getItemsBody(itemId)
    end
    if actor then
      self:DetachWeaponModle()
      local weaponViewDef = self.define.weaponView
      weaponModelview:attachActorBody(actor, 0, false)
      weaponModelview:setCameraWidthFov(weaponViewDef.cameraWidthFov)
      weaponModelview:setCameraLookAt(weaponViewDef.cameraLookAt[1], weaponViewDef.cameraLookAt[2], weaponViewDef.cameraLookAt[3], weaponViewDef.cameraLookAt[4], weaponViewDef.cameraLookAt[5], weaponViewDef.cameraLookAt[6])
      local posX = weaponViewDef.actorPosition[1] or 0
      if weaponDef.EffectType == 2 or weaponDef.EffectType == 3 then
        posX = -30
      end
      weaponModelview:setActorPosition(posX, weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
      local modleScale = weaponDef.Resize == 0 and weaponViewDef.actorScale or weaponDef.Resize
      actor:setScale(modleScale * 1.5)
      actor:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
    end
  end
end

function main_weaponView:DetachWeaponModle()
  local weaponModelview = self:GetActorView()
  if not weaponModelview then
    return
  end
  for i = 1, 6 do
    local body = weaponModelview:getActorBody(i - 1)
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        weaponModelview:detachActorBody(body, i - 1)
      else
        body:detachUIModelView(weaponModelview, i - 1)
      end
    end
  end
end

function main_weaponView:RefreshWashListView(skindata)
  local shinQualityInfo = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  local slotNum = GetWeaponProficiencyMaxTag(skindata.EffectType)
  self.widgets.propertyList1:setNumItems(slotNum)
  if skinWashingInfo and skinWashingInfo.washing and skinWashingInfo.washing[skindata.SkinID] and next(skinWashingInfo.washing[skindata.SkinID]) ~= nil then
    self.root:getController("strengthen"):setSelectedIndex(2)
    self.widgets.propertyList2:setNumItems(slotNum)
  else
    self.root:getController("strengthen"):setSelectedIndex(1)
  end
end

function main_weaponView:RefreshWeaponStrengthenView(skindata)
  self.widgets.weaponName:setText(skindata.Name)
  self.skindata = skindata
  self:ShowWeaponModel(skindata)
  self:RefreshWashListView(skindata)
end

function main_weaponView:RefreshWeaponStrengthenCostView(trough, skindata)
  if not skindata then
    return
  end
  local conf = GetWeaponStrengthenCost(trough, skindata)
  if conf then
    self.widgets.btn_strengthen1:getChild("item"):setTexture(MiniuiGetItemIconTexture(conf.wash_cost_id))
    self.widgets.btn_strengthen1:getChild("count"):setText(conf.wash_cost_num)
  else
    self.widgets.btn_strengthen1:getChild("count"):setText("0")
  end
end

function main_weaponView:RefreshPropertyListSelect(select, weaponDef)
  if not weaponDef or next(weaponDef) == nil then
    return
  end
  local EffectType = weaponDef.EffectType
  local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  local curTag = skinProficiency[EffectType] and skinProficiency[EffectType].tag or 0
  
  local function setListSelect(listView)
    for i = 1, listView:getNumItems() do
      local itemObj = listView:getChildAt(i - 1)
      if i == select then
        itemObj:getController("select"):setSelectedIndex(1)
      else
        itemObj:getController("select"):setSelectedIndex(0)
      end
    end
  end
  
  setListSelect(self.widgets.propertyList1)
  setListSelect(self.widgets.propertyList2)
end

function main_weaponView:RefreshWeaponPropertyItem(item, flag, washdata, index)
  local name = item:getChild("name")
  local star1 = item:getChild("star1")
  local txt2 = item:getChild("txt2")
  local star2 = item:getChild("star2")
  local txt3 = item:getChild("txt3")
  if flag == 0 then
    star1:getController("switch"):setSelectedIndex(0)
    local weapon_attr = GetWeaponAttrByttaq(washdata.weapon_type, washdata.trough, washdata.attr_type, washdata.quality)
    if weapon_attr then
      local str = weapon_attr.attr_desc
      for i, v in ipairs(washdata.values) do
        str = string.gsub(str, "@" .. i, v)
      end
      name:setText(str)
      item:getController("stat"):setSelectedIndex(0)
      if washdata.quality <= 4 then
        item:getController("color"):setSelectedIndex(washdata.quality - 1)
      end
    end
  elseif flag == 1 then
    star2:getController("switch"):setSelectedIndex(1)
  elseif flag == 2 then
    txt3:setText(string.format(GetS(120298), index))
  end
end

function main_weaponView:RefreshWeaponStrengthenListSelect(select)
  for i = 1, self.widgets.ironWeaponList:getNumItems() do
    local itemObj = self.widgets.ironWeaponList:getChildAt(i - 1)
    if i == select then
      itemObj:getController("c1"):setSelectedIndex(1)
    else
      itemObj:getController("c1"):setSelectedIndex(0)
    end
  end
end

function main_weaponView:RefreshStrengthenBtnShow(weaponDef, index)
  if not weaponDef then
    return
  end
  local shinQualityInfo = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  if skinWashingInfo and skinWashingInfo.washing and skinWashingInfo.washing[weaponDef.SkinID] and skinWashingInfo.washing[weaponDef.SkinID][index] then
    self.root:getController("buttonPos"):setSelectedIndex(1)
  else
    self.root:getController("buttonPos"):setSelectedIndex(0)
  end
end

function main_weaponView:IronWeaponListItemRenderer(obj, index, weaponDef)
  local item = tolua.cast(obj, "miniui.GComponent")
  local name = item:getChild("name")
  local icon = item:getChild("icon")
  local bg = item:getChild("Bg")
  name:setText(weaponDef.Name)
  local path = string.format("ui/gunicons/%d.png", weaponDef.Photo)
  icon:setURL(path)
  if weaponDef.Level >= 1 and weaponDef.Level <= 4 then
    item:getController("c2"):setSelectedIndex(weaponDef.Level - 1)
  else
    item:getController("c2"):setSelectedIndex(0)
  end
  local EffectType = weaponDef.EffectType
  local skinProficiency = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local curTag = skinProficiency[EffectType] and skinProficiency[EffectType].tag or 0
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  local num = 0
  if skinWashingInfo and skinWashingInfo.data and skinWashingInfo.data[weaponDef.SkinID] then
    num = #skinWashingInfo.data[weaponDef.SkinID]
  end
  for i = 1, 5 do
    item:getChild("star" .. i):setVisible(i <= curTag)
    if i <= curTag then
      if skinWashingInfo and skinWashingInfo.data and skinWashingInfo.data[weaponDef.SkinID] and skinWashingInfo.data[weaponDef.SkinID][i] then
        item:getChild("star" .. i):getController("switch"):setSelectedIndex(0)
      else
        item:getChild("star" .. i):getController("switch"):setSelectedIndex(1)
      end
    end
  end
end

function main_weaponView:PropertyList1ItemRenderer(obj, index, weaponDef)
  local item = tolua.cast(obj, "miniui.GComponent")
  local shinQualityInfo = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  if shinQualityInfo then
    if shinQualityInfo[weaponDef.EffectType] then
      if index <= shinQualityInfo[weaponDef.EffectType].tag then
        if skinWashingInfo and skinWashingInfo.data and skinWashingInfo.data[weaponDef.SkinID] and skinWashingInfo.data[weaponDef.SkinID][index] then
          obj:getController("stat"):setSelectedIndex(0)
          self:RefreshWeaponPropertyItem(item, 0, skinWashingInfo.data[weaponDef.SkinID][index], index)
        else
          obj:getController("stat"):setSelectedIndex(1)
          self:RefreshWeaponPropertyItem(item, 1, nil, index)
        end
      else
        obj:getController("stat"):setSelectedIndex(2)
        self:RefreshWeaponPropertyItem(item, 2, nil, index)
      end
    else
      obj:getController("stat"):setSelectedIndex(2)
      self:RefreshWeaponPropertyItem(item, 2, nil, index)
    end
  else
    obj:getController("stat"):setSelectedIndex(2)
    self:RefreshWeaponPropertyItem(item, 2, nil, index)
  end
end

function main_weaponView:PropertyList2ItemRenderer(obj, index, weaponDef)
  local item = tolua.cast(obj, "miniui.GComponent")
  local shinQualityInfo = WeaponSkin_HelperModule:GetWeaponSkinQualityInfo()
  local skinWashingInfo = WeaponSkin_HelperModule:GetWeaponSkinWashingInfo()
  if shinQualityInfo then
    if shinQualityInfo[weaponDef.EffectType] then
      if index <= shinQualityInfo[weaponDef.EffectType].tag then
        if skinWashingInfo then
          if skinWashingInfo.data and skinWashingInfo.data[weaponDef.SkinID] and skinWashingInfo.data[weaponDef.SkinID][index] or skinWashingInfo.washing and skinWashingInfo.washing[weaponDef.SkinID] and skinWashingInfo.washing[weaponDef.SkinID][index] then
            local data
            if skinWashingInfo.washing and skinWashingInfo.washing[weaponDef.SkinID] and skinWashingInfo.washing[weaponDef.SkinID][index] then
              data = skinWashingInfo.washing[weaponDef.SkinID][index]
            else
              data = skinWashingInfo.data[weaponDef.SkinID][index]
            end
            obj:getController("stat"):setSelectedIndex(0)
            self:RefreshWeaponPropertyItem(item, 0, data, index)
          else
            obj:getController("stat"):setSelectedIndex(1)
            self:RefreshWeaponPropertyItem(item, 1, nil, index)
          end
        else
          obj:getController("stat"):setSelectedIndex(1)
          self:RefreshWeaponPropertyItem(item, 1, nil, index)
        end
      else
        obj:getController("stat"):setSelectedIndex(2)
        self:RefreshWeaponPropertyItem(item, 2, nil, index)
      end
    else
      obj:getController("stat"):setSelectedIndex(2)
      self:RefreshWeaponPropertyItem(item, 2, nil, index)
    end
  else
    obj:getController("stat"):setSelectedIndex(2)
    self:RefreshWeaponPropertyItem(item, 2, nil, index)
  end
end

function main_weaponView:IronWeaponListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local TabList = self.widgets.ironWeaponList
  local gird_index = TabList:getChildIndex(item) + 1
end
