local PetNestView = Class("PetNestView", ClassList.UIBaseView)
local my_global = _G.mnw_my_global

function PetNestView:Create(param)
  return ClassList.PetNestView.new(param)
end

function PetNestView:Init()
  self.title = getglobal("PetNestTitleFrameTitle")
  self.listview = getglobal("PetNestListView")
  self.listWidth = self.listview:GetRealWidth2()
  self.listHeight = self.listview:GetRealHeight2()
  self.petCount = getglobal("PetNestPetCount")
  self.TabBtnChecked = {}
  self.TabBtnNormal = {}
  self.TabBtnName = {}
  self:SetTitle()
  self:InitTabBtn()
  self:InitAttributesFrame()
  self:InitEvolutionFrame()
  self:InitGroomFrame()
  self:InitGroomSuccessFrame()
end

function PetNestView:InitTabBtn()
  local tab = self.define.PetNestTabs.tabinfo
  for i = 1, #tab do
    local TabType = tab[i]
    local TabBtn = getglobal("PetNestTabBtn" .. i)
    local TabBtnName = self:GetChild("Name", TabBtn)
    local TabBtnCheck = self:GetChild("Checked", TabBtn)
    local TabBtnNormal = self:GetChild("Normal", TabBtn)
    table.insert(self.TabBtnChecked, TabBtnCheck)
    table.insert(self.TabBtnNormal, TabBtnNormal)
    table.insert(self.TabBtnName, TabBtnName)
    TabBtnName:SetText(TabType.name)
    if i == self.define.PetNestTabs.tabIndex then
      TabBtnCheck:Show()
      TabBtnNormal:Hide()
      TabBtnName:SetTextColor(tab[i].cColor[1], tab[i].cColor[2], tab[i].cColor[3])
    else
      TabBtnCheck:Hide()
      TabBtnNormal:Show()
      TabBtnName:SetTextColor(tab[i].nColor[1], tab[i].nColor[2], tab[i].nColor[3])
    end
  end
end

function PetNestView:InitAttributesFrame()
  self.descriptionPlane = getglobal("PetNestAttributesPlanePetInfoDescription")
  local modelParent = getglobal("PetNestAttributesPlaneMode")
  self.mode_Name = self:GetChild("Name", modelParent)
  self.mode_Quality = self:GetChild("QualityIcon", modelParent)
  self.mode_QualityText = self:GetChild("Quality", modelParent)
  self.mode_Score = self:GetChild("Score", modelParent)
  self.mode_ModeView = self:GetChild("PetModel", modelParent)
  self.mode_Exhausted = self:GetChild("Exhausted", modelParent)
  self.mode_ExhaustedTimeIcon = self:GetChild("ExhaustedTimeIcon", modelParent)
  self.mode_ExhaustedArrow = self:GetChild("ExhaustedArrowIcon", modelParent)
  self.mode_Exp = self:GetChild("Exp", modelParent)
  self.mode_ExpBg = self:GetChild("ExpBg", modelParent)
  self.mode_ExpMask = self:GetChild("ExpMask", modelParent)
  self.mode_ExpArrow = self:GetChild("Arrow", modelParent)
  self.mode_ExpText = self:GetChild("ExpText", modelParent)
  self.mode_ExamineStr = getglobal("PetNestAttributesPlaneModeExamineStrBtnExamineStr")
  self.mode_ExamineStrBth = getglobal("PetNestAttributesPlaneModeExamineStrBtn")
  self.attributes_Growth = self:GetChild("Growth", modelParent)
  self.attributes_GrowthExtra = self:GetChild("GrowthExtra", modelParent)
  self.attributes_GrowthExtra:Hide()
  local attributesParent = getglobal("PetNestAttributesPlanePetInfoAttributes")
  self.attributes_BearloadMask = getglobal("PetNestAttributesPlanePetInfoBearloadMaskMask")
  self.attributes_BearloadAddMask = getglobal("PetNestAttributesPlanePetInfoBearloadMaskAddMask")
  self.attributes_Bearload = getglobal("PetNestAttributesPlanePetInfoBearloadMaskTxt")
  self.attributes_BearloadBg = getglobal("PetNestAttributesPlanePetInfoBearloadMask")
  self.attributes_BearloadTxtAdd = getglobal("PetNestAttributesPlanePetInfoBearloadMaskTxtAdd")
  self.attributes_SpeedMask = getglobal("PetNestAttributesPlanePetInfoSpeedMaskMask")
  self.attributes_SpeedAddMask = getglobal("PetNestAttributesPlanePetInfoSpeedMaskAddMask")
  self.attributes_Speed = getglobal("PetNestAttributesPlanePetInfoSpeedMaskTxt")
  self.attributes_SpeedBg = getglobal("PetNestAttributesPlanePetInfoSpeedMask")
  self.attributes_SpeedTxtAdd = getglobal("PetNestAttributesPlanePetInfoSpeedMaskTxtAdd")
  self.attributes_StaminaMask = getglobal("PetNestAttributesPlanePetInfoStaminaMaskMask")
  self.attributes_StaminaAddMask = getglobal("PetNestAttributesPlanePetInfoStaminaMaskAddMask")
  self.attributes_Stamina = getglobal("PetNestAttributesPlanePetInfoStaminaMaskTxt")
  self.attributes_StaminaBg = getglobal("PetNestAttributesPlanePetInfoStaminaMask")
  self.attributes_StaminaTxtAdd = getglobal("PetNestAttributesPlanePetInfoStaminaMaskTxtAdd")
  self.attributes_ReleaseBtn = getglobal("PetNestAttributesPlaneModeRelease")
  self.BearloadText = getglobal("PetNestAttributesPlanePetInfoAttributesBearloadText")
  self.SpeedText = getglobal("PetNestAttributesPlanePetInfoAttributesSpeedText")
  self.StaminaText = getglobal("PetNestAttributesPlanePetInfoAttributesStaminaText")
  self.BearloadText:SetText("#L#c3d4546" .. GetS(41679))
  self.SpeedText:SetText("#L#c3d4546" .. GetS(41276), 61, 69, 70)
  self.StaminaText:SetText("#L#c3d4546" .. GetS(41680), 61, 69, 70)
  self.characteristicParent = getglobal("PetNestAttributesPlanePetInfoCharacteristic")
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
  self.characteristicTips = getglobal("PetNestCommonTips")
  self.characteristicName = getglobal("PetNestCommonTipsName")
  self.characteristicDesc = getglobal("PetNestCommonTipsContent")
  self.descriptionText = getglobal("PetNestAttributesPlanePetInfoDescriptionText")
  self.descriptionTips = getglobal("PetNestAttributesPlanePetInfoDescriptionTips")
  self.summonBtn = getglobal("PetNestAttributesPlanePetInfoDescriptionSummon")
  self.cancelSummonBtn = getglobal("PetNestAttributesPlanePetInfoDescriptionCancelSummon")
  self.checkExploreBtn = getglobal("PetNestAttributesPlanePetInfoDescriptionCheckExplore")
  self.exploreBackBtn = getglobal("PetNestAttributesPlanePetInfoDescriptionExploreBack")
end

function PetNestView:InitGroomFrame()
  self.groomPlane = getglobal("PetNestAttributesPlanePetInfoGroom")
  self.groom_AddMaterialBtn = getglobal("PetNestAttributesPlanePetInfoGroomAddMaterialBtn")
  self.groom_BtnIcon = getglobal("PetNestAttributesPlanePetInfoGroomAddMaterialBtnIcon")
  self.groom_BtnAdd = getglobal("PetNestAttributesPlanePetInfoGroomAddMaterialBtnAdd")
  self.groom_Name = getglobal("PetNestAttributesPlanePetInfoGroomAddMaterialBtnName")
  self.groom_Count = getglobal("PetNestAttributesPlanePetInfoGroomAddMaterialBtnCount")
  self.groomCoinIcon = getglobal("PetNestAttributesPlanePetInfoGroomGroomBtnMiniCoinIcon")
  self.groomCoin = getglobal("PetNestAttributesPlanePetInfoGroomGroomBtnMiniCoin")
  self.groomBtnName = getglobal("PetNestAttributesPlanePetInfoGroomGroomBtnName")
  self.groomMaxTips = getglobal("PetNestAttributesPlanePetInfoGroomAttrMaxTips")
  self.groomMaxTips:Hide()
  self.groomGroomBtn = getglobal("PetNestAttributesPlanePetInfoGroomGroomBtn")
  self.groomPreGroomBtn = getglobal("PetNestAttributesPlanePetInfoGroomPreGroomBtn")
  self.groomPreGroomBtnName = getglobal("PetNestAttributesPlanePetInfoGroomPreGroomBtnName")
  self.groomPreGroomBtnCoinIcon = getglobal("PetNestAttributesPlanePetInfoGroomPreGroomBtnMiniCoinIcon")
  self.groomPreGroomBtnCoin = getglobal("PetNestAttributesPlanePetInfoGroomPreGroomBtnMiniCoin")
  self.groomSaveGroomBtn = getglobal("PetNestAttributesPlanePetInfoGroomSaveGroomBtn")
  self.groomTrainTips = getglobal("PetNestAttributesPlanePetInfoGroomPreTrainTips")
  self.groomTrainTips2 = getglobal("PetNestAttributesPlanePetInfoGroomPreTrainTips2")
  self.groom_BtnAdd:Show()
  self.groom_BtnIcon:Hide()
end

function PetNestView:InitGroomSuccessFrame()
  self.PetTrainSuccess = {}
  local parentName = "PetNestPetTrainSuccess"
  self.PetTrainSuccess.root = getglobal(parentName)
  self.PetTrainSuccess.Name = getglobal(parentName .. "Name")
  local strList = {
    41679,
    41276,
    41680,
    101037
  }
  for i = 1, 4 do
    local subName = "Param" .. i
    local ret = {}
    ret.root = getglobal(parentName .. subName)
    ret.Txt = getglobal(parentName .. subName .. "Txt")
    ret.Value1 = getglobal(parentName .. subName .. "Value1")
    ret.Value2 = getglobal(parentName .. subName .. "Value2")
    ret.Txt:SetText(GetS(strList[i]) or "")
    ret.Value1:SetText("")
    ret.Value2:SetText("")
    self.PetTrainSuccess[subName] = ret
  end
  self.PetTrainSuccess.root:Hide()
end

function PetNestView:InitEvolutionFrame()
  self.evolutionPlane = getglobal("PetNestAttributesPlanePetInfoEvolution")
  self.evolutionInfo = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfo")
  self.evolutionMaxLevel = getglobal("PetNestAttributesPlanePetInfoEvolutionMaxEvolutionLevel")
  self.evolutionCoinIcon = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionBtnMiniCoinIcon")
  self.evolutionCoin = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionBtnMiniCoin")
  self.evolutionItemBtn = {}
  self.evolutionItemIcon = {}
  self.evolutionItemCount = {}
  for i = 1, self.define.EvolutionCount do
    local itemBtn = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionItemBtn" .. i)
    self:GetChild("Icon", itemBtn)
    local itemIcon = self:GetChild("Icon", itemBtn)
    local itemCount = self:GetChild("Count", itemBtn)
    table.insert(self.evolutionItemBtn, itemBtn)
    table.insert(self.evolutionItemIcon, itemIcon)
    table.insert(self.evolutionItemCount, itemCount)
  end
  self.evolutionBtnName = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionBtnName")
  self.evolutionNextGrowth = getglobal("PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionNextGrowth")
end

function PetNestView:UpdateTabBtnState(curTabType)
  local tab = self.define.PetNestTabs.tabinfo
  for i = 1, #tab do
    local name, normal, checked
    name = self.TabBtnName[i]
    normal = self.TabBtnNormal[i]
    checked = self.TabBtnChecked[i]
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(tab[i].cColor[1], tab[i].cColor[2], tab[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(tab[i].nColor[1], tab[i].nColor[2], tab[i].nColor[3])
    end
  end
end

function PetNestView:ShowAttributesPlane()
  self.descriptionPlane:Show()
  self.characteristicParent:Show()
  self.evolutionPlane:Hide()
  self.groomPlane:Hide()
  self.attributes_ReleaseBtn:Show()
end

function PetNestView:ShowEvolutionPlane()
  self.evolutionPlane:Show()
  self.characteristicParent:Show()
  self.descriptionPlane:Hide()
  self.groomPlane:Hide()
  self.attributes_ReleaseBtn:Hide()
end

function PetNestView:ShowGroomPlane(preTrainData)
  preTrainData = preTrainData or {}
  self.groomPlane:Show()
  self.descriptionPlane:Hide()
  self.evolutionPlane:Hide()
  self.characteristicParent:Hide()
  self.attributes_ReleaseBtn:Hide()
  local isPreTrain = self:isCurTabPeiyang() and preTrainData.tag == 1
  my_global.interface:setUiVisible(self.groomPreGroomBtn, isPreTrain)
  my_global.interface:setUiVisible(self.groomSaveGroomBtn, isPreTrain)
  my_global.interface:setUiVisible(self.groomGroomBtn, not isPreTrain)
  my_global.interface:setUiVisible(self.groomTrainTips, isPreTrain)
  my_global.interface:setUiVisible(self.groomTrainTips2, isPreTrain)
end

function PetNestView:ResetCellData(cell, data, index)
  local cellicon = self:GetChild("Icon", cell)
  local cellname = self:GetChild("Name", cell)
  local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
  local monsterDef = MonsterCsv:get(petDef.MonsterID)
  if petDef and monsterDef then
    cellname:SetText(data.examine_state and data.examine_state == 1 and data.pet_name or monsterDef.Name)
    local path = split(petDef.HeadIcon, ".")
    if path and 0 < #path and path[1] and path[2] then
      cellicon:SetTexture("ui/" .. path[1] .. "/" .. path[2] .. ".png")
    end
  end
  self:UpdatePetBtnSelectState(cell, index)
  self:UpdatePetState(cell, data.pet_server_id)
end

function PetNestView:TableCellAtIndex(data, index)
  local templateName = "PetNestPetBtnTemplate"
  local tableViewName = "PetNestListView"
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

function PetNestView:NumberOfCellsInTableView(count)
  return count
end

function PetNestView:TableCellSizeForIndex(index)
  return 10, 8, 177, 74
end

function PetNestView:SetTitle()
  self.title:SetWidth(800)
  self.title:SetText(self.define.PetNestText[1])
end

function PetNestView:RefreshList(curcount, total)
  local petText = table.concat({
    self.define.PetNestText[2],
    ": ",
    curcount,
    "/",
    total
  })
  self.petCount:SetText(petText)
  self.listview:initData(self.listWidth, self.listHeight, 1, 1)
end

function PetNestView:UpdatePetBtnSelectState(cell, index)
  local lastcell = self.listview:cellAtIndex(self.define.LastSelectPetIndex - 1)
  if lastcell and self.define.LastSelectPetIndex ~= self.define.CurSelectPetIndex then
    local check = self:GetChild("CheckBkg", lastcell)
    check:Hide()
  end
  if cell then
    local check = self:GetChild("CheckBkg", cell)
    if index == self.define.CurSelectPetIndex then
      check:Show()
    else
      check:Hide()
    end
  end
end

function PetNestView:ShowCurPetInfo(data, preTrainData)
  preTrainData = preTrainData or {}
  if data and next(data) then
    local petDef = DefMgr:getPetDef(data.pet_id, data.pet_state, data.pet_quality)
    local monsterDef
    if petDef then
      monsterDef = MonsterCsv:get(petDef.MonsterID)
      if monsterDef then
        self.mode_Name:SetText(data.examine_state and data.examine_state == 1 and data.pet_name or monsterDef.Name)
      end
    end
    self:ShowCurPetBtnState(data.pet_server_id)
    getglobal("PetNestAttributesPlaneModeBtn"):Show()
    local qualityIndex = data.pet_quality + 1
    self.mode_Quality:SetTexUV(self.define.PetQuality[qualityIndex].uvName)
    self.mode_QualityText:SetText(self.define.PetQuality[qualityIndex].name)
    if data.pet_power then
      local normalColor = "#c3d4546"
      local txt = normalColor .. GetS(41650) .. data.pet_power .. "#n"
      if self:isCurTabPeiyang() and preTrainData.tag == 1 and preTrainData.parma_1 and preTrainData.parma_1 ~= 0 then
        local red = "#cEF2D2D("
        local green = "#c0AAA1A+("
        local color = preTrainData.parma_1 > 0 and green or red
        txt = txt .. color .. preTrainData.parma_1 .. ")#n"
      end
      txt = " " .. txt .. " "
      local width = self.mode_Score:GetTextExtentWidth(txt)
      self.mode_Score:SetWidth(width)
      self.mode_Score:resizeText(width, self.mode_Score:GetHeight())
      self.mode_Score:SetText(txt)
    end
    if monsterDef then
      self:DetachView()
      local actor = UIActorBodyManager:getMonsterBody(monsterDef.ID)
      if actor then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.mode_ModeView:attachActorBody(actor)
        else
          actor:attachUIModelView(self.mode_ModeView)
        end
        self.mode_ModeView:setRotateAngle(0)
        self.mode_ModeView:playActorAnim(100200, 0)
      end
    end
    if 0 < data.fatigue_state then
      self.mode_Exhausted:Show()
      self.mode_ExhaustedTimeIcon:Show()
      self.mode_ExhaustedArrow:Show()
      if self.exhaustedThread then
        threadpool:kick(self.exhaustedThread)
        self.exhaustedThread = nil
      end
      if not self.exhaustedThread then
        local function func()
          local curTime = AccountManager:getSvrTime()
          
          local endTime = data.fatigue_state + data.pet_riskcd
          local leftTime = endTime - curTime
          if leftTime <= 0 then
            self.mode_Exhausted:Hide()
            self.mode_ExhaustedTimeIcon:Hide()
            self.mode_ExhaustedArrow:Hide()
            return
          end
          leftTime = leftTime - 1
          local hour = math.floor(leftTime / 3600)
          local remain = leftTime - hour * 3600
          local minute = math.ceil(remain / 60)
          self.mode_Exhausted:SetText(GetS(41268, hour, minute))
        end
        
        self.exhaustedThread = threadpool:timer(data.pet_riskcd, 1, func, nil)
      end
    else
      self.mode_Exhausted:Hide()
      self.mode_ExhaustedTimeIcon:Hide()
      self.mode_ExhaustedArrow:Hide()
    end
    local expIndex = 0
    if data.pet_state == #self.define.PetGrowStage then
      expIndex = 1
    else
      expIndex = data.pet_exp >= data.GrowExp and 2 or 1
    end
    if expIndex == 2 then
      if self.define.PetNestTabs.curTabIndex == self.define.PetNestTabs.tabinfo[2].index then
        self.mode_ExpArrow:Show()
      end
      self.mode_ExpMask:SetTexUV(self.define.ExpUV[2])
      self.mode_ExpMask:SetSize(314, 34)
    else
      self.mode_ExpArrow:Hide()
      self.mode_ExpMask:SetTexUV(self.define.ExpUV[1])
      if data.GrowExp ~= 0 then
        local expWith = math.ceil(314 * data.pet_exp / data.GrowExp)
        self.mode_ExpMask:SetSize(expWith, 34)
      end
    end
    self.mode_Exp:SetText(table.concat({
      data.pet_exp,
      "/",
      data.GrowExp
    }))
    self.attributes_Growth:SetText(GetS(41347) .. self.define.PetGrowStage[data.pet_state].name)
    self:ShowPetAttributes(data)
    self:DealLoadMask(self.attributes_BearloadMask, self.attributes_BearloadAddMask, self.attributes_BearloadTxtAdd, data.pet_bear_load, preTrainData.parma_2, data.Maxbear_load)
    self:DealLoadMask(self.attributes_SpeedMask, self.attributes_SpeedAddMask, self.attributes_SpeedTxtAdd, data.pet_speed, preTrainData.parma_3, data.MaxSpeed)
    self:DealLoadMask(self.attributes_StaminaMask, self.attributes_StaminaAddMask, self.attributes_StaminaTxtAdd, data.pet_stamina, preTrainData.parma_4, data.MaxStamina)
    local isAttrMax = false
    if self.define.PetNestTabs.curTabIndex == 3 and data.pet_bear_load and data.pet_bear_load >= data.Maxbear_load and data.pet_speed >= data.MaxSpeed and data.pet_stamina >= data.MaxStamina then
      isAttrMax = true
    end
    self:ShowGroomAttrMax(isAttrMax)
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
    if petDef and monsterDef then
      self.descriptionText:SetText(monsterDef.Desc, 101, 116, 118)
    end
  end
end

function PetNestView:ShowEvolutionInfo(data)
  if data and next(data) then
    getglobal("PetNestTabBtn2"):Show()
    if data.pet_state < #self.define.PetGrowStage then
      self.evolutionInfo:Show()
      self.evolutionMaxLevel:Hide()
      self.evolutionNextGrowth:Show()
      local next_pet_state = data.pet_state + 1
      self.evolutionNextGrowth:SetText(GetS(41685, self.define.PetGrowStage[next_pet_state].name))
    else
      self.evolutionNextGrowth:Hide()
      self.evolutionInfo:Hide()
      self.evolutionMaxLevel:Show()
    end
    if data.GrowCostType == 0 then
      self.evolutionBtnName:SetPoint("center", "PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionBtn", "center", 0, 0)
      self.evolutionCoin:Hide()
      self.evolutionCoinIcon:Hide()
    else
      self.evolutionBtnName:SetPoint("center", "PetNestAttributesPlanePetInfoEvolutionEvolutionInfoEvolutionBtn", "center", 0, -12)
      self.evolutionCoin:Show()
      self.evolutionCoinIcon:Show()
      homelandFrameCostIconDeal(self.evolutionCoinIcon, data.GrowCostType)
      self.evolutionCoin:SetText(data.GrowCostNum)
    end
    local count = data.GrowItem and #data.GrowItem or 0
    for i = 1, self.define.EvolutionCount do
      if i <= count then
        if data.GrowItem[i].ID ~= 0 then
          self.evolutionItemBtn[i]:Show()
          SetItemIcon(self.evolutionItemIcon[i], data.GrowItem[i].ID)
          local hasCount = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.GrowItem[i].ID)
          local needCount = data.GrowItem[i].Num
          local text = ""
          if hasCount < needCount then
            text = "#cEF2D2D" .. hasCount .. "#n/" .. needCount
            self.evolutionItemIcon[i]:SetGray(true)
          else
            text = hasCount .. "/" .. needCount
            self.evolutionItemIcon[i]:SetGray(false)
          end
          self.evolutionItemCount[i]:SetText(text)
        else
          self.evolutionItemBtn[i]:Hide()
        end
      else
        self.evolutionItemBtn[i]:Hide()
      end
    end
  end
end

function PetNestView:ShowAttributesStrip(frame, curVal, MaxVal)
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

function PetNestView:ShowCharacteristicContent(isshow, skillid, isAttribute)
  if isshow then
    if isAttribute then
      local name, desc, parentName = "", "", ""
      if skillid == 1 then
        name = GetS(41679)
        desc = GetS(41636)
        parentName = "PetNestAttributesPlanePetInfoBearloadTips"
      elseif skillid == 2 then
        name = GetS(41276)
        desc = GetS(41637)
        parentName = "PetNestAttributesPlanePetInfoSpeedMaskTips"
      elseif skillid == 3 then
        name = GetS(41680)
        desc = GetS(41638)
        parentName = "PetNestAttributesPlanePetInfoStaminaMaskTips"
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

function PetNestView:GetCharacteristicTipsIsShown()
  return self.characteristicTips:IsShown()
end

function PetNestView:ShowCharacteristicTips(ishow)
  if ishow then
    self.characteristicTips:Show()
  else
    self.characteristicTips:Hide()
  end
end

function PetNestView:UpdateGroomAddMaterials(data)
  if data and next(data) then
    self.groom_BtnAdd:Hide()
    self.groom_BtnIcon:Show()
    local itemDef = ItemDefCsv:get(data.ID)
    if itemDef then
      self.groom_Name:SetText(itemDef.Name)
      local hasCount = GetInst("HomeLandDataManager"):GetBackpackItemTotalNum(data.ID)
      local needCount = data.Num
      local text = ""
      if hasCount < needCount then
        text = "#cEF2D2D" .. hasCount .. "#n/" .. needCount
      else
        text = hasCount .. "/" .. needCount
      end
      self.groom_Count:SetText(text)
    end
    SetItemIcon(self.groom_BtnIcon, data.ID)
  else
    self.groom_BtnAdd:Show()
    self.groom_BtnIcon:Hide()
    self.groom_Count:SetText("")
    self.groom_Name:SetText("")
  end
end

function PetNestView:DetachView()
  local actor = self.mode_ModeView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.mode_ModeView:detachActorBody(actor)
    else
      actor:detachUIModelView(self.mode_ModeView)
    end
  end
end

function PetNestView:GetModelView()
  return self.mode_ModeView
end

function PetNestView:ShowPetAttributes(data, preTrainData)
  preTrainData = preTrainData or {}
  if data and next(data) then
    if self.define.PetNestTabs.curTabIndex == 2 and data.pet_state < #self.define.PetGrowStage then
      local next_pet_state = data.pet_state + 1
      local growthText = GetS(41347) .. self.define.PetGrowStage[data.pet_state].name .. "#cFA7A0F > " .. self.define.PetGrowStage[next_pet_state].name
      self.attributes_Growth:SetText(growthText)
      local BearloadText = math.min(data.pet_bear_load, data.Maxbear_load) .. "/(" .. data.Maxbear_load .. "#cFA7A0F > " .. data.Next_Maxbear_load .. "#n)"
      self.attributes_Bearload:SetText(BearloadText)
      local SpeedText = math.min(data.pet_speed, data.MaxSpeed) .. "/(" .. data.MaxSpeed .. "#cFA7A0F > " .. data.Next_MaxSpeed .. "#n)"
      self.attributes_Speed:SetText(SpeedText)
      local StaminaText = math.min(data.pet_stamina, data.MaxStamina) .. "/(" .. data.MaxStamina .. "#cFA7A0F > " .. data.Next_MaxStamina .. "#n)"
      self.attributes_Stamina:SetText(StaminaText)
    else
      local growthText = GetS(41347) .. self.define.PetGrowStage[data.pet_state].name
      self.attributes_Growth:SetText(growthText)
      local BearloadText = math.min(data.pet_bear_load, data.Maxbear_load) .. "/" .. data.Maxbear_load
      self.attributes_Bearload:SetText(BearloadText)
      local SpeedText = math.min(data.pet_speed, data.MaxSpeed) .. "/" .. data.MaxSpeed
      self.attributes_Speed:SetText(SpeedText)
      local StaminaText = math.min(data.pet_stamina, data.MaxStamina) .. "/" .. data.MaxStamina
      self.attributes_Stamina:SetText(StaminaText)
    end
    local isNotCurTab2 = self.define.PetNestTabs.curTabIndex ~= 2
    my_global.interface:setUiVisible(self.attributes_GrowthExtra, isNotCurTab2 and data.pet_state ~= 5)
    my_global.interface:setUiVisible(self.attributes_Growth, isNotCurTab2)
  end
end

function PetNestView:GetStateByServerId(pet_server_id)
  local pet_state = 0
  local exploreData = GetInst("HomeLandDataManager"):GetExploreMapDataByServerid(pet_server_id)
  local curPetData
  if self.define.isClientOpenHost then
    curPetData = GetInst("HomeLandDataManager"):GetFriendPetDataByServerID(pet_server_id)
  else
    curPetData = GetInst("HomeLandDataManager"):GetPetDataByServerID(pet_server_id)
  end
  if exploreData then
    local curTime = AccountManager:getSvrTime()
    local leftTime = exploreData.explore_time + exploreData.total_explore_time - curTime
    if leftTime <= 0 then
      pet_state = 2
    else
      pet_state = 1
    end
  elseif not curPetData or curPetData.pet_play_state == 2 then
    pet_state = 0
  else
    pet_state = curPetData.pet_play_state
  end
  return pet_state
end

function PetNestView:UpdatePetState(cell, pet_server_id)
  local pet_state = self:GetStateByServerId(pet_server_id)
  if cell and pet_state then
    local cellstate = self:GetChild("State", cell)
    local cellstateBg = self:GetChild("StateBg", cell)
    if pet_state == 0 then
      cellstateBg:Hide()
      cellstate:Hide()
    else
      cellstateBg:Show()
      cellstate:Show()
      cellstateBg:SetTexUV(self.define.PetState[pet_state].uvName)
      cellstate:SetText(self.define.PetState[pet_state].name)
    end
  end
end

function PetNestView:UpdateCurPetExamineState(examine_state)
  if examine_state == 2 then
    self.mode_ExamineStr:Show()
    self.mode_ExamineStrBth:Show()
    self.mode_ExamineStr:SetText(GetS(41617))
    self.mode_ExamineStr:SetTextColor(239, 45, 45)
    self.mode_ExamineStr:SetFontType("BlackFontUnderline20")
    self.mode_Score:SetPoint("top", "PetNestAttributesPlaneModeName", "bottom", 0, 45)
  elseif examine_state == 3 then
    self.mode_ExamineStr:Show()
    self.mode_ExamineStrBth:Show()
    self.mode_ExamineStr:SetText(GetS(20669))
    self.mode_ExamineStr:SetTextColor(10, 170, 26)
    self.mode_ExamineStr:SetFontType("BlackFont20")
    self.mode_Score:SetPoint("top", "PetNestAttributesPlaneModeName", "bottom", 0, 45)
  else
    self.mode_ExamineStr:Hide()
    self.mode_ExamineStrBth:Hide()
    self.mode_ExamineStr:SetFontType("BlackFont20")
    self.mode_Score:SetPoint("top", "PetNestAttributesPlaneModeName", "bottom", 0, 20)
  end
end

function PetNestView:ShowGroomInfo(data)
  if data and next(data) then
    getglobal("PetNestTabBtn3"):Show()
    self:updateGroomIcon(data, self.groomGroomBtn, self.groomBtnName, self.groomCoin, self.groomCoinIcon)
    self:updateGroomIcon(data, self.groomPreGroomBtn, self.groomPreGroomBtnName, self.groomPreGroomBtnCoin, self.groomPreGroomBtnCoinIcon)
  end
end

function PetNestView:updateGroomIcon(data, btn, btnName, btnCoin, btnCoinIcon)
  if data and next(data) then
    if data.ResetCostType == 0 then
      btnName:SetPoint("center", btn:GetName(), "center", 0, 0)
      btnCoin:Hide()
      btnCoinIcon:Hide()
    else
      btnName:SetPoint("center", btn:GetName(), "center", 0, -12)
      btnCoin:Show()
      btnCoinIcon:Show()
      homelandFrameCostIconDeal(btnCoinIcon, data.ResetCostType)
      btnCoin:SetText(data.ResetCostNum)
    end
  end
end

function PetNestView:ShowCurPetBtnState(pet_server_id)
  local pet_state = self:GetStateByServerId(pet_server_id)
  if tonumber(pet_state) == 0 then
    self.summonBtn:Show()
    self.checkExploreBtn:Hide()
    self.cancelSummonBtn:Hide()
    self.exploreBackBtn:Hide()
    self.descriptionTips:SetText(GetS(41657), 111, 145, 150)
  elseif tonumber(pet_state) == 1 then
    self.checkExploreBtn:Show()
    self.cancelSummonBtn:Hide()
    self.summonBtn:Hide()
    self.exploreBackBtn:Hide()
  elseif tonumber(pet_state) == 2 then
    self.exploreBackBtn:Show()
    self.checkExploreBtn:Hide()
    self.cancelSummonBtn:Hide()
    self.summonBtn:Hide()
    self.descriptionTips:SetText(GetS(41660), 111, 145, 150)
  elseif tonumber(pet_state) == 3 then
    self.cancelSummonBtn:Show()
    self.exploreBackBtn:Hide()
    self.checkExploreBtn:Hide()
    self.summonBtn:Hide()
    self.descriptionTips:SetText(GetS(41657), 111, 145, 150)
  end
end

function PetNestView:hideInClientView()
  local tab = self.define.PetNestTabs.tabinfo
  for i = 1, #tab do
    local TabBtn = getglobal("PetNestTabBtn" .. i)
    if i == 1 then
      TabBtn:Show()
    else
      TabBtn:Hide()
    end
  end
  self.attributes_ReleaseBtn:Hide()
  getglobal("PetNestAttributesPlaneModeBtn"):Hide()
  self.summonBtn:Hide()
  self.cancelSummonBtn:Hide()
  self.checkExploreBtn:Hide()
  self.exploreBackBtn:Hide()
  self.descriptionTips:Hide()
  self.mode_ExamineStr:Hide()
  self.mode_ExamineStrBth:Hide()
  self.mode_ExamineStr:SetFontType("BlackFont20")
  self.mode_Score:SetPoint("top", "PetNestAttributesPlaneModeName", "bottom", 0, 20)
end

function PetNestView:ShowExp(bShow)
  local list = {
    self.mode_Exp,
    self.mode_ExpBg,
    self.mode_ExpMask,
    self.mode_ExpArrow,
    self.mode_ExpText
  }
  for _, ui in pairs(list) do
    my_global.interface:setUiVisible(ui, bShow)
  end
end

function PetNestView:DealLoadMask(normalMask, addMask, addTxt, normalValue, addValue, maxValue)
  addMask:Hide()
  addTxt:Hide()
  if self.define.PetNestTabs.curTabIndex ~= 3 then
    addValue = 0
  end
  if self:isCurTabPeiyang() and addValue and addValue ~= 0 then
    addMask:Show()
    addTxt:Show()
    local isLess0 = addValue < 0
    addTxt:SetText("(" .. (isLess0 and "-" or "+") .. math.abs(addValue) .. ")")
    addMask:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
    addMask:SetTexUV(isLess0 and "img_board_load_red.png" or "img_board_load_green.png")
    if isLess0 then
      addTxt:SetTextColor(239, 45, 45)
      self:ShowAttributesStrip(addMask, normalValue, maxValue)
      normalValue = normalValue + addValue
    else
      addTxt:SetTextColor(10, 170, 26)
      self:ShowAttributesStrip(addMask, math.min(normalValue + addValue, maxValue), maxValue)
    end
  end
  self:ShowAttributesStrip(normalMask, normalValue, maxValue)
end

function PetNestView:isCurTabPeiyang()
  return self.define.PetNestTabs.curTabIndex == 3
end

function PetNestView:updatePetTrainSuccess(curPetData, destPetData)
  if not curPetData then
    self.PetTrainSuccess.root:Hide()
    return
  end
  self.PetTrainSuccess.root:Show()
  
  local function paramSetText(ui, value1, value2)
    ui.Value1:SetText(tostring(value1))
    ui.Value2:SetText(tostring(value2))
    if value1 <= value2 then
      ui.Value2:SetTextColor(10, 170, 26)
    else
      ui.Value2:SetTextColor(239, 45, 45)
    end
  end
  
  paramSetText(self.PetTrainSuccess.Param1, curPetData.pet_bear_load, destPetData.pet_bear_load)
  paramSetText(self.PetTrainSuccess.Param2, curPetData.pet_speed, destPetData.pet_speed)
  paramSetText(self.PetTrainSuccess.Param3, curPetData.pet_stamina, destPetData.pet_stamina)
  paramSetText(self.PetTrainSuccess.Param4, curPetData.pet_power, destPetData.pet_power)
end

function PetNestView:ShowGroomAttrMax(isMax)
  self.groomMaxTips:Hide()
  self.groom_AddMaterialBtn:Show()
  if isMax then
    self.groom_AddMaterialBtn:Hide()
    self.groom_BtnIcon:Hide()
    self.groom_BtnAdd:Hide()
    self.groomPreGroomBtn:Hide()
    self.groomSaveGroomBtn:Hide()
    self.groomGroomBtn:Hide()
    self.groomTrainTips:Hide()
    self.groomTrainTips2:Hide()
    self.groomMaxTips:Show()
  end
end
