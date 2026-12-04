local PetSelectView = Class("PetSelectView", ClassList.UIBaseView)

function PetSelectView:Create(param)
  return ClassList.PetSelectView.new(param)
end

function PetSelectView:Init()
  local clsName = "PetSelect"
  self.title = getglobal("PetSelectTitleFrameTitle")
  self.ConfirmBtn = getglobal("PetSelectConfirmBtn")
  self.title:SetText(self.define.title)
  self.listview = getglobal("PetSelectListView")
  self.listWidth = self.listview:GetRealWidth2()
  self.listHeight = self.listview:GetRealHeight2()
  self.ConfirmBtn:SetText(self.define.confirm)
  self.EmptyIcon = getglobal("PetSelectEmptyIcon")
  self.EmptyTip = getglobal("PetSelectEmptyTip")
  self.EmptyTip:SetText(GetS(41642), 77, 112, 117)
  self.PetInfo = getglobal(clsName .. "PetInfo")
  self.Line = getglobal(clsName .. "Line")
  local attributesParent = getglobal(clsName .. "PetInfoAttributes")
  self.CurPet = {
    Name = self:GetChild("Name", self.PetInfo),
    Icon = self:GetChild("Icon", self.PetInfo),
    FoodLike = self:GetChild("FoodLike", self.PetInfo),
    Quality = self:GetChild("Quality", self.PetInfo),
    Ability = self:GetChild("Ability", self.PetInfo)
  }
  self.attributes_BearloadMask = getglobal(clsName .. "PetInfoBearloadMaskMask")
  self.attributes_SpeedMask = getglobal(clsName .. "PetInfoSpeedMaskMask")
  self.attributes_StaminaMask = getglobal(clsName .. "PetInfoStaminaMaskMask")
  self.attributes_BearloadAddMask = getglobal(clsName .. "PetInfoBearloadMaskAddMask")
  self.attributes_SpeedAddMask = getglobal(clsName .. "PetInfoSpeedMaskAddMask")
  self.attributes_StaminaAddMask = getglobal(clsName .. "PetInfoStaminaMaskAddMask")
  self.attributes_Bearload = getglobal(clsName .. "PetInfoBearloadMaskBearload")
  self.attributes_Speed = getglobal(clsName .. "PetInfoSpeedMaskSpeed")
  self.attributes_Stamina = getglobal(clsName .. "PetInfoStaminaMaskStamina")
  self.attributes_BearloadBg = getglobal(clsName .. "PetInfoBearloadMask")
  self.attributes_SpeedBg = getglobal(clsName .. "PetInfoSpeedMask")
  self.attributes_StaminaBg = getglobal(clsName .. "PetInfoStaminaMask")
  self.attributes_ReleaseBtn = getglobal(clsName .. "AttributesPlaneModeRelease")
  self.BearloadText = getglobal(clsName .. "PetInfoAttributesBearloadText")
  self.SpeedText = getglobal(clsName .. "PetInfoAttributesSpeedText")
  self.StaminaText = getglobal(clsName .. "PetInfoAttributesStaminaText")
  self.BearloadText:SetText("#L#c3d4546" .. GetS(41679))
  self.SpeedText:SetText("#L#c3d4546" .. GetS(41276), 61, 69, 70)
  self.StaminaText:SetText("#L#c3d4546" .. GetS(41680), 61, 69, 70)
  self.characteristicParent = getglobal(clsName .. "PetInfoCharacteristic")
  self.characteristicParent_icon = {}
  self.characteristicParent_lock = {}
  self.characteristicParent_mask = {}
  self.characteristicParent_maskText = {}
  self.curPetSkillTag = {
    false,
    false,
    false,
    false
  }
  for i = 1, self.define.CharacteristicCount do
    local icon = self:GetChild("CharacteristicBtn" .. i .. "Icon", self.characteristicParent)
    local lock = self:GetChild("CharacteristicBtn" .. i .. "Lock", self.characteristicParent)
    local mask = self:GetChild("CharacteristicBtn" .. i .. "Mask", self.characteristicParent)
    local maskText = self:GetChild("CharacteristicBtn" .. i .. "MaskText", self.characteristicParent)
    table.insert(self.characteristicParent_icon, icon)
    table.insert(self.characteristicParent_lock, lock)
    table.insert(self.characteristicParent_mask, mask)
    table.insert(self.characteristicParent_maskText, maskText)
  end
  self.characteristicTips = getglobal(clsName .. "CommonTips")
  self.characteristicName = getglobal(clsName .. "CommonTipsName")
  self.characteristicDesc = getglobal(clsName .. "CommonTipsContent")
end

function PetSelectView:ShowUI(isEmpty)
  if isEmpty then
    self.EmptyIcon:Show()
    self.EmptyTip:Show()
    self.listview:Hide()
  else
    self.EmptyIcon:Hide()
    self.EmptyTip:Hide()
    self.listview:Show()
  end
end

function PetSelectView:ResetCellData(cell, data, index)
  local cellqualityIcon = self:GetChild("QualityIcon", cell)
  local cellquality = self:GetChild("Quality", cell)
  local cellicon = self:GetChild("PetIcon", cell)
  local cellscore = self:GetChild("PetSorce", cell)
  local cellname = self:GetChild("PetName", cell)
  local qualityIndex = data.pet_quality + 1
  cellqualityIcon:SetTexUV(self.define.PetQuality[qualityIndex].uvName)
  cellquality:SetText(self.define.PetQuality[qualityIndex].name)
  cellscore:SetText(table.concat({
    GetS(41650),
    data.pet_power
  }))
  local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  if petDef and monsterDef then
    cellname:SetText(data.pet_name or monsterDef.Name)
    local path = split(petDef.HeadIcon, ".")
    if path and 0 < #path and path[1] and path[2] then
      cellicon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
    end
  end
  self:ShowPetSelectedState(cell, index)
end

function PetSelectView:TableCellAtIndex(data, index)
  local templateName = "PetSelectBtnTemplate"
  local tableViewName = "PetSelectListView"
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

function PetSelectView:NumberOfCellsInTableView(count)
  return count
end

function PetSelectView:TableCellSizeForIndex(index)
  local colidx = math.mod(index, 3)
  return 1 + 178 * colidx, 10, 172, 200
end

function PetSelectView:SetTitle(text)
  self.title:SetText(text)
end

function PetSelectView:RefreshList()
  self.listview:initData(self.listWidth, self.listHeight, 2, 3)
end

function PetSelectView:ShowPetSelectedState(cell, index)
  local lastcell = self.listview:cellAtIndex(self.define.LastSelectPetIndex - 1)
  if lastcell and self.define.LastSelectPetIndex ~= self.define.CurSelectPetIndex then
    local cellselected = self:GetChild("Selected", lastcell)
    local cellselected1 = self:GetChild("Selected1", lastcell)
    local cellnoselected = self:GetChild("NoSelected", lastcell)
    cellnoselected:Show()
    cellselected:Hide()
    cellselected1:Hide()
  end
  if cell then
    local cellselected = self:GetChild("Selected", cell)
    local cellselected1 = self:GetChild("Selected1", cell)
    local cellnoselected = self:GetChild("NoSelected", cell)
    if index == self.define.CurSelectPetIndex then
      cellnoselected:Hide()
      cellselected:Show()
      cellselected1:Show()
    else
      cellnoselected:Show()
      cellselected:Hide()
      cellselected1:Hide()
    end
  end
end

function PetSelectView:CancelPetSelectedState(cell)
  if cell then
    local cellselected = self:GetChild("Selected", cell)
    local cellselected1 = self:GetChild("Selected1", cell)
    local cellnoselected = self:GetChild("NoSelected", cell)
    cellnoselected:Show()
    cellselected:Hide()
    cellselected1:Hide()
  end
end

function PetSelectView:ShowCharacteristicContent(isshow, skillid, isAttribute)
  if isshow then
    if isAttribute then
      local name, desc, parentName = "", "", ""
      if skillid == 1 then
        name = GetS(41679)
        desc = GetS(41636)
        parentName = "PetSelectPetInfoBearloadTips"
      elseif skillid == 2 then
        name = GetS(41276)
        desc = GetS(41637)
        parentName = "PetSelectPetInfoSpeedMaskTips"
      elseif skillid == 3 then
        name = GetS(41680)
        desc = GetS(41638)
        parentName = "PetSelectPetInfoStaminaMaskTips"
      end
      self:ShowCharacteristicTips(true)
      self.characteristicName:SetText(name)
      self.characteristicDesc:SetText(desc, 224, 220, 202)
      self.characteristicTips:SetPoint("bottomright", parentName, "topright", 0, -10)
    else
      local petSkillsDef = DefMgr:getPetSkillsDef(skillid)
      if petSkillsDef then
        self:ShowCharacteristicTips(true)
        self.characteristicName:SetText(GetS(petSkillsDef.SkillName))
        self.characteristicDesc:SetText(GetS(petSkillsDef.Desc), 224, 220, 202)
        self.characteristicTips:SetPoint("bottomright", self.characteristicParent:GetName(), "topright", -33, 32)
      end
    end
  else
    self:ShowCharacteristicTips(false)
  end
end

function PetSelectView:GetCharacteristicTipsIsShown()
  return self.characteristicTips:IsShown()
end

function PetSelectView:ShowCharacteristicTips(ishow)
  if ishow then
    self.characteristicTips:Show()
  else
    self.characteristicTips:Hide()
  end
end

function PetSelectView:RefreshPetDetailInfo(petData)
  local data = petData
  self.PetInfo:Hide()
  self.Line:Hide()
  if data and next(data) then
    self.Line:Show()
    self.PetInfo:Show()
    local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
    local monsterDef
    if petDef then
      monsterDef = MonsterCsv:get(petDef.MonsterID)
      if monsterDef then
        self.CurPet.Name:SetText(data.pet_name or monsterDef.Name)
        local path = split(petDef.HeadIcon, ".")
        if path and 0 < #path and path[1] and path[2] then
          self.CurPet.Icon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
          self.CurPet.Icon:SetSize(90, 90)
          self.CurPet.Icon:SetPoint("center", "PetSelectPetInfoBkg", "center", 0, 0)
        end
      end
    end
    if data.pet_power then
      self.CurPet.Ability:SetText(tostring(data.pet_power))
    end
    self.CurPet.FoodLike:SetText(self:GetFoodLikeStr(data.like_explore_type))
    local qualityIndex = data.pet_quality + 1
    self.CurPet.Quality:SetText(self.define.PetQuality[qualityIndex].color .. self.define.PetQuality[qualityIndex].name)
    self:ShowPetAttributes(data)
    self:ShowAttributesStrip(self.attributes_BearloadMask, data.pet_bear_load, data.Maxbear_load)
    self:ShowAttributesStrip(self.attributes_SpeedMask, data.pet_speed, data.MaxSpeed)
    self:ShowAttributesStrip(self.attributes_StaminaMask, data.pet_stamina, data.MaxStamina)
    self.define.CurPetSkills = {
      0,
      0,
      0,
      0
    }
    local skillcount = #data.skill_list
    for i = 1, self.define.CharacteristicCount do
      if i > skillcount then
        self.define.CurPetSkills[i] = 0
        self.characteristicParent_lock[i]:Show()
        self.characteristicParent_icon[i]:Hide()
        self.characteristicParent_mask[i]:Hide()
        self.characteristicParent_maskText[i]:Hide()
      else
        self.characteristicParent_lock[i]:Hide()
        self.characteristicParent_icon[i]:Show()
        local skillID = data.skill_list[i].id
        local skillState = data.skill_list[i].state
        local skillStage = data.skill_list[i].stage
        if skillState == true then
          self.characteristicParent_mask[i]:Hide()
          self.characteristicParent_maskText[i]:Hide()
        else
          self.characteristicParent_mask[i]:Show()
          self.characteristicParent_maskText[i]:Show()
          self.characteristicParent_maskText[i]:SetText(GetS(41644, self.define.PetGrowStage[skillStage].name), 254, 254, 254)
        end
        self.define.CurPetSkills[i] = skillID
        local petSkillsDef = DefMgr:getPetSkillsDef(skillID)
        if petSkillsDef then
          local path = split(petSkillsDef.Icon, ".")
          if 0 < #path and path[1] and path[2] then
            self.characteristicParent_icon[i]:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
          end
        end
      end
    end
  end
end

function PetSelectView:ShowAttributesStrip(frame, curVal, MaxVal)
  local ratio = 1
  if MaxVal <= curVal then
    ratio = 1
  else
    ratio = MaxVal ~= 0 and curVal / MaxVal or 0
  end
  local with = math.ceil(232 * ratio)
  frame:Show()
  frame:SetSize(with, 16)
end

function PetSelectView:ShowPetAttributes(data)
  if data and next(data) then
    local growthText = GetS(41347) .. self.define.PetGrowStage[data.pet_state].name
    local BearloadText = math.min(data.pet_bear_load, data.Maxbear_load) .. "/" .. data.Maxbear_load
    self.attributes_Bearload:SetText(BearloadText)
    local SpeedText = math.min(data.pet_speed, data.MaxSpeed) .. "/" .. data.MaxSpeed
    self.attributes_Speed:SetText(SpeedText)
    local StaminaText = math.min(data.pet_stamina, data.MaxStamina) .. "/" .. data.MaxStamina
    self.attributes_Stamina:SetText(StaminaText)
  end
end

function PetSelectView:GetFoodLikeStr(foodLikeId)
  local str = ""
  if not self.foodLikeData then
    local ret = {}
    local num = DefMgr:getHomeTabDefNum()
    for i = 1, num do
      local def = DefMgr:getHomeTabDefByIndex(i - 1)
      if def and def.ID == 8 then
        local param = {}
        param.firstTabName = def.FirstTab_Name or 0
        param.sendTab1TypeId = def.SecondTab1_TypeID
        table.insert(ret, param)
      end
    end
    self.foodLikeData = ret
  end
  for key, item in pairs(self.foodLikeData) do
    if item.sendTab1TypeId == foodLikeId then
      return GetS(item.firstTabName)
    end
  end
  return str
end
