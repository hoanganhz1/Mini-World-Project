local NewBattlePassExchangeView = Class("NewBattlePassExchangeView", ClassList.UIBaseView)

function NewBattlePassExchangeView:Create(param)
  return ClassList.NewBattlePassExchangeView.new(param)
end

function NewBattlePassExchangeView:Init(param)
  self.panlName = "NewBattlePassExchange"
  self.panelUI = getglobal(self.panlName)
  self.listView = getglobal(self.panlName .. "List")
  self.listViewPanel = getglobal(self.panlName .. "ListPlane")
end

function NewBattlePassExchangeView:Refresh()
  local def = self.define.ListViewDefine
  self.listView:initData(def.width, def.height, def.row, def.column)
end

function NewBattlePassExchangeView:checkIsOwned(itemId, skinId, ownCount)
  local isOwned = false
  local isGetOne = 0 < ownCount
  if ItemUseSkinDefTools:isAvatarItem(itemId) and (ItemUseSkinDefTools:checkAvatarOwned(itemId, true) or isGetOne) then
    isOwned = true
  end
  if skinId and type(skinId) == "number" and 0 < skinId and (0 > AccountManager:getAccountData():getSkinTime(skinId) or isGetOne) then
    isOwned = true
  elseif not skinId or skinId and type(skinId) == "number" and skinId == 0 then
    local recycleDef = DefMgr:getRecycleDef(itemId)
    if recycleDef and recycleDef.Type == 3 then
      local skinId = recycleDef.InvolvedID
      if skinId and (0 > AccountManager:getAccountData():getSkinTime(skinId) or isGetOne) then
        isOwned = true
      end
    end
  end
  if not isOwned then
    ZoneLoadHeadFrameConfig()
    for key, value in ipairs(g_heads_frame_config or {}) do
      if value.ItemID == itemId then
        local open_, left_ = func_has_opened_head_frames(value.FrameID)
        if open_ == 3 or isGetOne then
          isOwned = true
          break
        end
      end
    end
  end
  return isOwned
end

function NewBattlePassExchangeView:ResetCellData(cell, exchangeData, index, count)
  if cell and exchangeData then
    local Light = self:GetChild("Light", cell)
    local Icon = self:GetChild("Icon", cell)
    local Num = self:GetChild("Num", cell)
    local LimitTip = self:GetChild("LimitTip", cell)
    local ownedTip = self:GetChild("OwnedTip", cell)
    if exchangeData.Type == 2 then
      local actorBody = NewBattlePass_getActorBody()
      for key, value in pairs(exchangeData.AvatarList) do
        GetInst("ShopService"):CheckSkinPartRes(value, actorBody, nil, false)
      end
    end
    Light:Hide()
    Num:SetText("x" .. exchangeData.Count)
    SetItemIcon(Icon, exchangeData.GoodsItem)
    ownedTip:SetText(GetS(70454))
    local count = GetInst("NewBattlePassDataManager"):GetBPPlayerExchangeState(exchangeData.GoodId)
    if exchangeData.Limit == 1 then
      LimitTip:Show()
      LimitTip:SetText(GetS(70427) .. " " .. count .. "/" .. exchangeData.LimitCount)
    elseif exchangeData.Limit == 2 then
      LimitTip:Show()
      LimitTip:SetText(GetS(70428) .. " " .. count .. "/" .. exchangeData.LimitCount)
    else
      LimitTip:Hide()
    end
    local ExchangeBtn = self:GetChild("ExchangeBtn", cell)
    ExchangeBtn:SetClientString(index .. "")
    cell:SetClientString(index .. "")
    local ExchangeBtn_Num = self:GetChild("Num", ExchangeBtn)
    ExchangeBtn_Num:SetText("x" .. exchangeData.Price)
    local bOwner = self:checkIsOwned(exchangeData.GoodsItem, exchangeData.ModelId, count)
    if bOwner then
      ExchangeBtn:Hide()
      ownedTip:Show()
    else
      ExchangeBtn:Show()
      ownedTip:Hide()
    end
  end
end

function NewBattlePassExchangeView:UpdateCellSelectStatus(cell, isSelect)
  if not cell then
    return
  end
  local light = self:GetChild("Light", cell)
  if light then
    if isSelect then
      light:Hide()
    else
      light:Show()
    end
  end
end
