if not loadwwwcache then
  return
end
local class = loadwwwcache("class")
loadwwwcache("ui.base")
class.define("UnlockRoleShowFrame", {
  OnInit = function(self)
    self:refresh({
      ConfirmBtn = {
        OnClick = function(this)
          print("\232\167\163\233\148\129\232\167\146\232\137\178\233\157\162\230\157\191click")
          self:Close()
        end
      }
    })
    self:hook("UnlockRoleShowFrameConfirmBtn_OnClick", "ConfirmBtn.OnClick")
  end
}, class.BaseUI)
class.define("StoreFrame", {
  OnInit = function(self)
    self:refresh({
      Role = {
        UseBtn = {
          OnClick = function(this)
            local ctx = self:ctx("Store")
            local t_StorePlayerIndices = ctx.t_StorePlayerIndices
            local CurSelectStoreRoleIndex = ctx.CurSelectStoreRoleIndex
            local model = t_StorePlayerIndices[CurSelectStoreRoleIndex]
            ShowNoTransparentLoadLoop()
            local code = AccountManager:useRoleModel(model)
            if code == ErrorCode.OK then
              if ClientCurGame and ClientCurGame:isInGame() then
                local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), AccountManager:getRoleSkinModel())
                CurMainPlayer:changePlayerModel(index)
              end
              local geniusLv = AccountManager:getAccountData():getGenuisLv(model)
              local roleDef = DefMgr:getRoleDef(model, geniusLv)
              if 0 < geniusLv then
                ShowGameTips(GetS(3599, roleDef.Name, roleDef.GeniusName), 3)
              else
                ShowGameTips(GetS(615, roleDef.Name), 3)
              end
            else
              ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
            end
            HideNoTransparentLoadLoop()
            UpdateStoreRole(false)
          end
        },
        ActivateBtn = {
          OnClick = function(this)
            local ctx = self:ctx("Store")
            print("onclick Activate Role", ctx)
            local t_StorePlayerIndices = ctx.t_StorePlayerIndices
            local CurSelectStoreRoleIndex = ctx.CurSelectStoreRoleIndex
            if 0 < CurSelectStoreRoleIndex and CurSelectStoreRoleIndex <= #t_StorePlayerIndices then
              local model = t_StorePlayerIndices[CurSelectStoreRoleIndex]
              local genuisLv = AccountManager:getAccountData():getGenuisLv(model)
              local roleDef = DefMgr:getRoleDef(model, genuisLv)
              local nextLvDef = DefMgr:getRoleDef(model, genuisLv + 1)
              if nextLvDef ~= nil then
                local needNum = nextLvDef.ULConsumeValue
                if nextLvDef.ULConsumeType == 1 or nextLvDef.ULConsumeType == 3 then
                  local hasNum = AccountManager:getAccountData():getAccountItemNum(nextLvDef.ULConsumeID)
                  if needNum <= hasNum then
                    local itemDef = DefMgr:getItemDef(nextLvDef.ULConsumeID)
                    if itemDef ~= nil then
                      local roleName = nextLvDef.Name .. nextLvDef.GeniusLv .. (GetS(6064) ~= "" and GetS(6064) or "\231\186\167\229\164\169\232\181\139")
                      local text = GetS(3803, itemDef.Name, needNum, roleName)
                      local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3804), -4, needNum, needNum, nextLvDef.ULConsumeID)
                      if result == "ok" then
                        print("UnlockRole By Item", result)
                        self:UnlockRole(nextLvDef, 0)
                      end
                    end
                  elseif nextLvDef.ULConsumeType == 1 then
                    local itemDef = DefMgr:getItemDef(nextLvDef.ULConsumeID)
                    if itemDef ~= nil then
                      local lackNum = (needNum - hasNum) * nextLvDef.Ratio
                      local lackItemNum = needNum - hasNum
                      local text = GetS(621, itemDef.Name, lackItemNum)
                      local type = 3
                      if 0 < genuisLv then
                        text = GetS(622, itemDef.Name, lackItemNum)
                        type = 4
                      end
                      print(" new ui ActivateBtn get StoreMsgboxFrame")
                      local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(type, text, GetS(609), nextLvDef.ULConsumeID, lackNum, needNum)
                      if result == "ok" then
                        print("UnlockRole By Item&MiniCoins", result)
                        if lackNum > AccountManager:getAccountData():getMiniCoin() then
                          local lackMiniNum = lackNum - AccountManager:getAccountData():getMiniCoin()
                          local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackMiniNum, lackNum)
                          if result == "ok" then
                            local str = model
                            if genuisLv == 0 then
                              if SetOpenStoreMsgBoxSrc then
                                SetOpenStoreMsgBoxSrc(2200, str)
                              end
                            elseif genuisLv == 1 and SetOpenStoreMsgBoxSrc then
                              SetOpenStoreMsgBoxSrc(2300, str)
                            end
                            StoreFrameMiniCoinBtn_OnClick()
                          end
                        else
                          self:UnlockRole(nextLvDef, lackNum)
                        end
                      end
                    end
                  else
                    local itemDef = DefMgr:getItemDef(nextLvDef.ULConsumeID)
                    if itemDef ~= nil then
                      local lackNum = (needNum - hasNum) * nextLvDef.Ratio
                      local text = nextLvDef.BuyTips
                      local type = 8
                      if nextLvDef.BuyTipsType == 2 then
                        type = 9
                      end
                      local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(type, text, GetS(609), nextLvDef.ULConsumeID, lackNum, needNum)
                      if result == "ok" and type == 8 then
                        HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
                      end
                    end
                  end
                elseif nextLvDef.ULConsumeType == 2 then
                  local hasNum = AccountManager:getAccountData():getMiniCoin()
                  if needNum <= hasNum then
                    local roleName = nextLvDef.Name .. nextLvDef.GeniusLv .. (GetS(6064) ~= "" and GetS(6064) or "\231\186\167\229\164\169\232\181\139")
                    local text = GetS(3803, GetS(74), needNum, roleName)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3804), -4, needNum, needNum, 10002)
                    if result == "ok" then
                      print("UnlockRole By MiniCoins", result)
                      self:UnlockRole(nextLvDef, needNum)
                    end
                  else
                    local lackNum = needNum - hasNum
                    local text = GetS(3597, lackNum)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
                    if result == "ok" then
                      local str = model
                      if genuisLv == 0 then
                        if SetOpenStoreMsgBoxSrc then
                          SetOpenStoreMsgBoxSrc(2200, str)
                        end
                      elseif genuisLv == 1 and SetOpenStoreMsgBoxSrc then
                        SetOpenStoreMsgBoxSrc(2300, str)
                      end
                      StoreFrameMiniCoinBtn_OnClick()
                    end
                  end
                end
              else
              end
            end
          end
        },
        BuyBtn = {
          OnClick = function(this)
            local ctx = self:ctx("Store")
            print("onclick Buy Role")
            local t_StorePlayerIndices = ctx.t_StorePlayerIndices
            local CurSelectStoreRoleIndex = ctx.CurSelectStoreRoleIndex
            local model = t_StorePlayerIndices[CurSelectStoreRoleIndex]
            local roleDef = DefMgr:getRoleDef(model, 0)
            if roleDef ~= nil then
              if roleDef.ULConsumeType == 1 or roleDef.ULConsumeType == 3 then
                local hasNum = AccountManager:getAccountData():getAccountItemNum(roleDef.ULConsumeID)
                local needNum = roleDef.ULConsumeValue
                if hasNum >= needNum then
                  local itemDef = DefMgr:getItemDef(roleDef.ULConsumeID)
                  if itemDef ~= nil then
                    local text = GetS(3801, itemDef.Name, needNum, roleDef.Name)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, roleDef.ULConsumeID)
                    if result == "ok" then
                      print("UnlockRole By Item", result)
                      self:UnlockRole(roleDef, 0)
                    end
                  end
                elseif roleDef.ULConsumeType == 1 then
                  local itemDef = DefMgr:getItemDef(roleDef.ULConsumeID)
                  if itemDef ~= nil then
                    local lackNum = (needNum - hasNum) * roleDef.Ratio
                    local lackItemNum = needNum - hasNum
                    local text = GetS(625, itemDef.Name, lackItemNum)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(2, text, GetS(609) .. "\239\188\154", roleDef.ULConsumeID, lackNum, needNum)
                    if result == "ok" then
                      print("UnlockRole By Item&MiniCoins", result)
                      if lackNum > AccountManager:getAccountData():getMiniCoin() then
                        local lackMiniNum = lackNum - AccountManager:getAccountData():getMiniCoin()
                        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackMiniNum, lackNum)
                        if result == "ok" then
                          local str = model
                          if SetOpenStoreMsgBoxSrc then
                            SetOpenStoreMsgBoxSrc(2100, str)
                          end
                          StoreFrameMiniCoinBtn_OnClick()
                        end
                      else
                        self:UnlockRole(roleDef, lackNum)
                      end
                    end
                  end
                else
                  local itemDef = DefMgr:getItemDef(roleDef.ULConsumeID)
                  if itemDef ~= nil then
                    local lackNum = (needNum - hasNum) * roleDef.Ratio
                    local text = GetS(5237)
                    local type = 8
                    if roleDef.BuyTipsType == 2 then
                      type = 9
                    end
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(type, text, GetS(609), roleDef.ULConsumeID, lackNum, needNum)
                    if result == "ok" and type == 8 then
                      HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
                    end
                  end
                end
              elseif roleDef.ULConsumeType == 2 then
                local hasNum = AccountManager:getAccountData():getMiniCoin()
                local needNum = roleDef.ULConsumeValue
                if hasNum >= needNum then
                  local text = GetS(3801, GetS(74), needNum, roleDef.Name)
                  local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, roleDef.ULConsumeID)
                  if result == "ok" then
                    print("UnlockRole By MiniCoins", result)
                    self:UnlockRole(roleDef, needNum)
                  end
                else
                  local itemDef = DefMgr:getItemDef(roleDef.ULConsumeID)
                  if itemDef ~= nil then
                    local lackNum = needNum - hasNum
                    local text = GetS(3597, lackNum)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
                    if result == "ok" then
                      local str = model
                      if SetOpenStoreMsgBoxSrc then
                        SetOpenStoreMsgBoxSrc(2100, str)
                      end
                      StoreFrameMiniCoinBtn_OnClick()
                    end
                  end
                end
              end
            end
          end
        }
      },
      Skin = {
        BuyDay1 = {
          OnClick = function(this)
            self:BuySkin("seven_days")
          end
        },
        BuyDay2 = {
          OnClick = function(this)
            self:BuySkin("thirty_days")
          end
        },
        BuyDay3 = {
          OnClick = function(this)
            self:BuySkin("forever")
          end
        },
        Use = {
          OnClick = function(this)
            local ctx = self:ctx("Store")
            print("onclick Use Skin")
            local t_CanShowSkinDef = ctx.t_CanShowSkinDef
            local CurSelectStoreSkinIndex = ctx.CurSelectStoreSkinIndex
            local useName = getglobal("StoreFrameSkinUseBtnName")
            if string.find(useName:GetText(), GetS(3018)) then
              if AccountManager:useRoleSkinModel(0) then
                if ClientCurGame and ClientCurGame:isInGame() then
                  local model = AccountManager:getRoleModel()
                  local index = CurMainPlayer:composePlayerIndex(model, AccountManager:getAccountData():getGenuisLv(model), AccountManager:getRoleSkinModel())
                  CurMainPlayer:changePlayerModel(index)
                end
                ShowGameTips(GetS(614), 3)
                UpdateStoreSkin(false)
              end
            else
              local roleModel = AccountManager:getRoleModel()
              local skinModel = t_CanShowSkinDef[CurSelectStoreSkinIndex].ID
              local skinDef = GetCanShowSkinDef(CurSelectStoreSkinIndex)
              if AccountManager:useRoleSkinModel(skinModel) then
                if ClientCurGame and ClientCurGame:isInGame() then
                  local model = AccountManager:getRoleModel()
                  local index = CurMainPlayer:composePlayerIndex(roleModel, AccountManager:getAccountData():getGenuisLv(roleModel), skinModel)
                  CurMainPlayer:changePlayerModel(index)
                end
                ShowGameTips(GetS(615, skinDef.Name), 3)
                UpdateStoreSkin(false)
              else
                ShowGameTips(GetS(3865), 3)
              end
            end
          end
        }
      },
      Prop = {
        Buy = {
          OnClick = function(this)
            print("onclick Buy Prop")
            local ctx = self:ctx("Store")
            local BuyItemIndex = ctx.BuyItemIndex
            local t_PropList = ctx.t_PropList
            if BuyItemIndex <= #t_PropList then
              local propDef = t_PropList[BuyItemIndex]
              local needNum = propDef.Cost
              if propDef.CurrencyType == "JEWEL" then
                local hasNum = AccountManager:getAccountData():getMiniCoin()
                if needNum <= hasNum then
                  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
                    DefMgr:getItemDef(propDef.ID).ID
                  }) then
                    StashIsFullTips()
                    return
                  end
                  ShowNoTransparentLoadLoop()
                  local code = AccountManager:getAccountData():notifyServerBuyItem(propDef.ProductID)
                  if code == ErrorCode.OK then
                    ShowGameTips(GetS(131), 3)
                    UpdateMiniCoinChange()
                    local itemDef = DefMgr:getItemDef(propDef.ID)
                    local name = "\232\180\173\228\185\176" .. itemDef.Name
                    StatisticsTools:expenseMiniCoin(name, 1, needNum)
                    AddBuyPropTag(itemDef.ID)
                    if propDef.PurchaseLimitID > 0 then
                      local aleadayNum = AccountManager:getAccountData():getAlreadyBuyNum(propDef.PurchaseLimitID)
                      if SelectStoreType == 4 then
                        LoadPropList()
                        UpdateStoreProp()
                      end
                      if aleadayNum >= propDef.BuyNum then
                        getglobal("BuyItemFrame"):Hide()
                      end
                    end
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                  HideNoTransparentLoadLoop()
                else
                  local lackNum = needNum - hasNum
                  local text = GetS(3597, lackNum)
                  local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
                  if result == "ok" then
                    local str = propDef.ProductID
                    if propDef.ProductID == 1 then
                      if SetOpenStoreMsgBoxSrc then
                        SetOpenStoreMsgBoxSrc(4000, str)
                      end
                    elseif propDef.ProductID == 2 then
                      if SetOpenStoreMsgBoxSrc then
                        SetOpenStoreMsgBoxSrc(4001, str)
                      end
                    elseif propDef.ProductID == 3 then
                      if SetOpenStoreMsgBoxSrc then
                        SetOpenStoreMsgBoxSrc(4002, str)
                      end
                    elseif propDef.ProductID == 4 and SetOpenStoreMsgBoxSrc then
                      SetOpenStoreMsgBoxSrc(4003, str)
                    end
                    StoreFrameMiniCoinBtn_OnClick()
                  end
                end
              elseif propDef.CurrencyType == "STAR" then
                local hasNum = math.floor(MainPlayerAttrib:getExp() / EXP_STAR_RATIO)
                if needNum <= hasNum then
                  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
                    DefMgr:getItemDef(propDef.ID).ID
                  }) then
                    StashIsFullTips()
                    return
                  end
                  AccountManager:getAccountData():addAccountItem(propDef.ID, propDef.Num)
                  ShowGameTips(GetS(627), 3)
                  if propDef.PurchaseLimitID > 0 then
                    AccountManager:getAccountData():addAlreadyBuyNum(propDef.PurchaseLimitID, 1)
                    local aleadayNum = AccountManager:getAccountData():getAlreadyBuyNum(propDef.PurchaseLimitID)
                    if SelectStoreType == 4 then
                      LoadPropList()
                      UpdateStoreProp()
                    end
                    if aleadayNum >= propDef.BuyNum then
                      getglobal("BuyItemFrame"):Hide()
                    end
                  else
                  end
                end
              end
            end
          end
        }
      },
      Ride = {
        Buy = {
          OnClick = function(this)
            print("onclick Buy Ride")
            local ctx = self:ctx("Store")
            local CurSelectRideIndex = ctx.CurSelectRideIndex
            local t_RideHorseID = ctx.t_RideHorseID
            local horseId = t_RideHorseID[CurSelectRideIndex]
            local level = AccountManager:getAccountData():getHorseLevel(horseId)
            local type = 1
            local tips = ""
            if level == -1 then
              level = 1
              tips = GetS(3033)
              statisticsTips = "\232\167\163\233\148\129"
            else
              level = level + 1
              type = 2
              tips = GetS(187)
              statisticsTips = "\229\141\135\231\186\167"
            end
            local storeHorseDef = DefMgr:getStoreHorseByID(horseId + level)
            if storeHorseDef ~= nil then
              local needNum = storeHorseDef.UnlockNum
              if storeHorseDef.UnlockType == 1 or storeHorseDef.UnlockType == 3 then
                local hasNum = AccountManager:getAccountData():getAccountItemNum(storeHorseDef.UnlockItemID)
                if needNum <= hasNum then
                  local itemDef = DefMgr:getItemDef(storeHorseDef.UnlockItemID)
                  local monsterDef = DefMgr:getMonsterDef(storeHorseDef.BaseHorseID + level)
                  if itemDef ~= nil and monsterDef ~= nil then
                    local text = GetS(3801, itemDef.Name, needNum, monsterDef.Name)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, storeHorseDef.UnlockItemID)
                    if result == "ok" then
                      self:ConfirmBuyRide(storeHorseDef, statisticsTips, type, 0)
                    end
                  end
                elseif storeHorseDef.UnlockType == 1 then
                  local itemDef = DefMgr:getItemDef(storeHorseDef.UnlockItemID)
                  if itemDef ~= nil then
                    local lackNum = (needNum - hasNum) * storeHorseDef.Ratio
                    local lackItemNum = needNum - hasNum
                    local text = GetS(605, tips, itemDef.Name, lackItemNum)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(2, text, GetS(608) .. "\239\188\154", storeHorseDef.UnlockItemID, lackNum, needNum)
                    if result == "ok" then
                      if lackNum > AccountManager:getAccountData():getMiniCoin() then
                        local lackMiniNum = lackNum - AccountManager:getAccountData():getMiniCoin()
                        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackMiniNum, lackNum)
                        if result == "ok" then
                          StoreFrameMiniCoinBtn_OnClick()
                        end
                      else
                        self:ConfirmBuyRide(storeHorseDef, statisticsTips, type, lackNum)
                      end
                    end
                  end
                else
                  local itemDef = DefMgr:getItemDef(storeHorseDef.UnlockItemID)
                  if itemDef ~= nil then
                    local lackNum = (needNum - hasNum) * storeHorseDef.Ratio
                    local text = storeHorseDef.BuyTips
                    local type = 8
                    if storeHorseDef.BuyTipsType == 2 then
                      type = 9
                    end
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(type, text, GetS(609), storeHorseDef.UnlockItemID, lackNum, needNum)
                    if result == "ok" and type == 8 then
                      HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
                    end
                  end
                end
              elseif storeHorseDef.UnlockType == 2 then
                local hasNum = AccountManager:getAccountData():getMiniCoin()
                if needNum <= hasNum then
                  local monsterDef = DefMgr:getMonsterDef(storeHorseDef.BaseHorseID + level)
                  if monsterDef ~= nil then
                    local text = GetS(3801, GetS(74), needNum, monsterDef.Name)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002)
                    if result == "ok" then
                      self:ConfirmBuyRide(storeHorseDef, statisticsTips, type, needNum)
                    end
                  end
                else
                  local lackNum = needNum - hasNum
                  local text = GetS(466) .. "#cfde642" .. GetS(74) .. "\195\151" .. lackNum .. "#n\239\188\140" .. GetS(610)
                  local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
                  if result == "ok" then
                    StoreFrameMiniCoinBtn_OnClick()
                  end
                end
              end
            end
          end
        }
      },
      Stash = {
        Extract = {
          OnClick = function(this)
            print("onclick Extract Item")
            local ctx = self:ctx("Store")
            local CanExtractItem = ctx.CanExtractItem
            local ExtractItemIndexId = ctx.ExtractItemIndexId
            if CanExtractItem and 0 < ExtractItemIndexId then
              local itemDef = DefMgr:getItemDef(ExtractItemIndexId)
              local isUnLockItem = false
              if itemDef.Chip == 1 then
                local involvedDef = DefMgr:getItemDef(itemDef.InvolvedID)
                if involvedDef ~= nil and 0 < involvedDef.UnlockFlag then
                  isUnLockItem = true
                end
              end
              Log("itemDef.UseTarget=" .. itemDef.UseTarget)
              if itemDef.UseTarget == 7 then
                if itemDef.Icon and string.sub(itemDef.Icon, 1, 2) == "hf" then
                  ShowNoTransparentLoadLoop()
                  
                  local function cb_(ret_)
                    if AccountManager:data_update() == 0 then
                      if ret_.ret == 0 then
                        ShowGameTips(GetS(5296), 3)
                      elseif ret_.ret == 2 then
                        ShowGameTips(GetS(5295, ret_.add or 1), 3)
                      elseif ret_.ret == 5 then
                        ShowGameTips(GetS(5346), 3)
                      else
                        ShowGameTips(GetS(3474), 3)
                        num = 0
                      end
                      if not g_heads_frame_config_map then
                        g_heads_frame_config_map = loadwwwcache("res.HeadFrameDef")
                      end
                      if g_heads_frame_config_map[ExtractItemIndexId] then
                        local itemDef = DefMgr:getItemDef(ExtractItemIndexId)
                        local timeType = 2
                        if itemDef then
                          if g_heads_frame_config_map[ExtractItemIndexId].ExpireTimeType == 3 then
                            timeType = 1
                          end
                          statisticsGameEvent(62004, "%d", ExtractItemIndexId, "%lls", itemDef.Name, "%d", timeType, "%d", 1)
                        end
                      end
                      local num = AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId)
                      if num <= 0 then
                        getglobal("ExtractPropFrame"):Hide()
                      else
                        local numFont = getglobal("ExtractPropFrameNum")
                        numFont:SetText(num)
                      end
                      UpdateMiniBeanChange()
                      LoadStashPropList()
                      UpdateStashProp()
                    else
                      ShowGameTips(GetS(3474), 3)
                      getglobal("ExtractPropFrame"):Hide()
                    end
                    HideNoTransparentLoadLoop()
                  end
                  
                  ns_playercenter.func.WWW_try_open_head_frames(itemDef, cb_)
                else
                  StatisticsStashUseItem(ExtractItemIndexId, "\231\130\185\229\135\187\228\189\191\231\148\168")
                  ShowNoTransparentLoadLoop()
                  local code, list, cfg = AccountManager:getAccountData():notifyServerUseAccountItem(ExtractItemIndexId, 1)
                  if code == ErrorCode.OK then
                    StatisticsStashUseItem(ExtractItemIndexId, "\228\189\191\231\148\168\230\136\144\229\138\159")
                    LoadStashPropList()
                    UpdateStashProp()
                    local numFont = getglobal("ExtractPropFrameNum")
                    local num = AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId)
                    numFont:SetText(num)
                    UpdateMiniBeanChange()
                    if list and next(list) ~= nil then
                      getglobal("ExtractPropFrame"):Hide()
                      SetGameRewardFrameInfo(GetS(3160), list, "")
                    elseif cfg and next(cfg) ~= nil then
                      if cfg.Tag and cfg.Tag == 5 then
                        ShowGameTips(GetS(9252), 3)
                        getglobal("ExtractPropFrame"):Hide()
                      else
                        SetRoleSkinShow2UseItem(cfg.ExpireTimeType, cfg.SkinID)
                      end
                    elseif 0 >= AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId) then
                      getglobal("ExtractPropFrame"):Hide()
                    end
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                  HideNoTransparentLoadLoop()
                end
              elseif isUnLockItem then
                local hasNum = AccountManager:getAccountData():getAccountItemNum(itemDef.ID)
                local involvedDef = DefMgr:getItemDef(itemDef.InvolvedID)
                if hasNum < involvedDef.ChipNum then
                  local needNum = involvedDef.ChipNum
                  local lackNum = (needNum - hasNum) * involvedDef.ChipPrice
                  local text = GetS(670)
                  local replaceDef = DefMgr:getItemDef(involvedDef.ReplaceID)
                  if replaceDef ~= nil then
                    local lackItemNum = needNum - hasNum
                    local text = GetS(670, itemDef.Name, lackItemNum, replaceDef.Name)
                    local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(7, text, GetS(609), involvedDef.InvolvedID, lackNum, needNum, involvedDef.ReplaceID)
                    if result == "ok" then
                      print("unlock item by blend item")
                      local hasReplace = AccountManager:getAccountData():getAccountItemNum(involvedDef.ReplaceID)
                      if involvedDef.ReplaceID == 10000 then
                        hasReplace = AccountManager:getAccountData():getMiniBean()
                        local canUnlock = false
                        if lackNum <= hasReplace then
                          canUnlock = true
                        elseif involvedDef.ReplaceID == 10000 then
                          local state = CheckMiniBean(lackNum)
                          if state == 1 then
                            canUnlock = true
                          elseif 1 < state then
                            return
                          end
                        end
                        if canUnlock then
                          print("new notifyServerUnlockItem", involvedDef.InvolvedID, involvedDef.ID)
                          if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
                            itemDef.ID
                          }) then
                            StashIsFullTips()
                            return
                          end
                          ShowNoTransparentLoadLoop()
                          local code = AccountManager:getAccountData():notifyServerUnlockItem(involvedDef.InvolvedID, involvedDef.ID)
                          if code == ErrorCode.OK then
                            local t_GetItems = {
                              {
                                id = involvedDef.ID
                              }
                            }
                            SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
                            LoadStashPropList()
                            UpdateStashProp()
                            getglobal("ExtractPropFrame"):Hide()
                            GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
                            if involvedDef.ReplaceID == 10000 then
                              UpdateMiniBeanChange()
                            end
                            local costName = "\233\129\147\229\133\183\229\138\160" .. replaceDef.Name
                            StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", involvedDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", costName)
                          else
                            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                          end
                          HideNoTransparentLoadLoop()
                        else
                          local text = string.gsub(GetS(702), "@ItemName", replaceDef.Name)
                          ShowGameTips(text, 3)
                          if involvedDef.ReplaceID == 10000 then
                            getglobal("BeanConvertFrame"):Show()
                            local str = involvedDef.ID
                            if SetStatisticRechargeSrc then
                              SetStatisticRechargeSrc(4800, str)
                            end
                          end
                        end
                      end
                    end
                  end
                else
                  if AccountManager.itemlist_can_add and not AccountManager:itemlist_can_add({
                    itemDef.ID
                  }) then
                    StashIsFullTips()
                    return
                  end
                  ShowNoTransparentLoadLoop()
                  local code = AccountManager:getAccountData():notifyServerUnlockItem(itemDef.ID)
                  if code == ErrorCode.OK then
                    local t_GetItems = {
                      {
                        id = involvedDef.ID
                      }
                    }
                    SetGameRewardFrameInfo(GetS(4892), t_GetItems, GetS(4891))
                    LoadStashPropList()
                    UpdateStashProp()
                    getglobal("ExtractPropFrame"):Hide()
                    GetMusicManager():PlaySound2D("sounds/ui/info/book_unlock.ogg", 1)
                    StatisticsTools:gameEvent("ItemUnlockEvent", "\229\155\190\233\137\180\232\167\163\233\148\129", itemDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183")
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                  HideNoTransparentLoadLoop()
                end
              elseif 0 < AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId) and ClientBackpack:enoughGridForItem(ExtractItemIndexId, 1) then
                ShowNoTransparentLoadLoop()
                local code = AccountManager:getAccountData():notifyServerConsumeItem(ExtractItemIndexId, 1)
                if code == ErrorCode.OK then
                  if AccountManager:getMultiPlayer() == 0 or IsRoomOwner() then
                    print("new extract host")
                    if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
                      CurMainPlayer:gainItems(ExtractItemIndexId, 1)
                    end
                  else
                    print("new extract player")
                    if CurMainPlayer and ClientCurGame and ClientCurGame:isInGame() then
                      CurMainPlayer:takeAccountItemsToHost(ExtractItemIndexId, 1)
                    end
                  end
                  LoadStashPropList()
                  UpdateStashProp()
                  local numFont = getglobal("ExtractPropFrameNum")
                  local num = AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId)
                  ShowGameTips(GetS(132), 3)
                  numFont:SetText(num)
                  if 0 >= AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId) then
                    getglobal("ExtractPropFrame"):Hide()
                  end
                  if AddExtractPropTag then
                    AddExtractPropTag(ExtractItemIndexId)
                  end
                else
                  ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                end
                HideNoTransparentLoadLoop()
              elseif not ClientBackpack:enoughGridForItem(ExtractItemIndexId, 1) then
                ShowGameTips(GetS(3678), 3)
              end
              SearchMgr.UseStashItem(itemDef)
            else
              getglobal("ExtractPropFrame"):Hide()
              local itemDef = DefMgr:getItemDef(ExtractItemIndexId)
              local gameType = AccountManager:getMultiPlayer()
              if itemDef and itemDef.CanExtract == 2 and gameType == 2 then
                ShowGameTips(GetS(1345))
              end
            end
          end
        },
        UseAll = {
          OnClick = function(this)
            print("onclick UseAll Item")
            local ctx = self:ctx("Store")
            local CanExtractItem = ctx.CanExtractItem
            local ExtractItemIndexId = ctx.ExtractItemIndexId
            local ExtractItemNum = AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId)
            local t_UseAllReward_list = {}
            if CanExtractItem and 0 < ExtractItemIndexId then
              local itemDef = DefMgr:getItemDef(ExtractItemIndexId)
              local isUnLockItem = false
              if itemDef.Chip == 1 then
                local involvedDef = DefMgr:getItemDef(itemDef.InvolvedID)
                if involvedDef ~= nil and 0 < involvedDef.UnlockFlag then
                  isUnLockItem = true
                end
              end
              Log("itemDef.UseTarget=" .. itemDef.UseTarget)
              if itemDef.UseTarget == 7 then
                if itemDef.Icon and string.sub(itemDef.Icon, 1, 2) == "hf" then
                  ShowNoTransparentLoadLoop()
                  
                  local function cb_(ret_)
                    if AccountManager:data_update() == 0 then
                      if ret_.ret == 0 then
                        ShowGameTips(GetS(5296), 3)
                      elseif ret_.ret == 2 then
                        ShowGameTips(GetS(5295, ret_.add or 1), 3)
                      elseif ret_.ret == 5 then
                        ShowGameTips(GetS(5346), 3)
                      else
                        ShowGameTips(GetS(3474), 3)
                        num = 0
                      end
                      local num = AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId)
                      if num <= 0 then
                        getglobal("ExtractPropFrame"):Hide()
                      else
                        local numFont = getglobal("ExtractPropFrameNum")
                        numFont:SetText(num)
                      end
                      UpdateMiniBeanChange()
                      LoadStashPropList()
                      UpdateStashProp()
                    else
                      ShowGameTips(GetS(3474), 3)
                      getglobal("ExtractPropFrame"):Hide()
                    end
                    HideNoTransparentLoadLoop()
                  end
                  
                  ns_playercenter.func.WWW_try_open_head_frames(itemDef, cb_, true)
                else
                  StatisticsStashUseItem(ExtractItemIndexId, "\231\130\185\229\135\187\228\189\191\231\148\168")
                  ShowNoTransparentLoadLoop()
                  local code, list, cfg = AccountManager:getAccountData():notifyServerUseAccountItem(ExtractItemIndexId, ExtractItemNum)
                  if code == ErrorCode.OK then
                    StatisticsStashUseItem(ExtractItemIndexId, "\228\189\191\231\148\168\230\136\144\229\138\159")
                    UpdateMiniBeanChange()
                    if list and next(list) ~= nil then
                      getglobal("ExtractPropFrame"):Hide()
                      for i = 1, #list do
                        table.insert(t_UseAllReward_list, {
                          id = list[i].id,
                          num = list[i].num
                        })
                      end
                      SetGameRewardFrameInfo(GetS(3160), t_UseAllReward_list, "")
                    elseif cfg and next(cfg) ~= nil then
                      if cfg.Tag and cfg.Tag == 5 then
                        ShowGameTips(GetS(9252), 3)
                        getglobal("ExtractPropFrame"):Hide()
                      else
                        SetRoleSkinShow2UseItem(cfg.ExpireTimeType, cfg.SkinID, ExtractItemNum)
                      end
                    elseif AccountManager:getAccountData():getAccountItemNum(ExtractItemIndexId) <= 0 then
                      getglobal("ExtractPropFrame"):Hide()
                    end
                    LoadStashPropList()
                    UpdateStashProp()
                  else
                    ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
                  end
                  HideNoTransparentLoadLoop()
                end
              end
            end
          end
        },
        Recovery = {
          OnClick = function(this)
            getglobal("StoreItemRecycleFrame"):Hide()
            local itemId = getglobal("StoreItemRecycleFrame"):GetClientID()
            print("onclick recovery item:" .. itemId)
            local recycleDef = DefMgr:getRecycleDef(itemId)
            if recycleDef == nil then
              return
            end
            local itemDef = DefMgr:getItemDef(itemId)
            local hasNum = AccountManager:getAccountData():getAccountItemNum(itemId)
            if itemDef ~= nil and itemDef.Quality == 3 then
              local text = GetS(3805, itemDef.Name)
              StoreMsgBox(6, text, GetS(886), itemId, hasNum, hasNum)
              getglobal("StoreMsgboxFrame"):SetClientUserData(0, itemId)
              getglobal("StoreMsgboxFrame"):SetClientString("\231\161\174\232\174\164\229\155\158\230\148\182")
              local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(6, text, GetS(886), itemId, hasNum, hasNum)
              if result == "ok" then
                self:RecycleItem(itemId)
                SearchMgr.UseStashItem(itemDef)
              end
            else
              self:RecycleItem(itemId)
              SearchMgr.UseStashItem(itemDef)
            end
          end
        }
      }
    })
    self:hook("StoreFrameRoleUseBtn_OnClick();", "Role.UseBtn.OnClick")
    self:hook("StoreFrameRoleActivate_OnClick();", "Role.ActivateBtn.OnClick")
    self:hook("StoreFrameRoleBuyBtn_OnClick();", "Role.BuyBtn.OnClick")
    self:hook("StoreFrameSkinBuyDay1Btn_OnClick();", "Skin.BuyDay1.OnClick")
    self:hook("StoreFrameSkinBuyDay2Btn_OnClick();", "Skin.BuyDay2.OnClick")
    self:hook("StoreFrameSkinBuyDay3Btn_OnClick();", "Skin.BuyDay3.OnClick")
    self:hook("StoreFrameSkinUseBtn_OnClick();", "Skin.Use.OnClick")
    self:hook("BuyItemFrameBuyBtn_OnClick();", "Prop.Buy.OnClick")
    self:hook("StoreFrameRideUnLockBtn_OnClick();", "Ride.Buy.OnClick")
    self:hook("StoreFrameRideUpLvBtn_OnClick();", "Ride.Buy.OnClick")
    self:hook("ExtractPropFrameConfirmBtn_OnClick();", "Stash.Extract.OnClick")
    self:hook("ExtractPropFrameUseAllBtn_OnClick();", "Stash.UseAll.OnClick")
    self:hook("StoreItemRecycleFrameRightBtn_OnClick();", "Stash.Recovery.OnClick")
  end,
  BuySkin = function(self, type)
    local ctx = self:ctx("Store")
    print("onclick Buy Skin" .. type)
    local t_CanShowSkinDef = ctx.t_CanShowSkinDef
    local CurSelectStoreSkinIndex = ctx.CurSelectStoreSkinIndex
    local skinModel = t_CanShowSkinDef[CurSelectStoreSkinIndex].ID
    local skinTime = AccountManager:getAccountData():getSkinTime(skinModel)
    if skinTime < 0 then
      ShowGameTips(GetS(3119), 3)
      return
    end
    local skinDef = GetCanShowSkinDef(CurSelectStoreSkinIndex)
    if skinDef ~= nil then
      local hasNum = 0
      local needNum = 0
      local costType = 0
      local days = 0
      local tips = ""
      if type == "seven_days" then
        costType = skinDef.MoneyType[0]
        needNum = skinDef.Price[0]
        days = skinDef.UseDays[0]
        tips = days .. GetS(3118)
        type = 0
      elseif type == "thirty_days" then
        costType = skinDef.MoneyType[1]
        needNum = skinDef.Price[1]
        days = skinDef.UseDays[1]
        tips = days .. GetS(3118)
        type = 1
      elseif type == "forever" then
        costType = skinDef.MoneyType[2]
        needNum = skinDef.Price[2]
        days = skinDef.UseDays[2]
        tips = GetS(611)
        type = 2
      end
      if costType == 0 then
        hasNum = AccountManager:getAccountData():getMiniCoin()
      elseif costType == 1 then
      else
        hasNum = AccountManager:getAccountData():getAccountItemNum(costType)
      end
      if needNum <= hasNum then
        local costName, costId
        if costType == 0 then
          costName = GetS(74)
          costId = 10002
        elseif costType == 1 then
        else
          local itemDef = DefMgr:getItemDef(costType)
          if itemDef == nil then
            return
          end
          costName = itemDef.Name
          costId = costType
        end
        local skinName = t_CanShowSkinDef[CurSelectStoreSkinIndex].Name .. "(" .. tips .. ")"
        local text = GetS(3801, costName, needNum, skinName)
        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, costId)
        if result == "ok" then
          ShowNoTransparentLoadLoop()
          local code = AccountManager:getAccountData():notifyServerBuySkin(skinModel, type)
          if code == ErrorCode.OK then
            local costType = 0
            local needNum = 0
            local days = 0
            local tips = ""
            if type == 0 then
              costType = skinDef.MoneyType[0]
              needNum = skinDef.Price[0]
              days = skinDef.UseDays[0]
              tips = days .. "\229\164\169"
            elseif type == 1 then
              costType = skinDef.MoneyType[1]
              needNum = skinDef.Price[1]
              days = skinDef.UseDays[1]
              tips = days .. "\229\164\169"
            elseif type == 2 then
              costType = skinDef.MoneyType[2]
              needNum = skinDef.Price[2]
              days = skinDef.UseDays[2]
              tips = "\230\176\184\228\185\133"
            end
            UpdateStoreSkin(false)
            UpdateMiniCoinChange()
            SetBuyRoleSkinShowFrameInfo(days)
            local name = "\232\180\173\228\185\176" .. t_CanShowSkinDef[CurSelectStoreSkinIndex].Name .. tips
            local name1 = "\232\180\173\228\185\176\231\154\174\232\130\164"
            local content1 = t_CanShowSkinDef[CurSelectStoreSkinIndex].Name .. tips
            local name2 = "\232\180\173\228\185\176\230\182\136\232\128\151"
            if costType == 0 then
              StatisticsTools:expenseMiniCoin(name, 1, needNum)
              StatisticsTools:gameEvent("StoreSkinEvent", name1, content1, name2, "\232\191\183\228\189\160\229\184\129")
            elseif constType == 1 then
            else
              StatisticsTools:gameEvent("StoreSkinEvent", name1, content1, name2, "\233\129\147\229\133\183")
            end
          else
            ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
          end
          HideNoTransparentLoadLoop()
        end
      elseif costType == 0 then
        local lackMiniNum = needNum - hasNum
        local cost, buyNum = GetPayRealCost(lackMiniNum)
        local text = GetS(3597, lackMiniNum)
        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackMiniNum, needNum)
        if result == "ok" then
          local skinName = t_CanShowSkinDef[CurSelectStoreSkinIndex].Name .. "(" .. tips .. ")"
          local str = skinModel
          if (type == 1 or type == 2) and SetOpenStoreMsgBoxSrc then
            SetOpenStoreMsgBoxSrc(2000, str)
          end
          StoreFrameMiniCoinBtn_OnClick()
        end
      else
        local lackMiniNum = needNum - hasNum
        local text = skinDef.BuyTips
        local boxType = 8
        if skinDef.BuyTipsType == 2 then
          boxType = 9
        end
        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(boxType, text, GetS(609), skinDef.MoneyType[type], lackMiniNum, needNum)
        if result == "ok" and boxType == 8 then
          print("requestChestTreeReq")
          HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
        end
      end
    end
  end,
  ConfirmBuyRide = function(self, storeHorseDef, statisticsTips, type, miniCoinsNum)
    print("new ConfirmBuyRide")
    ShowNoTransparentLoadLoop()
    local code = AccountManager:getAccountData():notifyServerUnlockHorse(storeHorseDef.BaseHorseID, storeHorseDef.Level)
    if code == ErrorCode.OK then
      UpdateStoreRide(false)
      SetBuyRideShowFrame(storeHorseDef, type)
      local monsterDef = DefMgr:getMonsterDef(storeHorseDef.BaseHorseID + storeHorseDef.Level)
      if monsterDef ~= nil then
        local costName = "\233\129\147\229\133\183"
        local name = statisticsTips .. monsterDef.Name
        if storeHorseDef.UnlockType == 1 then
          if miniCoinsNum and 0 < miniCoinsNum then
            costName = "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129"
            StatisticsTools:expenseMiniCoin(name, 1, miniCoinsNum)
            UpdateMiniCoinChange()
          end
        elseif storeHorseDef.UnlockType == 2 then
          StatisticsTools:expenseMiniCoin(name, 1, miniCoinsNum)
          costName = "\232\191\183\228\189\160\229\184\129"
          UpdateMiniCoinChange()
        end
        local name1 = statisticsTips .. "\229\157\144\233\170\145"
        local name2 = statisticsTips .. "\230\182\136\232\128\151"
        StatisticsTools:gameEvent("StoreRideEvent", name1, monsterDef.Name, name2, costName)
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
    HideNoTransparentLoadLoop()
  end,
  UnlockRole = function(self, roleDef, miniCoinsNum)
    if roleDef == nil then
      return
    end
    local ctx = self:ctx("Store")
    local genuisLv = AccountManager:getAccountData():getGenuisLv(roleDef.Model)
    ShowNoTransparentLoadLoop()
    local code = AccountManager:getAccountData():notifyServerUnlockRole(roleDef.Model, genuisLv + 1)
    if code == ErrorCode.OK then
      UpdateStoreRole(false)
      local costName = "\233\129\147\229\133\183"
      if miniCoinsNum and 0 < miniCoinsNum then
        if roleDef.ULConsumeType == 2 then
          costName = "\232\191\183\228\189\160\229\184\129"
        end
        costName = "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129"
        UpdateMiniCoinChange()
      end
      local purchaseEvent = ""
      if genuisLv == -1 then
        SetUnlockRoleShowFremInfo(1)
        purchaseEvent = "\232\167\163\233\148\129" .. roleDef.Name
        StatisticsTools:gameEvent("StoreRoleEvent", "\232\167\163\233\148\129\232\167\146\232\137\178", roleDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", costName)
      else
        if genuisLv == 0 then
          SetUnlockRoleShowFremInfo(2)
        else
          SetUnlockRoleShowFremInfo(3)
        end
        purchaseEvent = "\230\191\128\230\180\187" .. roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
        local content1 = roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
        StatisticsTools:gameEvent("StoreRoleEvent", "\230\191\128\230\180\187\229\164\169\232\181\139", content1, "\230\191\128\230\180\187\230\182\136\232\128\151", costName)
      end
      if miniCoinsNum and 0 < miniCoinsNum then
        StatisticsTools:expenseMiniCoin(purchaseEvent, 1, miniCoinsNum)
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
    HideNoTransparentLoadLoop()
  end,
  MiniCoinReplaceUpgradeGenuisLv = function(self, model)
    local ctx = self:ctx("Store")
    local genuisLv = AccountManager:getAccountData():getGenuisLv(model)
    local roleDef = DefMgr:getRoleDef(model, genuisLv + 1)
    if roleDef ~= nil then
      local hasNum = AccountManager:getAccountData():getAccountItemNum(roleDef.ULConsumeID)
      local needNum = roleDef.ULConsumeValue
      local lackMiniNum = (needNum - hasNum) * roleDef.Ratio
      if lackMiniNum <= AccountManager:getAccountData():getMiniCoin() then
        local getGenuisLv = AccountManager:getAccountData():getGenuisLv(model)
        ShowNoTransparentLoadLoop()
        local code = AccountManager:getAccountData():notifyServerUnlockRole(model, getGenuisLv + 1)
        if code == ErrorCode.OK then
          UpdateStoreRole(false)
          UpdateMiniCoinChange()
          if genuisLv == 0 then
            SetUnlockRoleShowFremInfo(2)
          else
            SetUnlockRoleShowFremInfo(3)
          end
          getglobal("UnlockRoleShowFrame"):Show()
          local name = "\230\191\128\230\180\187" .. roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
          StatisticsTools:expenseMiniCoin(name, 1, lackMiniNum)
          local content1 = roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
          StatisticsTools:gameEvent("StoreRoleEvent", "\230\191\128\230\180\187\229\164\169\232\181\139", content1, "\230\191\128\230\180\187\230\182\136\232\128\151", "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129")
        else
          ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
        end
        HideNoTransparentLoadLoop()
      else
        local lackNum = lackMiniNum - AccountManager:getAccountData():getMiniCoin()
        local text = GetS(3597, lackNum)
        local result = self.root:get("StoreMsgboxFrame"):StoreMsgBox(1, text, GetS(456), -1, lackNum, lackMiniNum)
        if result == "ok" then
          StoreFrameMiniCoinBtn_OnClick()
        end
      end
    else
    end
  end,
  RecycleItem = function(self, itemId)
    print("new store stash RecycleItem")
    local recycleDef = DefMgr:getRecycleDef(itemId)
    if recycleDef == nil then
      return
    end
    local hasNum = AccountManager:getAccountData():getAccountItemNum(itemId)
    local code = AccountManager:getAccountData():notifyServerOpItemReclaim(itemId, hasNum)
    if code == ErrorCode.OK then
      local getText = ""
      local hasGetExp = false
      for i = 1, Max_Recycle_Get do
        local GetItemDef = DefMgr:getItemDef(recycleDef.GetID[i - 1])
        if GetItemDef ~= nil and recycleDef.GetID[i - 1] > 0 then
          local num = recycleDef.GetNum[i - 1] * hasNum
          ShowGameTips(GetS(3800, GetItemDef.Name, num), 3)
          getText = getText .. GetItemDef.Name .. "\195\151" .. num .. "  "
          if recycleDef.GetID[i - 1] == 10001 then
            hasGetExp = true
          end
        end
      end
      LoadStashPropList()
      UpdateStashProp()
      UpdateMiniBeanChange()
      getglobal("ExtractPropFrame"):Hide()
      if hasGetExp and getglobal("HomeChestFrame"):IsShown() then
        HomeChestMgr:requestChestTreeReq(AccountManager:getUin())
      end
      local itemDef = DefMgr:getItemDef(itemId)
      if itemDef ~= nil then
        StatisticsTools:gameEvent("ItemRecycleEvent", "\233\129\147\229\133\183\229\155\158\230\148\182", itemDef.Name, "\229\155\158\230\148\182\232\142\183\229\190\151", getText)
      end
    else
      ShowGameTips(GetS(t_ErrorCodeToString[code]), 3)
    end
  end
}, class.BaseUI)
MiniLog("\229\138\160\232\189\189 store from luascript/ui")
