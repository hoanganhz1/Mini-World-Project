local ResourceShopMineView = Class("ResourceShopMineView", ClassList.UIBaseView)

function ResourceShopMineView:Create(param)
  return ClassList.ResourceShopMineView.new(param)
end

function ResourceShopMineView:Init()
  self.listView = {
    Sell = {
      obj = getglobal("ResourceShopMineSellList")
    },
    Buy = {
      obj = getglobal("ResourceShopMineBuyList")
    },
    Collect = {
      obj = getglobal("ResourceShopMineCollectList")
    }
  }
  self.curListViewTag = "Sell"
  self.typeSelectList = {}
  self.curSelectType = self.define.selectType.all
  self.typeSelect = getglobal("ResourceShopMineTypeSelect")
  self.downListBtnName = getglobal("ResourceShopMineDownListBtnName")
  self.goodsCountDesc = getglobal("ResourceShopMineGoodsCountDesc")
  self.reflashBtn = getglobal("ResourceShopMineReflash")
  self.noneFrame = getglobal("ResourceShopMineNone")
  self.noneFrameText = getglobal("ResourceShopMineNoneText")
end

function ResourceShopMineView:LoadTypeSelectList()
  if #self.typeSelectList > 0 then
    return
  end
  local itemNum = #self.define.typeSelectList
  local y = 0
  local offsetY = 50
  local boxFrameName = "ResourceShopMineTypeSelectBox"
  for i = 1, itemNum do
    local itemName = boxFrameName .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, "TemplateResourceShopMineDownListItem", boxFrameName)
    local typeDesc = self.define.typeSelectList[i]
    if item then
      item:SetClientID(typeDesc.type)
      local node = {}
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      node.checked = getglobal(itemName .. "Checked")
      node.itemName:SetText(GetS(typeDesc.nameId))
      item:SetPoint("top", "ResourceShopMineDownListBtn", "bottom", 0, y)
      y = y + offsetY
      table.insert(self.typeSelectList, typeDesc.type, node)
    end
  end
  self:CheckedTypeSelectBtn(self.define.selectType.all)
end

function ResourceShopMineView:CheckedTypeSelectBtn(type)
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

function ResourceShopMineView:ShowDownList(isShow, curTag)
  if isShow then
    self.typeSelect:Show()
    if curTag == "Collect" and GetInst("NewDeveloperStoreSkinDataHelper"):IsChecker() then
      self.typeSelectList[self.define.selectType.devStore].item:Show()
    else
      self.typeSelectList[self.define.selectType.devStore].item:Hide()
    end
  else
    self.typeSelect:Hide()
  end
end

function ResourceShopMineView:ShowOrHideDownList(curTag)
  if self.typeSelect:IsShown() then
    self:ShowDownList(false, curTag)
  else
    self:ShowDownList(true, curTag)
  end
end

function ResourceShopMineView:SetGoodsCount(text)
  if text then
    self.goodsCountDesc:SetText(text)
  end
end

function ResourceShopMineView:InitListView(tag, isStatic)
  if self.listView[tag] then
    local listview = self.listView[tag].obj
    local listWidth = listview:GetRealWidth2()
    local listHeight = listview:GetRealHeight2()
    listview:initData(listWidth, listHeight, 2, 6, isStatic)
  end
end

function ResourceShopMineView:ChangeChildView(tag)
  if self.listView[tag] then
    self.listView[self.curListViewTag].obj:Hide()
    self.listView[tag].obj:Show()
    self.curListViewTag = tag
  end
end

function ResourceShopMineView:GetListView(tag)
  if tag and self.listView[tag] then
    return self.listView[tag].obj
  end
end

function ResourceShopMineView:UpdatePage(config)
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
      self.goodsCountDesc:SetPoint("right", "ResourceShopMineReflash", "left", -21, 0)
    else
      self.reflashBtn:Hide()
      self.goodsCountDesc:SetPoint("right", "ResourceShopMineReflash", "left", 44, 0)
    end
  end
end

function ResourceShopMineView:RefreshItem(cell, showData)
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "devSkinProList") or {}
  local data = skuInfoCache[showData.id]
  if not data then
    cell:Hide()
    return
  end
  self:GetChild("AddAndUnlockIconBg", cell):Hide()
  self:GetChild("IconBg", cell):Show()
  self:GetChild("IconShadow", cell):Show()
  self:GetChild("Icon", cell):Show()
  self:GetChild("Cover", cell):Hide()
  self:GetChild("AddDesc", cell):Hide()
  self:GetChild("UnlockIcon", cell):Hide()
  self:GetChild("UnlockDesc", cell):Hide()
  self:GetChild("AddIcon", cell):Hide()
  if self:GetChild("PushedAddIcon", cell) then
    self:GetChild("PushedAddIcon", cell):Hide()
  end
  self:GetChild("Tag", cell):Hide()
  self:GetChild("BottomBtns", cell):Hide()
  local kindIcon = self:GetChild("KindIcon", cell)
  kindIcon:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
  kindIcon:SetTexUV("icon_resource")
  kindIcon:SetSize(12, 15)
  local icon = self:GetChild("Icon", cell)
  local name = self:GetChild("Name", cell)
  local authorName = self:GetChild("AuthorName", cell)
  local kindName = self:GetChild("KindName", cell)
  local censor = data.consor_data or {}
  local censor_modelInfo = censor.modelInfo
  if not censor_modelInfo then
    return
  end
  name:SetText(censor.name or "")
  authorName:SetText(censor.authorName or "")
  kindName:SetText(GetS(16203))
  local modeltype = censor_modelInfo.modeltype
  local modelfilename = censor_modelInfo.modelfilename
  if modeltype == FULLY_ACTOR_MODEL or modeltype == FULLY_PACKING_CUSTOM_MODEL then
    SetModelIcon(icon, modelfilename, modeltype)
  elseif modeltype == IMPORT_ACTOR_MODEL then
    SetModelIcon(icon, modelfilename, IMPORT_ACTOR_MODEL)
  elseif modeltype == ACTOR_MODEL then
    SetModelIcon(icon, modelfilename, ACTOR_MODEL)
  else
    SetModelIcon(icon, modelfilename, modeltype)
  end
end

function ResourceShopMineView:ShowItemCollectBtn(item, isCollected)
  if item then
    if isCollected then
      self:GetChild("CollectBtnIcon", item):SetTexUV("icon_like_h")
    else
      self:GetChild("CollectBtnIcon", item):SetTexUV("icon_like_n")
    end
  end
end
