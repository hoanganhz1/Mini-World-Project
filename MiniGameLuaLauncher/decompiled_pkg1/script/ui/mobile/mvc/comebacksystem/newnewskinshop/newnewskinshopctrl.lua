local NewNewSkinShopCtrl = Class("NewNewSkinShopCtrl", ClassList.UIBaseCtrl)

function NewNewSkinShopCtrl:Create(param)
  return ClassList.NewNewSkinShopCtrl.new(param)
end

function NewNewSkinShopCtrl:Init(param)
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
  self.define.aGroupSkinCount = 5
  self.define.comeBackEntrance = "NewComeBackEntrance"
end

function NewNewSkinShopCtrl:Reset()
  self.view:ClearLoaded()
  self.view:ReleaseAllShopSkinBody()
end

function NewNewSkinShopCtrl:Refresh()
  self.model:Refresh()
  self.view:Refresh()
  self:UpdateGroupSkins()
  self:buildList()
end

function NewNewSkinShopCtrl:Start()
  self.view.root:setUpdateTime(0.05)
end

function NewNewSkinShopCtrl:UpdateGroupSkins(groupIndex)
  local allGroupSkins = GetInst("ShopConfig"):GetCfgByKey("groupCommendSkins")
  local groupSkins = {}
  for i = 1, #allGroupSkins do
    if i <= self.define.aGroupRowNum then
      table.insert(groupSkins, i, allGroupSkins[i])
    end
  end
  self.model:SetGroupCommendSkins(groupSkins)
end

function NewNewSkinShopCtrl:buildList()
  local list = self.view:GetList()
  local listWidth = list:GetRealWidth2()
  local listHeight = list:GetRealHeight2()
  list:initData(listWidth, listHeight, 5, 1)
end

function NewNewSkinShopCtrl:SeeAllBtn_OnClick()
  GetInst("UIManager"):Close(self.define.comeBackEntrance)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.commend)
  statisticsGameEventNew(1033, tostring(get_game_lang()), 3)
  standReportEvent(14, "MAP_RECOMMEND", "Map", "view", {standby1 = owid})
end

function NewNewSkinShopCtrl:PriceBtnClicked()
  if self.model:IsScroll() then
    return
  end
  local curGroupIndex = this:GetParentFrame():GetClientUserData(0)
  local seatIndex = this:GetParentFrame():GetClientUserData(1)
  self:SelectSkin(curGroupIndex, seatIndex)
  self:BuyBtnClicked()
end

function NewNewSkinShopCtrl:IconBtnClicked()
  if self.model:IsScroll() then
    return
  end
  local curGroupIndex = this:GetParentFrame():GetClientUserData(0)
  local seatIndex = this:GetParentFrame():GetClientUserData(1)
  self:SelectSkin(curGroupIndex, seatIndex)
end

function NewNewSkinShopCtrl:SelectSkin(groupIndex, seatIndex)
  self.model:SetCurGroupIndex(groupIndex)
  self.model:SetCurSeatIndex(seatIndex)
  self.view:ShowSelectSkin(groupIndex, seatIndex)
end

function NewNewSkinShopCtrl:BuyBtnClicked()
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
    local comp_id = "Commodity"
    if IsOverseasVer() or isAbroadEvn() then
      comp_id = "CommodityBuy"
    else
      comp_id = "CommodityBuy"
    end
    if type(itemSkin.id) == "table" and #itemSkin.id > 0 then
      standReportEvent(14, "SHOPPING_RECOMMEND", comp_id, "click", {
        standby1 = itemSkin.id[1]
      })
    else
      standReportEvent(14, "SHOPPING_RECOMMEND", comp_id, "click", {
        standby1 = itemSkin.id
      })
    end
  end
end

function NewNewSkinShopCtrl:OnScrollPosition()
  self.model:SetScroll(true)
end

function NewNewSkinShopCtrl:NewSkinShopFrame_OnUpdate()
  local nowTime = AccountManager:getSvrTime()
  self.model:CheckTime(nowTime)
end

function NewNewSkinShopCtrl:RefreshForBuySkin()
  for i = 1, self.define.aGroupRowNum do
    local groupSkins = self.model:GetCurGroupSkins(i)
    if groupSkins then
      self.view:UpdateSelectSkin(groupSkins, i)
    end
  end
end

function NewNewSkinShopCtrl:tableCellAtIndex(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", "NewNewSkinShopListItem" .. uiidx, "NewNewSkinShopGroupSkins", "NewNewSkinShopList")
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

function NewNewSkinShopCtrl:numberOfCellsInTableView(tableView)
  local groupSkins = self.model:GetAllGroupCommendSkins()
  return math.min(#groupSkins, 5)
end

function NewNewSkinShopCtrl:tableCellSizeForIndex(tableView, idx)
  local colidx = math.mod(idx, 3)
  local width = self.view:GetListRealSize()
  return 13, 0, 0, 332
end

function NewNewSkinShopCtrl:tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end
