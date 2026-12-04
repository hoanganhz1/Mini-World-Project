local MaterialLibMineView = Class("MaterialLibMineView", ClassList.UIBaseView)

function MaterialLibMineView:Create(param)
  return ClassList.MaterialLibMineView.new(param)
end

function MaterialLibMineView:Init()
  self.listView = {
    Sell = {
      obj = getglobal("MaterialLibMineSellList")
    },
    Buy = {
      obj = getglobal("MaterialLibMineBuyList")
    },
    Collect = {
      obj = getglobal("MaterialLibMineCollectList")
    }
  }
  self.curListViewTag = "Sell"
  self.typeSelectList = {}
  self.curSelectType = self.define.selectType.all
  self.typeSelect = getglobal("MaterialLibMineTypeSelect")
  self.downListBtnName = getglobal("MaterialLibMineDownListBtnName")
  self.goodsCountDesc = getglobal("MaterialLibMineGoodsCountDesc")
  self.reflashBtn = getglobal("MaterialLibMineReflash")
  self.noneFrame = getglobal("MaterialLibMineNone")
  self.noneFrameText = getglobal("MaterialLibMineNoneText")
  for i = 1, #self.define.tabs do
    local tabBtn = getglobal("MaterialLibMineTabBtn" .. i)
    local name = self:GetChild("Name", tabBtn)
    name:SetText(self.define.tabs[i])
  end
end

function MaterialLibMineView:LoadTypeSelectList()
  if #self.typeSelectList > 0 then
    return
  end
  local itemNum = #self.define.typeSelectList
  local y = 0
  local offsetY = 50
  local boxFrameName = "MaterialLibMineTypeSelectBox"
  for i = 1, itemNum do
    local itemName = boxFrameName .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, "TemplateMaterialLibMineDownListItem", boxFrameName)
    local typeDesc = self.define.typeSelectList[i]
    if item then
      item:SetClientID(typeDesc.type)
      local node = {}
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      node.checked = getglobal(itemName .. "Checked")
      node.itemName:SetText(GetS(typeDesc.nameId))
      item:SetPoint("top", "MaterialLibMineDownListBtn", "bottom", 0, y)
      y = y + offsetY
      table.insert(self.typeSelectList, typeDesc.type, node)
    end
  end
  self:CheckedTypeSelectBtn(self.define.selectType.all)
end

function MaterialLibMineView:CheckedTypeSelectBtn(type)
  local typeItem = self.typeSelectList[type]
  if type and type ~= self.curSelectType and typeItem then
    local curTypeItem = self.typeSelectList[self.curSelectType]
    if curTypeItem then
      curTypeItem.checked:Hide()
    end
    typeItem.checked:Show()
    local name = typeItem.itemName:GetText()
    self.downListBtnName:SetText(name)
    self.curSelectType = type
  end
end

function MaterialLibMineView:ShowDownList(isShow)
  if isShow then
    self.typeSelect:Show()
  else
    self.typeSelect:Hide()
  end
end

function MaterialLibMineView:ShowOrHideDownList()
  if self.typeSelect:IsShown() then
    self:ShowDownList(false)
  else
    self:ShowDownList(true)
  end
end

function MaterialLibMineView:SetGoodsCount(text)
  if text then
    self.goodsCountDesc:SetText(text)
  end
end

function MaterialLibMineView:InitListView(tag, isStatic)
  if self.listView[tag] then
    local listview = self.listView[tag].obj
    local listWidth = listview:GetRealWidth2()
    local listHeight = listview:GetRealHeight2()
    listview:initData(listWidth, listHeight, 2, 6, isStatic)
  end
end

function MaterialLibMineView:ChangeChildView(tag)
  if self.listView[tag] then
    self.listView[self.curListViewTag].obj:Hide()
    self.listView[tag].obj:Show()
    self.curListViewTag = tag
  end
end

function MaterialLibMineView:GetListView(tag)
  if tag and self.listView[tag] then
    return self.listView[tag].obj
  end
end

function MaterialLibMineView:UpdatePage(config)
  if config and config.tag then
    local curTag = config.tag
    local defConfig = self.define.listViews[curTag]
    if config.isShowNone then
      local text = defConfig.noneText and GetS(defConfig.noneText) or ""
      self.noneFrame:Show()
      self.noneFrameText:SetText(text)
    else
      self.noneFrame:Hide()
    end
    if curTag == "Sell" or curTag == "Buy" then
      self.reflashBtn:Show()
      self.goodsCountDesc:SetPoint("right", "MaterialLibMineReflash", "left", -21, 0)
    else
      self.reflashBtn:Hide()
      self.goodsCountDesc:SetPoint("right", "MaterialLibMineReflash", "left", 44, 0)
    end
  end
end

function MaterialLibMineView:SetSelectTab(tabIndex)
  for i = 1, #self.define.tabs do
    local tabBtn = getglobal("MaterialLibMineTabBtn" .. i)
    local name = self:GetChild("Name", tabBtn)
    local icon = self:GetChild("Icon", tabBtn)
    if tabIndex == i then
      name:SetTextColor(254, 255, 255)
      icon:Show()
    else
      name:SetTextColor(133, 133, 133)
      icon:Hide()
    end
  end
end
