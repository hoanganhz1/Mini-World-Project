local ShopFragMentView = Class("ShopFragMentView", ClassList.UIBaseView)

function ShopFragMentView:Create(param)
  return ClassList.ShopFragMentView.new(param)
end

function ShopFragMentView:Init()
  self.title = getglobal("ShopFragMentTitleFrame")
  self.listview = getglobal("ShopFragMentListView")
  self.ShopFragMentMsgboxFrame = getglobal("ShopFragMentMsgboxFrame")
  self.ShopFragMentMsgboxFrameHeadTitle2 = getglobal("ShopFragMentMsgboxFrameHeadTitle2")
  self.ShopFragMentMsgboxFrameText = getglobal("ShopFragMentMsgboxFrameText")
  self.ShopFragMentMsgboxFrameText2 = getglobal("ShopFragMentMsgboxFrameText2")
  self.ShopFragMentMsgboxFrameText3 = getglobal("ShopFragMentMsgboxFrameText3")
  self.ShopFragMentMsgboxFrame = getglobal("ShopFragMentMsgboxFrame")
  self.ShopFragMentMsgboxFrameCenterBtn = getglobal("ShopFragMentMsgboxFrameCenterBtn")
  self.ShopFragMentMsgboxFrameAreaBtn1 = getglobal("ShopFragMentMsgboxFrameButtonArea1")
  self.ShopFragMentMsgboxFrameAreaBtn2 = getglobal("ShopFragMentMsgboxFrameButtonArea2")
  self.ShopFragMentMessageboxFrame = getglobal("ShopFragMentMessageboxFrame")
  self.ShopFragMentMessageboxFrameDesc = getglobal("ShopFragMentMessageboxFrameDesc")
  self.ShopFragMentMessageboxFrameCenterBtnName = getglobal("ShopFragMentMessageboxFrameCenterBtnName")
  self.ShopFragMentMessageboxFrameCenterBtnName = getglobal("ShopFragMentMessageboxFrameCenterBtnName")
  self.fragment = {}
  self.fragment = GetInst("ShopConfig"):GetCfgByKey("fragment")
  self.fragnum = 0
end

function ShopFragMentView:UpdateView()
  self:GetChild("Name", self.title):SetText(GetS(30075))
  self.fragnum = GetInst("ShopDataManager"):GetFragmentCount()
  self:GetChild("Num", self.title):SetText(tostring(self.fragnum))
  self.listview:initData(779, 405, 2, 4)
end

function ShopFragMentView:InitCapsuleToysBt(config)
  getglobal("ShopFragMentMsgboxFrameButtonArea1BtName"):SetText(GetS(30071))
  getglobal("ShopFragMentMsgboxFrameButtonArea2BtName"):SetText(GetS(30072))
  for i = 1, #config.cost do
    getglobal("ShopFragMentMsgboxFrameButtonArea" .. i .. "BtBottomGoldNeed"):SetText(config.cost[i].num)
  end
end

function ShopFragMentView:OpenExchangeConfirmationView(partIndex)
  local itemDef = ItemDefCsv:get(self.fragment[partIndex].itemId)
  local cost = self.fragment[partIndex].cost
  self.ShopFragMentMsgboxFrame:Show()
  if cost <= self.fragnum then
    self.ShopFragMentMsgboxFrameHeadTitle2:SetText(GetS(460))
    self.ShopFragMentMsgboxFrameText:SetText(GetS(30082, tostring(itemDef.Name)), 55, 54, 47)
    self.ShopFragMentMsgboxFrameText2:SetText(GetS(30083, cost), 55, 54, 47)
    self.ShopFragMentMsgboxFrameText:Show()
    self.ShopFragMentMsgboxFrameText2:Show()
    self.ShopFragMentMsgboxFrameText3:Hide()
    self.ShopFragMentMsgboxFrameCenterBtn:Show()
    self.ShopFragMentMsgboxFrameAreaBtn1:Hide()
    self.ShopFragMentMsgboxFrameAreaBtn2:Hide()
  else
    local needCount = cost - self.fragnum
    self.ShopFragMentMsgboxFrameHeadTitle2:SetText(GetS(381))
    self.ShopFragMentMsgboxFrameText3:SetText(GetS(30209, needCount), 55, 54, 47)
    self.ShopFragMentMsgboxFrameText:Hide()
    self.ShopFragMentMsgboxFrameText2:Hide()
    self.ShopFragMentMsgboxFrameText3:Show()
    self.ShopFragMentMsgboxFrameCenterBtn:Hide()
    self.ShopFragMentMsgboxFrameAreaBtn1:Show()
    self.ShopFragMentMsgboxFrameAreaBtn2:Show()
  end
end

function ShopFragMentView:ExchangeFinishBtnClicked(partIndex)
  local index = partIndex
  local cellItem = self.listview:cellAtIndex(index - 1)
  local itemDef = ItemDefCsv:get(self.fragment[index].itemId)
  GetInst("ShopService"):ReqFragmentExchange(self.fragment[index].itemId, function(reward)
    local data = reward
    if not data then
      return
    end
    self.ShopFragMentMsgboxFrame:Hide()
    self.ShopFragMentMessageboxFrame:Show()
    self.ShopFragMentMessageboxFrameDesc:SetText(GetS(30084, tostring(itemDef.Name)), 55, 54, 41)
    self.ShopFragMentMessageboxFrameCenterBtnName:SetText(GetS(381))
    self.ShopFragMentMessageboxFrameCenterBtnName:SetTextColor(55, 54, 41)
    local avatar = _G.ItemUseSkinDef[self.fragment[index].itemId]
    if avatar then
      local partID = avatar.ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes then
        partDes.ownedTime = -1
      end
    end
  end)
  self.ShopFragMentMsgboxFrame:Hide()
end

function ShopFragMentView:UpdateCell(count)
  self.fragnum = count
  for i = 1, #self.fragment do
    self.listview:updateCellAtIndex(i - 1)
  end
end

function ShopFragMentView:CloseMessageBtnClicked()
  self.ShopFragMentMessageboxFrame:Hide()
end

function ShopFragMentView:ExchangeCloseBtn()
  self.ShopFragMentMsgboxFrame:Hide()
end

function ShopFragMentView:UpdateButtonState(skinTime, cellItem, index)
  local dresscoin = self.fragnum
  local cost = self.fragment[index].cost
  local exchangebtn = self:GetChild("ExchangeBtn", cellItem)
  local exchangebtn2 = self:GetChild("ExchangeBtn2", cellItem)
  local exchangebtn3 = self:GetChild("ExchangeBtn3", cellItem)
  local have = self:GetChild("Have", exchangebtn)
  if dresscoin >= cost and 0 <= skinTime then
    exchangebtn:Show()
    exchangebtn2:Hide()
    exchangebtn3:Hide()
    self:GetChild("Cost", exchangebtn):SetText("/" .. cost)
    have:SetText(dresscoin)
    have:SetTextColor(10, 170, 26)
  elseif dresscoin < cost and 0 <= skinTime then
    exchangebtn:Show()
    exchangebtn2:Hide()
    exchangebtn3:Hide()
    self:GetChild("Cost", exchangebtn):SetText("/" .. cost)
    have:SetText(dresscoin)
    have:SetTextColor(239, 45, 45)
  else
    exchangebtn:Hide()
    exchangebtn2:Hide()
    exchangebtn3:Show()
  end
end

function ShopFragMentView:ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  local dresscoin = self.fragnum
  local cost = self.fragment[index + 1].cost
  local cellicon = self:GetChild("Icon", cellItem)
  local cellbgname = self:GetChild("Name", cellItem)
  local exchangebtn = self:GetChild("ExchangeBtn", cellItem)
  local exchangebtn2 = self:GetChild("ExchangeBtn2", cellItem)
  local exchangebtn3 = self:GetChild("ExchangeBtn3", cellItem)
  local itemDef = ItemDefCsv:get(self.fragment[index + 1].itemId)
  local skinId = ItemUseSkinDefTools:getSkinIDByItemID(self.fragment[index + 1].itemId)
  local skinTime
  if not skinId then
    local avatar = _G.ItemUseSkinDef[self.fragment[index + 1].itemId]
    if avatar then
      local partID = avatar.ModelID
      local partDes = GetInst("ShopDataManager"):GetSkinPartDefById(partID)
      if partDes then
        skinTime = partDes.ownedTime
      end
    end
  else
    skinTime = AccountManager:getAccountData():getSkinTime(skinId)
  end
  if itemDef then
    local width = cellbgname:GetTextExtentWidth(itemDef.Name)
    local name = itemDef.Name
    if 132 < width then
      name = self:TailorString(name, cellbgname, 115)
      name = name .. "..."
    end
    cellbgname:SetText(name)
  end
  SetItemIcon(cellicon, self.fragment[index + 1].itemId)
  if skinTime then
    self:UpdateButtonState(skinTime, cellItem, index + 1)
  end
end

function ShopFragMentView:UpdatePartCell(tableView, idx)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "ShopFragMentListView" .. "Item" .. uiidx
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cell_name, "ShopFragMent_CellTemplate", tableView:GetName())
  else
    cell:Show()
  end
  self:ResetCellItemData(cell, idx)
  return cell
end

function ShopFragMentView:GetPartCellCount()
  return #self.fragment
end

function ShopFragMentView:GetPartCellSize(index)
  local colidx = math.mod(index, 4)
  return colidx * 212, 15, 182, 243
end

local function bit_and(a, b)
  local p, c, k = 1, 0, 0
  while true do
    if not (0 <= a and 0 <= b) or a == 0 and b == 0 then
      break
    end
    local ra, rb = a % 2, b % 2
    if 1 < ra + rb then
      c = c + 1 * math.pow(2, k)
    else
      c = c + 0 * math.pow(2, k)
    end
    a = (a - ra) / 2
    b = (b - rb) / 2
    k = k + 1
  end
  return c
end

function ShopFragMentView:TailorString(convertStr, item, width)
  if type(convertStr) ~= "string" then
    return convertStr
  end
  local num1 = string.byte(convertStr)
  local ret = ""
  local j = 1
  local curWidth = 0
  while num1 ~= nil do
    if 0 <= num1 and num1 <= 127 then
      local str = string.sub(convertStr, j, j)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 1
    elseif bit_and(num1, 224) == 192 then
      local str = string.sub(convertStr, j, j + 1)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 2
    elseif bit_and(num1, 240) == 224 then
      local str = string.sub(convertStr, j, j + 2)
      curWidth = curWidth + item:GetTextExtentWidth(str)
      if width < curWidth then
        break
      end
      ret = ret .. str
      j = j + 3
    end
    num1 = string.byte(convertStr, j)
  end
  return ret
end

function ShopFragMentView:HideAllUI()
  self.ShopFragMentMsgboxFrame:Hide()
  GetInst("UIManager"):Close("ShopFragMent")
end
