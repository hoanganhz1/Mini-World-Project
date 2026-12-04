local MiniUIBattlePassView = Class("MiniUIBattlePassView")

function MiniUIBattlePassView:onLoad(_param)
  if not self.rootNode then
    return
  end
  self.img_bg = self.rootNode:getChildByPath("bp_bg")
  self.img_bg:setURL("ui/mobile/texture0/bigtex/bg_battlepass.png")
  self.reward_control = self.rootNode:getController("rewardtype")
  self.btn_close = self.rootNode:getChild("btn_close")
  self.btn_clainall = self.rootNode:getChild("btn_clainall")
  self.btn_preview = self.rootNode:getChild("btn_preview")
  self.btn_playcontent = self.rootNode:getChild("btn_playcontent")
  self.btn_obtain = self.rootNode:getChild("btn_obtain")
  self.txt_obtain = self.btn_obtain:getChild("title")
  self.next_reward = self.rootNode:getChild("next_reward")
  self.title_date = self.rootNode:getChild("title_date")
  self.reward_list = self.rootNode:getChild("list")
  self.reward_list:setVirtual()
  self.loader_item = self.rootNode:getChild("loader_item")
  self.loader_role = self.rootNode:getChild("loader_role")
  self.reward_name = self.rootNode:getChild("reward_name")
  self.reward_desc = self.rootNode:getChild("reward_des")
  self.season_pic = self.rootNode:getChild("seasonpic")
  self.bp_level = self.rootNode:getChild("bp_level")
  self.txt_exp = self.rootNode:getChild("txt_exp")
  self.progress_exp = self.rootNode:getChild("progress_exp")
  self.state_controller = self.rootNode:getController("havecard")
  self.havereward_controller = self.rootNode:getController("havereward")
  self.txt_unlock = self.rootNode:getChild("txt_unlock")
  self.title_season = self.rootNode:getChild("title_season")
  self.title_freerewards = self.rootNode:getChild("title_freerewards")
  self.icon_box_on = self.rootNode:getChild("icon_box_on")
  self.icon_box_off = self.rootNode:getChild("icon_box_off")
  self.title_season:setText(GenerateUBBStr(GetS(55515)))
  self.title_freerewards:setText(GenerateUBBStr(GetS(55514)))
  self.groupType = {week = 1, challenge = 2}
  self.receive_reward = {}
  self:OnImgDown()
end

function MiniUIBattlePassView:OnImgDown()
  if not self.icon_box_on or tolua.isnull(self.icon_box_on) then
    return
  end
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.levelIcon1, self.icon_box_on)
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.levelIcon1, self.icon_box_off)
  GetInst("NewBattlePassDataManager"):SetPic(BPDownLoadImgType.Bg, self.img_bg)
end

function MiniUIBattlePassView:init(_param)
end

function MiniUIBattlePassView:DetachActor()
  local actorView = self.loader_role
  local modelView = actorView:getOrInitModelView()
  modelView:detachActorBody()
  self.loader_role = nil
end

function MiniUIBattlePassView:InitActor(actorViewDef)
  self.actor_def = actorViewDef
  local actorView = self.loader_role
  local modelView = actorView:getOrInitModelView()
  modelView:setCameraLookAt(actorViewDef.cameraLookAt[1], actorViewDef.cameraLookAt[2], actorViewDef.cameraLookAt[3], actorViewDef.cameraLookAt[4], actorViewDef.cameraLookAt[5], actorViewDef.cameraLookAt[6])
  modelView:setCameraWidthFov(actorViewDef.cameraWidthFov)
end

function MiniUIBattlePassView:GetBtnPreviewSize()
  return self.btn_preview:getWidth(), self.btn_preview:getHeight(), self.btn_preview:getX(), self.btn_preview:getY()
end

function MiniUIBattlePassView:GetBtnPlayContentSize()
  return self.btn_playcontent:getWidth(), self.btn_playcontent:getHeight(), self.btn_playcontent:getX(), self.btn_playcontent:getY()
end

function MiniUIBattlePassView:SetTabBtn(tabDefine)
  self.TabGroup = {}
  for i = 1, #tabDefine do
    local tab = self.rootNode:getChildByPath("tab_" .. i)
    local control = tab:getController("button")
    local titleName = tab:getChildByPath("title")
    local redControl = tab:getController("isred")
    self.TabGroup[i] = {
      Tab = tab,
      Control = control,
      Title = titleName,
      RedTag = redControl
    }
    self.TabGroup[i].RedTag:setSelectedIndex(0)
  end
end

function MiniUIBattlePassView:RewardItemRender(obj, data, curlevel, isHaveCard)
  if not data then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  local level = item:getChild("title")
  level:setText("LV " .. data.Level)
  for i = 1, 2 do
    local freeReward = item:getChild("freereward" .. i)
    if data.FreeReward and data.FreeReward[i] then
      local free_state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(data.Level, 0)
      self:RefreshRewardInfo(freeReward, data, 1, curlevel, data.Level, isHaveCard, free_state, i)
    else
      freeReward:setVisible(false)
    end
    local redDotKeyFree = "LevelFree" .. data.Level .. "_" .. i
    local redDotFree = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.BpReward, redDotKeyFree)
    NewRedDotMgr:UpdateUI(freeReward, redDotFree.redDotType, redDotFree.redDotNum)
    local payReward = item:getChild("payreward" .. i)
    if data.PayReward and data.PayReward[i] then
      local pay_state = GetInst("NewBattlePassDataManager"):GetBPPlayerRewardStateByLevel(data.Level, i)
      self:RefreshRewardInfo(payReward, data, 2, curlevel, data.Level, isHaveCard, pay_state, i)
    else
      payReward:setVisible(false)
    end
    local redDotKeyPay = "LevelPay" .. data.Level .. "_" .. i
    local redDotPay = NewRedDotMgr:GetRedDotItemData(NewRedDotConst.E_DataType.BpReward, redDotKeyPay)
    NewRedDotMgr:UpdateUI(payReward, redDotPay.redDotType, redDotPay.redDotNum)
  end
end

function MiniUIBattlePassView:RefreshRewardInfo(rewardBtn, data, tp, curlevel, level, isHaveCard, state, index)
  rewardBtn:setVisible(true)
  local rewarddata
  if tp == 1 then
    rewarddata = data.FreeReward[index]
  else
    rewarddata = data.PayReward[index]
  end
  local MiniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  local cbKey = rewardBtn:getCustomData() or nil
  if cbKey then
    MiniUIEventDispatcher:removeEventListener(rewardBtn, cbKey)
  end
  cbKey = MiniUIEventDispatcher:addEventListener(rewardBtn, UIEventType_Click, function()
    self:ShowReward(data, rewardBtn, level, curlevel, isHaveCard, tp, state, index)
  end)
  rewardBtn:setCustomData(cbKey)
  local Icon = rewardBtn:getChild("loader_props")
  local Count = rewardBtn:getChild("title_count")
  local QualityControl = rewardBtn:getController("quality")
  local StateControl = rewardBtn:getController("state")
  local CheckControl = rewardBtn:getController("check")
  if rewarddata.ItemType == 5 then
    local weaponDef = ns_shop_all_skinid_weaponskin_config[rewarddata.ModelList[1]][1]
    if GetInst("ShopService"):CheckSkinWeaponRes(weaponDef.SkinID, Icon, true) == 0 then
      local path = string.format("ui/gunicons/%d.png", weaponDef.Photo)
      Icon:setURL(path)
    else
      Icon:setURL("ui/gunicons/weapon_default.png")
    end
  else
    Icon:setTexture(MiniuiGetItemIconTexture(rewarddata.ItemId))
    if rewarddata.ItemType == 2 then
      for key, value in pairs(rewarddata.ModelList) do
        GetInst("ShopService"):CheckSkinPartRes(value, nil, nil, false)
      end
    end
  end
  Count:setText(rewarddata.ItemNum)
  QualityControl:setSelectedIndex(rewarddata.Quality - 1)
  if tp == 2 then
    if not isHaveCard then
      StateControl:setSelectedIndex(3)
    elseif state ~= 1 and level <= curlevel then
      StateControl:setSelectedIndex(1)
    else
      StateControl:setSelectedIndex(0)
    end
  elseif state ~= 1 and level <= curlevel then
    StateControl:setSelectedIndex(1)
  else
    StateControl:setSelectedIndex(0)
  end
  if state == 1 then
    StateControl:setSelectedIndex(2)
  end
  if self.curLevelReward == rewarddata then
    self.curClick = rewardBtn
    CheckControl:setSelectedIndex(1)
  else
    CheckControl:setSelectedIndex(0)
  end
end

function MiniUIBattlePassView:SetSeasonPic(url)
  self.season_pic:setURL(url)
end

function MiniUIBattlePassView:SetProgressValue(curLevel, upValue, downValue)
  self.bp_level:setText(curLevel)
  local progressValue = upValue / downValue
  self.txt_exp:setText(string.format("[color=#FFF10A]%d[/color]/%d", upValue, downValue))
  self.progress_exp:setValue(progressValue)
end

function MiniUIBattlePassView:SetSeasonTime(seasonInfo)
  if self.title_date and self.title_date:isVisible() then
    seasonInfo = seasonInfo or GetInst("NewBattlePassDataManager"):GetBPConfBySeasonId()
    local MINUTE = 60
    local HOUR = MINUTE * 60
    local DAY = HOUR * 24
    local interval = seasonInfo.EndTime - getServerTime()
    if interval <= 0 then
      ShowGameTipsWithoutFilter(GetS(70444))
      GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):CloseView()
      return
    end
    local day = math.floor(interval / DAY)
    local hour = math.floor(interval % DAY / HOUR)
    local minute = math.floor(interval % HOUR / MINUTE)
    local second = interval % MINUTE
    local str = ""
    if DAY < interval then
      str = day .. GetS(70436) .. hour .. GetS(70437)
    elseif HOUR < interval then
      str = hour .. GetS(70437) .. minute .. GetS(70438)
    else
      str = minute .. GetS(70438) .. second .. GetS(70439)
    end
    self.title_date:setText(GetS(70421, str))
  end
end

function MiniUIBattlePassView:ShowItemReward(itemid, havecard)
  self.reward_control:setSelectedIndex(1)
  self.loader_item:setTexture(MiniuiGetItemIconTexture(itemid))
  if havecard then
    self.state_controller:setSelectedIndex(2)
  else
    self.state_controller:setSelectedIndex(0)
  end
end

function MiniUIBattlePassView:ShowDesc(str)
  self.reward_desc:setText(GenerateUBBStr(str))
  self.reward_name:setText(GetS(55510))
end

function MiniUIBattlePassView:ShowModelReawrd(data, actorViewDef, isHaveCard, level, curlevel, state)
  self.reward_control:setSelectedIndex(0)
  local actorView = self.loader_role
  local footPrint = UIActorBodyManager:getPointBody(2, false)
  footPrint:stopEffectParticle(true)
  local modelView = actorView:getOrInitModelView()
  modelView:detachActorBody()
  if data.ItemType == 1 then
    local skinid = data.ModelList[1]
    local skinDef = RoleSkinCsv:get(skinid)
    if skinDef then
      local actorBody = UIActorBodyManager:getSkinBodyWithoutCache(skinDef.ID)
      if actorBody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelView:attachActorBody(actorBody, 0, false)
        else
          actorBody:attachUIModelView(modelView, 0, false)
        end
        self.ActorBodyType = 1
        if tonumber(skinid) == 255 then
          actorBody:setScale(1.1)
        elseif tonumber(skinid) == 256 then
          actorBody:setScale(1.3)
        else
          actorBody:setScale(actorViewDef.skinScale)
        end
        modelView:setActorPosition(actorViewDef.actorPosition[1], actorViewDef.actorPosition[2], actorViewDef.actorPosition[3])
        threadpool:work(function()
          threadpool:wait(0.01)
          if not self.loader_role then
            return
          end
          local actorView = self.loader_role
          local modelView = actorView:getOrInitModelView()
          local actorBody = tolua.cast(modelView:getActorBody(), "ActorBody")
          if actorBody then
            actorBody:playAnimBySeqId(actorViewDef.actorAnimId, 0)
          end
          if skinDef.ShowTimeEffect ~= nil then
            modelView:playEffect(skinDef.ShowTimeEffect, 0)
          end
          GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):PlayRoleSkinSound(string.format(actorViewDef.soundPath, skinDef.Sound))
        end)
      end
    end
  elseif data.ItemType == 2 then
    local actorBody = UIActorBodyManager:getAvatarBody(actorViewDef.actorId, false)
    if actorBody then
      self.ActorBodyType = 2
      self.AvatarActorIsAttach = true
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(actorBody, 0, false)
      else
        actorBody:attachUIModelView(modelView, 0, false)
      end
      actorBody:setScale(actorViewDef.avatarScale)
      actorBody:addAnimModel(2)
      actorBody:setBodyType(3)
      modelView:setRotateAngle(actorViewDef.actorRotateAngle)
      modelView:setActorPosition(actorViewDef.avatarPosition[1], actorViewDef.avatarPosition[2], actorViewDef.avatarPosition[3])
      GetInst("AvatarBodyManager"):DelSkinPart({
        isAll = true,
        body = actorBody,
        isUse = false
      })
      local footPrintPoint = {
        x = -30,
        y = 60,
        z = 0
      }
      GetInst("AvatarBodyManager"):AddSkinPart({
        id = data.ModelList,
        body = actorBody,
        actorView = modelView,
        footPrintPoint = footPrintPoint
      })
    end
  elseif data.ItemType == 5 then
    local info = data.ModelList[1]
    local weaponDef = ns_shop_all_skinid_weaponskin_config[info][1]
    self.ActorBodyType = 5
    local zipPath = string.format("data/http/weapon/2000_%d.zip", weaponDef.SkinID)
    local omodPath = string.format("2000_%d/%d.omod", weaponDef.SkinID, weaponDef.SkinID)
    local texPath = string.format("2000_%d/%d.png_", weaponDef.SkinID, weaponDef.SkinID)
    local resPath = string.format("2000_%d/%d.ent", weaponDef.SkinID, weaponDef.SkinID)
    local actorBody = UIActorBodyManager:getItemsBody(GetClientInfo():getDataDir() .. zipPath, omodPath, texPath, "__key2")
    if gFunc_isStdioFileExist(zipPath) and actorBody then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:attachActorBody(actorBody, 0, false)
      else
        actorBody:attachUIModelView(modelView, 0, false)
      end
    end
    local posX = actorViewDef.weaponPosition[1]
    if weaponDef.EffectType == 2 or weaponDef.EffectType == 3 then
      posX = -30
    end
    modelView:setActorPosition(posX, actorViewDef.weaponPosition[2] + weaponDef.Highly, actorViewDef.weaponPosition[3])
    modelView:setRotateAngle(actorViewDef.weaponRotateAngle)
    local modleScale = weaponDef.Resize == 0 and actorViewDef.weaponScale or weaponDef.Resize
    actorBody:setScale(modleScale * 1.2)
    actorBody:playCustomMotion(GetClientInfo():getDataDir() .. zipPath, resPath, true)
  end
  if isHaveCard then
    self:SetViewState(isHaveCard, level, curlevel, state)
  else
    self.state_controller:setSelectedIndex(0)
  end
end

function MiniUIBattlePassView:ShowReward(data, obj, level, curlevel, isHaveCard, tp, state, index)
  local rewarddata, itemId, redDotKey
  if tp == 1 then
    rewarddata = data.FreeReward[index]
    itemId = rewarddata.ItemId
    standReportEvent(55, "NEW_BP_REWARD", "TopLevleReward", "click", {
      standby1 = itemId,
      standby2 = curlevel,
      standby3 = level,
      standby4 = state and 1 or 0
    })
    redDotKey = "LevelFree" .. level .. "_" .. index
  else
    rewarddata = data.PayReward[index]
    itemId = rewarddata.ItemId
    standReportEvent(55, "NEW_BP_REWARD", "BottomLevleReward", "click", {
      standby1 = itemId,
      standby2 = curlevel,
      standby3 = level,
      standby4 = state and 1 or 0
    })
    redDotKey = "LevelPay" .. level .. "_" .. index
  end
  NewRedDotMgr:CancelRedDotItem(NewRedDotConst.E_DataType.BpReward, redDotKey)
  self:SetSelectReward(obj, rewarddata)
  GetInst("MiniUIManager"):GetUI("MiniUIBattlePassCtrl"):StopRoleSkinSound()
  if rewarddata.ItemType == 0 or rewarddata.ItemType == 3 or rewarddata.ItemType == 4 then
    self:ShowItemReward(itemId, isHaveCard)
  else
    self:ShowModelReawrd(rewarddata, self.actor_def, isHaveCard, level, curlevel, state)
  end
  if state == 1 then
    self:ReceiveReward(data, level, tp, index)
  else
    SetMTipsInfo(-1, "", false, rewarddata.ItemId, nil, true)
  end
end

function MiniUIBattlePassView:ReceiveReward(data, level, tp, index)
  self.receive_reward = {}
  local temp = {}
  local receivedata
  if tp == 1 then
    for i = 1, #data.FreeReward do
      table.insert(temp, data.FreeReward[i])
    end
    receivedata = data.FreeReward[index]
  else
    table.insert(temp, data.PayReward[index])
    receivedata = data.PayReward[index]
  end
  self.receive_reward.data = temp
  self.receive_reward.type = tp
  self.receive_reward.source = data
  GetInst("NewBattlePassService"):GetBPPlayerReward(level, tp, index, receivedata)
end

function MiniUIBattlePassView:ReceivedSuccessCallBack()
  local parma = {
    bAddReward = false,
    TotleRewardValue = 0,
    LevelReward = {},
    AddedReward = {}
  }
  local bpDataMgr = GetInst("NewBattlePassDataManager")
  local bHasCard = bpDataMgr:IsBPPlayerHaveCard()
  
  local function insertItem(list, key, value)
    if not list[key] then
      list[key] = {ItemId = key, ItemNum = 0}
    end
    list[key].ItemNum = list[key].ItemNum + value
  end
  
  if not bHasCard then
    if self.receive_reward.source.FreeReward and next(self.receive_reward.source.FreeReward) then
      local tempFree = {}
      for k, v in pairs(self.receive_reward.source.FreeReward) do
        insertItem(tempFree, v.ItemId, v.ItemNum)
      end
      for k, v in pairs(tempFree) do
        table.insert(parma.LevelReward, v)
      end
    end
    if self.receive_reward.source.PayReward and next(self.receive_reward.source.PayReward) then
      local tempPay = {}
      parma.bAddReward = true
      for k, v in pairs(self.receive_reward.source.PayReward) do
        parma.TotleRewardValue = parma.TotleRewardValue + v.RewardValue
        insertItem(tempPay, v.ItemId, v.ItemNum)
      end
      for k, v in pairs(tempPay) do
        table.insert(parma.AddedReward, v)
      end
    end
  else
    local temp = {}
    for key, value in pairs(self.receive_reward.data) do
      parma.TotleRewardValue = parma.TotleRewardValue + value.RewardValue
      insertItem(temp, value.ItemId, value.ItemNum)
    end
    if tp == 1 or bHasCard then
      for k, v in pairs(temp) do
        table.insert(parma.LevelReward, v)
      end
    else
      for k, v in pairs(temp) do
        table.insert(parma.AddedReward, v)
      end
    end
  end
  GetInst("UIManager"):Open("NewBPAward", parma)
end

function MiniUIBattlePassView:SetSelectReward(obj, data)
  if self.curClick == obj then
    return
  end
  local check = obj:getController("check")
  self.lastClick = self.curClick
  self.curLevelReward = data
  check:setSelectedIndex(1)
  if self.lastClick then
    local lastcheck = self.lastClick:getController("check")
    lastcheck:setSelectedIndex(0)
  end
  self.curClick = obj
end

function MiniUIBattlePassView:SetUnlockText(state, level, curLevel)
  if state ~= 1 then
    if curLevel < level then
      self.txt_unlock:setText(GetS(70418, level))
    else
      self.txt_unlock:setText(GetS(70583))
    end
  end
end

function MiniUIBattlePassView:SetViewState(havecard, level, curLevel, isReceive)
  if havecard then
    self.state_controller:setSelectedIndex(level < curLevel and 2 or 1)
  else
    self.state_controller:setSelectedIndex(0)
  end
  self:SetUnlockText(isReceive, level, curLevel)
end

function MiniUIBattlePassView:SetObtainText(havecard)
  if havecard then
    self.txt_obtain:setText(GetS(70057))
  else
    self.txt_obtain:setText(GetS(55175))
  end
end

function MiniUIBattlePassView:SetShouldShowModelData(data)
  self.curLevelReward = data
end

function MiniUIBattlePassView:ScroolToLevel(level)
  self.reward_list:scrollToView(level)
end

function MiniUIBattlePassView:UpdateTaskRedTag()
  local weekGroup = self.TabGroup[3]
  if weekGroup then
    local redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.BPMission)
    NewRedDotMgr:UpdateUI(weekGroup.Tab, redDotData.redDotType, redDotData.redDotNum)
  end
  local challengeGroup = self.TabGroup[2]
  if challengeGroup then
    local redDotData = NewRedDotMgr:GetRedDotData(NewRedDotConst.E_DataType.BpChallenge)
    NewRedDotMgr:UpdateUI(challengeGroup.Tab, redDotData.redDotType, redDotData.redDotNum)
  end
end

function MiniUIBattlePassView:setHaveReward(isHave)
  self.havereward_controller:setSelectedIndex(isHave and 1 or 0)
end

function MiniUIBattlePassView:onUpdateRedDot(dataType, redDotType, redDotNum)
  local E_DataType = NewRedDotConst.E_DataType
  if dataType == E_DataType.BpReward then
    NewRedDotMgr:UpdateUI(self.btn_clainall, redDotType, redDotNum)
    if self.TabGroup[4] then
      NewRedDotMgr:UpdateUI(self.TabGroup[4].Tab, redDotType, redDotNum)
      local oldTab = getglobal("NewBattlePassTab4")
      NewRedDotMgr:UpdateOldUI(oldTab, redDotType, redDotNum)
    end
  elseif dataType == E_DataType.BPMission then
    if self.TabGroup[3] then
      NewRedDotMgr:UpdateUI(self.TabGroup[3].Tab, redDotType, redDotNum)
      local oldTab = getglobal("NewBattlePassTab3")
      NewRedDotMgr:UpdateOldUI(oldTab, redDotType, redDotNum)
    end
  elseif dataType == E_DataType.BpChallenge and self.TabGroup[2] then
    NewRedDotMgr:UpdateUI(self.TabGroup[2].Tab, redDotType, redDotNum)
    local oldTab = getglobal("NewBattlePassTab2")
    NewRedDotMgr:UpdateOldUI(oldTab, redDotType, redDotNum)
  end
end
