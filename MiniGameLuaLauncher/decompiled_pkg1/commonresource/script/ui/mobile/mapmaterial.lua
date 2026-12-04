local MapMaterialFrame_FirstShow = true
local MaterialMods_Max = 20
local allMatModDescs = {}
local defaultMatModDesc, curWorldOwid, originWorldMatModDesc, curWorldMatModDesc, MapMaterialInfo_ModDesc

function MapMaterialFrame_BeginEdit(owid)
  Log("MapMaterialFrame_BeginEdit " .. owid)
  ModMgr:updateModList(false)
  curWorldOwid = owid
  if not defaultMatModDesc then
    MapMaterialFrame_OnLoad()
  end
  allMatModDescs = {}
  table.insert(allMatModDescs, defaultMatModDesc)
  for i = 0, ModMgr:getAllModCount() - 1 do
    local moddesc = ModMgr:getModDesc(i)
    if moddesc.modtype == ModType_MaterialNonFree then
      table.insert(allMatModDescs, moddesc)
    end
  end
  print("allMatModDescs = ", allMatModDescs)
  local loadmodflags = LuaInterface:band(LMF_Default, LuaInterface:bnot(LMF_ParseComponents))
  ModMgr:loadWorldMods(curWorldOwid, loadmodflags)
  originWorldMatModDesc = nil
  for i = 0, ModMgr:getMapModCount() - 1 do
    local mapmoddesc = ModMgr:getMapModDescByIndex(i)
    if mapmoddesc.modtype == ModType_MaterialNonFree then
      originWorldMatModDesc = mapmoddesc
    end
  end
  if originWorldMatModDesc then
    print("originWorldMatModDesc = ", originWorldMatModDesc.uuid)
  else
    print("originWorldMatModDesc = ", nil)
  end
  curWorldMatModDesc = originWorldMatModDesc
  getglobal("MapMaterialFrame"):Show()
end

function MapMaterialFrame_EndEdit()
  Log("MapMaterialFrame_EndEdit")
  getglobal("MapMaterialFrame"):Hide()
  getglobal("MapMaterialInfoFrame"):Hide()
  curWorldOwid = nil
  curWorldMatModDesc = nil
  originWorldMatModDesc = nil
  ModMgr:unLoadCurMods(false)
end

function MapMaterialFrame_OnLoad()
  getglobal("MapMaterialFrameHelpBtn"):Hide()
  getglobal("MapMaterialFrameTitleBkgHelp"):Hide()
  getglobal("MapMaterialFrameTitleName"):SetAnchorOffset(30, 0)
  UITemplateBaseFuncMgr:registerFunc("MapMaterialFrameCloseBtn", MapMaterialFrameCloseBtn_OnClick, "\230\157\144\232\180\168\232\174\190\231\189\174\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("MapMaterialFrameTitleName"):SetText(GetS(4776))
  defaultMatModDesc = GameModDesc()
  defaultMatModDesc.uuid = "(defaultMatMod)"
  defaultMatModDesc.name = GetS(4779)
  defaultMatModDesc.author = GetS(4780)
  if isAbroadEvn() then
    defaultMatModDesc.authorUin = 1000001000
  else
    defaultMatModDesc.authorUin = 1000
  end
  defaultMatModDesc.modetype = 1
end

function MapMaterialFrame_OnShow()
  if MapMaterialFrame_FirstShow then
    MapMaterialFrame_FirstShow = false
    InitMaterialModsLayout()
  end
  MapMaterialUpdateMaterialMods()
end

function MapMaterialFrame_OnHide()
  ModEditorMgr:onleaveEditCurrentMod()
end

function MapMaterialFrame_OnUpdate()
end

function MapMaterialFrameCloseBtn_OnClick()
  MapMaterialFrame_EndEdit()
end

function MapMaterialFrameTabsBtn_OnClick()
end

function MapMaterialFrame_StartGame(worldId)
  if worldId == 0 then
    ShowGameTips(GetS(13), 3)
    return false
  end
  if worldId == ShareingMapIndex and GetClientInfo():isSharingOWorld() then
    ShowGameTips(GetS(14), 3)
    return false
  end
  local worldInfo = AccountManager:findWorldDesc(worldId)
  if not worldInfo then
    ShowGameTips(GetS(13), 3)
    return false
  end
  local checkwid = worldInfo.fromowid
  if checkwid == 0 then
    checkwid = worldInfo.worldid
  end
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(checkwid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(10561), 3)
    return false
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(3632), 3)
    return false
  end
  if worldInfo.openpushtype == 1 or worldInfo.openpushtype == 2 then
    ShowGameTips(GetS(14), 3)
    return false
  end
  if 3 <= worldInfo.openpushtype then
    ShowGameTips(GetS(15), 3)
    return false
  end
  if AccountManager:getUin() ~= worldInfo.realowneruin and GetInst("mainDataMgr"):AB_singleP2P() then
    GetInst("lobbyInterface"):CreateP2PSingleRoom(worldInfo.worldid, nil, {})
  else
    RequestEnterWorld(worldInfo.worldid, false, function(succeed)
      if succeed then
        if worldInfo then
          GetInst("lobbyDataManager"):AddLastEditTime(worldInfo.worldid, os.time())
        end
        EnterWorld_ExtraSet("", 1)
        HideLobby()
        ShowLoadingFrame()
        ns_ma.ma_play_map_set_enter({where = "single"})
      end
    end)
  end
  return true
end

function MapMaterialFrameStartGameBtn_OnClick()
  local owid = curWorldOwid
  if originWorldMatModDesc ~= curWorldMatModDesc then
    Log("applying material mod, owid=" .. curWorldOwid)
    if originWorldMatModDesc then
      ModMgr:deleteMapMaterialModByUUID(originWorldMatModDesc.uuid, curWorldOwid)
    end
    if curWorldMatModDesc then
      ModMgr:copyModFromLibraryToWorld(curWorldMatModDesc.uuid, curWorldOwid)
    end
    Log("applying succeed")
  end
  MapMaterialFrame_EndEdit()
  if isAbroadEvn() and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.Survival) then
    GetInst("MiniUIManager"):GetCtrl("NewMapDetail"):ContinueBtn_OnClick("material")
    return
  end
  if isEnableNewLobby and isEnableNewLobby() then
    if GetInst("mainDataMgr"):AB_NewArchiveLobbyMain() then
      MapMaterialFrame_StartGame(owid)
    elseif GetInst("UIManager"):GetCtrl("MapDetailInfo") then
      GetInst("UIManager"):GetCtrl("MapDetailInfo"):IntroduceStarGameBtn_OnClick("material")
    end
  else
    ArchiveInfoFrameIntroduceStarGameBtn_OnClick()
  end
end

function MaterialModTemplateCheckBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local moddesc = allMatModDescs[index]
  local worldInfo = AccountManager:getMyWorldList():findWorldDesc(curWorldOwid)
  if moddesc == defaultMatModDesc then
    curWorldMatModDesc = nil
    MapMaterialUpdateMaterialMods()
  elseif moddesc.modtype == ModType_MaterialNonFree then
    ReqGetMaterialModUnlocked(moddesc.uuid, function(isunlocked, moddesc)
      if isunlocked then
        curWorldMatModDesc = moddesc
        MapMaterialUpdateMaterialMods()
      elseif isAbroadEvn() and GetInst("MainV2Config"):isUseMainV2Module(G_V2LobbyConstants.EUIType.MultiPlayer) then
        MiniworksMod_OnClick(index - 1)
      else
        MessageBox(19, isAbroadEvn() and GetS(4781) or GetS(234060), function(btn)
          if btn == "left" then
            HideLobby()
            getglobal("MapMaterialFrame"):Hide()
            g_jump_ui_switch[18]()
          end
        end)
      end
    end, moddesc)
  end
end

function MaterialModTemplate_OnClick()
  local index = this:GetClientID()
  local moddesc = allMatModDescs[index]
  SetMapMaterialInfoFrame(moddesc)
end

function InitMaterialModsLayout()
  for i = 1, MaterialMods_Max do
    local x = 5 + (i - 1) % 2 * 535
    local y = 8 + math.floor((i - 1) / 2) * 161
    getglobal("MaterialModsEntry" .. i):SetPoint("topleft", "MaterialModsPlane", "topleft", x, y)
  end
end

function MapMaterialUpdateMaterialMods()
  Log("MapMaterialUpdateMaterialMods")
  for i = 1, MaterialMods_Max do
    local modui = getglobal("MaterialModsEntry" .. i)
    if i <= #allMatModDescs then
      local moddesc = allMatModDescs[i]
      modui:Show()
      UpdateSingleMatMod(modui, moddesc)
    else
      modui:Hide()
    end
  end
  local plane = getglobal("MaterialModsPlane")
  local minheight = plane:GetRealHeight()
  plane:SetSize(1, math.max(math.ceil(#allMatModDescs / 2) * 161, 530))
end

function UpdateSingleMatMod(modui, moddesc)
  local uiname = modui:GetName()
  if moddesc then
    getglobal(uiname .. "Name"):SetText(moddesc.name or "")
    if ModEditorMgr:checkFileExist(moddesc.rootDir .. "/icon.png") then
      getglobal(uiname .. "Pic"):SetTexture(moddesc.rootDir .. "/icon.png", true)
    elseif ModEditorMgr:checkFileExist(moddesc.rootDir .. "/icon.png_") then
      getglobal(uiname .. "Pic"):SetTexture(moddesc.rootDir .. "/icon.png_", true)
    else
      getglobal(uiname .. "Pic"):SetTexture("ui/mobile/texture2/bigtex/materialmodthumb.png")
    end
    getglobal(uiname .. "AuthorName"):SetText(moddesc.author or "")
    getglobal(uiname .. "Desc"):SetText(moddesc.description or "")
    local download_num = moddesc.download_count or 0
    if lang_show_as_K() and 1000 < download_num then
      getglobal(uiname .. "Down"):SetText(string.format("%0.1f", download_num / 1000) .. "K")
    elseif 10000 < download_num then
      getglobal(uiname .. "Down"):SetText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
    else
      getglobal(uiname .. "Down"):SetText(tostring(download_num))
    end
    if curWorldMatModDesc and curWorldMatModDesc.uuid == moddesc.uuid then
      getglobal(uiname .. "CheckBtnChecked"):Show()
    elseif curWorldMatModDesc == nil and moddesc == defaultMatModDesc then
      getglobal(uiname .. "CheckBtnChecked"):Show()
    else
      getglobal(uiname .. "CheckBtnChecked"):Hide()
    end
    if originWorldMatModDesc and originWorldMatModDesc.uuid == moddesc.uuid then
      getglobal(uiname .. "UseTag"):Show()
    elseif originWorldMatModDesc == nil and moddesc == defaultMatModDesc then
      getglobal(uiname .. "UseTag"):Show()
    else
      getglobal(uiname .. "UseTag"):Hide()
    end
  else
    getglobal(uiname .. "Pic"):SetTexture("")
  end
end

function SetMapMaterialFrameDealMsg(isDeal)
  getglobal("MaterialMods"):setDealMsg(isDeal)
end

function SetMapMaterialInfoFrame(moddesc)
  MapMaterialInfo_ModDesc = moddesc
  getglobal("MapMaterialInfoFrameIntroduceName"):SetText(moddesc.name or "")
  getglobal("MapMaterialInfoFrameIntroduceAuthor"):SetText(moddesc.author or "")
  if ModEditorMgr:checkFileExist(moddesc.rootDir .. "/icon.png") then
    getglobal("MapMaterialInfoFrameIntroduceThumb"):SetTexture(moddesc.rootDir .. "/icon.png", true)
  elseif ModEditorMgr:checkFileExist(moddesc.rootDir .. "/icon.png_") then
    getglobal("MapMaterialInfoFrameIntroduceThumb"):SetTexture(moddesc.rootDir .. "/icon.png_", true)
  else
    getglobal("MapMaterialInfoFrameIntroduceThumb"):SetTexture("ui/mobile/texture2/bigtex/materialmodthumb.png")
  end
  getglobal("MapMaterialInfoFrameIntroduceDesc"):SetText(moddesc.description or "")
  if not getglobal("MapMaterialInfoFrame"):IsShown() then
    getglobal("MapMaterialInfoFrame"):Show()
    SetMapMaterialFrameDealMsg(false)
  end
end

function MapMaterialInfoFrame_OnShow()
  getglobal("MapMaterialInfoFrameMask"):Show()
  if isAbroadEvn() then
    local MapMaterialInfoFrameIntroduceNameTitle = getglobal("MapMaterialInfoFrameIntroduceNameTitle")
    local MapMaterialInfoFrameIntroduceAuthorTitle = getglobal("MapMaterialInfoFrameIntroduceAuthorTitle")
    local titleNameStr = GetS(351) .. ":"
    local titleAuthorStr = GetS(352) .. ":"
    MapMaterialInfoFrameIntroduceNameTitle:SetText(titleNameStr)
    MapMaterialInfoFrameIntroduceAuthorTitle:SetText(titleAuthorStr)
    local length = MapMaterialInfoFrameIntroduceNameTitle:GetTextExtentWidth(titleNameStr)
    MapMaterialInfoFrameIntroduceNameTitle:SetSize(length, 22)
    local length2 = MapMaterialInfoFrameIntroduceAuthorTitle:GetTextExtentWidth(titleAuthorStr)
    MapMaterialInfoFrameIntroduceAuthorTitle:SetSize(length2, 22)
  else
    getglobal("MapMaterialInfoFrameIntroduceNameTitle"):SetText(GetS(351) .. ":")
    getglobal("MapMaterialInfoFrameIntroduceAuthorTitle"):SetText(GetS(352) .. ":")
  end
end

function MapMaterialInfoFrame_OnHide()
  getglobal("MapMaterialInfoFrameMask"):Hide()
  SetMapMaterialFrameDealMsg(true)
end

function MapMaterialInfoFrameCloseBtn_OnClick()
  getglobal("MapMaterialInfoFrame"):Hide()
end

function MapMaterialInfoFrame_OnClick()
end

function MapMaterialInfoFrameMask_OnClick()
  MapMaterialInfoFrameCloseBtn_OnClick()
end

function MapMaterialFrame_GetAllMatModDescs()
  return allMatModDescs
end

function MapMaterialFrame_GetCurWorldMatModDesc()
  return curWorldMatModDesc
end

function MapMaterialFrame_SetCurWorldMatModDesc(desc)
  curWorldMatModDesc = desc
end

function MapMaterialFrame_GetOriginWorldMatModDesc()
  return originWorldMatModDesc
end

function MapMaterialFrame_SetOriginWorldMatModDesc(desc)
  originWorldMatModDesc = desc
end

function MapMaterialFrame_GetDefaultMatModDesc()
  return defaultMatModDesc
end
