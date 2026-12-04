local RewardDisplayFactory = {ChameleonUnlockDisplay = nil, MiniCoinDisplay = nil}
_G.RewardDisplayFactory = RewardDisplayFactory
local AbsRewardDisplay = {}
AbsRewardDisplay.__index = AbsRewardDisplay

function AbsRewardDisplay:construct()
end

function AbsRewardDisplay:show()
end

function AbsRewardDisplay:superConfirm()
  local RewardDisplay = RewardDisplayFactory:unwrap(self)
  if RewardDisplay then
    RewardDisplay:show()
  end
end

function AbsRewardDisplay:onConfirm()
  self:superConfirm()
end

function AbsRewardDisplay:onUpdate()
end

function AbsRewardDisplay:empty()
  return true
end

function AbsRewardDisplay:filterPrintMembers()
  return {m_clsRewardDisplayHolder = true}
end

local AbsChameleonUnlockDisplay = {}
ClassesCache:insertSuperClass(AbsChameleonUnlockDisplay, AbsRewardDisplay)

function AbsChameleonUnlockDisplay:onRecycle()
  self.m_iSkinId = 0
end

function AbsChameleonUnlockDisplay:construct(iSkinId, bShowUnlockTips)
  self:setSkinId(iSkinId)
  if bShowUnlockTips ~= nil then
    self:setShowUnlockTips(bShowUnlockTips)
  end
end

function AbsChameleonUnlockDisplay:setSkinId(iSkinId)
  self.m_iSkinId = iSkinId or 0
  self.m_bShowUnlockTips = iSkinId == 34
  return self
end

function AbsChameleonUnlockDisplay:setShowUnlockTips(bShowUnlockTips)
  self.m_bShowUnlockTips = bShowUnlockTips
  return self
end

function AbsChameleonUnlockDisplay:setSkinItemId(iSkinItemId)
  local iSkinId = ItemUseSkinDefTools:getSkinIDByItemID(iSkinItemId)
  self:setSkinId(iSkinId)
  return self
end

function AbsChameleonUnlockDisplay:show()
  RewardDisplayFactory:setChameleonUnlockDisplay(self)
  getglobal("ARUnlockResultFrame"):Show()
  if self.m_bShowUnlockTips then
    self:showTips(20305)
  else
    self:showSkin(self.m_iSkinId)
  end
end

function AbsChameleonUnlockDisplay:onFail(errorCode)
  RewardDisplayFactory:setChameleonUnlockDisplay(self)
  local t_ErrorCodeToString = _G.t_ErrorCodeToString
  local tipsId
  if errorCode == ErrorCode.FAILED then
    tipsId = 4908
  else
    tipsId = t_ErrorCodeToString[errorCode]
  end
  if tipsId == nil then
    tipsId = 4908
  end
  self:showTips(tipsId)
  getglobal("ARUnlockResultFrame"):Show()
end

function AbsChameleonUnlockDisplay:showSkin(iSkinId)
  local skinDef = RoleSkinCsv:get(iSkinId)
  if skinDef == nil then
    return
  end
  getglobal("ARUnlockResultFrameSuccessTitle"):Show()
  getglobal("ARUnlockResultFrameSuccessTitleBkg"):Show()
  getglobal("ARUnlockResultFrameSuccessTitle"):SetText(GetS(907, skinDef.Name))
  getglobal("ARUnlockResultFrameSuccessName"):SetText(skinDef.Name)
  local modelview = getglobal("ARUnlockResultFrameSuccessView")
  local SkinViewScale = 1
  getglobal("ARUnlockResultFrameSuccess"):SetClientUserData(0, iSkinId)
  local player = UIActorBodyManager:getSkinBody(iSkinId, false)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    modelview:attachActorBody(player)
  else
    player:attachUIModelView(modelview)
  end
  player:setScale(0.95 * SkinViewScale)
  modelview:playActorAnim(100108, 0)
  modelview:stopEffect(1038, 0)
  modelview:addBackgroundEffect("particles/shop_unlock.ent", 0, 80, 150)
  if skinDef.ShowTimeEffect ~= nil then
    modelview:playEffect(skinDef.ShowTimeEffect, 0)
  end
  SkinViewScale = 0.2
  getglobal("ARUnlockResultFrameSuccessEffect"):SetSize(600 * SkinViewScale, 360 * SkinViewScale)
  getglobal("ARUnlockResultFrameSuccess"):Show()
  getglobal("ARUnlockResultFrameBkg"):Show()
  getglobal("ARUnlockResultFrameFail"):Hide()
  getglobal("ARUnlockResultFrameSuccessConfirmBtn"):Show()
  getglobal("ARUnlockResultFrameSuccessShareBtn"):Show()
  GetMusicManager():PlaySound2D("sounds/ui/info/shop_unlock.ogg", 1)
end

function AbsChameleonUnlockDisplay:showTips(descId)
  local Desc = getglobal("ARUnlockResultFrameFailDesc")
  Desc:SetText(GetS(descId))
  getglobal("ARUnlockResultFrameSuccess"):Hide()
  getglobal("ARUnlockResultFrameFail"):Show()
  getglobal("ARUnlockResultFrameBkg"):Show()
end

function AbsChameleonUnlockDisplay:onConfirm()
  local skinModel = getglobal("ARUnlockResultFrameSuccess"):GetClientUserData(0)
  local modelview = getglobal("ARUnlockResultFrameSuccessView")
  modelview:stopEffect(1038, 0)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    modelview:detachActorBody(player)
  else
  end
  getglobal("ARUnlockResultFrame"):Hide()
  self:superConfirm()
  if getglobal("ShareOnGetItem"):IsShown() then
    getglobal("ShareOnGetItem"):Hide()
  end
end

function AbsChameleonUnlockDisplay:onShareBtnClick()
  local skinModel = getglobal("ARUnlockResultFrameSuccess"):GetClientUserData(0)
  local tShareParams = {}
  tShareParams.shareType = t_share_data.ShareType.CHAMELEON
  tShareParams.skinId = skinModel
  t_share_data:SetMiniShareParameters(tShareParams, self)
  SetShareScene("skin", skinModel)
  ShareToDynamic:SetActionParameter(2)
  getglobal("ARUnlockResultFrameBkg"):Hide()
  getglobal("ShareOnGetItem"):Show()
  if getglobal("ARUnlockResultFrameSuccess"):IsShown() then
    getglobal("ARUnlockResultFrameSuccessTitle"):Hide()
    getglobal("ARUnlockResultFrameSuccessTitleBkg"):Hide()
    getglobal("ARUnlockResultFrameSuccessConfirmBtn"):Hide()
    getglobal("ARUnlockResultFrameSuccessShareBtn"):Hide()
  end
  local skinDef = RoleSkinCsv:get(skinModel)
  print("onShareBtnClick(): getmetatable(skinDef) = ", getmetatable(skinDef))
  getglobal("ShareOnGetItemShareTitleTitle1"):SetText(skinDef.Desc)
  if not GetClientInfo():isPC() then
    local shareUrl = GetBaseShareUrl() .. "&type=skin&i=" .. tostring(skinModel)
    local shareContent = GetS(1503, skinDef.Name)
    StartShareOnGetItem("skin", self.m_iSkinId, shareUrl, "", shareContent)
  else
    MiniwShare("", "")
  end
end

function AbsChameleonUnlockDisplay:onTipsBtnClick()
  if self.m_bShowUnlockTips then
    self:showSkin(self.m_iSkinId)
    getglobal("ARUnlockResultFrame"):Show()
  else
    getglobal("ARUnlockResultFrame"):Hide()
    self:superConfirm()
  end
end

local AbsItemDisplay = {}
ClassesCache:insertSuperClass(AbsItemDisplay, AbsRewardDisplay)

function AbsItemDisplay:onRecycle()
  self.m_szTitle = GetS(3160)
  self.m_szItemDesc = ""
  self.m_aItemList = {}
end

function AbsItemDisplay:construct(itemId, itemNum, szTitle, szItemDesc)
  self:addItem(itemId, itemNum):setTitle(szTitle):setItemDesc(szItemDesc)
end

function AbsItemDisplay:showFrame()
  local aItemList = self.m_aItemList
  if self:empty() then
    self:superConfirm()
    return
  end
  local itemId = aItemList[1].id
  local itemNum = aItemList[1].num
  local szTitle = aItemList[1].title or self.m_szTitle
  local szItemDesc = aItemList[1].desc or self.m_szItemDesc
  local icon = getglobal("GameRewardFrameIcon")
  local iconName = getglobal("GameRewardFrameIconName")
  local uiItemDesc = getglobal("GameRewardFrameItemDesc")
  SetItemIcon(icon, itemId)
  UpdateActivityRewardListByItemid(itemId)
  local itemDef = ItemDefCsv:get(itemId)
  local _, _, modelID = string.find(itemDef.Icon, "%p%a+%d+_(%d+)")
  print("UpdateRewardFrame1", itemDef.Type, itemDef.Icon, modelID)
  if itemDef.Type and tonumber(itemDef.Type) and tonumber(itemDef.Type) == 6 and modelID then
    GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(tonumber(modelID))
  end
  if itemNum then
    iconName:SetText(itemDef.Name .. "\195\151" .. itemNum)
  else
    iconName:SetText(itemDef.Name)
  end
  if szTitle and type(szTitle) == "string" then
    getglobal("GameRewardFrameTitleName"):SetText(szTitle)
  end
  if szItemDesc and type(szItemDesc) == "string" then
    uiItemDesc:Show()
    uiItemDesc:SetText(szItemDesc)
  else
    uiItemDesc:Hide()
  end
  getglobal("GameRewardFrameGetBtnEffect1"):SetUVAnimation(100, false)
  GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
  table.remove(aItemList, 1)
end

function AbsItemDisplay:show()
  self:showFrame()
  ShowGameRewardFrame(self)
end

function AbsItemDisplay:empty()
  local aItemList = self.m_aItemList
  return not aItemList or #aItemList <= 0
end

function AbsItemDisplay:onConfirm()
  local aItemList = self.m_aItemList
  if self:empty() then
    getglobal("GameRewardFrame"):Hide()
    self:superConfirm()
  else
    self:show()
  end
end

function AbsItemDisplay:setItemList(aItemList)
  self.m_aItemList = aItemList
  for i = 1, #aItemList do
    self:updateSkinPartOwnedFlag(aItemList[i].id)
    if ItemUseSkinDefTools:isMiniCoin(aItemList[i].id) or ItemUseSkinDefTools:isMiniBean(aItemList[i].id) then
      AccountManager:data_update()
    end
  end
  return self
end

function AbsItemDisplay:addItem(itemId, itemNum)
  local aItemList = self.m_aItemList
  if not aItemList then
    aItemList = {}
    self.m_aItemList = aItemList
  end
  aItemList[#aItemList + 1] = {id = itemId, num = itemNum}
  self:updateSkinPartOwnedFlag(itemId)
  return self
end

function AbsItemDisplay:setTitle(szTitle)
  self.m_szTitle = szTitle or GetS(3160)
  return self
end

function AbsItemDisplay:setItemDesc(szItemDesc)
  self.m_szItemDesc = szItemDesc or ""
  return self
end

function AbsItemDisplay:updateSkinPartOwnedFlag(itemId)
  local avatarModelID = ItemUseSkinDefTools:getAvatarModelIDByItemID(itemId)
  if avatarModelID then
    GetInst("ShopDataManager"):UpdateSkinPartOwnedFlag(avatarModelID)
  end
end

local AbsItemListDisplay = {}
ClassesCache:insertSuperClass(AbsItemListDisplay, AbsItemDisplay)

function AbsItemListDisplay:construct(aItemList, szTitle, szItemDesc)
  self:setItemList(aItemList):setTitle(szTitle):setItemDesc(szItemDesc)
end

local AbsSkinDisplay = {}
ClassesCache:insertSuperClass(AbsSkinDisplay, AbsRewardDisplay)

function AbsSkinDisplay:onRecycle()
  self.m_iSkinId = 0
  self.m_eExpireTimeType = 3
end

function AbsSkinDisplay:construct(iSkinId, eExpireTimeType)
  self:setSkinId(iSkinId):setExpireTimeType(eExpireTimeType)
end

function AbsSkinDisplay:show()
  GetInst("UIManager"):Open("ShopGain", {
    gainType = 5,
    id = self.m_iSkinId,
    days = self.m_eExpireTimeType,
    RewardDisplay = self
  })
end

function AbsSkinDisplay:setSkinId(iSkinId)
  self.m_iSkinId = iSkinId
  return self
end

function AbsSkinDisplay:setExpireTimeType(eExpireTimeType)
  self.m_eExpireTimeType = eExpireTimeType or 3
  return self
end

function AbsSkinDisplay:setSkinItemId(iSkinItemId)
  self.m_iSkinId = ItemUseSkinDefTools:getSkinIDByItemID(iSkinItemId)
  return self
end

local AbsMiniCoinDisplay = {}
ClassesCache:insertSuperClass(AbsMiniCoinDisplay, AbsRewardDisplay)

function AbsMiniCoinDisplay:onRecycle()
  self.m_bHasReceived = false
  self.m_bReceivedStartTick = 0
  if self.m_clsItemListDisplay then
    self.m_clsItemListDisplay:onRecycle()
  end
end

function AbsMiniCoinDisplay:construct(aItemList)
  self.m_bHasReceived = false
  self.m_bReceivedStartTick = 0
  if not self.m_clsItemListDisplay then
    self.m_clsItemListDisplay = RewardDisplayFactory:newItemListDisplay(self, nil, aItemList)
  else
    self.m_clsItemListDisplay:construct(aItemList)
  end
  self.m_clsItemListDisplay:setTitle(GetS(3160))
end

function AbsMiniCoinDisplay:show()
  RewardDisplayFactory:setMiniCoinDisplay(self)
  getglobal("ECommercialMiniCoinRewardFrame"):Show()
  getglobal("ECommercialMiniCoinRewardFrameEffect"):deleteBackgroundEffect("particles/baoxiang.ent")
  getglobal("ECommercialMiniCoinRewardFrameEffect"):addBackgroundEffect("particles/baoxiang.ent", 0, 120, 80)
  self.m_bHasReceived = true
  self.m_bReceivedStartTick = GetGameInfo():GetCurTick()
end

function AbsMiniCoinDisplay:onUpdate()
  if self.m_bHasReceived then
    local curTick = GetGameInfo():GetCurTick()
    if curTick - self.m_bReceivedStartTick >= 2000 then
      self.m_bHasReceived = false
      self:onEffectEnd()
    end
  end
end

function AbsMiniCoinDisplay:onConfirm()
  local ItemListDisplay = self.m_clsItemListDisplay
  if ItemListDisplay:empty() then
    getglobal("GameRewardFrame"):Hide()
    GameEventQue:postMiniCoinChange()
    UpdateMinilobbyMiniCoin()
    self:superConfirm()
  else
    ItemListDisplay:showFrame()
    ShowGameRewardFrame(self)
  end
end

function AbsMiniCoinDisplay:onEffectEnd()
  self.m_bHasReceived = false
  getglobal("ECommercialMiniCoinRewardFrame"):Hide()
  local ItemListDisplay = self.m_clsItemListDisplay
  ItemListDisplay:showFrame()
  ShowGameRewardFrame(self)
end

function RewardDisplayFactory:unwrap(class)
  local clsRewardDisplayHolder = class.m_clsRewardDisplayHolder
  local RewardDisplay = clsRewardDisplayHolder.m_clsRewardDisplay
  RewardDisplay = DecoratorUtils:unwrap(RewardDisplay)
  clsRewardDisplayHolder.m_clsRewardDisplay = RewardDisplay
  return RewardDisplay
end

function RewardDisplayFactory:newChameleonUnlockDisplay(clsHolder, clsInner, ...)
  local class = ClassesCache:obtain("ChameleonUnlockDisplay", AbsChameleonUnlockDisplay)
  DecoratorUtils:decorate(class, clsInner)
  class:construct(...)
  class.m_clsRewardDisplayHolder = clsHolder
  return class
end

function RewardDisplayFactory:newItemDisplay(clsHolder, clsInner, ...)
  local class = ClassesCache:obtain("ItemDisplay", AbsItemDisplay)
  DecoratorUtils:decorate(class, clsInner)
  class:construct(...)
  class.m_clsRewardDisplayHolder = clsHolder
  return class
end

function RewardDisplayFactory:newItemListDisplay(clsHolder, clsInner, ...)
  local class = ClassesCache:obtain("ItemListDisplay", AbsItemListDisplay)
  DecoratorUtils:decorate(class, clsInner)
  class:construct(...)
  class.m_clsRewardDisplayHolder = clsHolder
  return class
end

function RewardDisplayFactory:newSkinDisplay(clsHolder, clsInner, ...)
  local class = ClassesCache:obtain("SkinDisplay", AbsSkinDisplay)
  DecoratorUtils:decorate(class, clsInner)
  class:construct(...)
  class.m_clsRewardDisplayHolder = clsHolder
  return class
end

function RewardDisplayFactory:newMiniCoinDisplay(clsHolder, clsInner, ...)
  local class = ClassesCache:obtain("MiniCoinDisplay", AbsMiniCoinDisplay)
  DecoratorUtils:decorate(class, clsInner)
  class:construct(...)
  class.m_clsRewardDisplayHolder = clsHolder
  return class
end

function RewardDisplayFactory:setChameleonUnlockDisplay(ChameleonUnlockDisplay)
  self.ChameleonUnlockDisplay = ChameleonUnlockDisplay
end

function RewardDisplayFactory:setMiniCoinDisplay(MiniCoinDisplay)
  self.MiniCoinDisplay = MiniCoinDisplay
end

function RewardDisplayFactory:onConfirm()
  self.ChameleonUnlockDisplay:onConfirm()
end

function RewardDisplayFactory:onShareBtnClick()
  self.ChameleonUnlockDisplay:onShareBtnClick()
end

function RewardDisplayFactory:onTipsBtnClick()
  self.ChameleonUnlockDisplay:onTipsBtnClick()
end

function RewardDisplayFactory:onUpdate()
  self.MiniCoinDisplay:onUpdate()
end

local function cankaodiaoyong()
  local QRCodeScanner = _G.QRCodeScanner
  local ECommercialMiniCoinParser = QRCodeScanner.ECommercialMiniCoinParser
  QRCodeScanner.m_clsCurrentParser = ECommercialMiniCoinParser
  local RewardDisplay = ECommercialMiniCoinParser.m_clsRewardDisplay
  local itemList = {
    {
      id = 12840,
      num = 1,
      title = "\228\184\186\228\187\128\228\185\136",
      desc = "\230\152\175\229\155\160\228\184\186"
    },
    {
      id = 12841,
      num = 2,
      title = "\230\152\175\228\187\128\228\185\136",
      desc = "\233\130\163\230\152\175"
    },
    {
      id = 12842,
      num = 3,
      title = "\229\143\171\228\187\128\228\185\136",
      desc = "\229\144\141\228\184\186"
    }
  }
  local itemList2 = {
    {id = 12853, num = 2},
    {id = 12854, num = 2}
  }
  RewardDisplay = DecoratorUtils:recycleAll(RewardDisplay)
  ECommercialMiniCoinParser.m_clsRewardDisplay = nil
  RewardDisplay = RewardDisplayFactory:newSkinDisplay(ECommercialMiniCoinParser, RewardDisplay, 57, 3)
  RewardDisplay = RewardDisplayFactory:newSkinDisplay(ECommercialMiniCoinParser, RewardDisplay, 51, 2)
  RewardDisplay = RewardDisplayFactory:newSkinDisplay(ECommercialMiniCoinParser, RewardDisplay, 53, 1)
  RewardDisplay = RewardDisplayFactory:newSkinDisplay(ECommercialMiniCoinParser, RewardDisplay, 52, 4)
  RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(ECommercialMiniCoinParser, RewardDisplay, 34)
  RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(ECommercialMiniCoinParser, RewardDisplay, 36)
  RewardDisplay = RewardDisplayFactory:newChameleonUnlockDisplay(ECommercialMiniCoinParser, RewardDisplay, 35)
  RewardDisplay = RewardDisplayFactory:newItemListDisplay(ECommercialMiniCoinParser, RewardDisplay, itemList)
  ECommercialMiniCoinParser.m_clsRewardDisplay = RewardDisplay
  RewardDisplay:show()
end
