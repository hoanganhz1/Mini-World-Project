ResourceCenterPluginPkgMaxImport = 15

function ResourceCenterPluginPkgIsBeyondPkgExport(num, owid)
  owid = owid or ResourceCenterArchiveSelectOwid()
  local mapCount = 0
  if ClientCurGame and ClientCurGame:isInGame() then
    mapCount = ModMgr:getMapModCount() - 1
  elseif owid then
    mapCount = ModMgr:getMapHadLoadModNum(owid)
  end
  if num > ResourceCenterPluginPkgMaxImport - mapCount then
    return true
  end
  return false
end

function ResourceCenterPluginPkgIsImport(uuid, owid)
  local IsImport = false
  owid = owid or ResourceCenterArchiveSelectOwid()
  if not owid then
    return
  end
  if ClientCurGame and ClientCurGame:isInGame() then
    local data2 = ModMgr:getMapModDescByUUID(uuid)
    if data2 then
      IsImport = true
    end
  else
    IsImport = ModMgr:modIsImportInMap(owid, uuid, 1)
  end
  return IsImport
end

function ResourceCenterPluginPkgImportMod(uuid, owid)
  if ModMgr and uuid and owid then
    local curwid = owid
    if curwid and ModMgr:copyModFromLibraryToWorld(uuid, curwid) == true then
      local pluginNum = ModMgr:getModNumByUUID(uuid)
      ImportPluginPkgReport(1, uuid .. "_" .. pluginNum)
      local serverTime = getServerTime()
      local desc = ModMgr:getModDescByUUID(uuid)
      if desc then
        ModMgr:modifyModTimeStamp(desc.uuid, desc.rootDir, serverTime)
      end
      ResourceCenterPluginPkgEnterGame(33153, true, owid)
      return true
    end
  else
    return false
  end
end

function PkgMgrImportPluginPkg(uuid, owid, sucessCallback, failCallback)
  if not sucessCallback or type(sucessCallback) ~= "function" then
    function sucessCallback()
    end
  end
  if not failCallback or type(failCallback) ~= "function" then
    function failCallback()
    end
  end
  if not uuid or not owid then
    failCallback()
    return
  end
  local IsImport = ResourceCenterPluginPkgIsImport(uuid, owid)
  local apiVersion
  local data1 = ModMgr:getModDescByUUID(uuid)
  if data1 == nil then
    ShowGameTips(GetS(759), 3)
    failCallback()
    return
  end
  apiVersion = data1.apiVersion
  local curVersion = GetClientInfo():GetClientVersion()
  if apiVersion > curVersion then
    MessageBox(4, GetS(33168), function(btn)
      failCallback()
    end)
  end
  if IsImport == true then
    MessageBox(5, GetS(33216), function(btn)
      if btn == "left" then
        if ResourceCenterPluginPkgImportMod(uuid, owid) == true then
          ShowGameTips(GetS(33227), 3)
          sucessCallback()
        else
          ShowGameTips(GetS(33228), 3)
          failCallback()
        end
      end
      if btn == "right" then
        failCallback()
      end
    end)
  elseif ResourceCenterPluginPkgIsBeyondPkgExport(1, owid) then
    MessageBox(4, GetS(33195), function(btn)
      failCallback()
    end)
  elseif ResourceCenterPluginPkgImportMod(uuid, owid) == true then
    ShowGameTips(GetS(33227), 3)
    sucessCallback()
  else
    ShowGameTips(GetS(33228), 3)
    failCallback()
  end
end

function ResourceCenterImportPluginPkg(uuid, owid, sucessCallback, failCallback, OnClose, Out)
  if ClientCurGame then
    if ClientCurGame:isInGame() then
      owid = owid or CurWorld and CurWorld:getOWID() or 0
      PkgMgrImportPluginPkg(uuid, owid, sucessCallback, failCallback)
    else
      owid = owid or ResourceCenterArchiveSelectOwid()
      local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
      if openType == ResourceCenterOpenFrom.FromLobby then
        GetInst("UIManager"):Open("ResourceCenterPluginPkgImportSelect", {
          uuid = uuid,
          Out = Out,
          OnClose = OnClose,
          sucessCallback = sucessCallback,
          failCallback = failCallback
        })
      else
        PkgMgrImportPluginPkg(uuid, owid, sucessCallback, failCallback)
      end
    end
  end
end

function ResourceCenterPluginPkgEnterGame(stringId, force, importMap)
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if openType ~= ResourceCenterOpenFrom.FromMap then
    if importMap then
      MessageBox(MessageBoxType.pluginOutMapImport, GetS(33226), function(btn, owid)
        if btn == "left" then
          GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
          if IsUIFrameShown("ResourceCenter") then
            GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
          end
          if IsUIFrameShown("ResourceShopItemDetail") then
            GetInst("UIManager"):Close("ResourceShopItemDetail")
          end
          if IsUIFrameShown("ResourceShop") then
            GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
          end
          if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
            local cInterface = GetInst("CreationCenterInterface")
            if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
              cInterface:EnterGameCloseCreationCenterFrames()
            end
          end
          if AccountManager:requestEnterWorld(owid, false) then
            HideLobby()
            ShowLoadingFrame()
          end
        elseif ResourceCenterIsInArchive() then
          ResourceCenterAddMapMod()
        end
      end, importMap)
    end
  elseif openType == ResourceCenterOpenFrom.FromMap then
    if force == true then
      MessageBox(MessageBoxType.pluginForce, GetS(stringId), function(btn)
        if ClientCurGame:isInGame() then
          GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
          if IsUIFrameShown("ResourceShopItemDetail") then
            GetInst("UIManager"):Close("ResourceShopItemDetail")
          end
          if IsUIFrameShown("ResourceShop") then
            GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
          end
          if IsUIFrameShown("ResourceCenter") then
            GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
          end
          if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
            local cInterface = GetInst("CreationCenterInterface")
            if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
              cInterface:EnterGameCloseCreationCenterFrames()
            end
          end
          EnterMainMenuInfo.ReLoadGame = {}
          EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
          HideUI2GoMainMenu()
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
          return
        end
      end)
    else
      MessageBox(MessageBoxType.plugin, GetS(stringId), function(btn)
        if btn == "left" then
        end
        if btn == "right" and ClientCurGame:isInGame() then
          GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
          if IsUIFrameShown("ResourceShopItemDetail") then
            GetInst("UIManager"):Close("ResourceShopItemDetail")
          end
          if IsUIFrameShown("ResourceShop") then
            GetInst("UIManager"):GetCtrl("ResourceShop"):CloseBtnClicked()
          end
          if IsUIFrameShown("ResourceCenter") then
            GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
          end
          if GetInst("MiniUIManager"):IsShown("CreationCenterMain") then
            local cInterface = GetInst("CreationCenterInterface")
            if cInterface and cInterface.EnterGameCloseCreationCenterFrames then
              cInterface:EnterGameCloseCreationCenterFrames()
            end
          end
          EnterMainMenuInfo.ReLoadGame = {}
          EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
          HideUI2GoMainMenu()
          GetClientGameManagerPtr():gotoGame("MainMenuStage")
          return
        end
      end)
    end
  end
end

function ImportPluginPkgReport(num, string)
  local fromid = 0
  local desc = ResourceCenterGetCurMapDesc()
  if desc then
    if desc.fromowid then
      fromid = desc.fromowid
    end
    if fromid == 0 then
      fromid = "-"
    end
  end
end

function ResourceCenterAddMapMod()
  local owid = ResourceCenterArchiveSelectOwid()
  if owid then
    ModMgr:unLoadCurMods(owid, false)
    ModMgr:loadWorldMods(owid, -1)
  end
  if IsUIFrameShown("ResourceCenterPluginPkgMgr") then
    GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr").model:GetData()
    GetInst("UIManager"):GetCtrl("ResourceCenterPluginPkgMgr"):RefreshCurPage()
  end
end
