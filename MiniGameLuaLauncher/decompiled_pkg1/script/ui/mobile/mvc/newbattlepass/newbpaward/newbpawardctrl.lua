local NewBPAwardCtrl = Class("NewBPAwardCtrl", ClassList.UIBaseCtrl)

function NewBPAwardCtrl:Create(param)
  return ClassList.NewBPAwardCtrl.new(param)
end

function NewBPAwardCtrl:Init(param)
  self.pupAvatarParam = nil
  self.pupSkinParam = nil
  self.pupSkinIndex = 1
  self.enableEscapeClose = true
end

function NewBPAwardCtrl:Start()
end

function NewBPAwardCtrl:Refresh()
  self.pupAvatarParam = nil
  self.pupSkinParam = nil
  local inComing = self.model:GetIncomingParam()
  self.model:SetAwardData(inComing)
  self.view:setViewBottons(inComing.bAddReward)
  self.view:RefreshList(inComing)
  self.view:Refresh()
  self:CheckAvatar()
  self:CheckSkin()
  if not inComing.notPopSkinAvatar then
    self:PupSkinAndAvatar()
  end
  GetMusicManager():PlaySound2D("sounds/ui/info/book_seriesunlock.ogg", 1)
  local reportids = {}
  for i = 1, #inComing.LevelReward do
    table.insert(reportids, inComing.LevelReward[i].ItemId)
  end
  local stdby1 = table.concat(reportids, ",")
  local BPReward = {}
  local stdby2 = 0
  if inComing.AddedReward and 0 < #inComing.AddedReward then
    for i = 1, #inComing.AddedReward do
      table.insert(BPReward, inComing.AddedReward[i].ItemId)
    end
    stdby2 = table.concat(BPReward, ",")
  end
  local bPurchase_card = GetInst("NewBattlePassDataManager"):IsBPPlayerHaveCard()
  local stdby3 = bPurchase_card and 1 or 0
  standReportEvent("55", "NEW_BP_ALLRECEIVE", "-", "view", {
    standby1 = stdby1,
    standby2 = stdby2,
    standby3 = stdby3
  })
end

function NewBPAwardCtrl:CheckAvatar()
  local awards = self.model:GetAwardData()
  local gainParam = {
    gainType = 4,
    id = {},
    isLimit = false
  }
  
  local function checkItem(item)
    local itemDef = DefMgr:getItemDef(item.ItemId)
    if itemDef.ShowType == 3 then
      table.insert(gainParam.id, itemDef.ShowId)
    end
    if itemDef.ShowQuality == 5 then
      gainParam.isLimit = true
    end
  end
  
  if awards.LevelReward then
    for i = 1, #awards.LevelReward do
      checkItem(awards.LevelReward[i])
    end
  end
  if #gainParam.id == 0 then
    return
  end
  self.pupAvatarParam = gainParam
end

function NewBPAwardCtrl:CheckSkin()
  local awards = self.model:GetAwardData()
  local gainParam = {
    gainType = 3,
    id = {},
    isLimit = false
  }
  
  local function checkItem(item)
    local itemDef = DefMgr:getItemDef(item.ItemId)
    if itemDef.ShowType == 1 then
      table.insert(gainParam.id, itemDef.ShowId)
    end
    if itemDef.ShowQuality == 5 then
      gainParam.isLimit = true
    end
  end
  
  if awards.LevelReward then
    for i = 1, #awards.LevelReward do
      checkItem(awards.LevelReward[i])
    end
  end
  if #gainParam.id == 0 then
    return
  end
  self.pupSkinParam = gainParam
end

function NewBPAwardCtrl:PupSkinAndAvatar()
  if self.pupSkinParam then
    self.pupSkinIndex = 1
    self:LoopPupSkin()
  elseif self.pupAvatarParam then
    GetInst("UIManager"):Open("ShopGain", self.pupAvatarParam)
  end
end

function NewBPAwardCtrl:LoopPupSkin()
  local skinId = self.pupSkinParam.id[self.pupSkinIndex]
  if self.pupSkinParam.isLimit then
    self.pupSkinIndex = self.pupSkinIndex + 1
    return
  end
  if skinId then
    local gainParam = {
      gainType = 3,
      id = skinId,
      call = function()
        self.pupSkinIndex = self.pupSkinIndex + 1
        self:LoopPupSkin()
      end
    }
    GetInst("UIManager"):Open("ShopGain", gainParam)
  elseif self.pupAvatarParam then
    GetInst("UIManager"):Open("ShopGain", self.pupAvatarParam)
  end
end

function NewBPAwardCtrl:ConfirmBtn_OnClick()
  standReportEvent("55", "NEW_BP_ALLRECEIVE", "Sure", "click")
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewBPAwardCtrl:ToBuyCardmBtn_OnClick()
  standReportEvent("55", "NEW_BP_ALLRECEIVE", "BuyBP", "click")
  local miniUIManager = GetInst("MiniUIManager")
  miniUIManager:OpenUI("buy", "miniui/miniworld/battlepass_buy", "NewBPBuyCardFuiAutoGen")
  GetInst("UIManager"):Close(self.define.uiName)
end

function NewBPAwardCtrl:OnMouseEnter_PCShow()
  local itemID = this:GetClientUserData(0)
  if itemID then
    SetMTipsInfo(-1, this:GetName(), true, itemID)
  end
end

function NewBPAwardCtrl:OnMouseLeave_PCShow()
  HideMTipsInfo()
end

function NewBPAwardCtrl:ShowMobile_OnClick()
  local itemID = this:GetClientUserData(0)
  if itemID then
    local itemDef = DefMgr:getItemDef(itemID)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 1, itemID, itemID, this:GetName())
    end
    selectCreateItemId = itemID
  end
end
