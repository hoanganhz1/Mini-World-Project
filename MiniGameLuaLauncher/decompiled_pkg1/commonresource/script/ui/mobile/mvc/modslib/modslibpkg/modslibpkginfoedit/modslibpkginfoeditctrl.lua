local ModsLibPkgInfoEditCtrl = Class("ModsLibPkgInfoEditCtrl", ClassList.UIBaseCtrl)

function ModsLibPkgInfoEditCtrl:Create(param)
  return ClassList.ModsLibPkgInfoEditCtrl.new(param)
end

function ModsLibPkgInfoEditCtrl:Init(param)
  self.define.enterType = {
    none = 0,
    sel = 1,
    creat = 2,
    edit = 3
  }
  self.define.uin = AccountManager:getUin()
  self.define.flag = false
  self.define.frameList = {}
  self.importClick = false
end

function ModsLibPkgInfoEditCtrl:Start()
  self.view:SetPanelUpdate(0.05)
end

function ModsLibPkgInfoEditCtrl:Refresh()
  local pkgDesc = self.model:GetIncomingParam().pkgDesc or {}
  local enterType = self.model:GetIncomingParam().enterType
  local isFirst = self.model:GetIncomingParam().isFirst
  if enterType then
    if not isFirst then
      pkgDesc = self.model:GetModEditData()
    elseif enterType == self.define.enterType.creat then
      pkgDesc = deep_copy_table(GetInst("ModsLibPkgManager"):LoadTmpPkgInfo())
      if pkgDesc then
        self.model:SetModEditData(pkgDesc)
      else
        self.model:InitCreatPkgInfo()
      end
      if self.model:GetModEditData() == nil then
        SetSwitchBtnState("ModsLibPkgInfoEditEditorBtn", 1)
      end
      pkgDesc = self.model:GetModEditData()
    elseif enterType == self.define.enterType.edit then
      self.tmpModEditData = {}
      self.tmpModEditData.name = pkgDesc.name
      self.tmpModEditData.description = pkgDesc.description
      self.tmpModEditData.openedit = pkgDesc.openedit
      self.tmpModEditData.standalone = pkgDesc.standalone
      self.tmpModEditData.headicon = pkgDesc.headicon
    end
    local uin = pkgDesc.authorUin
    local isTotal = self.model:GetIncomingParam().isTotal or false
    local openedit = not GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetIsReadOnly()
    self.view:SetModsPkgInfo(enterType, pkgDesc, isTotal)
    self.view:ShowEditBtn(uin, enterType, isTotal, openedit)
    self.view:IsShowCamera(isTotal, enterType, openedit, uin)
    self.view:EditBoxEnableEdit(openedit, enterType, uin)
  end
  local CommentList = pkgDesc.commentlist
  if CommentList and 0 < #CommentList then
    self.model:SetCommentList(CommentList)
    self.view:RefresfCommentList(CommentList)
  end
  self.model:SetModEditData(pkgDesc)
  self.importClick = false
end

function ModsLibPkgInfoEditCtrl:Reset()
  local pkgDesc = self.model:GetModEditData()
  if pkgDesc and self.model:GetIncomingParam().enterType == self.define.enterType.creat then
    local infolist = self.view:GetModsLibPkgData(self.model:GetIncomingParam().enterType)
    pkgDesc.name = infolist.name
    pkgDesc.description = infolist.description
    self.model:SetModEditData(pkgDesc)
  end
end

function ModsLibPkgInfoEditCtrl:OpenEditorOnClick()
  if not ResourceCenterIsInMap() and not self.model:GetIncomingParam().isTotal then
    return
  end
  local switchName = this:GetName()
  local bkg = getglobal(switchName .. "Bkg")
  local point = getglobal(switchName .. "Point")
  local state = 0
  if point:GetRealLeft() - bkg:GetRealLeft() > 20 then
    self.model:SetModEditOpenEdit(false)
    state = 0
  else
    self.model:SetModEditOpenEdit(true)
    state = 1
  end
  SetSwitchBtnState(switchName, state)
end

function ModsLibPkgInfoEditCtrl:DescOnShow()
  if not ResourceCenterIsInMap() and not self.model:GetIncomingParam().isTotal then
    self.view:DescMaskShow(true)
  else
    self.view:DescMaskShow(false)
  end
end

function ModsLibPkgInfoEditCtrl:NameEditOnClick()
  if not ResourceCenterIsInMap() and not self.model:GetIncomingParam().isTotal then
    ShowGameTipsWithoutFilter(GetS(36004))
  end
end

function ModsLibPkgInfoEditCtrl:MaskDescOnClick()
  if not ResourceCenterIsInMap() and not self.model:GetIncomingParam().isTotal then
    ShowGameTipsWithoutFilter(GetS(36004))
  end
end

function ModsLibPkgInfoEditCtrl:CommentBtnOnClick()
end

function ModsLibPkgInfoEditCtrl:ShowMapCameraOnClicked()
  self:HideUI()
  self.view:CloseFrame()
  self.view:ShowShotFrame()
end

function ModsLibPkgInfoEditCtrl:ScreenShotClick()
  self.view:HideScreenShotChildFrame()
  self.define.flag = true
  SnapshotForGame:requestSaveSnapshot()
end

function ModsLibPkgInfoEditCtrl:ChangeViewClick()
  if CurMainPlayer then
    local mode = CurMainPlayer:getViewMode()
    CurMainPlayer:setViewMode((mode + 1) % CurMainPlayer:getViewModeNum())
  end
end

function ModsLibPkgInfoEditCtrl:ScreenShotUpdate()
  if self.define.flag == true and SnapshotForGame:isSnapshotFinished() then
    self:ScreenShotClickBack()
    self.view:ShowFrame()
    self:ShowUI()
    self.view:ShowScreenShotChildFrame()
    self.define.flag = false
  end
end

function ModsLibPkgInfoEditCtrl:ScreenShotClickBack()
  local enterType = self.model:GetIncomingParam().enterType
  local snapshotPath = "data/modpkg/tmpImage.png"
  if enterType ~= self.define.enterType.creat then
    snapshotPath = self.model:GetPicPath() .. "/icon.png_"
  end
  if not gFunc_isStdioFileExist(snapshotPath) then
    gFunc_makeStdioDir("data/modpkg/")
  end
  if SnapshotForGame:saveSnapshotByPath(snapshotPath) then
    GetMusicManager():PlaySound2D("sounds/ui/button/camera.ogg", 1)
    self.view:ResetSnapshotPic(snapshotPath)
    self.view:HideShotFrame()
    local picMd5 = gFunc_getSmallFileMd5(snapshotPath)
    self.model:SetPicMd5(picMd5)
    if enterType == self.define.enterType.creat then
      self.model:SetSnapshotPath(snapshotPath)
    end
  else
    self.view:HideShotFrame()
  end
end

function ModsLibPkgInfoEditCtrl:ShowUI()
  for index = 1, #self.define.frameList do
    if self.define.frameList[index] then
      self.define.frameList[index]:Show()
    end
  end
  self.define.frameList = {}
  if CurMainPlayer then
    CurMainPlayer:setUIHide(false)
  end
  getglobal("UIHideFrame"):Hide()
  GetClientInfo():appalyGameSetData()
  GetInst("MiniUIManager"):ShowMiniUI()
end

function ModsLibPkgInfoEditCtrl:HideUI()
  for i = 1, #t_UIName do
    local frame = getglobal(t_UIName[i])
    if frame and frame:IsShown() then
      frame:Hide()
      table.insert(self.define.frameList, frame)
    end
  end
  for i = 1, #t_allFrame do
    local frame = getglobal(t_allFrame[i])
    if frame and frame:IsShown() then
      frame:Hide()
      table.insert(self.define.frameList, frame)
    end
  end
  if getglobal("UIHideFrame") then
    getglobal("UIHideFrame"):Show()
  end
  if GetClientInfo():isMobile() then
    getglobal("UIHideFrameScreenshotBtn"):Hide()
    getglobal("UIHideFrameExitBtn"):Hide()
  end
  if CurMainPlayer then
    CurMainPlayer:setUIHide(true)
  end
  GetClientInfo():appalyGameSetData()
  GetInst("MiniUIManager"):HideMiniUI()
end

function ModsLibPkgInfoEditCtrl:ScreenShotClose()
  self.view:HideShotFrame()
  self.view:ShowFrame()
  self:ShowUI()
end

function ModsLibPkgInfoEditCtrl:CreateModslibPkg()
  local modEditInfo = self:GetModEditInfo()
  if not modEditInfo then
    return
  end
  local infoList = self.view:GetModsLibPkgData(self.define.enterType.creat)
  modEditInfo.name = infoList.name
  modEditInfo.description = infoList.description
  if not modEditInfo.name or string_trim(modEditInfo.name) == "" then
    ShowGameTips(GetS(33124), 3)
    return
  end
  local hasplugin = false
  local plugins = GetInst("ModsLibPkgManager"):LoadTmpPkgPluginInfo()
  local plugin = {}
  for key, value in pairs(plugins) do
    for k, v in pairs(value) do
      table.insert(plugin, v)
    end
  end
  local ret, relyInfos = inspectSelectMod(plugin)
  if ret == MakeModPacket.Fail then
    local itemname = {}
    for i = 1, #relyInfos do
      local item = relyInfos[i]
      local orginType = item.orginType + 1
      for a = #plugins[orginType], 1, -1 do
        if item.orginID == plugins[orginType][a].ID or plugins[orginType][a].realID and plugins[orginType][a].realID == item.orginID then
          table.insert(itemname, "#cFF0000" .. plugins[item.orginType + 1][a].Name)
          table.remove(plugins[item.orginType + 1], a)
          break
        end
      end
    end
    MessageBoxFrameList(GetS(33200), itemname)
    GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit"):updateSelectMod(plugins)
    return
  end
  for key, arr in pairs(plugins) do
    if arr and next(arr) then
      hasplugin = true
      break
    end
  end
  if not hasplugin then
    ShowGameTips(GetS(33212), 3)
    return
  end
  
  local function callback(isCreat)
    if isCreat then
      local uuidStr = self:requestCreateMods(modEditInfo)
      self.model:SetModEditData(nil)
      if ResourceCenterPluginPkgIsBeyondPkgExport(1) then
        ShowGameTips(GetS(33222), 3)
        GetInst("UIManager"):Close(self.define.uiName)
        GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
        ModsLib_CloseClick()
        ModEditorMgr:onleaveEditCurrentMod()
      else
        ModMgr:copyModFromLibraryToWorld(uuidStr, WorldMgr:getWorldId())
        MessageBox(MessageBoxType.pluginForce, GetS(33153), function(btn)
          if ClientCurGame:isInGame() then
            if IsUIFrameShown("ResourceCenter") then
              GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
            end
            GetInst("UIManager"):Close(self.define.uiName)
            GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
            ModsLib_CloseClick()
            ModEditorMgr:onleaveEditCurrentMod()
            EnterMainMenuInfo.ReLoadGame = {}
            EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
            HideUI2GoMainMenu()
            GetClientGameManagerPtr():gotoGame("MainMenuStage")
          end
        end)
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = MAP_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 10,
          notfresh = true
        })
        GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorResourceDef.event.reload_resource_data, {
          libraryId = RES_MODEL_CLASS + 1,
          page = 2,
          firstClassify = 10
        })
      end
      GetInst("ModsLibPkgManager"):SaveTmpPkgPluginInfo()
      GetInst("ModsLibPkgManager"):SavePkgRedSignInfo()
      GetInst("ModsLibPkgManager"):SaveTmpIsAddPluginFinished()
      GetInst("ModsLibPkgManager"):SaveTmpPkgInfo()
    end
  end
  
  if GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").view:HasRedPoint() then
    MessageBox(MessageBoxType.pluginCreat, GetS(33125), function(btn)
      if btn == "left" then
        return
      elseif btn == "right" then
        callback(true)
      end
    end, nil, nil, nil, true)
  else
    callback(true)
  end
end

function ModsLibPkgInfoEditCtrl:UploadConfirm(uuid, isPublished)
  if IsUIFrameShown("ModsLibPkgInfoEdit") then
    GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
  end
  if IsUIFrameShown("ModsLibPkgPluginEdit") then
    GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
  end
  local modData = ModMgr:findModFromLibrary(uuid)
  local fileName = modData:getModDirTolua()
  local transData = {uuid = uuid, resType = PLUGIN_PACKAGE_TYPE}
  GetInst("ResourceService"):ReqPreUploadCdnUrlForPluginPackage(fileName, transData, function(error, data)
    if error == PluginPackageErrorCode.OK and isPublished then
      MessageBox(31, GetS(33190), function(btn)
        if btn == "left" then
        elseif btn == "right" then
          GetInst("ResourceService"):UpdatePluginPackageShopItemResource(data.uuid)
        end
      end, nil, nil, nil, true)
    end
  end)
end

function ModsLibPkgInfoEditCtrl:SaveModslibPkg(justForClose)
  local succeed
  local modEditData = self.model:GetModEditData()
  local enterType = self.model:GetIncomingParam().enterType
  local isReadOnly = GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetIsReadOnly()
  if isReadOnly then
    if justForClose then
      self:ClostPkgInfoEdit()
    else
      ShowGameTips(GetS(33172))
    end
    return
  end
  if not modEditData then
    if justForClose then
      self:ClostPkgInfoEdit()
    end
    return
  end
  local uuid = modEditData.uuid
  local disablePluginIds = GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetDisablePluginIds()
  local strdataArr = JSON:encode({data = disablePluginIds})
  ModEditorMgr:resetDisableIDListFile(strdataArr, uuid)
  local infoList = self.view:GetModsLibPkgData(enterType)
  modEditData.name = infoList.name
  modEditData.description = infoList.description
  if not modEditData.name or string_trim(modEditData.name) == "" then
    if justForClose then
      self:ClostPkgInfoEdit()
    else
      ShowGameTips(GetS(33124), 3)
    end
    return
  end
  local isPluginModify = self:IsPluginModify(modEditData)
  if isPluginModify == false then
    self:ClostPkgInfoEdit()
    return
  end
  succeed = ModEditorMgr:requestSaveModSetting(modEditData.name, modEditData.description, "", modEditData.openedit, modEditData.standalone, modEditData.headicon, modEditData.picMd5)
  if enterType == self.define.enterType.edit then
    self.model:SetModEditData(nil)
  end
  ShowGameTips(GetS(3940))
  if self.model:GetIncomingParam().isTotal == true then
    if self.model:GetIncomingParam().pkgState and (self.model:GetIncomingParam().pkgState == PluginPackageFlag.UPLOADED or self.model:GetIncomingParam().pkgState == PluginPackageFlag.PUBLISHED) and not self.importClick then
      MessageBox(MessageBoxType.pluginSave, GetS(33159), function(btn)
        if btn == "left" then
          self:ClostPkgInfoEdit()
        elseif btn == "right" then
          if not GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr") then
            local param = {IsTotal = true}
            GetInst("UIManager"):Open("ResourceCenterPluginPkgMgr", param)
          end
          if succeed then
            if uuid then
              GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):UploadOneData(uuid, {
                id = uuid,
                is_published = self.model:GetIncomingParam().pkgState == PluginPackageFlag.PUBLISHED
              })
            end
            GetInst("UIManager"):Close("ResourceCenterPluginPkgMgr")
          end
          self:ClostPkgInfoEdit()
        end
      end)
    else
      self:ClostPkgInfoEdit()
    end
    if IsUIFrameShown("ResourceCenterPluginPkgMgr") then
      GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):Refresh({IsTotal = true})
      return
    end
  else
    MessageBox(MessageBoxType.plugin, GetS(33161), function(btn)
      if btn == "left" then
        GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
        GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
      elseif btn == "right" and ClientCurGame:isInGame() then
        GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
        GetInst("UIManager"):Close(self.define.uiName)
        GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
        EnterMainMenuInfo.ReLoadGame = {}
        EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
        HideUI2GoMainMenu()
        GetClientGameManagerPtr():gotoGame("MainMenuStage")
        return
      end
    end)
  end
  if succeed and GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):EditRefresh()
  end
end

function ModsLibPkgInfoEditCtrl:ImportPluginPkg(uuid)
  ResourceCenterImportPluginPkg(uuid)
end

function ModsLibPkgInfoEditCtrl:ImportBtnClicked()
  local modEditData = self.model:GetModEditData()
  if not modEditData then
    return
  end
  local uuid = modEditData.uuid
  if not uuid then
    return
  end
  local isReadOnly = GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetIsReadOnly()
  if not ResourceCenterIsInMap() then
    isReadOnly = true
  end
  if not isReadOnly then
    local enterType = self.model:GetIncomingParam().enterType
    local disablePluginIds = GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit").model:GetDisablePluginIds()
    local strdataArr = JSON:encode({data = disablePluginIds})
    ModEditorMgr:resetDisableIDListFile(strdataArr, uuid)
    local infoList = self.view:GetModsLibPkgData(enterType)
    modEditData.name = infoList.name
    modEditData.description = infoList.description
    if not modEditData.name or string_trim(modEditData.name) == "" then
      ShowGameTips(GetS(33124), 3)
      return
    end
    local isPluginModify = self:IsPluginModify(modEditData)
    if isPluginModify then
      local succeed = ModEditorMgr:requestSaveModSetting(modEditData.name, modEditData.description, "", modEditData.openedit, modEditData.standalone, modEditData.headicon, modEditData.picMd5)
    end
    if enterType == self.define.enterType.edit then
      self.model:SetModEditData(nil)
    end
  end
  self.importClick = true
  self:ClostPkgInfoEdit()
  self:ImportPluginPkg(uuid)
end

function ModsLibPkgInfoEditCtrl:ClostPkgInfoEdit()
  GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
  GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
end

function ModsLibPkgInfoEditCtrl:requestCreateMods(modEditInfo)
  local strModInfo = JSON:encode(modEditInfo)
  local uuidStr = ModEditorMgr:newRequestCreateMod(strModInfo)
  if not uuidStr then
    return
  end
  local plugins = GetInst("ModsLibPkgManager"):LoadTmpPkgPluginInfo()
  if plugins then
    for key, arr in pairs(plugins) do
      if arr and next(arr) then
        local modType = BLOCK_MOD
        if key == 2 then
          modType = BLOCK_MOD
        end
        if key == 3 then
          modType = ACTOR_MOD
        end
        if key == 4 then
          modType = ITEM_MOD
        end
        if key == 5 then
          modType = CRAFT_MOD
        end
        if key == 6 then
          modType = FURNACE_MOD
        end
        if key == 7 then
          modType = PLOT_MOD
        end
        if key == 8 then
          modType = STATUS_MOD
        end
        local strdataArr = JSON:encode({data = arr})
        ModEditorMgr:newRequestParseData(strdataArr, uuidStr, modType)
      end
    end
    local signdata = GetInst("ModsLibPkgManager"):LoadPkgRedSignInfo()
    if signdata then
      local strdataArr = JSON:encode({redsign = signdata})
      ModEditorMgr:resetAcceSignListFile(strdataArr, uuidStr)
      GetInst("ModsLibPkgManager"):SavePkgRedSignInfo(nil)
    end
    if ModEditorMgr.saveAllocatedIds then
      ModEditorMgr:saveAllocatedIds(uuidStr)
    end
    self:PackDeveloperModPacket(uuidStr, plugins)
    return uuidStr
  end
end

local plugintype_idx = {
  [2] = {
    "block",
    "getBlockDefById"
  },
  [3] = {
    "actor",
    "getMonsterDefById"
  },
  [4] = {
    "item",
    "getItemDefById"
  },
  [5] = {
    "craft",
    "getCraftingDefById"
  },
  [6] = {
    "furnace",
    "getFurnaceDefById"
  },
  [7] = {
    "plot",
    "getNpcPlotDefById"
  },
  [8] = {
    "status",
    "getStatusDefById"
  }
}

function ModsLibPkgInfoEditCtrl:PackDeveloperModPacket(uuidStr, plugins)
  if not SSMainManager then
    print("SS ERROR! pack developer mod packet failed\239\188\129 SSMainManager is nil\239\188\129")
    return
  end
  local mods = {}
  local originidInfos = {}
  for plugintype, pluginarr in pairs(plugins) do
    local sskey, methodname = unpack(plugintype_idx[plugintype])
    if sskey then
      local modids = mods[sskey] or {}
      local originid2filename = originidInfos[sskey] or {}
      for _, plugininfo in ipairs(pluginarr) do
        local pluginid = (sskey == "craft" or sskey == "furnace") and plugininfo.realID or plugininfo.ID
        table.insert(modids, pluginid)
        local def = ModEditorMgr[methodname](ModEditorMgr, pluginid)
        if def then
          originid2filename[pluginid] = def.EnglishName
        else
          print("SS ERROR! pack developer modpacketid failed! get block def failed!")
        end
      end
      mods[sskey] = modids
      originidInfos[sskey] = originid2filename
    end
  end
  if not next(mods) then
    print("SS ERROR! pack developer modpacket failed! mods is empty!")
    return
  end
  if originidInfos.actor then
    local num = ItemDefCsv:getNum()
    for k, v in pairs(originidInfos.actor) do
      if tonumber(v) then
        for i = 4097, num do
          local def = ItemDefCsv:get(i)
          if def and def.CopyID and def.CopyID == 13400 and def.InvolvedID and def.InvolvedID == k then
            if not originidInfos.item then
              originidInfos.item = {}
            end
            originidInfos.item[def.ID] = v
            break
          end
        end
      end
    end
  end
  SSMainManager:PackModPacket(uuidStr, mods, originidInfos)
end

function ModsLibPkgInfoEditCtrl:GetModEditInfo()
  local modEditData = self.model:GetModEditData()
  modEditData.standalone = false
  modEditData.headicon = GetHeadIconIndex()
  return modEditData
end

function ModsLibPkgInfoEditCtrl:CommentFrame_OnUpdate()
  self.view:CommentFrame_OnUpdate()
end

function ModsLibPkgInfoEditCtrl:CheckPerCenter()
  local uin = self.model:GetModEditData().authorUin
  if uin then
    OpenNewPlayerCenter(uin)
    SearchWatchUin = uin
  end
end

function ModsLibPkgInfoEditCtrl:ShowOpenEditTips()
  self.view:ShowOpenEditTips()
end

function ModsLibPkgInfoEditCtrl:CloseOpenEditTips()
  self.view:CloseOpenEditTips()
end

function ModsLibPkgInfoEditCtrl:ShowOpenEditTipsOnClick()
  if not ResourceCenterIsInMap() then
    return
  end
  if self.define.showTips and self.define.showTips == false then
    self.define.showTips = true
    self:ShowOpenEditTips()
  else
    self.define.showTips = false
    self:CloseOpenEditTips()
  end
end

function ModsLibPkgInfoEditCtrl:JumpToResourCenter(labID, LabLabelID)
  GetInst("UIManager"):Close(self.define.uiName)
  GetInst("UIManager"):Close("ModsLibPkgPluginEdit")
  if GetInst("UIManager"):GetCtrl("ModsLib") then
    GetInst("UIManager"):Close("ModsLib")
  end
  GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabBtnClicked(labID)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabLabelBtnCLicked(LabLabelID)
end

function ModsLibPkgInfoEditCtrl:NameFocusLost()
  local text = this:GetText()
  self.model:SetName(text)
end

function ModsLibPkgInfoEditCtrl:DescFocusLost()
  local text = this:GetText()
  self.model:SetDesc(text)
end

function ModsLibPkgInfoEditCtrl:ResetPkgDesc()
  local pkgDesc = self.model:GetModEditData()
  if pkgDesc and self.tmpModEditData then
    pkgDesc.name = self.tmpModEditData.name
    pkgDesc.description = self.tmpModEditData.description
    pkgDesc.openedit = self.tmpModEditData.openedit
    pkgDesc.standalone = self.tmpModEditData.standalone
    pkgDesc.headicon = self.tmpModEditData.headicon
  end
end

function ModsLibPkgInfoEditCtrl:IsPluginModify(modEditData)
  local isModSetting = ModEditorMgr:isModSetting(modEditData.name, modEditData.description, modEditData.openedit, modEditData.standalone, modEditData.headicon, modEditData.picMd5)
  if isModSetting == false then
    return true
  end
  local isPluginModify = GetInst("ModsLibPkgManager"):GetPluginModify()
  if isPluginModify then
    return true
  end
  return false
end
