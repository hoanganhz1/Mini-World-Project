local NewSkinShopCtrl = Class("NewSkinShopCtrl", ClassList.UIBaseCtrl)

function NewSkinShopCtrl:Create(param)
  return ClassList.NewSkinShopCtrl.new(param)
end

function NewSkinShopCtrl:Init(param)
  self.define.selectActorView = {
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
      25,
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
      220,
      -1200,
      0,
      128,
      0
    },
    actorPosition1 = {
      0,
      0,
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
    actorScale2 = 1.7,
    actorScale3 = 1.6
  }
  self.define.skinType = {
    none = 0,
    skin = 1,
    customSkin = 2,
    horse = 3
  }
  self.define.costIndex = 2
  self.define.costType = {
    none = 0,
    prop_exCoin = 1,
    coin = 2,
    prop = 3,
    bean = 4,
    prop_exBean = 5
  }
  self.define.aGroupRowNum = 5
  self.define.aGroupSkinCount = 4
  self.define.comeBackEntrance = "ComeBackEntrance"
end

function NewSkinShopCtrl:Reset()
  self.view:ClearLoaded()
  self.view:ReleaseAllShopSkinBody()
end

function NewSkinShopCtrl:Refresh()
  self.model:Refresh()
  self.view:Refresh()
  self:UpdateGroupSkins()
  self:buildList()
end

function NewSkinShopCtrl:Start()
  self.view.root:setUpdateTime(0.05)
end

function NewSkinShopCtrl:UpdateGroupSkins(groupIndex)
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local groupSkins = {}
  for i = 1, #allGroupSkins do
    if i <= self.define.aGroupRowNum then
      table.insert(groupSkins, i, allGroupSkins[i])
    end
  end
  self.model:SetGroupCommendSkins(groupSkins)
end

function NewSkinShopCtrl:buildList()
  local list = self.view:GetList()
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 5, 1)
end

function NewSkinShopCtrl:SeeAllBtn_OnClick()
  GetInst("UIManager"):Close(self.define.comeBackEntrance)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.commend)
  statisticsGameEventNew(1033, tostring(get_game_lang()), 3)
end

function NewSkinShopCtrl:PriceBtnClicked()
  if self.model:IsScroll() then
    return
  end
  local curGroupIndex = this:GetParentFrame():GetClientUserData(0)
  local seatIndex = this:GetParentFrame():GetClientUserData(1)
  self:SelectSkin(curGroupIndex, seatIndex)
  self:BuyBtnClicked()
end

function NewSkinShopCtrl:IconBtnClicked()
  if self.model:IsScroll() then
    return
  end
  local curGroupIndex = this:GetParentFrame():GetClientUserData(0)
  local seatIndex = this:GetParentFrame():GetClientUserData(1)
  self:SelectSkin(curGroupIndex, seatIndex)
end

function NewSkinShopCtrl:SelectSkin(groupIndex, seatIndex)
  self.model:SetCurGroupIndex(groupIndex)
  self.model:SetCurSeatIndex(seatIndex)
  self.view:ShowSelectSkin(groupIndex, seatIndex)
end

function NewSkinShopCtrl:BuyBtnClicked()
  local allGroupSkins = self.model:GetAllGroupCommendSkins()
  local curGroupIndex = self.model:GetCurGroupIndex()
  local curSeatIndex = self.model:GetCurSeatIndex()
  local shopCtrl = GetInst("UIManager"):GetCtrl("Shop")
  local itemSkin = allGroupSkins[curGroupIndex].skins[curSeatIndex]
  if shopCtrl then
    shopCtrl:BuySkin(itemSkin.type, itemSkin.id, shopCtrl.define.buySkinType.forever, {
      tabType = 1,
      uploadType = 1,
      groupIndex = curGroupIndex,
      seatIndex = curSeatIndex
    })
  end
end

function NewSkinShopCtrl:OnScrollPosition()
  self.model:SetScroll(true)
end

function NewSkinShopCtrl:NewSkinShopFrame_OnUpdate()
  local nowTime = AccountManager:getSvrTime()
  self.model:CheckTime(nowTime)
end

function NewSkinShopCtrl:RefreshForBuySkin()
  for i = 1, self.define.aGroupRowNum do
    local groupSkins = self.model:GetCurGroupSkins(i)
    if groupSkins then
      self.view:UpdateSelectSkin(groupSkins, i)
    end
  end
end

function NewSkinShopCtrl:tableCellAtIndex(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "NewSkinShopListItem" .. uiidx, "NewSkinShopGroupSkins", "NewSkinShopList")
  else
    cell:Show()
  end
  local groupSkins = self.model:GetCurGroupSkins(idx + 1)
  if groupSkins then
    self.view:ShowGroupSkins(groupSkins, idx + 1, cell)
  else
    cell:Hide()
  end
  return cell
end

function NewSkinShopCtrl:numberOfCellsInTableView(tableView)
  local groupSkins = self.model:GetAllGroupCommendSkins()
  return math.min(#groupSkins, 5)
end

function NewSkinShopCtrl:tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, 3)
  local width = self.view:GetListRealSize()
  return 18, 0, 0, 332
end

function NewSkinShopCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
