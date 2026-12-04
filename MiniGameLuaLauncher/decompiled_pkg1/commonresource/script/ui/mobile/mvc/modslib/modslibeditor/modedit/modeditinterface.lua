function UpdateSingleEditorAttr()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateSingleEditorAttr()
  end
end

function SetSingleEditorFrame(class, def, isCopy, bshowTrigger, modpaketiD)
  print("kekeke SetSingleEditorFrame", class, def, isCopy)
  if bshowTrigger == nil then
    bshowTrigger = false
  end
  local params = {
    ModelRelevantID = 0,
    ModelRelevantName = "",
    CurrentEditDef = def,
    CurEditorIsCopied = isCopy,
    CurEditorClass = class,
    CurEditorShowTrigger = bshowTrigger,
    ModPaketID = modpaketiD
  }
  if GetInst("SingleEditorFrameManager"):IsShown() then
    if class == "store" then
      GetInst("SingleEditorFrameManager"):GetCtrl():rememberActorJsonInfo()
    end
    GetInst("SingleEditorFrameManager"):GetCtrl().model:SetIncomingParam(params)
    GetInst("SingleEditorFrameManager"):GetCtrl():Refresh()
  else
    GetInst("SingleEditorFrameManager"):OpenUI(params)
  end
  if class == "store" then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSaveForNewBtn", false)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameResetBtn", false)
  end
  print("kekeke SetSingleEditorFrame end", ModelRelevantID, CurEditorClass, CurrentEditDef, CurEditorIsCopied)
end

function LoadPackItemListData()
  if not CurrentEditDef then
    return
  end
  local packDef = DefMgr:getPackGiftDef(CurrentEditDef.ID)
  if packDef then
    PackGiftDef.iPackID = packDef.iPackID
    PackGiftDef.iPackType = packDef.iPackType
    PackGiftDef.iMaxOpenNum = packDef.iMaxOpenNum
    PackGiftDef.iRepeat = packDef.iRepeat
    PackGiftDef.iNeedCostItem = packDef.iNeedCostItem
    PackGiftDef.iCostItemInfo = packDef.iCostItemInfo
    PackGiftDef.packItemList = {}
    local itemlistsize = packDef:getPackItemListSize()
    print("itemlistsize:", itemlistsize)
    for i = 1, itemlistsize do
      local packitemdef = packDef:getPackItemDefByIdx(i - 1)
      if packitemdef then
        local info = packitemdef.iItemInfo
        table.insert(PackGiftDef.packItemList, {
          iItemInfo = info,
          iRatio = packitemdef.iRatio
        })
      end
    end
  else
    PackGiftDef.iPackID = 0
    PackGiftDef.iPackType = 0
    PackGiftDef.iMaxOpenNum = 1
    PackGiftDef.iRepeat = 0
    PackGiftDef.iNeedCostItem = 0
    PackGiftDef.iCostItemInfo = 0
    PackGiftDef.packItemList = {}
  end
end

function UpdateCraftToolButton(pId)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl:UpdateCraftToolButton(pId)
  end
end

function NewEditorFeatureItemSkillInit()
  t_CurSelectedFeature = {}
  local all_item_skill = {}
  all_item_skill = GetItemAllSkill(CurrentEditDef.ID)
  for i = 1, #all_item_skill do
    local feature_item_name = all_item_skill[i].name
    local feature_item = ItemSkillTable[feature_item_name]
    if feature_item ~= nil and (feature_item.Class == 1 or feature_item.Class == 2) then
      table.insert(t_CurSelectedFeature, all_item_skill[i])
    end
  end
end

function rememberActorJsonInfo()
  if CurrentEditDef.ID == 4000 then
    TempActorInfoForNpcShop = {}
    TempActorInfoForNpcShop.remember = 1
    TempActorInfoForNpcShop.ResetEditorName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
    TempActorInfoForNpcShop.ResetEditorDesc = SingleEditDesc
    TempActorInfoForNpcShop.FeatureList = deep_copy_table(t_CurSelectedFeature)
  end
end

function SetSingleEditorTabFrame(class)
  local t = modeditor.config[class]
  for i = 1, SingleEditorTabMax do
    local tab = getglobal("SingleEditorTab" .. i)
    local num = #t
    if class == "actor" then
      interactData.Init()
    end
    if i <= num then
      if EnableDeveloper then
        local args = FrameStack.cur()
        if args and args.isMapMod then
          if t[i].Only_InGame and (not ClientCurGame or not ClientCurGame:isInGame()) then
            tab:Hide()
          else
            tab:Show()
            getglobal("SingleEditorTab" .. i .. "Name"):SetText(GetS(t[i].Name_StringID))
          end
        elseif class == "actor" and (i == 6 or i == 7) then
          tab:Hide()
        elseif class == "block" and (i == 3 or i == 4) then
          tab:Hide()
        else
          tab:Show()
          getglobal("SingleEditorTab" .. i .. "Name"):SetText(GetS(t[i].Name_StringID))
        end
      elseif class == "actor" and (i == 6 or i == 7) then
        tab:Hide()
      elseif class == "block" and (i == 3 or i == 4) then
        tab:Hide()
      else
        tab:Show()
        getglobal("SingleEditorTab" .. i .. "Name"):SetText(GetS(t[i].Name_StringID))
      end
    else
      tab:Hide()
    end
  end
end

function ChangeSingleEditor2Tab(tabIndex)
  CurTabIndex = tabIndex
  if not GetInst("SingleEditorFrameManager"):GetCtrl() then
    return
  end
  local rootNode = GetInst("SingleEditorFrameManager"):GetCtrl().view.root
  for i = 1, SingleEditorTabMax do
    local normal = rootNode:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Normal")
    local checked = rootNode:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Checked")
    local name = rootNode:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. i .. ".Name")
    if tabIndex == i then
      normal:setVisible(false)
      checked:setVisible(true)
      name:setColor({
        r = 255,
        g = 153,
        b = 63
      })
    else
      normal:setVisible(true)
      checked:setVisible(false)
      name:setColor({
        r = 158,
        g = 225,
        b = 231
      })
    end
  end
  local rightTopicTitle = {
    1104,
    1105,
    4804,
    6247,
    11011
  }
  if 0 < tabIndex and tabIndex <= #rightTopicTitle then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", true)
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameRightTopTitle"):setText(GetS(rightTopicTitle[tabIndex]))
  end
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameBaseSet", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorAttrBox", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeature", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeatureLineHelpBtn", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameTaskTip", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorNPCStoreItemSet", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorPackage", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFramePackTip", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSortBtn", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSelect", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameProbability", false)
  GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFramePackBkg", false)
  if tabIndex == 1 then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameBaseSet", true)
    if CurEditorClass == "store" then
      GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameBaseSetStore", true)
    end
  elseif tabIndex == 2 and CurEditorClass == "plot" then
    Log("ChangeSingleEditor2Tab: plot:")
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", true)
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameRightTopTitle"):setText(GetS(11071))
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeature", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameTaskTip", true)
    NpcTask_UpdateTaskList()
  elseif tabIndex == 2 and CurEditorClass == "store" then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorNPCStoreItemSet", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSortBtn", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
    UpdateNpcStoreList()
  elseif tabIndex == 4 and CurEditorClass == "actor" then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeature", true)
    UpdateNewSingleEditorActorFeature()
  elseif tabIndex == 3 and CurEditorClass == "item" and GetCurrentEditDef().Type == ITEM_TYPE_PACK then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorPackage", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFramePackTip", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSelect", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameProbability", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFramePackBkg", true)
    UpdateSingleEditorPackageList()
  elseif tabIndex == 3 and CurEditorClass == "item" then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeature", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFeatureLineHelpBtn", true)
    UpdateNewSingleEditorActorFeature()
  elseif tabIndex == 5 then
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameRightTopTitle", false)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", true)
  elseif tabIndex == 6 and CurEditorClass == "actor" or tabIndex == 3 and CurEditorClass == "block" then
    local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
    if singleEditorFrameCtrl then
      singleEditorFrameCtrl:ChangeSingleEditor2Tab_Ctrl(tabIndex)
    end
  elseif tabIndex == 7 and CurEditorClass == "actor" or tabIndex == 4 and CurEditorClass == "block" then
    local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
    if singleEditorFrameCtrl then
      singleEditorFrameCtrl:ChangeSingleEditor2Tab_Ctrl(tabIndex)
    end
  else
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorAttrBox", true)
    UpdateSingleEditorAttr()
  end
end

function EditorSelBtnTemplate_OnClick()
  CurEditorUIName = this:GetName()
  if CurEditorUIName == "TransferRuleSetFrameBoxTicketSelect" then
    SetChooseOriginalFrame("transferticket")
    return
  elseif CurEditorUIName == "TransferRuleSetFrameBoxBanItemSelect" then
    SetChooseOriginalFrame("transferban")
    return
  elseif CurEditorUIName == "NPCStoreEditorFeatureEditParamFrameBuyItemSet1" or CurEditorUIName == "NPCStoreEditorFeatureEditParamFrameBuyItemSet2" then
    SetChooseOriginalFrame("StoreItem")
    return
  elseif CurEditorUIName == "NewEditorNPCStoreItemAddNewBtn" then
    SetChooseOriginalFrame("StoreAddItem")
    return
  end
  local index = this:GetParentFrame():GetClientID()
  local tabName = "tab" .. CurTabIndex
  local attrType = "attrtype" .. CurAttrTypeIndex
  local t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
  if t.ENName then
    if t.ENName == "DropItem" then
      SetChooseOriginalFrame("dropitem")
    elseif t.ENName == "Model" and t.Def == "ProjectileDef" then
      SetChooseOriginalFrame("projectilemodel")
    elseif t.ENName == "ConsumeID" then
      SetChooseOriginalFrame("projectile")
    elseif t.ENName == "BulletID" then
      SetChooseOriginalFrame("bullet")
    end
  end
end

function OpenStore_SwitchBtn_SetState(switchName, doOpen)
  CurrentEditDef.DevShopDisPlay = doOpen
  local state = doOpen and 1 or 0
  local point = getglobal(switchName .. "Point")
  local ui_name = switchName .. "Name"
  if state == 1 then
    point:SetPoint("right", switchName, "right", 5, 0)
    if HasUIFrame(ui_name) then
      getglobal(ui_name):SetText(GetS(21742))
    end
  else
    point:SetPoint("left", switchName, "left", -5, 0)
    if HasUIFrame(ui_name) then
      getglobal(ui_name):SetText(GetS(21743))
    end
  end
  local graybkg = getglobal(switchName .. "GrayBkg")
  local greenbkg = getglobal(switchName .. "GreenBkg")
  if state == 1 then
    graybkg:Hide()
    greenbkg:Show()
  else
    graybkg:Show()
    greenbkg:Hide()
  end
end

function UpdateEditorIntroduct()
end

function UpdateEditorModelScale()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl:UpdateEditorModelScale()
  end
end

function PhysxMaterialOptionEditBtn_OnClick(...)
  local parentName = this:GetParentFrame():GetName()
  local state = 2
  if string.find(parentName, "PhysxSingleEditorOption") then
    CurEditorUIName = this:GetName()
    local optionindex = getglobal(CurEditorUIName):GetParentFrame():GetClientID()
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[optionindex]
    if t.CurVal then
      CurrentEditMatDef = DefMgr:getPhysicsMaterialDef(t.CurVal)
    end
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
      if CurrentEditMatDef.CopyID > 0 then
        ctrl:ShowDelBtn(true)
        state = 2
      else
        ctrl:ShowDelBtn(false)
        state = 1
      end
    end
  end
end

function SingleEditorFrameCloseBtn_OnClick(fromSave)
  if CurEditorClass == "store" then
    SetSingleEditorFrame("actor", CurrentEditDef)
    ChangeSingleEditor2Tab(5)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameDelBtn", false)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSortBtn", false)
    SetModBoxsDeals(true)
  else
    if CurEditorClass == "actor" then
      deleteTmpNpcShop()
      if not fromSave then
        local tBase = modeditor.config[CurEditorClass][1]
        if tBase.ResetEditorDialogue then
          CurrentEditDef.Dialogue = tBase.ResetEditorDialogue
        end
      end
    end
    GetInst("SingleEditorFrameManager"):CloseUI()
    SetModBoxsDeals(true)
  end
  CloseAllDeveloperWindow()
  DeveloperPluginSwitchTab = true
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.OPEN_MOUSE_WHEEL_EVENT, true)
end

function GetActorAllAI(monsterId)
  local jsonStr = ModEditorMgr:getMonsterAllAIString(monsterId)
  if jsonStr == "" then
    return AIConfig.GetAllDefaultAI(monsterId)
  else
    return JSON:decode(jsonStr)
  end
end

function GetItemAllSkill(itemid)
  local jsonStr = ModEditorMgr:getItemAllSkillString(itemid)
  if jsonStr ~= "" then
    return ItemSkillTable.loadAllToEditTable(JSON:decode(jsonStr))
  else
    return {}
  end
end

function NewEditorFeatureInit()
  t_CurSelectedFeature = {}
  local all_ai = {}
  all_ai = GetActorAllAI(CurrentEditDef.ID)
  for i = 1, #all_ai do
    local feature_item_name = all_ai[i].name
    local feature_item = OpenAiTable[feature_item_name]
    if feature_item ~= nil and feature_item.Class == 3 and (feature_item_name ~= "compose_item" or GetCraftDef(all_ai[i].craft_id) ~= nil) then
      table.insert(t_CurSelectedFeature, all_ai[i])
    end
  end
end

function reloadActorJsonInfo()
  if CurrentEditDef.ID == 4000 and TempActorInfoForNpcShop and TempActorInfoForNpcShop.remember == 1 then
    CurrentEditDef.Name = TempActorInfoForNpcShop.ResetEditorName
    CurrentEditDef.Desc = TempActorInfoForNpcShop.ResetEditorDesc
    t_CurSelectedFeature = deep_copy_table(TempActorInfoForNpcShop.FeatureList)
    TempActorInfoForNpcShop = {}
  end
end

function NpcTask_ReflashTask()
  ModEditorMgr:ReLoadNpcTaskMod()
  Log("LoadNpcTask:")
  local TaskSet = modeditor.config.plot[2].TaskSet
  TaskSet.NpcTask = {}
  TaskSet.NpcTask = NpcTask_LoadAllTask()
  NpcTaskParam_Init(TaskSet.NpcTask)
end

function SetTopName(nameDisplay, descDisplay)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl:SetTopName(nameDisplay, descDisplay)
  end
end

function UpdatePhysxModelScale(...)
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl:UpdatePhysxModelScale()
  end
end

function ReloadActor(actorid, objtype)
  local actorMgr = CurWorld and CurWorld:getActorMgr()
  if actorMgr then
    actorMgr:ReloadActor(actorid, objtype)
  end
  if objtype == OBJ_TYPE_DROPITEM then
    TriggerObjLibMgr:updateItemModel(actorid)
  end
end

function SingleEditorFrameSaveBtn_OnClick(dontClose, isNewBtn, dontShowTip)
  print("---------------------------------------------I am new", CurEditorClass, CurrentEditDef, CurEditorIsCopied)
  if CurEditorClass == "plot" then
    local defName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetNPCPlotNameEditEdit")
    if CheckFilterString(defName) then
      ShowGameTips(GetS(121), 3)
      return false
    end
    if defName == "" then
      MessageBox(4, GetS(3936))
      return false
    end
  elseif CurEditorClass == "store" then
    local defName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetStoreNameEditEdit")
    local defDesc = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetStoreDescEditEdit")
    if CheckFilterString(defName) or CheckFilterString(defDesc) then
      ShowGameTips(GetS(121), 3)
      return false
    end
    if defName == "" then
      MessageBox(4, GetS(21802))
      return false
    elseif defDesc == "" then
      MessageBox(4, GetS(21803))
      return false
    end
  elseif CurEditorClass == "status" then
    local defName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetStatusNameEdit")
    local defDesc = SingleEditDesc
    if CheckFilterString(defName) or CheckFilterString(defDesc) then
      ShowGameTips(GetS(121), 3)
      return false
    end
    if defName == "" then
      MessageBox(4, GetS(3925))
      return false
    end
  elseif CurEditorClass ~= "craft" and CurEditorClass ~= "furnace" then
    local defName = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetCommonNameEdit")
    if CheckFilterString(defName) then
      ShowGameTips(GetS(121), 3)
      return false
    end
    if defName == "" then
      MessageBox(4, GetS(3936))
      return false
    end
  end
  local isCreate = false
  local success = false
  local curmod = ModEditorMgr:getCurrentEditMod()
  local curedituuid = ""
  local createplugin = false
  if curmod then
    curedituuid = curmod:GetUUID()
  end
  local fileName = CurrentEditDef.EnglishName
  print("kekeke modfileName EnglishName", fileName)
  local staDeitorType = 0
  if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() and GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):IsEditAfterCreate() then
    local filePath = CurEditorClass .. "/" .. fileName
    if CurEditorClass == "craft" then
      filePath = "crafting/" .. fileName
    end
    GetInst("ModsLibPkgManager"):SaveMd5BeforeEdit(filePath)
  end
  if CurEditorClass == "actor" then
    staDeitorType = 1
    if CheckFilterString(SingleEditDesc) then
      return false
    end
    if CheckFilterString(GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorInteractionDialogueEdit")) then
      return false
    end
    if CurrentEditDef.ID == 4000 and (modeditor.config.actor[1].Attr[1].CurVal[1] == "0" or modeditor.config.actor[1].Attr[1].CurVal[1] == "") then
      MessageBox(4, GetS(3643))
      return false
    end
    isCreate = ModEditorMgr:getMonsterDefById(CurrentEditDef.ID) == nil
    local def
    local isNeedRename = false
    if isCreate or CurEditorIsCopied then
      isNeedRename = CurrentEditDef.ID == 4000
      if CurEditorIsCopied then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() then
        def = ModEditorMgr:addMonsterDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
      else
        def = ModEditorMgr:addMonsterDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        def.ModDescInfo.filename = fileName
        isCreate = true
      end
    else
      def = ModEditorMgr:getMonsterDefById(CurrentEditDef.ID)
    end
    if def == nil then
      return false
    end
    local dataStr, dataAvatarInfo = NewSingleEditorSave(def)
    local result = ModEditorMgr:requestCreateActor(dataStr, fileName)
    if result then
      local newDef = ModEditorMgr:GetRefreshMods(CurEditorClass, CurrentEditDef.ID)
      if newDef then
        NewSingleEditorSave(newDef)
      end
      local saveId = "a" .. CurrentEditDef.ID
      UIActorBodyManager:releaseAvatarIconBySaveId(saveId)
      if def.gamemod then
        def.gamemod:setModAvatarInfo(CurrentEditDef.ID, dataAvatarInfo)
      end
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if isCreate then
        local tBase = modeditor.config[CurEditorClass][1]
        if tBase.ResetEditorDialogue then
          CurrentEditDef.Dialogue = tBase.ResetEditorDialogue
        end
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
      if isNeedRename then
        renameNpcShopInfo(CurrentEditDef.ID, CurrentEditDef.ModDescInfo.author .. CurrentEditDef.ModDescInfo.uuid .. CurrentEditDef.ModDescInfo.filename)
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "block" then
    Log("SingleEditorFrameSaveBtn_OnClick: CurEditorClass = block")
    staDeitorType = 2
    isCreate = ModEditorMgr:getBlockDefById(CurrentEditDef.ID) == nil
    local def, itemDef
    local is_new = false
    if isCreate or CurEditorIsCopied then
      if CurEditorIsCopied then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        def = ModEditorMgr:addBlockDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
        createplugin = true
      else
        def = ModEditorMgr:addBlockDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        isCreate = true
      end
    else
      def = CurrentEditDef
    end
    if def == nil then
      return false
    end
    itemDef = ModEditorMgr:getBlockItemDefById(def.ID)
    if itemDef == nil then
      itemDef = ModEditorMgr:addBlockItemDef(CurrentEditDef.ID, def.ID)
      itemDef.ModDescInfo.filename = fileName
      is_new = true
    end
    local dataStr = SingleEditorSaveBlockExtend2(def, itemDef, fileName)
    local result = ModEditorMgr:requestCreateBlock(dataStr, fileName)
    if is_new and (not def.Name or not (0 < string.len(def.Name))) and def.Name == "" then
      def.Name = fileName
    end
    if result then
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
      success = true
      local newDef = ModEditorMgr:GetRefreshMods(CurEditorClass, CurrentEditDef.ID)
      if newDef then
        SingleEditorSaveBlockExtend2(newDef, itemDef, fileName)
        if is_new then
          BlockDefCsv:removeTempDef(CurrentEditDef.ID)
        end
      end
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "item" then
    staDeitorType = 3
    if CheckFilterString(SingleEditDesc) then
      return false
    end
    if modeditor.config.item[1].Attr[1].CurVal[1] == "0" or modeditor.config.item[1].Attr[1].CurVal[1] == "" then
      MessageBox(4, GetS(3643))
      return false
    end
    if CurrentEditDef.Type == ITEM_TYPE_PACK and PackGiftDef.packItemList and #PackGiftDef.packItemList == 0 then
      MessageBox(4, GetS(21768))
      return false
    end
    isCreate = ModEditorMgr:getItemDefById(CurrentEditDef.ID) == nil
    local def
    if isCreate or CurEditorIsCopied then
      if CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_PACK and not CheckedPackItemProbability() then
        return false
      end
      if CurEditorIsCopied then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        def = ModEditorMgr:addItemDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
        createplugin = true
      else
        def = ModEditorMgr:addItemDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def == nil then
        return false
      end
      def.CreateType = 5
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        def.ModDescInfo.filename = fileName
        isCreate = true
      end
      print("kekeke ModDescInfo filename", isCreate, CurEditorIsCopied)
      if def.Type == ITEM_TYPE_PACK then
        if 0 >= def.iPackID or DefMgr:getPackGiftDef(def.ID) then
          local packId = ModEditorMgr:createPackGift()
          def.iPackID = packId
        end
        PackGiftDef.iPackID = def.iPackID
        SavePackItemDate()
        if not CheckedPackItemProbability() then
          return false
        end
        local packData = toPackJsonData(PackGiftDef)
        ModEditorMgr:setPackGiftInfo(def.iPackID, packData, def.ID)
      end
    else
      def = CurrentEditDef
      if def.Type == ITEM_TYPE_PACK and 0 < def.iPackID then
        SavePackItemDate()
        if not CheckedPackItemProbability() then
          return false
        end
        local packData = toPackJsonData(PackGiftDef)
        ModEditorMgr:setPackGiftInfo(def.iPackID, packData, def.ID)
      end
    end
    if def == nil then
      return false
    end
    local dataStr = NewSingleEditorSave(def)
    print("dataStr =", dataStr)
    local result = ModEditorMgr:requestCreateItem(dataStr, fileName)
    if result then
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "craft" then
    staDeitorType = 4
    if modeditor.config.craft[1].Attr[1].CurVal.id == 0 then
      MessageBox(4, GetS(1239))
      return false
    end
    local hasMaterial = false
    for k, v in pairs(modeditor.config.craft[1].Attr[4].CurVal) do
      if 0 < v.id then
        hasMaterial = true
        break
      end
    end
    if not hasMaterial then
      MessageBox(4, GetS(1240))
      return false
    end
    isCreate = ModEditorMgr:getCraftingDefById(CurrentEditDef.ID) == nil
    local def
    if isCreate or CurEditorIsCopied then
      if CurEditorIsCopied then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        def = ModEditorMgr:addCraftingDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
        createplugin = true
      else
        def = ModEditorMgr:addCraftingDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        def.ModDescInfo.filename = fileName
        isCreate = true
      end
    else
      def = CurrentEditDef
    end
    if def == nil then
      return false
    end
    local dataStr = NewSingleEditorSave(def)
    local result = ModEditorMgr:requestCreateCrafting(dataStr, fileName)
    if result then
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "furnace" then
    staDeitorType = 5
    if modeditor.config.furnace[1].Attr[1].CurVal.id == 0 then
      MessageBox(4, GetS(1249))
      return false
    end
    isCreate = ModEditorMgr:getFurnaceDefById(CurrentEditDef.ID) == nil
    local def
    if isCreate or CurEditorIsCopied then
      if CurEditorIsCopied then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        def = ModEditorMgr:addFurnaceDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
        createplugin = true
      else
        def = ModEditorMgr:addFurnaceDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        def.ModDescInfo.filename = fileName
        isCreate = true
      end
    else
      def = CurrentEditDef
    end
    if def == nil then
      return false
    end
    local dataStr = NewSingleEditorSave(def)
    local result = ModEditorMgr:requestCreateFurnace(dataStr, fileName)
    if result then
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "plot" then
    staDeitorType = 6
    isCreate = ModEditorMgr:getNpcPlotDefById(CurrentEditDef.ID) == nil
    local def
    if isCreate or CurEditorIsCopied then
      if CurEditorIsCopied or fileName == "" then
        fileName = tostring(os.time())
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        def = ModEditorMgr:addNpcPlotDefEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
        createplugin = true
      else
        def = ModEditorMgr:addNpcPlotDef(CurrentEditDef.ID, CurEditorIsCopied)
      end
      if def and def.ID and CurrentEditDef.ID then
        CopyPluginDeveloperForPlugin(CurrentEditDef.ID, def.ID)
        def.ModDescInfo.filename = fileName
        isCreate = true
      end
    else
      def = CurrentEditDef
    end
    if def == nil then
      return false
    end
    modeditor.config.plot[1].Attr[1].CurVal = GetInst("SingleEditorFrameManager"):getWidgetsText("singleEditorFrameBaseSetNPCPlotNameEditEdit")
    Log("LLTODO:SavePlot:")
    local dataStr = NewSingleEditorSave(def)
    local result = ModEditorMgr:requestCreatePlot(dataStr, fileName)
    if result then
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
      ModEditorMgr:ReLoadNpcPlotMod()
      if NpcTalk_IsSavePlotWhenDeleteTask() then
        Log("SavePlotWhenDeleteTask_111:")
        NpcTalk_InitIsSavePlotWhenDeleteTaskFlag()
        return true
      end
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  elseif CurEditorClass == "store" then
    staDeitorType = 7
    if NpcStore.iShopID == 0 then
      local fileName = tostring(os.time())
      local author = CurrentEditDef.ModDescInfo.author
      NpcStore.sInnerKey = CurrentEditDef.ModDescInfo.author .. CurrentEditDef.ModDescInfo.uuid .. CurrentEditDef.ModDescInfo.filename
      local npcID = CurrentEditDef.ID
      if npcID < 1000 then
        npcID = DefMgr:getNpcShopNpcRealId(NpcStore.sInnerKey, npcID)
      end
      local shopid = ModEditorMgr:createNpcShop(npcID, NpcStore.sShopName, NpcStore.sShopDesc, fileName, NpcStore.sInnerKey)
      print("create npcshop shopid = " .. shopid, npcID)
      NpcStore.iShopID = shopid
      NpcStore.iNpcID = npcID
      NpcStore.EnglishName = fileName
      local dataStr = toJsonData(NpcStore)
      if 0 < #NpcStore.shopItemMap then
        ModEditorMgr:setNpcShopInfo(NpcStore.iShopID, dataStr)
      end
      CurrentEditDef.EnglishName = fileName
      local result = ModEditorMgr:requestCreateShop(dataStr, fileName)
      if result then
        success = true
        isCreate = true
      else
        ShowGameTips(GetS(21740), 3)
        return false
      end
    else
      local dataStr = toJsonData(NpcStore)
      ModEditorMgr:setNpcShopInfo(NpcStore.iShopID, dataStr)
      local result = ModEditorMgr:requestCreateShop(dataStr, NpcStore.EnglishName)
      if result then
        ShowGameTips(GetS(21741), 3)
        success = true
        ChangeSingleEditor2Tab(5)
      end
    end
    SetSingleEditorFrame("actor", CurrentEditDef, NpcStore.iNpcID == 4000 and true or false)
    ChangeSingleEditor2Tab(5)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameDelBtn", false)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSortBtn", false)
    return true
  elseif CurEditorClass == "status" then
    staDeitorType = 8
    isCreate = ModEditorMgr:getStatusDefById(CurrentEditDef.ID) == nil
    local def = {}
    if isCreate or CurEditorIsCopied then
      fileName = tostring(os.time())
      local oldID = CurrentEditDef.ID
      local statusID = 0
      if curedituuid == ModMgr:getMapDefaultModUUID() and NewInterfaceEditPlugin then
        statusID = ModEditorMgr:createStatusEx(CurrentEditDef.ID, CurEditorIsCopied, fileName)
      else
        statusID = ModEditorMgr:createStatus(CurrentEditDef.ID, CurEditorIsCopied, fileName)
      end
      createplugin = true
      if statusID == 0 then
        return false
      end
      CurrentEditDef = ModEditorMgr:getStatusDefById(statusID)
      CopyPluginDeveloperForPlugin(oldID, CurrentEditDef.ID + 1)
      def = CurrentEditDef
      def.ID = statusID
      def.EnglishName = fileName
      def.ModDescInfo.filename = fileName
      isCreate = true
    else
      CurrentEditDef = ModEditorMgr:getStatusDefById(CurrentEditDef.ID)
      def = CurrentEditDef
      if fileName == "" then
        fileName = def.EnglishName ~= "" and def.EnglishName or def.ModDescInfo.filename
      end
      if def.EnglishName == "" then
        def.EnglishName = fileName
        def.ModDescInfo.filename = fileName
      end
    end
    local dataStr = NewSingleEditorSave(def)
    ModEditorMgr:setStatusInfo(def.ID, dataStr)
    local result = ModEditorMgr:requestCreateStatus(dataStr, def.EnglishName)
    if result then
      success = true
      if isCreate or CurEditorIsCopied then
        def.EnglishName = fileName
      end
      if CurEditorIsCopied then
        CurrentEditDef = def
        CurEditorIsCopied = false
      end
      if NpcTalk_IsSavePlotWhenDeleteTask() then
        Log("SavePlotWhenDeleteTask_111:")
        NpcTalk_InitIsSavePlotWhenDeleteTaskFlag()
        return true
      end
      if not dontShowTip then
        ShowGameTips(GetS(3940), 3)
      end
    else
      ShowGameTips(GetS(3941), 3)
    end
  end
  if isCreate then
    local componentType = CurEditorClass
    local editmode = 0
    local f1 = FrameStack.findLastFrame("MyModsEditorFrame")
    if f1 then
      editmode = f1.editmode
    end
    local preveditmode = 0
    local f0 = FrameStack.findLastFrameBefore("MyModsEditorFrame", f1)
    if f0 then
      preveditmode = f0.editmode
    end
    if editmode == 1 then
      f1.haveModified = true
    end
    ModEditorMgr:requestSaveUserModAllocatedId()
  else
    local editmode = 0
    local f1 = FrameStack.findLastFrame("MyModsEditorFrame")
    if f1 then
      editmode = f1.editmode
    end
    if editmode == 1 then
      f1.haveModified = true
    end
  end
  if success then
    if NewInterfaceEditPlugin then
      NewInterfaceEditPlugin = false
      local refparam = {
        type = CurEditorClass,
        id = CurrentEditDef.ID,
        uuid = curedituuid
      }
      if fileName then
        local modpkg = ModMgr:getModPkgByID(curedituuid)
        if modpkg then
          modpkg:parseNewPlugin(CurEditorClass, CurrentEditDef.ID, fileName, createplugin)
        end
      end
      if curedituuid == ModMgr:getMapDefaultModUUID() then
        ModMgr:FlushMapMod(curedituuid)
        if GetInst("PluginDataManager"):GetEditorFlag() == 2 then
          ModMgr:writeAllocatedIdJson()
        end
        if CurEditorClass == "block" then
          local CurGame = ClientGameMgr:getCurGame()
          if CurGame and CurGame.UpdateBlockMaterial then
            CurGame:UpdateBlockMaterial(CurrentEditDef.ID)
          end
        elseif CurEditorClass == "actor" or CurEditorClass == "item" then
          local actorid = CurrentEditDef.ID
          local objtype = CurEditorClass == "actor" and OBJ_TYPE_MONSTER or OBJ_TYPE_DROPITEM
          threadpool:delay(1, function()
            ReloadActor(actorid, objtype)
          end)
        end
      end
      GetInst("PluginDataManager"):RefreshEditPluginData(refparam)
      if not GetInst("MiniUIManager"):IsShown("ModsLibPkg") and not GetInst("MiniUIManager"):IsShown("ModsLib") and not dontClose and curedituuid ~= ModMgr:getUserDefaultModUUID() then
        ModEditorMgr:onleaveEditCurrentMod()
      end
    end
    DeveloperObjEditType = 0
    local ugcEditor = UGCModeMgr and UGCModeMgr:IsEditing() and UGCModeMgr:GetGameType() == UGCGAMETYPE_BUILD
    if not ugcEditor and ModsLib_IsShown() then
      if not dontClose then
        GetInst("SingleEditorFrameManager"):CloseUI()
        if getglobal("MyModsEditorFrame") then
          getglobal("MyModsEditorFrame"):Hide()
        end
        GetInst("MiniUIManager"):GetCtrl("ModsLib"):RefreshList()
        CloseAllDeveloperWindow()
        DeveloperPluginSwitchTab = true
      end
    elseif GetInst("SingleEditorFrameManager"):IsShown() then
      if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
        GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):SetTabDataByType()
      end
      if not dontClose and GetInst("SingleEditorFrameManager"):GetCtrl() then
        GetInst("SingleEditorFrameManager"):GetCtrl():SingleEditorFrameCloseBtn_OnClick(true)
      end
    end
  end
  if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() and GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):IsEditAfterCreate() then
    local filePath = CurEditorClass .. "/" .. fileName
    if CurEditorClass == "craft" then
      filePath = "crafting/" .. fileName
    end
    GetInst("ModsLibPkgManager"):SaveMd5AfterEdit(filePath)
  end
  if GetInst("MiniUIManager") and GetInst("SceneEditorMsgHandler") and GetInst("MiniUIManager"):IsShown("SceneEditorResourceMainFrame") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.switch_preview)
  end
  if success and (isCreate or CurEditorIsCopied) and GetInst("SceneEditorUIDataCenter") then
    GetInst("SceneEditorUIDataCenter"):SetNeedReLoadBackpack()
  end
  if IsUGCEditing and IsUGCEditing() then
    OnChangeResourceData()
  end
  if GetInst("MiniUIManager") and GetInst("SceneEditorMsgHandler") and GetInst("MiniUIManager"):IsShown("ResourceSidebar") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_sidebar_item)
  end
  if GetInst("MiniUIManager") and GetInst("SceneEditorMsgHandler") and GetInst("MiniUIManager"):IsShown("ResourceBagMain") then
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_resource_bag_item, {modEdit = isNewBtn})
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.update_shortcut_edit_item)
  end
  if GetInst("MiniUIManager") and GetInst("VisualCodeMsgHandler") then
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.UPDATE_CURRENT_MODIFY_PAGE_PLUGIN)
  end
  return true
end
