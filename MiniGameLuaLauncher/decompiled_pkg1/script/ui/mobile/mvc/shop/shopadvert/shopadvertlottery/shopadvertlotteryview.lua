local ShopAdvertLotteryView = Class("ShopAdvertLotteryView", ClassList.UIBaseView)
local bit = require("bit")
local mnw = _G.mnw_my_global
local getglobal = _G.getglobal
local Cfg = _G.ShopAdvertLotteryCfg
local UiNameList = {
  RootName = Cfg.ClsName,
  WatchAd = Cfg.ClsName .. "WatchAd",
  WatchAdLight = Cfg.ClsName .. "WatchAdLight",
  WatchAdImg = Cfg.ClsName .. "WatchAdImg",
  WatchAdImg2 = Cfg.ClsName .. "WatchAdImg2",
  WatchAdFinger = Cfg.ClsName .. "WatchAdFinger1",
  WatchAdUpIcon = Cfg.ClsName .. "WatchAdUpIcon",
  HelpBtn = Cfg.ClsName .. "HelpBtn",
  PrizeText = Cfg.ClsName .. "PrizeText",
  HelpFrame = Cfg.ClsName .. "HelpFrame",
  HelpFrameTitleCloseBtn = Cfg.ClsName .. "HelpFrameTitleCloseBtn",
  HelpFrameTitle = Cfg.ClsName .. "HelpFrameTitle",
  HelpFrameTitleName = Cfg.ClsName .. "HelpFrameTitleTitleName",
  HelpFrameContent = Cfg.ClsName .. "HelpFrameBoxContent",
  RewardListFrame = Cfg.ClsName .. "RewardListFrame",
  RewardListFrameTitle = Cfg.ClsName .. "RewardListFrameTitleTitleName",
  RewardListFrameBtnOk = Cfg.ClsName .. "RewardListFrameBtnOk",
  RewardListFrameBtnClose = Cfg.ClsName .. "RewardListFrameTitleCloseBtn",
  RewardListFrameList = Cfg.ClsName .. "RewardListFrameListView",
  ParticleDou = Cfg.ClsName .. "ParticleDou",
  ParticleLight = Cfg.ClsName .. "ParticleLight",
  RockEffect = Cfg.ClsName .. "WatchAdRockEffect"
}

function ShopAdvertLotteryView:Create(param)
  return ClassList.ShopAdvertLotteryView.new(param)
end

function ShopAdvertLotteryView:Init()
  self.LotteryItemList = {}
  self.PrizeItemList = {}
  getglobal("ShopAdvertLotteryWatchAdRock"):setUpdateTime(0.05)
  self:InitUI()
end

function ShopAdvertLotteryView:RefreshUI()
  self.showAdvertLotteryFrame = getglobal("ShopAdvertLottery")
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  self:InitCycleScrollRewardView()
  self.lbl_refresh_time = self:GetChild("LeftTimeTick", self.showAdvertLotteryFrame)
  self.lbl_refresh_time:SetText("")
  if ns_minidian_lottery_config and ns_minidian_lottery_config.up_icon and check_apiid_ver_conditions(ns_minidian_lottery_config.up_icon) then
    getglobal("ShopAdvertLotteryWatchAdRockFireBg"):Show()
    getglobal("ShopAdvertLotteryWatchAdRockProbabilityText"):Hide()
    getglobal("ShopAdvertLotteryWatchAdRockProbabilityVal"):Show()
    getglobal("ShopAdvertLotteryWatchAdRockUp"):Show()
  else
    getglobal("ShopAdvertLotteryWatchAdRockFireBg"):Hide()
    getglobal("ShopAdvertLotteryWatchAdRockProbabilityText"):Hide()
    getglobal("ShopAdvertLotteryWatchAdRockProbabilityVal"):Hide()
    getglobal("ShopAdvertLotteryWatchAdRockUp"):Hide()
  end
end

function ShopAdvertLotteryView:ShowBuyBtnStatus(Buy1CostNum, Buy10CostNum)
  getglobal("ShopAdvertLotteryMiniDotBtnCostNum"):SetText(GetS(70734, Buy1CostNum, Buy10CostNum))
  getglobal("ShopAdvertLotteryTicketBtnCostNum"):SetText(GetS(70735, 1, 10))
end

function ShopAdvertLotteryView:InitCycleScrollRewardView()
  self.rewardDisplayList = {}
  local displayFrame = self:GetChild("CycleScrollFrame", self.showAdvertLotteryFrame)
  displayFrame:setUpdateTime(0.05)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  local awardList = ctrl:GetLotteryAwardList()
  local itemNum = #awardList
  self.posOffset = {
    endPos = {0, 0}
  }
  for i = 1, itemNum do
    local awardid = awardList[i]
    local awardDef = ctrl:GetAwardData(awardid)
    if awardDef then
      local itemId = awardDef.itemId
      local typeName = "Button"
      local parentName = "ShopAdvertLotteryCycleScrollFrame"
      local itemName = parentName .. "Item" .. i
      local templateName = "ShopRewardItemTemplate"
      local item = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, parentName)
      item:SetClientID(i)
      item:SetClientUserData(0, itemId)
      self:updateRewardItem(item, i, {
        awardid = awardid,
        awardDef = awardDef,
        itemId = itemId
      })
      standReportEvent("22", "SHOP_WELFARE_DRAW", "PropButton", "view", {slot = i, standby1 = itemId})
      local x = (i - 1) * 62
      local y = 0
      item:SetPoint("left", parentName, "left", x, y)
      if i == itemNum then
        self.posOffset.endPos = {x = x, y = y}
      end
      self.rewardDisplayList[i] = {
        item = item,
        pos = {x = x, y = y}
      }
    else
      print("can not found awardDef ID:", awardid)
    end
  end
end

function ShopAdvertLotteryView:DoReset()
end

function ShopAdvertLotteryView:RefreshGuide(info)
  if info.enableTouchBtn and info.canWatchAd then
    local key_kv = "ShopAdvertLottery_WatchAdTime"
    local now = getServerNow()
    local lastTimeAd = getkv(self.define.guide_key) or now
    local day = math.floor((now - lastTimeAd) / 86400)
    if now - lastTimeAd == 0 or 3 <= day then
      getglobal("ShopAdvertLotteryWatchAdRockFinger1"):Show()
      setkv(self.define.guide_key, now)
    else
      getglobal("ShopAdvertLotteryWatchAdRockFinger1"):Hide()
    end
  else
    getglobal("ShopAdvertLotteryWatchAdRockFinger1"):Hide()
  end
end

function ShopAdvertLotteryView:HideShownGuideFinger()
  if getglobal("ShopAdvertLotteryWatchAdRockFinger1"):IsShown() then
    setkv(self.define.guide_key, getServerNow())
    getglobal("ShopAdvertLotteryWatchAdRockFinger1"):Hide()
  end
end

function ShopAdvertLotteryView:RefreshAdInfo(info)
  info = info or {}
  getglobal("ShopAdvertLotteryWatchAdRockWatchAdNum"):SetText(info.remainingCount or 0)
end

function ShopAdvertLotteryView:ShowRewardList(t)
  mnw.interface:setUiVisible(self:getUiByName(UiNameList.RewardListFrame), t ~= nil)
  if not t then
    return
  end
  local title = t.title or ""
  local list = t.list or {}
  self:getUiByName(UiNameList.RewardListFrame):Show()
  self:getUiByName(UiNameList.RewardListFrameTitle):SetText(title)
  self:RefreshRewardListView(list)
end

function ShopAdvertLotteryView:ShowHelpFrame(t)
  mnw.interface:setUiVisible(self:getUiByName(UiNameList.HelpFrame), t ~= nil)
  if not t then
    return
  end
  local title = t.title or ""
  local content = t.content or ""
  self:getUiByName(UiNameList.HelpFrameTitle):Show()
  self:getUiByName(UiNameList.HelpFrameTitleName):SetText(title)
  self:getUiByName(UiNameList.HelpFrameContent):SetText(content, 55, 54, 47)
end

function ShopAdvertLotteryView:RefreshRewardListView(listData)
  listData = listData or {}
  local listLen = #listData
  local uiFrame = self:getUiByName(UiNameList.RewardListFrameList)
  local column = Cfg.RewardListView.Column
  local row = math.ceil(listLen / column)
  local scaleY = UIFrameMgr:GetScreenScaleY()
  local listWidth = uiFrame:GetWidth()
  local listHeight = uiFrame:GetHeight()
  local itemHeight = Cfg.RewardListView.Item.Size.h
  local panelHeight = itemHeight * row / scaleY
  if listHeight > panelHeight then
    panelHeight = listHeight
  end
  uiFrame:initData(listWidth, listHeight, 1, column, true)
end

function ShopAdvertLotteryView:getPrizeText()
  return self:getUiByName(UiNameList.PrizeText)
end

function ShopAdvertLotteryView:DoPlayParticleDou(isStop)
  local pView = self:getUiByName(UiNameList.ParticleDou)
  local particlePath = "particles/ui_zp_dou.ent"
  if isStop then
    pView:deleteBackgroundEffect(particlePath)
    return
  end
  pView:deleteBackgroundEffect(particlePath)
  pView:Show()
  pView:addBackgroundEffect(particlePath, -1, 102, -290)
end

function ShopAdvertLotteryView:DoPlayParticleLight(isStop)
  local pView = self:getUiByName(UiNameList.ParticleLight)
  local particlePath = "particles/ui_zp_deng.ent"
  if isStop then
    pView:deleteBackgroundEffect(particlePath)
    return
  end
  pView:deleteBackgroundEffect(particlePath)
  pView:Show()
  pView:addBackgroundEffect(particlePath, -0.5, 100, -290)
end

function ShopAdvertLotteryView:ResetParticle()
  self:getUiByName(UiNameList.ParticleDou):Hide()
  self:getUiByName(UiNameList.ParticleLight):Hide()
end

function ShopAdvertLotteryView:__setQuality(item, quality)
  quality = quality or 0
  local file = "ui/mobile/texture0/pandabox.xml"
  local tPathList = {
    [1] = "img_icon_shortcut_y",
    [2] = "img_icon_shortcut_p"
  }
  local tPath = tPathList[quality]
  if tPath then
    item.qualityBg:SetTextureHuiresXml(file)
    item.qualityBg:SetTexUV(tPath)
  end
  mnw.interface:setUiVisible(item.qualityBg, quality == 1 or quality == 2)
end

local FingerScale = 1
local ScaleSpeed = 0.1

function ShopAdvertLotteryView:OnFingerUpdate()
  FingerScale = FingerScale + ScaleSpeed
  if 1.3 < FingerScale then
    FingerScale = 1.3
    ScaleSpeed = -0.05
  elseif FingerScale < 1 then
    FingerScale = 1
    ScaleSpeed = 0.05
  end
  local width = 100 * FingerScale
  local height = 100 * FingerScale
  getglobal("ShopAdvertLotteryWatchAdRockFinger1"):SetSize(width, height)
end

function ShopAdvertLotteryView:updateRewardItem(cell, idx, data)
  if not (cell and data) or idx < 0 then
    return
  end
  local iconBg = self:GetChild("IconBg", cell)
  local icon = self:GetChild("Icon", cell)
  local check = self:GetChild("Check", cell)
  local light = self:GetChild("Light", cell)
  local descBg = self:GetChild("DescBkg", cell)
  local desc = self:GetChild("Desc", cell)
  local tag = self:GetChild("TagIcon", cell)
  local tagName = self:GetChild("TagName", cell)
  local itemNum = self:GetChild("Num", cell)
  itemNum:Show()
  itemNum:SetText("x" .. data.awardDef.num)
  descBg:Hide()
  desc:Hide()
  check:Hide()
  tag:Hide()
  tagName:Hide()
  if light then
    if data.awardDef.level == 1 then
      light:SetUVAnimation(100, true)
    else
      light:Hide()
    end
  end
  if 0 < data.awardDef.level then
    iconBg:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
    iconBg:SetTexUV(string.format("%s", self.define.awardBgName[data.awardDef.level]))
  end
  SetItemIcon(icon, data.itemId)
end

function ShopAdvertLotteryView:SetChooseRewardFrameVisible(bView)
  self.chooseRewardFrame = getglobal("ShopAdvertLotteryChooseRewardFrame")
  if bView then
    self.chooseRewardFrame:Show()
    self:InitChooseRewardPanel()
  else
    self.chooseRewardFrame:Hide()
  end
end

function ShopAdvertLotteryView:InitChooseRewardPanel()
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  self:InitChooseRewardListView()
  local title = self:GetChild("TitleName", self.chooseRewardFrame)
  title:SetText(GetS(70573))
  local btnCostNum = self:GetChild("ConfirmCostNum", self.chooseRewardFrame)
  btnCostNum:SetText(ctrl:GetChooseAwardCostNum(0))
  self.chooseRewardRefreshTime = self:GetChild("TitleTime", self.chooseRewardFrame)
  local day, hour, minute = GetDayTime(ctrl:GetChooseAwardRefreshLeftTime())
  local text = table.concat({
    day,
    " ",
    GetS(3118),
    " ",
    hour,
    " ",
    GetS(558),
    " ",
    minute,
    " ",
    GetS(4975)
  })
  self.chooseRewardRefreshTime:SetText(GetS(70729, text))
  local awardid = ctrl:GetCurChooseAward()
  local data = ctrl:GetChooseAwardData(awardid)
  local itemId = data and data.itemId or 0
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "-", "view", {
    standby1 = math.ceil(ctrl:GetChooseAwardRefreshLeftTime() / 60 / 60 / 24)
  })
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "Comfirm", "view", {
    slot = ctrl:GetCurChooseAwardIndex(),
    standby1 = ctrl:GetChooseAwardCostNum(),
    standby2 = itemId
  })
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "Close", "view")
end

function ShopAdvertLotteryView:InitChooseRewardListView()
  if not self.chooseRewardListView then
    self.chooseRewardListView = self:GetChild("ListView", self.chooseRewardFrame)
  end
  local awardList = GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):GetChooseAwardList()
  if not awardList or #awardList == 0 then
    print("error: InitChooseRewardListView awardList is empty!")
    return
  end
  self.chooseRewardListView:initData(#awardList * 100, 150, 1, #awardList, false)
end

function ShopAdvertLotteryView:UpdateChooseAward(item, idx, data)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  local descBg = self:GetChild("DescBkg", item, idx, data)
  local desc = self:GetChild("Desc", item, idx, data)
  local tag = self:GetChild("TagIcon", item, idx, data)
  local tagName = self:GetChild("TagName", item, idx, data)
  local isOwned = ctrl:isChooseAwardAlreadyOwned(data.awardid)
  if isOwned then
    descBg:Show()
    desc:Show()
    desc:SetText(GetS(70589))
  else
    descBg:Hide()
    desc:Hide()
  end
  local curSelIndex = ctrl:GetCurChooseAwardIndex()
  if curSelIndex == idx then
    descBg:Show()
    desc:Show()
    desc:SetText(GetS(70588))
  end
  if data.awardDef.tag and data.awardDef.tag ~= 0 then
    tag:Show()
    tagName:Show()
    if data.awardDef.tag == 1 then
      tagName:SetText(GetS(70586))
    else
      tagName:SetText(GetS(70587))
    end
  else
    tag:Hide()
    tagName:Hide()
  end
  standReportEvent("22", "SHOP_WELFARE_OPTIONALAWARDS", "PropButton", "view", {
    slot = idx,
    standby1 = itemId,
    standby2 = isOwned and 1 or 2
  })
end

function ShopAdvertLotteryView:UpdateChooseRewardFrameCell(tableview, idx, data)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local tableViewName = "ShopAdvertLotteryChooseRewardFrameListView"
    local itemName = tableViewName .. "Item" .. uiidx
    local templateName = "ShopRewardBigItemTemplate"
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  else
    cell:Show()
  end
  cell:Show()
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  local awardid = ctrl:GetChooseAwardIDByIdx(idx + 1)
  local awardDef = ctrl:GetChooseAwardData(awardid)
  if awardDef then
    local itemId = awardDef.itemId
    cell:SetClientUserData(0, awardid)
    self:updateRewardItem(cell, idx + 1, {
      awardid = awardid,
      awardDef = awardDef,
      itemId = itemId
    })
    self:UpdateChooseAward(cell, idx + 1, {
      awardid = awardid,
      awardDef = awardDef,
      itemId = itemId
    })
  end
  return cell
end

function ShopAdvertLotteryView:SetRewardDisplayFrameVisible(bView, awardList)
  local frame = getglobal("ShopAdvertRewardItemFrame")
  if not frame then
    return
  end
  if bView then
    frame:Show()
  else
    frame:Hide()
    return
  end
  local itemTotalNum = #awardList
  local xOffset = 200
  local yOffset = 101
  local ctrl = GetInst("UIManager"):GetCtrl("ShopAdvertLottery")
  local MAX_AWARD_NUM = 10
  for i = 1, MAX_AWARD_NUM do
    local item = self:GetChild("RewardItem" .. i, frame)
    local awardid = awardList[i]
    if awardid and ctrl:GetAwardData(awardid) then
      local awardDef = ctrl:GetAwardData(awardid)
      awardDef = awardDef or ctrl:GetChooseAwardData(awardid)
      local itemId = awardDef.itemId
      local light = self:GetChild("Light", item)
      local icon = self:GetChild("Icon", item)
      local iconBg = self:GetChild("IconBg", item)
      local itemName = self:GetChild("Name", item)
      local itemNum = self:GetChild("Num", item)
      local effect = self:GetChild("Effect", item)
      if itemTotalNum == 1 then
        if i == 1 then
          item:SetPoint("center", "ShopAdvertRewardItemFrameBkg", "center", 0, 0)
        else
          item:Hide()
        end
      elseif itemTotalNum == 10 then
        item:SetPoint("topleft", "ShopAdvertRewardItemFrameBkg", "topleft", xOffset + math.mod(i - 1, 5) * 159, yOffset + math.floor((i - 1) / 5) * 186)
      end
      item:Show()
      effect:Show()
      effect:SetUVAnimation(50, false)
      if light then
        if awardDef.level == 1 then
          light:SetUVAnimation(100, true)
          light:Show()
        else
          light:Hide()
        end
      end
      itemNum:SetText("x" .. awardDef.num)
      SetItemIcon(icon, itemId)
      itemName:SetText(ItemDefCsv:get(itemId).Name)
      if 0 < awardDef.level then
        iconBg:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
        iconBg:SetTexUV(string.format("%s", self.define.awardBgName[awardDef.level]))
      end
    else
      item:Hide()
    end
  end
end

function ShopAdvertLotteryView:ChooseRewardFrameItemDetailClicked(itemSelIndex)
  for i = 1, #GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):GetChooseAwardList() do
    local cell = self.chooseRewardListView:cellAtIndex(i - 1)
    local check = self:GetChild("Check", cell)
    if cell then
      if itemSelIndex == i then
        check:Show()
      else
        check:Hide()
      end
    end
  end
end

function ShopAdvertLotteryView:SetCurSetReward(awardid)
  local awardDef = GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):GetChooseAwardData(awardid)
  if awardDef then
    local itemId = awardDef.itemId
    local curRewardIcon = self:GetChild("ChooseRewardBtnSelRewardIcon", self.showAdvertLotteryFrame)
    SetItemIcon(curRewardIcon, itemId)
  end
end

function ShopAdvertLotteryView:RefreshScrollAward()
  if self.lbl_refresh_time then
    local leftTime = GetInst("UIManager"):GetCtrl("ShopAdvertLottery"):GetAwardRefreshLeftTime()
    local day, hour, minute = GetDayTime(leftTime)
    local text = table.concat({
      day,
      " ",
      GetS(3118),
      " ",
      hour,
      " ",
      GetS(558),
      " ",
      minute,
      " ",
      GetS(4975)
    })
    self.lbl_refresh_time:SetText(GetS(70729, text))
    if leftTime < 0 then
      WWW_file_minidian_lottery_config()
      return
    end
  end
  if not self.rewardDisplayList or #self.rewardDisplayList == 0 then
    return
  end
  if #self.rewardDisplayList < 2 then
    return
  end
  for i, info in pairs(self.rewardDisplayList) do
    local xOffset = -1
    local item = info.item
    local posX = item:GetAnchorOffsetX() + xOffset
    local posY = info.pos.y
    if posX < -62 then
      posX = self.posOffset.endPos.x
      item:SetPoint("left", "ShopAdvertLotteryCycleScrollFrame", "left", posX, posY)
    else
      item:SetPoint("left", "ShopAdvertLotteryCycleScrollFrame", "left", posX, posY)
    end
    info.pos = {x = posX, y = posY}
  end
end

function ShopAdvertLotteryView:OnAnimationUpdate()
  self:RefreshScrollAward()
end

function ShopAdvertLotteryView:PlayFireAnimation(callfunc)
  getglobal("ShopAdvertLotteryClamp"):Hide()
  getglobal("ShopAdvertLotteryClampAnim"):SetUVAnimation(90, false)
  threadpool:wait(2.2)
  getglobal("ShopAdvertLotteryClamp"):Show()
  if callfunc then
    callfunc()
  end
end

function ShopAdvertLotteryView:InitUI()
  getglobal("ShopAdvertLotteryClamp"):Show()
  self:ShowRockEffect()
  self:ShowChooseRewardEffect()
  self:ShowLightEffect()
end

function ShopAdvertLotteryView:ShowRockEffect()
  getglobal("ShopAdvertLotteryWatchAdRockEffect"):SetUVAnimation(90, true)
end

function ShopAdvertLotteryView:ShowChooseRewardEffect()
  getglobal("ShopAdvertLotteryChooseRewardBtnEffect"):SetUVAnimation(60, true)
end

function ShopAdvertLotteryView:ShowLightEffect()
  getglobal("ShopAdvertLotteryLeftLightEffect"):SetUVAnimation(600, true)
  getglobal("ShopAdvertLotteryRightLightEffect"):SetUVAnimation(600, true)
end

function ShopAdvertLotteryView:UpdateMiniPoint(val)
  getglobal("ShopAdvertLotteryMiniDotFrameNum"):SetText(val)
end

function ShopAdvertLotteryView:UpdateLotteryTicket(val)
  getglobal("ShopAdvertLotteryTicketFrameNum"):SetText(val)
end

function ShopAdvertLotteryView:ShowLotteryBtn(type)
  if type == self.define.lotteryStyle.none then
    getglobal("ShopAdvertLotteryReturn"):Hide()
    getglobal("ShopAdvertLotteryBuy1"):Hide()
    getglobal("ShopAdvertLotteryBuy10"):Hide()
    getglobal("ShopAdvertLotteryTicketBtn"):Hide()
    getglobal("ShopAdvertLotteryMiniDotBtn"):Show()
  elseif type == self.define.lotteryStyle.miniPoint or type == self.define.lotteryStyle.ticket then
    getglobal("ShopAdvertLotteryReturn"):Show()
    getglobal("ShopAdvertLotteryBuy1"):Show()
    getglobal("ShopAdvertLotteryBuy10"):Show()
    getglobal("ShopAdvertLotteryTicketBtn"):Hide()
    getglobal("ShopAdvertLotteryMiniDotBtn"):Hide()
    if type == self.define.lotteryStyle.miniPoint then
      getglobal("ShopAdvertLotteryBuy1CostIcon"):SetTexture("items/icon10009.png")
      getglobal("ShopAdvertLotteryBuy10CostIcon"):SetTexture("items/icon10009.png")
    elseif type == self.define.lotteryStyle.ticket then
      getglobal("ShopAdvertLotteryBuy1CostIcon"):SetTexture("items/icon10055.png")
      getglobal("ShopAdvertLotteryBuy10CostIcon"):SetTexture("items/icon10056.png")
    end
  end
end

function ShopAdvertLotteryView:SetBigAwardBtnStatus(isSelect)
  if isSelect then
    getglobal("ShopAdvertLotteryChooseRewardFrameConfirm"):SetGray(true)
    getglobal("ShopAdvertLotteryChooseRewardFrameConfirm"):Disable()
  else
    getglobal("ShopAdvertLotteryChooseRewardFrameConfirm"):SetGray(false)
    getglobal("ShopAdvertLotteryChooseRewardFrameConfirm"):Enable()
  end
end
