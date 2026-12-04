NpcStore = {
  iShopID = 0,
  iNpcID = 0,
  sShopName = "",
  sShopDesc = "",
  EnglishName = "",
  sInnerKey = "",
  shopItemMap = {}
}
local NpcAttr = {
  iSkuID = 1,
  iItemID = 100,
  iOnceBuyNum = 1,
  iMaxCanBuyCount = 301,
  iRefreshDuration = 1,
  iStarNum = 10,
  iCostItemInfo1 = 100001,
  iCostItemInfo2 = 101001
}
PackGiftDef = {
  iPackID = 0,
  iPackType = 0,
  iMaxOpenNum = 1,
  iRepeat = 0,
  iNeedCostItem = 0,
  iCostItemInfo = 0,
  packItemList = {}
}
PackItemDef = {iItemInfo = 100010, iRatio = 10000}

function Round(num, numDecimalPlaces)
  local mult = 10 ^ (numDecimalPlaces or 0)
  return math.floor(num * mult + 0.5) / mult
end

function GetCurrentEditDef()
  return CurrentEditDef
end

function Clamp(val, step, min, max)
  if val < min then
    if min < val + step then
      return min, true
    else
      return val, false
    end
  elseif max < val then
    if max > val - step then
      return max, true
    else
      return val, false
    end
  end
  return val, true
end

function NewSetModelRelevantID(id, extendData)
  GetInst("SingleEditorFrameManager"):GetCtrl():NewSetModelRelevantID(id, extendData)
end

local Max_SingleOption = 20

function SetEditorOptionFrame(options, title, desc, Type)
  local function callbackOnClose(strType, index, str)
    if strType == "ok" then
      if GetInst("NpcTalkManager"):IsShownTask() then
        GetInst("NpcTalkManager"):TaskOptionItemClick(index)
      elseif GetInst("NpcTalkManager"):IsShownAnswer() then
        GetInst("NpcTalkManager"):AnswerOptionItemClick(index)
      elseif Type == "ActorAIConfigType" then
        if GetInst("SingleEditorFrameManager"):GetCtrl() then
          GetInst("SingleEditorFrameManager"):GetCtrl():FeatureOptionBtnClickCallback(index)
        end
      else
        if GetInst("SingleEditorFrameManager"):GetCtrl() then
          GetInst("SingleEditorFrameManager"):GetCtrl():OnCurEditorUICallBack("clickoption", index)
        end
        if CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_PACK then
          selectPackType(index - 1)
        end
      end
      if GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetNPCPlot") and GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetNPCPlot"):isVisible() then
        ConditionOptionCallbackUI()
      end
    end
  end
  
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = options
  param.txtTitle = title
  param.txtDesc = desc
  local count = #options
  if 0 < count then
    for i = 1, count do
      if Type == "PlotConditionTask" then
        param.optionList[i].txtName = options[i].Name_String
      else
        param.optionList[i].txtName = GetS(options[i].Name_StringID)
      end
    end
  end
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end

function CheckCopyCustomFileToMap(modelfilename, modelType, fileName)
  local mod = ModEditorMgr:getCurrentEditMod()
  if not mod then
    return
  end
  local saveRef = false
  local dir = mod:getModDirTolua()
  local startPos = string.find(dir, "modpkg")
  if not startPos then
    startPos = string.find(dir, "data/w")
    if not startPos then
      return
    end
    local endPos = string.find(dir, "/mods")
    if not endPos then
      return
    end
    dir = string.sub(dir, startPos, endPos)
    mod = nil
  else
    dir = dir .. "/resource/"
    saveRef = true
    if mod then
      mod:addCustomModelByMod(modelType, modelfilename, fileName)
    end
  end
  local _owid = -1
  if CurWorld then
    _owid = CurWorld:getOWID()
  end
  if modelType and modelType >= FULLY_BLOCK_MODEL then
    FullyCustomModelMgr:copyModelFileByModDir(dir, modelfilename, mod, _owid)
  elseif modelType and modelType >= IMPORT_BLOCK_MODEL and modelType <= IMPORT_MODEL_MAX then
    ImportCustomModelMgr:copyModelFileByModDir(dir, modelfilename, mod, _owid)
  else
    CustomModelMgr:copyModelFileByModDir(dir, modelfilename, modelType == ACTOR_MODEL, CUSTOM_MODEL_TYPE, mod, _owid)
  end
  if mod and saveRef then
    mod:saveCusomModelRef()
  end
end

function SingleEditorSaveBlockExtend2(blockDef, itemDef, fileName)
  local t_info_block = {
    mod_desc = {},
    property = {},
    item_property = {},
    foreign_ids = {}
  }
  local name = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
  local dataStructName = SignManagerGetInstance():GetDataStructForSave("mod_base_name")
  local MultiLangName = JSON:encode(dataStructName)
  local dataStructDesc = SignManagerGetInstance():GetDataStructForSave("mod_base_desc")
  local MultiLangDesc = JSON:encode(dataStructDesc)
  t_info_block.item_property.multilangname = MultiLangName
  t_info_block.item_property.multilangdesc = MultiLangDesc
  CurrentEditDef.MultiLangName = MultiLangName
  CurrentEditDef.MultiLangDesc = MultiLangDesc
  t_info_block.item_property.name = name
  t_info_block.item_property.describe = SingleEditDesc
  t_info_block.item_property.desc = SingleEditDesc
  itemDef.Name = name
  itemDef.Desc = SingleEditDesc
  if CurEditorIsCopied then
    local id = CurrentEditDef.CopyID > 0 and CurrentEditDef.CopyID or CurrentEditDef.ID
    local itemDefSrc = ModEditorMgr:getItemDefById(CurrentEditDef.ID)
    blockDef.CopyID = id
    blockDef.ItemID = itemDef.ID
    itemDef.CopyID = id
  end
  t_info_block.property.english_name = fileName
  if string.len(itemDef.ModDescInfo.version) == 0 then
    t_info_block.mod_desc.version = ModMgr:getCurUserModVersion()
  else
    t_info_block.mod_desc.version = itemDef.ModDescInfo.version
  end
  if string.len(itemDef.ModDescInfo.author) == 0 then
    t_info_block.mod_desc.author = AccountManager:getUin()
  else
    t_info_block.mod_desc.author = itemDef.ModDescInfo.author
  end
  if string.len(itemDef.ModDescInfo.uuid) == 0 then
    t_info_block.mod_desc.uuid = ModEditorMgr:getCurrentEditModDesc().uuid
  else
    t_info_block.mod_desc.uuid = itemDef.ModDescInfo.uuid
  end
  if string.len(itemDef.ModDescInfo.filename) == 0 then
    t_info_block.mod_desc.filename = CurrentEditDef.EnglishName
  else
    t_info_block.mod_desc.filename = itemDef.ModDescInfo.filename
  end
  t_info_block.property.id = itemDef.ID
  t_info_block.item_property.id = itemDef.ID
  if blockDef.CopyID > 0 then
    t_info_block.property.copyid = blockDef.CopyID
    t_info_block.item_property.copyid = blockDef.CopyID
  end
  if (itemDef.Icon == "customblock" or itemDef.Icon == "fullycustomblock" or itemDef.Icon == "importcustomblock") and (ModelRelevantName ~= "" or 0 < ModelRelevantID) then
    local mod = ModEditorMgr:getCurrentEditMod()
    if mod then
      mod:removeCustomModelByMod(fileName)
    end
  end
  if ModelRelevantName == "" and 0 < ModelRelevantID then
    local originBlockDef = BlockDefCsv:getOrigin(ModelRelevantID)
    if originBlockDef then
      blockDef.Texture2 = originBlockDef.Texture2
    else
      print("Error  sss originBlockDef is nil ")
    end
  end
  if ModelRelevantName ~= "" then
    blockDef.Texture2 = ModelRelevantName
    if ModelRelevantID == -1 then
      t_info_block.property.fullycustommodel = ModelRelevantName
      t_info_block.item_property.icon = "fullycustomblock"
      t_info_block.item_property.model_type = FULLY_CUSTOM_GEN_MESH
      t_info_block.item_property.fullycustommodel = ModelRelevantName
      itemDef.Icon = "fullycustomblock"
      itemDef.MeshType = FULLY_CUSTOM_GEN_MESH
      itemDef.Model = ModelRelevantName
      blockDef.Type = "fullycustomblock"
      CheckCopyCustomFileToMap(ModelRelevantName, FULLY_BLOCK_MODEL, fileName)
    elseif ModelRelevantID == -2 then
      t_info_block.property.importcustommodel = ModelRelevantName
      t_info_block.item_property.icon = "importcustomblock"
      t_info_block.item_property.model_type = IMPORT_MODEL_GEN_MESH
      t_info_block.item_property.importcustommodel = ModelRelevantName
      itemDef.Icon = "importcustomblock"
      itemDef.MeshType = IMPORT_MODEL_GEN_MESH
      itemDef.Model = ModelRelevantName
      blockDef.Type = "importmodel"
      CheckCopyCustomFileToMap(ModelRelevantName, IMPORT_BLOCK_MODEL, fileName)
    else
      t_info_block.property.custommodel = ModelRelevantName
      itemDef.Icon = "customblock"
      t_info_block.item_property.icon = "customblock"
      blockDef.Type = "custombasic"
      CheckCopyCustomFileToMap(ModelRelevantName, BLOCK_MODEL, fileName)
    end
  elseif 0 < ModelRelevantID then
    itemDef.Icon = "*" .. ModelRelevantID
    if ModelRelevantID ~= itemDef.ID then
      t_info_block.item_property.icon = "*" .. ModelRelevantID
    end
  elseif itemDef.Icon == "customblock" then
    t_info_block.item_property.icon = itemDef.Icon
    t_info_block.property.custommodel = blockDef.Texture2
  elseif itemDef.Icon == "fullycustomblock" then
    t_info_block.item_property.icon = itemDef.Icon
    t_info_block.item_property.model_type = FULLY_CUSTOM_GEN_MESH
    t_info_block.property.fullycustommodel = blockDef.Texture2
    t_info_block.item_property.fullycustommodel = itemDef.Model
  elseif itemDef.Icon == "importcustomblock" then
    t_info_block.item_property.icon = itemDef.Icon
    t_info_block.item_property.model_type = IMPORT_MODEL_GEN_MESH
    t_info_block.property.importcustommodel = blockDef.Texture2
    t_info_block.item_property.importcustommodel = itemDef.Model
  elseif CurrentEditDef.Icon and CurrentEditDef.Icon ~= "" and string.find(CurrentEditDef.Icon, "%*") then
    itemDef.Icon = CurrentEditDef.Icon
    t_info_block.item_property.icon = CurrentEditDef.Icon
  elseif CurEditorIsCopied then
    local id = CurrentEditDef.CopyID > 0 and CurrentEditDef.CopyID or CurrentEditDef.ID
    local itemDefSrc = ModEditorMgr:getBlockItemDefById(CurrentEditDef.ID)
    if itemDefSrc == nil then
      itemDefSrc = ModEditorMgr:getItemDefById(CurrentEditDef.ID)
    end
    if itemDefSrc == nil then
      itemDefSrc = ItemDefCsv:get(CurrentEditDef.ID)
    end
    if itemDefSrc and itemDefSrc.Icon ~= "" then
      itemDef.Icon = itemDefSrc.Icon
      t_info_block.item_property.icon = itemDefSrc.Icon
    else
      itemDef.Icon = "*" .. id
      t_info_block.item_property.icon = "*" .. id
    end
  else
    t_info_block.item_property.icon = itemDef.Icon
  end
  if 0 < ModelRelevantID then
    itemDef.Model = "*" .. ModelRelevantID
    t_info_block.item_property.model = "*" .. ModelRelevantID
    local icondef = BlockDefCsv:getOrigin(ModelRelevantID)
    if icondef then
      blockDef.Height = icondef.Height
      blockDef.Texture1 = icondef.Texture1
      blockDef.Texture2 = icondef.Texture2
      blockDef.Type = icondef.Type
      blockDef.SrcID = ModelRelevantID
    end
  elseif CurrentEditDef.Model and CurrentEditDef.Model ~= "" and string.find(CurrentEditDef.Model, "%*") then
    itemDef.Model = CurrentEditDef.Model
    t_info_block.item_property.model = CurrentEditDef.Model
  elseif CurEditorIsCopied then
    local id = CurrentEditDef.CopyID > 0 and CurrentEditDef.CopyID or CurrentEditDef.ID
    local itemDefSrc = ModEditorMgr:getBlockItemDefById(CurrentEditDef.ID)
    if itemDefSrc == nil then
      itemDefSrc = ModEditorMgr:getItemDefById(CurrentEditDef.ID)
    end
    if itemDefSrc == nil then
      itemDefSrc = ItemDefCsv:get(CurrentEditDef.ID)
    end
    if itemDefSrc and itemDefSrc.Icon ~= "" then
      itemDef.Model = itemDefSrc.Model
      t_info_block.item_property.model = itemDefSrc.Model
    else
      itemDef.Model = "*" .. id
      t_info_block.item_property.model = "*" .. id
    end
  else
    t_info_block.item_property.model = itemDef.Model
  end
  for i = 1, 5 do
    local t = modeditor.config[CurEditorClass][i]
    if t and t.Attr then
      t = t.Attr
      for j = 1, #t do
        if CurEditorClass ~= "actor" and t[j].Type == "NoUI" and t[j].AddDef then
          t[j].AddDef(t[j].CurVal, blockDef.ID, blockDef.CopyID)
        end
        if t[j].Save then
          Log("SingleEditorSaveBlockExtend2:1111")
          if t[j].SaveType == "AI" then
            t[j].Save(t[j], t_info_block.set_ai)
          elseif t[j].SaveType == "DefAndAI" then
            t[j].Save(t[j], blockDef, t_info_block.property, t_info_block.set_ai)
          else
            t[j].Save(t[j], blockDef, t_info_block.property)
          end
        elseif t[j].ENName and t[j].JsonName then
          blockDef[t[j].ENName] = t[j].CurVal
          t_info_block.property[t[j].JsonName] = tonumber(t[j].CurVal) or t[j].CurVal
          Log("SingleEditorSaveBlockExtend2: ENName = " .. t[j].ENName .. ", CurVal = " .. t[j].CurVal)
        end
      end
    end
  end
  t_info_block.foreign_ids = loadstring("return " .. ModEditorMgr:getBlockForeignIds(blockDef))()
  t_info_block.item_property.orignid = itemDef.iOrignID
  return JSON:encode(t_info_block)
end

function GetEditAIInfo()
  local t_Ai = {}
  local t_defaultAI
  if CurrentEditDef.CopyID > 0 then
    t_defaultAI = AIConfig[CurrentEditDef.CopyID]
  else
    t_defaultAI = AIConfig[CurrentEditDef.ID]
  end
  if t_defaultAI then
    for i = 1, #t_defaultAI do
      local aiName = t_defaultAI[i].AI.name
      if OpenAiTable[aiName] == nil then
        table.insert(t_Ai, t_defaultAI[i].AI)
      end
    end
  end
  return t_Ai
end

function SaveEditorSelAI(def, t_AI)
  ModEditorMgr:clearMonsterAIID(def.ID)
  for i = 1, #t_AI do
    ModEditorMgr:saveMonsterAIID(def.ID, JSON:encode(t_AI[i]))
  end
end

function SaveEditorSelItemSkill(def, t_Item_Skill)
  ModEditorMgr:clearItemSkillID(def.ID)
  for i = 1, #t_Item_Skill do
    ModEditorMgr:saveItemSkillID(def.ID, JSON:encode(t_Item_Skill[i]))
  end
end

function UpdateNewSingleEditorAttr()
  local attrType = "attrtype" .. CurAttrTypeIndex
  local t = new_modeditor.config[CurEditorClass].tab1[attrType].Attr
  Log("---------------------------------")
  local t_Index = {
    sliderIndex = 0,
    lineIndex = 0,
    switchIndex = 0,
    selectionIndex = 0,
    optionIndex = 0
  }
  local height = 0
  local pointY = 0
  for i = 1, #t do
    if not t[i].CanShow or t[i].CanShow(CurrentEditDef) then
      local uiFrame
      if t[i].Type == "Slider" then
        t_Index.sliderIndex = t_Index.sliderIndex + 1
        uiFrame = getglobal("EditorSlider" .. t_Index.sliderIndex)
        height = height + 72
        local name = getglobal("EditorSlider" .. t_Index.sliderIndex .. "Name")
        local valFont = getglobal("EditorSlider" .. t_Index.sliderIndex .. "Val")
        local desc = getglobal("EditorSlider" .. t_Index.sliderIndex .. "Desc")
        local bar = getglobal("EditorSlider" .. t_Index.sliderIndex .. "Bar")
        bar:SetMinValue(t[i].Min)
        bar:SetMaxValue(t[i].Max)
        bar:SetValueStep(t[i].Step)
        local curVal = t[i].CurVal
        print("Slider SetCurVal", t_Index.sliderIndex, curVal)
        bar:SetValue(curVal)
        name:SetText(GetS(t[i].Name_StringID))
        valFont:SetText(curVal)
        if t[i].GetDesc then
          desc:SetText(t[i].GetDesc(tonumber(curVal)))
        else
          desc:SetText("")
        end
      elseif t[i].Type == "Line" then
        t_Index.lineIndex = t_Index.lineIndex + 1
        uiFrame = getglobal("EditorLine" .. t_Index.lineIndex)
        height = height + 23
      elseif t[i].Type == "Switch" then
        t_Index.switchIndex = t_Index.switchIndex + 1
        uiFrame = getglobal("EditorSwitch" .. t_Index.switchIndex)
        height = height + 70
        local name = getglobal("EditorSwitch" .. t_Index.switchIndex .. "Name")
        local switchBtn = getglobal("EditorSwitch" .. t_Index.switchIndex .. "Btn")
        name:SetText(GetS(t[i].Name_StringID))
        local state = t[i].CurVal and 1 or 0
        SetSwitchBtnState(switchBtn:GetName(), state)
      elseif t[i].Type == "Selection" then
        t_Index.selectionIndex = t_Index.selectionIndex + 1
        uiFrame = getglobal("EditorSelection" .. t_Index.selectionIndex)
        height = height + 101
        local name = getglobal("EditorSelection" .. t_Index.selectionIndex .. "Name")
        name:SetText(GetS(t[i].Name_StringID))
        local t_curVal = t[i].CurVal
        if t[i].Def == "PackDef" and t[i].ENName == "iCostItem" then
          t_curVal = t[i].GetInitVal()
        end
        for j = 1, 3 do
          local btn = getglobal("EditorSelection" .. t_Index.selectionIndex .. "Btn" .. j)
          if j <= #t[i].Boxes then
            btn:Show()
            local del = getglobal(btn:GetName() .. "Del")
            local icon = getglobal(btn:GetName() .. "Icon")
            local enableUI11 = getglobal(btn:GetName() .. "Forbidden")
            enableUI11:Hide()
            if t_curVal[j] and (type(t_curVal[j]) == "number" and 0 < t_curVal[j] or type(t_curVal[j]) == "string" and t_curVal[j] ~= "") then
              del:Show()
              icon:Show()
              local dropId = -1
              if t[i].Def == "ToolDef" and t[i].ENName == "ConsumeID" or t[i].Def == "GunDef" and t[i].ENName == "BulletID" then
                local def = ModEditorMgr:getProjectileDefById(t_curVal[j])
                if def == nil then
                  def = ProjectileDefCsv:get(t_curVal[j], true)
                end
                dropId = def.ID
                SetItemIcon(icon, def.ID)
              else
                dropId = t_curVal[j]
                SetItemIcon(icon, t_curVal[j])
              end
              if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() and dropId ~= -1 then
                local isEnable = GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):isEnable(val)
                local enableUI = getglobal(btn:GetName() .. "Forbidden")
                if isEnable then
                  enableUI:Hide()
                else
                  enableUI:Show()
                end
              end
            else
              del:Hide()
              icon:Hide()
            end
            if t[i].Boxes[j].NotShowDel then
              del:Hide()
            end
          else
            btn:Hide()
          end
        end
      elseif t[i].Type == "Option" then
        t_Index.optionIndex = t_Index.optionIndex + 1
        uiFrame = getglobal("EditorOption" .. t_Index.optionIndex)
        height = height + 75
        local name = getglobal("EditorOption" .. t_Index.optionIndex .. "Name")
        name:SetText(GetS(t[i].Name_StringID))
        local option = t[i].GetOption(t[i].CurVal, t[i].Options)
        if option then
          local btnName = getglobal("EditorOption" .. t_Index.optionIndex .. "BtnName")
          local desc = getglobal("EditorOption" .. t_Index.optionIndex .. "Desc")
          btnName:SetText(GetS(option.Name_StringID))
          if option.Color then
            btnName:SetTextColor(option.Color.r, option.Color.g, option.Color.b)
          else
            btnName:SetTextColor(54, 51, 49)
          end
          if option.Desc_StringID then
            desc:SetText(GetS(option.Desc_StringID), 185, 185, 185)
          else
            desc:SetText("", 185, 185, 185)
          end
        end
      end
      if uiFrame then
        uiFrame:SetClientID(i)
        uiFrame:SetPoint("top", "NewSingleEditBoxPlane", "top", 0, pointY)
        pointY = height
      end
    end
  end
  if height < 457 then
    height = 457
  end
  getglobal("NewSingleEditBoxPlane"):SetHeight(height)
  for i = 1, Max_EditorUI do
    for k, v in pairs(t_Index) do
      local uiFrame
      if k == "sliderIndex" then
        uiFrame = getglobal("EditorSlider" .. i)
      elseif k == "lineIndex" then
        uiFrame = getglobal("EditorLine" .. i)
      elseif k == "switchIndex" then
        uiFrame = getglobal("EditorSwitch" .. i)
      elseif k == "selectionIndex" then
        uiFrame = getglobal("EditorSelection" .. i)
      elseif k == "optionIndex" then
        uiFrame = getglobal("EditorOption" .. i)
      end
      if i <= v then
        uiFrame:Show()
      else
        uiFrame:Hide()
      end
    end
  end
end

function NewEditorSelBtnTemplate_OnClick()
end

function NewEditorSelBtnTemplateDel_OnClick()
end

function UpdateSingleEditorPackageList()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateSingleEditorPackageList()
  end
end

function SingleEditorBaseSetDescEdit_GetUIEditContent()
  return SingleEditDesc
end

function NewSingleEditorSave(editDef, bIsSaveNpcTask)
  print("-------------------------------------------- NewSingleEditorSave", CurEditorClass, CurrentEditDef, CurEditorIsCopied)
  local t_info = {
    mod_desc = {},
    property = {},
    PhysicsActor = {},
    foreign_ids = {},
    avatarInfo = {}
  }
  if CurEditorClass == "craft" then
    t_info.property.CraftingItemID = modeditor.config[CurEditorClass][1].CraftingItemID
    editDef.CraftingItemID = modeditor.config[CurEditorClass][1].CraftingItemID
  elseif CurEditorClass == "status" then
    local dataStructName = SignManagerGetInstance():GetDataStructForSave("mod_status_name")
    local MultiLangName = JSON:encode(dataStructName)
    local dataStructDesc = SignManagerGetInstance():GetDataStructForSave("mod_status_desc")
    local MultiLangDesc = JSON:encode(dataStructDesc)
    t_info.property.multilangname = MultiLangName
    t_info.property.multilangdesc = MultiLangDesc
    CurrentEditDef.MultiLangName = MultiLangName
    CurrentEditDef.MultiLangDesc = MultiLangDesc
    local defName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetStatusNameEdit")
    t_info.property.name = defName
    t_info.property.describe = SingleEditDesc
  elseif CurEditorClass ~= "furnace" then
    local name = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
    t_info.property.name = name
    editDef.Name = name
    if CurEditorClass == "item" then
      t_info.property.describe = SingleEditDesc
    else
      t_info.property.desc = SingleEditDesc
    end
    editDef.Desc = SingleEditDesc
    if CurEditorClass == "actor" or CurEditorClass == "item" then
      local dataStructName = SignManagerGetInstance():GetDataStructForSave("mod_base_name")
      local MultiLangName = JSON:encode(dataStructName)
      local dataStructDesc = SignManagerGetInstance():GetDataStructForSave("mod_base_desc")
      local MultiLangDesc = JSON:encode(dataStructDesc)
      t_info.property.multilangname = MultiLangName
      t_info.property.multilangdesc = MultiLangDesc
      editDef.MultiLangName = MultiLangName
      editDef.MultiLangDesc = MultiLangDesc
    end
    if CurEditorClass == "actor" then
      t_info.property.name_display = l_NameDisplay
      t_info.property.desc_display = l_DescDisplay
      editDef.NameDisPlay = l_NameDisplay
      editDef.DescDisplay = l_DescDisplay
    end
    if CurEditorClass == "actor" then
      local attr = modeditor.config[CurEditorClass][4].Attr
      if type(attr) == "table" and 0 < #attr then
        local options = attr[1]
        t_info.property.aiconfig_type = options.CurVal
        editDef.AIConfigType = options.CurVal
      end
    end
  end
  t_info.property.id = editDef.ID
  if CurEditorIsCopied or 0 < editDef.CopyID then
    t_info.property.copyid = editDef.CopyID
  end
  if string.len(editDef.ModDescInfo.version) == 0 then
    t_info.mod_desc.version = ModMgr:getCurUserModVersion()
  else
    t_info.mod_desc.version = editDef.ModDescInfo.version
  end
  if string.len(editDef.ModDescInfo.author) == 0 then
    t_info.mod_desc.author = AccountManager:getUin()
  else
    t_info.mod_desc.author = editDef.ModDescInfo.author
  end
  if string.len(editDef.ModDescInfo.uuid) == 0 then
    t_info.mod_desc.uuid = ModEditorMgr:getCurrentEditModDesc().uuid
  else
    t_info.mod_desc.uuid = editDef.ModDescInfo.uuid
  end
  if string.len(editDef.ModDescInfo.filename) == 0 then
    t_info.mod_desc.filename = CurrentEditDef.EnglishName
  else
    t_info.mod_desc.filename = editDef.ModDescInfo.filename
  end
  local t_extendData = {}
  if CurEditorClass == "actor" then
    t_info.property.dshop_display = CurrentEditDef.DevShopDisPlay
    editDef.DevShopDisPlay = CurrentEditDef.DevShopDisPlay
    t_info.property.openstore_config = CurrentEditDef.OpenStoreConfig
    editDef.OpenStoreConfig = CurrentEditDef.OpenStoreConfig
    t_info.property.dialogue = CurrentEditDef.Dialogue
    local t_AI = GetEditAIInfo()
    print("kekeke GetEditAIInfo", t_AI)
    t_info.set_ai = t_AI
    if (editDef.ModelType == MONSTER_CUSTOM_MODEL or editDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL or editDef.ModelType == MONSTER_IMPORT_MODEL) and (ModelRelevantName ~= "" or 0 < ModelRelevantID) then
      local mod = ModEditorMgr:getCurrentEditMod()
      if mod then
        mod:removeCustomModelByMod(fileName)
      end
    end
    if ModelRelevantName ~= "" then
      local modelType = ACTOR_MODEL
      if ModelRelevantID == -1 and FULLY_ACTOR_MODEL then
        modelType = FULLY_ACTOR_MODEL
      elseif ModelRelevantID == -2 and IMPORT_ACTOR_MODEL then
        modelType = IMPORT_ACTOR_MODEL
      end
      t_extendData.modeltype = modelType
      CheckCopyCustomFileToMap(ModelRelevantName, modelType, t_info.mod_desc.filename)
    elseif editDef.ModelType == MONSTER_CUSTOM_MODEL then
      t_extendData.modeltype = MONSTER_CUSTOM_MODEL
    elseif editDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
      t_extendData.modeltype = FULLY_ACTOR_MODEL
    elseif editDef.ModelType == MONSTER_IMPORT_MODEL then
      t_extendData.modeltype = IMPORT_ACTOR_MODEL
    end
  elseif CurEditorClass == "item" then
    print("kekeke ModelRelevantName", ModelRelevantName, ModelRelevantID)
    if ModelRelevantName ~= "" then
      if ModelRelevantID == -1 then
        editDef.Icon = "fullycustomitem"
      elseif ModelRelevantID == -2 then
        editDef.Icon = "importcustommodel"
      else
        editDef.Icon = "customitem"
      end
    elseif 0 < ModelRelevantID then
      editDef.Icon = "*" .. ModelRelevantID
      if ModelRelevantID ~= editDef.ID then
        t_info.property.icon = "*" .. ModelRelevantID
      end
    elseif editDef.Icon == "customitem" or editDef.Icon == "fullycustomitem" or editDef.Icon == "importcustommodel" then
    elseif CurrentEditDef.Icon and CurrentEditDef.Icon ~= "" and string.find(CurrentEditDef.Icon, "%*") then
      editDef.Icon = CurrentEditDef.Icon
      t_info.property.icon = CurrentEditDef.Icon
    elseif CurEditorIsCopied then
      editDef.Icon = "*" .. CurrentEditDef.ID
      t_info.property.icon = "*" .. CurrentEditDef.ID
    end
    if (editDef.Icon == "customitem" or editDef.Icon == "fullycustomitem" or editDef.Icon == "importcustommodel") and (ModelRelevantName ~= "" or 0 < ModelRelevantID) then
      local mod = ModEditorMgr:getCurrentEditMod()
      if mod then
        mod:removeCustomModelByMod(fileName)
      end
    end
    if ModelRelevantName ~= "" then
      editDef.Model = ModelRelevantName
      local modelType = 0 > ModelRelevantID and FULLY_ITEM_MODEL or WEAPON_MODEL
      if ModelRelevantID == -1 then
        editDef.MeshType = FULLY_CUSTOM_GEN_MESH
        t_info.property.fullycustommodel = ModelRelevantName
      elseif ModelRelevantID == -2 then
        editDef.MeshType = IMPORT_MODEL_GEN_MESH
        t_info.property.importcustommodel = ModelRelevantName
      else
        editDef.MeshType = CUSTOM_GEN_MESH
        t_info.property.custommodel = ModelRelevantName
      end
      CheckCopyCustomFileToMap(ModelRelevantName, modelType, t_info.mod_desc.filename)
    elseif 0 < ModelRelevantID then
      editDef.Model = "*" .. ModelRelevantID
      if ModelRelevantID ~= editDef.ID then
        t_info.property.model = "*" .. ModelRelevantID
      end
    elseif editDef.Icon == "customitem" then
      t_info.property.custommodel = editDef.Model
    elseif editDef.Icon == "fullycustomitem" then
      t_info.property.fullycustommodel = editDef.Model
    elseif editDef.Icon == "importcustommodel" then
      t_info.property.importcustommodel = editDef.Model
    elseif CurrentEditDef.Model and CurrentEditDef.Model ~= "" and string.find(CurrentEditDef.Model, "%*") then
      editDef.Model = CurrentEditDef.Model
      t_info.property.model = CurrentEditDef.Model
    elseif CurEditorIsCopied then
      editDef.Model = "*" .. CurrentEditDef.ID
      t_info.property.model = "*" .. CurrentEditDef.ID
    end
    t_info.property.orignid = editDef.iOrignID
  elseif CurEditorClass == "status" then
    local curCfg = modeditor.config[CurEditorClass]
    for i = 1, #curCfg do
      local t = curCfg[i]
      if t.Attr and #t.Attr > 0 then
        t = t.Attr
        for j = 1, #t do
          if t[j].Status_Save and type(t[j].Status_Save) == "function" then
            t[j]:Status_Save(editDef or {})
          end
        end
      end
    end
    for i = 1, MAX_BUFF_ATTRIBS do
      local curSelectedFeature = t_CurSelectedFeature[i]
      if not editDef.Status.EffInfo[i - 1] then
        break
      end
      if curSelectedFeature then
        editDef.Status.EffInfo[i - 1].CopyID = curSelectedFeature.CopyID
        for j = 1, #curSelectedFeature.Value do
          editDef.Status.EffInfo[i - 1].Value[j - 1] = curSelectedFeature.Value[j]
        end
      else
        editDef.Status.EffInfo[i - 1].CopyID = 0
        for j = 1, 5 do
          editDef.Status.EffInfo[i - 1].Value[j - 1] = -1000000
        end
      end
    end
    t_info.property.type = editDef.Type
    t_info.property.sound_type = editDef.SoundType
    t_info.property.english_name = t_info.mod_desc.filename
    t_info.property.status_info = statusToJsonData(editDef)
    t_info.PhysicsActor = nil
    t_info.avatarInfo = nil
  end
  if bIsSaveNpcTask then
    for i = 1, 5 do
      local t = modeditor.config[CurEditorClass][i]
      if t and t.Attr then
        Log("SaveTask:CurEditorClass = " .. CurEditorClass .. ", i = " .. i)
        local attrList = t.Attr
        for j = 1, #attrList do
          if attrList[j].TaskSave then
            attrList[j].TaskSave(attrList[j], editDef, t_info.property)
          end
        end
      end
    end
  elseif editDef.Type == ITEM_TYPE_PACK then
    t_info.property.packid = PackGiftDef.iPackID
    t_info.property.iPackID = PackGiftDef.iPackID
    t_info.property.iPackType = PackGiftDef.iPackType
    t_info.property.iMaxOpenNum = PackGiftDef.iMaxOpenNum
    t_info.property.iRepeat = PackGiftDef.iRepeat
    t_info.property.iNeedCostItem = PackGiftDef.iNeedCostItem
    t_info.property.iCostItemInfo = PackGiftDef.iCostItemInfo
    t_info.property.packItemList = PackGiftDef.packItemList
  elseif CurEditorClass ~= "status" then
    for i = 1, 5 do
      local t = modeditor.config[CurEditorClass][i]
      if t and t.Attr then
        t = t.Attr
        for j = 1, #t do
          if CurEditorClass ~= "actor" and t[j].Type == "NoUI" and t[j].AddDef then
            t[j].AddDef(t[j].CurVal, editDef.ID, editDef.CopyID)
          end
          if CurEditorClass == "item" and t[j].ENName and t[j].ENName == "ModelScale" and t[j].AddDef then
            t[j].AddDef(t[j].CurVal, editDef.ID, editDef.CopyID)
          end
          if t[j].Save then
            if t[j].SaveType == "AI" then
              t[j].Save(t[j], t_info.set_ai)
            elseif t[j].SaveType == "DefAndAI" then
              t[j].Save(t[j], editDef, t_info.property, t_info.set_ai)
            elseif CurEditorClass == "item" and (not t[j].CanShow or t[j].CanShow(CurrentEditDef)) or CurEditorClass == "actor" or CurEditorClass == "craft" or CurEditorClass == "furnace" or CurEditorClass == "plot" then
              if t[j].Def == "PhysicsActorDef" then
                t[j].Save(t[j], editDef, t_info.PhysicsActor)
              else
                t[j].Save(t[j], editDef, t_info.property, t_extendData)
                if t[j].SaveAvatar then
                  local saveTemplate = t[j].SaveAvatar(t[j], t_info.avatarInfo)
                  if saveTemplate then
                    t_info.avatarInfo = deep_copy_table(saveTemplate)
                    local tempSkin = deep_copy_table(t_info.avatarInfo.skin)
                    t_info.avatarInfo.skin = {}
                    if tempSkin then
                      for k, v in pairs(tempSkin) do
                        table.insert(t_info.avatarInfo.skin, v)
                      end
                    end
                  end
                end
              end
              if t[j].Type == "EditBox" and t[j].ENName == "Name" then
                Log("XXXXEditBoxName:")
              end
            end
          end
        end
      end
    end
  end
  if CurEditorClass == "actor" then
    for i = 1, #t_CurSelectedFeature do
      table.insert(t_info.set_ai, t_CurSelectedFeature[i])
    end
    SaveEditorSelAI(editDef, t_info.set_ai)
    for i = 1, #OpenAiTable.TempForeignIds do
      ModEditorMgr:setActorForeignId(editDef, OpenAiTable.TempForeignIds[i].id, OpenAiTable.TempForeignIds[i].key)
    end
    t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getActorForeignIds(editDef))()
  elseif CurEditorClass == "item" then
    if editDef.Type == ITEM_TYPE_EQUIP then
      if GetInst("ModsLibEditorItemPartMgr"):IsCustomEquip(editDef.CopyID) then
        t_info.equipdef = GetInst("ModsLibEditorItemPartMgr"):OnSave(editDef)
        t_info.property.tool_type = t_info.equipdef.slottype
        GetInst("ModsLibEditorItemPartMgr"):CopyModelFile2Map(nil, editDef.ID, t_info.mod_desc.filename)
      end
      local SingleEditorCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
      t_info.equipdef = t_info.equipdef or {}
      t_info.equipdef.effinfo = {}
      local itemequipDef = ModEditorMgr:getItemEquipDefById(editDef.ID)
      if itemequipDef then
        for i = 1, MAX_EQUIP_EFFECT_COUNT do
          itemequipDef.EffInfo[i - 1].CopyID = 0
        end
      end
      for i = 1, #t_CurSelectedFeature do
        if t_CurSelectedFeature[i].CopyID == 0 then
          break
        end
        t_info.equipdef.effinfo[i] = {}
        t_info.equipdef.effinfo[i].copy_id = t_CurSelectedFeature[i].CopyID
        t_info.equipdef.effinfo[i].values = {}
        if itemequipDef then
          itemequipDef.EffInfo[i - 1].CopyID = t_CurSelectedFeature[i].CopyID
        end
        for j = 1, #t_CurSelectedFeature[i].Value do
          t_info.equipdef.effinfo[i].values[j] = t_CurSelectedFeature[i].Value[j]
          if itemequipDef then
            itemequipDef.EffInfo[i - 1].Value[j - 1] = t_CurSelectedFeature[i].Value[j]
          end
        end
      end
    else
      local newItemSkillTable = {}
      local newItemSkillTableChange = {}
      for i = 1, #t_CurSelectedFeature do
        table.insert(newItemSkillTable, t_CurSelectedFeature[i])
      end
      for i = 1, #newItemSkillTable do
        table.insert(newItemSkillTableChange, ItemSkillTable.saveToGameTable(newItemSkillTable[i]))
      end
      if 0 < #newItemSkillTableChange then
        t_info.itemskills = newItemSkillTableChange
        SaveEditorSelItemSkill(editDef, t_info.itemskills)
      else
        ModEditorMgr:clearItemSkillID(editDef.ID)
      end
      for i = 1, #ItemSkillTable.TempForeignIds do
        ModEditorMgr:setItemForeignId(editDef, ItemSkillTable.TempForeignIds[i].id, ItemSkillTable.TempForeignIds[i].key)
      end
      t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getItemForeignIds(editDef))()
    end
  elseif CurEditorClass == "craft" then
    t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getCraftingForeignIds(editDef))()
  elseif CurEditorClass == "furnace" then
    t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getFurnaceForeignIds(editDef))()
  elseif CurEditorClass == "plot" then
    if not bIsSaveNpcTask then
      t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getNpcPlotForeignIds(editDef))()
    else
      t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getNpcTaskForeignIds(editDef))()
    end
  elseif CurEditorClass == "status" then
    t_info.foreign_ids = loadstring("return " .. ModEditorMgr:getStatusForeignIds(CurrentEditDef))()
  end
  local dataStr = JSON:encode(t_info)
  local dataStrAvatar = JSON:encode(t_info.avatarInfo)
  Log("t_info:")
  print("kekeke dataStr", dataStr)
  return dataStr, dataStrAvatar
end

function SavePackItemDate()
  local id = 0
  local num = 0
  for i = 1, 5 do
    local t = modeditor.config[CurEditorClass][i]
    if t and t.Attr then
      t = t.Attr
      for j = 1, #t do
        if CurEditorClass == "item" and t[j].Def and t[j].Def == "PackDef" then
          if t[j].Type == "Selection" and t[j].ENName and t[j].ENName == "iCostItem" then
            id = t[j].GetInitVal()[1]
          end
          if t[j].Type == "PackSlider" or t[j].Type == "Slider" then
            if t[j].ENName and t[j].ENName == "iCostItemNum" then
              num = t[j].CurVal
            elseif t[j].ENName and t[j].ENName == "iMaxOpenNum" then
              PackGiftDef.iMaxOpenNum = t[j].CurVal
            end
          end
        end
      end
    end
  end
  if 0 < id then
    PackGiftDef.iCostItemInfo = id * 1000 + num
  else
    PackGiftDef.iCostItemInfo = 0
  end
  if PackGiftDef.iPackType == 1 and PackGiftDef.iRepeat == 0 and PackGiftDef.iMaxOpenNum > #PackGiftDef.packItemList then
    PackGiftDef.iMaxOpenNum = #PackGiftDef.packItemList
  end
end

function AddEffectDescToEquip(params)
  local effectDef = GetInst("ModsLibDataManager"):GetStatusEffectConf(params.CopyID)
  if effectDef then
    local descStr = GetInst("ModsLibDataManager"):GetFeatureUiDescStr(effectDef, params.uilist, true)
    descStr = descStr or effectDef.Desc
    SingleEditDesc = SingleEditDesc or ""
    descStr = SingleEditDesc .. "\n" .. descStr
    SingleEditDesc = descStr
    local tip = GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCommonDescTip")
    tip:setText(descStr)
  end
end

function GetActorAI(monsterId, aiName)
  if ModEditorMgr:getMonsterAINum(monsterId) > 0 then
    local jsonStr = ModEditorMgr:getMonsterAIString(monsterId, aiName)
    if jsonStr == "" then
      return ""
    else
      return JSON:decode(jsonStr)
    end
  else
    return AIConfig.GetAI(monsterId, aiName)
  end
end

function UpdateNewSingleEditorActorFeature()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateNewSingleEditorActorFeature()
  end
end

function OnCurEditorUICallBack_Feature_Add(val, editclass)
  local OpenTable
  if editclass == "actor" then
    OpenTable = OpenAiTable
  elseif editclass == "item" then
    OpenTable = ItemSkillTable
  end
  local t = OpenTable.MakeDefaultFeatureItem(val)
  if next(t) ~= nil then
    table.insert(t_CurSelectedFeature, t)
    if SingleEditorFrame_Switch_New then
      GetInst("SingleEditorFrameManager"):GetCtrl():UpdateNewSingleEditorActorFeatureCtrl()
    else
      UpdateNewSingleEditorActorFeature()
    end
  end
end

function OnCurEditorUICallBack_Feature_SelectIcon(id)
  local feature_item_data = CurEditFeatureItemData
  local feature_item_uidata = GetFeatureTableItem(feature_item_data.name)
  local param_uidata = feature_item_uidata.Parameters[CurEditFeatureParamIndex]
  param_uidata.Save(feature_item_data, param_uidata.Name, id)
  if GetInst("MiniUIManager"):GetCtrl("FeatureEditFrame") then
    GetInst("MiniUIManager"):GetCtrl("FeatureEditFrame"):RefreshByParam()
  end
end

function GetFeatureTable()
  if CurEditorClass == "actor" then
    return OpenAiTable
  elseif CurEditorClass == "item" and CurrentEditDef.Type ~= ITEM_TYPE_EQUIP then
    return ItemSkillTable
  end
  return {}
end

function GetFeatureTableItem(key)
  if CurEditorClass == "actor" then
    return OpenAiTable[key]
  elseif CurEditorClass == "item" then
    return ItemSkillTable[key]
  end
  return {}
end

function PhysxMatSave(id, isCopy)
  local preDef = DefMgr:getPhysicsMaterialDef(id)
  local copyid = 0
  if 0 < preDef.CopyID then
    copyid = preDef.CopyID
  end
  local t_matinfo = {
    property = {}
  }
  local def
  if PhysxMatConfig.AddDef then
    def = PhysxMatConfig.AddDef(id, isCopy)
  end
  if def == nil then
    Log("add fail")
    return
  else
    if isCopy then
      def.CopyID = id
      t_matinfo.property.CopyID = id
    elseif 0 < copyid then
      def.CopyID = copyid
      t_matinfo.property.CopyID = copyid
    end
    t_matinfo.property.MaterialID = def.MaterialID
    t_matinfo.property.filename = tostring(def.MaterialID)
  end
  local t = PhysxMatConfig.Attr
  for i = 1, #t do
    if t[i].Save then
      t[i].Save(def, t[i], t_matinfo.property)
    end
  end
  local dataStr = JSON:encode(t_matinfo)
  Log("t_matinfo:")
  return dataStr, def.MaterialID
end

function AddNewPhysxMaterial(...)
  CurrentEditMatDef = DefMgr:getPhysicsMaterialDef(13)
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
end

function ResetNpcStoreTable()
  NpcStore.iShopID = 0
  NpcStore.iNpcID = 0
  NpcStore.sShopName = ""
  NpcStore.sShopDesc = ""
  GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreNameEditEdit"):setText("")
  GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreDescEditEdit"):setText("")
  NpcStore.sInnerKey = ""
  NpcStore.EnglishName = ""
  NpcStore.shopItemMap = {}
end

function ResetNpcStoreAttrTable()
  local attr = NpcStoreTable.config.Attr
  attr[1].CurVal = 100
  attr[1].CurNum = 1
  attr[2].CurVal = 101
  attr[2].CurNum = 1
  attr[3].CurVal = 0
  attr[4].CurVal = 1
  attr[5].CurVal = 301
  attr[6].CurVal = 0
  attr[7].CurVal = 0
  attr[8].CurVal = 0
end

function SaveNpcStoreItemList(EnglishName)
  NpcStore.shopItemMap = {}
  for i = 1, #NpcStoreTable.itemList do
    local t = NpcStoreTable.itemList[i]
    NpcAttr.iSkuID = i
    NpcAttr.iItemID = t.ItemID
    NpcAttr.iOnceBuyNum = t.Attr[4].CurVal
    NpcAttr.iMaxCanBuyCount = t.Attr[5].CurVal
    NpcAttr.iRefreshDuration = t.Attr[6].CurVal
    NpcAttr.iStarNum = t.Attr[3].CurVal
    if t.Attr[1].CurNum > 0 and t.Attr[1].CurVal == 0 then
      t.Attr[1].CurVal = 100
    end
    if 0 < t.Attr[2].CurNum and t.Attr[2].CurVal == 0 then
      t.Attr[2].CurVal = 100
    end
    NpcAttr.iCostItemInfo1 = t.Attr[1].CurVal * 1000 + t.Attr[1].CurNum
    NpcAttr.iCostItemInfo2 = t.Attr[2].CurVal * 1000 + t.Attr[2].CurNum
    NpcAttr.iShowAD = t.Attr[8] and t.Attr[8].CurVal or 0
    table.insert(NpcStore.shopItemMap, deep_copy_table(NpcAttr))
  end
  NpcStore.sShopName = NpcStoreTable.config.Name
  NpcStore.sShopDesc = NpcStoreTable.config.Desc
  if EnglishName then
    NpcStore.EnglishName = EnglishName
  end
end

function UpdateNpcStoreList()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateNpcStoreList()
  end
end

function NPCStoreEditorRefreshBtn_OnClick(swithcName, state)
  local switch = getglobal(switchName)
  if state == 1 then
    getglobal("NPCStoreEditorFeatureEditParamFrameSlider4"):Show()
    NpcStoreTable.config.Attr[6].CurVal = 5
    NpcStoreTable.config.Attr[7].CurVal = 1
    NpcStoreTable.config.Attr[6].CanShow = true
    getglobal("NPCStoreEditorFeatureEditParamFrameSlider4Bar"):SetValue(1)
  else
    getglobal("NPCStoreEditorFeatureEditParamFrameSlider4"):Hide()
    NpcStoreTable.config.Attr[6].CurVal = 0
    NpcStoreTable.config.Attr[7].CurVal = 0
    NpcStoreTable.config.Attr[6].CanShow = false
  end
end

function toJsonData(def)
  local t_info = {
    property = {}
  }
  t_info.property.iShopID = def.iShopID
  t_info.property.sShopName = def.sShopName
  t_info.property.sShopDesc = def.sShopDesc
  t_info.property.EnglishName = def.EnglishName
  t_info.property.sInnerKey = def.sInnerKey
  t_info.property.shopItemMap = def.shopItemMap
  local dataStr = JSON:encode(t_info)
  Log("t_info:")
  return dataStr
end

function statusToJsonData(def)
  local t_info = {}
  t_info.priority = def.Status.Priority
  t_info.death_clear = def.Status.DeathClear
  t_info.attack_clear = def.Status.AttackClear
  t_info.damage_clear = def.Status.DamageClear
  t_info.icon_id = def.Status.IconID
  t_info.particle_id = def.Status.ParticleID
  t_info.sound_id = def.Status.SoundID
  t_info.limit_time = def.Status.LimitTime
  for i = 1, MAX_BUFF_ATTRIBS do
    if def.Status.EffInfo[i - 1].CopyID == 0 then
      break
    end
    local effect_info = {}
    effect_info.copy_id = def.Status.EffInfo[i - 1].CopyID
    for j = 1, 5 do
      effect_info["value" .. j] = def.Status.EffInfo[i - 1].Value[j - 1]
    end
    t_info["effect_info" .. i] = effect_info
  end
  local dataStr = JSON:encode(t_info)
  Log("t_info:")
  return dataStr
end

function deleteTmpNpcShop()
  if CurrentEditDef.ID == 4000 then
    CurrentEditDef.Name = ""
    CurrentEditDef.Desc = ""
  end
  local mapid = 0
  if PluginDeveloperGetMapID() then
    mapid = PluginDeveloperGetMapID()
  end
  local keys = ModEditorMgr:getNpcShopKeys(4000)
  local keylist = split(keys, "|")
  if 0 < string.len(keys) then
    for i = 1, 10 do
      for k, v in ipairs(keylist) do
        local def = ModEditorMgr:getNpcShopDefById(tonumber(v))
        if def then
          table.remove(keylist, k)
          ModEditorMgr:delModSlotFileById(SHOP_MOD, def.iShopID, mapid)
          break
        end
      end
    end
  end
end

function renameNpcShopInfo(npcid, innerkey)
  local keys = ModEditorMgr:getNpcShopKeys(4000)
  local keylist = split(keys, "|")
  local mapid = 0
  if PluginDeveloperGetMapID() then
    mapid = PluginDeveloperGetMapID()
  end
  if 0 < string.len(keys) then
    for i = 1, 10 do
      for k, v in ipairs(keylist) do
        local def = ModEditorMgr:getNpcShopDefById(tonumber(v))
        if def then
          if npcid < 1000 then
            npcid = DefMgr:getNpcShopNpcRealId(innerkey, npcid)
          end
          NpcStore.iNpcID = npcid
          NpcStore.sShopName = def.sShopName
          NpcStore.sShopDesc = def.sShopDesc
          NpcStore.EnglishName = def.EnglishName
          NpcStore.sInnerKey = innerkey
          NpcStore.shopItemMap = {}
          local iSkuSize = def:getSkuSize()
          local skudef
          for i = 1, iSkuSize do
            local skuinfo = {}
            skudef = def:getNpcShopSkuDefByIdx(i - 1)
            skuinfo.iSkuID = skudef.iSkuID
            skuinfo.iItemID = skudef.iItemID
            skuinfo.iOnceBuyNum = skudef.iOnceBuyNum
            skuinfo.iMaxCanBuyCount = skudef.iMaxCanBuyCount
            skuinfo.iRefreshDuration = skudef.iRefreshDuration
            skuinfo.iStarNum = skudef.iStarNum
            skuinfo.iCostItemInfo1 = skudef.iCostItemInfo1
            skuinfo.iCostItemInfo2 = skudef.iCostItemInfo2
            skuinfo.iShowAD = skudef.iShowAD or 0
            table.insert(NpcStore.shopItemMap, skuinfo)
          end
          table.remove(keylist, k)
          ModEditorMgr:delModSlotFileById(SHOP_MOD, def.iShopID, mapid)
          NpcStore.iShopID = ModEditorMgr:createNpcShop(npcid, NpcStore.sShopName, NpcStore.sShopDesc, NpcStore.EnglishName, NpcStore.sInnerKey)
          local dataStr = toJsonData(NpcStore)
          if 0 < #NpcStore.shopItemMap then
            ModEditorMgr:setNpcShopInfo(NpcStore.iShopID, dataStr)
          end
          ModEditorMgr:requestCreateShop(dataStr, NpcStore.EnglishName)
          break
        end
      end
    end
  end
end

function switchPackCostItemStatus(bUseCost)
  if bUseCost then
    PackGiftDef.iNeedCostItem = 1
  else
    PackGiftDef.iNeedCostItem = 0
  end
  print("switchPackCostItemStatus PackGiftDef.iNeedCostItem = " .. PackGiftDef.iNeedCostItem)
  UpdateSingleEditorAttr()
end

function switchPackRepeatStatus(bRepeat)
  if bRepeat then
    PackGiftDef.iRepeat = 1
  else
    PackGiftDef.iRepeat = 0
  end
end

function selectPackType(packtype)
  PackGiftDef.iPackType = packtype
  UpdateSingleEditorAttr()
end

function CheckedPackItemProbability()
  local num = #PackGiftDef.packItemList
  local probability = 0
  for i = 1, num do
    probability = probability + PackGiftDef.packItemList[i].iRatio
  end
  if probability ~= 10000 and PackGiftDef.iPackType == 1 then
    local v1 = math.floor(probability / 100)
    local v2 = probability % 100
    local str = string.format("%d.%02d", v1, v2)
    MessageBox(4, GetS(21769, str) .. "%")
    return false
  end
  if PackGiftDef.iPackType == 1 and PackGiftDef.iRepeat == 0 and num < PackGiftDef.iMaxOpenNum then
    MessageBox(4, "\228\191\157\229\173\152\229\164\177\232\180\165\239\188\140\232\175\183\230\163\128\230\159\165\228\186\167\229\135\186\231\137\169\229\147\129\230\149\176")
    return false
  end
  return true
end

function toPackJsonData(def)
  local t_info = {
    property = {}
  }
  t_info.property.iPackID = def.iPackID
  t_info.property.iPackType = def.iPackType
  t_info.property.iMaxOpenNum = def.iMaxOpenNum
  t_info.property.iRepeat = def.iRepeat
  t_info.property.iNeedCostItem = def.iNeedCostItem
  t_info.property.iCostItemInfo = def.iCostItemInfo
  t_info.property.packItemList = def.packItemList
  local dataStr = JSON:encode(t_info)
  Log("t_info:")
  return dataStr
end

function getCurrentPackDef()
  return PackGiftDef
end

local plugin_type = {
  block = {
    [3] = 2,
    [4] = 1
  },
  actor = {
    [6] = 2,
    [7] = 1
  },
  item = {
    [4] = 2,
    [5] = 1
  },
  craft = {
    [2] = 2,
    [3] = 1
  },
  furnace = {
    [2] = 2,
    [3] = 1
  },
  plot = {
    [3] = 2,
    [4] = 1
  },
  status = {
    [4] = 2,
    [5] = 1
  }
}

function PluginDeveloperGetHandleType(id, curScriptType, modpaketID)
  local name = CurEditorClass or ""
  local pluginid = id or CurrentEditDef.ID
  local scriptType = 0
  if curScriptType then
    scriptType = curScriptType
  else
    scriptType = plugin_type[name] and plugin_type[name][CurTabIndex] or 0
  end
  if type(modpaketID) ~= "string" or modpaketID == "" then
    modpaketID = nil
  end
  return ScriptSupportCtrl:makeSSType(name, pluginid, scriptType, modpaketID) or {
    name = name,
    scripttype = scriptType,
    modpacketid = modpaketID
  }
end

function PluginDeveloperGetMapID()
  if WorldMgr then
    return WorldMgr:getWorldId()
  end
  return nil
end

function CopyPluginDeveloperForPlugin(orginId, targetId, name)
  if not ObjCloneFlag then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() and CurWorld then
    name = name or CurEditorClass
    local orginHandleType = ScriptSupportCtrl:makeSSType(name, orginId, 1, nil, true)
    local targetHandleType = ScriptSupportCtrl:makeSSType(name, targetId, 1, nil, true)
    orginHandleType.scripttype = 1
    targetHandleType.scripttype = 1
    local data = ScriptSupportCtrl:getScriptList(CurWorld:getOWID(), orginHandleType)
    ScriptSupportCtrl:cloneScript(orginHandleType, targetHandleType)
    if UGCModeMgr and UGCModeMgr:IsUGCMode() then
      orginHandleType.scripttype = 2
      targetHandleType.scripttype = 2
      local owid = 0
      if WorldMgr and WorldMgr.getFromWorldID then
        owid = WorldMgr:getFromWorldID()
      end
      local dirpath = ""
      if name == "coustomui" then
        dirpath = "data/w" .. owid .. "/customui/userdefault/" .. orginId .. "/visualcode/actor/" .. ScriptSupportSetting:typeToName(orginHandleType)
      else
        dirpath = "data/w" .. owid .. "/visualcode/actor/" .. ScriptSupportSetting:typeToName(orginHandleType)
      end
      if dirpath ~= "" and GetInst("UgcFileSystem"):IsDirExisted(dirpath) then
        GetInst("VCGenerateCode"):LoadLuaMethod()
        local actorid = ScriptSupportSetting:typeToName(targetHandleType)
        local dstdir = ""
        if name == "coustomui" then
          dstdir = "data/w" .. owid .. "/customui/userdefault/" .. targetId .. "/visualcode/actor/" .. actorid
        else
          dstdir = "data/w" .. owid .. "/visualcode/actor/" .. actorid
        end
        GetInst("VCActorMgr"):CopyActorToDir(dirpath, dstdir, actorid, targetHandleType)
        GetInst("VCGenerateCode"):UnRegisterGenMethod()
      end
    else
      orginHandleType.scripttype = 2
      targetHandleType.scripttype = 2
      data = ScriptSupportCtrl:getScriptList(CurWorld:getOWID(), orginHandleType)
      ScriptSupportCtrl:cloneScript(orginHandleType, targetHandleType)
    end
  end
end
