local weaponSkinDetailView = Class("weaponSkinDetailView", ClassList.UIBaseView)

function weaponSkinDetailView:Create(param)
  return ClassList.weaponSkinDetailView.new(param)
end

function weaponSkinDetailView:Init(param)
  self.super:Init(param)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function weaponSkinDetailView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2600)
  self.c1Controller = self.root:getController("c1")
  self.title = self.root:getChild("title_text")
  self.useText = self.widgets.btn_use:getChild("text")
  self.cancelText = self.widgets.btn_cancel:getChild("text")
  self.weaponName = self.root:getChild("title_weaponName")
  self.experienceImg = self.root:getChild("img_experience")
  self.experienceText = self.root:getChild("title_experience")
  self.experienceTimeText = self.root:getChild("title_limitTime")
  self.descText = self.root:getChild("title_description")
  self.effectTitleText = self.root:getChild("title_property")
  self.limitBuyIcon = self.root:getChild("img_timeicon")
  self.limitBuyText = self.root:getChild("title_limitbuy")
  self.detailText = self.widgets.btn_detail:getChild("title")
  self.handheldText = self.widgets.btn_handheld:getChild("title")
  self.widgets.btn_handheld:setVisible(false)
  self:InitTextInfo()
end

function weaponSkinDetailView:InitTextInfo()
  self.title:setText(self.define.weaponDetailConf.titleText)
  self.useText:setText(self.define.weaponDetailConf.useText)
  self.cancelText:setText(self.define.weaponDetailConf.cancelText)
  self.experienceText:setText(self.define.weaponDetailConf.experienceText)
  self.effectTitleText:setText(self.define.weaponDetailConf.effectText)
  self.detailText:setText(self.define.weaponDetailConf.detailText)
  self.handheldText:setText(self.define.weaponDetailConf.handheldText)
end

function weaponSkinDetailView:UpdateShowType(index)
  self.c1Controller:setSelectedIndex(index or 0)
end

function weaponSkinDetailView:ShowWeaponInfo(weaponDef)
  if weaponDef then
    local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
    self:ShowWeaponName(weaponDef)
    self:ShowExperience(weaponSkinTime)
    self:ShowUseBtn(weaponDef, weaponSkinTime)
    self:ShowLimitBuy(weaponDef)
    self:ShowShareBtn(weaponSkinTime)
    self:ShowFeature(weaponDef)
    self:ShowBuyBtn(weaponDef)
    self:ShowWeaponModel(weaponDef)
    self:ShowFriendGiftBtn(weaponDef)
  end
end

function weaponSkinDetailView:ShowWeaponName(weaponDef)
  self.weaponName:setText(weaponDef.Name)
  self.descText:setText(weaponDef.Desc)
end

function weaponSkinDetailView:ShowExperience(weaponSkinTime)
  if 0 < weaponSkinTime then
    local leftTime = weaponSkinTime - AccountManager:getSvrTime()
    if 0 < leftTime then
      local day, hour, minute = GetDayTime(leftTime)
      self.experienceImg:setVisible(true)
      self.experienceText:setVisible(true)
      self.experienceTimeText:setVisible(true)
      self.experienceTimeText:setText(GenerateUBBStr(string.format(GetS(120399), day, hour, minute)))
    else
      self.experienceImg:setVisible(false)
      self.experienceText:setVisible(false)
      self.experienceTimeText:setVisible(false)
    end
  else
    self.experienceImg:setVisible(false)
    self.experienceText:setVisible(false)
    self.experienceTimeText:setVisible(false)
  end
end

function weaponSkinDetailView:ShowUseBtn(weaponDef, weaponSkinTime)
  if weaponSkinTime == 0 then
    self.widgets.btn_use:setVisible(false)
    self.widgets.btn_cancel:setVisible(false)
  else
    local hasUseWeaponSkin = GetInst("ShopDataManager"):HasUseWeaponSkin(weaponDef.SkinID, weaponDef.EffectType)
    if hasUseWeaponSkin then
      self.widgets.btn_cancel:setVisible(true)
      self.widgets.btn_use:setVisible(false)
    else
      self.widgets.btn_use:setVisible(true)
      self.widgets.btn_cancel:setVisible(false)
    end
  end
end

function weaponSkinDetailView:ShowLimitBuy(weaponDef)
  if weaponDef.Tag == self.define.weaponTag.limit then
    self.limitBuyIcon:setVisible(true)
    self.limitBuyText:setVisible(true)
    local curTime = AccountManager:getSvrTime()
    if weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
      if curTime < weaponDef.SellBeginTime or curTime > weaponDef.SellEndTime then
        self.limitBuyText:setText(GetS(3157))
      else
        local limitTime = weaponDef.SellEndTime - curTime
        local day, hour, minute = GetDayTime(limitTime)
        self.limitBuyText:setText(GenerateUBBStr(GetS(612, day, hour, minute)))
      end
    end
  else
    self.limitBuyIcon:setVisible(false)
    self.limitBuyText:setVisible(false)
  end
end

function weaponSkinDetailView:ShowShareBtn(weaponSkinTime)
  if weaponSkinTime == -1 then
    self.widgets.btn_share:setVisible(true)
  else
    self.widgets.btn_share:setVisible(false)
  end
end

function weaponSkinDetailView:ShowFeature(weaponDef)
  for i = 1, self.define.featureMaxCount do
    local featureCell = self.root:getChild("feature" .. i)
    if weaponDef["EffectIcon" .. i] ~= "" and weaponDef["EffectDesc" .. i] ~= "" then
      featureCell:setVisible(true)
      local featureIcon = featureCell:getChild("icon")
      local featureText = featureCell:getChild("text")
      featureText:setText(weaponDef["EffectDesc" .. i])
      featureText:setColor(self.define.featureColor[i])
      featureIcon:setIcon("ui/skineffecticons/" .. weaponDef["EffectIcon" .. i] .. ".png")
    else
      featureCell:setVisible(false)
    end
  end
end

function weaponSkinDetailView:ShowBuyBtnInfo(cell, weaponDef)
  local icon = cell:getChild("icon")
  local text = cell:getChild("text")
  local cost = cell:getChild("cost")
  if weaponDef.CostType == self.define.costType.coin then
    if weaponDef.CostID == self.define.coinType.bean then
      cost:setText(weaponDef.Cost)
      icon:setTexture(MiniuiGetItemIconTexture(self.define.beanID))
    elseif weaponDef.CostID == self.define.coinType.coin then
      cost:setText(weaponDef.Cost)
      icon:setTexture(MiniuiGetItemIconTexture(self.define.coinID))
    end
  elseif weaponDef.CostType == self.define.costType.prop then
    local hasNum = AccountManager:getAccountData():getAccountItemNum(weaponDef.ItemID)
    if hasNum >= weaponDef.Num then
      hasNum = weaponDef.Num
      cost:setColor({
        r = 10,
        g = 155,
        b = 47
      })
    else
      cost:setColor({
        r = 55,
        g = 54,
        b = 49
      })
    end
    cost:setText(hasNum .. "/" .. weaponDef.Num)
    if weaponDef.Photo ~= "" then
      icon:setIcon(string.format(self.define.iconPath, weaponDef.Photo))
    else
      icon:setIcon(self.define.defaultIconPath)
    end
  end
  if weaponDef.ExpireTimeType == 5 then
    text:setText(GetS(self.define.buyBtn.foreverId))
  else
    local days = self.define.weaponDays[weaponDef.ExpireTimeType] or 0
    text:setText(GetS(self.define.buyBtn.foreverId2, days))
  end
end

function weaponSkinDetailView:ShowBuyBtn(weaponDef)
  local weaponSkinTime = GetInst("ShopDataManager"):GetWeaponSkinTime(weaponDef.SkinID)
  if weaponSkinTime == -1 then
    self.widgets.btn_buy1:setVisible(false)
    self.widgets.btn_buy2:setVisible(false)
    self.widgets.btn_buy3:setVisible(false)
    self.widgets.btn_detail:setVisible(false)
  elseif weaponDef.BuyTipsType == self.define.jumpType.detail then
    self.widgets.btn_detail:setVisible(true)
    self.widgets.btn_buy1:setVisible(false)
    self.widgets.btn_buy2:setVisible(false)
    self.widgets.btn_buy3:setVisible(false)
  else
    self.widgets.btn_detail:setVisible(false)
    if weaponDef.Tag == self.define.weaponTag.limit then
      local curTime = AccountManager:getSvrTime()
      if weaponDef.SellBeginTime and weaponDef.SellEndTime and weaponDef.SellBeginTime > 0 and weaponDef.SellEndTime > 0 then
        if curTime < weaponDef.SellBeginTime or curTime > weaponDef.SellEndTime then
          self.widgets.btn_buy1:setVisible(false)
          self.widgets.btn_buy2:setVisible(false)
          self.widgets.btn_buy3:setVisible(false)
        else
          self:ShoWeaponBuyBtn(weaponDef)
        end
      end
    else
      self:ShoWeaponBuyBtn(weaponDef)
    end
  end
end

function weaponSkinDetailView:ShoWeaponBuyBtn(weaponDef)
  local weaponSkinData = GetInst("ShopDataManager"):FindSameWeaponSkinData(weaponDef.SkinID)
  if next(weaponSkinData) then
    local count = #weaponSkinData
    if count == 3 then
      self.widgets.btn_buy1:setVisible(true)
      self.widgets.btn_buy2:setVisible(true)
      self.widgets.btn_buy3:setVisible(true)
      self:ShowBuyBtnInfo(self.widgets.btn_buy1, weaponSkinData[1])
      self:ShowBuyBtnInfo(self.widgets.btn_buy2, weaponSkinData[2])
      self:ShowBuyBtnInfo(self.widgets.btn_buy3, weaponSkinData[3])
    elseif count == 2 then
      self.widgets.btn_buy1:setVisible(true)
      self.widgets.btn_buy2:setVisible(true)
      self.widgets.btn_buy3:setVisible(false)
      self:ShowBuyBtnInfo(self.widgets.btn_buy1, weaponSkinData[1])
      self:ShowBuyBtnInfo(self.widgets.btn_buy2, weaponSkinData[2])
    elseif count == 1 then
      self.widgets.btn_buy1:setVisible(true)
      self.widgets.btn_buy2:setVisible(false)
      self.widgets.btn_buy3:setVisible(false)
      self:ShowBuyBtnInfo(self.widgets.btn_buy1, weaponSkinData[1])
    end
  end
end

function weaponSkinDetailView:UpdataActorAngle()
  local view = self:GetWeaponView()
  if view then
    local angle = view:getRotateAngle(0) - 1
    view:setRotateAngle(angle, 0)
  end
end

function weaponSkinDetailView:ShowWeaponModel(weaponDef)
  if weaponDef and weaponDef.SkinID then
    local zipPath = string.format("data/http/weapon/2000_%d.zip", weaponDef.SkinID)
    local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
    local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
    local resPath = string.format("2000_%d/%d.ent", weaponDef.SkinID, weaponDef.SkinID)
    
    local function ShowModel()
      local actor = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key1")
      local comp = self.root:getChild("loader3d_weapon")
      if not comp.getOrInitModelView then
        return
      end
      local view = self:GetWeaponView()
      if actor and view then
        for i = 1, 6 do
          local body = view:getActorBody(i - 1)
          if body then
            view:detachActorBody(body, i - 1)
          end
        end
        local weaponViewDef = self.define.weaponView
        view:attachActorBody(actor, 0, false)
        if self:GetHandHeldSwitchState() then
          local player = GetPlayer2Model()
          if lobbyIsAvtModel then
            player = UIActorBodyManager:getAvatarBody(97, false)
          end
          if player then
            if self.AnimId then
              player:stopAnimBySeqId(self.AnimId)
            end
            player:playAnimBySeqId(self.define.weaponAnimID[weaponDef.EffectType])
            self.AnimId = self.define.weaponAnimID[weaponDef.EffectType]
            view:attachActorBody(player, 1, false)
            player:setScale(weaponViewDef.actorScale1)
            actor:setScale(weaponViewDef.actorScale1)
            view:setActorPosition(weaponViewDef.actorPosition1[1], weaponViewDef.actorPosition1[2], weaponViewDef.actorPosition1[3], 1)
            view:setRotateAngle(weaponViewDef.actorRotateAngle1, 1)
          end
        else
          view:setCameraWidthFov(weaponViewDef.cameraWidthFov)
          view:setCameraLookAt(weaponViewDef.cameraLookAt[1], weaponViewDef.cameraLookAt[2], weaponViewDef.cameraLookAt[3], weaponViewDef.cameraLookAt[4], weaponViewDef.cameraLookAt[5], weaponViewDef.cameraLookAt[6])
          local posX = weaponViewDef.actorPosition[1] or 0
          if weaponDef.EffectType == 2 or weaponDef.EffectType == 3 then
            posX = -30
          end
          view:setActorPosition(posX, weaponViewDef.actorPosition[2] + weaponDef.Highly, weaponViewDef.actorPosition[3])
          local modleScale = weaponDef.Resize == 0 and weaponViewDef.actorScale or weaponDef.Resize
          actor:setScale(modleScale)
        end
        actor:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
      end
    end
    
    local code = GetInst("ShopService"):CheckSkinWeaponRes(weaponDef.SkinID, nil, nil, function(param)
      print("testweapon CheckSkinWeaponRes callback showModel param = ", param)
      ShowModel()
    end)
    print("testweapon CheckSkinWeaponRes code = ", code)
    if code == ErrorCode.OK or gFunc_isStdioFileExist(zipPath) then
      print("testweapon CheckSkinWeaponRes fileExits ShowModel")
      ShowModel()
    end
  end
end

function weaponSkinDetailView:GetWeaponView()
  local comp = self.root:getChild("loader3d_weapon")
  return comp:getOrInitModelView()
end

function weaponSkinDetailView:DetachActorBody()
  local view = self:GetWeaponView()
  if view then
    for i = 1, 6 do
      local body = view:getActorBody(i - 1)
      if body then
        view:detachActorBody(body, i - 1)
      end
    end
  end
end

function weaponSkinDetailView:ShowFriendGiftBtn(weaponDef)
  self.widgets.btn_friendgift:setVisible(false)
end

function weaponSkinDetailView:GetHandHeldSwitchState()
  return false
end

function weaponSkinDetailView:WeaponFrameUpdate()
  local weapon = self:GetWeaponView():getActorBody(0)
  local player = self:GetWeaponView():getActorBody(1)
  if weapon and player then
    local posX, posY, posZ = player:getBindPointPos(101, 0, 0, 0)
    local offsetX = 0
    local offsetY = 0
    local offsetZ = 0
    self:GetWeaponView():setActorPosition(posX + offsetX, posY + offsetY, posZ + offsetZ, 0)
  end
end
