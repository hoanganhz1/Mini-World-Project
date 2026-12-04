local ShopMountsView = Class("ShopMountsView", ClassList.UIBaseView)

function ShopMountsView:Create(param)
  return ClassList.ShopMountsView.new(param)
end

function ShopMountsView:Init()
  self.shopMountsLeft = getglobal("ShopMountsLeft")
  self.shopMountsRight = getglobal("ShopMountsRight")
  self.shopMountsRightBoxListView = getglobal("ShopMountsRightBoxListView")
  self.shopMountsLeftRoleView = getglobal("ShopMountsLeftRoleView")
  self.shopMountsLeftTipFrame = getglobal("ShopMountsLeftTipFrame")
  self.shopMountsRightParticle = getglobal("ShopMountsRightMountBtnParticle")
  self.shopMountsProgressBg = getglobal("mountsProgressBar")
  self.shopMountsProgress = getglobal("mountsProgressBarCur")
  self.shopMountsProgressRatio = getglobal("mountsProgressBarRatio")
  self.shopMountsProgressIcon = getglobal("mountsProgressBarIcon")
  self.shopMountsProgressIcon = getglobal("mountsProgressBarIcon")
  local path = "particles/ui_bg_xingxing.ent"
  if gFunc_isFileExist(path) then
    self.shopMountsRightParticle:addBackgroundEffect(path, 0, 100, -410)
  end
  self.shopMountsRightBoxListViewPlane = self:GetChild("RightBoxListViewPlane")
  self.curSelectMountsCellIndex = 1
  self.lastTime = 0
  self.mountsProgressWidth = 324
  self.mountsProgressHeight = 16
end

function ShopMountsView:RideUseBtnState(item, horseId)
  local useBtn = self:GetChild("UseBtn", item)
  local name = self:GetChild("Name", useBtn)
  local bkg = self:GetChild("Bkg", useBtn)
  local bkg1 = self:GetChild("Bkg1", useBtn)
  local icon = self:GetChild("Icon", useBtn)
  local cost = self:GetChild("Cost", useBtn)
  local level = self:GetMaxHorseLevel(horseId)
  local costTxt, costType, isEnough = self:getHoresCostTxt(horseId, level)
  useBtn:Disable(false)
  bkg1:SetSize(130, 47)
  bkg:Hide()
  bkg1:Show()
  if level == -1 then
    print("Ride Don`t Lock!!!")
    bkg1:SetTexUV("img_board_load_gray")
    name:SetText(GetS(3059))
    name:SetTextColor(88, 88, 88)
  else
    print("Ride Have Locked!!!")
    if costTxt ~= nil then
      bkg1:SetTexUV("img_board_load_gray")
      name:SetText(GetS(187))
      name:SetTextColor(88, 88, 88)
    else
      bkg1:SetTexUV("img_board_load_")
      name:SetText(GetS(8008))
      name:SetTextColor(0, 151, 37)
    end
  end
  if costTxt ~= nil then
    name:SetAnchorOffset(0, -8)
    cost:Show()
    cost:SetText(costTxt)
    if isEnough then
      cost:SetTextColor(10, 170, 26)
    else
      cost:SetTextColor(88, 88, 88)
    end
  else
    name:SetAnchorOffset(0, 0)
    cost:Hide()
  end
  if costType == 2 or costType == 4 or costType == 5 then
    name:SetText(GetS(3059))
    icon:Show()
    if costType == 2 then
      icon:SetTexUV("icon_coin")
    elseif costType == 4 then
      icon:SetTexUV("icon10009")
    elseif costType == 5 then
      icon:SetTexUV("icon_minidou")
    end
  else
    icon:Hide()
  end
  self:UpdatePriceState(horseId, icon, cost)
end

function ShopMountsView:UpdateRideItem(item, horseId, rideHorseTagList)
  local level = 1
  level = AccountManager:getAccountData():getHorseLevel(horseId)
  if level == -1 then
    level = 1
  end
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef ~= nil and item ~= nil then
    local icon = self:GetChild("Icon", item)
    local name = self:GetChild("Name", item)
    local monsterDef = MonsterCsv:get(storeHorseDef.BaseHorseID + level)
    icon:SetTexture("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
    name:SetText(monsterDef.Name)
    self:RideUseBtnState(item, horseId)
    local maxTag = self:GetHorseMaxTag(horseId, rideHorseTagList)
    self:UpdateHorseTag(item, horseId, rideHorseTagList, maxTag)
    local HorseIdAndLv = storeHorseDef.BaseHorseID + level
    local HorseTag = storeHorseDef.HorseTag or nil
    self:UpdateHorseQua(item, HorseIdAndLv, rideHorseTagList, HorseTag)
  end
end

function ShopMountsView:UpadteRideBuyBtnState(horseId, isPreviw, previewLevel, rideHorseTagList)
  local unlockBtn = self:GetChild("BuyBtn", self.shopMountsLeft)
  local ActivateBtn = self:GetChild("ActivateBtn", self.shopMountsLeft)
  local openUpLvBtn = self:GetChild("UpLvBtn", self.shopMountsLeft)
  local shareBtn = self:GetChild("ShareBtn", self.shopMountsLeft)
  local useBtn = self:GetChild("SelectUseBtn", self.shopMountsLeft)
  self.shopMountsProgressBg:Hide()
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local horseDef
  if level == -1 then
    print("UnLock !!!")
    openUpLvBtn:Hide()
    ActivateBtn:Hide()
    shareBtn:Hide()
    horseDef = DefMgr:getStoreHorseByID(horseId + 1)
    self:ShowLimitUseBtn(horseId, previewLevel, useBtn, unlockBtn, rideHorseTagList)
    self:UpdateRideBtn_State(unlockBtn, horseDef, level, previewLevel)
  else
    horseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
    if horseDef == nil then
      Log("Is Most Level !!!")
      horseDef = DefMgr:getStoreHorseByID(horseId + level)
      openUpLvBtn:Hide()
      ActivateBtn:Hide()
      shareBtn:Show()
      useBtn:Show()
      useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
    else
      print("Have Lock, Can UpLevel !!!")
      if isPreviw then
        openUpLvBtn:Hide()
        shareBtn:Hide()
        if Prelevel and Prelevel < 2 then
          useBtn:Show()
          ActivateBtn:Hide()
        else
          unlockBtn:Hide()
          self:UpdateRideBtn_State(ActivateBtn, horseDef, level, previewLevel)
          self:ShowLimitUseBtn(horseId, previewLevel, useBtn, ActivateBtn, rideHorseTagList)
        end
      else
        openUpLvBtn:Show()
        ActivateBtn:Hide()
        shareBtn:Show()
      end
    end
    unlockBtn:Hide()
  end
end

function ShopMountsView:getHoresCostTxt(horseId, level)
  local horseDef
  local isEnough = false
  if level == -1 then
    horseDef = DefMgr:getStoreHorseByID(horseId + 1)
  else
    horseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
  end
  if horseDef ~= nil then
    local needNum = horseDef.UnlockNum
    local ItemID = horseDef.UnlockItemID
    local Type = horseDef.UnlockType
    if Type == 1 or Type == 3 then
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(ItemID)
      local typeId = not horseDef.Type or horseDef.Type == 1 and self.define.HorseFragmetType.general or self.define.HorseFragmetType.senior
      local fragmentNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(typeId)
      if needNum < hasNum or horseDef.Type and horseDef.Type > 0 and needNum <= hasNum + fragmentNum then
        hasNum = needNum
        isEnough = true
      end
      return hasNum .. "/" .. needNum, Type, isEnough
    elseif Type == 2 or Type == 4 or Type == 5 then
      local hasNum = 0
      if Type == 2 then
        hasNum = AccountManager:getAccountData():getMiniCoin()
      elseif Type == 4 then
        hasNum = AccountManager:getAccountData():getADPoint()
      elseif Type == 5 then
        hasNum = AccountManager:getAccountData():getMiniBean()
      end
      if needNum < hasNum then
        hasNum = needNum
        isEnough = true
      end
      return hasNum .. "/" .. needNum, Type, isEnough
    end
  else
    return nil, nil, nil
  end
end

function ShopMountsView:UpdatePreviewRideBtn_State(btnUI, horseId, curlevel, previewLevel)
  local horseDef = DefMgr:getStoreHorseByID(horseId + previewLevel)
  if horseDef ~= nil then
    local btnIcon = self:GetChild("Icon", btnUI)
    local btnCost = self:GetChild("Cost", btnUI)
    local btnName = self:GetChild("Name", btnUI)
    local GoodsTips = self:GetChild("GoodsTips", btnUI)
    local UseGoodsTips = self:GetChild("UseGoodsTips", btnUI)
    local needNum = horseDef.UnlockNum
    local ItemID = horseDef.UnlockItemID
    local Type = horseDef.UnlockType
    local needGoodsNum = horseDef.GoodsNum or 0
    local GoodsID = horseDef.GoodsID or 0
    local hasGoodsNum = 0 < GoodsID and AccountManager:getAccountData():getAccountItemNum(horseDef.GoodsID) or -1
    if needGoodsNum <= hasGoodsNum then
      if curlevel < previewLevel then
        GoodsTips:Show()
      end
      btnName:SetText(GetS(70752))
      self.shopMountsProgressBg:Hide()
      btnIcon:Hide()
      btnCost:Hide()
    else
      local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(ItemID)
      if needNum <= hasNum then
        btnName:SetText(GetS(70752))
        hasNum = needNum
      else
        local stringId, jumpId = ShopJumpData:GetCfg(horseDef.ID, ShopJumpCfgType.Mount)
        if stringId or jumpId then
          if stringId then
            btnName:SetText(GetS(stringId))
          else
            btnName:SetText("")
          end
        else
          btnName:SetText(GetS(4879))
        end
      end
      local text = hasNum .. "/" .. needNum
      btnIcon:Hide()
      btnCost:Hide()
      self.shopMountsProgress:SetSize(self.mountsProgressWidth * (hasNum / needNum), self.mountsProgressHeight)
      self.shopMountsProgressRatio:SetText(text)
      SetItemIcon(self.shopMountsProgressIcon, ItemID)
      SetItemIcon(btnIcon, ItemID)
      btnCost:SetText(text, 55, 54, 51)
    end
    btnName:SetAnchorOffset(5, 17)
    local level = -1 < curlevel and curlevel or 1
    if curlevel == -1 and 0 < previewLevel - level then
      local monsterDef = MonsterCsv:get(horseId + level)
      UseGoodsTips:Show()
      UseGoodsTips:SetText(GetS(70750, monsterDef.Name))
      btnName:SetAnchorOffset(5, 27)
      btnName:SetText(GetS(9697))
    elseif -1 < curlevel and 1 < previewLevel - curlevel then
      local monsterDef = MonsterCsv:get(horseId + curlevel + 1)
      UseGoodsTips:Show()
      UseGoodsTips:SetText(GetS(70750, monsterDef.Name))
      btnName:SetAnchorOffset(5, 27)
      btnName:SetText(GetS(9697))
    elseif previewLevel <= curlevel then
      btnName:SetText(GetS(187))
    end
  end
end

function ShopMountsView:UpdateRideBtn_State(btnUI, horseDef, level, previewLevel)
  print("ShopMountsView:UpdateRideBtn_State ")
  local horsePreviewDef = horseDef
  previewLevel = previewLevel or 1
  if level == -1 and 1 < previewLevel then
    horsePreviewDef = DefMgr:getStoreHorseByID(horseDef.BaseHorseID + previewLevel)
  end
  if horsePreviewDef ~= nil then
    local btnIcon = self:GetChild("Icon", btnUI)
    local btnCost = self:GetChild("Cost", btnUI)
    local btnName = self:GetChild("Name", btnUI)
    local GoodsTips = self:GetChild("GoodsTips", btnUI)
    local UseGoodsTips = self:GetChild("UseGoodsTips", btnUI)
    local needNum = horsePreviewDef.UnlockNum
    local ItemID = horsePreviewDef.UnlockItemID
    local Type = horsePreviewDef.UnlockType
    local strCostName = ""
    GoodsTips:Hide()
    UseGoodsTips:Hide()
    if level < previewLevel then
      self.shopMountsProgressBg:Show()
    end
    if Type == 1 or Type == 3 then
      self:UpdatePreviewRideBtn_State(btnUI, horsePreviewDef.BaseHorseID, level, previewLevel)
      strCostName = LuaConstants:get().report_cost_type_item
    elseif Type == 2 or Type == 4 or Type == 5 then
      local needGoodsNum = horseDef.GoodsNum or 0
      local GoodsID = horseDef.GoodsID or 0
      local hasGoodsNum = 0 < GoodsID and AccountManager:getAccountData():getAccountItemNum(horseDef.GoodsID) or -1
      btnIcon:Hide()
      btnCost:Hide()
      if needGoodsNum <= hasGoodsNum then
        if level < previewLevel then
          GoodsTips:Show()
        end
        btnName:SetText(GetS(70752))
        btnName:SetAnchorOffset(5, 17)
        self.shopMountsProgressBg:Hide()
      else
        self.shopMountsProgressBg:Hide()
        btnIcon:Show()
        btnCost:Show()
        btnName:SetText(GetS(3059))
        if get_game_lang() == 1 then
          btnName:SetAnchorOffset(16, 10)
        else
          btnName:SetAnchorOffset(5, 10)
        end
        local hasNum = 0
        btnIcon:SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
        if Type == 2 then
          hasNum = AccountManager:getAccountData():getMiniCoin()
          btnIcon:SetTexUV("icon_coin")
          strCostName = LuaConstants:get().report_cost_type_coin
        elseif Type == 4 then
          hasNum = AccountManager:getAccountData():getADPoint()
          btnIcon:SetTexUV("icon10009")
          strCostName = LuaConstants:get().report_cost_type_point
        elseif Type == 5 then
          hasNum = AccountManager:getAccountData():getMiniBean()
          btnIcon:SetTexUV("icon_minidou")
          strCostName = LuaConstants:get().report_cost_type_bean
        end
        if needNum < hasNum then
          hasNum = needNum
        end
        local text = hasNum .. "/" .. needNum
        btnCost:SetText(text, 55, 54, 51)
      end
    end
    if level == -1 then
      standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "BuyMount", "view", {
        standby1 = horseDef.HeadID,
        standby2 = 0,
        standby3 = strCostName
      })
    else
      standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "BuyMount", "view", {
        standby1 = horseDef.HeadID,
        standby2 = 1,
        standby3 = strCostName
      })
    end
  end
end

function ShopMountsView:UpdateRideTipFrameShowState(horseId, isPreviw, previewLevel)
  if self.shopMountsLeftTipFrame:IsShown() then
    self.shopMountsLeftTipFrame:Hide()
  else
    self.shopMountsLeftTipFrame:Show()
    self:UpdateRideTipInfo(horseId, isPreviw, previewLevel)
  end
end

function ShopMountsView:UpdateRideTipInfo(horseId, isPreviw, previewLevel)
  if not self.shopMountsLeftTipFrame:IsShown() then
    return
  end
  local level = previewLevel
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef ~= nil then
    print("OK!!!")
    local horseDef = DefMgr:getHorseDef(storeHorseDef.BaseHorseID + level)
    local hp = self:GetChild("Hp", self.shopMountsLeftTipFrame)
    local speed = self:GetChild("Speed", self.shopMountsLeftTipFrame)
    local jump = self:GetChild("Jump", self.shopMountsLeftTipFrame)
    hp:SetText(horseDef.MinHP)
    speed:SetText(horseDef.MinLandSpeed)
    jump:SetText(horseDef.MinJumpHeight)
    self:SetRideSkill(storeHorseDef)
  else
  end
end

function ShopMountsView:SetRideSkill(storeHorseDef)
  print("ShopMountsView:SetRideSkill")
  local skillList = self:GetChild("SkillList", self.shopMountsLeftTipFrame)
  skillList:resetOffsetPos()
  local PanelNeedShowItemCount = 0
  local y = 0
  for i = 1, 4 do
    local skill = self:GetChild("Skill" .. i, skillList)
    if 0 < storeHorseDef.Skill[i - 1] then
      skill:Show()
      skill:SetPoint("topleft", self:GetChild("Plane", skillList):GetName(), "topleft", 0, y)
      PanelNeedShowItemCount = PanelNeedShowItemCount + 1
      local normal = self:GetChild("Normal", skill)
      local desc = self:GetChild("Desc", skill)
      local horseAbilityDef = DefMgr:getHorseAbilityDef(storeHorseDef.Skill[i - 1])
      if horseAbilityDef ~= nil then
        normal:SetTexture("ui/rideskillicons/" .. horseAbilityDef.Icon .. ".png")
      end
      local text = "" .. horseAbilityDef.Name .. "\239\188\154" .. horseAbilityDef.Desc
      desc:SetText(text)
      local width = desc:GetTextExtentWidth(text)
      local height = desc:GetTextExtentHeight(text)
      local scale = height / 19
      local sizeHeight = math.ceil(width / 260 / scale) * 19
      desc:SetSize(260, 85)
      y = PanelNeedShowItemCount * 110
    else
      skill:Hide()
    end
  end
  if PanelNeedShowItemCount == 4 then
    self:GetChild("Plane", skillList):SetSize(378, PanelNeedShowItemCount * 90 + 60)
    self:GetChild("Plane", skillList):SetPoint("top", skillList:GetName(), "top", 0, 0)
  else
    self:GetChild("Plane", skillList):SetSize(378, 335)
  end
end

function ShopMountsView:UpdateRideLeftUI(horseId, isPreviw, previewLevel, haveUseLevel, rideHorseTagList)
  local isSwitchSuccess = false
  if not horseId then
    return isSwitchSuccess
  end
  local unlockLevel
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  unlockLevel = level
  if level == -1 then
    level = 1
  elseif isPreviw == true then
    level = level + 1
  end
  if isPreviw and previewLevel then
    level = previewLevel
  end
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef then
    print("OK!!!")
    isSwitchSuccess = true
    local horse = UIActorBodyManager:getHorseBody(horseId + level, false)
    local StoreFrameRoleView = self.shopMountsLeftRoleView
    repeat
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        StoreFrameRoleView:attachActorBody(horse, 0, false)
      else
        horse:attachUIModelView(StoreFrameRoleView, 0, false)
      end
      StoreFrameRoleView:setRotateAngle(40)
      do
        local interval = 4
        local nowtime = AccountManager:getSvrTime()
        self.lastTime = self.lastTime or nowtime
        threadpool:work(function()
          self.lastTime = nowtime
          GetMusicManager():SetMusicPause(true)
          StoreFrameRoleView:playActorAnim(100108, 0)
          GetMusicManager():PlayStoreSound2D("sounds/storehorse/" .. storeHorseDef.Sound .. ".ogg")
          threadpool:wait(interval)
          if nowtime > self.lastTime + interval or self.lastTime == nowtime then
            GetMusicManager():SetMusicPause(false)
          end
        end)
      end
      do break end -- pseudo-goto
      StoreFrameRoleView:playActorAnim(100100, 0)
    until true
    local monsterDef = MonsterCsv:get(horseId + level)
    if monsterDef ~= nil and monsterDef.Effect ~= nil and monsterDef.Effect ~= "" then
      StoreFrameRoleView:playEffect(monsterDef.Effect, 0)
    else
      StoreFrameRoleView:playEffect(1038, 0)
    end
    if horseId == 3478 then
      StoreFrameRoleView:setActorPosition(0, -170, -50)
    elseif 3486 <= horseId and horseId <= 3487 then
      StoreFrameRoleView:setActorPosition(0, -70, -50)
    elseif 3488 <= horseId and horseId <= 3489 then
      StoreFrameRoleView:setActorPosition(0, -70, -50)
    elseif horseId == SANTA_SLEIGH0 or horseId == SANTA_SLEIGH1 or horseId == SANTA_SLEIGH2 then
      StoreFrameRoleView:setActorPosition(0, -60, -50)
    elseif 3490 <= horseId and horseId <= 3493 then
      StoreFrameRoleView:setActorPosition(0, -70, -50)
    elseif 3495 <= horseId and horseId <= 3501 then
      StoreFrameRoleView:setActorPosition(0, -70, -50)
    else
      StoreFrameRoleView:setActorPosition(0, -70, -30)
    end
    local def_scale = 0.9
    local horseDef = DefMgr:getHorseDef(horseId + level)
    if horseDef and 0 < horseDef.ShopUIScale then
      def_scale = horseDef.ShopUIScale
    end
    horse:setScale(def_scale)
    local name = self:GetChild("Name", self.shopMountsLeft)
    local text = monsterDef.Name
    if isPreviw == true and unlockLevel < level then
      text = text .. GetS(216)
    end
    name:SetText(text)
    self:SetLogo(storeHorseDef.giflogo)
  end
  self:UpadteRideBuyBtnState(horseId, isPreviw, previewLevel, rideHorseTagList)
  self:UpdateRideTipInfo(horseId, true, previewLevel)
  self:UpdateUseBtn(unlockLevel, level, haveUseLevel, horseId)
  return isSwitchSuccess
end

function ShopMountsView:DetachRideView(horseId, isPreviw, previewLevel)
  print("ShopMountsView:DetachRideView: index = ", horseId)
  if not horseId then
    return
  end
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  if level == -1 then
    level = 1
  elseif isPreviw == true then
    level = level + 1
  end
  if isPreviw and previewLevel then
    level = previewLevel
  end
  local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
  if storeHorseDef then
    local StoreFrameRoleView = self.shopMountsLeftRoleView
    StoreFrameRoleView:detachActorBody(horse)
  end
end

function ShopMountsView:GetLeftRotateView()
  return self.shopMountsLeftRoleView
end

function ShopMountsView:UpdateLevelPreview(canShow, horseId, rideHorseTagList)
  local frame = self:GetChild("LevelPreview", self.shopMountsLeft)
  if canShow and horseId then
    frame:Show()
    local horseCount = 0
    for i = 1, self.define.horselevelCount do
      local btn = self:GetChild("Box" .. i, frame)
      local newHorseId = horseId + i
      local storeHorseDef = DefMgr:getStoreHorseByID(newHorseId)
      if storeHorseDef then
        local monsterDef = MonsterCsv:get(newHorseId)
        if monsterDef and horseId == storeHorseDef.BaseHorseID then
          local btnBg = self:GetChild("Bg", btn)
          local btnIcon = self:GetChild("Icon", btn)
          btn:Show()
          horseCount = horseCount + 1
          btnIcon:SetTexture("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
          local level = self:GetMaxHorseLevel(horseId)
          if i > level then
            btnBg:SetTexUV("img_icon_lignt")
          else
            btnBg:SetTexUV("img_icon_lignt_y")
          end
          local HorseTag = storeHorseDef.HorseTag or nil
          self:UpdateHorseQua(btn, newHorseId, rideHorseTagList, HorseTag)
          standReportEvent("22", "SHOP_FRAGMENT_MOUNT", "LevelPreview", "view", {standby1 = horseId, standby2 = i})
        else
          btn:Hide()
        end
      else
        btn:Hide()
      end
    end
    local horsePreviewBg = self:GetChild("Bg", frame)
    if 1 < horseCount then
      local bgheight = 150 + (horseCount - 1) * 62
      horsePreviewBg:SetSize(80, bgheight)
    else
      horsePreviewBg:SetSize(80, 150)
    end
  else
    frame:Hide()
  end
end

function ShopMountsView:UpdateLevelPreviewBtnState(checkedIndex, horseId, rideHorseTagList)
  for i = 1, self.define.horselevelCount do
    local btn = self:GetChild("LevelPreviewBox" .. i, self.shopMountsLeft)
    local checked = self:GetChild("Check", btn)
    if i == checkedIndex then
      checked:Show()
      self:UpdateHorseLimitTime(horseId, i, rideHorseTagList)
    else
      checked:Hide()
    end
  end
end

function ShopMountsView:UpdateUseBtn(unlockLevel, previewLevel, haveUseLevel, horseId)
  if haveUseLevel == nil then
    haveUseLevel = unlockLevel
  end
  if haveUseLevel == previewLevel then
    self:ChangeUseBtn(true)
    return
  end
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local maxhorselv, maxhorseid, expireTime = self:GetMaxHorseLevel(horseId)
  if level == -1 then
    if expireTime and expireTime ~= 0 then
      self:ChangeUseBtn(false)
    end
  else
    self:ChangeUseBtn(false)
  end
end

function ShopMountsView:ChangeUseBtn(gray)
  if gray == true then
    self:GetChild("SelectUseBtn", self.shopMountsLeft):Disable(true)
    self:GetChild("SelectUseBtnName", self.shopMountsLeft):SetText(GetS(8008))
  else
    self:GetChild("SelectUseBtn", self.shopMountsLeft):Enable(false)
    self:GetChild("SelectUseBtnName", self.shopMountsLeft):SetText(GetS(8628))
  end
end

function ShopMountsView:SetLogo(giflogoPath)
  local gifLogo = giflogoPath and self.define.gifLogoPath .. "/" .. giflogoPath .. ".gif" or nil
  if gifLogo and giflogoPath ~= "" then
    self:GetChild("Logo", self.shopMountsLeft):SetTexture(gifLogo)
    self:GetChild("Logo", self.shopMountsLeft):Show()
  else
    self:GetChild("Logo", self.shopMountsLeft):Hide()
  end
end

function ShopMountsView:UpdateRightBoxListView(isStatic)
  local isStatic = isStatic or false
  local listViewDef = self.define.RightBoxListView
  listViewDef.width = self.shopMountsRightBoxListView:GetRealWidth2()
  listViewDef.height = self.shopMountsRightBoxListView:GetRealHeight2() + 24
  self.shopMountsRightBoxListView:initData(listViewDef.width, listViewDef.height, 0, listViewDef.cellCountOfRow, isStatic)
end

function ShopMountsView:UpdateMountsCell(index, rideHorseIdList, rideHorseTagList)
  local index = index + 1
  local cell, uiIndex = self.shopMountsRightBoxListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.shopMountsRightBoxListView:GetName() .. "Item" .. uiIndex
    local templateName = "ShopMountsListItemTemplate"
    local tableViewName = self.shopMountsRightBoxListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  self:UpdateMountsCellUI(index, cell, rideHorseIdList, rideHorseTagList)
  return cell
end

function ShopMountsView:UpdateCurCellByBuy(index, rideHorseIdList, rideHorseTagList)
  local cell = self.shopMountsRightBoxListView:cellAtIndex(index - 1)
  self:UpdateMountsCellUI(index, cell, rideHorseIdList, rideHorseTagList)
end

function ShopMountsView:GetRightBoxListView()
  return self.shopMountsRightBoxListView
end

function ShopMountsView:ScrollRightBoxListView(index)
  local ii = -math.floor(index / 4) * 148
  self.shopMountsRightBoxListView:scrollTo(ii)
end

function ShopMountsView:UpdateMountsCellUI(index, cell, rideHorseIdList, rideHorseTagList)
  if not rideHorseIdList or not cell then
    return
  end
  if index <= #rideHorseIdList then
    if rideHorseIdList[index] then
      self:UpdateRideItem(cell, rideHorseIdList[index], rideHorseTagList)
    end
    local check = self:GetChild("Check", cell)
    if index == self.curSelectMountsCellIndex then
      check:Show()
    else
      check:Hide()
    end
  else
    cell:Hide()
  end
end

function ShopMountsView:UpdateMountsCellHighLight(index, CellCount, rideHorseIdList)
  self.curSelectMountsCellIndex = index
  for i = 1, CellCount do
    local cell = self.shopMountsRightBoxListView:cellAtIndex(i - 1)
    if cell and index == i then
      local check = self:GetChild("Check", cell)
      check:Show()
    elseif cell and index ~= i then
      local check = self:GetChild("Check", cell)
      check:Hide()
    end
  end
  local item = self.shopMountsRightBoxListView:cellAtIndex(self.curSelectMountsCellIndex - 1)
  if item then
    self:RideUseBtnState(item, rideHorseIdList[self.curSelectMountsCellIndex])
  end
end

function ShopMountsView:UpdateHorseQua(item, HorseIdAndLv, rideHorseTagList, HorseTag)
  local configTag = self:FindHorseQua(HorseIdAndLv, rideHorseTagList)
  local tag = configTag ~= 0 and configTag or HorseTag
  local quaFrame = self:GetChild("Qua", item)
  if not tag or tag < 1 or 4 < tag then
    quaFrame:Hide()
  else
    quaFrame:Show()
    self:GetChild("QuaBg", quaFrame):SetTexUV(self.define.HorseQua[tag].uvName)
    self:GetChild("Name", quaFrame):SetText(self.define.HorseQua[tag].name)
  end
end

function ShopMountsView:UpdateHorseTag(item, horseId, rideHorseTagList, maxTag)
  local tagFrame = self:GetChild("Tag", item)
  local tag
  if maxTag then
    tag = maxTag
    if tag == 1 or tag == 2 or tag == 3 or tag == 4 then
      tagFrame:Show()
      self:GetChild("TagBg", tagFrame):SetTexUV(self.define.HorseTag[tag].uvName)
      self:GetChild("Name", tagFrame):SetText(self.define.HorseTag[tag].name)
    else
      tagFrame:Hide()
    end
  else
    local ishow, tagInfo = self:FindHorseTag(horseId, rideHorseTagList)
    if ishow then
      local tag = tagInfo.tag
      if tag == 1 or tag == 2 or tag == 3 or tag == 4 then
        tagFrame:Show()
        self:GetChild("TagBg", tagFrame):SetTexUV(self.define.HorseTag[tag].uvName)
        self:GetChild("Name", tagFrame):SetText(self.define.HorseTag[tag].name)
      else
        tagFrame:Hide()
      end
    else
      tagFrame:Hide()
    end
  end
end

function ShopMountsView:FindHorseTag(horseId, rideHorseTagList)
  for i = 1, #rideHorseTagList do
    if rideHorseTagList[i].horseid == horseId then
      return true, rideHorseTagList[i]
    end
  end
  return false, nil
end

function ShopMountsView:FindHorseQua(horseIdAndLv, rideHorseTagList)
  local qua = 0
  for i = 1, #rideHorseTagList do
    if rideHorseTagList[i].horseid == horseIdAndLv then
      qua = rideHorseTagList[i].horseTag
      break
    end
  end
  return qua
end

function ShopMountsView:UpdateHorseLimitTime(horseId, index, rideHorseTagList)
  local limitTimeFrame = self:GetChild("LimitTime", self.shopMountsLeft)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local limitTimeText = self:GetChild("Time", limitTimeFrame)
  local newHorseID = horseId + index
  local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
  local limitLevel, maxhorseid, expireTime = self:GetMaxHorseLevel(horseId)
  if index <= level then
    limitTimeFrame:Hide()
  elseif limitLevel == -1 then
    if ishow and tagInfo.tag == 2 then
      self:ShowLimitBuy(limitTimeFrame, limitTimeText, newHorseID, rideHorseTagList)
    else
      limitTimeFrame:Hide()
    end
  elseif index > limitLevel then
    if ishow and tagInfo.tag == 2 then
      self:ShowLimitBuy(limitTimeFrame, limitTimeText, newHorseID, rideHorseTagList)
    else
      limitTimeFrame:Hide()
    end
  else
    local limitHorseNum = self:GetLimitHorseNum(horseId)
    if limitHorseNum == 1 then
      if expireTime and 0 < expireTime then
        self:ShowLimitUse(limitTimeFrame, limitTimeText, horseId, index, rideHorseTagList, expireTime)
      end
    else
      local islimit, expireTime = self:CheckLimitHorseLevel(horseId, index)
      if islimit then
        if expireTime and 0 < expireTime then
          self:ShowLimitUse(limitTimeFrame, limitTimeText, horseId, index, rideHorseTagList, expireTime)
        end
      elseif ishow and tagInfo.tag == 2 then
        self:ShowLimitBuy(limitTimeFrame, limitTimeText, newHorseID, rideHorseTagList)
      else
        limitTimeFrame:Hide()
      end
    end
  end
end

function ShopMountsView:ShowLimitUse(limitTimeFrame, limitTimeText, horseId, index, rideHorseTagList, expireTime)
  local curTime = AccountManager:getSvrTime()
  local newHorseID = horseId + index
  local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
  if expireTime < curTime then
    if ishow and tagInfo.tag == 2 then
      limitTimeFrame:Show()
      if not (tagInfo.BeginTime and tagInfo.EndTime) or tagInfo.BeginTime > 0 and tagInfo.EndTime > 0 and (curTime < tagInfo.BeginTime or curTime > tagInfo.EndTime) then
        limitTimeText:SetText(GetS(3157))
        limitTimeFrame:SetPoint("top", "ShopMountsLeftName", "bottom", 48, 4)
      else
        local limitTime = tagInfo.EndTime - curTime
        local day, hour, minute = GetDayTime(limitTime)
        limitTimeText:SetText(GetS(612, day, hour, minute))
        limitTimeFrame:SetPoint("top", "ShopMountsLeftName", "bottom", 0, 4)
      end
    else
      limitTimeFrame:Hide()
    end
  else
    limitTimeFrame:Show()
    local limitTime = expireTime - curTime
    local day, hour, minute = GetDayTime(limitTime)
    limitTimeText:SetText(GetS(624, day, hour, minute))
    limitTimeFrame:SetPoint("top", "ShopMountsLeftName", "bottom", 0, 4)
  end
end

function ShopMountsView:ShowLimitBuy(limitTimeFrame, limitTimeText, newHorseID, rideHorseTagList)
  local curTime = AccountManager:getSvrTime()
  local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
  limitTimeFrame:Show()
  if not (tagInfo.BeginTime and tagInfo.EndTime) or tagInfo.BeginTime > 0 and tagInfo.EndTime > 0 and (curTime < tagInfo.BeginTime or curTime > tagInfo.EndTime) then
    limitTimeText:SetText(GetS(3157))
    limitTimeFrame:SetPoint("top", "ShopMountsLeftName", "bottom", 48, 4)
  else
    local limitTime = tagInfo.EndTime - curTime
    local day, hour, minute = GetDayTime(limitTime)
    limitTimeText:SetText(GetS(612, day, hour, minute))
    limitTimeFrame:SetPoint("top", "ShopMountsLeftName", "bottom", 0, 4)
  end
end

function ShopMountsView:GetHorseMaxTag(horseId, rideHorseTagList)
  local maxTag = 0
  local tagTab = {}
  for i = 1, self.define.horselevelCount do
    local newHorseID = horseId + i
    local storeHorseDef = DefMgr:getStoreHorseByID(newHorseID)
    if storeHorseDef and horseId == storeHorseDef.BaseHorseID then
      local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
      if ishow then
        local tag = tagInfo.tag
        if tag == 2 then
          tag = 104
        elseif tag == 3 then
          tag = 103
        elseif tag == 4 then
          tag = 102
        elseif tag == 1 then
          tag = 101
        end
        table.insert(tagTab, tag)
      end
    end
  end
  if tagTab and next(tagTab) then
    table.sort(tagTab, function(a, b)
      return b < a
    end)
    maxTag = tagTab[1]
    if maxTag == 104 then
      maxTag = 2
    elseif maxTag == 103 then
      maxTag = 3
    elseif maxTag == 102 then
      maxTag = 4
    elseif maxTag == 101 then
      maxTag = 1
    end
  end
  return maxTag
end

function ShopMountsView:GetMaxHorseLevel(horseId)
  if AccountManager:getAccountData().getHorseLevel_all then
    local horseInfo = AccountManager:getAccountData():getHorseLevel_all(horseId)
    if horseInfo and next(horseInfo) then
      table.sort(horseInfo, function(a, b)
        return a.RiderLevel > b.RiderLevel
      end)
      if horseInfo[1].ExpireTime then
        return horseInfo[1].RiderLevel, horseInfo[1].RiderID, horseInfo[1].ExpireTime
      else
        return horseInfo[1].RiderLevel, horseInfo[1].RiderID
      end
    else
      return -1, 0, 0
    end
  else
    local level = AccountManager:getAccountData():getHorseLevel(horseId)
    return level, horseId, 0
  end
end

function ShopMountsView:ShowLimitUseBtn(horseId, index, useBtn, unlockBtn, rideHorseTagList)
  local curTime = AccountManager:getSvrTime()
  local islimit, expireTime = self:CheckLimitHorseLevel(horseId, index)
  local level = self:GetMaxHorseLevel(horseId)
  if islimit and 0 < expireTime then
    if curTime <= expireTime then
      useBtn:Show()
      unlockBtn:Show()
      useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", -90, -10)
      unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 90, -10)
    else
      useBtn:Hide()
      unlockBtn:Show()
      useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
    end
  else
    local newHorseID = horseId + index
    local ishow, tagInfo = self:FindHorseTag(newHorseID, rideHorseTagList)
    if ishow and tagInfo.tag == 2 then
      if not (tagInfo.BeginTime and tagInfo.EndTime) or 0 < tagInfo.BeginTime and 0 < tagInfo.EndTime and (curTime < tagInfo.BeginTime or curTime > tagInfo.EndTime) then
        unlockBtn:Hide()
        useBtn:Hide()
        useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
        unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      elseif index > level then
        useBtn:Hide()
        unlockBtn:Show()
        useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
        unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      else
        useBtn:Show()
        unlockBtn:Show()
        useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", -90, -10)
        unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 90, -10)
      end
    elseif index > level then
      useBtn:Hide()
      unlockBtn:Show()
      useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
    else
      useBtn:Show()
      unlockBtn:Show()
      useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", -90, -10)
      unlockBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 90, -10)
    end
  end
end

function ShopMountsView:CheckLimitHorseLevel(horseId, level)
  if AccountManager:getAccountData().getHorseLevel_all then
    local horseInfo = AccountManager:getAccountData():getHorseLevel_all(horseId)
    if horseInfo and next(horseInfo) then
      for i = 1, #horseInfo do
        if horseInfo[i].ExpireTime and horseInfo[i].RiderLevel == level then
          return true, horseInfo[i].ExpireTime
        end
      end
    else
      return false, 0
    end
  else
    return false, 0
  end
end

function ShopMountsView:RefreshMiniBeanOrMiniPoint(horseId, curPreviewLevel)
  local level = AccountManager:getAccountData():getHorseLevel(horseId)
  local unlockBtn = self:GetChild("BuyBtn", self.shopMountsLeft)
  local ActivateBtn = self:GetChild("ActivateBtn", self.shopMountsLeft)
  local horseDef
  if level == -1 then
    horseDef = DefMgr:getStoreHorseByID(horseId + 1)
    self:UpdateRideBtn_State(unlockBtn, horseDef, level, curPreviewLevel)
  else
    horseDef = DefMgr:getStoreHorseByID(horseId + level + 1)
    self:UpdateRideBtn_State(ActivateBtn, horseDef, level, curPreviewLevel)
  end
end

function ShopMountsView:GetLimitHorseNum(horseId)
  local num = 0
  if AccountManager:getAccountData().getHorseLevel_all then
    local horseInfo = AccountManager:getAccountData():getHorseLevel_all(horseId)
    if horseInfo and next(horseInfo) then
      for i = 1, #horseInfo do
        if horseInfo[i].ExpireTime and 0 < horseInfo[i].ExpireTime then
          num = num + 1
        end
      end
    end
    return num
  else
    return num
  end
end

function ShopMountsView:RefreshToPanelPoint(isShow)
  if not if_show_fragment_convert() then
    return
  end
  local miniBean = getglobal("ShopTopPanelMyMiniBean")
  local miniCoin = getglobal("ShopTopPanelMyMiniCoin")
  local miniPoint = getglobal("ShopTopPanelMyMiniPoint")
  local highHorsePoint = getglobal("ShopTopPanelHighHorsePoint")
  local middleHorsePoint = getglobal("ShopTopPanelMiddleHorsePoint")
  local isShowMiniPoint = false
  isShowMiniPoint = true
  if isShow then
    if isShowMiniPoint then
      miniBean:SetAnchorOffset(218, 30)
    else
      miniBean:SetAnchorOffset(170, 30)
    end
    miniBean:Hide()
    miniPoint:Hide()
    highHorsePoint:Show()
    middleHorsePoint:Show()
    self:SetMiniCoinSize(true)
  else
    miniBean:Show()
    if isShowMiniPoint then
      miniBean:SetAnchorOffset(414, 30)
      miniPoint:Show()
    else
      miniBean:SetAnchorOffset(470, 30)
    end
    highHorsePoint:Hide()
    middleHorsePoint:Hide()
    self:SetMiniCoinSize(isShowMiniPoint)
  end
end

function ShopMountsView:SetHorsePointText()
  local middleHorsePointText = getglobal("ShopTopPanelMiddleHorsePointFont")
  local highHorsePointText = getglobal("ShopTopPanelHighHorsePointFont")
  local middleHorsePointNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(self.define.HorseFragmetType.general)
  local highHorsePointNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(self.define.HorseFragmetType.senior)
  highHorsePointText:SetText(highHorsePointNum)
  middleHorsePointText:SetText(middleHorsePointNum)
end

function ShopMountsView:RefreshUnionBtnShow(isShow, itemId)
  if not if_show_fragment_convert() then
    return
  end
  local unlockBtn = self:GetChild("BuyBtn", self.shopMountsLeft)
  local ActivateBtn = self:GetChild("ActivateBtn", self.shopMountsLeft)
  local UnionBuyBtn = self:GetChild("UnionBuyBtn", self.shopMountsLeft)
  local UnionBuyBtnIcon = self:GetChild("Icon", UnionBuyBtn)
  if isShow and (unlockBtn:IsShown() or ActivateBtn:IsShown()) then
    unlockBtn:SetAnchorOffset(-90, -10)
    ActivateBtn:SetAnchorOffset(-90, -10)
    UnionBuyBtn:Show()
    UnionBuyBtnIcon:SetTexture("items/icon" .. itemId .. ".png")
  else
    UnionBuyBtn:Hide()
  end
end

function ShopMountsView:SetMiniCoinSize(bool)
  local miniCoin = getglobal("ShopTopPanelMyMiniCoin")
  local miniCoinText = getglobal("ShopTopPanelMyMiniCoinFont")
  local miniCoinAnim = getglobal("ShopTopPanelMyMiniCoinUvA")
  if bool then
    miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 32, 0)
    miniCoin:SetSize(160, 32)
    self:GetChild("AddIcon", miniCoin):SetSize(38, 39)
    self:GetChild("AddIcon", miniCoin):SetTextureHuiresXml("ui/mobile/texture2/minilobby.xml")
    self:GetChild("AddIcon", miniCoin):SetTexUV("icon_add_btn_money_s.png")
    miniCoinAnim:SetSize(228, 115)
  else
    miniCoin:SetPoint("left", "ShopTopPanelMyMiniBean", "right", 80, 0)
    miniCoin:SetSize(203, 36)
    self:GetChild("AddIcon", miniCoin):SetSize(40, 43)
    self:GetChild("AddIcon", miniCoin):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
    self:GetChild("AddIcon", miniCoin):SetTexUV("icon_add_btn_money.png")
    miniCoinAnim:SetSize(285, 115)
  end
end

function ShopMountsView:SetWarehouseRedTag()
  if if_show_fragment_convert() then
    getglobal("ShopMountsLeftWarehouse"):Show()
  end
  local uin = AccountManager and AccountManager:getUin() or 0
  local redTagRecord = getkv("ShopMountsLeftWarehouseRedTag" .. uin) or false
  if not redTagRecord then
    getglobal("ShopMountsLeftWarehouseRedTag"):Show()
  else
    getglobal("ShopMountsLeftWarehouseRedTag"):Hide()
  end
  setkv("ShopMountsLeftWarehouseRedTag" .. uin, true)
end

function ShopMountsView:SetCanvertBtnRedTag(convertTypeList)
  if not if_show_fragment_convert() then
    return
  end
  getglobal("ShopTopPanelHighHorsePointRedTag"):Hide()
  getglobal("ShopTopPanelMiddleHorsePointRedTag"):Hide()
  for key, value in pairs(convertTypeList) do
    if key == 1 then
      getglobal("ShopTopPanelMiddleHorsePointRedTag"):Show()
    elseif key == 2 then
      getglobal("ShopTopPanelHighHorsePointRedTag"):Show()
    end
  end
end

function ShopMountsView:SetCommonFragmentIcon()
  getglobal("ShopTopPanelMiddleHorsePointIcon"):SetTexture("items/icon10031.png")
  getglobal("ShopTopPanelHighHorsePointIcon"):SetTexture("items/icon10032.png")
end

function ShopMountsView:UpdateUnshelveState(horseId, level, storeHorseDef)
  local unlockBtn = self:GetChild("BuyBtn", self.shopMountsLeft)
  local activateBtn = self:GetChild("ActivateBtn", self.shopMountsLeft)
  local useBtn = self:GetChild("SelectUseBtn", self.shopMountsLeft)
  local limitBtn = self:GetChild("LimitBtn", self.shopMountsLeft)
  local convertBtn = self:GetChild("ConvertBtn", self.shopMountsLeft)
  self.clickHorseName = ""
  self.clickHorseDef = nil
  limitBtn:Hide()
  limitBtn:Disable(true)
  convertBtn:Hide()
  if IsHorseUnshelveById(horseId) then
    local monsterDef = MonsterCsv:get(horseId + level)
    if monsterDef then
      self.clickHorseName = monsterDef.Name
    end
    self.clickHorseDef = storeHorseDef
    if unlockBtn:IsShown() then
      local btnName = self:GetChild("Name", unlockBtn)
      local btnNameText = btnName:GetText()
      local horseDef = DefMgr:getStoreHorseByID(horseId + level)
      local stringId, jumpId = ShopJumpData:GetCfg(horseDef.ID, ShopJumpCfgType.Mount)
      local isJumpBtn = false
      if stringId and jumpId then
        if stringId then
          isJumpBtn = btnNameText == GetS(4879)
        else
          isJumpBtn = btnNameText == ""
        end
      end
      if btnNameText == GetS(4879) or btnNameText == "\232\180\173\228\185\176" or isJumpBtn then
        unlockBtn:Hide()
        limitBtn:Show()
      elseif btnNameText ~= GetS(70752) then
        local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
        if 0 < hasNum then
          unlockBtn:Hide()
          convertBtn:Show()
        else
          unlockBtn:Hide()
          limitBtn:Show()
        end
      end
    end
    if activateBtn:IsShown() then
      local btnName = self:GetChild("Name", activateBtn)
      local btnNameText = btnName:GetText()
      if btnNameText == "\229\141\135\231\186\167" then
        activateBtn:Hide()
      elseif btnNameText == "\229\137\141\229\190\128\232\142\183\229\143\150" or btnNameText == "\229\137\141\229\190\128\230\159\165\231\156\139" then
        local hasNum = GetInst("ShopMountsManager"):GetMountsFragmentNum(storeHorseDef.UnlockItemID)
        local needNum = storeHorseDef.UnlockNum
        if hasNum <= 0 then
          activateBtn:Hide()
          limitBtn:Show()
        else
          if hasNum < needNum then
            activateBtn:Hide()
            convertBtn:Show()
          else
          end
        end
      end
    end
    if useBtn:IsShown() then
      local btnName = self:GetChild("Name", useBtn)
      local btnNameText = btnName:GetText()
      if btnNameText == GetS(8008) then
        useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      elseif btnNameText == GetS(186) and not activateBtn:IsShown() then
        useBtn:SetPoint("bottom", "ShopMountsLeft", "bottom", 0, -10)
      end
    end
  end
end

function ShopMountsView:UpdatePriceState(horseId, icon, cost)
  if IsHorseUnshelveById(horseId) then
    icon:Hide()
    cost:SetTextColor(88, 88, 88)
    cost:SetText("\233\153\144\230\151\182\229\148\174\229\141\150")
  end
end
