local PetMaterialsView = Class("PetMaterialsView", ClassList.UIBaseView)

function PetMaterialsView:Create(param)
  return ClassList.PetMaterialsView.new(param)
end

function PetMaterialsView:Init()
  self.title = getglobal("PetMaterialsTitleFrameTitle")
  self.listview = getglobal("PetMaterialsListView")
  self.listWidth = self.listview:GetRealWidth2()
  self.listHeight = self.listview:GetRealHeight2()
  self.materialsInfo = getglobal("PetMaterialsInfo")
  self.materialsDesc = getglobal("PetMaterialsInfoDescription")
  self.infoIcon = self:GetChild("Icon", self.materialsInfo)
  self.infoCount = self:GetChild("Count", self.materialsInfo)
  self.infoName = self:GetChild("Name", self.materialsInfo)
  self.SureBtn = getglobal("PetMaterialsSureBtn")
  self.infoAbility = self:GetChild("Ability", self.materialsInfo)
  self.infoMapNeedDesc = self:GetChild("MapNeedDesc", self.materialsInfo)
  self:ShowMaterialsInfo(false)
  self.EmptyIcon = getglobal("PetMaterialsEmptyIcon")
  self.EmptyTip = getglobal("PetMaterialsEmptyTip")
  self.MaterialsLine = getglobal("PetMaterialsLine")
  self.confirmFrame = {
    root = getglobal("PetMaterialsConfirmFrame"),
    Desc = getglobal("PetMaterialsConfirmFrameDesc")
  }
  self.confirmFrame.root:Hide()
end

function PetMaterialsView:ShowUI(isEmpty)
  if isEmpty then
    self.EmptyIcon:Show()
    self.EmptyTip:Show()
    self.listview:Hide()
    self.MaterialsLine:Hide()
    self:ShowMaterialsInfo(false)
    local emptyTipText
    if self.define.MaterialsType == 1 then
      emptyTipText = GetS(41639)
    else
      emptyTipText = GetS(41646)
    end
    self.EmptyTip:SetText(emptyTipText)
  else
    self.EmptyIcon:Hide()
    self.EmptyTip:Hide()
    self.listview:Show()
    self.MaterialsLine:Show()
  end
  self.title:SetText(self.define.Title[self.define.MaterialsType].title)
end

function PetMaterialsView:ResetCellData(cell, data, index)
  local cellicon = self:GetChild("Icon", cell)
  local cellcount = self:GetChild("Count", cell)
  local check = self:GetChild("Selected", cell)
  local mask = self:GetChild("MaskBg", cell)
  mask:Hide()
  local itemid = 0
  local itemnum = 0
  if data then
    cellicon:Show()
    cellcount:Show()
    if self.define.MaterialsType == 1 then
      itemid = data.ID
      itemnum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemid)
      cell:SetClientUserData(4, data and data.ID or 0)
    else
      itemid = data.item_id
      itemnum = data.goods_num
      if itemnum == 0 then
        itemnum = ""
      end
      if data.isHave == false then
        mask:Show()
      end
    end
    cellcount:SetText(itemnum)
    SetItemIcon(cellicon, itemid)
    self:UpdateSelectState(cell, index)
  else
    cellicon:Hide()
    cellcount:Hide()
    check:Hide()
  end
end

function PetMaterialsView:TableCellAtIndex(data, index)
  local templateName = "PetMaterialsInfoTemplate"
  local tableViewName = "PetMaterialsListView"
  local typeName = "Button"
  local cell, uiidx = self.listview:dequeueCell(0, templateName)
  if not cell then
    local itemName = table.concat({
      tableViewName,
      "Item",
      uiidx
    })
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  cell:Show()
  local t_index = index + 1
  self:ResetCellData(cell, data[t_index], t_index)
  return cell
end

function PetMaterialsView:NumberOfCellsInTableView(count)
  return count
end

function PetMaterialsView:TableCellSizeForIndex(index)
  local colidx = math.mod(index, 6)
  return 5 + 85 * colidx, 0, 85, 85
end

function PetMaterialsView:RefreshMaterialsList()
  self.title:SetText(self.define.Title[self.define.MaterialsType].title)
  self.listview:initData(self.listWidth, self.listHeight, 1, 6)
end

function PetMaterialsView:UpdateSelectState(cell, index)
  local lastcell = self.listview:cellAtIndex(self.define.LastSelectPropsIndex - 1)
  if lastcell and self.define.LastSelectPropsIndex ~= self.define.CurSelectPropsIndex then
    local check = self:GetChild("Selected", lastcell)
    check:Hide()
  end
  if cell then
    local check = self:GetChild("Selected", cell)
    if index == self.define.CurSelectPropsIndex then
      check:Show()
    else
      check:Hide()
    end
  end
end

function PetMaterialsView:HideSelectedState(cell)
  if cell then
    local check = self:GetChild("Selected", cell)
    check:Hide()
    self:ShowMaterialsInfo(false)
    self.define.CurSelectPropsIndex = 0
    self.define.LastSelectPropsIndex = 0
  end
end

function PetMaterialsView:ShowCurMaterialsInfo(data, petExploreTabData)
  if data and next(data) then
    self:ShowMaterialsInfo(true)
    local itemid = 0
    local itemnum = 0
    if self.define.MaterialsType == 1 then
      itemid = data.ID
      itemnum = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(itemid)
    else
      itemid = data.item_id
      itemnum = data.goods_num
    end
    SetItemIcon(self.infoIcon, itemid)
    self.infoCount:SetText(itemnum)
    local itemDef = ItemDefCsv:get(itemid)
    if itemDef then
      self.infoName:SetText(itemDef.Name)
      self.materialsDesc:SetText(itemDef.Desc, self.define.DescColor[1], self.define.DescColor[2], self.define.DescColor[3])
    end
    if self.define.MaterialsType == 2 then
      self.infoAbility:Show()
      self.infoMapNeedDesc:Show()
      local homeDef = GetInst("HomeLandDataManager"):GetHomeLandDefinition("HomeItemDef", itemid)
      if homeDef and homeDef.Function1_val1 then
        local petSkillsDef = DefMgr:getPetSkillsDef(homeDef.Function1_val1)
        if petSkillsDef then
          self.infoAbility:SetText(GetS(41630, GetS(petSkillsDef.SkillName)))
        end
      end
      if petExploreTabData then
        local petSkillsDef = DefMgr:getPetSkillsDef(petExploreTabData.specialSkill)
        self.infoMapNeedDesc:SetText(GetS(41631, GetS(petSkillsDef and petSkillsDef.SkillName or 58)))
      end
    else
      self.infoMapNeedDesc:Hide()
      self.infoAbility:Hide()
    end
  end
end

function PetMaterialsView:ShowMaterialsInfo(isshow)
  if isshow then
    self.materialsInfo:Show()
  else
    self.materialsInfo:Hide()
  end
end

function PetMaterialsView:ShowConfrimFrame(param)
  if not param then
    return
  end
  local bShow = param.isShow
  if bShow then
    self.confirmFrame.root:Show()
  else
    self.confirmFrame.root:Hide()
  end
  local str = param.desc or ""
  self.confirmFrame.Desc:SetText(str, 55, 54, 47)
end

function PetMaterialsView:SetSureBtnEnable(isEnable)
  if self.define.MaterialsType == 1 then
    if isEnable == false then
      self.SureBtn:Disable()
    else
      self.SureBtn:Enable()
    end
  end
  self.SureBtn:SetGray(isEnable == false)
end
