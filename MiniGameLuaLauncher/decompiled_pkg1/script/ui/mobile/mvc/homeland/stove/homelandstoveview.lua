local HomelandStoveView = Class("HomelandStoveView", ClassList.UIBaseView)

function HomelandStoveView:Create(param)
  return ClassList.HomelandStoveView.new(param)
end

function HomelandStoveView:Init()
  self.viewTitle = getglobal("HomelandStoveBodyTitleName")
  self.top = getglobal("HomelandStoveBodyTitle")
  self.miniCoin = self:GetChild("MyMiniCoin", self.top)
  self.miniCoinText = self:GetChild("Font", self.miniCoin)
  self.miniCoinAnim = self:GetChild("UvA", self.miniCoin)
  self.manorCoin = self:GetChild("MyManorCoin", self.top)
  self.manorCoinText = self:GetChild("Font", self.manorCoin)
  self.manorCoinAnim = self:GetChild("UvA", self.manorCoin)
  self.ownNumLayer = getglobal("HomelandStoveContentOwnNumLayerBtn")
  self.ownNumText = getglobal("HomelandStoveContentOwnNumLayerText")
  self.goodsIcon = getglobal("HomelandStoveContentGoodsIcon")
  self.goodsName = getglobal("HomelandStoveContentGoodsName")
  self.goodsDesc = getglobal("HomelandStoveContentGoodsDesc")
  self.createBtn = getglobal("HomelandStoveContentCreateBtn")
  self.createTxt = getglobal("HomelandStoveContentCreateBtnText")
  self.createNum = getglobal("HomelandStoveContentCreateNum")
  self.createMoneyIcon = getglobal("HomelandStoveContentCreateBtnIcon")
  self.createCostNum = getglobal("HomelandStoveContentCreateBtnCostNum")
  self.createFree = getglobal("HomelandStoveContentCreateBtnFree")
  self.unlockTxt = getglobal("HomelandStoveContentUnlockTxt")
  self.typeBtn = {}
  for i = 1, self.define.maxTypeNum do
    local btn = getglobal("HomelandStoveTypeBtn" .. i)
    if btn then
      local txtName = getglobal("HomelandStoveTypeBtn" .. i .. "Name")
      local txtCheckedName = getglobal("HomelandStoveTypeBtn" .. i .. "CheckedName")
      local checkBg = getglobal("HomelandStoveTypeBtn" .. i .. "CheckedBG")
      local btnData = {
        btn,
        txtName,
        txtCheckedName,
        checkBg
      }
      self.typeBtn[#self.typeBtn + 1] = btnData
    end
  end
  self.goodsListView = getglobal("HomelandStoveGrid")
  self.materialItems = {}
  for i = 1, self.define.maxMaterialType do
    local item = getglobal("HomelandStoveContentMaterialItem" .. i)
    if item then
      local icon = getglobal("HomelandStoveContentMaterialItem" .. i .. "Icon")
      local txtNeedNum = getglobal("HomelandStoveContentMaterialItem" .. i .. "NeedNum")
      local itemData = {
        item,
        icon,
        txtNeedNum
      }
      self.materialItems[#self.materialItems + 1] = itemData
    end
  end
  self.batchBkg = getglobal("HomelandStoveContentBatchNumBkg")
  self.batchNum = getglobal("HomelandStoveContentEdit")
  self.batchSubBtn = getglobal("HomelandStoveContentSubNumBtn")
  self.batchAddBtn = getglobal("HomelandStoveContentAddNumBtn")
  self.maxBtn = getglobal("HomelandStoveContentMaxBtn")
end

function HomelandStoveView:Refresh()
  self:initView()
end

function HomelandStoveView:initView()
  self.viewTitle:SetText(GetS(41101))
  self:resetGoodsList()
  self:SetMiniCoinText(AccountManager:getAccountData():getMiniCoin())
  self:SetManorCoinText(GetInst("HomeLandDataManager"):GetMasterHomeCoin())
  for i = 1, #self.typeBtn do
    if self.define.CreateTypeInfo[i] then
      self.typeBtn[i][1]:Show()
      self.typeBtn[i][2]:SetText(self.define.CreateTypeInfo[i].name)
      self.typeBtn[i][3]:SetText(self.define.CreateTypeInfo[i].name)
    else
      self.typeBtn[i][1]:Hide()
    end
  end
  self:updateTypeBtnState(1)
end

function HomelandStoveView:updateTypeBtnState(selectIdx)
  for i = 1, #self.typeBtn do
    if i == selectIdx then
      self.typeBtn[i][2]:Hide()
      self.typeBtn[i][3]:Show()
      self.typeBtn[i][4]:Show()
    else
      self.typeBtn[i][2]:Show()
      self.typeBtn[i][3]:Hide()
      self.typeBtn[i][4]:Hide()
    end
  end
end

function HomelandStoveView:showSelectGoods(data, idx, oldIdx, num)
  if 0 < idx then
    self.goodsIcon:Show()
    SetItemIcon(self.goodsIcon, data.ItemID)
    local itemDef = ItemDefCsv:get(data.ItemID)
    local desc = ""
    local itemname = ""
    if itemDef then
      desc = itemDef.Desc
      itemname = itemDef.Name
    else
      local defaultDef = ItemDefCsv:get(11328)
      desc = defaultDef.Desc
      itemname = defaultDef.Name
    end
    self.goodsName:SetText(itemname)
    if IsInHomeLandMap and IsInHomeLandMap() then
      desc = Homeland_GetExpeditionDesc(itemDef)
    end
    self.goodsDesc:SetText(desc)
    self.createBtn:Show()
    if data.state == 0 then
      self.createBtn:SetGray(false)
    else
      self.createBtn:SetGray(true)
    end
    if data.CostType == 0 then
      self.createMoneyIcon:Hide()
      self.createCostNum:Hide()
      self.createFree:Show()
      self.createTxt:Hide()
    else
      self.createTxt:Show()
      self.createMoneyIcon:Show()
      self.createCostNum:Show()
      local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data.ItemID)
      self.createCostNum:SetText(producerDef.CostNum * num)
      local wid = self.createCostNum:GetTextExtentWidth(self.createCostNum:GetText())
      self.createMoneyIcon:SetPoint("top", "HomelandStoveContentCreateBtnText", "bottom", -wid / 2 - 2, -2)
      self.createCostNum:SetPoint("left", "HomelandStoveContentCreateBtnIcon", "right", 4, 0)
      self.createFree:Hide()
      homelandFrameCostIconDeal(self.createMoneyIcon, data.CostType)
    end
    self.batchBkg:Show()
    self.batchNum:Show()
    self.batchSubBtn:Show()
    self.batchAddBtn:Show()
    self.maxBtn:Show()
    self:setGridItemCheckVisible(oldIdx, false)
    self:setGridItemCheckVisible(idx, true)
  else
    self.goodsIcon:Hide()
    self.goodsName:SetText("")
    self.goodsDesc:SetText("")
    self.createBtn:Hide()
    self.batchBkg:Hide()
    self.batchNum:Hide()
    self.batchSubBtn:Hide()
    self.batchAddBtn:Hide()
    self.maxBtn:Hide()
  end
  self:updateMaterialInfo(data, num)
end

function HomelandStoveView:updateMaterialInfo(data, num)
  if data == nil then
    return
  end
  data = data or {}
  num = num or 1
  local producerDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeProducerDef", data.ItemID)
  for i = 1, self.define.maxMaterialType do
    local IDKey = "Material" .. i .. "_ID"
    local numKey = "Material" .. i .. "_NUM"
    if producerDef[IDKey] and 0 < producerDef[IDKey] and producerDef[numKey] and 0 < producerDef[numKey] then
      self.materialItems[i][1]:Show()
      SetItemIcon(self.materialItems[i][2], producerDef[IDKey])
      local nowNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(producerDef[IDKey])
      local needNum = producerDef[numKey] * num
      local color = ""
      if nowNum < needNum then
        color = "#cEF2D2D"
      else
        color = "#c0AAA1A"
      end
      self.materialItems[i][3]:SetText(color .. tostring(nowNum) .. "#n#c3D4546/" .. tostring(needNum))
    else
      self.materialItems[i][1]:Hide()
    end
  end
  self.createNum:SetText(GetS(41056) .. (producerDef.ProduceNUM or 0) * num)
  self.unlockTxt:Hide()
  if not self:IsItemUnLock(data) then
    self.createBtn:Hide()
    self.createNum:Hide()
    self.batchAddBtn:Hide()
    self.maxBtn:Hide()
    self.batchSubBtn:Hide()
    self.batchNum:Hide()
    self.batchBkg:Hide()
    if data.UnlockType == 1 then
      self.unlockTxt:Show()
      self.unlockTxt:SetText(GetS(41060, data.UnlockVal))
    end
  else
    self.createNum:Show()
    self.createBtn:Show()
    self.batchAddBtn:Show()
    self.maxBtn:Show()
    self.batchSubBtn:Show()
    self.batchNum:Show()
    self.batchBkg:Show()
  end
end

function HomelandStoveView:setGridItemCheckVisible(idx, visible)
  local cell = self.goodsListView:cellAtIndex(idx - 1)
  if cell then
    local check = self:GetChild("Check", cell)
    if visible then
      check:Show()
    else
      check:Hide()
    end
  end
end

function HomelandStoveView:setCreateBtnEnabled(enable)
  if enable then
    self.createBtn:Enable(true)
  else
    self.createBtn:Disable(true)
  end
end

function HomelandStoveView:UpdateNormalBoxPartCellInfo(index, data, itemIdx, cell)
  if not data then
    cell:Hide()
    return
  end
  local icon = self:GetChild("Icon", cell)
  local check = self:GetChild("Check", cell)
  local lock = self:GetChild("Lock", cell)
  local num = self:GetChild("CreateNum", cell)
  if index == itemIdx then
    check:Show()
  else
    check:Hide()
  end
  if data.state == 0 then
    icon:SetGray(false)
  else
    icon:SetGray(true)
  end
  if data.createNum == -1 then
    icon:Hide()
    num:Hide()
  else
    icon:Show()
    if data.createNum and 0 < data.createNum and not lock:IsShown() then
      num:SetText(data.createNum)
      num:Show()
    else
      num:Hide()
    end
    SetItemIcon(icon, data.ItemID)
  end
end

function HomelandStoveView:UpdateGoodsGridCell_UI(index, itemIdx, data)
  local idx = index + 1
  local templateName = "HomelandStoveGridGoodsButtonTemplate"
  local cell, uiIndex = self.goodsListView:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.goodsListView:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:SetClientUserData(0, idx)
  cell:SetClientUserData(4, data and data.ItemID or 0)
  cell:Show()
  self:UpdateNormalBoxPartCellInfo(idx, data, itemIdx, cell)
  return cell
end

function HomelandStoveView:updateGoodsLockStatus(data, selectIdx)
  for k, v in ipairs(data) do
    local cell = self.goodsListView:cellAtIndex(k - 1)
    if cell then
      self:UpdateNormalBoxPartCellInfo(k, v, selectIdx, cell)
    end
  end
  self.goodsListView:Show()
end

function HomelandStoveView:updateGoodsGrid(data)
  local row = math.ceil(#(data or {}) / self.define.GoodsGridColumn)
  local listWidth = self.goodsListView:GetRealWidth2()
  local listHeight = self.goodsListView:GetRealHeight2()
  self.goodsListView:Show()
  self.goodsListView:initData(listWidth, listHeight, row, self.define.GoodsGridColumn, false)
end

function HomelandStoveView:IsItemUnLock(data)
  if data.UnlockType == 0 then
    return true
  elseif data.UnlockType == 1 then
    local s = GetInst("HomeLandDataManager"):GetMasterHomeLevel()
    return s >= data.UnlockVal
  elseif data.UnlockType == 2 then
    return data.lock == 0
  end
  return false
end

function HomelandStoveView:ShowMiniCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.miniCoinText:GetText())
    local curNum = AccountManager:getAccountData():getMiniCoin()
    if lastNum < curNum then
      self.miniCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandStoveView:SetMiniCoinText(coinNum)
  self.miniCoinText:SetText(coinNum)
end

function HomelandStoveView:ShowManorCoinAnim()
  if self.root:IsShown() then
    local lastNum = tonumber(self.manorCoinText:GetText())
    local curNum = GetInst("HomeLandDataManager"):GetMasterHomeCoin()
    if lastNum < curNum then
      self.manorCoinAnim:SetUVAnimation(60, false)
    end
  end
end

function HomelandStoveView:SetManorCoinText(manorCoinNum)
  self.manorCoinText:SetText(manorCoinNum)
end

function HomelandStoveView:updateBatchNum(newNum)
  self.batchNum:SetText(newNum)
end

function HomelandStoveView:UpdateEdit()
  local curValue = tonumber(self.batchNum:GetText())
  curValue = curValue or 1
  if curValue < 1 then
    curValue = 1
  end
  self:updateBatchNum(curValue)
  return curValue
end

function HomelandStoveView:resetGoodsList()
  self.goodsListView:Hide()
  self:showSelectGoods(nil, -1, -1)
end

function HomelandStoveView:UpdateOwnNum(itemId)
  local ownNum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemId)
  self.ownNumText:SetText(GetS(459) .. ownNum, 101, 116, 118)
end
