F12_RELOAD("ShopPrizeDraw")
local ShopPrizeDrawCtrl = Class("ShopPrizeDrawCtrl", ClassList.UIBaseCtrl)

function ShopPrizeDrawCtrl:Create(param)
  return ClassList.ShopPrizeDrawCtrl.new(param)
end

function ShopPrizeDrawCtrl:Init(param)
  self.define.selectActorView = {
    cameraWidthFov = 30,
    cameraLookAt = {
      10,
      180,
      -1200,
      0,
      128,
      0
    },
    actorPosition = {
      0,
      -20,
      -320
    },
    actorScale1 = 1.6,
    actorScale2 = 1.4,
    actorId = 3000,
    actorAnimType = 3,
    actorBodyType = 3,
    actorDefaultSkin = {
      {partId = 2, partType = 1},
      {partId = 3, partType = 4},
      {partId = 4, partType = 6}
    },
    actorRotateAngle = -25,
    actorAnimId = 100100,
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self.define.actorView = {
    cameraWidthFov1 = 30,
    cameraLookAt1 = {
      0,
      180,
      -1200,
      0,
      128,
      0
    },
    actorPosition1 = {
      0,
      -25,
      -320
    },
    actorScale1 = 1.9,
    cameraWidthFov2 = 30,
    cameraLookAt2 = {
      0,
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition2 = {
      0,
      -10,
      -320
    },
    actorScale2 = 1.7
  }
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkin = 2
  }
  self.define.leftTabBtNum = 3
  self.define.listHeightTrick = 0.75
  self.define.getListTime = 20
  self.define.listItemMax = 3
  self.define.listBottom = 75
  self.define.listNum = 2
  self.define.refreshItem = 30
  self.define.initSelected = 1
  self.define.capsuleListNum = 5
  self.define.nameIds = {
    unlock = 1,
    list = 30080,
    lackCoin1 = 453,
    lackCoin2 = 456
  }
  self.define.listConfig = {
    pic = {
      "label_map_orange",
      "label_map_purple",
      "label_map_blue",
      "label_map_green"
    },
    textIds = {
      GetS(30088),
      GetS(30089),
      GetS(30090),
      GetS(30091),
      GetS(30092, 1),
      GetS(30092, 2),
      GetS(30092, 3)
    }
  }
  self.define.prizeType = {
    SKIN = 1,
    AVATAR = 2,
    HEADFRAME = 3
  }
  self.define.refreshTime = 60
  self.define.oncePull = 20
  self.define.labelMaxWidth = 92
  self.define.labelMinWidth = 58
  self.define.prizeLabeMinlWidth = 87
  self.define.pullPos = 0
  self.define.chipShopClcik = false
  self.define.avatarModelID = 103
end

function ShopPrizeDrawCtrl:TabBtnClicked()
  local curSelected = this:GetClientID()
  self:UpdateTabBtSelected(curSelected)
end

function ShopPrizeDrawCtrl:CapsuleToysBtClicked(id)
  local Selected = id or this:GetClientID()
  if self.model:GetIsPrizing() == true then
    return
  end
  if self.view:ActivityHasClosed() == true then
    ShowGameTips(GetS(4037))
    self.view:CapsulePrizeClose()
    return
  end
  local needNum = self.model:GetGoldCost(Selected)
  local hasNum = AccountManager:getAccountData():getMiniCoin()
  if needNum > hasNum then
    local lackNum = needNum - hasNum
    local cost, buyNum = GetPayRealCost(lackNum)
    local text = GetS(self.define.nameIds.lackCoin1, cost, buyNum)
    
    local function callback(btnName, cost)
      self:BuySkinLackCoinCallback(btnName, cost)
    end
    
    StoreMsgBox(6, text, GetS(self.define.nameIds.lackCoin2), -1, lackNum, needNum, nil, callback, cost)
  else
    self.view:CapsulePrizeClose()
    self.model:SetUpdateClipCountChange(false)
    local ctrl = self
    local uinName = AccountManager:getNickName()
    self.model:SetIsPrizing(true)
    threadpool:work(function()
      ShowLoadLoopFrame(true, "file:ShopPrizeDrawCtrl -- func:CapsuleToysBtClicked")
      GetInst("ShopService"):ReqPrizeDraw(Selected, uinName, function(data, sucess)
        if sucess == true then
          if Selected == 1 then
            ctrl:InsetUserPrize(data[1])
            ctrl.view:SetCapsulePrizeListItem(3, data[1], ctrl.model:ListData())
          else
            for i = 1, ctrl.define.capsuleListNum do
              ctrl:InsetUserPrize(data[i])
              ctrl.view:SetCapsulePrizeListItem(i, data[i], ctrl.model:ListData())
            end
          end
          ctrl.view:PlayCapsuleToysAnimation(function()
            ctrl.model:SetUpdateClipCountChange(true)
            ctrl.model:SetIsPrizing(false)
          end)
        else
          ctrl.model:SetIsPrizing(false)
        end
        getglobal("LoadLoopFrame"):Hide()
      end)
    end)
  end
end

function ShopPrizeDrawCtrl:BuySkinLackCoinCallback(btnName, cost)
  if btnName == "right" then
    NotEnoughMiniCoinCharge(btnName, cost)
  end
end

function ShopPrizeDrawCtrl:UnlockBtClicked()
  if self.model:GetUnlockDoing() == true then
    return
  end
  local frame = self
  local selected = self.model:GetLeftTabBtSelected()
  local itemDef = self.model:GetLeftTabItemByID(selected)
  local itemId = self.model:GetCurItemId()
  local avatarList = _G.ItemUseSkinDef
  if itemDef and itemDef.groupId and itemDef.groupId > 0 then
    itemId = {}
    local group = self.model:GetGroupByID(itemDef.groupId)
    for i = 1, #group do
      local partID = avatarList[group[i].itemId].ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes.ownedTime ~= -1 then
        table.insert(itemId, group[i].itemId)
      end
    end
  end
  GetInst("ShopService"):ReqFragmentExchange(itemId, function()
    local id = self.model:GetLeftTabBtSelected()
    if type(itemId) == "table" and selected == id then
      frame.model:SetByKey("unlockAvatar", true)
    end
    frame.model:SetUpdateClipCountChange(true)
    frame.model:SetUnlockDoing(false)
  end)
end

function ShopPrizeDrawCtrl:MaskClick()
  self.view:HelpBtHide()
  self.view:MaskHide()
end

function ShopPrizeDrawCtrl:MoreBtClicked()
  self.view:ShopAwardPreviewOpen(self.model:PrizeDrawConfig())
end

function ShopPrizeDrawCtrl:HelpBtClicked()
  self.view:CellBtnClicked(self.model:PrizeDrawConfig())
  self.view:MaskShow()
end

function ShopPrizeDrawCtrl:SkinChipShopBtClicked()
  self.define.chipShopClcik = true
  GetInst("UIManager"):Open("ShopFragMent")
end

function ShopPrizeDrawCtrl:SetUpdateClipCountChange(b)
  self.model:SetUpdateClipCountChange(b)
end

function ShopPrizeDrawCtrl:UpdateUnlockBtState(id)
  local UserClipCount = self.model:GetUserClipCount()
  if UserClipCount == nil then
    self:UpdateUserClipCount()
    return
  end
  if id == nil then
    id = self.model:GetLeftTabBtSelected() or self.define.initSelected
  end
  local item = self.model:GetLeftTabItemByID(id)
  print("UpdateUnlockBtState", item)
  if item and item.itemType and item.itemType == self.define.prizeType.SKIN or item.skinid then
    self.view:UpdateUnlockBtState(UserClipCount, id, self.model:GetCurItemId(), self.model:GetConvert(self.model:GetCurItemId() .. "&1"))
  elseif item and item.groupId and item.groupId > 0 then
    local isFresh = self.model:GetByKey("unlockAvatar")
    self.view:UpdateAvatarBtState(UserClipCount, self.model:GetGroupCost(item.groupId), self.model:GetGroupByID(item.groupId), isFresh)
    self.model:SetByKey("unlockAvatar", false)
  end
end

function ShopPrizeDrawCtrl:UpdateTabBtSelected(selected, force)
  if force ~= true and selected == self.model:GetLeftTabBtSelected() then
    return
  end
  if selected == nil then
    return
  end
  self.model:SetLeftTabBtSelected(selected)
  self.view:UpdateTabBtSelected(selected, self.model:GetLeftTabBtSelected(), self.model:LeftTabConfig(), self.model:GroupConfig())
  self:UpdateUnlockBtState()
end

function ShopPrizeDrawCtrl:ParsePrizeWinnerData(notice)
  local _, _, name, itemId, num, mini = string.find(notice, "(.+),(.+),(.+),(.+)")
  local node = {}
  node.name = name and unescape(name) or ""
  node.itemId = itemId and tonumber(itemId) or 0
  node.itemNum = num and tonumber(num) or 0
  return node
end

function ShopPrizeDrawCtrl:InsetUserPrize(config)
  if self.model:GetLevelByItemId(config.id .. "&" .. config.num) == 1 then
    self.model:AppendUserPrizeList({
      itemId = config.id,
      name = AccountManager:getNickName(),
      num = config.num
    })
  end
end

function ShopPrizeDrawCtrl:UpdatePrizeWinnerList(arg1)
  if self.view:NameListIsShown() == false then
    return
  end
  local time = self.model:GetWinnerNameListRefreshTime()
  time = time - arg1
  if time <= 0 then
    self.model:ClearWinnerList()
    GetInst("ShopService"):ReqPrizeWinnerList(self.define.pullPos, function(data)
      self.define.pullPos = data.pos
      for i = 1, self.define.oncePull do
        local str = data.notis[i]
        if str == nil then
        else
          self.model:AppendListData(self:ParsePrizeWinnerData(str))
        end
      end
    end)
    time = self.define.refreshTime
  end
  local ahead = self.model:GetAheadPrizeWinnerList()
  local behind = self.model:GetBheadPrizeWinnerList()
  local disy = self.model:GetBheadPrizeWinnerListPos() - self.define.listHeightTrick
  local index = self.model:GetCurWinnerListItemIndex()
  if -disy >= index * self.define.refreshItem then
    if index >= self.define.listItemMax then
      self.view:ClearListText(ahead)
      self.model:NextList()
      self.model:SetBheadPrizeWinnerListPos(0)
      self.model:SetCurWinnerListItemIndex(0)
    else
      if self.model:HasUserPrizeData() == true then
        self.view:UpdatePrizeWinnerListItem(behind, index + 1, self.model:GetUserPrizeList())
      else
        self.view:UpdatePrizeWinnerListItem(behind, index + 1, self.model:GetNextWinnerListItem())
      end
      self.model:SetCurWinnerListItemIndex(index + 1)
      self.view:SetPrizeWinnerListPos(behind, disy)
      self.model:SetBheadPrizeWinnerListPos(disy)
    end
  else
    self.view:SetPrizeWinnerListPos(behind, disy)
    self.model:SetBheadPrizeWinnerListPos(disy)
  end
  disy = self.model:GetAheadPrizeWinnerListPos() - self.define.listHeightTrick
  self.view:SetPrizeWinnerListPos(self.model:GetAheadPrizeWinnerList(), disy)
  self.model:SetAheadPrizeWinnerListPos(disy)
  self.model:SetWinnerNameListRefreshTime(time)
end

function ShopPrizeDrawCtrl:UpdateUserClipCount(num)
  local count = GetInst("ShopDataManager"):GetFragmentCount()
  if count ~= self.model:GetUserClipCount() then
    self.model:SetUserClipCount(count)
    self:UpdateUnlockBtState()
    self.view:SetUserSkinClipCount(self.model:GetUserClipCount())
    self.model:SetUpdateClipCountChange(false)
    if self.define.chipShopClcik == true and getglobal("ShopFragMent"):IsShown() then
      getglobal("ShopFragMentTitleFrameNum"):SetText(count)
      GetInst("UIManager"):GetCtrl("ShopFragMent"):UpdateCell(count)
    end
  end
end

function ShopPrizeDrawCtrl:UpdateData()
  self:UpdatePrizeWinnerList(arg1)
  if self.model:ShouldUpdateClipCount() == true then
    self:UpdateUserClipCount()
  end
end

function ShopPrizeDrawCtrl:RotateBtnMouseDown()
  self.model:SetSkinAngle(self.view:GetActorView():getRotateAngle())
end

function ShopPrizeDrawCtrl:RotateBtnMouseMove()
  self.view:UpdateSkinDisplayRotate(arg1, arg2, arg3, arg4, self.model:GetSkinAngle())
end

function ShopPrizeDrawCtrl:CapsulePrizeOnClose()
  self.view:CapsulePrizeClose()
end

function ShopPrizeDrawCtrl:DetailBtnClicked()
  local selected = self.model:GetLeftTabBtSelected()
  local item = self.model:GetLeftTabItemByID(selected)
  local group = self.model:GetGroupByID(item.groupId)
  self.view:UpdateAcatarDesc(group)
  local groupConvert = self.model:GetGroupConvert(item.groupId)
  self.view:UpdateAcatarDesc(group, groupConvert)
end

function ShopPrizeDrawCtrl:CloseAvatarDesc()
  getglobal("ShopPrizeDrawAvatarDescFrame"):Hide()
end

function ShopPrizeDrawCtrl:UpdateAvatarCell(tableView, index)
  return self.view:UpdateAvatarCell(tableView, index)
end

function ShopPrizeDrawCtrl:GetAvatarCellCount()
  return self.view:GetAvatarCellCount()
end

function ShopPrizeDrawCtrl:GatAvatarCellSize(index)
  return self.view:GatAvatarCellSize(index)
end

function ShopPrizeDrawCtrl:Start()
  getglobal("ShopPrizeDraw"):setUpdateTime(0.05)
  self.view:Show(self.model:FragmentConfig(), self.model:PrizeDrawConfig(), self.model:LeftTabConfig())
  self:UpdateTabBtSelected(self.define.initSelected, true)
  local sstr = self.model:PrizeDrawConfig().Start_time
  local str = self.model:PrizeDrawConfig().End_time
  local startTime = sstr and getTimeByString(sstr) or 0
  local curTime = AccountManager:getSvrTime()
  if startTime > curTime then
    self.view:StopPrize()
  else
    local endTime = str and getTimeByString(str) or 0
    
    local function func()
      self.view:UpdateCountDown(endTime)
    end
    
    self.timer_gid = 0
    self.timer_gid = threadpool:timer(800000, 1, func, nil)
  end
end

function ShopPrizeDrawCtrl:Show()
  self:UpdateUserClipCount()
  self:UpdateTabBtSelected(self.model:GetLeftTabBtSelected(), true)
end

function ShopPrizeDrawCtrl:Refresh()
  self:UpdateUserClipCount()
  self:UpdateTabBtSelected(self.define.initSelected, true)
end

function ShopPrizeDrawCtrl:GetSkinClipCost(id)
  return self.model:GetSkinClipCost(id)
end

function ShopPrizeDrawCtrl:GetItemId(id)
  return self.model:GetItemId(id)
end

function ShopPrizeDrawCtrl:ShopAwardPreviewClose()
  self.view:ShopAwardPreviewClose()
end

function ShopPrizeDrawCtrl:tableCellAtIndex(tableView, index)
  return self.view:tableCellAtIndex(tableView, index)
end

function ShopPrizeDrawCtrl:numberOfCellsInTableView(tableView)
  return self.view:numberOfCellsInTableView(tableView)
end

function ShopPrizeDrawCtrl:tableCellSizeForIndex(tableView, index)
  return self.view:tableCellSizeForIndex(tableView, index)
end

function ShopPrizeDrawCtrl:Hide()
  GetInst("UIManager"):Close("ShopFragMent")
  self:MaskClick()
end

function ShopPrizeDrawCtrl:GetAvatarModelID()
  return self.define.avatarModelID
end

function ShopPrizeDrawCtrl:OnMouseEnter_PCShow(type)
  local itemID = this:GetClientUserData(0)
  if itemID then
    SetMTipsInfo(-1, this:GetName(), true, itemID)
  end
end

function ShopPrizeDrawCtrl:OnMouseLeave_PCShow(type)
  HideMTipsInfo()
end

function ShopPrizeDrawCtrl:ShowMobile_OnClick(type)
  local itemID = this:GetClientUserData(0)
  if itemID then
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 1, itemID, itemID, this:GetName())
    end
    selectCreateItemId = itemID
  end
end
