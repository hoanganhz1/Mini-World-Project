local HomelandArchiveView = Class("HomelandArchiveView", ClassList.UIBaseView)

function HomelandArchiveView:Create(param)
  return ClassList.HomelandArchiveView.new(param)
end

function HomelandArchiveView:Init()
  self.tabTypeBtn = {}
  self.tabPercent = {}
  self.tabPercentIcon = {}
  self.tabPercentTxt = {}
  for i = 1, self.define.maxTabBtnNum do
    local btn = getglobal("HomelandArchivePanelContentTabType" .. i)
    if btn then
      self.tabTypeBtn[#self.tabTypeBtn + 1] = {
        btn = btn,
        norIcon = self:GetChild("NormalIcon", btn),
        checkBkg = self:GetChild("CheckBkg", btn),
        checkIcon = self:GetChild("CheckIcon", btn),
        checkName = self:GetChild("CheckName", btn)
      }
    end
    local pro = getglobal("HomelandArchivePanelContentPercentIcon" .. i)
    if pro then
      self.tabPercent[#self.tabPercent + 1] = pro
      local txt = self:GetChild("CheckPercent", pro)
      if txt then
        self.tabPercentTxt[#self.tabPercentTxt + 1] = txt
      end
    end
    local pIcon = getglobal("PercentBarTex" .. i)
    if pIcon then
      self.tabPercentIcon[#self.tabPercentIcon + 1] = pIcon
    end
  end
  self.titleText = getglobal("HomelandArchivePanelTitleText")
  self.txtProgress = getglobal("HomelandArchivePanelTitleTxtPercent")
  self.barProgress = getglobal("HomelandArchivePanelTitleTotalBar")
  self.txtScore = getglobal("HomelandArchivePanelTitleTxtCollect")
  self.sortIcon = getglobal("HomelandArchivePanelContentTypeSelectIcon")
  self.showView = {
    Resource = {},
    Pet = {},
    Furniture = {}
  }
  for k, v in pairs(self.showView) do
    for key, value in pairs(self.define.viewChild[k] or {}) do
      if value == "View" then
        v[value] = getglobal("HomelandArchivePanelContent" .. k .. "View")
      elseif value == "Access" then
        v[value] = getglobal("HomelandArchivePanelContent" .. k .. "ViewItem" .. value .. "Txt")
      else
        v[value] = getglobal("HomelandArchivePanelContent" .. k .. "ViewItem" .. value)
      end
    end
  end
  self.subList = getglobal("HomelandArchiveSubTypeList")
  self.archiveList = getglobal("HomelandArchiveList")
  self.archiveListBkg = getglobal("HomelandArchivePanelContentArchiveListBkg")
  self.cutLine = getglobal("HomelandArchivePanelContentArchiveListLine")
  self.dropDownList = getglobal("HomelandArchiveDropDownList")
  self.dropDownListView = getglobal("HomelandArchiveDropDownListView")
  self.sortBtn = getglobal("HomelandArchivePanelContentTypeSelect")
  self.itemList = {}
  for i = 1, self.define.maxDropDownListItemNum do
    local itemName = "HomelandArchiveDropDownList" .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, "SortDropDownListItemTemplate", "HomelandArchiveDropDownList")
    if item then
      item:SetClientID(i)
      local node = {}
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      node.checked = getglobal(itemName .. "Checked")
      table.insert(self.itemList, node)
    end
  end
end

function HomelandArchiveView:Refresh()
  self:updateTabTypeBtn(1)
end

function HomelandArchiveView:initView(data)
  self.archiveListBkg:SetBlendAlpha(0.5)
  self.cutLine:SetBlendAlpha(0.2)
  for i = 1, #self.tabTypeBtn do
    self.tabTypeBtn[i].checkIcon:SetBlendAlpha(0.3)
    self.tabTypeBtn[i].norIcon:SetTexUV(self.define.tabNormalRes[i] or self.define.tabCheckRes[1])
    self.tabTypeBtn[i].checkIcon:SetTexUV(self.define.tabCheckRes[i] or self.define.tabCheckRes[1])
    self.tabPercentIcon[i]:SetTexUV(self.define.tabCheckRes[i] or self.define.tabCheckRes[1])
    if self.define.hookData[i] then
      self.tabTypeBtn[i].btn:Show()
      self.tabTypeBtn[i].checkName:SetText(GetS(self.define.hookData[i].firstTabName))
      self.tabTypeBtn[i].btn:SetClientUserData(0, self.define.hookData[i].firstTab)
    else
      self.tabTypeBtn[i].btn:Hide()
    end
  end
  self:updatePanelTitleText()
  self:updateTotalProgress(self.define.totalPercent)
  self:updateTotalScore(self.define.totalScore)
  self:updateSortIcon(1)
  self:updateSortName(1)
  self.archiveList:Show()
end

function HomelandArchiveView:updateTabTypeBtn(selectIdx)
  for k, v in ipairs(self.tabTypeBtn) do
    if k == selectIdx then
      self.tabPercent[k]:Show()
      self.tabTypeBtn[k].checkBkg:Show()
      self.tabPercentTxt[k]:Show()
      self.tabTypeBtn[k].checkName:Show()
      self.tabTypeBtn[k].checkIcon:Show()
    else
      self.tabPercent[k]:Hide()
      self.tabTypeBtn[k].checkBkg:Hide()
      self.tabPercentTxt[k]:Hide()
      self.tabTypeBtn[k].checkName:Hide()
      self.tabTypeBtn[k].checkIcon:Hide()
    end
  end
end

function HomelandArchiveView:updateSubTypeBtn(selectIdx, totalIdx)
  for i = 1, totalIdx do
    local cell = self.subList:cellAtIndex(i - 1)
    if cell then
      local check = self:GetChild("Check", cell)
      local name = self:GetChild("Name", cell)
      if check and name then
        if i == selectIdx then
          check:Show()
          name:SetBlendAlpha(1)
        else
          check:Hide()
          name:SetBlendAlpha(0.5)
        end
      end
    end
  end
end

function HomelandArchiveView:updateArchiveItemCheck(itemID, num, tab, lv, extraID, quality)
  for i = 1, num do
    local cell = self.archiveList:cellAtIndex(i - 1)
    if cell then
      for j = 1, self.define.archiveListCol do
        local item = self:GetChild("Item" .. j, cell)
        if item then
          local check = self:GetChild("Check", item)
          if item:GetClientUserData(0) == itemID then
            check:Show()
            if tab == 3 then
              local stage = item:GetClientUserData(1)
              local petID = item:GetClientUserData(2)
              local petQuality = item:GetClientUserData(3)
              if lv ~= stage or petID ~= extraID or petQuality ~= quality then
                check:Hide()
              end
            end
          else
            check:Hide()
          end
        end
      end
    end
  end
end

function HomelandArchiveView:updatePanelTitleText()
  local friendProfile = GetInst("HomeLandDataManager"):GetCurVisiteHomeMapUinProfile()
  self.titleText:Hide()
  local RoleInfo = friendProfile and friendProfile.RoleInfo or nil
  if RoleInfo and RoleInfo.NickName then
    self.titleText:SetText(GetS(42003, RoleInfo.NickName, GetS(417)))
    self.titleText:Show()
  end
end

function HomelandArchiveView:updateTotalProgress(value)
  if value and tonumber(value) then
    value = tonumber(value)
    self.txtProgress:SetText(value .. "%")
    self.barProgress:SetValue(value / 100)
  end
end

function HomelandArchiveView:updateTypeProgress(tab, value)
  if tab and self.tabTypeBtn[tab] and value and tonumber(value) then
    value = tonumber(value)
    self.tabPercentTxt[tab]:SetText(value .. "%")
    self.tabPercent[tab]:SetValue(value / 100)
  end
end

function HomelandArchiveView:updateTotalScore(score)
  self.txtScore:SetText(score or 0)
end

function HomelandArchiveView:updateSortIcon(idx)
  self.sortIcon:SetTexUV(self.define.sortIconPath[idx])
end

function HomelandArchiveView:updateSortName(idx)
  local name = self:GetChild("Name", self.sortBtn)
  if name then
    name:SetText(self.define.sortName[idx] or "")
  end
end

function HomelandArchiveView:updateListView(data, col)
  local row = math.ceil(#(data or {}) / col)
  local listWidth = self.archiveList:GetRealWidth2()
  local listHeight = self.archiveList:GetRealHeight2()
  self.archiveList:initData(listWidth, listHeight, row, col, false)
end

function HomelandArchiveView:updateSubListView(data)
  local listWidth = self.subList:GetRealWidth2()
  local listHeight = self.subList:GetRealHeight2()
  self.subList:initData(listWidth, listHeight, 1, #data, false)
end

function HomelandArchiveView:updateArchiveListCell(index, selectIdx, data, sortType, tab, lv, extraID, quality)
  local idx = index + 1
  local templateName = "HomelandArchiveListCellTemplate1"
  if type(data) ~= "table" then
    templateName = "HomelandArchiveListCellTemplate2"
  end
  local cell, uiIndex = self.archiveList:dequeueCell(0, templateName)
  if cell == nil then
    local tableViewName = self.archiveList:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:SetClientUserData(0, idx)
  cell:Show()
  self:updateArchiveListItem(idx, data, selectIdx, cell, sortType, tab, lv, extraID, quality)
  return cell
end

function HomelandArchiveView:updateArchiveListItem(index, data, selectIdx, cell, sortType, tab, lv, extraID, quality)
  if not data then
    cell:Hide()
    return
  end
  if type(data) ~= "table" then
    local title = self:GetChild("Title", cell)
    local bg = self:GetChild("Bkg", cell)
    if sortType == self.define.sortType.QUALITY then
      local c = "#c3D4546"
      if self.define.quality[data + 1] and self.define.quality[data + 1].color then
        c = self.define.quality[data + 1].color
      end
      local bc = "ui/mobile/texture2/common/img_grade_title_n.png"
      if self.define.quality[data + 1] and self.define.quality[data + 1].bg then
        bc = self.define.quality[data + 1].bg
      end
      title:SetText(c .. self.define.quality[data + 1].nameid)
      bg:SetTexUV(bc)
    elseif sortType == self.define.sortType.SERIES then
      local str = GetS(data)
      str = str == "" and GetS(4553) or str
      title:SetText("#c3D4546" .. str)
      bg:SetTexUV("img_grade_title_n")
    end
  else
    for i = 1, self.define.archiveListCol do
      local item = self:GetChild("Item" .. i, cell)
      if not item then
        break
      end
      if data[i] then
        local bkg = self:GetChild("Bkg", item)
        if bkg then
          local k = data[i][self:getDataKey(data[i], "Quality")]
          if k and self.define.sortIconBkg[k] then
            bkg:SetTexUV(self.define.sortIconBkg[k])
          else
            bkg:SetTexUV("img_icon_lignt")
          end
        end
        local id = self:getIconID(data[i])
        item:Show()
        local idx = self:getItemID(data[i])
        item:SetClientUserData(0, idx)
        if tab == 3 then
          local stage = data[i].Stage
          local petID = data[i].PetID
          local petQuality = data[i].PetQuality
          item:SetClientUserData(1, stage)
          item:SetClientUserData(2, petID)
          item:SetClientUserData(3, petQuality)
        else
          item:SetClientUserData(1, -1)
          item:SetClientUserData(2, -1)
          item:SetClientUserData(3, -1)
        end
        local check = self:GetChild("Check", item)
        local icon = self:GetChild("Icon", item)
        if idx == selectIdx then
          check:Show()
          if tab == 3 and (data[i].Stage ~= lv or data[i].PetID ~= extraID or data[i].PetQuality ~= quality) then
            check:Hide()
          end
        else
          check:Hide()
        end
        self:setHeadIcon(icon, id)
        if data[i].lock == 1 then
          icon:SetGray(true)
        else
          icon:SetGray(false)
        end
      else
        item:Hide()
      end
    end
  end
end

function HomelandArchiveView:updateSubListCell(index, selectIdx, data)
  local idx = index + 1
  local templateName = "ButtonSubTypeTemplate"
  local cell, uiIndex = self.subList:dequeueCell(0)
  if cell == nil then
    local tableViewName = self.subList:GetName()
    local itemName = tableViewName .. "Btn" .. uiIndex
    cell = UIFrameMgr:CreateFrameByTemplate("Button", itemName, templateName, tableViewName)
  end
  cell:SetClientUserData(0, idx)
  cell:Show()
  self:updateSubListItem(idx, data, selectIdx, cell)
  return cell
end

function HomelandArchiveView:updateSubListItem(index, data, itemIdx, cell)
  if not data then
    cell:Hide()
    return
  end
  local name = self:GetChild("Name", cell)
  name:SetText(GetS(data.nameid))
  local check = self:GetChild("Check", cell)
  if index == itemIdx then
    name:SetBlendAlpha(1)
    check:Show()
  else
    check:Hide()
    name:SetBlendAlpha(0.5)
  end
end

function HomelandArchiveView:updateArchiveDetails(data, t)
  for k, v in pairs(self.showView) do
    v.View:Hide()
  end
  if data then
    if t == self.define.TabType.RESOURCE then
      self.showView.Resource.View:Show()
      self:setHeadIcon(self.showView.Resource.Icon, self:getIconID(data))
      local itemData = ItemDefCsv:get(self:getItemID(data))
      local homeItemDef = DefMgr:getHomeItemDef(self:getItemID(data))
      local ReplaceString = ""
      if homeItemDef and homeItemDef.ReplaceString and type(homeItemDef.ReplaceString) == "string" and string.len(homeItemDef.ReplaceString) > 0 then
        local strId = tonumber(homeItemDef.ReplaceString)
        if strId then
          local text = GetS(strId)
          if text then
            ReplaceString = text
          end
        end
      end
      if itemData then
        if ReplaceString == "" then
          ReplaceString = itemData.Desc
        end
        self.showView.Resource.Name:SetText(itemData.Name)
        self.showView.Resource.Desc:SetText(ReplaceString)
        local unlockTyoe = ""
        if tonumber(itemData.UnlockWay) then
          unlockTyoe = GetS(tonumber(itemData.UnlockWay))
        end
        self.showView.Resource.Access:SetText(unlockTyoe)
      end
      if data.nameid then
        local txtType = ""
        txtType = GetS(tonumber(data.nameid))
        self.showView.Resource.Type:SetText(GetS(155) .. "\239\188\154" .. txtType)
      end
      local isFind, SellVal1, SellVal2, SellVal3, SellVal4 = GetInst("HomeLandConfig"):findHomeItemFunctionInfo(self:getItemID(data), self.define.FunctionID.BUY)
      SellVal3 = tonumber(SellVal3)
      SellVal1 = tonumber(SellVal1)
      self.showView.Resource.Price:SetText(SellVal3 or 0)
      if isFind and SellVal1 and SellVal3 and 0 < SellVal3 and self.define.moneyPath[SellVal1 or 0] then
        self.showView.Resource.PriceMoney:Show()
        homelandFrameCostIconDeal(self.showView.Resource.PriceMoney, SellVal1)
        self.showView.Resource.PriceMoney:SetPoint("left", self.showView.Resource.PriceTitle:GetName(), "left", self:getFontStringRealSize(self.showView.Resource.PriceTitle).width, -3)
      else
        self.showView.Resource.PriceMoney:Hide()
        self.showView.Resource.PriceMoney:SetPoint("left", self.showView.Resource.PriceTitle:GetName(), "left", self:getFontStringRealSize(self.showView.Resource.PriceTitle).width - self.showView.Resource.PriceMoney:GetRealWidth2() - 6, -3)
      end
      self.showView.Resource.PriceTitle:Hide()
      self.showView.Resource.Price:Hide()
      self.showView.Resource.PriceMoney:Hide()
    elseif t == self.define.TabType.PET then
      self.showView.Pet.View:Show()
      local key = self:getDataKey(data, "Quality")
      local quality = self.define.qualityShowBkg[data[key] or 0]
      if quality then
        self.showView.Pet.NormalBkg:Hide()
        self.showView.Pet.IconBkg:Show()
        self.showView.Pet.IconBkg:SetTexUV(quality)
      else
        self.showView.Pet.NormalBkg:Show()
        self.showView.Pet.IconBkg:Hide()
      end
      self:setHeadIcon(self.showView.Pet.Icon, self:getIconID(data))
      self.showView.Pet.QualityBkg:SetTexUV(self.define.quality[data.PetQuality + 1].bkg)
      self.showView.Pet.QualityName:SetText(self.define.quality[data.PetQuality + 1].nameid)
      self.showView.Pet.Level:SetTexUV("ico_lv" .. data.Stage)
      self.showView.Pet.Power:SetText(GetS(41154) .. "\239\188\154" .. (data.BaseStaminaMin or 0) .. "-" .. (data.BaseStaminaMax or 0))
      self.showView.Pet.Speed:SetText(GetS(41155) .. "\239\188\154" .. (data.BaseSpeedMin or 0) .. "-" .. (data.BaseSpeedMax or 0))
      self.showView.Pet.Luck:SetText(GetS(41156) .. "\239\188\154" .. (data.BaseLuckMin or 0) .. "-" .. (data.BaseLuckMax or 0))
      self.showView.Pet.Feature:SetText(GetS(41157) .. "\239\188\154")
      local skillPackDef = DefMgr:getPetSkillPackDefById(data.SkillPackID)
      if skillPackDef then
        for i = 1, self.define.maxPetSkillNum do
          local node = self:GetChild("ItemFeatureIcon" .. i, self.showView.Pet.View)
          if node and skillPackDef.SkillID then
            local skillDef = DefMgr:getPetSkillsDef(skillPackDef.SkillID[i - 1] or 0)
            if skillDef and 0 < skillPackDef.SkillID[i - 1] then
              node:Show()
              node:SetTexture("ui/" .. string.gsub(skillDef.Icon or "", "%p", "/") .. self.define.imgPath)
            else
              node:Hide()
            end
          else
            node:Hide()
          end
        end
      end
      local monsterData = MonsterCsv:get(data.MonsterID)
      if monsterData then
        self.showView.Pet.Name:SetText(monsterData.Name)
      end
      local itemData = ItemDefCsv:get(self:getItemID(data))
      if itemData then
        local unlockTyoe = ""
        if tonumber(itemData.UnlockWay) then
          unlockTyoe = GetS(tonumber(itemData.UnlockWay))
        end
        self.showView.Pet.Access:SetText(unlockTyoe)
      end
    elseif t == self.define.TabType.FURNITURE then
      self.showView.Furniture.View:Show()
      local key = self:getDataKey(data, "Quality")
      local quality = self.define.qualityShowBkg[data[key] or 0]
      if quality then
        self.showView.Furniture.NormalBkg:Hide()
        self.showView.Furniture.IconBkg:Show()
        self.showView.Furniture.IconBkg:SetTexUV(quality)
      else
        self.showView.Furniture.NormalBkg:Show()
        self.showView.Furniture.IconBkg:Hide()
      end
      self:setHeadIcon(self.showView.Furniture.Icon, self:getIconID(data))
      if data.Brand and data.Brand ~= "" then
        self.showView.Furniture.BrandIcon:Show()
        local path = string.gsub(data.Brand, "%p", "/")
        self.showView.Furniture.BrandIcon:SetTexture("ui/" .. path .. self.define.imgPath)
      else
        self.showView.Furniture.BrandIcon:Hide()
      end
      self.showView.Furniture.Score:SetText(data.HandBookScore or "0")
      self.showView.Furniture.Size:SetText(data.Function1_val1 or "1x1x1")
      self.showView.Furniture.SizeIcon:SetPoint("right", self.showView.Furniture.Size:GetName(), "right", -self:getFontStringRealSize(self.showView.Furniture.Size).width - 2, 0)
      local seriesTyoe = GetS(4553)
      if tonumber(data.Series) and 0 < tonumber(data.Series) then
        seriesTyoe = GetS(tonumber(data.Series))
        self.showView.Furniture.Series:Show()
        self.showView.Furniture.Series:SetText(GetS(41053) .. seriesTyoe)
      else
        self.showView.Furniture.Series:Hide()
      end
      local qualityType = GetS(41005)
      if tonumber(data.Quality) and self.define.quality[data.Quality + 1] then
        qualityType = (self.define.quality[data.Quality + 1].color or "") .. (self.define.quality[data.Quality + 1].nameid or "")
      end
      self.showView.Furniture.Quality:SetText(GetS(41052) .. qualityType)
      self.showView.Furniture.BrandTxt:Hide()
      local itemData = ItemDefCsv:get(self:getItemID(data))
      local homeItemDef = DefMgr:getHomeItemDef(self:getItemID(data))
      local ReplaceString = ""
      if homeItemDef and homeItemDef.ReplaceString and type(homeItemDef.ReplaceString) == "string" and string.len(homeItemDef.ReplaceString) > 0 then
        local strId = tonumber(homeItemDef.ReplaceString)
        if strId then
          local text = GetS(strId)
          if text then
            ReplaceString = text
          end
        end
      end
      if itemData then
        if ReplaceString == "" then
          ReplaceString = itemData.Desc
        end
        self.showView.Furniture.Name:SetText(GetS(33112) .. itemData.Name)
        self.showView.Furniture.Desc:SetText(ReplaceString)
        local unlockTyoe = ""
        if tonumber(itemData.UnlockWay) then
          unlockTyoe = GetS(tonumber(itemData.UnlockWay))
        end
        self.showView.Furniture.Access:SetText(unlockTyoe)
      end
    else
      self:updateArchiveDetails(nil, t)
      return
    end
  end
end

function HomelandArchiveView:getIconID(data)
  return data.ItemID or data.AnimalSeedID and "ui/roleicons/" .. data.Icon .. ".png" or data.Icon
end

function HomelandArchiveView:getItemID(data)
  return data.ItemID or data.ID and data.ID + 10000 or data.MonsterID
end

function HomelandArchiveView:setHeadIcon(head, path)
  if head then
    local p = tonumber(path)
    if p then
      SetItemIcon(head, path)
    else
      head:SetTexture(path, true)
    end
  end
end

function HomelandArchiveView:getDataKey(data, key)
  if data then
    if key == "Quality" then
      return data.Quality and "Quality" or data.PetQuality and "PetQuality" or key
    end
    if key == "Series" then
      return "Series"
    end
  end
  return ""
end

function HomelandArchiveView:initSortDropDownList(param, curIndex, tSize)
  local realNum = #(param.list or {})
  if tSize then
    self.dropDownListView:SetSize(tSize.w, realNum * (tSize.h - 2))
  end
  for i = 1, self.define.maxDropDownListItemNum do
    local node = self.itemList[i]
    if realNum >= i then
      node.item:Show()
      node.itemName:SetText(param.list[i])
      if i == curIndex then
        node.checked:Show()
      else
        node.checked:Hide()
      end
      if tSize then
        node.item:SetSize(tSize.w, tSize.h)
      end
    else
      node.item:Hide()
    end
    node.item:SetPoint("bottom", "HomelandArchiveDropDownListView", "top", 0, (tSize.h - 2) * i)
  end
end

function HomelandArchiveView:updateSortDropDownItem(curIndex)
  for i = 1, self.define.maxDropDownListItemNum do
    local node = self.itemList[i]
    if i == curIndex then
      node.checked:Show()
    else
      node.checked:Hide()
    end
  end
end

function HomelandArchiveView:setSortDropDownListVisible(visible)
  if visible then
    self.dropDownList:Show()
  else
    self.dropDownList:Hide()
  end
end

function HomelandArchiveView:getFontStringRealSize(node, str)
  return {
    width = node:GetTextExtentWidth(str or node:GetText()),
    height = node:GetTextExtentHeight(str or node:GetText())
  }
end
