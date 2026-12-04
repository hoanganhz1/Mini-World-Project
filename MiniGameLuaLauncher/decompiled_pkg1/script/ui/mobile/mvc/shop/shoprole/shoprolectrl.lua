local ShopRoleCtrl = Class("ShopRoleCtrl", ClassList.UIBaseCtrl)

function ShopRoleCtrl:Create(param)
  return ClassList.ShopRoleCtrl.new(param)
end

function ShopRoleCtrl:Init(param)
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
end

function ShopRoleCtrl:Start()
  local LeftRotateView = self.view:GetLeftRotateView()
  LeftRotateView:setCameraWidthFov(30)
  LeftRotateView:setCameraLookAt(0, 220, -1200, 0, 128, 0)
  LeftRotateView:setActorPosition(0, 0, -320)
end

function ShopRoleCtrl:Refresh()
  local roleId = AccountManager:getRoleModel()
  local index = self.model:GetIndexByRoleId(roleId)
  self:SelectRole(index, true)
  self.view:UpdateRightBoxListView()
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "-", "view")
  local roleId = self.model:GetRoleId(self.model:GetCurSelectRoleIndex())
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "RoleIntro", "view", {standby1 = roleId})
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "ShareButton", "view", {standby1 = roleId})
end

function ShopRoleCtrl:Show()
  local curIndex = self.model:GetCurSelectRoleIndex()
  self.view:UpdateRoleLeftUI(self.model:GetRoleId(curIndex))
end

function ShopRoleCtrl:Hide()
  local curIndex = self.model:GetCurSelectRoleIndex()
  self.view:DetachView(self.model:GetRoleId(curIndex))
end

function ShopRoleCtrl:SelectRole(index, isItemLayout)
  print("ShopMountsCtrl:SelectRide: index = ", index)
  local curIndex = self.model:GetCurSelectRoleIndex()
  local roleId = self.model:GetRoleId(curIndex)
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "ChooseRole", "click", {slot = index, standby1 = roleId})
  self.view:DetachView(roleId)
  local isSwitchSuccess = self.view:UpdateRoleLeftUI(self.model:GetRoleId(index))
  if isSwitchSuccess then
    self.model:SetCurSelectRoleIndex(index)
    for i = 1, self.model:GetRoleIdListNum() do
      local roleCell = self.view:GetRightBoxListView():cellAtIndex(i - 1)
      if roleCell then
        local genuisLv = AccountManager:getAccountData():getGenuisLv(self.model:GetRoleIdList()[i])
        self.view:UpdateUseBtnState(genuisLv, self.model:GetRoleIdList()[i], roleCell)
      end
    end
    self.view:UpdateRoleCellHighLight(index, self:GetRoleCellCount())
  end
end

function ShopRoleCtrl:ShopRoleItemBtnClicked()
  print("ShopRoleCtrl:ShopRoleItemBtnClicked")
  local index = this:GetClientID()
  self:SelectRole(index + 1)
end

function ShopRoleCtrl:ShopRoleItemUseBtnClicked()
  print("ShopRoleCtrl:ShopRoleItemUseBtnClicked")
  local parentItem = this:GetParentFrame()
  local id = parentItem:GetClientID()
  id = id + 1
  local roleId = self.model:GetRoleId(id)
  if not roleId then
    return
  end
  local geniusLv = AccountManager:getAccountData():getGenuisLv(roleId)
  local roleDef = DefMgr:getRoleDef(roleId, geniusLv)
  print("id = " .. id .. ", roleId = " .. roleId)
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "RoleButton", "click", {slot = id, standby1 = roleId})
  if geniusLv == nil or geniusLv < 0 then
    print("Don`t Lock!!!")
    if geniusLv then
      print("geniusLv = " .. geniusLv)
    end
    return
  end
  local curSeatID = AccountManager:avatar_seat_current()
  if roleId == AccountManager:getRoleModel() and curSeatID == 0 then
    print("Have Used !!!")
    return
  end
  print("geniusLv = " .. geniusLv .. ", id = " .. id)
  if AccountManager:useRoleModel(roleId) then
    print("Use Successful!!!")
    if ClientCurGame and ClientCurGame:isInGame() then
      local index = CurMainPlayer:composePlayerIndex(roleId, AccountManager:getAccountData():getGenuisLv(roleId), AccountManager:getRoleSkinModel())
      local seatid = AccountManager:avatar_seat_current()
      if seatid and 0 < seatid then
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob(), tostring(seatid))
        end
      else
        local player = ClientCurGame:getPlayerByUin(AccountManager:getUin())
        if player then
          CurMainPlayer:changePlayerModel(index, player:getBody():getMutateMob())
        end
      end
    end
    if 0 < geniusLv then
      ShowGameTips(GetS(3599, roleDef.Name, roleDef.GeniusName), 3)
    else
      ShowGameTips(GetS(615, roleDef.Name), 3)
    end
    self:SelectRole(id, true)
    GetInst("UIManager"):GetCtrl("Shop"):ReSetAllHead()
  else
    Log("Use Failed!!!")
    ShowGameTips(GetS(3865), 3)
  end
end

function ShopRoleCtrl:ShopRoleLeftTipBtnClicked()
  print("ShopRoleCtrl:ShopRoleLeftTipBtnClicked")
  local curIndex = self.model:GetCurSelectRoleIndex()
  self.view:UpdateRoleTipFrameShowState(self.model:GetRoleId(curIndex))
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "RoleIntro", "click", {
    standby1 = self.model:GetRoleId(curIndex)
  })
end

function ShopRoleCtrl:ShopRoleLeftTipFrameClicked()
  this:Hide()
end

function ShopRoleCtrl:RoleRotateBtnMouseDown()
  self.rotateAngle = self.view:GetLeftRotateView():getRotateAngle()
end

function ShopRoleCtrl:RoleRotateBtnMouseMove()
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

function ShopRoleCtrl:ShopRoleLeftBuyBtnClicked()
  Log("ShopRoleCtrl:ShopRoleLeftBuyBtnClicked:")
  local curIndex = self.model:GetCurSelectRoleIndex()
  local model = self.model:GetRoleId(curIndex)
  local strCostName = ""
  if model then
    local roleDef = DefMgr:getRoleDef(model, 0)
    if roleDef ~= nil then
      if roleDef.ULConsumeType == 1 or roleDef.ULConsumeType == 3 then
        strCostName = roleDef.ULConsumeID
        local hasNum = AccountManager:getAccountData():getAccountItemNum(roleDef.ULConsumeID)
        local needNum = roleDef.ULConsumeValue
        if hasNum >= needNum then
          Log("1111!!!")
          local itemDef = ItemDefCsv:get(roleDef.ULConsumeID)
          if itemDef ~= nil then
            local text = GetS(3801, itemDef.Name, needNum, roleDef.Name)
            
            local function callBack(btnName, param)
              self:ConfirmUnlockRole(btnName, param)
            end
            
            StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, roleDef.ULConsumeID, callBack, model)
          end
        elseif roleDef.ULConsumeType == 1 then
          Log("2222!!!")
          local itemDef = ItemDefCsv:get(roleDef.ULConsumeID)
          if itemDef ~= nil then
            local lackNum = (needNum - hasNum) * roleDef.Ratio
            local lackItemNum = needNum - hasNum
            local text = GetS(625, itemDef.Name, lackItemNum)
            
            local function callBack(btnName, param)
              self:MiniCoinReplaceUnlockRole(btnName, param)
            end
            
            StoreMsgBox(2, text, GetS(609) .. "\239\188\154", roleDef.ULConsumeID, lackNum, needNum, nil, callBack, model)
          end
        else
          Log("3333!!!")
          local itemDef = ItemDefCsv:get(roleDef.ULConsumeID)
          if itemDef ~= nil then
            local lackNum = (needNum - hasNum) * roleDef.Ratio
            local text = roleDef.BuyTips
            local type = 8
            if roleDef.BuyTipsType == 2 then
              type = 9
            end
            StoreMsgBox(type, text, GetS(609), roleDef.ULConsumeID, lackNum, needNum)
            getglobal("StoreMsgboxFrame"):SetClientString("\233\129\147\229\133\183\228\184\141\232\182\179\229\137\141\229\190\128\229\174\182\229\155\173\232\142\183\229\143\150")
          end
        end
      elseif roleDef.ULConsumeType == 2 then
        Log("4444!!!")
        strCostName = GetS(74)
        local hasNum = AccountManager:getAccountData():getMiniCoin()
        local needNum = roleDef.ULConsumeValue
        if hasNum >= needNum then
          Log("5555!!!")
          local text = GetS(3801, GetS(74), needNum, roleDef.Name)
          
          local function callBack(btnName, param)
            self:ConfirmUnlockRole(btnName, param)
          end
          
          StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, roleDef.ULConsumeID, callBack, model)
        else
          Log("6666!!!")
          local itemDef = ItemDefCsv:get(roleDef.ULConsumeID)
          if itemDef ~= nil then
            local lackNum = needNum - hasNum
            local text = GetS(3597, lackNum)
            StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
            getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
          end
        end
      end
    end
  end
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "UnlockButton", "click", {standby1 = model, standby2 = "0"})
end

function ShopRoleCtrl:ShopRoleLeftActivateBtnClicked()
  Log("ShopRoleCtrl:ShopRoleLeftActivateBtnClicked:")
  local curIndex = self.model:GetCurSelectRoleIndex()
  local model = self.model:GetRoleId(curIndex)
  local strCostName = ""
  if model then
    local genuisLv = AccountManager:getAccountData():getGenuisLv(model)
    local nextLvDef = DefMgr:getRoleDef(model, genuisLv + 1)
    if nextLvDef ~= nil then
      local needNum = nextLvDef.ULConsumeValue
      if nextLvDef.ULConsumeType == 1 or nextLvDef.ULConsumeType == 3 then
        local hasNum = AccountManager:getAccountData():getAccountItemNum(nextLvDef.ULConsumeID)
        if needNum <= hasNum then
          local itemDef = ItemDefCsv:get(nextLvDef.ULConsumeID)
          if itemDef ~= nil then
            local roleName = nextLvDef.Name .. nextLvDef.GeniusLv .. GetS(6064)
            local text = GetS(3803, itemDef.Name, needNum, roleName)
            
            local function callBack(btnName, param)
              self:ConfirmUpGenuisLv(btnName, param)
            end
            
            StoreMsgBox(5, text, GetS(3804), -4, needNum, needNum, nextLvDef.ULConsumeID, callBack, model)
          end
        elseif nextLvDef.ULConsumeType == 1 then
          local itemDef = ItemDefCsv:get(nextLvDef.ULConsumeID)
          if itemDef ~= nil then
            local lackNum = (needNum - hasNum) * nextLvDef.Ratio
            local lackItemNum = needNum - hasNum
            local text = GetS(621, itemDef.Name, lackItemNum)
            local type = 3
            if 0 < genuisLv then
              text = GetS(622, itemDef.Name, lackItemNum)
              type = 4
            end
            
            local function callBack(btnName, param)
              self:MiniCoinReplaceUpgradeGenuisLv(btnName, param)
            end
            
            StoreMsgBox(type, text, GetS(609), nextLvDef.ULConsumeID, lackNum, needNum, nil, callBack, model)
          end
        else
          local itemDef = ItemDefCsv:get(nextLvDef.ULConsumeID)
          if itemDef ~= nil then
            local lackNum = (needNum - hasNum) * nextLvDef.Ratio
            local text = nextLvDef.BuyTips
            local type = 8
            if nextLvDef.BuyTipsType == 2 then
              type = 9
            end
            StoreMsgBox(type, text, GetS(609), nextLvDef.ULConsumeID, lackNum, needNum)
            getglobal("StoreMsgboxFrame"):SetClientString("\233\129\147\229\133\183\228\184\141\232\182\179\229\137\141\229\190\128\229\174\182\229\155\173\232\142\183\229\143\150")
          end
        end
      elseif nextLvDef.ULConsumeType == 2 then
        local hasNum = AccountManager:getAccountData():getMiniCoin()
        if needNum <= hasNum then
          Log("7777!!!")
          local roleName = nextLvDef.Name .. nextLvDef.GeniusLv .. GetS(6064)
          local text = GetS(3803, GetS(74), needNum, roleName)
          
          local function callBack(btnName, param)
            self:ConfirmUpGenuisLv(btnName, param)
          end
          
          StoreMsgBox(5, text, GetS(3804), -4, needNum, needNum, 10002, callBack, model)
        else
          Log("8888!!!")
          local lackNum = needNum - hasNum
          local text = GetS(3597, lackNum)
          StoreMsgBox(1, text, GetS(456), -1, lackNum, needNum)
          getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
        end
      end
    end
  end
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "UnlockButton", "click", {standby1 = model, standby2 = "1"})
end

function ShopRoleCtrl:ConfirmUnlockRole(btnName, modelId)
  if btnName == "right" and modelId then
    local model = modelId
    local roleDef = DefMgr:getRoleDef(model, 0)
    if roleDef ~= nil then
      local code = AccountManager:getAccountData():notifyServerUnlockRole(model)
      if 0 == code then
        if CheckActivityTriggerConfigEventContent(1005, roleDef.ID) then
          ActivityTriggerReportEvent(1005, 1, roleDef.ID)
        end
        self:SelectRole(self.model:GetCurSelectRoleIndex(), true)
        local param = {
          shareType = "role",
          model = model,
          type = 1
        }
        GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
        if roleDef.ULConsumeType == 2 then
          local needNum = roleDef.ULConsumeValue
          local name = "\232\167\163\233\148\129" .. roleDef.Name
          StatisticsTools:expenseMiniCoin(name, 1, needNum)
        end
        StatisticsTools:gameEvent("StoreRoleEvent", "\232\167\163\233\148\129\232\167\146\232\137\178", roleDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183")
      else
        ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
      end
    end
  end
end

function ShopRoleCtrl:ConfirmUpGenuisLv(btnName, modelId)
  Log("ConfirmUpGenuisLv:")
  if btnName == "right" and modelId then
    local model = modelId
    local genuisLv = AccountManager:getAccountData():getGenuisLv(model)
    local nextLvDef = DefMgr:getRoleDef(model, genuisLv + 1)
    if nextLvDef ~= nil then
      Log("111")
      if AccountManager:getAccountData():notifyServerUnlockRole(model, genuisLv + 1) == 0 then
        Log("222")
        self:SelectRole(self.model:GetCurSelectRoleIndex(), false)
        if genuisLv == 0 then
          Log("333")
          local param = {
            shareType = "role",
            model = model,
            type = 2
          }
          GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
        else
          Log("444")
          local param = {
            shareType = "role",
            model = model,
            type = 3
          }
          GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
        end
        local costName = "\233\129\147\229\133\183"
        if nextLvDef.ULConsumeType == 2 then
          local needNum = nextLvDef.ULConsumeValue
          local name = "\230\191\128\230\180\187" .. nextLvDef.Name .. nextLvDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
          StatisticsTools:expenseMiniCoin(name, 1, needNum)
          costName = "\232\191\183\228\189\160\229\184\129"
        end
        local content1 = nextLvDef.Name .. nextLvDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
        StatisticsTools:gameEvent("StoreRoleEvent", "\230\191\128\230\180\187\229\164\169\232\181\139", content1, "\230\191\128\230\180\187\230\182\136\232\128\151", costName)
      end
    end
  end
end

function ShopRoleCtrl:MiniCoinReplaceUpgradeGenuisLv(btnName, modelId)
  Log(" ShopRoleCtrl:MiniCoinReplaceUpgradeGenuisLv:")
  if btnName == "right" and modelId then
    local model = modelId
    local genuisLv = AccountManager:getAccountData():getGenuisLv(model)
    local roleDef = DefMgr:getRoleDef(model, genuisLv + 1)
    if roleDef ~= nil then
      local hasNum = AccountManager:getAccountData():getAccountItemNum(roleDef.ULConsumeID)
      local needNum = roleDef.ULConsumeValue
      local lackMiniNum = (needNum - hasNum) * roleDef.Ratio
      if lackMiniNum <= AccountManager:getAccountData():getMiniCoin() then
        local getGenuisLv = AccountManager:getAccountData():getGenuisLv(model)
        if AccountManager:getAccountData():notifyServerUnlockRole(model, getGenuisLv + 1) ~= 0 then
        else
          self:SelectRole(self.model:GetCurSelectRoleIndex(), false)
          if getGenuisLv == 0 then
            local param = {
              shareType = "role",
              model = model,
              type = 2
            }
            GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
          else
            local param = {
              shareType = "role",
              model = model,
              type = 3
            }
            GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
          end
          local name = "\230\191\128\230\180\187" .. roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
          StatisticsTools:expenseMiniCoin(name, 1, lackMiniNum)
          local content1 = roleDef.Name .. roleDef.GeniusLv .. "\231\186\167\229\164\169\232\181\139"
          StatisticsTools:gameEvent("StoreRoleEvent", "\230\191\128\230\180\187\229\164\169\232\181\139", content1, "\230\191\128\230\180\187\230\182\136\232\128\151", "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129")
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

function ShopRoleCtrl:MiniCoinReplaceUnlockRole(btnName, modelId)
  Log("ShopRoleCtrl:MiniCoinReplaceUnlockRole:")
  if btnName == "right" and modelId then
    local model = modelId
    local roleDef = DefMgr:getRoleDef(model, 0)
    if roleDef ~= nil then
      local hasNum = AccountManager:getAccountData():getAccountItemNum(roleDef.ULConsumeID)
      local needNum = roleDef.ULConsumeValue
      local lackMiniNum = (needNum - hasNum) * roleDef.Ratio
      if lackMiniNum <= AccountManager:getAccountData():getMiniCoin() then
        Log("1111!!!!")
        local code = AccountManager:getAccountData():notifyServerUnlockRole(model)
        if code ~= 0 then
          Log("2222!!!!")
          ShowGameTipsWithoutFilter(GetS(t_ErrorCodeToString[code]), 3)
        else
          Log("3333!!!!")
          self:SelectRole(self.model:GetCurSelectRoleIndex(), true)
          local param = {
            shareType = "role",
            model = model,
            type = 1
          }
          GetInst("UIManager"):GetCtrl("Shop"):PopGetRoleView(param)
          local name = "\232\167\163\233\148\129" .. roleDef.Name
          StatisticsTools:expenseMiniCoin(name, 1, lackMiniNum)
          StatisticsTools:gameEvent("StoreRoleEvent", "\232\167\163\233\148\129\232\167\146\232\137\178", roleDef.Name, "\232\167\163\233\148\129\230\182\136\232\128\151", "\233\129\147\229\133\183\229\138\160\232\191\183\228\189\160\229\184\129")
        end
      else
        Log("4444!!!!")
        local lackNum = lackMiniNum - AccountManager:getAccountData():getMiniCoin()
        local text = GetS(3597, lackNum)
        StoreMsgBox(1, text, GetS(456), -1, lackNum, lackMiniNum)
        getglobal("StoreMsgboxFrame"):SetClientString("\232\191\183\228\189\160\229\184\129\228\184\141\232\182\179")
      end
    end
  end
end

function ShopRoleCtrl:GetRoleIdByIndex(index)
  return self.model:GetRoleId(index)
end

function ShopRoleCtrl:ShopRoleBtnShared()
  local curIndex = self.model:GetCurSelectRoleIndex()
  local param = {
    shareType = "role",
    model = self.model:GetRoleId(curIndex),
    index = curIndex
  }
  GetInst("UIManager"):GetCtrl("Shop"):PopShareView(param)
  standReportEvent("22", "SHOP_FRAGMENT_ROLE", "ShareButton", "click", {
    standby1 = self.model:GetRoleId(curIndex)
  })
end

function ShopRoleCtrl:MountTabBtnClicked()
  ShopJumpTabView(4)
  standReportEvent("22", "SHOP_FRAGMENT_FRAME", "MountButton", "click")
end

function ShopRoleCtrl:UpdateRoleCell(index)
  return self.view:UpdateRoleCell(index, self.model:GetRoleIdList())
end

function ShopRoleCtrl:GetRoleCellCount()
  return #self.model:GetRoleIdList()
end

function ShopRoleCtrl:GetRoleCellSize(index)
  local def = self.define.RightBoxListView
  local cellIndex = math.mod(index, def.cellCountOfRow)
  def.width = self.view:GetRightBoxListView():GetRealWidth2()
  def.offsetX = math.modf(def.width / def.cellCountOfRow)
  def.startOffsetX = math.modf((def.width + def.offsetX - def.cellWidth - def.offsetX * def.cellCountOfRow) / 2)
  return def.startOffsetX + def.offsetX * cellIndex, def.offsetY, def.cellWidth, def.cellHeight
end
