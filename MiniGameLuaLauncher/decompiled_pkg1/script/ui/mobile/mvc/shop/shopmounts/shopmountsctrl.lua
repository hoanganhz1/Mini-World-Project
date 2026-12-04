local ShopMountsCtrl = Class("ShopMountsCtrl", ClassList.UIBaseCtrl)

function ShopMountsCtrl:Create(param)
  return ClassList.ShopMountsCtrl.new(param)
end

function ShopMountsCtrl:Init(param)
  self.define.RightBoxListView = {
    width = 576,
    height = 570,
    cellCountOfRow = 4,
    startOffsetX = 5,
    offsetX = 147,
    offsetY = 10,
    cellWidth = 132,
    cellHeight = 190
  }
  self.define.horselevelCount = 6
  self.define.HorseTag = {
    [1] = {
      name = GetS(30059),
      uvName = "label_shop_new"
    },
    [2] = {
      name = GetS(32511),
      uvName = "label_shop_time"
    },
    [3] = {
      name = GetS(9003),
      uvName = "label_shop_hot"
    },
    [4] = {
      name = GetS(32521),
      uvName = "label_shop_sale"
    }
  }
  self.define.HorseQua = {
    [1] = {
      name = GetS(41006),
      uvName = "label_quality_blue"
    },
    [2] = {
      name = GetS(41007),
      uvName = "label_quality_purple"
    },
    [3] = {
      name = GetS(41008),
      uvName = "label_quality_orange"
    },
    [4] = {
      name = GetS(20299),
      uvName = "label_quality_colourful"
    }
  }
  self.define.gifLogoPath = "ui/mobile/texture0/bigtex"
  self.define.HorseFragmetType = {general = 10031, senior = 10032}
  self.define.showCanvertRedTag = true
end

function ShopMountsCtrl:Start()
  self.view:SetCommonFragmentIcon()
end

function ShopMountsCtrl:showMountView(curhorseId, notBtnClick)
  local LeftRotateView = self.view:GetLeftRotateView()
  LeftRotateView:setCameraWidthFov(30)
  local scale = 1
  local horseDef = DefMgr:getHorseDef(curhorseId)
  if horseDef and horseDef.ShopUIScale > 0 then
    scale = horseDef.ShopUIScale
  end
  LeftRotateView:setCameraLookAt(0, 220, -1300, 0, 128, 0)
  LeftRotateView:setActorPosition(0, 0, -320)
  self:UpdateLevelPreview(curhorseId, notBtnClick)
end

function ShopMountsCtrl:Refresh()
  self:LoadRideHorseIdList()
  self:SelectRide(1, nil, nil, nil, true)
  self.view:UpdateRightBoxListView()
  self.view:RefreshToPanelPoint(true)
  self:RefresCommonFragmentText()
  self.view:SetWarehouseRedTag()
  if self.define.showCanvertRedTag then
    local convertTypeList = self.model:GetFullHorseFragmentType()
    self.view:SetCanvertBtnRedTag(convertTypeList)
    self.define.showCanvertRedTag = false
  end
  standReportEvent("22", "SHOP_FRAGMENT_FRAME", "-", "view")
  standReportEvent("22", "SHOP_FRAGMENT_FRAME", "MountButton", "view")
  standReportEvent("22", "SHOP_FRAGMENT_FRAME", "RoleButton", "view")
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "-", "view")
  local horseId = self.model:GetRideHorseId(self.model:GetCurSelectRideIndex())
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "MountIntro", "view", {standby1 = horseId})
end

function ShopMountsCtrl:Show()
  local curhorseId = self.model:GetRideHorseId(self.model:GetCurSelectRideIndex())
  self:UpdateLevelPreview(curhorseId, true)
  self.view:UpdateRightBoxListView()
  self:RefresCommonFragmentText()
  self.view:RefreshToPanelPoint(true)
end

function ShopMountsCtrl:Hide()
  local curhorseId = self.model:GetRideHorseId(self.model:GetCurSelectRideIndex())
  local isPreviw = self.model:IsPreviw()
  local curPreviewLevel = self.model:GetPreviewLevel()
  self.view:DetachRideView(curhorseId, isPreviw, curPreviewLevel)
  self.model:SetPreviw(false)
  self.model:SetPreviewLevel(nil)
  self.model:Reset()
  GetMusicManager():PlayStoreSound2D("")
  self.view:RefreshToPanelPoint(false)
end

function ShopMountsCtrl:SetSelectHorse(horseId, isItemLayout, isRideId, needRefreshCell, isShowNext)
  local index = self.model:GetIndexByRideHorseId(horseId)
  self:SelectRide(index, isItemLayout, isRideId, needRefreshCell)
  if isShowNext then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    level = level == -1 and 1 or level + 1
    local horseDef = DefMgr:getStoreHorseByID(horseId + level)
    if not horseDef then
      level = level - 1
    end
    self:PreviewBtnOnClick(level)
  end
  self.view:UpdateRightBoxListView()
  self.view:ScrollRightBoxListView(index)
end

function ShopMountsCtrl:GetOneBaseHorse(t_BaseHorse, id)
  for i = 1, #t_BaseHorse do
    if t_BaseHorse[i].ID == id then
      return t_BaseHorse[i]
    end
  end
  return nil
end

function ShopMountsCtrl:GetBaseHorse()
  local t_BaseHorse = {}
  local num = DefMgr:getStoreHorseNum()
  for i = 1, num do
    local storeHorseDef = DefMgr:getStoreHorseByIndex(i - 1)
    if storeHorseDef and storeHorseDef.Show ~= 1 then
      local baseHorseInfo = self:GetOneBaseHorse(t_BaseHorse, storeHorseDef.BaseHorseID)
      if not baseHorseInfo then
        table.insert(t_BaseHorse, {
          ID = storeHorseDef.BaseHorseID,
          UseMiniDian = false
        })
        baseHorseInfo = t_BaseHorse[#t_BaseHorse]
      end
      if storeHorseDef.UnlockType == 4 then
        baseHorseInfo.UseMiniDian = true
      end
    end
  end
  print("GetBaseHorse", t_BaseHorse)
  return t_BaseHorse
end

function ShopMountsCtrl:SortBaseHorse(t_BaseHorse)
  local s_BaseHorse = {}
  local horseConfig = ns_shop_config2 and ns_shop_config2.horseConfig or nil
  if not horseConfig then
    return t_BaseHorse
  else
    for i = 1, #horseConfig do
      for j = 1, #t_BaseHorse do
        if horseConfig[i] == t_BaseHorse[j].ID then
          table.insert(s_BaseHorse, t_BaseHorse[j])
          break
        end
      end
    end
    return s_BaseHorse
  end
end

function ShopMountsCtrl:CanShowHorse(horseInfo, int_version)
  local baseid = horseInfo.ID
  if horseInfo.UseMiniDian and (ns_version.rider_unlock and check_apiid_ver_conditions(ns_version.rider_unlock[tostring(baseid)]) or GetClientInfo():isPC()) then
    print("CanShowHorse minidian can not show:", baseid)
    return false
  end
  if ns_version.rider_unlock and ns_version.rider_unlock[tostring(baseid)] then
    local version_tabel = ns_version.rider_unlock[tostring(baseid)]
    local int_version_min = GetClientInfo():clientVersionFromStr(version_tabel.version_min)
    local int_version_max = GetClientInfo():clientVersionFromStr(version_tabel.version_max)
    if int_version >= int_version_min and int_version <= int_version_max then
      return true
    else
      print("CanShowHorse version can not show:", baseid)
      return false
    end
  else
    return true
  end
  return true
end

function ShopMountsCtrl:LoadRideHorseIdList()
  local rRideHorseIdList = self.model:GetRideHorseIdList()
  local t_BaseHorse = self:GetBaseHorse()
  local int_version = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  for i = 1, #t_BaseHorse do
    if self:CanShowHorse(t_BaseHorse[i], int_version) and self:CanInsertRideTable(rRideHorseIdList, t_BaseHorse[i].ID) then
      table.insert(rRideHorseIdList, t_BaseHorse[i].ID)
    end
  end
  if ns_version.mount_order and ns_version.mount_order ~= {} then
    local houseList = {}
    for i = 1, #ns_version.mount_order do
      local _BaseHorseID = ns_version.mount_order[i]
      if self:CheckHouseVersion(_BaseHorseID) then
        for i2 = 1, DefMgr:getStoreHorseNum() do
          local storeHorseDef = DefMgr:getStoreHorseByIndex(i2 - 1)
          if storeHorseDef and storeHorseDef.BaseHorseID == _BaseHorseID then
            if storeHorseDef.Show ~= 1 then
              table.insert(houseList, _BaseHorseID)
            end
            break
          end
        end
      end
    end
    self.model:SetRideHorseIdList(houseList)
  else
    self.model:SetRideHorseIdList(rRideHorseIdList)
  end
  local rRideHorseTagList = self.model:GetRideHorseTagList()
  if ns_version.rider_setting and next(ns_version.rider_setting) then
    for i = 1, #ns_version.rider_setting do
      local version_tabel = ns_version.rider_setting[i]
      local int_version_tag = GetClientInfo():clientVersionFromStr(version_tabel.version_tag)
      if int_version >= int_version_tag then
        table.insert(rRideHorseTagList, version_tabel)
      end
    end
  end
  self.model:SetRideHorseTagList(rRideHorseTagList)
end

function ShopMountsCtrl:CheckHouseVersion(baseid)
  local int_version = GetClientInfo():clientVersionFromStr(GetClientInfo():GetClientVersion())
  if ns_version.rider_unlock and ns_version.rider_unlock[tostring(baseid)] then
    local version_tabel = ns_version.rider_unlock[tostring(baseid)]
    local int_version_min = GetClientInfo():clientVersionFromStr(version_tabel.version_min)
    local int_version_max = GetClientInfo():clientVersionFromStr(version_tabel.version_max)
    if int_version >= int_version_min and int_version <= int_version_max then
      return true
    else
      print("CanShowHorse version can not show:", baseid)
      return false
    end
  else
    return true
  end
end

function ShopMountsCtrl:CanInsertRideTable(list, id)
  for i = 1, #list do
    if list[i] == id then
      return false
    end
  end
  return true
end

function ShopMountsCtrl:SelectRide(index, isItemLayout, isRideId, needRefreshCell, notBtnClick)
  if isRideId then
    index = self.model:GetIndexByRideHorseId(index)
  end
  local curIndex = self.model:GetCurSelectRideIndex()
  local horseId = self.model:GetRideHorseId(index)
  local curhorseId = self.model:GetRideHorseId(curIndex)
  local curPreviewLevel = self.model:GetPreviewLevel()
  self.view:DetachRideView(curhorseId, true, curPreviewLevel)
  self.model:SetCurSelectRideIndex(index)
  self.view:UpdateMountsCellHighLight(index, self:GetMountsCellCount(), self.model:GetRideHorseIdList())
  self:showMountView(horseId, notBtnClick)
  if needRefreshCell then
    self.view:UpdateCurCellByBuy(index, self.model:GetRideHorseIdList(), self.model:GetRideHorseTagList())
  end
end

function ShopMountsCtrl:ShopMountsListItemBtnClicked()
  local index = this:GetClientID()
  self:SelectRide(index + 1)
  local horseId = self.model:GetRideHorseId(index)
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "ChooseMount", "click", {
    slot = index + 1,
    standby1 = horseId
  })
end

function ShopMountsCtrl:RideRotateBtnMouseDown()
  self.rotateAngle = self.view:GetLeftRotateView():getRotateAngle()
end

function ShopMountsCtrl:RideRotateBtnMouseMove()
  local posX = self.view:GetLeftRotateView():getActorPosX()
  local posY = self.view:GetLeftRotateView():getActorPosY()
  if arg1 > posX - 170 and arg1 < posX + 170 and arg2 > posY - 410 and arg2 < posY + 30 then
    local angle = (arg1 - arg3) * 1
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    angle = angle + self.rotateAngle
    self.view:GetLeftRotateView():setRotateAngle(angle)
  end
end

function ShopMountsCtrl:ShopMountsLeftTipBtnClicked()
  local curIndex = self.model:GetCurSelectRideIndex()
  self.view:UpdateRideTipFrameShowState(self.model:GetRideHorseId(curIndex), true, self.model:GetPreviewLevel())
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "MountIntro", "click", {
    standby1 = self.model:GetRideHorseId(curIndex) + self.model:GetPreviewLevel()
  })
end

function ShopMountsCtrl:ShopMountsLeftTipFrameClicked()
  this:Hide()
end

function ShopMountsCtrl:ShopMountsWarehouseBtnClicked()
  if not GetInst("UIManager"):CheckUINeedPkg(UINeedPkgConfig.ShopMountsWarehouse) then
    return
  end
  self.view:SetWarehouseRedTag()
  self:OpenShopMountsWarehouse()
end

function ShopMountsCtrl:OpenShopMountsWarehouse()
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common",
    "miniui/miniworld/c_minilobby",
    "miniui/miniworld/c_shop",
    "miniui/miniworld/c_ingame",
    "miniui/miniworld/UIEditor"
  })
  GetInst("MiniUIManager"):OpenUI("shopMountsWarehouse", "miniui/miniworld/shopMounts", "shopMountsWarehouseAutoGen")
  local curIndex = self.model:GetCurSelectRideIndex()
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "Warehouse", "click", {
    standby1 = self.model:GetRideHorseId(curIndex)
  })
end

function ShopMountsCtrl:ShopMountsLeftActivateBtnClicked()
  local curIndex = self.model:GetCurSelectRideIndex()
  self:BuyOrActivateRide(self.model:GetRideHorseId(curIndex))
end

function ShopMountsCtrl:ShopMountsLeftBuyBtnClicked()
  local curIndex = self.model:GetCurSelectRideIndex()
  self:BuyOrActivateRide(self.model:GetRideHorseId(curIndex))
end

function ShopMountsCtrl:ShopMountsUnionBuyBtnClicked()
  local curIndex = self.model:GetCurSelectRideIndex()
  self:BuyOrActivateRide(self.model:GetRideHorseId(curIndex), true)
end

function ShopMountsCtrl:ShopMountsGotoStore(btnName, buyTipsType, newHorseId)
  if btnName == "left" then
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "Cancel", "click", {standby1 = newHorseId})
  elseif btnName == "center" then
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "purchase_failed", "click", {standby1 = newHorseId, standby2 = 2})
  elseif btnName == "right" then
    local ShopCtrl = GetInst("UIManager"):GetCtrl("Shop")
    local type
    if buyTipsType == 8 then
      type = 1
      HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
      ShowLoadLoopFrame(true, "file:messagebox -- func:StoreMsgboxFrameRightBtn_OnClick")
    elseif buyTipsType == 15 then
      type = 3
      ShopCtrl:TabBtnClicked(ShopCtrl.define.tabType.preferential)
    elseif buyTipsType == 16 then
      type = 4
      if not GetClientInfo():isPC() then
        ShopCtrl:TabBtnClicked(ShopCtrl.define.tabType.advert)
        GetInst("UIManager"):GetCtrl("ShopAdvert"):ChangeTab(2)
      else
        ShowGameTipsWithoutFilter(GetS(110103))
      end
    elseif buyTipsType == 17 then
      type = 5
      ShopCtrl:TabBtnClicked(ShopCtrl.define.tabType.prizeDraw)
    elseif buyTipsType == 18 then
      type = 6
      local horseId = self.model:GetRideHorseId(self.model:GetCurSelectRideIndex())
      local uin = AccountManager and AccountManager:getUin() or 0
      setkv("player_mounts_mall_select" .. uin, horseId)
      ShopJumpTabView(15)
    end
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "Jump", "click", {standby1 = newHorseId, standby2 = type})
  end
end

function ShopMountsCtrl:getHoresMsgType(horseIdAndLv, BuyTipsType)
  local msgType, msgText
  local jumpType = self:getHoresJumpType(horseIdAndLv) or BuyTipsType
  if jumpType == 1 then
    msgType = 8
  elseif jumpType == 2 then
    msgType = 9
  elseif jumpType == 3 then
    msgType = 15
    msgText = GetS(110091)
  elseif jumpType == 4 then
    msgType = 16
    msgText = GetS(110092)
  elseif jumpType == 5 then
    msgType = 17
    msgText = GetS(110093)
  elseif jumpType == 6 then
    msgType = 18
    msgText = GetS(70754)
  end
  return msgType, msgText
end

function ShopMountsCtrl:getHoresJumpType(horseIdAndLv)
  local jumpType
  local rRideHorseTagList = self.model:GetRideHorseTagList()
  for i = 1, #rRideHorseTagList do
    if rRideHorseTagList[i].horseid == horseIdAndLv then
      jumpType = rRideHorseTagList[i].buyTipsType
      break
    end
  end
  return jumpType
end

function ShopMountsCtrl:SpecialTreatment(horseId)
  local loagiEnabled = {
    [4542] = true
  }
  if not loagiEnabled[horseId] then
    return
  end
  local type, text
  local riderInfo = AccountManager:getAccountData():getHorseLevel_all(horseId)
  if riderInfo and next(riderInfo) then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    if riderInfo[1].ExpireTime and riderInfo[1].ExpireTime > 0 then
      type = 9
      text = "\232\167\163\233\148\129\233\129\147\229\133\183\229\143\175\229\156\168\229\149\134\229\159\142-\231\137\185\230\131\160\239\188\140\232\180\173\228\185\176\231\164\188\229\140\133\232\142\183\229\190\151"
    end
  else
    type = 9
    text = "\232\167\163\233\148\129\233\129\147\229\133\183\229\143\175\229\156\168\229\149\134\229\159\142-\231\137\185\230\131\160\239\188\140\232\180\173\228\185\176\231\164\188\229\140\133\232\142\183\229\190\151"
  end
  return type, text
end

function ShopMountsCtrl:BuyOrActivateRide(horseId, isUnionClick)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local tips = ""
  local report_action_type = 0
  local strCostName = ""
  if level == -1 then
    level = 1
    tips = GetS(3033)
    report_action_type = 0
  else
    level = level + 1
    tips = GetS(187)
    report_action_type = 1
  end
  local curPreviewLevel = self.model:GetPreviewLevel() or 1
  if level < curPreviewLevel then
    self:PreviewBtnOnClick(level)
    return
  end
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef ~= nil then
    local needNum = storeHorseDef.UnlockNum
    local needGoodsNum = storeHorseDef.GoodsNum or 0
    local GoodsID = storeHorseDef.GoodsID or 0
    local hasGoodsNum = 0 < GoodsID and AccountManager:getAccountData():getAccountItemNum(storeHorseDef.GoodsID) or -1
    if needGoodsNum <= hasGoodsNum then
      local itemDef = ItemDefCsv:get(storeHorseDef.GoodsID)
      local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
      if itemDef ~= nil and monsterDef ~= nil then
        local text = GetS(3801, itemDef.Name, needGoodsNum, monsterDef.Name)
        
        local function callBack(btnName, param)
          self:ConfirmBuyRide(btnName, param)
        end
        
        StoreMsgBox(5, text, GetS(3802), -4, needGoodsNum, needGoodsNum, storeHorseDef.GoodsID, callBack, horseId)
      end
    elseif storeHorseDef.UnlockType == 1 or storeHorseDef.UnlockType == 3 then
      strCostName = LuaConstants:get().report_cost_type_item
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
      if needNum <= hasNum then
        local itemDef = ItemDefCsv:get(storeHorseDef.UnlockItemID)
        local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
        if itemDef ~= nil and monsterDef ~= nil then
          local text = GetS(3801, itemDef.Name, needNum, monsterDef.Name)
          
          local function callBack(btnName, param)
            self:ConfirmBuyRide(btnName, param)
          end
          
          StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, storeHorseDef.UnlockItemID, callBack, horseId)
        end
      elseif storeHorseDef.UnlockType == 1 then
        local itemDef = ItemDefCsv:get(storeHorseDef.UnlockItemID)
        if itemDef ~= nil then
          local lackNum = (needNum - hasNum) * storeHorseDef.Ratio
          local lackItemNum = needNum - hasNum
          local text = GetS(605, tips, itemDef.Name, lackItemNum)
          
          local function callBack(btnName, param)
            self:MiniCoinReplaceBuyRide(btnName, param)
          end
          
          StoreMsgBox(2, text, GetS(608) .. "\239\188\154", storeHorseDef.UnlockItemID, lackNum, needNum, nil, callBack, horseId)
        end
      else
        local itemDef = ItemDefCsv:get(storeHorseDef.UnlockItemID)
        if itemDef ~= nil then
          local typeId = storeHorseDef.Type == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
          local fragmentNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(typeId)
          local fragmentItemDef = ItemDefCsv:get(typeId)
          if (isUnionClick or level > curPreviewLevel) and needNum <= hasNum + fragmentNum and 0 < storeHorseDef.Type then
            local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
            local lackNum = needNum - hasNum
            if monsterDef ~= nil then
              local text = ""
              local unlockItemId = storeHorseDef.UnlockItemID
              if 0 < hasNum then
                text = GetS(30705, itemDef.Name, hasNum, fragmentItemDef.Name, lackNum, monsterDef.Name)
              else
                text = GetS(3801, fragmentItemDef.Name, lackNum, monsterDef.Name)
                unlockItemId = typeId
              end
              
              local function callBack(btnName, param)
                self:UnionBuyRide(btnName, param)
              end
              
              StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, unlockItemId, callBack, horseId)
            end
          else
            local lackNum = (needNum - hasNum) * storeHorseDef.Ratio
            local text = storeHorseDef.BuyTips
            local type = 8
            local newHorseId = horseId + level
            local BuyTipsType = storeHorseDef.BuyTipsType
            local msgType, msgText = self:getHoresMsgType(newHorseId, BuyTipsType)
            if msgType ~= nil then
              type = msgType
            end
            if msgText ~= nil then
              text = msgText
            end
            local horseDef = DefMgr:getStoreHorseByID(horseId + curPreviewLevel)
            local stringId, jumpId = ShopJumpData:GetCfg(horseDef.ID, ShopJumpCfgType.Mount)
            if stringId or jumpId then
              local eventMgr = GetInst("eventMgr")
              eventMgr:dispatch(EnumGameEvent.ShopJump_OnJumpClick, horseDef.ID, ShopJumpCfgType.Mount)
              return
            end
            
            local function callBack(btnName)
              self:ShopMountsGotoStore(btnName, type, newHorseId)
            end
            
            local speType, speText = self:SpecialTreatment(horseId)
            type = speType or type
            text = speText or text
            StoreMsgBox(type, text, GetS(609), storeHorseDef.UnlockItemID, lackNum, needNum, nil, callBack)
            standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "-", "view", {
              standby1 = horseId + level
            })
          end
        end
      end
    elseif storeHorseDef.UnlockType == 2 or storeHorseDef.UnlockType == 4 or storeHorseDef.UnlockType == 5 then
      local hasNum = 0
      if storeHorseDef.UnlockType == 2 then
        hasNum = AccountManager:getAccountData():getMiniCoin()
        if needNum <= hasNum then
          local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
          if monsterDef ~= nil then
            local text = GetS(3801, GetS(74), needNum, monsterDef.Name)
            
            local function callBack(btnName, param)
              self:MiniCoinReplaceBuyRide(btnName, param)
            end
            
            StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002, callBack, horseId)
          end
        else
          local lackNum = needNum - hasNum
          local cost, buyNum = GetPayRealCost(lackNum)
          local text = GetS(453, cost, buyNum)
          StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
          getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
        end
        strCostName = LuaConstants:get().report_cost_type_coin
      elseif storeHorseDef.UnlockType == 4 then
        hasNum = LuaConstants:get().report_cost_type_point
        strCostName = GetS(23042)
        if needNum <= hasNum then
          local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
          if monsterDef ~= nil then
            local text = GetS(3801, GetS(23042), needNum, monsterDef.Name)
            
            local function callBack(btnName, horseId)
              self:MiniBeanOrADPointBuy(btnName, horseId)
            end
            
            StoreMsgBox(12, text, GetS(3802), -4, needNum, needNum, nil, callBack, horseId)
          end
        else
          local function callback(btnName)
            if btnName == "right" then
              if t_ad_data.canShow(26) then
                if not GetInst("UIManager"):GetCtrl("ShopAdvert") then
                  GetInst("UIManager"):Open("ShopAdvert")
                  
                  GetInst("UIManager"):Hide("ShopAdvert")
                end
                GetInst("UIManager"):GetCtrl("ShopAdvert"):PlayAdBtnClicked(nil, 26)
              else
                ShowGameTips(GetS(4980), 3)
              end
            end
          end
          
          StoreMsgBox(13, GetS(30113), GetS(30123), -6, 0, needNum, nil, callback)
        end
      elseif storeHorseDef.UnlockType == 5 then
        hasNum = LuaConstants:get().report_cost_type_bean
        strCostName = GetS(372)
        if needNum <= hasNum then
          local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
          if monsterDef ~= nil then
            local text = GetS(3801, GetS(372), needNum, monsterDef.Name)
            
            local function callBack(btnName, horseId)
              self:MiniBeanOrADPointBuy(btnName, horseId)
            end
            
            StoreMsgBox(11, text, GetS(3802), -4, needNum, needNum, nil, callBack, horseId)
          end
        else
          getglobal("BeanConvertFrame"):Show()
        end
      end
    end
  end
  standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "BuyMount", "click", {
    standby1 = horseId + level,
    standby2 = report_action_type,
    standby3 = strCostName
  })
end

function ShopMountsCtrl:ConfirmBuyRide(btnName, horseId)
  if btnName == "right" and horseId then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    local type = 1
    local statisticsTips = ""
    if level == -1 then
      level = 1
      statisticsTips = GetS(3303)
    else
      level = level + 1
      type = 2
      statisticsTips = GetS(187)
    end
    local newHorseId = horseId + level
    local storeHorseDef = DefMgr:getStoreHorseByID(newHorseId)
    if storeHorseDef ~= nil then
      local code = AccountManager:getAccountData():notifyServerUnlockHorse(horseId, level)
      if code == 0 then
        self:SetSelectHorse(horseId, false, nil, true)
        local param = {
          shareType = "ride",
          model = horseId,
          type = type
        }
        GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
        if ClientCurGame and ClientCurGame:isInGame() and not getglobal("AccRideCallBtn"):IsShown() and 0 < AccountManager:getAccountData():getHorseNum() and CurMainPlayer:getMountType() ~= MOUNT_DRIVE and not MapEditManager:GetIsStartEdit() and not isEducationalVersion and UIEditorDef:isMainUICanShow(UIEditorDef.TREE_ITEM_TYPE.MOUNT) then
          getglobal("AccRideCallBtn"):Show()
        end
        if level == 1 and CheckActivityTriggerConfigEventContent(1001, newHorseId) then
          ActivityTriggerReportEvent(1001, 1, newHorseId)
        end
        local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
        if monsterDef ~= nil then
          local costName = "\233\129\147\229\133\183"
          if storeHorseDef.UnlockType == 2 then
            local name = statisticsTips .. monsterDef.Name
            local needNum = storeHorseDef.UnlockNum
            StatisticsTools:expenseMiniCoin(name, 1, needNum)
            costName = "\232\191\183\228\189\160\229\184\129"
          end
          local name1 = statisticsTips .. "\229\157\144\233\170\145"
          local name2 = statisticsTips .. "\230\182\136\232\128\151"
          StatisticsTools:gameEvent("StoreRideEvent", name1, monsterDef.Name, name2, costName)
        end
        standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "BuyMount", "purchase_succeed", {standby1 = newHorseId})
        standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "purchase_succeed", "click", {standby1 = newHorseId, standby2 = 2})
      else
        local errMsg = ""
        local errStringID = t_ErrorCodeToString[code]
        if errStringID then
          errMsg = GetS(errStringID)
        else
          errMsg = string.format("\229\143\145\231\148\159\228\186\134\230\156\170\231\159\165\233\148\153\232\175\175[%d]", code)
        end
        ShowGameTips(errMsg, 3)
        standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "BuyMount", "purchase_failed", {standby1 = newHorseId})
        standReportEvent("22", "SHOP_FRAGMENT_MOUNT_BUYPOPUP", "purchase_failed", "click", {standby1 = newHorseId, standby2 = 2})
      end
    end
  end
end

function ShopMountsCtrl:MiniCoinReplaceBuyRide(btnName, horseId)
  if btnName == "right" and horseId then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    local type = 1
    local statisticsTips = ""
    if level == -1 then
      level = 1
      statisticsTips = "\232\167\163\233\148\129"
    else
      level = level + 1
      type = 2
      statisticsTips = "\229\141\135\231\186\167"
    end
    local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
    if storeHorseDef ~= nil then
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
      local needNum = storeHorseDef.UnlockNum
      local lackMiniNum = (needNum - hasNum) * storeHorseDef.Ratio
      if lackMiniNum <= AccountManager:getAccountData():getMiniCoin() then
        if AccountManager:getAccountData():notifyServerUnlockHorse(horseId, level) ~= 0 then
        else
          if level == 1 and CheckActivityTriggerConfigEventContent(1001, horseId) then
            ActivityTriggerReportEvent(1001, 1, horseId)
          end
          self:SetSelectHorse(horseId, false, nil, true)
          local param = {
            shareType = "ride",
            model = horseId,
            type = type
          }
          GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
          local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
          if monsterDef ~= nil then
            local name = statisticsTips .. monsterDef.Name
            StatisticsTools:expenseMiniCoin(name, 1, lackMiniNum)
            local name1 = statisticsTips .. "\229\157\144\233\170\145"
            local name2 = statisticsTips .. "\230\182\136\232\128\151"
            StatisticsTools:gameEvent("StoreRideEvent", name1, monsterDef.Name, name2, "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129")
          end
        end
      else
        local lackNum = lackMiniNum - AccountManager:getAccountData():getMiniCoin()
        local text = GetS(3597, lackNum)
        StoreMsgBox(1, text, GetS(456), -1, lackNum, lackMiniNum)
        getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
      end
    end
  end
end

function ShopMountsCtrl:UnionBuyRide(btnName, horseId)
  if btnName == "right" and horseId then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    local type = 1
    local statisticsTips = ""
    if level == -1 then
      level = 1
      statisticsTips = "\232\167\163\233\148\129"
    else
      level = level + 1
      type = 2
      statisticsTips = "\229\141\135\231\186\167"
    end
    local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
    if storeHorseDef ~= nil then
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
      local needNum = storeHorseDef.UnlockNum
      local type = storeHorseDef.Type
      local typeId = type == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
      local lackFragmentNum = needNum - hasNum
      if lackFragmentNum <= GetInst("ShopMountsManager"):GetMountsFragmentNum(typeId) then
        local code = AccountManager:getAccountData():notifyServerUnlockHorse(horseId, level)
        if code ~= 0 then
          local errMsg = ""
          local errStringID = t_ErrorCodeToString[code]
          if errStringID then
            errMsg = GetS(errStringID)
          else
            errMsg = string.format("\229\143\145\231\148\159\228\186\134\230\156\170\231\159\165\233\148\153\232\175\175[%d]", code)
          end
          ShowGameTips(errMsg, 3)
        else
          if level == 1 and CheckActivityTriggerConfigEventContent(1001, horseId) then
            ActivityTriggerReportEvent(1001, 1, horseId)
          end
          self:SetSelectHorse(horseId, false, nil, true)
          local param = {
            shareType = "ride",
            model = horseId,
            type = type
          }
          GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
          self:RefresCommonFragmentText()
          local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
          if monsterDef ~= nil then
            local name1 = statisticsTips .. "\229\157\144\233\170\145"
            local name2 = statisticsTips .. "\230\182\136\232\128\151"
            StatisticsTools:gameEvent("StoreRideEvent", name1, monsterDef.Name, name2, "\233\129\147\229\133\183\229\138\160\233\128\154\231\148\168\231\162\142\231\137\135")
          end
        end
      else
        ShowGameTipsWithoutFilter(GetS(30706))
      end
    end
  end
end

function ShopMountsCtrl:ShopMountsLeftUpLvBtnClicked()
  local curIndex = self.model:GetCurSelectRideIndex()
  local curhorseId = self.model:GetRideHorseId(curIndex)
  local isPreviw = self.model:IsPreviw()
  local curPreviewLevel = self.model:GetPreviewLevel()
  self.view:DetachRideView(curhorseId, isPreviw, curPreviewLevel)
  self.model:SetPreviw(true)
  self:UpdateLevelPreview(curhorseId)
end

function ShopMountsCtrl:ShopMountsBtnShared()
  local curIndex = self.model:GetCurSelectRideIndex()
  local param = {
    shareType = "ride",
    model = self.model:GetRideHorseId(curIndex),
    index = curIndex
  }
  if param.model then
    GetInst("UIManager"):GetCtrl("Shop"):PopShareView(param)
  end
end

function ShopMountsCtrl:UpdateLevelPreview(horseId, notBtnClick)
  self.view:UpdateLevelPreview(true, horseId, self.model:GetRideHorseTagList())
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  if level < 2 then
    level = 1
  end
  self:PreviewBtnOnClick(level, notBtnClick)
end

function ShopMountsCtrl:PreviewBtnOnClick(index, notBtnClick)
  print("PreviewBtnOnClick:")
  index = index or this:GetClientID()
  local previewLevel = index
  local curIndex = self.model:GetCurSelectRideIndex()
  local horseId = self.model:GetRideHorseId(curIndex)
  print("index = ", index)
  print("curIndex = ", curIndex)
  print("horseId = ", horseId)
  if horseId and 0 < horseId then
    local isPreviw = self.model:IsPreviw()
    local curPreviewLevel = self.model:GetPreviewLevel()
    self.view:DetachRideView(horseId, isPreviw, curPreviewLevel)
    self.view:UpdateLevelPreviewBtnState(index, horseId, self.model:GetRideHorseTagList())
    self.model:SetPreviw(true)
    self.model:SetPreviewLevel(previewLevel)
    self.view:UpdateRideLeftUI(horseId, true, previewLevel, self.model:GetMountLevelUseToggleId(horseId), self.model:GetRideHorseTagList())
    self:RefreshUnionBtnShow()
  end
  if not notBtnClick then
    standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "LevelPreview", "click", {standby1 = horseId, standby2 = previewLevel})
  end
end

function ShopMountsCtrl:RoleTabBtnClicked()
  ShopJumpTabView(5)
  standReportEvent("22", "SHOP_FRAGMENT_FRAME", "RoleButton", "click")
end

function ShopMountsCtrl:ShopMountsLeftSelectUseBtnClicked()
  local level = self.model:GetPreviewLevel()
  local horseId = self.model:GetRideHorseId(self.model:GetCurSelectRideIndex())
  self.model:SetMountLevelUse(horseId, level)
  self.view:ChangeUseBtn(true)
end

function ShopMountsCtrl:UpdateMountsCell(index)
  return self.view:UpdateMountsCell(index, self.model:GetRideHorseIdList(), self.model:GetRideHorseTagList())
end

function ShopMountsCtrl:GetMountsCellCount()
  return #self.model:GetRideHorseIdList()
end

function ShopMountsCtrl:GetMountsCellSize(index)
  local def = self.define.RightBoxListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetRightBoxListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end

function ShopMountsCtrl:MiniBeanOrADPointBuy(btnName, horseId)
  if btnName == "right" and horseId then
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    local type = 1
    if level == -1 then
      level = 1
    else
      level = level + 1
      type = 2
    end
    if AccountManager:getAccountData():notifyServerUnlockHorse(horseId, level) == 0 then
      self:SelectRide(self.model:GetCurSelectRideIndex(), false, nil, true)
      local param = {
        shareType = "ride",
        model = horseId,
        type = type
      }
      GetInst("UIManager"):GetCtrl("Shop"):PopGetMountView(param)
    end
  end
end

function ShopMountsCtrl:RefreshMiniBeanOrMiniPoint()
  local curIndex = self.model:GetCurSelectRideIndex()
  local horseId = self.model:GetRideHorseId(curIndex)
  local curPreviewLevel = self.model:GetPreviewLevel()
  if horseId and 0 < horseId then
    self.view:RefreshMiniBeanOrMiniPoint(horseId, curPreviewLevel)
  end
end

function ShopMountsCtrl:RefresCommonFragmentText()
  self.view:SetHorsePointText()
  self.view:UpdateRightBoxListView()
  self:RefreshUnionBtnShow()
end

function ShopMountsCtrl:RefreshUnionBtnShow()
  if not if_show_fragment_convert() then
    return
  end
  local curIndex = self.model:GetCurSelectRideIndex()
  local horseId = self.model:GetRideHorseId(curIndex)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  level = level == -1 and 1 or level + 1
  local curPreviewLevel = self.model:GetPreviewLevel() or 1
  if curPreviewLevel ~= level then
    self.view:RefreshUnionBtnShow(false)
    return
  end
  self.view:RefreshUnionBtnShow(false)
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef ~= nil and storeHorseDef.UnlockType == 3 then
    local needNum = storeHorseDef.UnlockNum
    local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
    if needNum > hasNum and storeHorseDef.Type and storeHorseDef.Type > 0 then
      local typeId = storeHorseDef.Type == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
      local fragmentNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(typeId)
      if needNum <= hasNum + fragmentNum then
        self.view:RefreshUnionBtnShow(true, typeId)
      end
    end
  end
end

function ShopMountsCtrl:ClosePopView()
  if GetInst("MiniUIManager"):IsShown("shopMountsConvertAutoGen") then
    GetInst("MiniUIManager"):CloseUI("shopMountsConvertAutoGen")
    return
  end
  if GetInst("MiniUIManager"):IsShown("shopMountsWarehouseAutoGen") then
    GetInst("MiniUIManager"):CloseUI("shopMountsWarehouseAutoGen", true)
    return
  end
end

function IsHorseUnshelveById(horseId)
  if not horseId then
    return false
  end
  local UnlockRiderCostDef = AccountManager.account.account_def.UnlockRiderCostDef
  if not UnlockRiderCostDef then
    return false
  end
  local RiderDefs = UnlockRiderCostDef[horseId]
  if not RiderDefs then
    return false
  end
  local RiderDef = RiderDefs[1]
  if not RiderDef then
    return false
  end
  local now_ = getServerTime()
  if RiderDef.StartTime then
    local startTime = tonumber(RiderDef.StartTime)
    if startTime and 0 < startTime and now_ < startTime then
      return true
    end
  end
  if RiderDef.EndTime then
    local endTime = tonumber(RiderDef.EndTime)
    if endTime and 0 < endTime and now_ > endTime then
      return true
    end
  end
  return false
end

function ShopMountsCtrl:ConvertBtnClick()
  local storeHorseDef = self.view.clickHorseDef
  if not storeHorseDef then
    return
  end
  local fragmentId = storeHorseDef.UnlockItemID
  local fragmentNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(fragmentId)
  if fragmentNum <= 0 then
    ShowGameTips(GetS(30706))
    return
  end
  local canConvert, itemDef = self.model:GetConvertItemInfo(fragmentId)
  if canConvert then
    local convertNum = math.floor(fragmentNum / itemDef.ItemNum)
    if convertNum <= 0 then
      ShowGameTips(GetS(30706))
      return
    end
    local fragmentName = itemDef.ItemType == 1 and "\230\153\174\233\128\154" or "\233\171\152\231\186\167"
    local str = string.format("\230\152\175\229\144\166\229\176\134%s\232\191\155\233\152\182\231\154\132%s\229\188\160\231\162\142\231\137\135\229\133\145\230\141\162\228\184\186%s\229\157\144\233\170\145\233\128\154\231\148\168\231\162\142\231\137\135\239\188\159", self.view.clickHorseName, fragmentNum, fragmentName)
    MessageBox(68, str, function(btn)
      if btn == "right" then
        self:OkBtnClick(fragmentId, itemDef.ItemType, convertNum)
      end
    end)
  end
end

function ShopMountsCtrl:OkBtnClick(fragmentId, fragmentType, convertNum)
  local itemIdList = {fragmentId}
  threadpool:work(function()
    local code, result = AccountManager:getAccountData():notifyServerConvertHorse(itemIdList)
    if code == ErrorCode.OK then
      threadpool:wait(0.5)
      local itemId = fragmentType == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
      SetGameRewardFrameInfo(GetS(30712), {
        {id = itemId, num = convertNum}
      }, "")
      if GetInst("UIManager"):GetCtrl("ShopMounts") then
        GetInst("UIManager"):GetCtrl("ShopMounts"):RefresCommonFragmentText()
      end
    else
      local errMsg = ""
      local errStringID = t_ErrorCodeToString[code]
      if errStringID then
        errMsg = GetS(errStringID)
      else
        errMsg = string.format("\229\143\145\231\148\159\228\186\134\230\156\170\231\159\165\233\148\153\232\175\175[%d]", code)
      end
      ShowGameTips(errMsg, 3)
    end
  end)
end
