local FeatureEditFrameView = ClassEx("FeatureEditFrameView", ClassList.UIBaseView)

function FeatureEditFrameView:Create(param)
  return ClassList.FeatureEditFrameView.new(param)
end

function FeatureEditFrameView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2500)
  self.MaxComponentNum = 6
  self.MaxOneFeatureNum = 10
  self.BasePercent = 100000
end

function FeatureEditFrameView:SetTitle(titleId)
  self.widgets.title:setText(GetS(titleId))
end

function FeatureEditFrameView:SetDealMsg(isDeal)
end

function FeatureEditFrameView:InitUI(model)
  self.model = model
end

function FeatureEditFrameView:UpdateByParam()
  local feature_item_data = CurEditFeatureItemData
  local feature_item_uidata = GetFeatureTable()[feature_item_data.name]
  local ui_frame_icon = self.widgets.infoIcon
  local ui_frame_title = self.widgets.infoName
  local ui_frame_desc = self.widgets.infoDesc
  self.widgets.emptyFrame:setVisible(false)
  local ui_title = self.widgets.title
  if CurEditorClass == "actor" then
    ui_frame_icon:setIcon("ui/aiicons/" .. feature_item_uidata.Icon .. ".png")
    ui_title:setText(GetS(6302))
    if OpenAiTable.Init then
      OpenAiTable:Init()
    end
  elseif CurEditorClass == "item" and CurrentEditDef.Type ~= ITEM_TYPE_EQUIP then
    ui_frame_icon:setIcon("ui/itemskillicons/" .. feature_item_uidata.Icon .. ".png")
    ui_title:setText(GetS(8501))
  elseif CurEditorClass == "status" or CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    local def = GetInst("ModsLibDataManager"):GetStatusEffectConf(feature_item_data.data.CopyID)
    if def then
      ui_frame_icon:setIcon("ui/bufficons/" .. def.IconName .. ".png")
    end
    ui_title:setText(GetS(25451))
    ui_frame_title:setText(def.Name)
    local descstr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(def, feature_item_data.data.uilist)
    ui_frame_desc:setText(GenerateUBBStr(descstr))
    self:BuildComponentList(feature_item_data.data.uilist)
    return
  end
  if CurEditorClass ~= "status" then
    ui_frame_title:setText(GetS(feature_item_uidata.NameStringId))
    local descStr = feature_item_uidata.GetFormatDesc(feature_item_uidata.DescStringId, feature_item_data)
    ui_frame_desc:setText(GenerateUBBStr(descStr))
  end
  local parametersData = {}
  local pIndex = 0
  local specialEffect = false
  local specialEffect_paramVal
  for i = 1, #feature_item_uidata.Parameters do
    local param_uidata = feature_item_uidata.Parameters[i]
    local param_val = feature_item_data[param_uidata.Name]
    if param_val == nil then
      param_val = param_uidata.Default
    end
    parametersData[i] = param_uidata
    parametersData[i].compType = 0
    parametersData[i].isHide = false
    if param_uidata.CanShow ~= nil and not param_uidata.CanShow(feature_item_data) then
      param_uidata.isHide = true
    end
    if param_uidata.Type == "selector" then
      parametersData[i].compType = self.define.ComponentType.Selection
      parametersData[i].param_val = param_val
      parametersData[i].StringId = param_uidata.NameStringId
      if param_uidata.SelectClass and param_uidata.SelectClass == "specialEffect" then
        specialEffect = true
        specialEffect_paramVal = param_val
      end
      parametersData[i].setIcon = function(icon, data)
        if data.SelectClass == "monster" then
          local monDef = ModEditorMgr:getMonsterDefById(data.param_val) or MonsterCsv:get(data.param_val)
          if monDef and monDef.Icon and monDef.Icon ~= "" and string.sub(monDef.Icon, 1, 1) == "a" then
            local id = string.sub(monDef.Icon, 2, #monDef.Icon)
            if id then
              local avatarDef = ModMgr:tryGetMonsterDef(tonumber(id))
              local args = FrameStack.cur()
              if args.isMapMod then
                MiniuiAvatarSetIconByID(avatarDef, icon)
              else
                MiniuiAvatarSetIconByIDEx(monDef.Icon, icon)
              end
            end
          elseif monDef then
            icon:setIcon("ui/roleicons/" .. monDef.Icon .. ".png")
            if monDef.ModelType == MONSTER_CUSTOM_MODEL then
              MiniuiSetModelIcon(icon, monDef.Model, ACTOR_MODEL)
            elseif monDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
              MiniuiSetModelIcon(icon, monDef.Model, FULLY_ACTOR_MODEL)
            elseif monDef.ModelType == MONSTER_IMPORT_MODEL then
              MiniuiSetModelIcon(icon, monDef.Model, IMPORT_ACTOR_MODEL)
            end
          end
        elseif data.SelectClass == "block" or data.SelectClass == "ai_targetblock" or data.SelectClass == "ai_useitem" then
          MiniuiSetItemIcon(data.param_val, icon)
        elseif data.SelectClass == "food" then
          MiniuiSetItemIcon(data.param_val, icon)
        elseif data.SelectClass == "projectile" then
          MiniuiSetItemIcon(data.param_val, icon)
        elseif data.SelectClass == "buff" then
          if SingleEditorFrame_Switch_New then
            local buffDef
            if data.param_val >= 10000000 then
              buffDef = ModEditorMgr:getStatusDefById(data.param_val)
            else
              buffDef = DefMgr:getStatusDef(data.param_val)
            end
            buffDef = buffDef or DefMgr:getStatusDef(data.Default)
            if buffDef and buffDef.Status and buffDef.Status.IconID then
              local define = GetInst("ModsLibSelectorMgr").define
              local configNode = define.SelectorCfg[define.SelectorType.StateIcon]
              local iconDef = DefMgr:getIconLibDef(buffDef.Status.IconID)
              if iconDef and iconDef.Type then
                icon:setIcon("ui/" .. configNode.filePath[iconDef.Type] .. "/" .. iconDef.IconName .. ".png")
              end
            else
              icon:setVisible(false)
            end
          else
            local buffDef = DefMgr:getBuffDef(data.param_val)
            if buffDef then
              icon:setVisible(true)
              icon:setIcon("ui/bufficons/" .. buffDef.IconName .. ".png")
            end
          end
        elseif data.SelectClass == "container" or data.SelectClass == "ai_dropitem" then
          MiniuiSetItemIcon(data.param_val, icon)
        elseif data.SelectClass == "craft" then
          local craftDef = ModEditorMgr:getCraftingDefById(data.param_val)
          craftDef = craftDef or DefMgr:getCraftingDef(data.param_val)
          if craftDef then
            MiniuiSetItemIcon(craftDef.ResultID, icon)
          end
        elseif data.SelectClass == "specialEffect" then
          GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(20, icon, data.param_val)
        elseif data.SelectClass == "soundEffect" then
          GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(19, icon, data.param_val)
        end
      end
    elseif param_uidata.Type == "Line" then
      parametersData[i].compType = self.define.ComponentType.Line
      parametersData[i].StringId = param_uidata.Title_StringID
    elseif param_uidata.Type == "option" then
      parametersData[i].compType = self.define.ComponentType.Option
      parametersData[i].StringId = param_uidata.NameStringId
      parametersData[i].optionConf = {}
      local option = param_uidata.GetOption(param_val, param_uidata.Options)
      if option then
        parametersData[i].optionConf.StringId = option.Name_StringID
      end
    elseif param_uidata.Type == "slider" then
      parametersData[i].compType = self.define.ComponentType.Slider
      parametersData[i].StringId = param_uidata.NameStringId
      parametersData[i].sliderConf = {}
      parametersData[i].sliderConf.Min = param_uidata.Min
      parametersData[i].sliderConf.Max = param_uidata.Max
      parametersData[i].CurValue = param_uidata.GetUiData(param_val)
      parametersData[i].CurValueStr = param_uidata.GetDesc(parametersData[i].CurValue)
      if specialEffect and specialEffect_paramVal and param_uidata.SpecialEffectTime then
        local def = DefMgr:getParticleDef(specialEffect_paramVal)
        if def and def.PlayMode and def.PlayMode ~= 1 then
          param_uidata.isHide = true
        else
          param_uidata.isHide = false
        end
      end
    end
  end
  if 0 < #parametersData then
    local scrollToIndex = CurEditFeatureParamIndex
    self.MaxComponentNum = #parametersData
    self:BuildComponentList(parametersData, scrollToIndex)
  end
end

function FeatureEditFrameView:UpdateInfoView()
  local feature_item_data = CurEditFeatureItemData
  local feature_item_uidata = GetFeatureTable()[feature_item_data.name]
  local ui_frame_icon = self.widgets.infoIcon
  local ui_frame_title = self.widgets.infoName
  local ui_frame_desc = self.widgets.infoDesc
  if CurEditorClass == "actor" then
    ui_frame_icon:setIcon("ui/aiicons/" .. feature_item_uidata.Icon .. ".png")
  elseif CurEditorClass == "item" and CurrentEditDef.Type ~= ITEM_TYPE_EQUIP then
    ui_frame_icon:setIcon("ui/itemskillicons/" .. feature_item_uidata.Icon .. ".png")
  elseif CurEditorClass == "status" or CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    local def = GetInst("ModsLibDataManager"):GetStatusEffectConf(feature_item_data.data.CopyID)
    if def then
      ui_frame_icon:setIcon("ui/bufficons/" .. def.IconName .. ".png")
    end
    ui_frame_title:setText(def.Name)
    local descstr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(def, feature_item_data.data.uilist)
    ui_frame_desc:setText(GenerateUBBStr(descstr))
    return
  end
  if CurEditorClass ~= "status" then
    ui_frame_title:setText(GetS(feature_item_uidata.NameStringId))
    local descStr = feature_item_uidata.GetFormatDesc(feature_item_uidata.DescStringId, feature_item_data)
    ui_frame_desc:setText(GenerateUBBStr(descStr))
  end
end

function FeatureEditFrameView:BuildComponentList(componentlist, scrollToIndex)
  scrollToIndex = scrollToIndex or 0
  local count = math.min(#componentlist, self.MaxComponentNum)
  local EmptyFrame = self.widgets.emptyFrame
  if 1 < count then
    EmptyFrame:setVisible(false)
  else
    self.widgets.nullTip:setText(GetS(25454))
    EmptyFrame:setVisible(true)
  end
  if self.widgets.rightList then
    self.widgets.rightList:removeChildren()
    local deltaNum = 0
    if componentlist and type(componentlist) == "table" then
      for i = 1, count do
        local componentType = componentlist[i].compType and componentlist[i].compType or math.modf(componentlist[i].Type / self.BasePercent)
        local URL = self.model:GetComponentURLByType(componentType)
        if URL and not componentlist[i].isHide then
          local item = self.widgets.rightList:addItemFromPool(URL)
          local param = componentlist[i]
          self:RefreshListItem(i, item, componentType, param)
        else
          deltaNum = deltaNum + 1
        end
      end
      scrollToIndex = scrollToIndex - 1 - deltaNum
      if scrollToIndex and 0 <= scrollToIndex and scrollToIndex < self.widgets.rightList:numChildren() then
        self.widgets.rightList:scrollToView(scrollToIndex)
      else
        self.widgets.rightList:scrollToView(0)
      end
    end
  end
end

function FeatureEditFrameView:RefreshListItem(index, item, componentType, param)
  if item then
    local scriptClass = self.model:GetScriptClassByUIType(componentType)
    if not item.script then
      self:CreateItemScript(scriptClass, index, item, param, componentType)
    else
      local componentId = self:CreateComponentId(scriptClass, index)
      local itemComponentId = item.script:GetComponentId()
      if componentId == itemComponentId then
      else
        item.script:OnRemove()
        self:CreateItemScript(scriptClass, index, item, param, componentType)
      end
    end
  end
end

function FeatureEditFrameView:CreateItemScript(scriptClass, index, item, param, componentType)
  local function callBack(data)
    if not tolua.isnull(self.root) and self.UpdateInfoView then
      if componentType == self.define.ComponentType.Option then
        self:UpdateByParam()
      else
        self:UpdateInfoView()
      end
    end
  end
  
  item.script = scriptClass.new({
    parent = self,
    root = item,
    idx = index,
    param = param,
    model = self.model,
    callBack = callBack
  })
  local componentId = self:CreateComponentId(scriptClass, index)
  item.script:SetComponentId(componentId)
end

function FeatureEditFrameView:CreateComponentId(scriptClass, index)
  return "1_" .. scriptClass.className .. "_" .. tostring(index)
end
