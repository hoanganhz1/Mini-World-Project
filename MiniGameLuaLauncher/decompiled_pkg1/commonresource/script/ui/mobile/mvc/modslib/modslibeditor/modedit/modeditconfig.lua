SingleEditorFrame_Switch_New = true
CurrentEditDef = nil
CurEditorIsCopied = false
CurEditorClass = ""
CurrentEditMatDef = nil
ModelRelevantID = 0
ModelRelevantName = ""
SingleEditDesc = ""
l_NameDisplay = false
l_DescDisplay = false
CurTabIndex = 1
CurAttrTypeIndex = 1
Max_EditorUI = 30
CurEditorUIName = nil
t_CurSelectedFeature = {}
CurEditFeatureParamIndex = 1
CurEditFeatureIndex = 1
CurEditFeatureItemData = {}
MaxFeatureAiNum = 50
MaxFeatureAiParamNum = 10
t_MatTemplate = {}
TempActorInfoForNpcShop = {}
Current_Edit_NpcPlot = nil
ObjCloneFlag = false
SingleEditorTabMax = 7
DeveloperObjEditType = 0

function SingleEditorFrame_OnShow()
end

local m_SingleEditorFrame_leftframeInfo = {
  {
    id = 1,
    bHide = false,
    nameID = 3929
  },
  {
    id = 2,
    bHide = false,
    nameID = 3929
  },
  {
    id = 3,
    bHide = false,
    nameID = 3929
  },
  {
    id = 4,
    bHide = false,
    nameID = 3929
  },
  {
    id = 5,
    bHide = false,
    nameID = 3929
  },
  {
    id = 6,
    bHide = false,
    nameID = 3929
  },
  {
    id = 7,
    bHide = false,
    nameID = 3929
  }
}

function SingleEditorFrameHelpBtn_OnClick()
  local helpInfoConfig = {
    {
      editclass = "block",
      title = 19990,
      content = 19991
    },
    {
      editclass = "actor",
      title = 19992,
      content = 19993
    },
    {
      editclass = "item",
      title = 19994,
      content = 19995
    },
    {
      editclass = "craft",
      title = 19996,
      content = 19997
    },
    {
      editclass = "furnace",
      title = 19998,
      content = 19999
    },
    {
      editclass = "plot",
      title = 11039,
      content = 11040
    }
  }
  print("CurEditorClass = ", CurEditorClass)
  for i = 1, #helpInfoConfig do
    local node = helpInfoConfig[i]
    print(node)
    if CurEditorClass == node.editclass then
      local param = {}
      param.titleStr = GenerateUBBStr(GetS(node.title))
      param.contentStr = GenerateUBBStr(GetS(node.content))
      GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
      break
    end
  end
end

function SingleEditorFrame_OnHide()
  local modelView = getglobal("NewEditorModelView")
  local actorBody = modelView:getActorBody()
  actorBody = tolua.cast(actorBody, "ActorBody")
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(modelView)
    end
  end
  getglobal("NewEditorModelView"):setRotateSpeed(0)
  CurTabIndex = 1
end

function UpdateNpcStoreItemSet(index)
  local title = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelFeatureTitle")
  local icon = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelIcon")
  local starDesc = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelStarDesc")
  local itemIcon1 = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemIcon1")
  local itemDesc1 = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemDesc1")
  local ItemNum1 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet1NumVal")
  local buyItemIcon1 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet1Icon")
  local buyItemIcon2 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet2Icon")
  local itemIcon2 = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemIcon2")
  local itemDesc2 = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemDesc2")
  local ItemNum2 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet2NumVal")
  local del1 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet1Del")
  local del2 = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet2Del")
  if #NpcStoreTable.itemList > 0 then
    t = NpcStoreTable.itemList[index].Attr
    NpcStoreTable.config.Attr = deep_copy_table(NpcStoreTable.itemList[index].Attr)
    NpcStoreTable.config.ItemID = NpcStoreTable.itemList[index].ItemID
  end
  local t = NpcStoreTable.config.Attr
  local id = NpcStoreTable.config.ItemID
  local itemDef = ItemDefCsv:getAutoUseForeignID(id) or ModEditorMgr:getBlockItemDefById(id)
  local itemDef1 = ItemDefCsv:getAutoUseForeignID(t[1].CurVal) or ModEditorMgr:getBlockItemDefById(t[1].CurVal)
  local itemDef2 = ItemDefCsv:getAutoUseForeignID(t[2].CurVal) or ModEditorMgr:getBlockItemDefById(t[2].CurVal)
  itemIcon1:Show()
  itemIcon2:Show()
  itemDesc1:Show()
  itemDesc2:Show()
  buyItemIcon1:Show()
  buyItemIcon2:Show()
  starDesc:SetText(GetS(73) .. "*" .. t[3].CurVal)
  title:SetText(itemDef.Name .. "*" .. t[4].CurVal)
  NpcStoreTable.CurEditorIndex = tonumber(index)
  ItemNum1:SetText(t[1].CurNum)
  ItemNum2:SetText(t[2].CurNum)
  if itemDef then
    SetItemIcon(icon, itemDef.ID)
  end
  if itemDef1 then
    itemDesc1:SetText(itemDef1.Name .. "*" .. t[1].CurNum)
    SetItemIcon(itemIcon1, itemDef1.ID)
    del1:Show()
    itemIcon1:Show()
    itemDesc1:Show()
  else
    ItemNum1:SetText(0)
    buyItemIcon1:Hide()
    itemIcon1:Hide()
    itemDesc1:Hide()
    del1:Hide()
  end
  if itemDef2 then
    itemDesc2:SetText(itemDef2.Name .. "*" .. t[2].CurNum)
    SetItemIcon(itemIcon2, itemDef2.ID)
    del2:Show()
    itemIcon2:Show()
    itemDesc2:Show()
  else
    ItemNum2:SetText(0)
    buyItemIcon2:Hide()
    itemDesc2:Hide()
    itemIcon2:Hide()
    del2:Hide()
  end
  for i = 1, #t do
    if t[i].Type == "Selection" then
      local btn = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet" .. i)
      local icon = getglobal("NPCStoreEditorFeatureEditParamFrameBuyItemSet" .. i .. "Icon")
      btn:SetClientID(i)
      if i == 1 and itemDef1 then
        SetItemIcon(icon, itemDef1.ID)
      elseif i == 2 and itemDef2 then
        SetItemIcon(icon, itemDef2.ID)
      else
        SetItemIcon(icon, t[i].CurVal)
      end
    elseif t[i].Type == "Slider" then
      local slider = getglobal("NPCStoreEditorFeatureEditParamFrameSlider" .. i - 2)
      local name = getglobal("NPCStoreEditorFeatureEditParamFrameSlider" .. i - 2 .. "Name")
      local bar = getglobal("NPCStoreEditorFeatureEditParamFrameSlider" .. i - 2 .. "Bar")
      slider:SetClientID(i - 2)
      name:SetText(GetS(t[i].Name_StringID))
      bar:SetMaxValue(t[i].Max)
      bar:SetMinValue(t[i].Min)
      bar:SetValue(t[i].CurVal)
    elseif t[i].Type == "Switch" then
      SetSwitchBtnState("NPCStoreEditorFeatureEditParamFrameAddItemSwitchBtn", t[i].CurVal)
      if t[i].CurVal == 0 then
        getglobal("NPCStoreEditorFeatureEditParamFrameSlider4"):Hide()
      else
        getglobal("NPCStoreEditorFeatureEditParamFrameSlider4"):Show()
      end
    end
  end
end

function ShowEditorInteractFrame()
  local id = this:GetParentFrame():GetClientID()
  local typeInteract = interactData.GetType(id)
  if typeInteract == nil then
    Log("typeInteract is nil :ShowEditorInteractFrame()")
    return
  end
  Interact_SetModEditorType()
  UpdateMyModsEditorFrame(8)
  if typeInteract == 1 then
    local plotDef = interactData.GetTaskOrPlotByIndex(id)
    if plotDef == nil then
      Log(" plotDef get is fail :ShowEditorInteractFrame()")
      return
    end
    local def = DefMgr:getNpcPlotDef(plotDef.ID)
    SetSingleEditorFrame("plot", def, false, def.ModDescInfo.uuid)
    ChangeSingleEditor2Tab(1)
    Current_Edit_NpcPlot = def
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", false)
  elseif typeInteract == 2 then
    local taskDef = interactData.GetTaskOrPlotByIndex(id)
    local plotDef, TaskIndex
    local num = DefMgr:getNpcPlotDefNum()
    for i = 0, num - 1 do
      local defP = DefMgr:getNpcPlotDefByIndex(i)
      local numTask = defP:getCreateTaskIDNum()
      for j = 1, numTask - 1 do
        local taskId = defP:getCreateTaskID(j - 1)
        if taskId == taskDef.ID then
          plotDef = defP
        end
      end
    end
    local taskNum = DefMgr:getNpcTaskDefNum()
    for i = 0, taskNum - 1 do
      local taskD = DefMgr:getNpcTaskDefByIndex(i)
      if taskD.ID == taskDef.ID and taskD.InteractID == taskDef.InteractID then
        TaskIndex = i + 1
      end
    end
    if TaskIndex == nil and plotDef == nil then
      return
    end
    SetSingleEditorFrame("plot", plotDef)
    ChangeSingleEditor2Tab(1)
    Current_Edit_NpcPlot = plotDef
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", false)
    ChangeSingleEditor2Tab(2)
    CurEditFeatureIndex = TaskIndex
    NpcTask_OpenEditFrame(TaskIndex)
  end
  Log("\228\186\146\229\138\168\229\138\159\232\131\189\231\188\150\232\190\145\230\140\137\233\146\174\230\142\165\229\143\163\231\130\185\229\135\187\239\188\154" .. this:GetParentFrame():GetClientID())
end

function OpenStore_SwitchBtn_OnMouseUp()
  local switchName = this:GetName()
  local point = getglobal(switchName .. "Point")
  local greenbkg = getglobal(switchName .. "GreenBkg")
  if point:GetRealLeft() - greenbkg:GetRealLeft() > 20 then
    OpenStore_SwitchBtn_SetState(switchName, false)
  else
    OpenStore_SwitchBtn_SetState(switchName, true)
  end
end

function NewEditorSliderTemplateLeftBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local index = this:GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  value = value - t.Step
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

function NewEditorSliderTemplateBar_OnValueChanged()
  local value = this:GetValue()
  local ratio = (value - this:GetMinValue()) / (this:GetMaxValue() - this:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(328 * ratio)
  local btnName = this:GetName()
  if string.find(btnName, "SingleEditorFrameBaseSetFurnaceHeatBar") then
    width = math.floor(272 * ratio)
  elseif string.find(btnName, "SingleEditorFrameBaseSetFurnaceBurnTimeBar") then
    width = math.floor(272 * ratio)
  elseif string.find(btnName, "SingleEditorFrameBaseSetFurnaceProvideHeatBar") then
    width = math.floor(272 * ratio)
  elseif string.find(btnName, "SingleEditorFrameBaseSetCraftProdNumBar") then
    width = math.floor(272 * ratio)
  end
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  local index = this:GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if t.ValShowType then
    if t.ValShowType == "One_Decimal" then
      value = string.format("%.1f", value)
    elseif t.ValShowType == "Percent" then
      value = string.format("%d", math.ceil(value))
    end
  end
  t.CurVal = value
  local valFont = getglobal(this:GetParent() .. "Val")
  local desc = getglobal(this:GetParent() .. "Desc")
  if t.ValShowType == "Percent" then
    valFont:SetText(value .. "%")
  else
    valFont:SetText(value)
  end
  if t.GetDesc then
    desc:SetText(t.GetDesc(tonumber(value)))
  end
  UpdateEditorIntroduct()
  if string.find(this:GetName(), "BaseSetCommonModelScale") then
    UpdateEditorModelScale()
  end
end

function NewEditorSliderTemplateRightBtn_OnClick()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  local index = this:GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  value = value + t.Step
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
end

function ShowPhysxMatOptionFrame()
  local t_physxMatsTemplate = {}
  local t_physxMatCustom = {}
  local num = DefMgr:getPhysicsMaterialDefNum()
  for i = 1, num do
    local def = DefMgr:getPhysicsMaterialDefByIndex(i - 1)
    if def then
      if ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID) then
        def = ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID)
      end
      if def.Selectable and def.Selectable == 1 then
        table.insert(t_physxMatsTemplate, {
          Def = def,
          Name = GetS(def.NameStringID),
          ID = def.MaterialID
        })
      end
    end
  end
  local iNum = ModEditorMgr:getCustomPhysicsMaterialCount()
  for i = 0, iNum - 1 do
    local def = ModEditorMgr:getPhysicsMaterialDef(i)
    if def and 0 < def.CopyID then
      table.insert(t_physxMatCustom, {
        Def = def,
        Name = def.Name,
        ID = def.MaterialID
      })
    end
  end
  
  local function callbackOnClose(strType, idx, str)
    if strType == "ok" then
      local defaultCount = #t_physxMatsTemplate
      local customCount = #t_physxMatCustom
      local totalCount = defaultCount + customCount
      if idx < 0 or idx > totalCount + 1 then
        return
      end
      if idx == totalCount + 1 then
        AddNewPhysxMaterial()
        local ctrl = GetInst("MiniUIManager"):GetCtrl("PhysxMaterialEditFrame")
        if ctrl then
          ctrl:ShowDelBtn(false)
        end
      else
        local MatID = 0
        local MatDef
        if idx <= #t_physxMatsTemplate then
          MatDef = t_physxMatsTemplate[idx].Def
        else
          MatDef = t_physxMatCustom[idx - #t_physxMatsTemplate].Def
        end
        MatID = MatDef.MaterialID
        local optionindex
        if GetInst("SingleEditorFrameManager"):IsShown() then
          optionindex = GetInst("SingleEditorFrameManager"):GetCtrl().CurEditorUI:getParent():getCustomData()
        else
          optionindex = idx
        end
        local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[optionindex]
        Log("asd" .. tostring(CurEditorUIName) .. tostring(optionindex))
        t.CurVal = MatID
        UpdateSingleEditorAttr()
      end
    end
  end
  
  local function callbackOnEdit(result, index)
    index = index + 1
    if result == "ok" then
      local t_physxMatsTemplate = {}
      local num = DefMgr:getPhysicsMaterialDefNum()
      for i = 1, num do
        local def = DefMgr:getPhysicsMaterialDefByIndex(i - 1)
        if def then
          if ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID) then
            def = ModEditorMgr:getPhysicsMaterialDefById(def.MaterialID)
          end
          if def.Selectable and def.Selectable == 1 then
            table.insert(t_physxMatsTemplate, {
              Def = def,
              Name = GetS(def.NameStringID),
              ID = def.MaterialID
            })
          end
        end
      end
      local t_physxMatCustom = {}
      local iNum = ModEditorMgr:getCustomPhysicsMaterialCount()
      for i = 0, iNum - 1 do
        local def = ModEditorMgr:getPhysicsMaterialDef(i)
        if def and 0 < def.CopyID then
          table.insert(t_physxMatCustom, {
            Def = def,
            Name = def.Name,
            ID = def.MaterialID
          })
        end
      end
      local template_num = #t_physxMatsTemplate
      local custom_Num = #t_physxMatCustom
      CurrentEditMatDef = t_physxMatCustom[index - template_num].Def
      PhysxMatConfig.Init(CurrentEditMatDef)
      if not GetInst("MiniUIManager"):IsShown("PhysxMaterialEditFrameAutoGen") then
        GetInst("VisualCodeInterface"):HotFixMvcClass("PhysxMaterialEditFrameAutoGen")
        GetInst("VisualCodeInterface"):HotFixMvcClass("PhysxMaterialEditFrameView")
        GetInst("VisualCodeInterface"):HotFixMvcClass("PhysxMaterialEditFrameModel")
        GetInst("VisualCodeInterface"):HotFixMvcClass("PhysxMaterialEditFrameCtrl")
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_PhysxMaterialEditFrame"
        })
        GetInst("MiniUIManager"):OpenUI("main", "miniui/miniworld/ugc_PhysxMaterialEditFrame/", "PhysxMaterialEditFrameAutoGen", {})
      end
      local ctrl = GetInst("MiniUIManager"):GetCtrl("PhysxMaterialEditFrame")
      if ctrl then
        ctrl:ShowDelBtn(true)
      end
    end
  end
  
  local options = {}
  for _, template in ipairs(t_physxMatsTemplate) do
    table.insert(options, {
      txtName = template.Name or ""
    })
  end
  for _, custom in ipairs(t_physxMatCustom) do
    table.insert(options, {
      txtName = custom.Name or "",
      callbackOnEdit = callbackOnEdit
    })
  end
  table.insert(options, {
    txtName = GetS(11540)
  })
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = options
  param.txtTitle = GetS(11516)
  param.txtDesc = GetS(11517)
  param.descControllerIdx = 1
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function ShowPhysxTemplateFrame()
  local t_MatTemplate = {}
  local num = DefMgr:getPhysicsMaterialDefNum()
  for i = 0, 14 do
    local MatDef = DefMgr:getPhysicsMaterialDef(i)
    if MatDef and MatDef.IsTemplate == 1 then
      table.insert(t_MatTemplate, {
        Def = MatDef,
        Name = MatDef.Name
      })
    end
  end
  
  local function callbackOnClose(strType, idx, str)
    if strType == "ok" then
      PhysxMatConfig.Init(t_MatTemplate[idx].Def)
      local ctrl = GetInst("MiniUIManager"):GetCtrl("PhysxMaterialEditFrame")
      if ctrl and ctrl.UpdatePhysxMatAttr then
        ctrl:UpdatePhysxMatAttr(2)
      end
      if GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetNPCPlot"):isVisible() then
        ConditionOptionCallbackUI()
      end
    end
  end
  
  local options = {}
  for _, template in ipairs(t_MatTemplate) do
    table.insert(options, {
      txtName = template.Name or ""
    })
  end
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = options
  param.txtTitle = GetS(11518)
  param.txtDesc = GetS(11519)
  param.descControllerIdx = 0
  param.frameLevel = 3020
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function SingleSelBtnTemplateDel_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local btnIdx = this:GetParentFrame():GetClientUserData(0)
  local icon = getglobal(this:GetParent() .. "Icon")
  local addIcon = getglobal(this:GetParent() .. "AddIcon")
  local name = getglobal(this:GetParent() .. "Name")
  local numUI = getglobal(this:GetParent() .. "Num")
  icon:Hide()
  addIcon:Show()
  this:Hide()
  numUI:Hide()
  name:SetText("")
  if 0 < btnIdx then
    t.CurVal[btnIdx] = {id = 0, num = 0}
  else
    t.CurVal = {id = 0, num = 0}
  end
  if string.find(this:GetParent(), "BaseSetFurnaceResult") then
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetFurnaceResultDesc"):setText("")
  end
end

function SingleSelBtnTemplateNumLeftBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local btnIdx = this:GetParentFrame():GetParentFrame():GetClientUserData(0)
  if 0 < btnIdx then
    if t.CurVal[btnIdx].num <= t.Min then
      return
    end
    local valUI = getglobal(this:GetParent() .. "Val")
    local val = t.CurVal[btnIdx].num - t.Step
    valUI:SetText(val)
    t.CurVal[btnIdx].num = val
  else
    if t.CurVal.num <= t.Min then
      return
    end
    local valUI = getglobal(this:GetParent() .. "Val")
    local val = t.CurVal.num - t.Step
    valUI:SetText(val)
    t.CurVal.num = val
  end
end

function SingleSelBtnTemplateNumRightBtn_OnClick()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local btnIdx = this:GetParentFrame():GetParentFrame():GetClientUserData(0)
  if 0 < btnIdx then
    if t.CurVal[btnIdx].num >= t.Max then
      return
    end
    local valUI = getglobal(this:GetParent() .. "Val")
    local val = t.CurVal[btnIdx].num + t.Step
    valUI:SetText(val)
    t.CurVal[btnIdx].num = val
  else
    if t.CurVal.num >= t.Max then
      return
    end
    local valUI = getglobal(this:GetParent() .. "Val")
    local val = t.CurVal.num + t.Step
    valUI:SetText(val)
    t.CurVal.num = val
  end
end

function SingleSelBtnTemplate_OnClick()
  CurEditorUIName = this:GetName()
  local index = this:GetClientID()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  Log("index = " .. index)
  if t.ENName then
    if CurEditorClass == "craft" then
      if t.ENName == "ResultID" then
        SetChooseOriginalFrame("craftresult")
      elseif t.ENName == "MaterialID" then
        SetChooseOriginalFrame("craftmaterial")
      end
    elseif CurEditorClass == "furnace" then
      if t.ENName == "MaterialID" then
        SetChooseOriginalFrame("furnacematerial")
      elseif t.ENName == "Result" then
        SetChooseOriginalFrame("furnaceresult")
      end
    elseif CurEditorClass == "plot" then
      if t.ENName == "Icon" then
        Log("ENName = Icon:")
        SetChooseOriginalFrame("PlotIcon")
      elseif t.ENName == "InteractID" then
        Log("ENName = InteractID:")
        SetChooseOriginalFrame("PlotInteractID")
      elseif t.ENName == "ItemID" then
        SetChooseOriginalFrame("PlotItemID")
      end
    end
  end
end

function SingleEditorFeatureHelpBtn_OnClick()
  print("SingleEditorFeatureHelpBtn_OnClick:")
  print("CurTabIndex = ", CurTabIndex)
  local titleStr = GetS(8612)
  local contentStr = GetS(8626)
  if CurTabIndex == 2 then
    titleStr = GetS(11502)
    contentStr = GetS(11503)
  end
  if titleStr and contentStr then
    local param = {}
    param.titleStr = GenerateUBBStr(titleStr)
    param.contentStr = GenerateUBBStr(contentStr)
    GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
  end
end

function EditorTabBtnTemplate_OnClick()
  local tabIndex = this:GetClientID()
  ChangeSingleEditor2Tab(tabIndex)
end

function SingleEditorFrameSaveForNewBtn_OnClick()
  CurEditorIsCopied = true
  ObjCloneFlag = true
  local issuccess = SingleEditorFrameSaveBtn_OnClick()
  ObjCloneFlag = false
  if not issuccess then
    return
  end
  ModsLib_OnLeave()
  table.remove(FrameStack.stack, #FrameStack.stack)
  GongNengFramePluginLibBtn_OnClick()
  if ClientCurGame and not ClientCurGame:isInGame() and not IsLobbyShown() then
    ShowLobby()
  end
end

function SingleEditorFrameResetBtn_OnClick()
  local tBase = modeditor.config[CurEditorClass][1]
  if tBase.ResetEditorName then
    CurrentEditDef.Name = tBase.ResetEditorName
  end
  if tBase.ResetEditorDesc then
    CurrentEditDef.Desc = tBase.ResetEditorDesc
  end
  if tBase.ResetEditorDialogue then
    CurrentEditDef.Dialogue = tBase.ResetEditorDialogue
  end
  for i = 1, 5 do
    local t = modeditor.config[CurEditorClass][i]
    if t and t.Attr then
      t = t.Attr
      for j = 1, #t do
        if t[j].Reset then
          t[j].Reset(t[j])
        end
      end
    end
  end
  SetSingleEditorFrame(CurEditorClass, CurrentEditDef, CurEditorIsCopied)
end

function SingleEditorFrameDelBtn_OnClick()
  local mapid = 0
  if PluginDeveloperGetMapID() then
    mapid = PluginDeveloperGetMapID()
  end
  MessageBox(1, GetS(21734), function(btn)
    if btn == "left" then
      if NpcStore.iShopID then
        ModEditorMgr:delModSlotFileById(SHOP_MOD, NpcStore.iShopID, mapid)
      end
      SingleEditorFrameCloseBtn_OnClick()
    end
  end)
end

function NewEditorModelViewRotateView_OnMouseDown()
  InitModelViewAngle = getglobal("NewEditorModelView"):getRotateAngle()
end

function NewEditorModelViewView_OnMouseMove()
  local posX = getglobal("LobbyFrameRoleView"):getActorPosX()
  local posY = getglobal("LobbyFrameRoleView"):getActorPosY()
  local angle = (arg1 - arg3) * 1
  if 360 < angle then
    angle = angle - 360
  end
  if angle < -360 then
    angle = angle + 360
  end
  angle = angle + InitModelViewAngle
  getglobal("NewEditorModelView"):setRotateAngle(angle)
end

function SingleEditorInteraction_OnShow()
  interactData.Init()
  local is_developer = g_DeveloperInfo
  if is_developer == nil then
    is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
  end
  UpdateSingleEditorInteraction(is_developer)
  InitNpcStoreDate(is_developer)
end

function UpdateSingleEditorInteraction(is_developer)
  local height = 0
  local ui_frame
  ui_frame = getglobal("SingleEditorInteractionLine")
  ui_frame:Show()
  ui_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, height)
  height = height + ui_frame:GetHeight() + 0
  if CurEditorClass == "actor" then
    getglobal("SingleEditorInteractionLineTitle"):SetText(GetS(11011))
    getglobal("NewEditorFeatureItemAddDesc"):SetText(GetS(6324))
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
  end
  ui_frame = getglobal("SingleEditorInteractionDialogue")
  local ui_input = getglobal("SingleEditorInteractionDialogueEdit")
  local dialogue = ConvertDialogueStr(interactData.Dialogue)
  ui_input:SetText(dialogue)
  ui_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, height)
  ui_frame:Show()
  height = height + ui_frame:GetHeight() + 40
  ui_frame:Show()
  local open_frame = getglobal("SingleEditorInteractionItem0")
  if is_developer then
    open_frame:Show()
    open_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, height)
    local can_opendev = CurrentEditDef.DevShopDisPlay
    OpenStore_SwitchBtn_SetState("SingleEditorInteractionItem0SwitchBtn", can_opendev)
    height = height + open_frame:GetHeight() + 10
  else
    open_frame:Hide()
  end
  local num = 50
  local interactNum = interactData.GetAllNum()
  local interact = interactData.GetTaskAndPlot()
  for i = 1, num do
    ui_frame = getglobal("SingleEditorInteractionItem" .. i)
    if i <= interactNum then
      local ui_frame_icon = getglobal("SingleEditorInteractionItem" .. i .. "Icon")
      local ui_frame_desc = getglobal("SingleEditorInteractionItem" .. i .. "Desc")
      ui_frame_icon:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
      local interacttype = interact[i].InteractType
      if interacttype == 1 then
        ui_frame_icon:SetTexUV("npchat_icon_juqing")
        local interactName = ConvertDialogueStr(interact[i].Name)
        interactName = DefMgr:filterString(interactName)
        ui_frame_desc:SetText(GetS(11006) .. "\239\188\154" .. interactName)
      elseif interacttype == 2 then
        ui_frame_icon:SetTexUV("npchat_icon_jrw")
        local interactName = ConvertDialogueStr(interact[i].Name)
        interactName = DefMgr:filterString(interactName)
        ui_frame_desc:SetText(GetS(11009) .. "\239\188\154" .. interactName)
      end
      ui_frame:SetClientID(i)
      ui_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, height)
      ui_frame:Show()
      height = height + 125
      ui_frame:Show()
    else
      ui_frame:Hide()
    end
  end
  if height < 525 then
    height = 525
  end
  getglobal("SingleEditorInteractionPlane"):SetHeight(height)
end

function InitNpcStoreDate(is_developer)
  local interactNum = interactData.GetAllNum()
  local disc_ext = is_developer and 125 or 0
  local num = 0
  if CurrentEditDef.ID < 1000 then
    local sum = DefMgr:getNpcShopDefNum()
    for i = 0, sum - 1 do
      local def = DefMgr:getNpcShopDefByIndex(i)
      if def and DefMgr:getNpcShopNpcInnerId(def.sInnerKey, def.iShopID / 100, def.iShopID / 100) == CurrentEditDef.ID then
        num = num + 1
        local ui_frame = getglobal("SingleEditorInteractionItem" .. num + interactNum)
        local ui_frame_icon = getglobal("SingleEditorInteractionItem" .. num + interactNum .. "Icon")
        local ui_frame_desc = getglobal("SingleEditorInteractionItem" .. num + interactNum .. "Desc")
        ui_frame:SetClientID(num + interactNum + 100)
        print("NpcShopDef.iShopID:", def.iShopID)
        ui_frame:SetClientUserData(0, def.iShopID)
        ui_frame:Show()
        ui_frame_icon:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        ui_frame_icon:SetTexUV("npcshop_icon.png")
        ui_frame_desc:SetText(GetS(21698, def.sShopName))
        ui_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, (interactNum + num) * 125 + disc_ext)
      end
    end
  else
    local keys = ModEditorMgr:getNpcShopKeys(CurrentEditDef.ID)
    local keylist = split(keys, "|")
    if 0 < string.len(keys) then
      for k, v in ipairs(keylist) do
        num = num + 1
      end
    else
      num = 0
    end
    for i = 1, num do
      if next(keylist) ~= nil then
        local NpcShopDef = ModEditorMgr:getNpcShopDefById(keylist[i])
        local ui_frame = getglobal("SingleEditorInteractionItem" .. i + interactNum)
        local ui_frame_icon = getglobal("SingleEditorInteractionItem" .. i + interactNum .. "Icon")
        local ui_frame_desc = getglobal("SingleEditorInteractionItem" .. i + interactNum .. "Desc")
        ui_frame:SetClientID(i + interactNum + 100)
        ui_frame:SetClientUserData(0, keylist[i])
        ui_frame:Show()
        ui_frame_icon:SetTextureHuiresXml("ui/mobile/texture2/outgame.xml")
        ui_frame_icon:SetTexUV("npcshop_icon.png")
        ui_frame_desc:SetText(GetS(21698, NpcShopDef.sShopName))
        ui_frame:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, (interactNum + i) * 125 + disc_ext)
      end
    end
  end
  local height = (interactNum + num + 2) * 125 + disc_ext
  local addBtn = getglobal("NPCStoreAddItemBtn")
  addBtn:Show()
  if interactNum + num == 0 then
    addBtn:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, 121 + disc_ext)
  elseif 10 <= interactNum + num then
    addBtn:Hide()
  else
    addBtn:SetPoint("top", "SingleEditorInteractionPlane", "top", 0, (interactNum + num + 1) * 125 + disc_ext)
  end
  if height < 548 + disc_ext then
    height = 548 + disc_ext
  end
  getglobal("SingleEditorInteractionPlane"):SetHeight(height)
end

function NPCStoreAddItemBtn_OnClick()
  local param = {}
  param.btnTitle = GetS(3958) .. GetS(3956, GetS(3745))
  
  function param.callback()
    NpcStoreTable.itemList = {}
    NpcStore.iShopID = 0
    local modelView = getglobal("NewEditorModelView")
    local body = modelView:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelView:detachActorBody(body)
      else
        body:detachUIModelView(modelView)
      end
    end
    SetSingleEditorFrame("store", GetCurrentEditDef())
    ResetNpcStoreTable()
    if SingleEditorFrame_Switch_New then
      GetInst("SingleEditorFrameManager"):GetCtrl():ChangeSingleEditor2Tab_Ctrl(1)
    else
      ChangeSingleEditor2Tab(1)
      CurEditorClass = "store"
    end
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreDescEditDescTip"):setText(GetS(3959))
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreDescEditDescTip"):setColor({
      r = 185,
      g = 185,
      b = 185
    })
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", false)
  end
  
  GetInst("MiniUIManager"):OpenUI("CreateNewNPCStoreFrame", "miniui/miniworld/ugc_createNewNPCStore", "CreateNewNPCStoreFrameAutoGen", param)
end
