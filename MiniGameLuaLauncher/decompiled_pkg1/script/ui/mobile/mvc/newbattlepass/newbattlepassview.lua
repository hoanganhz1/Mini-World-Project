local NewBattlePassView = Class("NewBattlePassView", ClassList.UIBaseView)

function NewBattlePassView:Create(param)
  return ClassList.NewBattlePassView.new(param)
end

function NewBattlePassView:Init(param)
  self.panlName = "NewBattlePass"
  self.BPDestailPanel = getglobal("NewBattlePassBPDestailPanel")
  self.BPDestailPanelBig = getglobal("NewBattlePassBPDestailPanelBig")
  self.BPRewardShowPanel = getglobal("NewBattlePassBPRewardShowPanel")
  self.ActorPanelView = self:GetChild("View", self.BPRewardShowPanel)
  self.ActorPanelRotateBtn = self:GetChild("RotateBtn", self.BPRewardShowPanel)
  self.AvatarActorIsAttach = false
  self.ItemIcon = self:GetChild("ItemIcon", self.BPRewardShowPanel)
  self.DescPanel = self:GetChild("DescPanel", self.BPRewardShowPanel)
  self.DescPanelGroup = {
    TagBg = self:GetChild("TagBg", self.DescPanel),
    Tag = self:GetChild("Tag", self.DescPanel),
    Name = self:GetChild("Name", self.DescPanel),
    Num = self:GetChild("Num", self.DescPanel),
    Lock = self:GetChild("Lock", self.DescPanel),
    UnLockTip = self:GetChild("UnLockTip", self.DescPanel),
    ItemDes = self:GetChild("ItemDes", self.DescPanel)
  }
  self.TabGroup = {}
  for i = 1, #self.define.TabDefine do
    self.TabGroup[i] = {
      Tab = getglobal(self.panlName .. "Tab" .. i),
      Name = getglobal(self.panlName .. "Tab" .. i .. "Name"),
      Normal = getglobal(self.panlName .. "Tab" .. i .. "Normal"),
      PushedBG = getglobal(self.panlName .. "Tab" .. i .. "PushedBG")
    }
    self.TabGroup[i].Name:SetText(self.define.TabDefine[i].tabName)
  end
  self.ActorBodyType = 0
  self.bgEffect = getglobal("NewBattlePassEffect")
  local path = "particles/yuexiangka_changjingtexiao.ent"
  if gFunc_isFileExist(path) then
    self.bgEffect:addBackgroundEffect(path, 0, 60, 800)
  end
end

function NewBattlePassView:SetSwitchTabColor(tabId, isSelect)
  if not (tabId and self.TabGroup[tabId]) or isSelect == nil then
    return
  end
  local color, uvname
  if isSelect then
    color = self.define.TabColorDefine.select.color
    uvname = self.define.TabColorDefine.select.uvname
    self.TabGroup[tabId].Normal:SetHeight(63)
    self.TabGroup[tabId].PushedBG:SetHeight(57)
  else
    self.TabGroup[tabId].Tab:DisChecked()
    color = self.define.TabColorDefine.normal.color
    uvname = self.define.TabColorDefine.normal.uvname
    self.TabGroup[tabId].Normal:SetHeight(54)
    self.TabGroup[tabId].PushedBG:SetHeight(49)
  end
  self.TabGroup[tabId].Name:SetTextColor(color.r, color.g, color.b)
  self.TabGroup[tabId].Normal:SetTexUV(uvname)
  self.TabGroup[tabId].PushedBG:SetTexUV(uvname)
end

function NewBattlePassView:GetSeasonTimeUI()
  return self:GetChild("SeasonTime", self.BPDestailPanel), self:GetChild("SeasonTime", self.BPDestailPanelBig)
end

function NewBattlePassView:ShowSeasonInfo(tabId)
  local cid = "NEW_BP_EXPERIENCE"
  local posX, poxY = -97, 208
  local parent = self.BPDestailPanelBig
  local progressWidth = self.define.ProgressDef.ProgressWidth_Big
  if tabId == self.define.tabType.reward then
    posX, poxY = -77, 130
    parent = self.BPDestailPanel
    progressWidth = self.define.ProgressDef.ProgressWidth
    cid = "NEW_BP_REWARD"
  end
  local BPDataMgr = GetInst("NewBattlePassDataManager")
  local curSeason = BPDataMgr:GetCurSeasonId()
  local exp = BPDataMgr:GetBPPlayerExp() or 0
  local curLevel = BPDataMgr:GetBPPlayerCurLevel()
  self:GetChild("Level", parent):SetText(curLevel)
  local Setting = BPDataMgr:GetBPConfBySeasonId(curSeason)
  if Setting and Setting.SeasonNamePic3 then
    local filePath = g_photo_root .. getHttpUrlLastPart(Setting.New_SeasonNamePic3) .. "_"
    if gFunc_isFileExist(filePath) then
      self:GetChild("SeasonName", parent):SetTexture(filePath)
    else
      local function downloadFinish()
        if gFunc_isFileExist(filePath) then
          self:GetChild("SeasonName", parent):SetTexture(filePath)
        end
      end
      
      ns_http.func.downloadPng(Setting.New_SeasonNamePic3, filePath, nil, nil, downloadFinish)
    end
  end
  local curExp = BPDataMgr:GetCurSeasonBPConfExpByLevel(curLevel)
  local nextExp = BPDataMgr:GetCurSeasonBPConfExpByLevel(curLevel + 1)
  local downValue, upValue
  downValue = nextExp.Exp - curExp.Exp
  upValue = exp - curExp.Exp
  local progressValue = upValue / downValue
  local progressValueUI = self:GetChild("ProgressValue", parent)
  self:GetChild("ProgressBar", parent):SetWidth(progressWidth * progressValue)
  progressValueUI:SetText(string.format("%d/%d", upValue, downValue))
  progressValueUI:SetShadowColor(0, 0, 0)
  progressValueUI:SetOutline(true)
  standReportEvent(55, cid, "-", "view", {standby1 = curLevel, standby2 = upValue})
  local enableCashBuy = GetInst("NewBattlePassPay"):EnableCashBuy()
  if BPDataMgr:IsBPPlayerHaveCard() then
    self:GetChild("Icon", parent):SetTexUV("icon_box_on")
    self:GetChild("BuyLevelBtn", parent):Hide()
    if enableCashBuy then
      self:GetChild("BuyBPCardBtn", parent):Hide()
    else
      self:GetChild("BuyBPCardBtn", parent):Show()
    end
    standReportEvent(55, cid, "BuyBP", "view", {standby1 = 1})
  else
    self:GetChild("Icon", parent):SetTexUV("icon_box_off")
    self:GetChild("BuyLevelBtn", parent):Hide()
    self:GetChild("BuyBPCardBtn", parent):Show()
    standReportEvent(55, cid, "BuyBP", "view", {standby1 = 0})
  end
  if tabId == self.define.tabType.mission or tabId == self.define.tabType.challenge then
    self:GetChild("GoToTaskBtn", parent):Hide()
    self:GetChild("BuyLevelBtn", parent):SetPoint("center", parent:GetName(), "center", 0, poxY)
    self:GetChild("BuyBPCardBtn", parent):SetPoint("center", parent:GetName(), "center", 0, poxY)
  else
    self:GetChild("GoToTaskBtn", parent):Show()
    self:GetChild("BuyLevelBtn", parent):SetPoint("center", parent:GetName(), "center", posX, poxY)
    self:GetChild("BuyBPCardBtn", parent):SetPoint("center", parent:GetName(), "center", posX, poxY)
    standReportEvent(55, "NEW_BP_REWARD", "GetExperience", "view")
  end
end

function NewBattlePassView:SwitchBPDestailPanel(tabId)
  if tabId == self.define.tabType.reward then
    self:ShowSeasonInfo(tabId)
    self.BPDestailPanel:Show()
    self.BPDestailPanelBig:Hide()
    self.BPRewardShowPanel:Show()
    self.DescPanel:SetPoint("topleft", self.BPRewardShowPanel:GetName(), "topright", 50, 0)
    self.BPRewardShowPanel:SetPoint("center", self.panlName, "center", 0, -50)
  elseif tabId == self.define.tabType.mission or tabId == self.define.tabType.challenge then
    self:ShowSeasonInfo(tabId)
    self.BPDestailPanel:Hide()
    self.BPDestailPanelBig:Show()
    self.BPRewardShowPanel:Hide()
  elseif tabId == self.define.tabType.exchange then
    self.BPDestailPanel:Hide()
    self.BPDestailPanelBig:Hide()
    self.BPRewardShowPanel:Show()
    self.DescPanel:SetPoint("topleft", self.BPRewardShowPanel:GetName(), "topleft", 30, -90)
    self.BPRewardShowPanel:SetPoint("center", self.panlName, "center", -400, 40)
  end
  if self.BPDestailPanel:IsShown() or self.BPDestailPanelBig:IsShown() then
    local BPDataMgr = GetInst("NewBattlePassDataManager")
    local exp = BPDataMgr:GetBPPlayerExp() or 0
    local curLevel = BPDataMgr:GetBPPlayerCurLevel()
    standReportEvent(55, "NEW_BP_REWARD", "-", "view", {standby1 = curLevel, standby2 = exp})
  end
end

function NewBattlePassView:getActorBody()
  return self.ActorPanelView:getActorBody()
end

function NewBattlePassView:ShowRewardInfo(tabType, rewardData, id)
  local function UpdateNameAndNum(itemDef, itemNum, tag)
    local Name = self.DescPanelGroup.Name
    
    Name:SetText(itemDef.Name or "")
    if not Name[itemDef.Name] then
      Name[itemDef.Name] = {
        width = Name:GetTextExtentWidth(itemDef.Name or "") / UIFrameMgr:GetFontScaleY(),
        height = Name:GetTextExtentHeight(itemDef.Name or "") / UIFrameMgr:GetFontScaleY()
      }
    end
    local width = Name[itemDef.Name].width
    local height = Name[itemDef.Name].height
    Name:SetSize(width, height)
    local Num = self.DescPanelGroup.Num
    Num:SetText("x" .. itemNum)
    Num:SetPoint("left", Name:GetName(), "left", width + height / 2, 0)
    self.DescPanelGroup.ItemDes:SetText(itemDef.Desc)
  end
  
  if tabType == self.define.tabType.reward and id and rewardData then
    local isHaveBPCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
    local tip = not (rewardData.IsPay ~= 1 or isHaveBPCard) and GetS(70417) or ""
    tip = tip .. GetS(70418, rewardData.Level)
    self.DescPanelGroup.UnLockTip:SetText(tip)
    if rewardData.ItemTag == 0 then
      self.DescPanelGroup.Tag:Hide()
      self.DescPanelGroup.TagBg:Hide()
    else
      self.DescPanelGroup.Tag:Show()
      self.DescPanelGroup.TagBg:Show()
      if rewardData.ItemTag == 1 then
        self.DescPanelGroup.Tag:SetText(GetS(70426))
      end
    end
    if rewardData.IsPay == 0 then
      self.DescPanelGroup.Lock:SetTexUV("icon_lock_small_k")
    else
      self.DescPanelGroup.Lock:SetTexUV("icon_lock_small")
    end
    if rewardData.AddedReward and rewardData.AddedReward[id] and rewardData.AddedReward[id].ItemId then
      local info = rewardData.AddedReward[id]
      local itemDef = ItemDefCsv:get(info.ItemId)
      if itemDef then
        UpdateNameAndNum(itemDef, info.ItemNum, 1)
      end
      local ItemType = rewardData.ItemType
      if type(ItemType) == "string" then
        local temp = split(ItemType, ",")
        if temp and temp[id] and tonumber(temp[id]) then
          ItemType = tonumber(temp[id])
        end
      end
      GetInst("UIManager"):GetCtrl("NewBattlePass").model:SetPauseWave(ItemType == 4)
      if ItemType == 0 or ItemType == 3 or ItemType == 4 then
        SetItemIcon(self.ItemIcon, info.ItemId)
        self.ItemIcon:Show()
        self:SetActorVisible(false)
      elseif ItemType == 1 and rewardData.ModelId then
        self.ItemIcon:Hide()
        self.ActorPanelView:Show()
        self.ActorPanelView:setActorPosition(0, 63, 0)
        self:SetActorVisible(true, ItemType, rewardData.ModelId, tabType)
      elseif ItemType == 2 and rewardData.AvatarList then
        self.ItemIcon:Hide()
        self.ActorPanelView:setActorPosition(0, 63, 0)
        self:SetActorVisible(true, ItemType, rewardData.AvatarList, tabType)
      elseif ItemType == 5 and rewardData.ModelId then
        self.ItemIcon:Hide()
        self.ActorPanelView:Show()
        self.ActorPanelView:setActorPosition(0, 63, 0)
        self:SetActorVisible(true, ItemType, rewardData.ModelId, tabType)
        local weaponViewDef = {
          actorPosition = {
            0,
            70,
            600
          },
          actorRotateAngle = 155,
          actorScale = 1
        }
        local weaponDef = ns_shop_all_skinid_weaponskin_config[rewardData.ModelId][1]
        self.ActorPanelView:setActorPosition(weaponViewDef.actorPosition[1], weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
        self.ActorPanelView:setRotateAngle(weaponViewDef.actorRotateAngle)
        local modleScale = weaponDef.Resize == 0 and weaponViewDef.actorScale or weaponDef.Resize
        self.ActorPanelView:getActorBody():setScale(modleScale)
      end
    end
  elseif tabType == self.define.tabType.exchange and rewardData then
    local isHaveBPCard = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
    local tip = not (rewardData.IsPay ~= 1 or isHaveBPCard) and GetS(70417) or ""
    tip = tip .. GetS(70445, rewardData.Price)
    self.DescPanelGroup.UnLockTip:SetText(tip)
    if rewardData.ItemTag == 0 then
      self.DescPanelGroup.Tag:Hide()
      self.DescPanelGroup.TagBg:Hide()
    else
      self.DescPanelGroup.Tag:Show()
      self.DescPanelGroup.TagBg:Show()
      if rewardData.ItemTag == 1 then
        self.DescPanelGroup.Tag:SetText(GetS(70426))
      end
    end
    if rewardData.IsPay == 0 then
      self.DescPanelGroup.Lock:SetTexUV("icon_lock_small_k")
    else
      self.DescPanelGroup.Lock:SetTexUV("icon_lock_small")
    end
    if rewardData.GoodsItem then
      local itemDef = ItemDefCsv:get(rewardData.GoodsItem)
      if itemDef then
        UpdateNameAndNum(itemDef, rewardData.Count, 2)
      end
      GetInst("UIManager"):GetCtrl("NewBattlePass").model:SetPauseWave(rewardData.Type == 4)
      if rewardData.Type == 0 or rewardData.Type == 4 then
        SetItemIcon(self.ItemIcon, rewardData.GoodsItem)
        self.ItemIcon:Show()
        self:SetActorVisible(false)
      elseif rewardData.Type == 1 and rewardData.ModelId then
        self.ItemIcon:Hide()
        self.ActorPanelView:Show()
        self.ActorPanelView:setActorPosition(-149, 29, 0)
        self:SetActorVisible(true, rewardData.Type, rewardData.ModelId, tabType)
      elseif rewardData.Type == 2 and rewardData.AvatarList then
        self.ItemIcon:Hide()
        self.ActorPanelView:setActorPosition(-149, 29, 0)
        self:SetActorVisible(true, rewardData.Type, rewardData.AvatarList, tabType)
      elseif rewardData.Type == 5 and rewardData.ModelId then
        self.ItemIcon:Hide()
        self.ActorPanelView:Show()
        self:SetActorVisible(true, rewardData.Type, rewardData.ModelId, tabType)
        local weaponViewDef = {
          actorPosition = {
            -320,
            -30,
            600
          },
          actorRotateAngle = 155,
          actorScale = 1
        }
        local weaponDef = ns_shop_all_skinid_weaponskin_config[rewardData.ModelId][1]
        self.ActorPanelView:setActorPosition(weaponViewDef.actorPosition[1], weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
        self.ActorPanelView:setRotateAngle(weaponViewDef.actorRotateAngle)
        local modleScale = weaponDef.Resize == 0 and weaponViewDef.actorScale or weaponDef.Resize
        self.ActorPanelView:getActorBody():setScale(modleScale * 0.7)
      end
    end
  end
end

function NewBattlePassView:SetActorVisible(isShow, itemType, info, tabType)
  GetInst("UIManager"):GetCtrl("NewBattlePass"):StopRoleSkinSound()
  local footPrint = UIActorBodyManager:getPointBody(1, false)
  if footPrint then
    footPrint:stopEffectParticle(true)
  end
  local footPrint2 = UIActorBodyManager:getPointBody(2, false)
  if footPrint2 then
    footPrint2:stopEffectParticle(true)
  end
  if not self.ActorPanelView then
    return
  end
  local actorBody = tolua.cast(self.ActorPanelView:getActorBody(), "ActorBody")
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.ActorPanelView:detachActorBody()
    else
      actorBody:detachUIModelView(self.ActorPanelView)
    end
  end
  if isShow and self.ActorPanelView then
    self.ActorPanelView:Show()
    self.ActorPanelRotateBtn:Show()
    self.ActorPanelRotateBtn:Enable()
    if itemType == 1 and type(info) == "number" then
      local skinDef = RoleSkinCsv:get(info)
      if skinDef then
        local actorBody = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
        if actorBody then
          if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
            self.ActorPanelView:attachActorBody(actorBody, 0, false)
          else
            actorBody:attachUIModelView(self.ActorPanelView, 0, false)
          end
          self.ActorBodyType = 1
          actorBody:setScale(self.define.ShowSkinSetting.actorScale)
          if tabType == self.define.tabType.reward then
            threadpool:work(function()
              threadpool:wait(0.01)
              local actorBody = tolua.cast(self.ActorPanelView:getActorBody(), "ActorBody")
              if actorBody then
                actorBody:playAnimBySeqId(self.define.ShowSkinSetting.actorAnim, 0)
              end
              if skinDef.ShowTimeEffect ~= nil then
                self.ActorPanelView:playEffect(skinDef.ShowTimeEffect, 0)
              end
              GetInst("UIManager"):GetCtrl("NewBattlePass"):PlayRoleSkinSound(string.format(self.define.ShowSkinSetting.soundPath, skinDef.Sound))
            end)
          end
        end
      end
    elseif itemType == 2 and type(info) == "table" then
      local actorBody = UIActorBodyManager:getAvatarBody(self.define.ShowSkinSetting.actorId, false)
      if actorBody then
        self.ActorBodyType = 2
        self.AvatarActorIsAttach = true
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.ActorPanelView:attachActorBody(actorBody, 0, false)
        else
          actorBody:attachUIModelView(self.ActorPanelView, 0, false)
        end
        actorBody:setScale(self.define.ShowSkinSetting.actorScale)
        actorBody:addAnimModel(2)
        actorBody:setBodyType(3)
        GetInst("AvatarBodyManager"):DelSkinPart({
          isAll = true,
          body = actorBody,
          isUse = false
        })
        local footPrintPoint
        if tabType == self.define.tabType.reward then
          footPrintPoint = {
            x = -30,
            y = 60,
            z = 0
          }
        elseif tabType == self.define.tabType.exchange then
          footPrintPoint = {
            x = -170,
            y = 25,
            z = 0
          }
        end
        GetInst("AvatarBodyManager"):AddSkinPart({
          id = info,
          body = actorBody,
          actorView = self.ActorPanelView,
          footPrintPoint = footPrintPoint
        })
      end
    elseif itemType == 5 and type(info) == "number" then
      self.ActorBodyType = 5
      local zipPath = string.format("data/http/weapon/2000_%d.zip", info)
      local omodPath = string.format("2000_%d/%d.omod", info, info)
      local texPath = string.format("2000_%d/%d.png_", info, info)
      local resPath = string.format("2000_%d/%d.ent", info, info)
      local actorBody = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
      if gFunc_isStdioFileExist(zipPath) and actorBody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.ActorPanelView:attachActorBody(actorBody, 0, false)
        else
          actorBody:attachUIModelView(self.ActorPanelView, 0, false)
        end
        actorBody:setScale(self.define.ShowSkinSetting.actorScale)
        actorBody:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
      end
    end
  else
    self.ActorBodyType = 0
    self.ActorPanelView:Hide()
    self.ActorPanelRotateBtn:Hide()
    self.ActorPanelRotateBtn:Disable()
  end
end

function NewBattlePassView:GetActorPanelView()
  return self.ActorPanelView
end

function NewBattlePassView:GetDescPanelLockUI()
  return self.DescPanelGroup.Lock
end

function NewBattlePassView:GetItemIcon()
  return self.ItemIcon
end

function NewBattlePassView:UpdateTaskRedTag()
  local weekGroup = self.TabGroup[3]
  if weekGroup then
    local redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.BPMission)
    NewRedDotMgr:UpdateOldUI(weekGroup.Tab, redDotData.redDotType, redDotData.redDotNum)
  end
  local challengeGroup = self.TabGroup[2]
  if challengeGroup then
    local redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.BpChallenge)
    NewRedDotMgr:UpdateOldUI(challengeGroup.Tab, redDotData.redDotType, redDotData.redDotNum)
  end
end

function NewBattlePassView:RefreshExchangeScore()
  if not self.Score then
    self.Score = getglobal("NewBattlePassScore")
  end
  if not self.Score then
    MiniLog("NewBattlePassView not found score ui")
  end
  local NewBattlePassDataManager = ClassList.NewBattlePassDataManager:GetInst()
  local score = NewBattlePassDataManager:GetBPPlayerScore()
  self.Score:SetText(score)
end
