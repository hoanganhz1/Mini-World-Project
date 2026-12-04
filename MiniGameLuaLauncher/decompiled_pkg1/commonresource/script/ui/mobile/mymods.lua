local Mods_Count_Max = 30
local CurMod
local CurSelectModIndex = -1

function MyModsFrameCloseBtn_OnClick()
  FrameStack.goBack()
end

function MyModsFrameHelpBtn_OnClick()
  getglobal("MyModsHelpFrameTitleName"):SetText(GetS(3918))
  getglobal("MyModsHelpFrameBoxContent"):SetText(GetS(3980), 61, 69, 70)
  getglobal("MyModsHelpFrame"):Show()
  StatisticsTools:gameEvent("OpenMyModsHelpFrame")
  if not AccountManager:getNoviceGuideState("guidemodshelp") then
    AccountManager:setNoviceGuideState("guidemodshelp", true)
    getglobal("MyModsFrameHelpBtnGuide"):Hide()
  end
  SetArchiveBoxDeals(false)
end

function MyModsFrameHelpBtnGuide_OnClick()
  AccountManager:setNoviceGuideState("guidemodshelp", true)
  getglobal("MyModsFrameHelpBtnGuide"):Hide()
end

function MyModHelpFrameClose_OnClick()
  getglobal("MyModsHelpFrame"):Hide()
  SetArchiveBoxDeals(true)
end

function SetArchiveBoxDeals(isDeal)
  getglobal("ModChosenArchiveBox"):setDealMsg(isDeal)
end

function MyModsHelpFrame_OnLoad()
  UITemplateBaseFuncMgr:registerFunc("MyModsHelpFrameCloseBtn", MyModHelpFrameClose_OnClick, "\230\143\146\228\187\182\230\138\165\229\184\174\229\138\169\233\161\181\233\157\162\229\133\179\233\151\173\230\140\137\233\146\174")
end

function ModsArchive_OnClick()
  local archindex = this:GetClientID()
  CurSelectModIndex = archindex
  getglobal("ModArchiveInfoFrame"):Show()
  local modDesc = ModMgr:getModDesc(archindex - 1)
  if modDesc then
    Log("mod uuid=" .. modDesc.uuid)
    CurMod = modDesc
    getglobal("ModArchiveInfoFrame"):Show()
    SetInfoFrame(modDesc)
  end
end

function SetInfoFrame(modDesc)
  local frameName = "ModArchiveInfoFrameIntroduce"
  getglobal(frameName .. "ModName"):SetText(modDesc.name)
  getglobal(frameName .. "Author"):SetText(modDesc.author)
  getglobal(frameName .. "ModVer"):SetText(ModEditorMgr:modVersionToStr(modDesc.packVersion))
  getglobal(frameName .. "APIVer"):SetText(GetClientInfo():clientVersionToStr(modDesc.apiVersion))
  if ModEditorMgr:checkFileExist(modDesc.rootDir .. "/icon.png") then
    getglobal(frameName .. "ModThumb"):SetTexture(modDesc.rootDir .. "/icon.png", true)
  elseif ModEditorMgr:checkFileExist(modDesc.rootDir .. "/icon.png_") then
    getglobal(frameName .. "ModThumb"):SetTexture(modDesc.rootDir .. "/icon.png_", true)
  else
    getglobal("ModArchiveInfoFrameIntroduceModThumb"):SetTexture("ui/mobile/texture2/bigtex/cjk_tydt02.png", true)
  end
  getglobal(frameName .. "HeadBtnIcon"):SetTexture("ui/roleicons/" .. modDesc.headicon .. ".png")
  local description = modDesc.description
  local len = string.len(description)
  if 290 < len then
    description = string.sub(description, 1, 190) .. "..."
  end
  getglobal(frameName .. "Desc"):SetText(description)
  local detailFrame = getglobal("ModArchiveInfoFrame")
  Log("modDesc.authorUin " .. modDesc.authorUin)
  if modDesc.authorUin == 1000 then
    getglobal("ModArchiveInfoFrameIntroduceDeleteBtn"):Hide()
  else
    getglobal("ModArchiveInfoFrameIntroduceDeleteBtn"):Show()
  end
  if getglobal("MyModsFrame"):IsShown() then
    if CurSelectModIndex % 2 == 1 then
      detailFrame:SetPoint("center", "MyModsFrame", "center", 227, 5)
    else
      detailFrame:SetPoint("center", "MyModsFrame", "center", -227, 5)
    end
  else
    detailFrame:SetPoint("center", "MyModsFrame", "center", 227, 5)
    getglobal("ModArchiveInfoFrameIntroduceDeleteBtn"):Hide()
    getglobal("ModArchiveInfoFrameIntroduceUploadBtn"):Hide()
  end
end

function ModInfoFrame_OnShow()
end

function ModInfoFrameCloseBtn_OnClick()
  getglobal("ModArchiveInfoFrame"):Hide()
end

function MyModsArchiveInfoDeleteBtn_OnClick()
  ModMgr:requestDeleteModByPath(CurMod.rootDir)
  CurMod = nil
  Log("MyModsArchiveInfoDeleteBtn_OnClick")
  getglobal("ModArchiveInfoFrame"):Hide()
  ModMgr:updateModList(true)
end

function MyModsFrame_OnHide()
  getglobal("ModArchiveInfoFrame"):Hide()
end

function CreateModBtn_OnClick()
end

function MyModsFrame_OnLoad()
  MyModsFrame_AddGameEvent()
  for i = 1, Mods_Count_Max / 2 do
    for j = 1, 2 do
      local archive = getglobal("ModArchive" .. (i - 1) * 2 + j)
      archive:SetPoint("topleft", "ModChosenArchiveBoxPlane", "topleft", (j - 1) * 626, (i - 1) * 164)
    end
  end
  getglobal("MyModsFrameTitleFrameName"):SetText(GetS(3917))
end

function MyModsFrame_AddGameEvent()
  SubscribeGameEvent(nil, GameEventType.ModListChange, function(context)
    NewEventBridgeOldEvent(GameEventType.ModListChange, context)
    arg1 = GameEventType.ModListChange
    MyModsFrame_OnEvent()
  end)
end

function MyModsFrame_OnEvent()
  if arg1 == "GE_MODLIST_CHANGE" then
    UpdateMyModsArchives()
  end
end

function MyModsFrame_OnShow()
  UpdateMyModsArchives()
  if not AccountManager:getNoviceGuideState("guidemodshelp") then
    getglobal("MyModsFrameHelpBtnGuide"):Show()
  else
    getglobal("MyModsFrameHelpBtnGuide"):Hide()
  end
end

function ModArchiveTemplateFuncBtn_OnClick()
  getglobal("ModArchiveInfoFrame"):Hide()
  local arch = this:GetParentFrame()
  if arch then
    local archindex = arch:GetClientID()
    Log("ModArchiveTemplateFuncBtn_OnClick" .. archindex)
    local moddesc = ModMgr:getModDesc(archindex - 1)
    local args = {
      editmode = 1,
      uuid = moddesc.uuid
    }
    args.isnew = true
    args.enterType = 4
    args.fromFrame = "ModArchiveInfoFrame"
    ModsLib_Open(args)
  end
end

function UpdateSingleModArchive(archui, modInfo)
  local archname = archui:GetName()
  if modInfo then
    local mapname = modInfo.name
    getglobal(archname .. "Name"):SetText(mapname)
    local author_name = modInfo.author or ""
    getglobal(archname .. "AuthorName"):SetText(author_name)
    local description = modInfo.description
    local len = string.len(description)
    if 60 < len then
      description = string.sub(description, 1, 60) .. "..."
      getglobal(archname .. "Detail"):SetSize(200, 42)
      getglobal(archname .. "DetailBkg"):Show()
    elseif getglobal(archname .. "DetailBkg"):IsShown() then
      getglobal(archname .. "DetailBkg"):Hide()
    end
    getglobal(archname .. "Detail"):SetText(description)
    if ModEditorMgr:checkFileExist(modInfo.rootDir .. "/icon.png") then
      getglobal(archname .. "Pic"):SetTexture(modInfo.rootDir .. "/icon.png", true)
    elseif ModEditorMgr:checkFileExist(modInfo.rootDir .. "/icon.png_") then
      getglobal(archname .. "Pic"):SetTexture(modInfo.rootDir .. "/icon.png_", true)
    else
      getglobal(archname .. "Pic"):SetTexture("ui/mobile/texture2/bigtex/cjk_tydt02.png", true)
    end
    Log("modInfo.authorUin " .. modInfo.authorUin .. "  /" .. AccountManager:getUin())
    if not modInfo.openedit and modInfo.authorUin ~= AccountManager:getUin() then
      getglobal(archname .. "FuncBtn"):Hide()
    else
      getglobal(archname .. "FuncBtn"):Show()
    end
    local size = string.format("%.2f", modInfo.size / 1000000)
    if modInfo.size < 999 then
      size = "0.1"
    end
    getglobal(archname .. "Size"):SetText(size .. "M")
    getglobal(archname .. "ModVersion"):SetText(ModEditorMgr:modVersionToStr(modInfo.packVersion))
    getglobal(archname .. "APIVersion"):SetText(GetClientInfo():clientVersionToStr(modInfo.apiVersion))
  end
end

function UpdateMyModsArchives()
  local currentModCount = ModMgr:getAllModCount()
  if currentModCount > Mods_Count_Max then
    currentModCount = Mods_Count_Max
  end
  local shownArchiveNum = 0
  for i = 1, Mods_Count_Max do
    local archui = getglobal("ModArchive" .. i)
    if i <= currentModCount then
      local moddesc = ModMgr:getModDesc(i - 1)
      local canshow = moddesc.uuid ~= ModMgr:getUserDefaultModUUID() and moddesc.uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.uuid ~= ModMgr:getSurvivalMapDefaultModUUID() and moddesc.modtype == 0
      if canshow then
        UpdateSingleModArchive(archui, moddesc)
        archui:Show()
        shownArchiveNum = shownArchiveNum + 1
      else
        archui:Hide()
      end
    else
      archui:Hide()
    end
  end
  local column = 0
  local row = 0
  for i = 1, Mods_Count_Max do
    local archive = getglobal("ModArchive" .. i)
    if archive:IsShown() then
      archive:SetPoint("topleft", "ModChosenArchiveBoxPlane", "topleft", column * 626, row * 164)
      if column == 0 then
        column = 1
      else
        column = 0
        row = row + 1
      end
    end
  end
  local plane = getglobal("ModChosenArchiveBoxPlane")
  local totalHeight = math.ceil(shownArchiveNum / 2) * 164
  if totalHeight < getglobal("ModChosenArchiveBox"):GetRealHeight() then
    totalHeight = getglobal("ModChosenArchiveBox"):GetRealHeight()
  end
  plane:SetSize(1248, totalHeight)
end

function ModInfoFrame_OnHide()
end
