local SingleEditorFrameCtrl = ClassEx("SingleEditorFrameCtrl", ClassList.UIBaseCtrl)

function SingleEditorFrameCtrl:Create(param)
  return ClassList.SingleEditorFrameCtrl.new(param)
end

local tFuncMap = {
  SingleSelBtnTemplateDel_OnClick = {
    "SingleEditorFrameBaseSetCraftResultDelClick",
    "SingleEditorFrameBaseSetCraftToolDelClick",
    "SingleEditorFrameBaseSetCraftMaterial1DelClick",
    "SingleEditorFrameBaseSetCraftMaterial2DelClick",
    "SingleEditorFrameBaseSetCraftMaterial3DelClick",
    "SingleEditorFrameBaseSetCraftMaterial4DelClick",
    "SingleEditorFrameBaseSetCraftMaterial5DelClick",
    "SingleEditorFrameBaseSetCraftMaterial6DelClick",
    "SingleEditorFrameBaseSetFurnaceMaterialDelClick",
    "SingleEditorFrameBaseSetFurnaceResultDelClick"
  },
  SingleSelBtnTemplateNumLeftBtn_OnClick = {
    "SingleEditorFrameBaseSetCraftResultNumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftToolNumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial1NumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial2NumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial3NumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial4NumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial5NumLeftBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial6NumLeftBtnClick",
    "SingleEditorFrameBaseSetFurnaceMaterialNumLeftBtnClick",
    "SingleEditorFrameBaseSetFurnaceResultNumLeftBtnClick"
  },
  SingleSelBtnTemplateNumRightBtn_OnClick = {
    "SingleEditorFrameBaseSetCraftResultNumRightBtnClick",
    "SingleEditorFrameBaseSetCraftToolNumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial1NumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial2NumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial3NumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial4NumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial5NumRightBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial6NumRightBtnClick",
    "SingleEditorFrameBaseSetFurnaceMaterialNumRightBtnClick",
    "SingleEditorFrameBaseSetFurnaceResultNumRightBtnClick"
  },
  SingleSelBtnTemplate_OnClick = {
    "SingleEditorFrameBaseSetCraftResultBtnClick",
    "SingleEditorFrameBaseSetCraftToolBtnClick",
    "SingleEditorFrameBaseSetCraftMaterial1BtnClick",
    "SingleEditorFrameBaseSetCraftMaterial2BtnClick",
    "SingleEditorFrameBaseSetCraftMaterial3BtnClick",
    "SingleEditorFrameBaseSetCraftMaterial4BtnClick",
    "SingleEditorFrameBaseSetCraftMaterial5BtnClick",
    "SingleEditorFrameBaseSetCraftMaterial6BtnClick",
    "SingleEditorFrameBaseSetFurnaceMaterialBtnClick",
    "SingleEditorFrameBaseSetFurnaceResultBtnClick"
  },
  SingleEditorFrameSortBtn_OnClick = {
    "SingleEditorFrameSortBtnClick"
  },
  SingleEditorFrameSaveForNewBtn_OnClick = {
    "SingleEditorFrameSaveForNewBtnClick"
  },
  SingleEditorFrameResetBtn_OnClick = {
    "SingleEditorFrameResetBtnClick"
  },
  SingleEditorFrameDelBtn_OnClick = {
    "SingleEditorFrameDelBtnClick"
  },
  SetStatusSelModelBtnClick = {
    "SingleEditorFrameBaseSetStatusSelModelBtn1BtnClick",
    "SingleEditorFrameBaseSetStatusSelModelBtn2BtnClick",
    "SingleEditorFrameBaseSetStatusSelModelBtn3BtnClick"
  },
  StatusShowBtnClick = {
    "SingleEditorFrameBaseSetStatusShowBtnClick"
  },
  SwitchOwerModleBtnClick = {
    "SingleEditorFrameSwitchOverBtnClick"
  },
  NewEditorSliderTemplateLeftBtn_OnClick = {
    "SingleEditorFrameBaseSetCraftProdNumLeftBtnClick",
    "SingleEditorFrameBaseSetFurnaceHeatLeftBtnClick",
    "SingleEditorFrameBaseSetFurnaceBurnTimeLeftBtnClick",
    "SingleEditorFrameBaseSetFurnaceProvideHeatLeftBtnClick",
    "SingleEditorFrameBaseSetCommonModelScaleLeftBtnClick"
  },
  NewEditorSliderTemplateRightBtn_OnClick = {
    "SingleEditorFrameBaseSetCraftProdNumRightBtnClick",
    "SingleEditorFrameBaseSetFurnaceHeatRightBtnClick",
    "SingleEditorFrameBaseSetFurnaceBurnTimeRightBtnClick",
    "SingleEditorFrameBaseSetFurnaceProvideHeatRightBtnClick",
    "SingleEditorFrameBaseSetCommonModelScaleRightBtnClick"
  },
  NewEditorSelBtnTemplate_OnClick = {
    "SingleEditorFrameBaseSetCommonSelModelBtn1BtnClick",
    "SingleEditorFrameBaseSetCommonSelModelBtn2BtnClick",
    "SingleEditorFrameBaseSetCommonSelModelBtn3BtnClick"
  },
  EditorSwitchOnClick = {
    "SingleEditorFrameBaseSetFurnaceCanBurnBtnClick"
  }
}
local tNeedTextSaveWhenClose = {
  "singleEditorFrameBaseSetNPCPlotNameEditEdit",
  "singleEditorFrameBaseSetStoreNameEditEdit",
  "singleEditorFrameBaseSetStoreDescEditEdit",
  "singleEditorFrameBaseSetStatusNameEdit",
  "singleEditorFrameBaseSetCommonNameEdit",
  "singleEditorInteractionDialogueEdit"
}

function SingleEditorFrameCtrl:Init(param)
  self.define.SingleEditorTabMax = 8
  self.define.m_SingleEditorFrame_leftframeInfo = {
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
  self.define.EditClass = {
    Block = "block",
    Item = "item",
    Actor = "actor",
    Craft = "craft",
    Furnace = "furnace",
    Plot = "plot",
    Status = "status",
    Store = "store"
  }
  self.define.m_oldmolde = false
  self.define.m_checkGlobalScript = true
  self.define.m_checkGlobalTrigger = true
  self.define.showTrigger = true
  self.define.isPluginPackage = false
  self.define.newToolBtnId = -1
  for key, value in pairs(tFuncMap) do
    if self[key] and type(self[key]) == "function" then
      for i = 1, #value do
        local otherFuncName = value[i]
        self[otherFuncName] = self[key]
      end
    end
  end
  self.define.MORE_OPTTYPE = {AVAILABLELIST = 1, BINDED = 2}
end

function SingleEditorFrameCtrl:Start()
  self.view:InitView()
  self.view:ViewOnLoadFunction()
end

function SingleEditorFrameCtrl:Refresh()
  self.super.Refresh(self)
  local params = self.model:GetIncomingParam()
  ModelRelevantID = params.ModelRelevantID
  ModelRelevantName = params.ModelRelevantName
  CurrentEditDef = params.CurrentEditDef
  CurEditorIsCopied = params.CurEditorIsCopied
  CurEditorClass = params.CurEditorClass
  self.define.showTrigger = params.CurEditorShowTrigger
  self.define.isPluginPackage = false
  if params.ModPaketID and params.ModPaketID ~= "" then
    self.define.isPluginPackage = true
  end
  GetFeatureTable().TempForeignIds = {}
  self.define.m_checkGlobalScript = true
  self.define.m_checkGlobalTrigger = true
  self.view:setModPaketID(params.ModPaketID or "")
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_PACK then
    LoadPackItemListData()
  end
  if not (TempActorInfoForNpcShop and TempActorInfoForNpcShop.remember) or TempActorInfoForNpcShop.remember ~= 1 then
    modeditor.Init(CurEditorClass, CurrentEditDef)
  end
  self.view:SetSingleEditorFrameCommon(CurEditorClass)
  if CurEditorClass == "actor" then
    self:NewEditorFeatureInit()
    interactData.monsterId = CurrentEditDef.ID
    interactData.Dialogue = CurrentEditDef.Dialogue
  elseif CurEditorClass == "item" then
    if CurrentEditDef.Type == ITEM_TYPE_EQUIP then
      self:EquipEffectDataInit()
    else
      self:NewEditorFeatureItemSkillInit()
    end
  elseif CurEditorClass == "status" then
    self:NewEditorStatusEffectInit()
  end
  if CurEditorClass == "item" then
    local physicsActorDef = PhysicsActorCsv:get(CurrentEditDef.ID)
    if physicsActorDef then
      local MatID = physicsActorDef.MaterialID
      CurrentEditMatDef = DefMgr:getPhysicsMaterialDef(MatID)
    end
  end
  self.view:ShowAutoNameTips(false)
  self.view:SetSingleEditorTabFrame(CurEditorClass, self.define.showTrigger)
  self.view:UpdateSingleEditorBaseSet()
  self.view:ChangeSingleEditor2Tab(CurTabIndex)
  if CurEditorClass == "actor" then
    self:reloadActorJsonInfo()
  end
  if not self.view.widgets.singleEditorInteraction:isVisible() then
    SetModBoxsDeals(false)
  end
  self:RestView()
  if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
    self.view.widgets.singleEditorFrameResetBtn:setVisible(false)
    self.view.widgets.singleEditorFrameSaveForNewBtn:setVisible(false)
  end
  local firstopen = GetIWorldConfig():getGameData("FirstOpenModsFrame")
  if firstopen == 0 and self.define.showTrigger == false and ClientCurGame and ClientCurGame:isInGame() then
    self:SingleEditorFrameHelpBtn_OnClick()
    GetIWorldConfig():setGameData("FirstOpenModsFrame", 1)
  end
  self:RefreshTag()
  self:SingleEditorInteraction_OnShow()
  self:SingleEditorFrameBaseSetStore_OnShow()
  local widgetVisible = GetInst("SingleEditorFrameManager").widgetVisible
  if widgetVisible then
    for widgetName, widgetV in pairs(widgetVisible) do
      if self.view.widgets[widgetName] then
        self.view.widgets[widgetName]:setVisible(widgetV)
      end
    end
    GetInst("SingleEditorFrameManager").widgetVisible = {}
  end
  GetInst("AIEditorInterface"):StandReportEventEnter("CREATURE_PAGE", "-", "view", {
    standby2 = GetInst("PluginDataManager"):GetEditorPath()
  })
end

function SingleEditorFrameCtrl:ChangeSingleEditor2Tab_Ctrl(tableindex)
  self.view:ChangeSingleEditor2Tab(tableindex)
end

function SingleEditorFrameCtrl:Reset()
  self.super.Reset(self)
  if GetInst("MiniUIManager"):IsShown("ModsLibPkgAutoGen") then
    local enterType = GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):GetEnterType()
    GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):RefreshTabTag(enterType, CurTabIndex)
  end
  local t = modeditor.config[CurEditorClass]
  local redtag = self.view.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. #t - 1 .. ".RedTag")
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(false, redtag)
  local modelView = self.view.editorModelView
  local modelViewOri = modelView:getOrInitModelView()
  local actorBody = modelViewOri:getActorBody(0)
  actorBody = tolua.cast(actorBody, "ActorBody")
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelViewOri:detachActorBody(actorBody)
    else
      actorBody:detachUIModelView(modelViewOri)
    end
  end
  modelViewOri:setRotateSpeed(0)
  CurTabIndex = 1
  self.view:ShowAutoNameTips(false)
  self:SingleEditorInteraction_OnHide()
  self:SingleEditorFrameBaseSetStore_OnHide()
  for i = 1, #tNeedTextSaveWhenClose do
    local widgetName = tNeedTextSaveWhenClose[i]
    if self.view.widgets[widgetName] then
      local text = self.view.widgets[widgetName]:getText()
      GetInst("SingleEditorFrameManager"):saveWidgetsText(widgetName, text)
    end
  end
end

function SingleEditorFrameCtrl:EquipEffectDataInit()
  t_CurSelectedFeature = {}
  local def = CurrentEditDef
  if def.Type == ITEM_TYPE_EQUIP then
    local equipDef = ModEditorMgr:getItemEquipDefById(def.ID)
    if equipDef then
      for i = 1, MAX_EQUIP_EFFECT_COUNT do
        if equipDef.EffInfo[i - 1].CopyID > 0 then
          local effInfo = {}
          effInfo.CopyID = equipDef.EffInfo[i - 1].CopyID
          effInfo.Value = {}
          for j = 1, 5 do
            effInfo.Value[j] = equipDef.EffInfo[i - 1].Value[j - 1]
          end
          local params = GetInst("ModsLibDataManager"):GetStatusEffectInitParams(effInfo)
          if params then
            table.insert(t_CurSelectedFeature, params)
          end
        end
      end
    end
  end
end

function SingleEditorFrameCtrl:NewEditorStatusEffectInit()
  t_CurSelectedFeature = {}
  if CurrentEditDef then
    local def = CurrentEditDef
    for i = 1, MAX_BUFF_ATTRIBS do
      local info = def.Status.EffInfo[i - 1]
      if info.CopyID == 0 then
        break
      end
      local effInfo = {
        CopyID = info.CopyID,
        Value = {}
      }
      for j = 1, 5 do
        table.insert(effInfo.Value, info.Value[j - 1])
      end
      local params = GetInst("ModsLibDataManager"):GetStatusEffectInitParams(effInfo)
      if params then
        table.insert(t_CurSelectedFeature, params)
      end
    end
  end
end

function SingleEditorFrameCtrl:rememberActorJsonInfo()
  TempActorInfoForNpcShop = {}
  TempActorInfoForNpcShop.remember = 1
  TempActorInfoForNpcShop.ResetEditorName = self.view.widgets.singleEditorFrameBaseSetCommonNameEdit:getText()
  TempActorInfoForNpcShop.ResetEditorDesc = SingleEditDesc
  TempActorInfoForNpcShop.ModelRelevantID = ModelRelevantID
  TempActorInfoForNpcShop.ModelRelevantName = ModelRelevantName
  TempActorInfoForNpcShop.FeatureList = deep_copy_table(t_CurSelectedFeature)
end

function SingleEditorFrameCtrl:reloadActorJsonInfo()
  if TempActorInfoForNpcShop and TempActorInfoForNpcShop.remember == 1 then
    t_CurSelectedFeature = deep_copy_table(TempActorInfoForNpcShop.FeatureList)
    self.view:SetBaseByReloadActor(TempActorInfoForNpcShop)
    TempActorInfoForNpcShop = {}
  end
end

function SingleEditorFrameCtrl:NewEditorFeatureItemSkillInit()
  t_CurSelectedFeature = {}
  local all_item_skill = {}
  local jsonStr = ModEditorMgr:getItemAllSkillString(CurrentEditDef.ID)
  if jsonStr ~= "" then
    all_item_skill = ItemSkillTable.loadAllToEditTable(JSON:decode(jsonStr))
  end
  for i = 1, #all_item_skill do
    local feature_item_name = all_item_skill[i].name
    local feature_item = ItemSkillTable[feature_item_name]
    if feature_item ~= nil and (feature_item.Class == 1 or feature_item.Class == 2) then
      table.insert(t_CurSelectedFeature, all_item_skill[i])
    end
  end
end

function SingleEditorFrameCtrl:NewEditorFeatureInit()
  t_CurSelectedFeature = {}
  local all_ai = {}
  local jsonStr = ModEditorMgr:getMonsterAllAIString(CurrentEditDef.ID)
  if jsonStr == "" then
    all_ai = AIConfig.GetAllDefaultAI(CurrentEditDef.ID)
  else
    all_ai = JSON:decode(jsonStr)
  end
  print("--------------all_ai")
  print(all_ai)
  for i = 1, #all_ai do
    local feature_item_name = all_ai[i].name
    local feature_item = OpenAiTable[feature_item_name]
    if feature_item ~= nil and feature_item.Class == 3 and (feature_item_name ~= "compose_item" or GetCraftDef(all_ai[i].craft_id) ~= nil) then
      table.insert(t_CurSelectedFeature, all_ai[i])
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab1Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(1)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab2Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(2)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab3Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(3)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab4Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(4)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab5Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(5)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab6Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(6)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab7Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(7)
end

function SingleEditorFrameCtrl:SingleEditorFrameTabFrameSingleEditorTab8Click(obj, context)
  self:SingleEditorTabBtnTemplate_OnClick(8)
end

function SingleEditorFrameCtrl:SingleEditorTabBtnTemplate_OnClick(tabIndex)
  if self.define.isPluginPackage and tabIndex == self.define.newToolBtnId then
    ShowGameTips(GetS(3460))
    return
  end
  if self.define.m_oldmolde then
    self.define.m_oldmolde = false
    self.view:UpdateLeftTabFrameName()
    self.view:resetView()
  end
  self.view:ChangeSingleEditor2Tab(tabIndex)
end

function SingleEditorFrameCtrl:SingleEditorFrameCloseBtnClick(obj, context)
  self:SingleEditorFrameCloseBtn_OnClick()
end

function SingleEditorFrameCtrl:SingleEditorFrameCloseBtn_OnClick(fromSave)
  self.view:CloseAIEditorEntrance()
  if self.define.m_oldmolde then
    self.define.m_oldmolde = false
    self.view:UpdateLeftTabFrameName()
    self.view:resetView()
  end
  if CurEditorClass == "store" then
    SetSingleEditorFrame("actor", CurrentEditDef)
    self.view:ChangeSingleEditor2Tab(5)
    self.view.widgets.singleEditorFrameDelBtn:setVisible(false)
    self.view.widgets.singleEditorFrameSortBtn:setVisible(false)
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
    if CurWorld then
      if FrameStack.findLastFrame("ModsLib") then
        GetInst("UIManager"):Open("ToolModeFrame")
        if not GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
          ModsLib_OnLeave()
          FrameStack.remove(FrameStack.findLastFrame("ModsLib"))
        end
      else
        local ugcEditor = UGCModeMgr and UGCModeMgr:IsEditing()
        if ugcEditor and ModMgr:getMapDefaultModUUID() == ModEditorMgr:getCurrentEditModUuid() and not GetInst("MiniUIManager"):IsShown("ModsLib") then
          ModEditorMgr:onleaveEditCurrentMod()
        end
      end
      if getglobal("MyModsEditorFrame") then
        getglobal("MyModsEditorFrame"):Hide()
      end
    end
    SetModBoxsDeals(true)
  end
  CloseAllDeveloperWindow()
  DeveloperPluginSwitchTab = true
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.OPEN_MOUSE_WHEEL_EVENT, true)
end

function SingleEditorFrameCtrl:SingleEditorFrameHelpBtnClick(obj, context)
  self:SingleEditorFrameHelpBtn_OnClick()
end

function SingleEditorFrameCtrl:SingleEditorFrameHelpBtn_OnClick()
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
    },
    {
      editclass = "status",
      title = 25499,
      content = 25500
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

function SingleEditorFrameCtrl:SingleEditorFrameItemEditBtn_OnClick(obj, context)
  local data = obj:getParent():getCustomData()
  local UserData0
  if type(data) == "table" then
    if data.ID then
      CurEditFeatureIndex = data.ID
    end
    if data.UserData then
      UserData0 = data.UserData[1]
    end
  else
    CurEditFeatureIndex = tonumber(data)
  end
  if CurEditorClass == "plot" then
    NpcTask_OpenEditFrame(CurEditFeatureIndex)
  elseif CurEditorClass == "store" then
    GetInst("MiniUIManager"):OpenUI("ActorShopItemDetail", "miniui/miniworld/ugc_actorShopItemDetail", "ActorShopItemDetailAutoGen", {curIndex = CurEditFeatureIndex})
  else
    if CurTabIndex == 5 then
      local shopID = UserData0
      ShowSingleEditorNPCStoreItemSet(CurEditFeatureIndex, shopID)
      self.view.savefornewbtn:setVisible(false)
      self:ShowEditorInteractFrame(obj)
      return
    end
    GetInst("MiniUIManager"):OpenUI("FeatureEditFrame", "miniui/miniworld/ugc_featureedit", "FeatureEditFrameAutoGen")
  end
end

function SingleEditorFrameCtrl:ShowEditorInteractFrame(obj)
  local id
  local data = obj:getParent():getCustomData()
  local UserData0
  if type(data) == "table" then
    if data.ID then
      id = data.ID
    end
    if data.UserData then
      UserData0 = data.UserData[1]
    end
  else
    id = tonumber(data)
  end
  local typeInteract = interactData.GetType(id)
  if typeInteract == nil then
    Log("typeInteract is nil :ShowEditorInteractFrame()")
    return
  end
  if typeInteract == 1 then
    local plotDef = interactData.GetTaskOrPlotByIndex(id)
    if plotDef == nil then
      Log(" plotDef get is fail :ShowEditorInteractFrame()")
      return
    end
    local def = DefMgr:getNpcPlotDef(plotDef.ID)
    if CurrentEditDef and CurrentEditDef.gamemod and CurrentEditDef.gamemod:isExportMod() == true and plotDef and plotDef.gamemod and plotDef.gamemod:isExportMod() == false then
      ShowGameTips(GetS(33223), 3)
      return
    end
    SetSingleEditorFrame("plot", def)
    self.view:ChangeSingleEditor2Tab(1)
    Current_Edit_NpcPlot = def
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
    NpcTask_ReflashTask()
    CurEditFeatureIndex = TaskIndex
    NpcTask_OpenEditFrame(TaskIndex)
  end
  Log("\228\186\146\229\138\168\229\138\159\232\131\189\231\188\150\232\190\145\230\140\137\233\146\174\230\142\165\229\143\163\231\130\185\229\135\187\239\188\154" .. id)
end

function SingleEditorFrameCtrl:SingleEditorFrameItemPackageEditBtn_OnClick(obj, context)
  local id
  local data = obj:getParent():getCustomData()
  local UserData0
  if type(data) == "table" then
    if data.ID then
      id = data.ID
    end
    if data.UserData then
      UserData0 = data.UserData[1]
    end
  else
    id = tonumber(data)
  end
  if id then
    self.view:UpdateSingleEditorPackageItem(id)
  end
end

function SingleEditorFrameCtrl:OpenStore_SwitchBtn_OnMouseUp(obj, context)
  local switchBtnC = obj:getController("c1")
  if not switchBtnC then
    return
  end
  local preStatus = switchBtnC:getSelectedIndex()
  if preStatus == 1 then
    self.view:OpenStore_SwitchBtn_SetState("singleEditorInteractionItem0SwitchBtn", false)
  else
    self.view:OpenStore_SwitchBtn_SetState("singleEditorInteractionItem0SwitchBtn", true)
  end
end

function SingleEditorFrameCtrl:NewEditorSliderTemplateLeftBtn_OnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  if not index then
    return
  end
  local grip = obj:getParent():getChild("Bar"):getChild("grip")
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  showValue = showValue - t.Step
  local Bar = obj:getParent():getChild("Bar")
  local min = Bar:getMin()
  local max = Bar:getMax()
  if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
    return
  end
  Bar:setValue(showValue)
  self:NewEditorSliderTemplateBar_OnValueChanged(Bar)
end

function SingleEditorFrameCtrl:NewEditorSliderTemplateBar_OnValueChanged(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  if not index then
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local min = obj:getMin()
  local max = obj:getMax()
  local value = obj:getValue()
  local grip = obj:getChild("grip")
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  if math.abs(value - showValue) - t.Step >= -1.0E-6 then
    local nStep = math.floor(math.abs(value - showValue) / t.Step + 0.5)
    if nStep <= 0 then
      return
    end
    if value < showValue then
      nStep = -1 * nStep
    end
    local newShowVal = showValue + nStep * t.Step
    if 1.0E-6 < min - newShowVal or 1.0E-6 < newShowVal - max then
      return
    end
    grip:setCustomData(newShowVal)
    self.view:NewEditorSliderTemplateBar_UI(obj)
  end
end

function SingleEditorFrameCtrl:NewEditorSliderTemplateRightBtn_OnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  if not index then
    return
  end
  local grip = obj:getParent():getChild("Bar"):getChild("grip")
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local showValue = grip:getCustomData()
  if not showValue then
    showValue = tonumber(t.CurVal)
    grip:setCustomData(showValue)
  end
  showValue = showValue + t.Step
  local Bar = obj:getParent():getChild("Bar")
  local min = Bar:getMin()
  local max = Bar:getMax()
  if 1.0E-6 < min - showValue or 1.0E-6 < showValue - max then
    return
  end
  Bar:setValue(showValue)
  self:NewEditorSliderTemplateBar_OnValueChanged(Bar)
end

function SingleEditorFrameCtrl:NewEditorSliderTemplateRichName_OnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  if not index then
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if t.MoustOverTip then
    local tip = GetS(t.MoustOverTip)
    local tipFrame = obj:getParent():getChild("NameTip")
    local tipFrameText = tipFrame:getChild("Text")
    self.view:SetAutoNameTips(tipFrame)
    if tipFrame:isVisible() then
      tipFrame:setVisible(false)
    else
      tipFrame:setVisible(true)
      tipFrameText:setText(GenerateUBBStr(tip))
    end
  end
end

function SingleEditorFrameCtrl:ModsLibRadioBtnTemplate_OnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  if not index then
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if not t then
    return
  end
  local clientId = tonumber(obj:getCustomData())
  local list, btntick = t.Options
  for i = 1, #list do
    btntick = obj:getParent():getChildByPath("Btn" .. i .. ".Tick")
    if not btntick then
      break
    end
    if i == clientId then
      t.CurVal = i
      btntick:setVisible(true)
    else
      btntick:setVisible(false)
    end
  end
  if t.Func then
    local bContrl, contrltype = false
    if t.ContrlDefault then
      bContrl = true
    end
    if bContrl and t.CurVal == t.ContrlDefault() then
      contrltype = "add"
    else
      contrltype = "remove"
    end
    t.Func(contrltype, false, bContrl)
  end
  self.view:UpdateSingleEditorAttr()
end

function SingleEditorFrameCtrl:NewSingleOptionBtnTemplate_OnClick(obj, context)
  local index = tonumber(obj:getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  self.CurEditorUI = obj
  if t.Type == "Option" then
    SetEditorOptionFrame(t.Options, GetS(t.Name_StringID), GetS(t.Desc_StringID))
  elseif t.Type == "PlotConditionTask" then
    NpcTalk_OpenTaskSelectOptionFrame(t)
  elseif t.Type == "PlotTalk" then
    if t.Dialogues and not next(t.Dialogues) then
      t.Dialogues[1] = {
        ID = 1,
        Text = "",
        MultiLangText = "",
        Action = 1,
        Sound = "",
        Effect = "",
        Answers = {
          {Text = "", FuncType = 1},
          {Text = "", FuncType = 1},
          {Text = "", FuncType = 1},
          {Text = "", FuncType = 1}
        }
      }
    end
    GetInst("NpcTalkManager"):OpenNpcTakSetFrame(t.Dialogues, 1)
  elseif t.Type == "MultiOption" then
    self:SetEditorMultiOptionFrame(t.GetOptions(), GetS(t.Name_StringID), GetS(t.Desc_StringID), t.CurVal)
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetCraftTypeBtnClick(obj, context)
  self:NewEditorOptionTemplateBtn_OnClick(obj, context)
end

function SingleEditorFrameCtrl:NewEditorOptionTemplateBtn_OnClick(obj, context)
  self.CurEditorUI = obj
  local index = tonumber(obj:getParent():getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if t.Type == "Option" then
    SetEditorOptionFrame(t.Options, GetS(t.Name_StringID), GetS(t.Desc_StringID))
  elseif t.Type == "MultiOption" then
    self:SetEditorMultiOptionFrame(t.GetOptions(), GetS(t.Name_StringID), GetS(t.Desc_StringID), t.CurVal)
  end
  if t.Type == "PhysxOption" then
    ShowPhysxMatOptionFrame()
  end
end

function SingleEditorFrameCtrl:SetEditorMultiOptionFrame(options, title, desc, vals)
  local function callBack(strType, optionIds)
    if strType == "ok" then
      if GetInst("SingleEditorFrameManager"):IsShown() then
        GetInst("SingleEditorFrameManager"):GetCtrl():OnCurEditorUICallBack("multioptionok", optionIds)
      end
      local t_Ai = {
        {name = "look_idle", priority = 6},
        {
          name = "setImmuneToFire",
          type = 1
        }
      }
      modeditor.config.actor[2].Attr[8].Save(modeditor.config.actor[2].Attr[8], t_Ai)
    end
  end
  
  local param = {}
  param.callBack = callBack
  param.optionList = options
  param.titleStr = title
  param.descStr = desc
  param.values = vals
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
  GetInst("MiniUIManager"):OpenUI("MultiOptionFrame", "miniui/miniworld/ugc_multioption", "MultiOptionFrameAutoGen", param)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplateDel_OnClick(obj, context)
  self.view:SingleSelBtnTemplateDel_UI(obj)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplateNumLeftBtn_OnClick(obj, context)
  self.view:SingleSelBtnTemplateNumLeftBtn_UI(obj)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplateNumRightBtn_OnClick(obj, context)
  self.view:SingleSelBtnTemplateNumRightBtn_UI(obj)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplateNumValEditBtnClick(obj, context)
  local valEdit = obj:getParent():getChild("ValEdit")
  local val = obj:getParent():getChild("Val")
  local curVal = val:getText()
  valEdit:setVisible(true)
  valEdit:setFocus(true)
  valEdit:setText(curVal)
  obj:setVisible(false)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplateNumValEditLostFocus(obj, context)
  self.view:SingleSelBtnTemplateNumValEditorValChange(obj)
  obj:setVisible(false)
  local valEditBtn = obj:getParent():getChild("ValEditBtn")
  valEditBtn:setVisible(true)
end

function SingleEditorFrameCtrl:SingleSelBtnTemplate_OnClick(obj, context)
  self.CurEditorUI = obj:getParent()
  local data = obj:getParent():getCustomData()
  local index
  local btnIdx = 0
  if type(data) == "table" then
    index = data.ID
    btnIdx = data.UserData[1]
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  Log("index = " .. index)
  if t.ENName then
    if CurEditorClass == "craft" then
      if t.ENName == "ResultID" then
        local materialDef = ItemDefCsv:get(t.CurVal.id)
        if not CurEditorIsCopied and 0 >= CurrentEditDef.CopyID then
          ShowGameTips(GetS(1568), 3)
        else
          SetChooseOriginalFrame("craftresult", function(...)
            self:OnCurEditorUICallBack(...)
          end)
        end
      elseif t.ENName == "MaterialID" then
        SetChooseOriginalFrame("craftmaterial", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      elseif t.ENName == "craft_tool" then
        SetChooseOriginalFrame("craft_tool", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      end
    elseif CurEditorClass == "furnace" then
      if t.ENName == "MaterialID" then
        local materialDef = ItemDefCsv:get(t.CurVal.id)
        if not CurEditorIsCopied and 0 >= CurrentEditDef.CopyID then
          ShowGameTips(GetS(1569), 3)
        else
          SetChooseOriginalFrame("furnacematerial", function(...)
            self:OnCurEditorUICallBack(...)
          end)
        end
      elseif t.ENName == "Result" then
        SetChooseOriginalFrame("furnaceresult", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      end
    elseif CurEditorClass == "plot" then
      if t.ENName == "Icon" then
        Log("ENName = Icon:")
        UpdateEditorTypeByPkg(7)
        SetChooseOriginalFrame("PlotIcon", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      elseif t.ENName == "InteractID" then
        Log("ENName = InteractID:")
        SetChooseOriginalFrame("PlotInteractID", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      elseif t.ENName == "ItemID" then
        SetChooseOriginalFrame("PlotItemID", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      end
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFeatureHelpBtn_OnClick(obj, context)
  print("SingleEditorFeatureHelpBtn_OnClick:")
  print("CurTabIndex = ", CurTabIndex)
  self.view:SingleEditorFeatureHelpBtn_UI()
end

function SingleEditorFrameCtrl:SingleEditorFeatureOptionBtn_Click(obj, context)
  local uuid = ModEditorMgr:getCurrentEditModUuid()
  if not (ClientCurGame and ClientCurGame:isInGame() and UGCModeMgr and UGCModeMgr:IsUGCMode()) or uuid == ModMgr:getUserDefaultModUUID() then
    ShowGameTips(GetS(9400041))
    return
  end
  local attrTab = modeditor.config[CurEditorClass][CurTabIndex].Attr
  if type(attrTab) ~= "table" and #attrTab == 0 then
    return
  end
  local optionsTab = attrTab[1]
  if type(optionsTab) ~= "table" or type(optionsTab.Options) ~= "table" then
    return
  end
  local options = optionsTab.Options
  if #options < 2 then
    return
  end
  SetEditorOptionFrame(options, GetS(optionsTab.Name_StringID), GetS(optionsTab.Desc_StringID), "ActorAIConfigType")
  GetInst("AIEditorInterface"):StandReportEventEnter("CREATURE_PAGE", "AdvEdit", "click")
end

function SingleEditorFrameCtrl:FeatureOptionBtnClickCallback(index)
  local attrTab = modeditor.config[CurEditorClass][CurTabIndex].Attr
  if type(attrTab) ~= "table" or #attrTab == 0 then
    return
  end
  local optionsTab = attrTab[1]
  if type(optionsTab) ~= "table" or type(optionsTab.Options) ~= "table" then
    return
  end
  local options = optionsTab.Options
  if #options < 2 then
    return
  end
  if index < 1 or 2 < index then
    return
  end
  local item = options[index]
  local switch = UGCGetInst("UGCRemoteConfig"):GetBehaviorEditorModeEnableSwitch()
  local behaviorTreeEdit = item.Val == 2
  if not switch and behaviorTreeEdit then
    ShowGameTips(GetS(9400019))
    return
  end
  if not item then
    return
  end
  optionsTab.CurVal = item.Val
  self.view:UpdateNewSingleEditorActorFeature()
  SingleEditorFrameSaveBtn_OnClick(true)
  if CurrentEditDef then
    CurrentEditDef.AIConfigType = item.Val
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameSortBtn_OnClick(obj, context)
  self.view:SingleEditorFrameSortBtn_UI()
end

function SingleEditorFrameCtrl:SingleEditorFrameSaveForNewBtn_OnClick(obj, context)
  local isneweditmode = NewInterfaceEditPlugin
  local uuid = ModEditorMgr:getCurrentEditModUuid()
  CurEditorIsCopied = true
  ObjCloneFlag = true
  local issuccess = SingleEditorFrameSaveBtn_OnClick(false, true)
  ObjCloneFlag = false
  if not issuccess then
    return
  end
  local enterMod = FrameStack.cur() or {}
  GongNengFramePluginLibBtn_OnClick()
  if ClientCurGame and not ClientCurGame:isInGame() and not IsLobbyShown() then
    if enterMod.enterType and enterMod.enterType == 3 then
      return
    else
      ShowLobby()
    end
  elseif ClientCurGame and ClientCurGame:isInGame() then
    if isneweditmode then
      ModsLib_CloseClick()
      if uuid == ModMgr:getUserDefaultModUUID() then
        local modData = ModMgr:findModFromLibrary(uuid)
        local modDesc = ModMgr:getModDescByUUID(uuid)
        if modData and modDesc then
          ModEditorMgr:requestEditMod(modDesc, modData)
        end
      end
      ClientCurGame:setOperateUI(false)
      if CurMainPlayer and CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(false)
      end
    else
      MessageBox(MessageBoxType.pluginForce, GetS(33224), function()
        ModsLib_StartClick()
        if GetInst("SingleEditorFrameManager"):GetCtrl() then
          GetInst("SingleEditorFrameManager"):GetCtrl():SingleEditorFrameCloseBtn_OnClick()
        end
      end)
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameResetBtn_OnClick(obj, context)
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
  SetSingleEditorFrame(CurEditorClass, CurrentEditDef, CurEditorIsCopied, self.define.showTrigger)
end

function SingleEditorFrameCtrl:SingleEditorFrameDelBtn_OnClick(obj, context)
  local mapid = 0
  if PluginDeveloperGetMapID() then
    mapid = PluginDeveloperGetMapID()
  end
  MessageBox(1, GetS(21734), function(btn)
    if btn == "left" then
      if NpcStore.iShopID then
        ModEditorMgr:delModSlotFileById(SHOP_MOD, NpcStore.iShopID, mapid)
      end
      self:SingleEditorFrameCloseBtn_OnClick()
    end
  end)
end

function SingleEditorFrameCtrl:NewEditorModelViewRotateView_OnMouseDown(obj, context)
  local modelView = self.view.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  self.InitModelViewAngle = modelViewOri:getRotateAngle()
  self.ModelViewRotateViewStartPos = context:getInput():getPosition()
  context:captureTouch()
end

function SingleEditorFrameCtrl:NewEditorModelViewView_OnMouseMove(obj, context)
  if not self.ModelViewRotateViewStartPos or not self.InitModelViewAngle then
    return
  end
  local cur_pos = context:getInput():getPosition()
  self.view:NewEditorModelViewView_UI(self.ModelViewRotateViewStartPos.x, cur_pos.x, self.InitModelViewAngle)
end

function SingleEditorFrameCtrl:SingleEditorInteraction_OnShow()
  interactData.Init()
  local is_developer = g_DeveloperInfo
  if is_developer == nil then
    is_developer = AccountManager:dev_developer_info(uin) == ErrorCode.OK
  end
  self.view:UpdateSingleEditorInteraction(is_developer)
  self.view:InitNpcStoreDate(is_developer)
end

function SingleEditorFrameCtrl:SingleEditorInteraction_OnHide()
  interactData.Reset()
end

function SingleEditorFrameCtrl:UpdateNewSingleEditorActorFeatureCtrl()
  if CurEditorClass == "status" or CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    self.view:UpdateSingleEditor_Effect()
  else
    self.view:UpdateNewSingleEditorActorFeature()
  end
end

function SingleEditorFrameCtrl:NPCStoreAddItemBtn_OnClick(obj, context)
  self.view:NPCStoreAddItemBtn_OnClick_UI()
end

function SingleEditorFrameCtrl:SetStatusSelModelCallBack(param)
  if not param then
    return
  end
  local id = param.id
  local index = param.index
  local btn = param.btn
  if not (id and index) or not btn then
    return
  end
  local icon = btn:getChild("Icon")
  local bottomtext = btn:getChild("Bottomtext")
  local delBtn = btn:getChild("Del")
  local def, path
  local defId = id
  local attr = modeditor.config.status[1].Attr
  if index == 1 then
    def = DefMgr:getIconLibDef(tonumber(defId))
    if def and def.Type then
      local define = GetInst("ModsLibSelectorMgr").define
      local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
      path = "ui/" .. stateIconCfg.filePath[def.Type] .. "/" .. def.IconName .. ".png"
    end
  elseif index == 2 then
    def = DefMgr:getParticleDef(tonumber(defId))
    if def then
      path = "ui/particlesicons/" .. def.IconName .. ".png"
    end
  elseif index == 3 then
    def = DefMgr:getSoundDef(tonumber(defId))
    if def then
      path = "ui/sounds/" .. def.IconName .. ".png"
    end
  end
  if def and path then
    local iconName = def.Name or ""
    bottomtext:setText(iconName)
    icon:setIcon(path)
    icon:setSize(74, 74)
    if 1 < index then
      delBtn:setVisible(true)
    else
      delBtn:setVisible(false)
    end
    if attr and attr[index] and attr[index].Status_SetValue then
      attr[index]:Status_SetValue(defId)
    end
    if index == 3 and attr and attr[index] and attr[index].Status_SetSoundType then
      local loopTick = param.loopTick
      if loopTick then
        attr[index]:Status_SetSoundType(loopTick)
      end
    end
  elseif not def or not def.IconName then
    icon:setIcon("ui://common/common2/icon_add_green")
    icon:setSize(48, 48)
    bottomtext:setText("")
    delBtn:setVisible(false)
    if attr and attr[index] and attr[index].Status_SetValue then
      attr[index]:Status_SetValue(defId)
    end
    if index == 3 and attr and attr[index] and attr[index].Status_SetSoundType then
      local loopTick = param.loopTick
      if loopTick then
        attr[index]:Status_SetSoundType(loopTick)
      end
    end
  end
end

function SingleEditorFrameCtrl:DelStatusSelModelBtnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  local btn = obj:getParent()
  self:SetStatusSelModelCallBack({
    id = 0,
    index = index,
    btn = btn
  })
end

function SingleEditorFrameCtrl:SetStatusSelModelBtnClick(obj, context)
  local index = tonumber(obj:getParent():getCustomData())
  local btn = obj:getParent()
  
  local function callback(ret)
    if type(ret) == "table" and ret.id and ret.loopTick then
      self:SetStatusSelModelCallBack({
        id = ret.id,
        index = index,
        btn = btn,
        loopTick = ret.loopTick
      })
    else
      self:SetStatusSelModelCallBack({
        id = ret,
        index = index,
        btn = btn
      })
    end
  end
  
  local param = {
    useLibrary = 6,
    callback = callback,
    uiType = 1
  }
  if index == 1 then
    threadpool:work(function()
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(18, false)
      if strType == "ok" then
        callback(id)
      end
    end)
  elseif index == 2 then
    GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
  elseif index == 3 then
    param.ingorecustomautio = true
    GetInst("MiniUIManager"):OpenUI("SoundLibFrame", "miniui/miniworld/ugc_soundlib", "SoundLibFrameAutoGen", param)
  end
end

function SingleEditorFrameCtrl:StatusShowBtnClick(obj, context)
  local interval = 3
  local nowtime = AccountManager:getSvrTime()
  self.lastTime = self.lastTime or nowtime
  if nowtime > self.lastTime + interval or self.lastTime == nowtime then
    threadpool:work(function()
      if not GetInst("SingleEditorFrameManager"):IsShown() then
        return
      end
      local modelView = self.view:GetEditorModelView()
      local modelViewOri = modelView:getOrInitModelView()
      local particleDef, soundDef
      local attr = modeditor.config.status[1].Attr
      local ParticleID, SoundID
      if attr and attr[1] then
        ParticleID = attr[2].CurVal
      end
      if attr and attr[2] then
        SoundID = attr[3].CurVal
      end
      local motionname = ""
      if 0 < ParticleID then
        particleDef = DefMgr:getParticleDef(tonumber(ParticleID))
        local body = modelViewOri:getActorBody(0)
        body = tolua.cast(body, "ActorBody")
        if body and particleDef then
          motionname = particleDef.EffectName
          body:playMotion(particleDef.EffectName)
        end
      end
      if 0 < SoundID then
        soundDef = DefMgr:getSoundDef(tonumber(SoundID))
        local soundPath = soundDef and soundDef.SoundPath or ""
        soundPath = string.gsub(soundPath, "%.", "/")
        local fullpath = "sounds/" .. soundPath .. ".ogg"
        if gFunc_isFileExist(fullpath) then
          self.lastTime = nowtime
          GetMusicManager():SetMusicPause(true)
          GetMusicManager():PlayTriggerSound2D(fullpath)
        end
      end
      threadpool:wait(interval)
      if not GetInst("SingleEditorFrameManager"):IsShown() then
        return
      end
      if soundDef then
        GetMusicManager():SetMusicPause(false)
        GetMusicManager():PlayTriggerSound2D(nil)
      end
      if particleDef then
        local body = modelViewOri:getActorBody(0)
        body = tolua.cast(body, "ActorBody")
        if body then
          body:stopMotion(motionname)
        end
      end
    end)
  end
end

function SingleEditorFrameCtrl:RestView()
  self.define.m_oldmolde = false
  self.view:resetView()
end

function SingleEditorFrameCtrl:SwitchOwerModleBtnClick(obj, context)
  self.define.m_oldmolde = self.view:SwitchModleFrame()
  self.view:UpdateDevelopFrame()
end

function SingleEditorFrameCtrl:RefreshTag()
  if not GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
    self.view:RefreshTag(false, false)
    return
  end
  local newID = CurrentEditDef.ID
  local redCheck, signCheck = false, false
  local itemSighTable = {}
  local modtype = CurEditorClass or ""
  local params = self.model:GetIncomingParam()
  local modUUID = params and params.ModPaketID
  if not modUUID then
    redCheck = GetInst("ModsLibPkgRedPoint"):GetIsShowRedSign(modtype, newID)
  else
    redCheck = GetInst("ModsLibPkgRedPoint"):GetModRedSignCheck(modUUID, modtype, "cell", newID)
  end
  signCheck, itemSighTable = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(nil, newID, nil)
  self.view:RefreshTag(redCheck, signCheck, itemSighTable)
end

function SingleEditorFrameCtrl:RefreshRedTag(showEnable)
  if not GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
    self.view:RefreshTag(false, false)
    return
  end
  local tabs = modeditor.config[CurEditorClass]
  if tabs then
    local redtag = self.view.root:getChildByPath("SingleEditorFrameTabFrame.SingleEditorTab" .. #tabs - 1 .. ".RedTag")
    GetInst("ModsLibPkgManager"):ShowPkgPluginTag(showEnable, redtag)
  end
end

function SingleEditorFrameCtrl:UpdateSighPoint(ID, isEquip)
  if not GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
    self.view:RefreshTag(false, false)
    return
  end
  local comSignCheck
  if ID ~= nil then
    if type(ID) == "string" then
      comSignCheck = GetInst("ModsLibPkgRedPoint"):IsModelBought(nil, ID)
    else
      comSignCheck = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(nil, ID, nil)
    end
  end
  local btnSignCheck
  if isEquip then
    btnSignCheck = GetInst("UIManager"):GetCtrl("ModsLibEditorItemPart"):UpdatePkgSignPoint()
  end
  self.view:UpdateSighPoint(comSignCheck, btnSignCheck)
end

function SingleEditorFrameCtrl:ChangeSingleEditor2Tab(tabIndex)
  self.view:ChangeSingleEditor2Tab(tabIndex)
end

function SingleEditorFrameCtrl:SingleEditorFrameOpenStoreItemEditBtn_OnClick(obj, context)
  local function callback(list, max)
    self:OnShopPageSelectReturn(list, max)
  end
  
  local param = {}
  param.callBack = callback
  param.disableOperateUI = true
  param.isSelectTag = true
  param.selectValue = CurrentEditDef.OpenStoreConfig
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_triggerstore"
  })
  GetInst("MiniUIManager"):OpenUI("TriggerStoreMain", "miniui/miniworld/ugc_triggerstore", "NewTriggerStoreAutoGen", param)
end

function SingleEditorFrameCtrl:OnShopPageSelectReturn(list, max)
  if not list or not max then
    return
  end
  local result = tostring(max) .. "#"
  for i = 1, #list do
    if i == #list then
      result = result .. tostring(list[i])
    else
      result = result .. tostring(list[i]) .. ","
    end
  end
  CurrentEditDef.OpenStoreConfig = result
end

function SingleEditorFrameCtrl:FGUIHandleEvent(eventName)
end

function SingleEditorFrameCtrl:UpdateCraftToolButton(pId)
  self.view:UpdateCraftToolButton(pId)
end

function SingleEditorFrameCtrl:ConditionOptionCallbackUI()
  self.view:ConditionOptionCallbackUI()
end

function SingleEditorFrameCtrl:SetTopName(nameDisplay, descDisplay)
  self.view:SetTopName(nameDisplay, descDisplay)
end

function SingleEditorFrameCtrl:UpdateEditorModelScale()
  self.view:UpdateEditorModelScale()
end

function SingleEditorFrameCtrl:UpdatePhysxModelScale()
  self.view:UpdatePhysxModelScale()
end

function SingleEditorFrameCtrl:SingleEditorBaseSetNameEdit_OnFocusLost(obj, context)
  self.view:SetTopName()
end

function SingleEditorFrameCtrl:SingleEditorBaseSetNameEdit_OnTabPressed(obj, context)
  self.view.widgets.singleEditorFrameBaseSetCommonDescEdit:setFocus(true)
end

function SingleEditorFrameCtrl:SingleEditorBaseSetDescEdit_OnFocusLost(obj, context)
  local text = obj:getText()
  local parent = obj:getParent()
  SingleEditDesc = text
  local desc
  if CurEditorClass == "status" then
    desc = parent:getChild("DescTip")
  else
    desc = self.view.widgets.singleEditorFrameBaseSetCommonDescTip
  end
  if desc then
    desc:setVisible(true)
    if text == "" then
      desc:setText(GenerateUBBStr(GetS(10646)))
      desc:setColor({
        r = 185,
        g = 185,
        b = 185
      })
    else
      desc:setText(GenerateUBBStr(text))
      desc:setColor({
        r = 255,
        g = 255,
        b = 255
      })
    end
  end
  self.view:SetTopName()
end

function SingleEditorFrameCtrl:SingleEditorBaseSetDescEdit_OnFocusGained(obj, context)
  local parent = obj:getParent()
  obj:setVisible(true)
  obj:setText(SingleEditDesc)
  local desc
  if CurEditorClass == "status" then
    desc = parent:getChild("DescTip")
  else
    desc = self.view.widgets.singleEditorFrameBaseSetCommonDescTip
  end
  if desc then
    desc:setVisible(false)
  end
  self:SingleEditorBaseSet_CalculateDescHeight()
end

function SingleEditorFrameCtrl:SingleEditorBaseSetDescEdit_OnTextSet(obj, context)
end

function SingleEditorFrameCtrl:SingleEditorBaseSet_CalculateDescHeight()
end

function SingleEditorFrameCtrl:SingleEditorBaseSetDescEdit_OnTabPressed(obj, context)
  self.view.widgets.singleEditorFrameBaseSetCommonNameEdit:setFocus(true)
end

function SingleEditorFrameCtrl:SingleEditorBaseSetTopNameDisplay(obj, context)
  if obj:getChild("ShowIcon"):isVisible() then
    obj:getChild("ShowIcon"):setVisible(false)
    obj:getChild("HideIcon"):setVisible(true)
  else
    obj:getChild("HideIcon"):setVisible(false)
    obj:getChild("ShowIcon"):setVisible(true)
  end
  self:SetTopName()
end

function SingleEditorFrameCtrl:SingleEditorInteractionHelpBtn_OnClick(obj, context)
  if CurTabIndex == 5 then
    local param = {}
    param.titleStr = GenerateUBBStr(GetS(11202))
    param.contentStr = GenerateUBBStr(GetS(11203))
    GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameItemEditSwapMoveBtn_OnClick(obj, context)
  local num = #NpcStore.shopItemMap
  local index = tonumber(obj:getParent():getCustomData())
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.view.widgets.singleEditorNPCStoreItemSetPlane:getChild(uiName)
    local bkg = ui_frame:getChild("TransparentBkg")
    local swapBtn = ui_frame:getChild("SwapMoveBtn")
    local editBtn = ui_frame:getChild("EditBtn")
    local switchBtn = ui_frame:getChild("MoveSwitchBtn")
    if not swapBtn:isVisible() then
      local tempTable = deep_copy_table(NpcStore.shopItemMap[i])
      NpcStore.shopItemMap[i] = deep_copy_table(NpcStore.shopItemMap[index])
      NpcStore.shopItemMap[index] = deep_copy_table(tempTable)
      local t = NpcStoreTable.itemList[i]
      NpcStoreTable.itemList[i] = deep_copy_table(NpcStoreTable.itemList[index])
      NpcStoreTable.itemList[index] = deep_copy_table(t)
    end
  end
  self.view:UpdateNpcStoreList()
end

function SingleEditorFrameCtrl:SingleEditorFrameItemEditMoveSwitchBtn_OnClick(obj, context)
  local num = #NpcStore.shopItemMap
  local index = tonumber(obj:getParent():getCustomData())
  for i = 1, num do
    local uiName = "Item" .. i
    local ui_frame = self.view.widgets.singleEditorNPCStoreItemSetPlane:getChild(uiName)
    local bkg = ui_frame:getChild("TransparentBkg")
    local swapBtn = ui_frame:getChild("SwapMoveBtn")
    if i ~= index then
      bkg:setVisible(true)
      swapBtn:setVisible(true)
    else
      bkg:setVisible(false)
      swapBtn:setVisible(false)
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetStoreDescEdit_OnFocusLost(obj, context)
  local t = NpcStoreTable.config
  if obj == self.view.widgets.singleEditorFrameBaseSetStoreNameEditEdit then
    t.Name = obj:getText()
    NpcStore.sShopName = obj:getText()
  elseif obj == self.view.widgets.singleEditorFrameBaseSetStoreDescEditEdit then
    t.Desc = obj:getText()
    NpcStore.sShopDesc = obj:getText()
    self.view.widgets.singleEditorFrameBaseSetCommonDescTip:setVisible(true)
    if obj:getText() == "" then
      self.view.widgets.singleEditorFrameBaseSetCommonDescTip:setText(GetS(10646))
      self.view.widgets.singleEditorFrameBaseSetCommonDescTip:setColor({
        r = 185,
        g = 185,
        b = 185
      })
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetStoreDescEdit_OnFocusGained(obj, context)
  self.view.widgets.singleEditorFrameBaseSetStoreDescEditDescTip:setVisible(false)
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetStore_OnShow()
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetStore_OnHide()
end

function SingleEditorFrameCtrl:EditorSwitchOnClick(obj, context)
  local switch = obj
  local switchBtnC = switch:getController("c1")
  local state = switchBtnC:getSelectedIndex()
  state = state == 0 and 1 or 0
  switchBtnC:setSelectedIndex(state)
  local switchBtnName = switch:getChild("Name")
  if switchBtnName then
    if obj == self.view.widgets.singleEditorFrameBaseSetFurnaceCanBurnBtn then
      switchBtnName:setText(state == 1 and GetS(1558) or GetS(1559))
    else
      switchBtnName:setText(state == 1 and GetS(21742) or GetS(21743))
    end
  end
  local index = tonumber(switch:getParent():getCustomData())
  local t
  if CurEditorClass == "actor" or CurEditorClass == "item" or CurEditorClass == "furnace" or CurEditorClass == "block" or CurEditorClass == "status" then
    t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  else
    local tabName = "tab" .. CurTabIndex
    local attrType = "attrtype" .. CurAttrTypeIndex
    t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
  end
  state = state == 1
  t.CurVal = state
  if t.ENName == "UseGravity" then
    if state then
      t.CurVal = 1
    else
      t.CurVal = 0
    end
  end
  if t.Func then
    local type
    if state then
      if t.ENName == "EditType" then
        t.CurVal = 3
      end
      type = "add"
    else
      if t.ENName == "EditType" then
        t.CurVal = 2
      end
      type = "remove"
    end
    t.Func(type)
  end
  if CurEditorClass == "item" and t.Def == "PackDef" and t.ENName == "CanCondition" then
    switchPackCostItemStatus(state)
  end
  UpdateEditorIntroduct()
end

function SingleEditorFrameCtrl:SingleEditorFrameSaveBtnClick(obj, context)
  SingleEditorFrameSaveBtn_OnClick()
end

function SingleEditorFrameCtrl:NewEditorSelBtnTemplate_OnClick(obj, context)
  obj = obj:getParent()
  if CurEditorClass == "item" and CurrentEditDef and CurrentEditDef.Type == ITEM_TYPE_EQUIP and CurrentEditDef.CopyID == 0 and not GetInst("ModsLibEditorItemPartMgr"):IsCustomEquip(CurrentEditDef.ID) then
    ShowGameTips(GetS(33059))
    return
  end
  self.CurEditorUI = obj
  local index = tonumber(obj:getParent():getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  if t.ENName then
    if t.ENName == "DropItem" or t.ENName == "RepairId" or t.ENName == "iCostItemInfo" then
      SetChooseOriginalFrame("dropitem", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "Model" and t.Def == "ProjectileDef" then
      SetChooseOriginalFrame("projectilemodel", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "ConsumeID" or t.ENName == "ProjectileID" then
      SetChooseOriginalFrame("projectile", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "BulletID" then
      SetChooseOriginalFrame("bullet", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "Icon" and t.Def == "MonsterDef" then
      UpdateEditorTypeByPkg(3)
      SetChooseOriginalFrame("actormodel", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "Icon" and t.Def == "ItemDef" then
      UpdateEditorTypeByPkg(4)
      SetChooseOriginalFrame("itemmodel", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "BuffId" then
      threadpool:work(function()
        SetChooseOriginalFrame("atkbuff", function(...)
          self:OnCurEditorUICallBack(...)
        end)
      end)
    elseif t.ENName == "Icon" and t.Def == "BlockDef" then
      UpdateEditorTypeByPkg(2)
      SetChooseOriginalFrame("blockmodel", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    elseif t.ENName == "iCostItem" and t.Def == "PackDef" then
      SetChooseOriginalFrame("PackAddItem", function(...)
        self:OnCurEditorUICallBack(...)
      end)
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameFeatureItemAddBtn_OnClick(obj, context)
  if #t_CurSelectedFeature >= 20 then
    UpdateTipsFrame(GetS(6299), 0)
    return
  end
  if CurEditorClass == "actor" then
    SetChooseOriginalFrame("featureai", function(...)
      self:OnCurEditorUICallBack_Feature_Add(...)
    end)
  elseif CurEditorClass == "item" and CurrentEditDef.Type ~= ITEM_TYPE_EQUIP then
    SetChooseOriginalFrame("featureitemskill", function(...)
      self:OnCurEditorUICallBack_Feature_Add(...)
    end)
  elseif CurEditorClass == "status" or CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    threadpool:work(function()
      ChooseOriginalType = nil
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(8, false)
      local SingleEditorCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
      if strType == "ok" and SingleEditorCtrl then
        local params = GetInst("ModsLibDataManager"):GetStatusEffectInitParams({
          CopyID = id,
          Value = {}
        })
        if params then
          table.insert(t_CurSelectedFeature, params)
          SingleEditorCtrl.view:UpdateSingleEditor_Effect()
          if CurrentEditDef.Type == ITEM_TYPE_EQUIP then
            AddEffectDescToEquip(params)
          end
        end
      end
    end)
  end
end

function SingleEditorFrameCtrl:EditorSelBtnTemplate_OnClick(obj, context)
  if obj == self.view.widgets.singleEditorNPCStoreItemSetItemAddNewBtn then
    self.CurEditorUI = obj
    SetChooseOriginalFrame("StoreAddItem", function(...)
      self:OnCurEditorUICallBack(...)
    end)
    return
  end
end

function SingleEditorFrameCtrl:NewEditorFeaturePackageAddNewBtn_OnClick(obj, context)
  self.CurEditorUI = obj
  SetChooseOriginalFrame("PackAddItem", function(...)
    self:OnCurEditorUICallBack(...)
  end)
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetCommonEditEquipBtnClick(obj, context)
  threadpool:work(function()
    GetInst("ModsLibEditorItemPartMgr"):OpenEquipEditFrame()
  end)
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetCommonSelectEquipSlotBtnClick(obj, context)
  GetInst("ModsLibEditorItemPartMgr"):SelectEquipSlotType()
end

function SingleEditorFrameCtrl:SingleEditorFrameBaseSetShowModelBtnClick(obj, context)
  GetInst("ModsLibEditorItemPartMgr"):ShowModelBtnOnClick()
end

function SingleEditorFrameCtrl:NewEditorSelBtnTemplateDel_OnClick(obj, context)
  local index = obj:getParent():getParent():getCustomData()
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local btnIdx = obj:getParent():getCustomData()
  local icon = obj:getParent():getChild("Icon")
  local addIcon = obj:getParent():getChild("AddIcon")
  local enableUI = obj:getParent():getChild("Forbidden")
  addIcon:setVisible(true)
  icon:setVisible(false)
  obj:setVisible(false)
  enableUI:setVisible(false)
  if t.Def == "PackDef" and t.ENName == "iCostItem" then
    PackGiftDef.iCostItemInfo = PackGiftDef.iCostItemInfo % 1000
  end
  t.CurVal[btnIdx] = 0
  UpdateEditorIntroduct()
end

function SingleEditorFrameCtrl:PackItemSetSliderTemplateLeftBtn_OnClick(obj, context)
  local bar = obj:getParent():getChild("Bar")
  local value = bar:getValue()
  local index = obj:getParent():getCustomData()
  if obj:getParent():getParent():getParent() == self.view.widgets.singleEditorPackagePlane then
    value = value - 10
    if value < 1 then
      value = 0
    end
  else
    value = value - 1
    if value < 1 then
      value = 1
    end
  end
  bar:setValue(value)
  self:PackItemSetSliderTempBar_OnValueChanged(bar)
end

function SingleEditorFrameCtrl:PackItemSetSliderTempBar_OnValueChanged(obj, context)
  local value = obj:getValue()
  local index = obj:getParent():getCustomData()
  local valFont = obj:getParent():getChild("Desc")
  valFont:setText(value)
  if obj:getParent():getParent():getParent() == self.view.widgets.singleEditorPackagePlane then
    local v1 = math.floor(value / 100)
    local v2 = value % 100
    valFont:setText(string.format("%d.%02d%%", v1, v2))
    local probability = 0
    if PackGiftDef.packItemList[index] then
      PackGiftDef.packItemList[index].iRatio = value
      for i = 1, #PackGiftDef.packItemList do
        probability = probability + PackGiftDef.packItemList[i].iRatio
      end
      local color = "#cec1616"
      if probability <= 10000 then
        color = "#ce48100"
      end
      v1 = math.floor(probability / 100)
      v2 = probability % 100
      local str = string.format("%d.%02d", v1, v2)
      self.view.widgets.singleEditorFramePackTip:setText(GenerateUBBStr(GetS(21769, color .. str) .. "%"))
    end
  end
end

function SingleEditorFrameCtrl:PackItemSetSliderTemplateRightBtn_OnClick(obj, context)
  local bar = obj:getParent():getChild("Bar")
  local value = bar:getValue()
  local index = obj:getParent():getCustomData()
  if obj:getParent():getParent():getParent() == self.view.widgets.singleEditorPackagePlane then
    value = value + 10
    if 10000 < value then
      value = 10000
    end
  else
    value = value + 1
    if 99 < value then
      value = 99
    end
  end
  bar:setValue(value)
  self:PackItemSetSliderTempBar_OnValueChanged(bar)
end

function SingleEditorFrameCtrl:PackItemSetSliderTemplateEdit_OnFocusLost(obj, context)
  local text = obj:getText()
  local tbar = obj:getParent():getChild("Bar")
  text = string.gsub(text, "[%p%a]", "")
  local inputnum = tonumber(text)
  if not inputnum or 10000 <= inputnum then
    local index = obj:getParent():getCustomData()
    inputnum = 10000
    for i = 1, #PackGiftDef.packItemList do
      if index ~= i then
        inputnum = inputnum - PackGiftDef.packItemList[i].iRatio
      end
    end
    if inputnum < 0 then
      inputnum = 0
    end
  end
  tbar:setValue(inputnum)
  self:PackItemSetSliderTempBar_OnValueChanged(tbar)
end

function SingleEditorFrameCtrl:NewSetModelRelevantID(id, extendData)
  print("NewSetModelRelevantID", id)
  local modelView = self.view.widgets.singleEditorFrameBaseSetNewEditorModelView
  local modelViewOri = modelView:getOrInitModelView()
  local editorIcon = self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon
  modelView:setVisible(false)
  editorIcon:setVisible(false)
  if not id or id == 0 then
    return
  end
  local body = modelViewOri:getActorBody()
  body = tolua.cast(body, "ActorBody")
  if body then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelViewOri:detachActorBody(body)
    else
      body:detachUIModelView(modelViewOri)
    end
  end
  if CurEditorClass == "block" then
    if extendData then
      if extendData == "custommodel" then
        MiniuiSetModelIcon(editorIcon, id, BLOCK_MODEL)
      elseif extendData == "fullycustommodel" then
        MiniuiSetModelIcon(editorIcon, id, FULLY_BLOCK_MODEL)
      elseif extendData == "importcustommodel" then
        MiniuiSetModelIcon(editorIcon, id, IMPORT_BLOCK_MODEL)
      end
    else
      MiniuiSetItemIcon(id, editorIcon)
    end
    editorIcon:setVisible(true)
  elseif CurEditorClass == "actor" and CurrentEditDef.Model ~= "" then
    local clear = not IsLobbyShown()
    local body = UIActorBodyManager:getMonsterBody(id, clear)
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelViewOri:attachActorBody(body)
    else
      body:attachUIModelView(modelViewOri)
    end
    modelView:setVisible(true)
  elseif CurEditorClass == "item" or CurEditorClass == "craft" then
    if extendData then
      if extendData == "custommodel" then
        MiniuiSetModelIcon(editorIcon, id, WEAPON_MODEL)
      elseif extendData == "fullycustommodel" then
        MiniuiSetModelIcon(editorIcon, id, FULLY_ITEM_MODEL)
      elseif extendData == "importcustommodel" then
        MiniuiSetModelIcon(editorIcon, id, IMPORT_ACTOR_MODEL)
      end
    else
      MiniuiSetItemIcon(id, editorIcon)
    end
    editorIcon:setVisible(true)
  end
end

function SingleEditorFrameCtrl:GetClientID(obj)
  local data = obj:getCustomData()
  local index
  local userData0 = 0
  local String = ""
  if type(data) == "table" then
    index = data.ID
    userData0 = data.UserData[1]
    String = data.String
  elseif type(data) == "number" then
    index = data
  elseif type(data) == "string" then
    index = tonumber(data)
  else
    return
  end
  return index, userData0, String
end

function SingleEditorFrameCtrl:OnCurEditorUICallBack(type, val, extendData)
  if not GetInst("SingleEditorFrameManager"):IsShown() then
    return
  end
  if not self.CurEditorUI then
    return
  end
  local enableUI1 = self.CurEditorUI:getChild("Forbidden")
  if enableUI1 then
    enableUI1:setVisible(false)
  end
  if type == "dropitem" then
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t
    if CurEditorClass == "actor" or CurEditorClass == "item" or CurEditorClass == "block" then
      t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    else
      local tabName = "tab" .. CurTabIndex
      local attrType = "attrtype" .. CurAttrTypeIndex
      t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
    end
    local btnIdx = self:GetClientID(self.CurEditorUI)
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    if not del:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
      del:setVisible(true)
    end
    if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
      local isEnable = GetInst("MiniUIManager"):GetCtrl("ModsLibPkg"):isEnable(val)
      local enableUI = self.CurEditorUI:getChild("Forbidden")
      if isEnable then
        enableUI:setVisible(false)
      else
        enableUI:setVisible(true)
      end
    end
    MiniuiSetItemIcon(val, icon)
    t.CurVal[btnIdx] = val
  elseif type == "craftresult" then
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    local name = self.CurEditorUI:getChild("Name")
    if not del:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
    end
    MiniuiSetItemIcon(val, icon)
    local itemDef = ModEditorMgr:getItemDefById(val)
    itemDef = itemDef or ItemDefCsv:get(val)
    if itemDef then
      name:setText(itemDef.Name)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetCraftResultDesc"):setText(itemDef.Desc)
    end
    t.CurVal.id = val
    self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon:setVisible(true)
    MiniuiSetItemIcon(val, self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon)
  elseif type == "craft_tool" then
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    t.CurVal.id = val
    self:UpdateCraftToolButton(val)
  elseif type == "craftmaterial" then
    local index, btnIdx = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    local name = self.CurEditorUI:getChild("Name")
    local numUI = self.CurEditorUI:getChild("Num")
    if not del:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
      del:setVisible(true)
      numUI:setVisible(true)
    end
    MiniuiSetItemIcon(val, icon)
    local itemDef = ModEditorMgr:getItemDefById(val)
    itemDef = itemDef or ItemDefCsv:get(val)
    if itemDef then
      name:setText(itemDef.Name)
    end
    numUI:getChild("Val"):setText(t.Min)
    if t.CurVal[btnIdx] then
      t.CurVal[btnIdx].id = val
      t.CurVal[btnIdx].num = t.Min
    else
      t.CurVal[btnIdx] = {
        id = val,
        num = t.Min
      }
    end
  elseif type == "furnacematerial" then
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    local name = self.CurEditorUI:getChild("Name")
    if not del:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
    end
    MiniuiSetItemIcon(val, icon)
    local itemDef = ModEditorMgr:getItemDefById(val)
    itemDef = itemDef or ItemDefCsv:get(val)
    if itemDef then
      name:setText(itemDef.Name)
      GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetFurnaceMaterialDesc"):setText(itemDef.Desc)
    end
    t.CurVal.id = val
    self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon:setVisible(true)
    MiniuiSetItemIcon(val, self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon)
  elseif type == "furnaceresult" then
    local index, btnIndex, class = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    local name = self.CurEditorUI:getChild("Name")
    local num = self.CurEditorUI:getChild("Num")
    local numVal = self.CurEditorUI:getChildByPath("Num.Val")
    if not del:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
      del:setVisible(true)
    end
    MiniuiSetItemIcon(val, icon)
    local itemDef = ModEditorMgr:getItemDefById(val)
    itemDef = itemDef or ItemDefCsv:get(val)
    if itemDef then
      name:setText(itemDef.Name)
      num:setVisible(true)
    else
      name:setText("")
      num:setVisible(false)
    end
    numVal:setText(t.Min)
    if t.CurVal[btnIndex] then
      t.CurVal[btnIndex].id = val
      t.CurVal[btnIndex].num = t.Min
    else
      t.CurVal[btnIndex] = {
        id = val,
        num = t.Min
      }
    end
  elseif type == "projectilemodel" then
    local def = ProjectileDefCsv:get(val)
    if def then
      local index = self:GetClientID(self.CurEditorUI:getParent())
      local tabName = "tab" .. CurTabIndex
      local attrType = "attrtype" .. CurAttrTypeIndex
      local t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
      local btnIdx = self:GetClientID(self.CurEditorUI)
      local icon = self.CurEditorUI:getChild("Icon")
      local addIcon = self.CurEditorUI:getChild("AddIcon")
      if not icon:isVisible() then
        icon:setVisible(true)
        addIcon:setVisible(false)
      end
      MiniuiSetItemIcon(val, icon)
      t.CurVal[btnIdx] = val
    end
  elseif type == "projectile" or type == "bullet" or type == "atkbuff" then
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t
    if CurEditorClass == "actor" or CurEditorClass == "item" or CurEditorClass == "block" then
      t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    else
      local tabName = "tab" .. CurTabIndex
      local attrType = "attrtype" .. CurAttrTypeIndex
      t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
    end
    local btnIdx = self:GetClientID(self.CurEditorUI)
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local delBtn = self.CurEditorUI:getChild("Del")
    if not icon:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
      if delBtn and type == "atkbuff" then
        delBtn:setVisible(true)
      end
    end
    if type == "atkbuff" then
      local path = GetInst("ModsLibDataManager"):GetStatusIconPath(val)
      if path ~= "" then
        icon:setIcon(path)
      end
    else
      MiniuiSetItemIcon(val, icon)
    end
    t.CurVal[btnIdx] = val
  elseif type == "clickoption" then
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t
    if CurEditorClass == "actor" or CurEditorClass == "item" or CurEditorClass == "craft" or CurEditorClass == "block" or CurEditorClass == "plot" or CurEditorClass == "status" then
      t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    else
      local tabName = "tab" .. CurTabIndex
      local attrType = "attrtype" .. CurAttrTypeIndex
      t = new_modeditor.config[CurEditorClass][tabName][attrType].Attr[index]
    end
    local btnName = self.CurEditorUI:getChild("title")
    btnName = btnName or self.CurEditorUI:getChild("Name")
    local desc = self.CurEditorUI:getParent():getChild("Desc")
    btnName:setText(GetS(t.Options[val].Name_StringID))
    if t.Options[val].Desc_StringID then
      desc:setText(GetS(t.Options[val].Desc_StringID))
      desc:setColor({
        r = 185,
        g = 185,
        b = 185
      })
    else
      desc:setText("")
      desc:setColor({
        r = 185,
        g = 185,
        b = 185
      })
    end
    t.CurVal = t.Options[val].Val
    if t.Func then
      t.Func(t.CurVal)
    end
  elseif type == "multioptionok" then
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    for i = 1, #t.CurVal do
      if val[i] ~= nil and t.CurVal[i] ~= val[i] then
        t.CurVal[i] = val[i]
      end
    end
    print("kekeke multioptionok", t.CurVal)
    if t.Func then
      t.Func(t.CurVal)
    end
  elseif type == "actormodel" then
    local modelView = self.view.widgets.singleEditorFrameBaseSetNewEditorModelView
    local modelViewOri = modelView:getOrInitModelView()
    local actorId
    local body = modelViewOri:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelViewOri:detachActorBody(body)
      else
        body:detachUIModelView(modelViewOri)
      end
    end
    local clear = not IsLobbyShown()
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    if extendData and (extendData == "custommodel" or extendData == "fullycustommodel" or extendData == "importcustommodel") then
      if extendData == "fullycustommodel" then
        body = UIActorBodyManager:getCustomActorBody(val, FULLY_ACTOR_MODEL, clear)
        MiniuiSetModelIcon(icon, val, FULLY_ACTOR_MODEL)
      elseif extendData == "importcustommodel" then
        body = UIActorBodyManager:getCustomActorBody(val, IMPORT_ACTOR_MODEL, clear)
        MiniuiSetModelIcon(icon, val, IMPORT_ACTOR_MODEL)
        actorId = 100100
      else
        body = UIActorBodyManager:getCustomActorBody(val, ACTOR_MODEL, clear)
        MiniuiSetModelIcon(icon, val, ACTOR_MODEL)
      end
    else
      local modVal = math.floor(val / 10000)
      local modelVal = val - math.floor(val / 10000) * 10000
      local iconVal = modelVal
      if modVal == 1 then
        body = UIActorBodyManager:getPlayerBody(modelVal, 0, 0, clear, true, "")
        icon:setIcon("ui/roleicons/" .. iconVal .. ".png")
      elseif modVal == 2 then
        body = UIActorBodyManager:getSkinBody(modelVal, clear)
        local skinDef = RoleSkinCsv:get(modelVal)
        if skinDef then
          iconVal = skinDef.Head
        end
        icon:setIcon("ui/roleicons/" .. iconVal .. ".png")
      elseif modVal == 3 then
        body = AvatarGetBodyByIndex(modelVal)
        MiniuiAvatarSetIconByIDEx(modelVal, icon)
      elseif modVal == MONSTER_HORSE_MODEL then
        body = UIActorBodyManager:getHorseBody(modelVal, clear)
        local storeHorseDef = DefMgr:getStoreHorseByID(modelVal)
        if storeHorseDef then
          icon:setIcon("ui/rideicons/" .. storeHorseDef.HeadID .. ".png")
          actorId = 100108
        end
      else
        local monsterDef = ModEditorMgr:getMonsterDefById(modelVal)
        if monsterDef == nil then
          monsterDef = MonsterCsv:get(modelVal)
        end
        if monsterDef and (monsterDef.ModelType == MONSTER_CUSTOM_MODEL or monsterDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL or monsterDef.ModelType == MONSTER_IMPORT_MODEL) then
          val = monsterDef.Model
          if monsterDef.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
            body = UIActorBodyManager:getCustomActorBody(monsterDef.Model, FULLY_ACTOR_MODEL, clear)
            MiniuiSetModelIcon(icon, monsterDef.Model, FULLY_ACTOR_MODEL)
            extendData = "fullycustommodel"
          elseif monsterDef.ModelType == MONSTER_IMPORT_MODEL then
            body = UIActorBodyManager:getCustomActorBody(monsterDef.Model, IMPORT_ACTOR_MODEL, clear)
            MiniuiSetModelIcon(icon, id, IMPORT_ACTOR_MODEL)
            extendData = "importcustommodel"
          else
            body = UIActorBodyManager:getCustomActorBody(monsterDef.Model, ACTOR_MODEL, clear)
            MiniuiSetModelIcon(icon, monsterDef.Model, ACTOR_MODEL)
            extendData = "custommodel"
          end
        else
          body = UIActorBodyManager:getMonsterBodyForOriDef(modelVal, clear)
          icon:setIcon("ui/roleicons/" .. iconVal .. ".png")
        end
      end
    end
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelViewOri:attachActorBody(body)
      else
        body:attachUIModelView(modelViewOri)
      end
      modelView:setVisible(true)
      if actorId then
        body:playAnimBySeqId(actorId)
      end
      self:UpdateEditorModelScale()
      if body and _G.type(body.showAllSkins) == "function" and _G.type(body.showSkin) == "function" and (val == 3233 or val == 3234) then
        body:showAllSkins(false)
        body:showSkin("body", true)
        body:showSkin("shoe_base1", true)
        body:showSkin("leg_base1", false)
        body:showSkin("head_base_1", true)
        body:showSkin("breast_base_1", true)
        if val == 3233 then
          body:showSkin("face7", true)
        elseif val == 3234 then
          body:showSkin("face1", true)
        end
      end
    end
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    if not icon:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
    end
    local btnIdx = self:GetClientID(self.CurEditorUI)
    if extendData and (extendData == "custommodel" or extendData == "fullycustommodel" or extendData == "importcustommodel") then
      ModelRelevantName = val
      if extendData == "custommodel" then
        ModelRelevantID = 0
      elseif extendData == "fullycustommodel" then
        ModelRelevantID = -1
      elseif extendData == "importcustommodel" then
        ModelRelevantID = -2
      end
      t.CurVal[btnIdx] = tostring(val)
    else
      ModelRelevantID = tonumber(val)
      ModelRelevantName = ""
      t.CurVal[btnIdx] = tonumber(val)
    end
  elseif type == "itemmodel" then
    local physicsActorDef = PhysicsActorCsv:get(CurrentEditDef.ID)
    if physicsActorDef and not extendData then
      local t = modeditor.config[CurEditorClass][CurTabIndex + 1].Attr
      for i = 1, #t do
        if t[i].Type == "PhysxShape" then
          if t[i].ENName == "ShapeID" then
            t[i].CurVal = val.ShapeID
          end
          if t[i].ENName == "ShapeVal1" then
            t[i].CurVal = val.ShapeVal1
          end
          if t[i].ENName == "ShapeVal2" then
            t[i].CurVal = val.ShapeVal2
          end
          if t[i].ENName == "ShapeVal3" then
            t[i].CurVal = val.ShapeVal3
          end
        end
      end
    end
    if not extendData or extendData ~= "custommodel" and extendData ~= "fullycustommodel" and extendData ~= "importcustommodel" then
      val = val.RelevantID
    end
    self:NewSetModelRelevantID(val, extendData)
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    if not icon:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
    end
    if extendData then
      local modelView = self.view.widgets.singleEditorFrameBaseSetNewEditorModelView
      local modelViewOri = modelView:getOrInitModelView()
      local body
      if extendData == "custommodel" then
        MiniuiSetModelIcon(icon, val, WEAPON_MODEL)
      elseif extendData == "fullycustommodel" then
        MiniuiSetModelIcon(icon, val, FULLY_ITEM_MODEL)
      elseif extendData == "importcustommodel" then
        MiniuiSetModelIcon(icon, val, IMPORT_ITEM_MODEL)
      end
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          modelViewOri:attachActorBody(body)
        else
          body:attachUIModelView(modelViewOri)
        end
        modelView:Show()
        body:playAnimBySeqId(0)
        self:UpdateEditorModelScale()
        self.view.widgets.singleEditorFrameBaseSetNewSingleEditorIcon:setVisible(false)
      end
    else
      MiniuiSetItemIcon(val, icon)
    end
    local btnIdx = self:GetClientID(self.CurEditorUI)
    t.CurVal[btnIdx] = tostring(val)
    if extendData and (extendData == "custommodel" or extendData == "fullycustommodel" or extendData == "importcustommodel") then
      ModelRelevantName = val
      if extendData == "custommodel" then
        ModelRelevantID = 0
      elseif extendData == "fullycustommodel" then
        ModelRelevantID = -1
      elseif extendData == "importcustommodel" then
        ModelRelevantID = -2
      end
    else
      ModelRelevantID = tonumber(val)
      ModelRelevantName = ""
    end
    if SingleEditorFrame_Switch_New then
      GetInst("ModsLibEditorItemPartMgr"):InitShowModelBtnState(isEditCustomEquip)
    end
  elseif type == "blockmodel" then
    self:NewSetModelRelevantID(val, extendData)
    local index = self:GetClientID(self.CurEditorUI:getParent())
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    if not icon:isVisible() then
      icon:setVisible(true)
      addIcon:setVisible(false)
    end
    if extendData then
      if extendData == "custommodel" then
        MiniuiSetModelIcon(icon, val, BLOCK_MODEL)
      elseif extendData == "fullycustommodel" then
        MiniuiSetModelIcon(icon, val, FULLY_BLOCK_MODEL)
      elseif extendData == "importcustommodel" then
        MiniuiSetModelIcon(icon, val, IMPORT_BLOCK_MODEL)
      end
    else
      MiniuiSetItemIcon(val, icon)
    end
    local btnIdx = self:GetClientID(self.CurEditorUI)
    if _G.type(t.CurVal) == "table" then
      t.CurVal[btnIdx] = tostring(val)
    end
    if extendData then
      ModelRelevantName = val
      if extendData == "custommodel" then
        ModelRelevantID = 0
      elseif extendData == "fullycustommodel" then
        ModelRelevantID = -1
      elseif extendData == "importcustommodel" then
        ModelRelevantID = -2
      end
    else
      ModelRelevantID = tonumber(val)
      ModelRelevantName = ""
    end
  elseif type == "PlotIcon" then
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local typeVal = math.floor(val / 100000)
    local id = val - math.floor(val / 100000) * 100000
    local iconVal = modelVal
    Log("val = " .. val .. ", id = " .. id .. ", typeVal = " .. typeVal)
    if typeVal == 1 then
      t.CurVal.id = "mob_" .. id
      icon:setIcon("ui/roleicons/" .. id .. ".png")
    elseif typeVal == 2 then
      t.CurVal.id = "item_" .. id
      MiniuiSetItemIcon(id, icon)
    end
  elseif type == "PlotInteractID" then
    Log("OnCurEditorUICallBack: PlotInteractID: val = " .. val)
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local del = self.CurEditorUI:getChild("Del")
    local id = val
    t.CurVal.id = id
    local def = ModEditorMgr:getMonsterDefById(id) or MonsterCsv:get(id)
    if def then
      del:setVisible(true)
      icon:setVisible(true)
      addIcon:setVisible(false)
      if def.ModelType == 3 then
        local model = string.sub(def.Model, 2, string.len(def.Model))
        if ModsLib_isMapMod() then
          MiniuiAvatarSetIconByID(def, icon)
        else
          MiniuiAvatarSetIconByIDEx(model, icon)
        end
      elseif def.ModelType == MONSTER_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, def.Model, ACTOR_MODEL)
      elseif def.ModelType == MONSTER_FULLY_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, def.Model, FULLY_ACTOR_MODEL)
      elseif def.ModelType == MONSTER_IMPORT_MODEL then
        MiniuiSetModelIcon(icon, def.Model, IMPORT_ACTOR_MODEL)
      else
        icon:setIcon("ui/roleicons/" .. def.Icon .. ".png")
      end
    end
  elseif type == "PlotItemID" then
    Log("OnCurEditorUICallBack: PlotItemID: val = " .. val)
    local index = self:GetClientID(self.CurEditorUI)
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
    local icon = self.CurEditorUI:getChild("Icon")
    local addIcon = self.CurEditorUI:getChild("AddIcon")
    local id = val
    t.CurVal.id = id
    MiniuiSetItemIcon(id, icon)
  elseif type == "StoreItem" then
    local index = getglobal(CurEditorUIName):GetClientID()
    local t = NpcStoreTable.config.Attr[index]
    local icon = getglobal(CurEditorUIName .. "Icon")
    local addIcon = getglobal(CurEditorUIName .. "AddIcon")
    local del = getglobal(CurEditorUIName .. "Del")
    local leftIcon = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemIcon" .. index)
    local leftDesc = getglobal("NPCStoreEditorFeatureEditFrameLeftPanelItemDesc" .. index)
    if SingleEditorFrame_Switch_New then
      leftIcon = getglobal("ModsLibActorShopItemDetailLeftPanelItemIcon" .. index)
      leftDesc = getglobal("ModsLibActorShopItemDetailLeftPanelItemDesc" .. index)
    end
    if ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getMapDefaultModUUID() and ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getUserDefaultModUUID() then
    elseif val >= USER_MOD_NEWID_BASE and CurrentEditDef then
      local paramDef = ModEditorMgr:getItemDefById(val)
      if paramDef then
        ModEditorMgr:setActorForeignId(CurrentEditDef, val, ModEditorMgr:getItemKey(paramDef))
      end
    end
    t.CurVal = val
    t.CurNum = 1
    local itemDef = ModEditorMgr:getItemDefById(t.CurVal) or ModEditorMgr:getBlockItemDefById(t.CurVal) or ItemDefCsv:get(t.CurVal)
    SetItemIcon(icon, t.CurVal)
    SetItemIcon(leftIcon, t.CurVal)
    if itemDef then
      leftDesc:SetText(itemDef.Name .. "*" .. t.CurNum)
      leftIcon:Show()
      leftDesc:Show()
    end
    icon:Show()
    addIcon:Hide()
    del:Show()
    local val = getglobal(CurEditorUIName .. "NumVal")
    val:SetText(t.CurNum)
  elseif type == "StoreAddItem" then
    if ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getMapDefaultModUUID() and ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getUserDefaultModUUID() then
    elseif val >= USER_MOD_NEWID_BASE and CurrentEditDef then
      local paramDef = ModEditorMgr:getItemDefById(val)
      if paramDef then
        ModEditorMgr:setActorForeignId(CurrentEditDef, val, ModEditorMgr:getItemKey(paramDef))
      end
    end
    NpcStoreTable.config.ItemID = val
    ResetNpcStoreAttrTable()
    table.insert(NpcStoreTable.itemList, deep_copy_table(NpcStoreTable.config))
    SaveNpcStoreItemList()
    self.view:UpdateNpcStoreList()
  elseif type == "PackAddItem" then
    if self.view.widgets.singleEditorPackage:isVisible() then
      if ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getMapDefaultModUUID() and ModEditorMgr:getCurrentEditModUuid() ~= ModMgr:getUserDefaultModUUID() then
      elseif val >= USER_MOD_NEWID_BASE and CurrentEditDef then
        local paramDef = ModEditorMgr:getItemDefById(val)
        if paramDef then
          ModEditorMgr:setItemForeignId(CurrentEditDef, val, ModEditorMgr:getItemKey(paramDef))
        end
      end
      PackItemDef.iItemInfo = val * 1000 + 1
      table.insert(PackGiftDef.packItemList, deep_copy_table(PackItemDef))
    else
      PackGiftDef.iCostItemInfo = val * 1000 + 1
    end
    if GetInst("SingleEditorFrameManager"):GetCtrl() then
      GetInst("SingleEditorFrameManager"):GetCtrl():ChangeSingleEditor2Tab_Ctrl(3)
    end
  end
  UpdateEditorIntroduct()
  if GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
    local ID = ModelRelevantID
    if 0 > ModelRelevantID then
      ID = val
    end
    if GetInst("SingleEditorFrameManager"):GetCtrl() then
      GetInst("SingleEditorFrameManager"):GetCtrl():UpdateSighPoint(ID)
    end
  end
end

function SingleEditorFrameCtrl:OnCurEditorUICallBack_Feature_Add(val, editclass)
  if not GetInst("SingleEditorFrameManager"):IsShown() then
    return
  end
  local OpenTable
  if editclass == "actor" then
    OpenTable = OpenAiTable
  elseif editclass == "item" then
    OpenTable = ItemSkillTable
  end
  local t = OpenTable.MakeDefaultFeatureItem(val)
  if next(t) ~= nil then
    table.insert(t_CurSelectedFeature, t)
    self:UpdateNewSingleEditorActorFeatureCtrl()
  end
end

function SingleEditorFrameCtrl:PhysxMaterialOptionEditBtn_OnClick(obj, context)
  local parentName = obj:getParent():getName()
  local state = 2
  if string.find(parentName, "PhysxSingleEditorOption") then
    self.CurEditorUI = obj
    local optionindex = obj:getParent():getCustomData()
    local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[optionindex]
    if t.CurVal then
      CurrentEditMatDef = DefMgr:getPhysicsMaterialDef(t.CurVal)
    end
    if CurrentEditMatDef.CopyID > 0 then
      state = 2
    else
      state = 1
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
      else
        ctrl:ShowDelBtn(false)
      end
    end
  end
end

function SingleEditorFrameCtrl:ButtonWithTips_OnRollOver(obj, context)
  local name = obj:getParent():getName()
  setAttribTips(name)
  getglobal("AttribTipsFrame"):Show()
end

function SingleEditorFrameCtrl:ButtonWithTips_OnRollOut(obj, context)
  getglobal("AttribTipsFrame"):Hide()
end

function SingleEditorFrameCtrl:showFurnaceHeat(visible, t)
  self.view.widgets.singleEditorFrameBaseSetFurnaceHeat:setVisible(visible)
  if t then
    local bar = self.view.widgets.singleEditorFrameBaseSetFurnaceHeatBar
    self.view:SetBarMinMaxStep_CheckCur(t, bar)
    self.view.widgets.singleEditorFrameBaseSetFurnaceHeatVal:setText(t.CurVal)
  end
end

function SingleEditorFrameCtrl:showFurnaceProvideHeat(visible, t)
  self.view.widgets.singleEditorFrameBaseSetFurnaceProvideHeat:setVisible(visible)
  if t then
    local bar = self.view.widgets.singleEditorFrameBaseSetFurnaceProvideHeatBar
    self.view:SetBarMinMaxStep_CheckCur(t, bar)
    self.view.widgets.singleEditorFrameBaseSetFurnaceProvideHeatVal:setText(t.CurVal)
  end
end

function SingleEditorFrameCtrl:ResetSingleEditorBtn(isShown)
  local xPos
  local resetBtn = self.view.widgets.singleEditorFrameResetBtn
  local saveBtn = self.view.widgets.singleEditorFrameSaveBtn
  local newSaveBtn = self.view.widgets.singleEditorFrameSaveForNewBtn
  local varLibBtn = self.view.widgets.singleEditorFrameVarLibBtn
  local parentW = saveBtn:getParent():getWidth()
  if resetBtn ~= nil then
    xPos = isShown and 240 or 240
    local relX = xPos / 1280
    xPos = relX * parentW
    resetBtn:setX(xPos)
  end
  if newSaveBtn ~= nil then
    xPos = isShown and 490 or 610
    local relX = xPos / 1280
    xPos = relX * parentW
    newSaveBtn:setX(xPos)
  end
  if saveBtn ~= nil then
    xPos = isShown and 1040 or 990
    local relX = xPos / 1280
    xPos = relX * parentW
    if isShown then
      local selfW = saveBtn:getWidth()
      local relDiff = 0.0390625
      local absDiff = relDiff * parentW
      saveBtn:setX(parentW - selfW - absDiff)
      local refDiffSaveVar = 0.18515625
      local absDiffSaveVar = refDiffSaveVar * parentW
      varLibBtn:setX(saveBtn:getX() - absDiffSaveVar)
    else
      saveBtn:setX(xPos)
    end
  end
end

function SingleEditorFrameCtrl:SingleEditorFrameVarLibBtnClick(obj, context)
  GetInst("UIManager"):GetCtrl("DeveloperEditTrigger"):VarLibBtnClicked()
end

function SingleEditorFrameCtrl:SingleEditorInteractionEditBtn_OnFocusLost(obj, context)
  local t = self.view.widgets.singleEditorInteractionDialogueEdit:getText()
  if t ~= GetS(9255) then
    CurrentEditDef.Dialogue = t
  end
end

function SingleEditorFrameCtrl:SingleEditorAttrsEditBtn_OnFocusLost(obj, context)
  local limit = obj:getCustomData()
  local text = obj:getText()
  local tbar = obj:getParent():getChild("Bar")
  local inputnum = tonumber(text)
  local index = tonumber(tbar:getParent():getCustomData())
  local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
  local val = 1
  if t.ValShowType == "1W_Percent" then
    val = t.Step or 1
  end
  local finalVal = inputnum
  if inputnum then
    if inputnum < limit.TxtMin then
      finalVal = tostring(limit.TxtMin)
      tbar:setValue(limit.TxtMin * val)
    elseif inputnum > limit.TxtMax then
      finalVal = tostring(limit.TxtMax)
      tbar:setValue(limit.TxtMax * val)
    else
      finalVal = tostring(inputnum)
      tbar:setValue(inputnum * val)
    end
  else
    finalVal = tbar:getValue()
  end
  if finalVal then
    obj:setText(finalVal)
  end
  self.view:NewEditorSliderTemplateBar_InputUI(tbar)
end

function SingleEditorFrameCtrl:GetAvailableBTTree()
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  local treeList = AIEditorUIHelper:GetAllAIProjectInPlugin()
  if type(treeList) == "table" and #treeList ~= 0 then
    self.model:SetAvailableBTList(treeList)
  else
    self.model:ClearAvailableBTList()
  end
  local availableControl = self.view.root:getController("showAvailableListFrame")
  if not availableControl then
    return
  end
  if availableControl:getSelectedIndex() == 1 then
    self:RefreshAvailableBTList()
  end
end

function SingleEditorFrameCtrl:RefreshAvailableBTList()
  local btList = self.model:GetAvailableBTList()
  if type(btList) ~= "table" then
    self.view.widgets.availableBTList:setNumItems(0)
    return
  end
  self.view.widgets.availableBTList:setNumItems(#btList)
end

function SingleEditorFrameCtrl:SingleEditorFeatureBindBtn_Click(obj, context)
  self.view:AvailableListVisible(true)
  self:RefreshAvailableBTList()
  GetInst("AIEditorInterface"):StandReportEventEnter("CREATURE_PAGE", "BindTree", "click")
end

function SingleEditorFrameCtrl:SingleEditorFeatureBindedBtn_Click(obj, context)
  local AIEditorInterface = GetInst("AIEditorInterface")
  if not AIEditorInterface then
    return
  end
  local bindedBtData = self.model:GetBindedBTData()
  if not bindedBtData or type(bindedBtData.uuid) ~= "string" then
    return
  end
  AIEditorInterface:EnterWorldAiTree({
    uuid = bindedBtData.uuid
  })
end

function SingleEditorFrameCtrl:SingleEditorFeatureBindedBTMoreOpBtn_Click(obj, context)
  self.model:SetMoreOptType(self.define.MORE_OPTTYPE.BINDED)
  self.view:MoreOptFrameVisible(true)
  self.view:RefreshMoreOptList(obj)
  context:stopPropagation()
end

function SingleEditorFrameCtrl:AvailableListFrameClose_Click(obj, context)
  self.view:AvailableListVisible(false)
end

function SingleEditorFrameCtrl:AvailableListItem_Click(obj, context)
  if tolua.type(obj) ~= "miniui.GList" then
    return
  end
  local index = self.view:GetGlistSelectedIndex(context, self.view.widgets.availableBTList)
  if index < 0 then
    return
  end
  local btList = self.model:GetAvailableBTList()
  if type(btList) ~= "table" or #btList == 0 then
    return
  end
  if index < 1 or index > #btList then
    return
  end
  local btTreeData = btList[index]
  if type(btTreeData.uuid) ~= "string" then
    return
  end
  local modFilePath = self.model:GetGameModFilePath()
  if not modFilePath then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.BindActor) ~= "function" or type(AILibDBManager.UnBindActor) ~= "function" then
    return
  end
  local gameActorID = self.model:GetGameActorID()
  if not gameActorID then
    return
  end
  local ret = GetInst("AIEditorUIHelper"):CopyProjectOffical2Map(btTreeData.uuid)
  if ret then
    local curuuid = btTreeData.uuid
    local AIEditorUIHelper = GetInst("AIEditorUIHelper")
    local treeList = AIEditorUIHelper:GetAllAIProjectInPlugin()
    if type(treeList) == "table" and #treeList ~= 0 then
      self.model:SetAvailableBTList(treeList)
    else
      self.model:ClearAvailableBTList()
    end
    local btList = self.model:GetAvailableBTList()
    if type(btList) ~= "table" or #btList == 0 then
      return
    end
    for k, v in pairs(btList) do
      if v.uuid == curuuid then
        btTreeData = v
        break
      end
    end
  end
  local bindedBTData = self.model:GetBindedBTData()
  if bindedBTData and type(bindedBTData.uuid) == "string" then
    AILibDBManager:UnBindActor(bindedBTData.uuid, gameActorID, true)
  end
  local ret = AILibDBManager:BindActor(btTreeData.uuid, gameActorID, modFilePath)
  if not ret then
    return
  end
  self.model:SetBindedBTData(btTreeData)
  self.view:AvailableListVisible(false)
  self.view:UpdateNewSingleEditorActorFeature()
end

function SingleEditorFrameCtrl:AvailableListFrameCreateNewBTBtn_Click(obj, context)
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.CreateAndChooseProject) ~= "function" then
    return
  end
  local btTreeData = AIEditorUIHelper:CreateAndChooseProject()
  if type(btTreeData) ~= "table" or type(btTreeData.uuid) ~= "string" then
    return
  end
  local AILibDBManager = GetInst("AILibDBManager")
  if not AILibDBManager or type(AILibDBManager.BindActor) ~= "function" or type(AILibDBManager.UnBindActor) ~= "function" then
    return
  end
  local gameActorID = self.model:GetGameActorID()
  if not gameActorID then
    return
  end
  local modFilePath = self.model:GetGameModFilePath()
  if not modFilePath then
    return
  end
  local bindedBTData = self.model:GetBindedBTData()
  if bindedBTData and type(bindedBTData.uuid) == "string" then
    AILibDBManager:UnBindActor(bindedBTData.uuid, gameActorID, true)
  end
  local ret = AILibDBManager:BindActor(btTreeData.uuid, gameActorID, modFilePath)
  if not ret then
    return
  end
  self.model:SetBindedBTData(btTreeData)
  self.view:AvailableListVisible(false)
  self.view:UpdateNewSingleEditorActorFeature()
  GetInst("AIEditorInterface"):StandReportEventEnter("CREATURE_PAGE", "NewTree", "click")
end

function SingleEditorFrameCtrl:HideMoreOptFrame_Click()
  self.view:MoreOptFrameVisible(false)
end

function SingleEditorFrameCtrl:MoreOptListItem_Click(obj, context)
  if tolua.type(obj) ~= "miniui.GList" then
    return
  end
  local moreOptCfg
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local ix = self.view.widgets.moreOptList:getCustomData()
    moreOptCfg = self.model:GetAvailableListMoreOptCfg(ix)
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    moreOptCfg = self.model:GetBindedMoreOptCfg()
  end
  if type(moreOptCfg) ~= "table" then
    return
  end
  local index = self.view:GetGlistSelectedIndex(context, self.view.widgets.moreOptList)
  if index < 0 then
    return
  end
  local moreOpt = moreOptCfg[index]
  if moreOpt.name == GetS(9400004) then
    self:MoreOptRenameItem_Click(obj, context)
  elseif moreOpt.name == GetS(9400005) then
    self:MoreOptCopyItem_Click(obj, context)
  elseif moreOpt.name == GetS(9400006) or moreOpt.name == GetS(9400039) then
    self:MoreOptDeleteItem_Click(obj, context)
  elseif moreOpt.name == GetS(9400012) then
    self:MoreOptReplaceItem_Click(obj, context)
  elseif moreOpt.name == GetS(9400013) then
    self:MoreOptUnbindItem_Click(obj, context)
  end
end

function SingleEditorFrameCtrl:MoreOptCopyItem_Click(obj, context)
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.CopyProject) ~= "function" then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local selectedIndex = obj:getCustomData()
  local btDataList = self.model:GetAvailableBTList()
  if type(btDataList) ~= "table" or #btDataList == 0 then
    return
  end
  if selectedIndex < 1 or selectedIndex > #btDataList then
    return
  end
  local btTree = btDataList[selectedIndex]
  if type(btTree.uuid) ~= "string" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local btTreeCopy = AIProjectManager:CopyProject(curLib, btTree.uuid, nil)
  if type(btTreeCopy) ~= "table" or type(btTreeCopy.uuid) ~= "string" then
    return
  end
  local copyName = string.format("%s-%s_", btTree.Name, GetS(9400038))
  local newName
  for index = 1, 5 do
    newName = string.format("%s%d", copyName, index)
    local isDuplicate = self.model:IsBTDuplicateName(btTreeCopy.uuid, newName)
    if not isDuplicate then
      break
    end
  end
  local ret = AIProjectManager:SetProjectName(curLib, btTreeCopy.uuid, newName)
  self:GetAvailableBTTree()
end

function SingleEditorFrameCtrl:MoreOptReplaceItem_Click(obj, context)
  self:SingleEditorFeatureBindBtn_Click(obj, context)
end

function SingleEditorFrameCtrl:MoreOptUnbindItem_Click(obj, context)
  local ret = self.model:UnBindBTTree()
  if not ret then
    return
  end
  self.model:ClearBindedBTData()
  self.view:UpdateNewSingleEditorActorFeature()
end

function SingleEditorFrameCtrl:MoreOptDeleteItem_Click(obj, context)
  local selectedIndex = obj:getCustomData()
  self.view:DeleteConfirmFrameVisible(true, selectedIndex)
end

function SingleEditorFrameCtrl:MoreOptRenameItem_Click(obj, context)
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local selectedIndex = obj:getCustomData()
    self.view:RenameFrameVisible(true, selectedIndex)
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    self.view:RenameFrameVisible(true)
  end
  self.view:RenameTipVisible(false)
end

function SingleEditorFrameCtrl:RenameCloseBtn_Click(obj, context)
  self.view:RenameFrameVisible(false)
end

function SingleEditorFrameCtrl:RenameOkBtn_Click(obj, context)
  if not self.view.widgets.renameFrame or not self.view.widgets.renameEdit then
    return
  end
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.SetProjectName) ~= "function" then
    return
  end
  local btNewName = self.view.widgets.renameEdit:getText()
  if type(btNewName) ~= "string" then
    self.view:RenameFrameVisible(false)
    return
  end
  if #btNewName == 0 then
    self.view:ShowRenameEmptyTip()
    return
  end
  local OptType = self.model:GetMoreOptType()
  if OptType == self.define.MORE_OPTTYPE.AVAILABLELIST then
    local selectedIndex = self.view.widgets.renameFrame:getCustomData()
    local btList = self.model:GetAvailableBTList()
    if type(btList) ~= "table" then
      return
    end
    if selectedIndex < 1 or selectedIndex > #btList then
      return
    end
    local btTree = btList[selectedIndex]
    if type(btTree.Name) ~= "string" or type(btTree.uuid) ~= "string" then
      return
    end
    local isDuplicate = self.model:IsBTDuplicateName(btTree.uuid, btNewName)
    if isDuplicate then
      self.view:ShowRenameDuplicateTip()
      return
    end
    local ret = AIProjectManager:SetProjectName(curLib, btTree.uuid, btNewName)
    if not ret then
      return
    end
    btTree.Name = btNewName
    self:RefreshAvailableBTList()
    local bindedBtData = self.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" or type(bindedBtData.Name) ~= "string" or type(bindedBtData.uuid) ~= "string" then
      return
    end
    if btTree.uuid == bindedBtData.uuid then
      bindedBtData.Name = btNewName
      self.view:SetBindedTitle(btNewName)
    end
  elseif OptType == self.define.MORE_OPTTYPE.BINDED then
    local bindedBtData = self.model:GetBindedBTData()
    if type(bindedBtData) ~= "table" or type(bindedBtData.Name) ~= "string" or type(bindedBtData.uuid) ~= "string" then
      return
    end
    local isDuplicate = self.model:IsBTDuplicateName(bindedBtData.uuid, btNewName)
    if isDuplicate then
      self.view:ShowRenameDuplicateTip()
      return
    end
    local ret = AIProjectManager:SetProjectName(curLib, bindedBtData.uuid, btNewName)
    if not ret then
      return
    end
    bindedBtData.Name = btNewName
    self.view:SetBindedTitle(btNewName)
  end
  self.view:RenameFrameVisible(false)
  self.view:UpdateNewSingleEditorActorFeature()
end

function SingleEditorFrameCtrl:RenameEditLostFocus(obj, context)
end

function SingleEditorFrameCtrl:GetCharSize(charNum)
  if not charNum then
    return 0
  elseif 240 <= charNum then
    return 4
  elseif 224 <= charNum then
    return 3
  elseif 192 <= charNum then
    return 2
  elseif 0 <= charNum then
    return 1
  end
end

function SingleEditorFrameCtrl:RenameEditTextChange(obj, context)
  if not self.view.widgets.renameEdit then
    return
  end
  local renameText = self.view.widgets.renameEdit:getText()
  local len = string.len(renameText)
  local splitNum = 0
  if 45 < len then
    local byteIndex = 1
    while len > byteIndex do
      local byteTemp = string.byte(renameText, byteIndex)
      local subStrNum = self:GetCharSize(byteTemp)
      if 45 < splitNum + subStrNum then
        break
      end
      splitNum = splitNum + subStrNum
      byteIndex = byteIndex + subStrNum
    end
  else
    splitNum = len
  end
  local subStr = string.sub(renameText, 1, splitNum)
  self.view.widgets.renameEdit:setText(subStr)
end

function SingleEditorFrameCtrl:AvailableListMoreOpt_Click(obj, context, idx)
  self.model:SetMoreOptType(self.define.MORE_OPTTYPE.AVAILABLELIST)
  self.view:MoreOptFrameVisible(true)
  self.view.widgets.moreOptList:setCustomData(idx)
  self.view:RefreshMoreOptList(obj)
  context:stopPropagation()
end

function SingleEditorFrameCtrl:ConfirmOKBtn_Click(obj, context)
  if not self.view.widgets.btDeleteConfirmFrame then
    return
  end
  local selectedIndex = self.view.widgets.btDeleteConfirmFrame:getCustomData()
  local AIEditorUIHelper = GetInst("AIEditorUIHelper")
  if not AIEditorUIHelper or type(AIEditorUIHelper.GetCurLib) ~= "function" then
    return
  end
  local curLib = AIEditorUIHelper:GetCurLib()
  if not curLib then
    return
  end
  local availableList = self.model:GetAvailableBTList()
  if type(availableList) ~= "table" then
    return
  end
  if selectedIndex < 1 or selectedIndex > #availableList then
    return
  end
  local btTree = availableList[selectedIndex]
  if type(btTree) ~= "table" or type(btTree.uuid) ~= "string" then
    return
  end
  local AIProjectManager = GetInst("AIProjectManager")
  if not AIProjectManager or type(AIProjectManager.DeleteProject) ~= "function" then
    return
  end
  local ret = AIProjectManager:DeleteProject(curLib, btTree.uuid)
  self.view:DeleteConfirmFrameVisible(false)
  if not ret then
    return
  end
  GetInst("AILibDBManager"):OnProjectDeleted(btTree.uuid)
  local bindedBTData = self.model:GetBindedBTData()
  if type(bindedBTData) == "table" and bindedBTData.uuid and btTree.uuid == bindedBTData.uuid then
    self.model:ClearBindedBTData()
    self.view:UpdateNewSingleEditorActorFeature()
  end
  self:GetAvailableBTTree()
end

function SingleEditorFrameCtrl:ConfirmCancelBtn_Click(obj, context)
  self.view:DeleteConfirmFrameVisible(false)
end

function SingleEditorFrameCtrl:ConfirmCloseBtn_Click(obj, context)
  self.view:DeleteConfirmFrameVisible(false)
end
