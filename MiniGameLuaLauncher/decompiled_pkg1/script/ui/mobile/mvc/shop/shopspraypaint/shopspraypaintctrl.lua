local ShopSprayPaintCtrl = Class("ShopSprayPaintCtrl", ClassList.UIBaseCtrl)
local nUpdateTime = 1

function ShopSprayPaintCtrl:Create(param)
  return ClassList.ShopSprayPaintCtrl.new(param)
end

function ShopSprayPaintCtrl:Init(param)
  self.typeTbl = {
    none = 0,
    sprayPaintShop = 1,
    ownedSprayPaint = 2
  }
  self.curType = self.typeTbl.sprayPaintShop
  self.itemSize = {width = 147, height = 185}
  self.maxLine = 4
  self.curPartType = 1
  self.selIndex = 1
end

function ShopSprayPaintCtrl:Start()
  self:Register()
end

function ShopSprayPaintCtrl:Refresh()
  self.view:UpdateView(self.model:GetIncomingParam())
  self.curType = self.typeTbl.sprayPaintShop
  getglobal("ShopSprayPaintNotBuySwitchBtnCheck"):Hide()
  getglobal("ShopSprayPaintOwnedSwitchBtnCheck"):Hide()
  self:ChangeTab(self.curType)
  self:InitPartSel()
  standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "-", "view")
end

function ShopSprayPaintCtrl_OnLoad()
  this:setUpdateTime(nUpdateTime)
end

function ShopSprayPaintCtrl:OnUpdate()
end

function ShopSprayPaintCtrl:ChangeTab(nType)
  if self.curType ~= nType then
    self.curType = nType
  end
  if self.curType == self.typeTbl.sprayPaintShop then
    self.view:ShowSprayPaintShop()
    self.view:HideOwnedSprayPaint()
  elseif self.curType == self.typeTbl.ownedSprayPaint then
    self.view:ShowOwnedSprayPaint()
    self.view:HideSprayPaintShop()
  end
  self:UpdateListview()
end

function ShopSprayPaintCtrl:ToShopBtnClicked()
  self:ChangeTab(self.typeTbl.sprayPaintShop)
end

function ShopSprayPaintCtrl:ToOwnedBtnClicked()
  self:ChangeTab(self.typeTbl.ownedSprayPaint)
end

function ShopSprayPaintCtrl:SwitchBtnClicked()
  local id = this:GetClientID()
  local notBuyCheckImg = getglobal("ShopSprayPaintNotBuySwitchBtnCheck")
  local ownedCheckImg = getglobal("ShopSprayPaintOwnedSwitchBtnCheck")
  if id == 1 then
    if notBuyCheckImg:IsShown() then
      notBuyCheckImg:Hide()
    else
      notBuyCheckImg:Show()
      ownedCheckImg:Hide()
    end
  elseif id == 2 then
    if ownedCheckImg:IsShown() then
      ownedCheckImg:Hide()
    else
      ownedCheckImg:Show()
      notBuyCheckImg:Hide()
    end
  end
  if notBuyCheckImg:IsShown() then
    self:ChangeTab(self.typeTbl.sprayPaintShop)
  elseif ownedCheckImg:IsShown() then
    self:ChangeTab(self.typeTbl.ownedSprayPaint)
    standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "-", "view")
  else
    self:ChangeTab(self.typeTbl.sprayPaintShop)
  end
  if #self:getItemDataTbl() > 0 then
    getglobal("ShopSprayPaintShowIconLayer"):Show()
    getglobal("ShopSprayPaintPage2Null"):Hide()
  else
    getglobal("ShopSprayPaintShowIconLayer"):Hide()
    getglobal("ShopSprayPaintPage2Null"):Show()
  end
  self:UpdateListview()
end

function ShopSprayPaintCtrl:getItemDataTbl()
  local data
  if self.curType == self.typeTbl.sprayPaintShop then
    if getglobal("ShopSprayPaintNotBuySwitchBtnCheck"):IsShown() then
      data = self.model:GetNotBuyShopSprayPaintTbl(self.curPartType)
    else
      data = self.model:GetAllShopSprayPaintTbl(self.curPartType)
    end
  elseif self.curType == self.typeTbl.ownedSprayPaint then
    data = self.model:GetOwnedShopSprayPaintTbl()
  end
  return data or {}
end

function ShopSprayPaintCtrl:UpdateListview()
  local list = self.view:GetListView()
  local data = self:getItemDataTbl()
  if 0 < #data then
    list:Show()
    list:setCurOffsetX(0)
    local row = math.ceil(#data / self.maxLine)
    local listWidth = 588
    local listHeight = 587
    list:initData(listWidth, listHeight, row, self.maxLine)
    list:SetWidth(listWidth)
    list:SetHeight(listHeight)
    self:SelIconByIndex(1)
  else
    list:Hide()
  end
end

function ShopSprayPaintListView_tableCellAtIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopSprayPaint")
  local itemdata = ctrl:getItemDataTbl()[index + 1]
  local templateName = "ShopSprayPaintItemTemplate"
  local cell, uiidx = tableView:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      "ShopSprayPaintListView",
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate("Frame", itemName, templateName, "ShopSprayPaintListView")
    cell:SetSize(ctrl.itemSize.width, ctrl.itemSize.height)
  end
  ctrl.view:UpdateCell(cell, itemdata, index + 1, ctrl.curType == ctrl.typeTbl.ownedSprayPaint)
  cell:Show()
  return cell
end

function ShopSprayPaintListView_numberOfCellsInTableView(tableView)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopSprayPaint")
  return #ctrl:getItemDataTbl()
end

function ShopSprayPaintListView_tableCellSizeForIndex(tableView, index)
  local ctrl = GetInst("UIManager"):GetCtrl("ShopSprayPaint")
  local list = ctrl.view:GetListView()
  local listWidth = math.max(list:GetRealWidth2(), ctrl.itemSize.width * #ctrl:getItemDataTbl())
  local cellWidth = ctrl.itemSize.width
  local cellHeight = ctrl.itemSize.height
  local posX = index % ctrl.maxLine * cellWidth
  local posY = 0
  return posX, posY, cellWidth, cellHeight
end

function ShopSprayPaintListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ShopSprayPaintCtrl:SelIconByIndex(index)
  local data = self:getItemDataTbl()
  if 0 < #data then
    getglobal("ShopSprayPaintShowIconLayer"):Show()
    local itemdata = data[index]
    if itemdata then
      self.view:UpdateSelIconLayer(itemdata, self.curType == self.typeTbl.ownedSprayPaint)
      self.view:UpdateBuyBtn(itemdata, self.curType == self.typeTbl.ownedSprayPaint)
      self.view:UpdateSelCheck(self.model:GetAllShopSprayPaintTbl(), index)
      self.curSelItemdata = itemdata
      self.selIndex = index
    else
      self:UpdateListview()
    end
  else
    getglobal("ShopSprayPaintShowIconLayer"):Hide()
    self.selIndex = nil
  end
end

function ShopSprayPaintCtrl:SelIcon_OnClick()
  local index = this:GetClientUserData(0)
  self:SelIconByIndex(index)
end

function ShopSprayPaintCtrl:Buy_OnClick()
  local hasNum = 0
  local needNum = self.curSelItemdata.cost_num
  local itemDef
  if self.curSelItemdata.cost_type == 0 then
    itemDef = ItemDefCsv:get(10000)
    hasNum = AccountManager:getAccountData():getMiniBean()
    if needNum <= hasNum then
      if itemDef then
        local text = GetS(3801, itemDef.Name, needNum, self.curSelItemdata.name)
        
        local function callBack(btnName, param)
          if btnName == "right" then
            self:RequestBuyPaint(true, self.curSelItemdata.item_id)
            if self.curType == self.typeTbl.ownedSprayPaint then
              standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuySure", "click")
            else
              standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Sure", "click")
            end
          elseif self.curType == self.typeTbl.ownedSprayPaint then
            standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "CancelGotBuy", "click")
          else
            standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Cancel", "click")
          end
        end
        
        StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10000, callBack)
        if self.curType == self.typeTbl.ownedSprayPaint then
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuySure", "view")
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "CancelGotBuy", "view")
        else
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Sure", "view")
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Cancel", "view")
        end
      end
    else
      getglobal("BeanConvertFrame"):Show()
    end
  elseif self.curSelItemdata.cost_type == 2 then
    itemDef = ItemDefCsv:get(10002)
    hasNum = AccountManager:getAccountData():getMiniCoin()
    if needNum <= hasNum then
      if itemDef then
        local text = GetS(3801, itemDef.Name, needNum, self.curSelItemdata.name)
        
        local function callBack(btnName, param)
          if btnName == "right" then
            self:RequestBuyPaint(true, self.curSelItemdata.item_id)
            if self.curType == self.typeTbl.ownedSprayPaint then
              standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuySure", "click")
            else
              standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Sure", "click")
            end
          elseif self.curType == self.typeTbl.ownedSprayPaint then
            standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "CancelGotBuy", "click")
          else
            standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Cancel", "click")
          end
        end
        
        StoreMsgBox(5, text, GetS(3802), -4, needNum, needNum, 10002, callBack)
        if self.curType == self.typeTbl.ownedSprayPaint then
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuySure", "view")
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "CancelGotBuy", "view")
        else
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Sure", "view")
          standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Cancel", "view")
        end
      end
    else
      local lackNum = needNum - hasNum
      local cost, buyNum = GetPayRealCost(lackNum)
      local text = GetS(453, cost, buyNum)
      StoreMsgBox(6, text, GetS(456), -1, lackNum, needNum, nil, NotEnoughMiniCoinCharge, cost)
    end
  end
  if self.curType == self.typeTbl.ownedSprayPaint then
    standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "GotBuy", "click")
  else
    standReportEvent("22", "SHOP_PREFERENCE_GRAFFITI", "Buybutton", "click")
  end
end

function ShopSprayPaintCtrl:RequestBuyPaint(needshowload, item_id)
  local function callback(ret)
    ShowLoadLoopFrame(false)
    
    if ret and ret.ret == 0 and ret.data then
      ret.data.spray_id = ret.spray_id
      GetInst("ShopPaintDataManager"):addOwnedPaint(ret.data)
      GetInst("UIManager"):Open("ShopGain", {gainType = 7, id = item_id})
      self:UpdateListview()
    elseif ret then
      ShowGameTips(GetS(ret.ret))
    end
  end
  
  if needshowload then
    ShowLoadLoopFrame(true, "func:ShopPreferentialCtrl:RequestBuyPaint")
  end
  local temp_url = g_http_root .. "miniw/business?"
  local reqParams = {
    act = "painting_buy_pic",
    param_id = item_id,
    param_num = 1
  }
  local paramStr, md5 = http_getParamMD5(reqParams)
  temp_url = temp_url .. paramStr .. "&md5=" .. md5
  ns_http.func.rpc(temp_url, callback, nil, nil, false, true)
end

function ShopSprayPaintCtrl:InitPartSel()
  self.view:InitPartSel(getglobal("ShopSprayPaintPage1Sort"), getglobal("ShopSprayPaintPage1SortSelectPanel"), self.curPartType, GetInst("ShopPaintDataManager"):GetSortPartTbl())
end

function ShopSprayPaintCtrl:HeadBtnClicked()
  self.view:ShowPartSortTypePanel(getglobal("ShopSprayPaintPage1SortSelectPanel"))
end

function ShopSprayPaintCtrl:PartSortBtnClicked()
  self.curPartType = this:GetClientID()
  self.view:ShowPartSortTypePanel(getglobal("ShopSprayPaintPage1SortSelectPanel"))
  self:InitPartSel()
  self:UpdateListview()
end

function ShopSprayPaintCtrl:HelpTips_OnClick()
  local tipLayer = getglobal("ShopSprayPaintTipLayer")
  if tipLayer:IsShown() then
    tipLayer:Hide()
  else
    tipLayer:Show()
  end
end

function ShopSprayPaintCtrl:ShareBtnClicked()
  GetInst("UIManager"):GetCtrl("Shop"):PopShareView({
    shareType = "paint",
    id = self.curSelItemdata.item_id
  })
end

function ShopSprayPaintCtrl:Register()
  self:AddGameEvent()
end

function ShopSprayPaintCtrl:AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.MiniCoinChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniCoinChange, context)
    arg1 = GameEventType.MiniCoinChange
    self:HandleEvent()
  end)
  SubscribeGameEvent(nil, GameEventType.MiniBeanChange, function(context)
    NewEventBridgeOldEvent(GameEventType.MiniBeanChange, context)
    arg1 = GameEventType.MiniBeanChange
    self:HandleEvent()
  end)
end

function ShopSprayPaintCtrl:HandleEvent()
  if arg1 == "GIE_MINICOIN_CHANGE" then
    self.selIndex = self.selIndex or 1
    self:SelIconByIndex(self.selIndex)
  elseif arg1 == "GIE_MINIBEAN_CHANGE" then
    self.selIndex = self.selIndex or 1
    self:SelIconByIndex(self.selIndex)
  end
end

return ShopSprayPaintCtrl
