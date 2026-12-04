local ModsLibFeatureEditView = Class("ModsLibFeatureEditView", ClassList.UIBaseView)

function ModsLibFeatureEditView:Create(param)
  return ClassList.ModsLibFeatureEditView.new(param)
end

function ModsLibFeatureEditView:Init()
  self.MaxComponentNum = 6
  self.MaxOneFeatureNum = 10
  self.BasePercent = 100000
  self.listheight = getglobal("ModsLibFeatureEditRightPanel"):GetHeight()
  self.listplane = getglobal("ModsLibFeatureEditRightPanelPlane")
end

function ModsLibFeatureEditView:SetTitle(titleId)
  getglobal("ModsLibFeatureEditTitleFrameName"):SetText(GetS(titleId))
end

function ModsLibFeatureEditView:SetDealMsg(isDeal)
end

function ModsLibFeatureEditView:UpdateByParam()
  local feature_item_data = CurEditFeatureItemData
  local feature_item_uidata = GetFeatureTable()[feature_item_data.name]
  local ui_frame_icon = getglobal("ModsLibFeatureEditLeftPanelIcon")
  local ui_frame_title = getglobal("ModsLibFeatureEditLeftPanelFeatureTitle")
  local ui_frame_desc = getglobal("ModsLibFeatureEditLeftPanelFeatureDesc")
  local ui_emptyFrame = getglobal("ModsLibFeatureEditRightPanelEmptyFrame")
  ui_emptyFrame:Hide()
  local ui_title = getglobal("ModsLibFeatureEditTitleFrameName")
  if CurEditorClass == "actor" then
    ui_frame_icon:SetTexture("ui/aiicons/" .. feature_item_uidata.Icon .. ".png", true)
    ui_title:SetText(GetS(6302))
    if OpenAiTable.Init then
      OpenAiTable:Init()
    end
  elseif CurEditorClass == "item" and CurrentEditDef.Type ~= ITEM_TYPE_EQUIP then
    ui_frame_icon:SetTexture("ui/itemskillicons/" .. feature_item_uidata.Icon .. ".png", true)
    ui_title:SetText(GetS(8501))
  elseif CurEditorClass == "status" or CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    local def = GetInst("ModsLibDataManager"):GetStatusEffectConf(feature_item_data.data.CopyID)
    if def then
      ui_frame_icon:SetTexture("ui/bufficons/" .. def.IconName .. ".png", true)
    end
    ui_title:SetText(GetS(25451))
    ui_frame_title:SetText(def.Name)
    local descstr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(def, feature_item_data.data.uilist)
    ui_frame_desc:SetText(descstr)
    self:BuildComponentList(feature_item_data.data.uilist)
    return
  end
  if CurEditorClass ~= "status" then
    ui_frame_title:SetText(GetS(feature_item_uidata.NameStringId))
    ui_frame_desc:SetText(feature_item_uidata.GetFormatDesc(feature_item_uidata.DescStringId, feature_item_data))
  end
  local height = 0
  local t_Index = {
    lineIndex = 0,
    sliderIndex = 0,
    selectionIndex = 0,
    optionIndex = 0,
    switch = 0
  }
  for i = 1, #feature_item_uidata.Parameters do
    local ui_frame
    local param_uidata = feature_item_uidata.Parameters[i]
    local param_val = feature_item_data[param_uidata.Name]
    if param_val == nil then
      param_val = param_uidata.Default
    end
    if param_uidata.Type == "selector" then
      if param_uidata.CanShow == nil or param_uidata.CanShow(feature_item_data) then
        t_Index.selectionIndex = t_Index.selectionIndex + 1
        ui_frame = getglobal("ModsLibFeatureEditRightPanelSelection" .. t_Index.selectionIndex)
        local name = getglobal("ModsLibFeatureEditRightPanelSelection" .. t_Index.selectionIndex .. "Name")
        name:SetText(GetS(param_uidata.NameStringId))
        local btn = getglobal("ModsLibFeatureEditRightPanelSelection" .. t_Index.selectionIndex .. "Btn")
        btn:Show()
        local icon = getglobal(btn:GetName() .. "Icon")
        icon:Show()
        if param_uidata.SelectClass == "monster" then
          local monDef = ModEditorMgr:getMonsterDefById(param_val) or MonsterCsv:get(param_val)
          if monDef and monDef.Icon and monDef.Icon ~= "" and string.sub(monDef.Icon, 1, 1) == "a" then
            local id = string.sub(monDef.Icon, 2, #monDef.Icon)
            if id then
              local avatarDef = ModMgr:tryGetMonsterDef(tonumber(id))
              local args = FrameStack.cur()
              if args.isMapMod then
                AvatarSetIconByID(avatarDef, icon)
              else
                AvatarSetIconByIDEx(monDef.Icon, icon)
              end
            end
          elseif monDef then
            icon:SetTexture("ui/roleicons/" .. monDef.Icon .. ".png", true)
            if monDef.ModelType == MONSTER_CUSTOM_MODEL then
              SetModelIcon(icon, monDef.Model, ACTOR_MODEL)
            elseif monDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
              SetModelIcon(icon, monDef.Model, FULLY_ACTOR_MODEL)
            elseif monDef.ModelType == MONSTER_IMPORT_MODEL then
              SetModelIcon(icon, monDef.Model, IMPORT_ACTOR_MODEL)
            end
          end
        elseif param_uidata.SelectClass == "block" or param_uidata.SelectClass == "ai_targetblock" or param_uidata.SelectClass == "ai_useitem" then
          SetItemIcon(icon, param_val, nil, param_uidata.Default)
        elseif param_uidata.SelectClass == "food" then
          SetItemIcon(icon, param_val, nil, param_uidata.Default)
        elseif param_uidata.SelectClass == "projectile" then
          SetItemIcon(icon, param_val, nil, param_uidata.Default)
        elseif param_uidata.SelectClass == "buff" then
          if SingleEditorFrame_Switch_New then
            local buffDef
            if 10000000 <= param_val then
              buffDef = ModEditorMgr:getStatusDefById(param_val)
            else
              buffDef = DefMgr:getStatusDef(param_val)
            end
            buffDef = buffDef or DefMgr:getStatusDef(param_uidata.Default)
            if buffDef and buffDef.Status and buffDef.Status.IconID then
              local define = GetInst("ModsLibSelectorMgr").define
              local configNode = define.SelectorCfg[define.SelectorType.StateIcon]
              local iconDef = DefMgr:getIconLibDef(buffDef.Status.IconID)
              if iconDef and iconDef.Type then
                icon:SetTexture("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png", true)
              end
            else
              icon:Hide()
            end
          else
            local buffDef = DefMgr:getBuffDef(param_val)
            if buffDef then
              icon:Show()
              icon:SetTexture("ui/bufficons/" .. buffDef.IconName .. ".png", true)
            end
          end
        elseif param_uidata.SelectClass == "container" or param_uidata.SelectClass == "ai_dropitem" then
          SetItemIcon(icon, param_val, nil, param_uidata.Default)
        elseif param_uidata.SelectClass == "craft" then
          local craftDef = ModEditorMgr:getCraftingDefById(param_val)
          craftDef = craftDef or DefMgr:getCraftingDef(param_val)
          if craftDef then
            SetItemIcon(icon, craftDef.ResultID, nil, param_uidata.Default)
          end
        end
      end
    elseif param_uidata.Type == "Line" then
      if param_uidata.CanShow == nil or param_uidata.CanShow(feature_item_data) then
        t_Index.lineIndex = t_Index.lineIndex + 1
        ui_frame = getglobal("ModsLibFeatureEditRightPanelLine" .. t_Index.lineIndex)
        if param_uidata.Title_StringID then
          Log("title_string id=" .. param_uidata.Title_StringID)
          getglobal("ModsLibFeatureEditRightPanelLine" .. t_Index.lineIndex .. "Title"):SetText(GetS(param_uidata.Title_StringID))
        else
          Log("title_stirng id= nil")
          getglobal("ModsLibFeatureEditRightPanelLine" .. t_Index.lineIndex .. "LineZheZhao"):Hide()
          getglobal("ModsLibFeatureEditRightPanelLine" .. t_Index.lineIndex .. "Title"):Hide()
        end
      end
    elseif param_uidata.Type == "option" then
      if param_uidata.CanShow == nil or param_uidata.CanShow(feature_item_data) then
        t_Index.optionIndex = t_Index.optionIndex + 1
        ui_frame = getglobal("ModsLibFeatureEditRightPanelOption" .. t_Index.optionIndex)
        local name = getglobal("ModsLibFeatureEditRightPanelOption" .. t_Index.optionIndex .. "Name")
        name:SetText(GetS(param_uidata.NameStringId))
        local option = param_uidata.GetOption(param_val, param_uidata.Options)
        if option then
          local btnName = getglobal("ModsLibFeatureEditRightPanelOption" .. t_Index.optionIndex .. "BtnName")
          btnName:SetText(GetS(option.Name_StringID))
          if option.Color then
            btnName:SetTextColor(55, 54, 41)
          else
            btnName:SetTextColor(55, 54, 41)
          end
        end
        if param_uidata.Func then
          local type
          if option.Val then
            type = "add"
          else
            type = "remove"
          end
          param_uidata.Func(type)
        end
      end
    elseif param_uidata.Type == "slider" and (param_uidata.CanShow == nil or param_uidata.CanShow(feature_item_data)) then
      t_Index.sliderIndex = t_Index.sliderIndex + 1
      ui_frame = getglobal("ModsLibFeatureEditRightPanelSlider" .. t_Index.sliderIndex)
      local name = getglobal("ModsLibFeatureEditRightPanelSlider" .. t_Index.sliderIndex .. "Name")
      local desc = getglobal("ModsLibFeatureEditRightPanelSlider" .. t_Index.sliderIndex .. "Desc")
      local bar = getglobal("ModsLibFeatureEditRightPanelSlider" .. t_Index.sliderIndex .. "Bar")
      local ui_val = param_uidata.GetUiData(param_val)
      bar:SetMinValue(param_uidata.Min)
      bar:SetMaxValue(param_uidata.Max)
      bar:SetValueStep(param_uidata.Step)
      bar:SetValue(ui_val)
      name:SetText(GetS(param_uidata.NameStringId))
      desc:SetText(param_uidata.GetDesc(ui_val))
    end
    if ui_frame then
      ui_frame:SetClientID(i)
      ui_frame:SetPoint("top", "ModsLibFeatureEditRightPanelPlane", "top", 0, height)
      height = height + ui_frame:GetHeight() + 20
    end
  end
  for i = 1, MaxFeatureAiParamNum do
    for k, v in pairs(t_Index) do
      local uiFrame
      if k == "sliderIndex" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSlider" .. i)
      elseif k == "selectionIndex" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSelection" .. i)
      elseif k == "lineIndex" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelLine" .. i)
      elseif k == "optionIndex" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelOption" .. i)
      elseif k == "switch" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSwitch" .. i)
      end
      if i <= v then
        uiFrame:Show()
      else
        uiFrame:Hide()
      end
    end
  end
  if height < 250 then
    height = 250
  end
  getglobal("ModsLibFeatureEditRightPanelPlane"):SetHeight(height)
end

function ModsLibFeatureEditView:SetPanelOffset()
  getglobal("ModsLibFeatureEditRightPanel"):setCurOffsetY(0)
end

function ModsLibFeatureEditView:OpenOptionView(options, title, desc)
  if not options then
    return
  end
  for i = 1, self.define.maxOptionNum do
    local op = getglobal("ModsLibFeatureEditOptionViewOptionBoxBtn" .. i)
    op:SetPoint("top", "ModsLibFeatureEditOptionViewOptionBoxPlane", "top", 0, (i - 1) * 69)
  end
  getglobal("ModsLibFeatureEditOptionViewOptionBox"):resetOffsetPos()
  getglobal("ModsLibFeatureEditOptionViewTitle"):SetText(title)
  if desc == "" then
    getglobal("ModsLibFeatureEditOptionViewDesc"):Hide()
  else
    getglobal("ModsLibFeatureEditOptionViewDesc"):SetText(desc, 101, 116, 118)
    getglobal("ModsLibFeatureEditOptionViewDesc"):Show()
  end
  local num = #options
  for i = 1, self.define.maxOptionNum do
    local optionBtn = getglobal("ModsLibFeatureEditOptionViewOptionBoxBtn" .. i)
    if i <= num then
      optionBtn:Show()
      local name = getglobal("ModsLibFeatureEditOptionViewOptionBoxBtn" .. i .. "Name")
      if options[i].EnumName then
        name:SetText(options[i].EnumName)
      else
        name:SetText(GetS(options[i].Name_StringID))
      end
      if options[i].Color then
        name:SetTextColor(55, 54, 41)
      else
        name:SetTextColor(55, 54, 41)
      end
    else
      optionBtn:Hide()
    end
  end
  local height = num * 69
  if height < 350 then
    height = 350
  end
  getglobal("ModsLibFeatureEditOptionViewOptionBoxPlane"):SetHeight(height)
  getglobal("ModsLibFeatureEditOptionView"):Show()
end

function ModsLibFeatureEditView:CloseOptionView()
  getglobal("ModsLibFeatureEditOptionView"):Hide()
end

function ModsLibFeatureEditView:BuildComponentList(componentlist)
  self:ClearComponentList()
  local count, h, height = math.min(#componentlist, self.MaxComponentNum), 12, 5
  local componentType, curIdx, item = 6
  local t_idx = {
    [1] = 1,
    [2] = 1,
    [3] = 1,
    [4] = 1,
    [5] = 1,
    [6] = 1
  }
  local EmptyFrame = getglobal("ModsLibFeatureEditRightPanelEmptyFrame")
  if 1 < count then
    EmptyFrame:Hide()
  else
    local EmptyFrameTip = getglobal("ModsLibFeatureEditRightPanelEmptyFrameTip")
    EmptyFrameTip:SetText(GetS(25454))
    EmptyFrame:Show()
  end
  for i = 1, count do
    componentType = math.modf(componentlist[i].Type / self.BasePercent)
    if 1 <= componentType and componentType <= #t_idx then
      curIdx = t_idx[componentType]
      if self.define.ComponentType.Line == componentType then
        item = getglobal("ModsLibFeatureEditRightPanelLine" .. curIdx)
      elseif self.define.ComponentType.Option == componentType then
        item = getglobal("ModsLibFeatureEditRightPanelOption" .. curIdx)
      elseif self.define.ComponentType.Slider == componentType then
        item = getglobal("ModsLibFeatureEditRightPanelSlider" .. curIdx)
      elseif self.define.ComponentType.Switch == componentType then
        item = getglobal("ModsLibFeatureEditRightPanelSwitch" .. curIdx)
      elseif self.define.ComponentType.Selection == componentType then
        item = getglobal("ModsLibFeatureEditRightPanelSelection" .. curIdx)
      end
      self:UpdateComponentInfo(componentType, item, componentlist[i])
      item:SetClientID(i)
      item:SetPoint("top", "ModsLibFeatureEditRightPanelPlane", "top", 0, height)
      item:Show()
      t_idx[componentType] = curIdx + 1
      height = height + item:GetHeight() + (count > i and h or 0)
    end
  end
  self.listplane:SetHeight(math.max(self.listheight, height))
end

function ModsLibFeatureEditView:ClearComponentList()
  local uiFrame
  for i = 1, self.MaxOneFeatureNum do
    for k, v in pairs(self.define.ComponentType) do
      if k == "Line" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelLine" .. i)
      elseif k == "Option" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelOption" .. i)
      elseif k == "Slider" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSlider" .. i)
      elseif k == "Switch" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSwitch" .. i)
      elseif k == "Selection" then
        uiFrame = getglobal("ModsLibFeatureEditRightPanelSelection" .. i)
      end
      uiFrame:Hide()
    end
  end
end

function ModsLibFeatureEditView:UpdateComponentInfo(componentType, item, data)
  if not item or not data then
    return
  end
  local name, namelab = item:GetName()
  if self.define.ComponentType.Line == componentType then
    namelab = getglobal(name .. "Title")
    if data.StringId then
      namelab:SetText(GetS(data.StringId))
      namelab:Show()
    else
      getglobal(name .. "LineZheZhao"):Hide()
      namelab:Hide()
    end
  elseif self.define.ComponentType.Option == componentType then
    namelab = getglobal(name .. "Name")
    namelab:SetText(GetS(data.StringId))
    local enumcf = GetInst("ModsLibDataManager"):GetStatusEffectEnumConf(data.CurValue)
    if enumcf then
      local btnName = getglobal(name .. "BtnName")
      btnName:SetText(enumcf.EnumName or "")
      data.options = GetInst("ModsLibDataManager"):GetStatusEffectEnumConfList(enumcf.Type)
    end
  elseif self.define.ComponentType.Slider == componentType then
    namelab = getglobal(name .. "Name")
    namelab:SetText(GetS(data.StringId))
    local slidercf = GetInst("ModsLibDataManager"):GetStatusEffectSliderConf(data.Type)
    if slidercf then
      local desclab = getglobal(name .. "Desc")
      desclab:SetText(data.CurValue)
      if slidercf.NumericalType == 3 then
        desclab:SetText(tonumber(data.CurValue) and tonumber(data.CurValue) * 0.1 or data.CurValue)
      end
      data.min = slidercf.Min
      data.max = slidercf.Max
      data.step = slidercf.Step
      data.step = Decimalround(data.step, 1)
      local slider = getglobal(name .. "Bar")
      slider:SetMinValue(slidercf.Min)
      slider:SetMaxValue(slidercf.Max)
      slider:SetValueStep(data.step)
      local curValue = slider:GetValue()
      curValue = Decimalround(curValue, 1)
      if curValue == data.CurValue then
        local ratio = (curValue - slider:GetMinValue()) / (slider:GetMaxValue() - slider:GetMinValue())
        if 1 < ratio then
          ratio = 1
        end
        if ratio < 0 then
          ratio = 0
        end
        local pro = self:GetChild("Pro", slider)
        local width = math.floor(305 * ratio)
        pro:ChangeTexUVWidth(width)
        pro:SetWidth(width)
      end
      slider:SetValue(data.CurValue)
    end
  elseif self.define.ComponentType.Switch == componentType then
    namelab = getglobal(name .. "Name")
    namelab:SetText(GetS(data.StringId))
    local switchBtn = name .. "Btn"
    local state = data.CurValue == 0 and 0 or 1
    SetSwitchBtnState(switchBtn, state)
  elseif self.define.ComponentType.Selection == componentType then
    namelab = getglobal(name .. "Name")
    namelab:SetText(GetS(data.StringId))
    local icon = getglobal(name .. "BtnIcon")
    if icon then
      if data.Type == 400001 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(2, icon, data.CurValue)
      elseif data.Type == 400002 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(7, icon, data.CurValue)
      elseif data.Type == 400003 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(3, icon, data.CurValue)
      elseif data.Type == 400004 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(19, icon, data.CurValue)
      elseif data.Type == 400007 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(20, icon, data.CurValue)
      elseif data.Type == 400008 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(21, icon, data.CurValue)
      elseif data.Type == 400009 then
        GetInst("ModsLibSelectorMgr"):PublicSetCellIcon(1, icon, data.CurValue)
      end
      icon:SetSize(84, 84)
    end
    local delBtn = getglobal(name .. "BtnDel")
    local addIcon = getglobal(name .. "BtnAddIcon")
    if data.Type and data.Type ~= 400004 and data.Type ~= 400007 and data.Type ~= 400008 and data.Type ~= 400009 then
      delBtn:Hide()
      addIcon:Hide()
    elseif data.CurValue then
      delBtn:Show()
      addIcon:Hide()
      icon:Show()
    else
      delBtn:Hide()
      addIcon:Show()
      icon:Hide()
    end
  end
end
