local ModsLibCtrl = ClassEx("ModsLibCtrl", ClassList.UIBaseCtrl)

function ModsLibCtrl:Create(param)
  return ClassList.ModsLibCtrl.new(param)
end

function ModsLibCtrl:Init(param)
  self.super.Init(self, param)
  self.define.title = {
    GetS(3917),
    GetS(4066),
    GetS(4065),
    GetS(4063),
    GetS(4067)
  }
  self.define.enterType = {
    normal = 1,
    game = 2,
    createmap = 3
  }
  self.define.selectStatus = {
    normal = 1,
    del = 2,
    add = 3
  }
  self.define.tabs = {
    {
      index = 1,
      title = GetS(3929),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 2,
      title = GetS(3931),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 3931
    },
    {
      index = 3,
      title = GetS(3932),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 3932
    },
    {
      index = 4,
      title = GetS(3933),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 3933
    },
    {
      index = 5,
      title = GetS(1231),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 1231
    },
    {
      index = 6,
      title = GetS(1230),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 1230
    },
    {
      index = 7,
      title = GetS(11006),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 11006
    },
    {
      index = 8,
      title = GetS(9550),
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      },
      desc = 9550
    }
  }
  self.define.tabType = {
    none = 0,
    setting = 1,
    block = 2,
    actor = 3,
    item = 4,
    recipe = 5,
    smelting = 6,
    plot = 7,
    status = 8
  }
  self.define.modelType = {
    [1] = "setting",
    [2] = "block",
    [3] = "actor",
    [4] = "item",
    [5] = "craft",
    [6] = "furnace",
    [7] = "plot",
    [8] = "status"
  }
  self.define.tabNum = 7
  self.define.maxCustomComponentNum = 300
  self.define.selectMods = {}
  self.define.modsCount = {
    componentCount = 0,
    modCount = 0,
    CustomComponentCount = 0
  }
end

function ModsLibCtrl:Start()
  self.super.Start(self)
  local incomingParam = self.model:GetIncomingParam() or {}
  if incomingParam.frameLevel then
    self.view.root:SetFrameLevel(incomingParam.frameLevel)
  end
  self:RegisterEvents()
end

function ModsLibCtrl:RegisterEvents()
  self.enterWorldHandle = SubscribeGameEvent(nil, GameEventType.EnterWorld, function(context)
    NewEventBridgeOldEvent(GameEventType.EnterWorld, context)
    arg1 = GameEventType.EnterWorld
    if arg1 == "GIE_ENTER_WORLD" then
      self:ResetAddModsCount()
    end
  end)
end

function ModsLibCtrl:UnRegisterEvents()
  if self.enterWorldHandle then
    UnsubscribeGameEvent(nil, GameEventType.EnterWorld, self.enterWorldHandle)
  end
end

function ModsLibCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.helpBtn, UIEventType_Click, function(obj, context)
      self:HelpBtnClicked()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.tableList, "GList.itemRenderer", function(comp, idx, obj)
      self.view:TableListItemRenderer(idx + 2, obj)
    end)
    miniUIEventDispatcher:addEventListener(self.view.tableList, UIEventType_ClickItem, function(obj, context)
      local index = self.view.tableList:getSelectedIndex() + 2
      self:ChangeTab(index)
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.listview, "GList.itemRenderer", function(comp, idx, obj)
      if self.UpdateCellInfo then
        local selBtn = obj:getChild("Sel")
        local btn = tolua.cast(selBtn, "miniui.GButton")
        if not tolua.isnull(btn) then
          btn:addClickListener(function(context)
            self:ModsLibItemSelBtnClicked(idx + 1, obj)
            context:stopPropagation()
          end, 101)
        end
        self:UpdateCellInfo(idx + 1, obj)
      end
    end)
    miniUIEventDispatcher:addEventListener(self.view.listview, UIEventType_ClickItem, function(obj, context)
      local index = self.view.listview:getSelectedIndex()
      self:ModsLibItemClicked(index)
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmaddbtn, UIEventType_Click, function(obj, context)
      self:ModsLibConfirmAddBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.createPkgBtn, UIEventType_Click, function(obj, context)
      self:ModsLibCreatePkgBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.delbtn, UIEventType_Click, function(obj, context)
      self:ModsLibDelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmdelbtn, UIEventType_Click, function(obj, context)
      self:ModsLibConfirmDelBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.startgamebtn, UIEventType_Click, function(obj, context)
      self:ModsLibStartGameBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmselectbtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.wikiBtn, UIEventType_Click, function(obj, context)
      self:OpenCreatorWiki()
    end)
    miniUIEventDispatcher:addEventListener(self.view.newBtn, UIEventType_Click, function(obj, context)
      threadpool:work(function()
        self:newBtnClicked()
      end)
    end)
    miniUIEventDispatcher:addEventListener(self.view.modifyBtn, UIEventType_Click, function(obj, context)
      threadpool:work(function()
        self:modifyBtnBtnClicked()
      end)
    end)
    miniUIEventDispatcher:addEventListener(self.view.createPageCloseBtn, UIEventType_Click, function(obj, context)
      self:createPageCloseBtnClicked()
    end)
  end
end

function ModsLibCtrl:Refresh()
  self.super.Refresh(self)
  standReportEvent("401", "PLUGIN_LIBRARY_TOP", "-", "view")
  self.model:ClearTabData()
  local incomingParam = self.model:GetIncomingParam() or {}
  local enterType = incomingParam.enterType and incomingParam.enterType or self.define.enterType.normal
  self.model:SetEnterType(enterType)
  self.model:SetSelectStatus(self.define.selectStatus.normal)
  local ret, moddesc = GetInst("ModsLibDataManager"):LoadModsData(enterType == self.define.enterType.game, incomingParam.uuid)
  if ret then
    self.view:InitTabList(enterType)
    self.model:SetTabIndex(self.define.tabType.block)
    self:InitEditMod(moddesc)
    self:LoadInfo()
  else
    ShowGameTips(GetS(3248), 3)
  end
  local isInGame = ClientCurGame and ClientCurGame:isInGame() or false
  self.view:ShowCreateBkgBtn(isInGame)
end

function ModsLibCtrl:Reset()
  self.super.Reset(self)
  if ClientCurGame and ClientCurGame:isInGame() then
    local addModsNum = self:GetAddModsCount()
    if 0 < addModsNum then
      local text = tostring(addModsNum) .. "\228\184\170\230\143\146\228\187\182\230\156\170\231\148\159\230\149\136"
      getglobal("GongNengFramePluginPkgTipsBtn"):Show()
      getglobal("GongNengFramePluginPkgTipsFrameText"):SetText(text)
    else
      getglobal("GongNengFramePluginPkgTipsBtn"):Hide()
      getglobal("GongNengFramePluginPkgTipsFrame"):Hide()
    end
  end
end

function ModsLibCtrl:OnRemove()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
  self:UnRegisterEvents()
end

function ModsLibCtrl:FGUIHandleEvent(eventName)
end

function ModsLibCtrl:OnModify(id)
  if id and 0 < id then
    local tabIndex = self.model:GetTabIndex()
    local def = self.model:GetDefById(tabIndex, id)
    if not def then
      return
    end
    SetSingleEditorFrame(self.define.modelType[tabIndex], def, false, true)
  end
end

function ModsLibCtrl:OnCreate(id)
  if id and 0 < id then
    local tabIndex = self.model:GetTabIndex()
    local def = self.model:GetDefById(tabIndex, id)
    if not def then
      return
    end
    SetSingleEditorFrame(self.define.modelType[tabIndex], def, 0 < id, true)
  end
end

function ModsLibCtrl:ManageAdd(open)
  self.view:ClearSelectData()
  self.model:ClearTabData()
  local enterType = self.model:GetEnterType()
  local isMapMod = enterType == self.define.enterType.game
  local incomingParam = self.model:GetIncomingParam() or {}
  local uuid = incomingParam and incomingParam.uuid
  if open then
    isMapMod = false
    uuid = ModMgr:getUserDefaultModUUID()
    self.view:SetTitle(self.define.title[5])
    self.view:ShowCreateBkgBtn(false)
  else
    self.view:SetTitle(self.define.title[enterType] or self.define.title[1])
    self.view:ShowCreateBkgBtn(true)
  end
  self.view:ManageDisableMods(open)
  ModEditorMgr:onleaveEditCurrentMod()
  local ret, moddesc = GetInst("ModsLibDataManager"):LoadModsData(isMapMod, uuid)
  if ret then
    self.model:SetSelectStatus(open and self.define.selectStatus.add or self.define.selectStatus.normal)
    self:InitEditMod(moddesc)
    self:LoadInfo()
  end
end

function ModsLibCtrl:CloseBtnClicked()
  standReportEvent("401", "PLUGIN_LIBRARY_TOP", "close", "click")
  local incomingParam = self.model:GetIncomingParam() or {}
  if incomingParam.editmode == 1 and incomingParam.haveModified == true then
    local moddesc = ModEditorMgr:getCurrentEditModDesc()
    statisticsGameEvent(511, "%lls", moddesc.uuid)
  end
  if self.model:GetSelectStatus() == self.define.selectStatus.add then
    self:ManageAdd(false)
    return
  end
  ModEditorMgr:requestSaveUserModAllocatedId()
  ModsLib_OnLeave()
  if incomingParam.callback then
    incomingParam.callback(self.define.modsCount, incomingParam.userdata)
  end
end

function ModsLibCtrl:HelpBtnClicked()
  local helpText, enterType, selectStatus = "", self.model:GetEnterType(), self.model:GetSelectStatus()
  if enterType == self.define.enterType.normal then
    helpText = GetS(4069)
  elseif enterType == self.define.enterType.game then
    helpText = GetS(4070)
  elseif enterType == self.define.enterType.createmap then
    helpText = GetS(4071)
  end
  if selectStatus == self.define.selectStatus.add then
    helpText = GetS(4072)
  end
  local param = {}
  param.titleStr = GenerateUBBStr(GetS(3983))
  param.contentStr = GenerateUBBStr(helpText)
  GetInst("MiniUIManager"):OpenUI("ExplainFrame", "miniui/miniworld/ugc_explain", "ExplainFrameAutoGen", param)
  if not AccountManager:getNoviceGuideState("guideeditorhelp") then
    AccountManager:setNoviceGuideState("guideeditorhelp", true)
  end
end

function ModsLibCtrl:InitEditMod()
  local param = self.model:GetIncomingParam()
  if param then
    Current_Edit_Mode = param.editmode
    Current_Edit_MapOwid = param.owid
  end
end

function ModsLibCtrl:LoadInfo()
  CurEditorClass = self.define.modelType[self.model:GetTabIndex()]
  self.view:UpdateBottom(self.model:GetEnterType(), self.model:GetSelectStatus())
  local num = #self.model:GetCurTabData() + 1
  self.view.listview:setNumItems(num)
end

function ModsLibCtrl:ChangeTab(tabIndex)
  self.model:SetTabIndex(tabIndex)
  self:LoadInfo()
end

function ModsLibCtrl:UpdateCellInfo(index, cell)
  local datalist = self.model:GetCurTabData()
  self.view:UpdateListItem(cell, datalist[index], index, self.model:GetSelectStatus(), self.model:GetTabIndex(), self:isMapMod())
end

function ModsLibCtrl:ModsLibItemSelBtnClicked(index, cell)
  local datalist = self.model:GetCurTabData()
  if not datalist or index > #datalist then
    return
  end
  local tabIndex = self.model:GetTabIndex()
  if self.view:CheckIfSelected(tabIndex, index) then
    self.view:SetSelectData(tabIndex, index, nil)
  else
    local info = datalist[index]
    local infoTab = {
      EnglishName = info.EnglishName,
      ID = info.ID
    }
    if tabIndex == self.define.tabType.block then
      if tonumber(info.Texture2) then
        infoTab.modelfilename = info.Texture2
        infoTab.modeltype = info.modelType
      end
    elseif tabIndex == self.define.tabType.actor then
      if info.ModelType == MONSTER_CUSTOM_MODEL or info.ModelType == MONSTER_FULLY_CUSTOM_MODEL or info.ModelType == MONSTER_IMPORT_MODEL then
        infoTab.modelfilename = info.Model
        infoTab.modeltype = info.ModelType
      end
      infoTab.__id = self:AddSelStoreBySelActor(infoTab.ID)
    elseif tabIndex == self.define.tabType.recipe then
      infoTab.ID = info.realID or info.ID
    elseif tabIndex == self.define.tabType.smelting then
      infoTab.ID = info.realID or info.ID
    elseif tabIndex == self.define.tabType.item then
      if info.Icon == "customitem" then
        infoTab.modelfilename = info.Model
      elseif info.Icon == "fullycustomitem" then
        infoTab.modelfilename = info.Model
        infoTab.modeltype = FULLY_ITEM_MODEL
      elseif info.Icon == "importcustommodel" then
        infoTab.modelfilename = info.Model
        infoTab.modeltype = IMPORT_ITEM_MODEL
      end
    elseif tabIndex == self.define.tabType.plot then
      infoTab.__id = self:AddSelTaskBySelPlot(infoTab.ID)
    end
    self.view:SetSelectData(tabIndex, index, infoTab)
  end
  self:UpdateCellInfo(index, cell)
end

function ModsLibCtrl:ModsLibItemClicked(index)
  local datalist = self.model:GetCurTabData()
  if not datalist or index > #datalist then
    return
  end
  local isAdd = #datalist == index
  if isAdd then
    if self:isMapMod() and self.model:GetSelectStatus() ~= self.define.selectStatus.add then
      self:ManageAdd(true)
    else
      self:OnAddBtnClick()
    end
  else
    if self.model:GetSelectStatus() ~= self.define.selectStatus.normal then
      return
    end
    local def = datalist[index + 1]
    local tabIndex = self.model:GetTabIndex()
    if tabIndex == self.define.tabType.block then
      def = ModEditorMgr:getBlockDefById(def.ID)
    elseif tabIndex == self.define.tabType.recipe then
      def = ModEditorMgr:getCraftingDefById(def.realID)
    elseif tabIndex == self.define.tabType.smelting then
      def = ModEditorMgr:getFurnaceDefById(def.realID)
    end
    SetSingleEditorFrame(self.define.modelType[tabIndex], def)
  end
end

function ModsLibCtrl:OnAddBtnClick()
  self.view:ShowCreatePage(self.model:GetTabIndex())
end

function ModsLibCtrl:newBtnClicked()
  self.view:HideCreatePage()
  local tabIndex = self.model:GetTabIndex()
  local SelectorType = tabIndex - 1
  local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTemp(SelectorType)
  local text = "strType = " .. strType .. ", id = " .. id
  if strType then
    if strType == "selecttemplate" then
      local function filter(data)
        for i, value in ipairs(data) do
          if value.datalist ~= nil then
            local newList = {}
            
            for index, innerData in ipairs(value.datalist) do
              if innerData.def and innerData.def.CopyID <= 0 then
                table.insert(newList, innerData)
              end
            end
            value.datalist = newList
          end
        end
        return data
      end
      
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, true, nil, filter)
      if "ok" == strType then
        self:OnCreate(id)
      end
    elseif strType == "new" then
      if SelectorType == 3 then
        local param = {}
        
        function param.OnClose(ItemId)
          if ItemId and 0 < ItemId then
            local tempoate_id = ItemId
            self:OnCreate(tempoate_id)
          else
          end
        end
        
        ModsLibItemTypeSelect_Open(param)
      else
        local tempoate_id = self.model:GetNewModTemplateID(tabIndex)
        self:OnCreate(tempoate_id)
      end
    elseif strType == "ok" then
      self:OnCreate(id)
    end
  end
end

function ModsLibCtrl:modifyBtnBtnClicked()
  self.view:HideCreatePage()
  local SelectorType = self.model:GetTabIndex() - 1
  
  local function filter(data)
    for i, value in ipairs(data) do
      if value.datalist ~= nil then
        local newList = {}
        for index, innerData in ipairs(value.datalist) do
          if innerData.def and innerData.def.CopyID <= 0 then
            table.insert(newList, innerData)
          end
        end
        value.datalist = newList
      end
    end
    return data
  end
  
  local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, false, nil, filter)
  if "ok" == strType then
    self:OnModify(id)
  end
end

function ModsLibCtrl:createPageCloseBtnClicked()
  self.view:HideCreatePage()
end

function ModsLibCtrl:ModsLibCreatePkgBtnClicked()
  local tmpPkgPluginIsAdded = GetInst("ModsLibPkgManager"):LoadTmpIsAddPluginFinished()
  local param = {}
  if not tmpPkgPluginIsAdded then
    param.enterType = 1
  else
    param.enterType = 2
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/commonTexture"
  })
  SceneEditorUIInterface:OpenUI("ModsLibPkg", "miniui/miniworld/ugc_modsLib", "ModsLibPkgAutoGen", param)
end

function ModsLibCtrl:ModsLibDelBtnClicked()
  local status = self.model:GetSelectStatus()
  if status == self.define.selectStatus.normal then
    self.view:ClearSelectData()
    self.model:SetSelectStatus(self.define.selectStatus.del)
    self.view:ShowCreateBkgBtn(false)
  else
    self.model:SetSelectStatus(self.define.selectStatus.normal)
    self.view:ShowCreateBkgBtn(true)
  end
  self:LoadInfo()
end

function ModsLibCtrl:ModsLibConfirmDelBtnClicked()
  if self.view:CheckIfHasSelectData() then
    MessageBox(5, GetS(4700))
    GetInst("MessageBoxFrameMgr"):SetClientString("\229\136\160\233\153\164\230\143\146\228\187\182\233\161\185\231\155\174")
  else
    self.view:ClearSelectData()
    self.model:SetSelectStatus(self.define.selectStatus.normal)
    self:LoadInfo()
    self.view:ShowCreateBkgBtn(true)
  end
end

function ModsLibCtrl:ModsLibStartGameBtnClicked()
  ClearGameTips()
  if ClientCurGame:isInGame() then
    self:CloseBtnClicked()
    EnterMainMenuInfo.ReLoadGame = {}
    EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
    HideUI2GoMainMenu()
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    return
  end
  local incomingParam = self.model:GetIncomingParam() or {}
  local owid = incomingParam.owid
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(3632), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(10561), 3)
    return
  end
  ModsLib_OnLeave()
  Log("Enter game: owid = " .. tostring(owid))
  RequestEnterWorld(owid, false, function(succeed)
    if succeed then
      HideLobby()
      ShowLoadingFrame()
    end
  end)
end

function ModsLibCtrl:ModsLibConfirmAddBtnClicked()
  local lastEditorInfo = self.model:GetIncomingParam() or {}
  if lastEditorInfo then
    local srcmod = ModEditorMgr:getCurrentEditMod()
    local srcmoddesc = ModEditorMgr:getCurrentEditModDesc()
    local uuid, dstmoddesc = lastEditorInfo.uuid
    if lastEditorInfo.isMapMod then
      dstmoddesc = ModMgr:getMapModDescByUUID(uuid)
    else
      dstmoddesc = ModMgr:getModDescByUUID(uuid)
    end
    local changes = {}
    for i = 2, #self.define.tabs do
      local data = self.view:GetSelectData(self.define.tabs[i].index)
      if data and table.num_pairs(data) > 0 then
        for k, v in pairs(data) do
          if i == self.define.tabType.block then
            ModEditorMgr:copyBlock(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            if v.modelfilename and lastEditorInfo.owid then
              if v.modeltype and v.modeltype == FULLY_BLOCK_MODEL then
                FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              elseif v.modeltype and v.modeltype == IMPORT_BLOCK_MODEL then
                ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              else
                CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              end
            end
          elseif i == self.define.tabType.actor then
            ModEditorMgr:copyActor(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            if v.__id then
              ModEditorMgr:copyShop(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            end
            if v.modelfilename and lastEditorInfo.owid then
              if v.modeltype and v.modeltype == MONSTER_FULLY_CUSTOM_MODEL then
                FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              elseif v.modeltype and v.modeltype == MONSTER_IMPORT_MODEL then
                ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              else
                CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename, true)
              end
            end
          elseif i == self.define.tabType.item then
            ModEditorMgr:copyItem(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            if 0 < v.ID then
              local PhysicsActorDef = PhysicsActorCsv:get(v.ID)
              if PhysicsActorDef then
                ModEditorMgr:copyPhyMaterial(PhysicsActorDef.MaterialID, srcmoddesc, srcmod, dstmoddesc)
              end
            end
            if v.modelfilename and lastEditorInfo.owid then
              if v.modeltype and v.modeltype == FULLY_ITEM_MODEL then
                FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              elseif v.modeltype and v.modeltype == IMPORT_ITEM_MODEL then
                ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              else
                CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, v.modelfilename)
              end
            end
            if 0 < v.ID then
              GetInst("ModsLibEditorItemPartMgr"):CopyModelFile2Map(lastEditorInfo.owid, v.ID)
            end
          elseif i == self.define.tabType.recipe then
            ModEditorMgr:copyCrafting(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
          elseif i == self.define.tabType.smelting then
            ModEditorMgr:copyFurnace(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
          elseif i == self.define.tabType.plot then
            ModEditorMgr:copyPlot(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            if v.__id then
              ModEditorMgr:copyTask(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
            end
          elseif i == self.define.tabType.status then
            ModEditorMgr:copyStatus(v.EnglishName, srcmoddesc, srcmod, dstmoddesc)
          end
          if self.model:GetTabIndex() == i then
            changes[v.EnglishName] = true
          end
          self.define.selectMods[v.EnglishName] = true
        end
      end
    end
    MyModsEditorFrameClearAvatarIconCache()
    lastEditorInfo.tabindex = self.model:GetTabIndex()
    lastEditorInfo.haveModified = true
    ShowGameTips(GetS(4079), 3)
  end
  self:ManageAdd(false)
end

function ModsLibCtrl:DeleteSlot()
  local mapowid = 0
  if Current_Edit_MapOwid then
    mapowid = Current_Edit_MapOwid
  end
  for i = 1, #self.define.tabs do
    local data = self.view:GetSelectData(self.define.tabs[i].index)
    if data and 0 < table.num_pairs(data) then
      for k, v in pairs(data) do
        if i == self.define.tabType.block then
          ModEditorMgr:delModSlotFileById(BLOCK_MOD, v.ID, mapowid)
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        elseif i == self.define.tabType.actor then
          ModEditorMgr:delModSlotFileById(ACTOR_MOD, v.ID, mapowid)
          if v.__id then
            ModEditorMgr:delModSlotFileById(SHOP_MOD, v.__id, mapowid)
          end
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        elseif i == self.define.tabType.item then
          ModEditorMgr:delModSlotFileById(ITEM_MOD, v.ID, mapowid)
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        elseif i == self.define.tabType.recipe then
          ModEditorMgr:delModSlotFileById(CRAFT_MOD, v.ID)
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        elseif i == self.define.tabType.smelting then
          ModEditorMgr:delModSlotFileById(FURNACE_MOD, v.ID)
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        elseif i == self.define.tabType.plot then
          ModEditorMgr:delModSlotFileById(PLOT_MOD, v.ID, mapowid)
          if v.__id then
            ModEditorMgr:delModSlotFileById(TASK_MOD, v.__id, mapowid)
          end
          self:clearTriggerandScript(self.define.modelType[i], v.ID)
        else
          if i == self.define.tabType.status then
            ModEditorMgr:delModSlotFileById(STATUS_MOD, v.ID)
            self:clearTriggerandScript(self.define.modelType[i], v.ID)
          else
          end
        end
        self.define.selectMods[v.EnglishName] = false
      end
    end
  end
  local lastEditorInfo = self.model:GetIncomingParam() or {}
  lastEditorInfo.haveModified = true
  ShowGameTips(GetS(3992), 3)
  self.view:ClearSelectData()
  self.model:ClearTabData()
  self.model:SetSelectStatus(self.define.selectStatus.normal)
  self:LoadInfo()
  self.view:ShowCreateBkgBtn(true)
end

function ModsLibCtrl:clearTriggerandScript(name, id)
  local lastEditorInfo = self.model:GetIncomingParam() or {}
  local owid = lastEditorInfo.owid
  if not owid then
    return
  end
  local curType1 = PluginDeveloperGetHandleType(id, 1)
  if name == "actor" or name == "block" then
    ScriptSupportCtrl:delScriptConfig(curType1, owid)
  end
  if curType1.name then
    curType1.name = curType1.name .. "local"
  end
  ScriptSupportCtrl:delScriptConfig(curType1, owid)
  local curType2 = PluginDeveloperGetHandleType(id, 2)
  if name == "actor" or name == "block" then
    ScriptSupportCtrl:delScriptConfig(curType2, owid)
  end
  if curType2.name then
    curType2.name = curType2.name .. "local"
  end
  ScriptSupportCtrl:delScriptConfig(curType2, owid)
end

function ModsLibCtrl:Close()
  GetInst("MiniUIManager"):CloseUI("ModsLibAutoGen")
end

function ModsLibCtrl:isMapMod()
  return self.model:GetEnterType() == self.define.enterType.game or self.model:GetEnterType() == self.define.enterType.createmap
end

function ModsLibCtrl:GetAddModsCount()
  local modsNum = 0
  for key, value in pairs(self.define.selectMods) do
    if value then
      modsNum = modsNum + 1
    end
  end
  return modsNum
end

function ModsLibCtrl:ResetAddModsCount()
  self.define.selectMods = {}
end

function ModsLibCtrl:OpenCreatorWiki()
  local defaultUrl = ClientUrl:GetUrlString("HttpDeveloperCollege", "/cyclopdeia?wikiMenuId=1857&wikiId=1305")
  local url = ns_version.Dev_wiki_link and ns_version.Dev_wiki_link.chajiankuWiki or defaultUrl
  if url then
    url = url .. "&portrait=1"
    open_http_link(url, "posting")
  end
end

function ModsLibCtrl:AddSelTaskBySelPlot(id)
  local plotDef = ModEditorMgr:getNpcPlotDefById(id)
  if not plotDef then
    return
  end
  local num = plotDef:getCreateTaskIDNum()
  for i = 1, num do
    local taskid = plotDef:getCreateTaskID(i - 1)
    local taskDef = ModEditorMgr:getNpcTaskDefById(taskid)
    if taskDef then
      return taskid
    end
  end
  return nil
end

function ModsLibCtrl:AddSelStoreBySelActor(id)
  if id < 1000 then
    local sum = DefMgr:getNpcShopDefNum()
    for i = 0, sum - 1 do
      local def = DefMgr:getNpcShopDefByIndex(i)
      if def and DefMgr:getNpcShopNpcInnerId(def.sInnerKey, def.iShopID / 100, def.iShopID / 100) == id then
        return def.iShopID
      end
    end
  else
    local num = 0
    local keys = ModEditorMgr:getNpcShopKeys(id)
    print("string.len(keys):", string.len(keys), id)
    local keylist = split(keys, "|")
    local interactNum = interactData.GetAllNum()
    if 0 < string.len(keys) then
      for k, v in ipairs(keylist) do
        num = num + 1
      end
    else
      num = 0
    end
    for i = 1, num do
      local NpcShopDef = ModEditorMgr:getNpcShopDefById(keylist[i])
      if NpcShopDef then
        return NpcShopDef.iShopID
      end
    end
  end
  return nil
end

function ModsLibCtrl:RefreshList()
  self.model:ClearTabData()
  self:LoadInfo()
end
