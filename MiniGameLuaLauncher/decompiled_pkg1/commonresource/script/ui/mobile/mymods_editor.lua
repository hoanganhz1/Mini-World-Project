local IconPath = ""
local IsCreateNewMod = false
local ModEditable = true
local ModLoadOnly = false
local Max_Slot_Num = 256
Current_Page_Index = 1
t_EditorTypesId = {
  block = {
    [1] = 3961,
    [2] = 3962,
    [3] = 292,
    [4] = 3963,
    [5] = 16100,
    [6] = 3627
  },
  actor = {
    [1] = 3964,
    [2] = 3965,
    [3] = 3966,
    [5] = 16100,
    [6] = 3627
  },
  item = {
    [1] = 3755,
    [2] = 3756,
    [3] = 3757,
    [4] = 100006,
    [5] = 16100,
    [6] = 3627
  },
  craft = {
    [1] = 291,
    [2] = 4487,
    [3] = 292,
    [4] = 293
  },
  furnace = {
    [1] = 9060,
    [2] = 9061,
    [3] = 9062,
    [4] = 9063
  },
  dropitem = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  craftresult = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  craftmaterial = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  furnaceresult = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  furnacematerial = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  projectile = {
    [1] = 4543,
    [2] = 4544
  },
  bullet = {
    [1] = 4546,
    [2] = 4547
  },
  ai_block = {
    6325,
    6326,
    6327,
    8624,
    4544
  },
  ai_food = {
    4515,
    4544,
    3525,
    3526,
    3527,
    3528,
    4544
  },
  ai_actor = {3932, 4544},
  ai_container = {4685},
  ai_craft = {
    [1] = 291,
    [2] = 4487,
    [3] = 292,
    [4] = 293,
    [5] = 4544
  },
  ai_targetblock = {4687},
  ai_useitem = {4631},
  PlotIcon = {3932, 3128},
  PlotItemID = {3128, 3128},
  transfer = {
    [1] = 4800,
    [2] = 4801,
    [3] = 4802,
    [4] = 4803,
    [5] = 4544
  },
  craft_tool = {1554, 1555}
}
t_EditorTypesName = {
  block = {
    total = 1,
    color = 2,
    build = 3,
    others = 4,
    curmap = 5,
    resLib = 6
  },
  actor = {
    animal = 1,
    monster = 2,
    others = 3,
    avatar = 4,
    curmap = 5,
    resLib = 6
  },
  item = {
    tool = 1,
    weapon = 2,
    food = 3,
    equip = 4,
    curmap = 5,
    resLib = 6
  }
}
t_OriginalInfo = {}
CurEditorType = 1
local Max_OriginalBlock_Num = 603
local lastBlockPage, lastActorPage, lastItemPage, lastPlotPage, CurrentEditTexture, CurrenEditBody
local Max_CustomComponent_Num = 300
Current_Edit_Mode = 0
Current_Edit_MapOwid = nil
FrameStack = {
  stack = {
    {
      _name = "ArchiveInfoFrame"
    }
  },
  lastGoBackFrame = nil,
  fromFrame = nil,
  reset = function(baseFrameName)
    if baseFrameName then
      FrameStack.stack = {
        {_name = baseFrameName}
      }
    else
      FrameStack.stack = {}
    end
  end,
  cur = function(offset)
    offset = offset or 0
    if offset <= 0 then
      return FrameStack.stack[#FrameStack.stack + offset]
    elseif offset == 1 then
      return lastGoBackFrame
    else
      return nil
    end
  end,
  remove = function(frame)
    Log("FrameStack.remove")
    local leaveFunc = _G[frame._name .. "_OnLeave"]
    if leaveFunc then
      leaveFunc()
    elseif HasUIFrame(frame._name) then
      if frame._name == "LobbyFrame" or frame._name == "lobbyMapArchiveList" then
        HideLobby()
      else
        getglobal(frame._name):Hide()
      end
    end
    for i = #FrameStack.stack, 1, -1 do
      if FrameStack.stack[i] == frame then
        table.remove(FrameStack.stack, i)
      end
    end
  end,
  enterNewFrame = function(name, args, callback, userdata)
    local new = {
      _name = name,
      _callback = callback,
      _userdata = userdata
    }
    if args then
      for k, v in pairs(args) do
        new[k] = v
      end
    end
    FrameStack.lastGoBackFrame = nil
    local old = FrameStack.stack[#FrameStack.stack]
    Log("FrameStack.enterNewFrame new=")
    if old then
      Log("  old=" .. old._name)
      local leaveFunc = _G[old._name .. "_OnLeave"]
      if leaveFunc then
        leaveFunc()
      elseif HasUIFrame(old._name) then
        if old._name == "LobbyFrame" or old._name == "lobbyMapArchiveList" then
          HideLobby()
        else
          getglobal(old._name):Hide()
        end
      end
    end
    table.insert(FrameStack.stack, new)
    local enterFunc = _G[new._name .. "_OnEnter"]
    if enterFunc then
      enterFunc()
    elseif EnableDynamicLoadFile or HasUIFrame(new._name) then
      if args and args.isnew then
        ModsLib_Open(args)
      else
        getglobal(new._name):Show()
      end
    end
  end,
  goBack = function()
    if #FrameStack.stack >= 1 then
      local cur = FrameStack.stack[#FrameStack.stack]
      local prev = FrameStack.stack[#FrameStack.stack - 1]
      Log("FrameStack.goBack cur=")
      local leaveFunc = _G[cur._name .. "_OnLeave"]
      if leaveFunc then
        leaveFunc()
      elseif HasUIFrame(cur._name) then
        if cur._name == "LobbyFrame" or cur._name == "lobbyMapArchiveList" then
          HideLobby()
        elseif cur.isnew then
          GetInst("UIManager"):Close(cur._name)
        else
          getglobal(cur._name):Hide()
        end
      end
      FrameStack.lastGoBackFrame = cur
      table.remove(FrameStack.stack, #FrameStack.stack)
      if cur._callback then
        cur._callback(cur, cur._userdata)
      end
      if prev then
        Log("  prev=")
        local enterFunc = _G[prev._name .. "_OnEnter"]
        if enterFunc then
          enterFunc()
        elseif HasUIFrame(prev._name) then
          if prev._name == "LobbyFrame" or prev._name == "lobbyMapArchiveList" then
            ShowLobby()
          elseif prev.isnew then
            GetInst("UIManager"):Open(prev._name)
          elseif prev._name == "ArchiveInfoFrame" then
            if not GetInst("mainDataMgr"):AB_NewArchiveLobbyMain() then
              ShowMapDetailInfo()
            end
          else
            getglobal(prev._name):Show()
          end
        end
      end
    end
  end,
  findLastFrame = function(name)
    for i = #FrameStack.stack, 1, -1 do
      if FrameStack.stack[i]._name == name then
        return FrameStack.stack[i]
      end
    end
    return nil
  end,
  findLastFrameBefore = function(name, beforeWhat)
    local index
    for i = #FrameStack.stack, 1, -1 do
      if FrameStack.stack[i] == beforeWhat then
        index = i
        break
      end
    end
    if index then
      for i = index - 1, 1, -1 do
        if FrameStack.stack[i]._name == name then
          return FrameStack.stack[i]
        end
      end
    end
    return nil
  end
}
AnimMgr = {
  playing = {},
  playBlink = function(self, uiname, duration, interval)
    Log("AnimMgr playBlink")
    local data = {
      uiname = uiname,
      duration = duration,
      interval = interval,
      livingtime = 0,
      isshown = getglobal(uiname):IsShownSelf()
    }
    
    function data:update(deltatime)
      self.livingtime = self.livingtime + deltatime
      if self.livingtime < self.duration then
        local percent = math.fmod(self.livingtime, self.interval) / self.interval
        if percent < 0.5 then
          getglobal(self.uiname):Show()
        else
          getglobal(self.uiname):Hide()
        end
        return true
      else
        return false
      end
    end
    
    function data:onstop()
      if self.isshown then
        getglobal(self.uiname):Show()
      else
        getglobal(self.uiname):Hide()
      end
    end
    
    table.insert(self.playing, data)
  end,
  update = function(self, deltatime)
    local dying = {}
    for i, data in ipairs(self.playing) do
      local ret = data:update(deltatime)
      if ret == false then
        table.insert(dying, i)
      end
    end
    for j = #dying, 1, -1 do
      local index = dying[j]
      local data = self.playing[index]
      if data.onstop then
        data:onstop()
      end
      table.remove(self.playing, index)
    end
  end,
  stopAll = function(self)
    Log("AnimMgr stopAll")
    for i, data in ipairs(self.playing) do
      if data.onstop then
        data:onstop()
      end
    end
    self.playing = {}
  end,
  stopByName = function(self, uiname)
    Log("AnimMgr stopByName")
    for i, data in ipairs(self.playing) do
      if data.uiname == uiname and data.onstop then
        data:onstop()
        table.remove(self.playing, i)
      end
    end
  end
}

function MyModsEditorFrameCloseBtn_OnClick()
  local modName = getglobal("TabSettingFrameModNameEdit"):GetText()
  local modDesc = getglobal("TabSettingFrameModDescEdit"):GetText()
  if IsCreateNewMod and (modName ~= "" or modDesc ~= "") then
    MessageBox(5, GetS(3937))
    GetInst("MessageBoxFrameMgr"):SetClientString("\231\161\174\232\174\164\233\128\128\229\135\186\231\188\150\232\190\145\229\153\168")
    return
  end
  if FrameStack.cur().editmode == 1 and FrameStack.cur().haveModified == true then
    local moddesc = ModEditorMgr:getCurrentEditModDesc()
    statisticsGameEvent(511, "%lls", moddesc.uuid)
  end
  ModEditorMgr:requestSaveUserModAllocatedId()
  if CurWorld and CurWorld.isGodMode and CurWorld:isGodMode() then
    local cur = FrameStack.stack[#FrameStack.stack]
    local prev = FrameStack.stack[#FrameStack.stack - 1]
    if cur._name == "MyModsEditorFrame" and prev and (prev._name == "ArchiveInfoFrame" or prev._name == "LobbyFrame" or prev._name == "lobbyMapArchiveList") then
      MyModsEditorFrame_OnLeave()
      table.remove(FrameStack.stack, #FrameStack.stack)
      if not getglobal("MyModsEditorFrame"):IsShown() and not getglobal(prev._name):IsShown() and CurMainPlayer and not CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(true)
        if getglobal("PcGuideKeySightMode"):IsShown() then
          getglobal("PcGuideKeySightMode"):Hide()
        end
      end
    else
      FrameStack.goBack()
      if cur._name == "MyModsEditorFrame" and getglobal("MyModsEditorFrame"):IsShown() and CurMainPlayer and CurMainPlayer:isSightMode() then
        CurMainPlayer:setSightMode(false)
      end
    end
  else
    FrameStack.goBack()
  end
end

function MyModsEditorFrameShowMyModsBtn_OnClick()
  FrameStack.enterNewFrame("MyModsFrame")
end

function ModDescEdit_OnFocusLost()
  local text = ReplaceFilterString(this:GetText())
  this:SetText(text)
  if text == "" then
    getglobal("TabSettingFrameModDescTip"):Show()
  else
    getglobal("TabSettingFrameModDescTip"):Hide()
  end
end

function ModDescEdit_OnFocusGained()
  getglobal("TabSettingFrameModDescTip"):Hide()
end

function TabSettingFrame_OnLoad()
  getglobal("TabSettingFrameModDescTip"):SetText(GetS(178), 195, 178, 136)
end

function SettingEditableChecker_OnClick()
  local btnName = this:GetName()
  local tick = getglobal(this:GetName() .. "Tick")
  if tick:IsShown() then
    ModEditable = false
    tick:Hide()
  else
    ModEditable = true
    tick:Show()
  end
end

function SettingLoadOnlyOneChecker_OnClick()
  local tick = getglobal(this:GetName() .. "Tick")
  if tick:IsShown() then
    ModLoadOnly = false
    tick:Hide()
  else
    ModLoadOnly = true
    tick:Show()
  end
end

local t_ModTabNameId = {
  3929,
  3930,
  3931,
  3932,
  3933,
  1231,
  1230,
  11006
}

function ModEditorTabs_OnLoad()
  Log("----------------------------------ModEditorTabs_OnLoad------------------------------------")
end

function OnImagePicked(path)
  if CurEditorType == 1 then
    CurrentEditTexture:SetTexture(path, true)
  elseif CurEditorType == 2 then
    CurrenEditBody:setCustomDiffuseTexture(path)
  end
end

function SetCurrentEditTexture(texture)
  CurrentEditTexture = texture
end

function SetCurrentEditBody(body)
  CurrenEditBody = body
end

function CreateModSetLogoBtn_OnClick()
  CurrentEditTexture = getglobal("ModThumbFrameLogo")
  if IsCreateNewMod then
    IconPath = ModEditorMgr:requestChooseModIcon()
    Log("IconPath" .. IconPath)
    if IconPath ~= "" then
      getglobal("ModThumbFrameLogo"):SetTexture(IconPath, true)
    end
  else
    IconPath = ModEditorMgr:requestReplaceModIcon()
    if IconPath ~= "" then
      Log("IconPath " .. IconPath)
      getglobal("ModThumbFrameLogo"):SetTexture(IconPath, true)
    end
  end
end

function EditorTabTemplate_OnClick(target)
  if target then
    this = target
  end
  local tabindex = this:GetClientID()
  local btnName = this:GetName()
  local checked = getglobal(btnName .. "Checked")
  if checked:IsShown() then
    return
  end
  Log("EditorTabTemplate_OnClick:" .. btnName)
  if string.find(btnName, "ModEditorTab") then
    UpdateMyModsEditorFrame(tabindex)
  elseif string.find(btnName, "ActorEditSelectModelFrameTabs") then
    if AccountManager:getMultiPlayer() == 2 then
      ShowGameTips(GetS(3945, 3))
      return
    end
    ActorEditMgr:UpdateActorEditSelectModelFrame(tabindex, ActorEditMgr.curSelectOpetateType)
  elseif string.find(btnName, "FullyCustomModelEditorSelectModelFrameTabs") then
    if AccountManager:getMultiPlayer() == 2 then
      ShowGameTips(GetS(3945, 3))
      return
    end
    GetInst("UIManager"):GetCtrl("FullyCustomModelEditor"):UpdateSelectModelFrame(tabindex)
  elseif string.find(btnName, "FullyCustomModelImportTabs") then
    if AccountManager:getMultiPlayer() == 2 then
      ShowGameTips(GetS(3945, 3))
      return
    end
    GetInst("UIManager"):GetCtrl("FullyCustomModelImport"):UpdateFrame(tabindex)
  end
end

function UpdateMyModsEditorFrame(tabindex)
  if IsCreateNewMod and tabindex ~= 1 then
    return
  end
  for i = 1, 8 do
    if IsCreateNewMod then
      getglobal("ModEditorTab" .. i .. "Normal"):SetGray(true)
    else
      getglobal("ModEditorTab" .. i .. "Normal"):SetGray(false)
    end
    if tabindex == i then
      getglobal("ModEditorTab" .. i .. "Normal"):Hide()
      getglobal("ModEditorTab" .. i .. "Checked"):Show()
      getglobal("ModEditorTab" .. i .. "Name"):SetTextColor(255, 153, 63)
    else
      getglobal("ModEditorTab" .. i .. "Normal"):Show()
      getglobal("ModEditorTab" .. i .. "Checked"):Hide()
      getglobal("ModEditorTab" .. i .. "Name"):SetTextColor(158, 225, 231)
    end
  end
  Log("EditorTabTemplate_OnClick " .. tabindex)
  UpdateEditorSomeFrameStatus(tabindex)
end

function CreateModSetLogo_OnClick()
end

function ModEditorSaveModBtn_OnClick()
  local settingFrame = getglobal("TabSettingFrame")
  if settingFrame:IsShown() then
    local modname = getglobal("TabSettingFrameModNameEdit"):GetText()
    if modname == "" then
      modname = AccountManager:getNickName() .. GetS(4057)
    elseif CheckFilterString(modname) then
      return
    end
    local description = getglobal("TabSettingFrameModDescEdit"):GetText()
    if description == "" then
      description = GetS(178)
    end
    local roleHeadIndex = GetHeadIconIndex()
    if IsCreateNewMod then
      ModEditorMgr:requestCreateMod(modname, description, IconPath, ModEditable, ModLoadOnly, roleHeadIndex)
      IsCreateNewMod = false
      local text = getglobal(this:GetName() .. "Font")
      Log("ModEditorSaveModBtn_OnClick " .. this:GetName() .. "Font")
      getglobal("TabSettingFrameSaveModBtnFont"):SetText(GetS(3934))
      ShowGameTips(GetS(3984), 3)
      StatisticsTools:gameEvent("ModEvent", "\229\136\155\229\187\186Mod\230\136\144\229\138\159")
      MyModsEditorType = "block"
      getglobal("TabSettingFrame"):Hide()
      getglobal("BlockGalleryFrame"):Show()
      getglobal("EditorSlotBox"):Show()
      getglobal("ActorGalleryFrame"):Hide()
      for i = 1, 8 do
        getglobal("ModEditorTab" .. i .. "Normal"):SetGray(false)
        if i == 1 then
          getglobal("ModEditorTab" .. i .. "Normal"):Show()
          getglobal("ModEditorTab" .. i .. "Checked"):Hide()
        end
        if i == 3 then
          getglobal("ModEditorTab" .. i .. "Normal"):Hide()
          getglobal("ModEditorTab" .. i .. "Checked"):Show()
        end
      end
    else
      FrameStack.cur().haveModified = true
      if ModEditorMgr:requestSaveModSetting(modname, description, IconPath, ModEditable, ModLoadOnly, roleHeadIndex) then
        ShowGameTips(GetS(3940))
        MyModsEditorFrameCloseBtn_OnClick()
      end
    end
  end
end

local m_mymods_editor_leftframeInfo = {
  {
    id = 1,
    bHide = true,
    nameID = 3929
  },
  {
    id = 2,
    bHide = true,
    nameID = 3930
  },
  {
    id = 3,
    bHide = false,
    nameID = 3931
  },
  {
    id = 4,
    bHide = false,
    nameID = 3932
  },
  {
    id = 5,
    bHide = false,
    nameID = 3933
  },
  {
    id = 6,
    bHide = false,
    nameID = 1231
  },
  {
    id = 7,
    bHide = false,
    nameID = 1230
  },
  {
    id = 8,
    bHide = false,
    nameID = 11006
  }
}

function MyModsEditorFrame_OnLoad()
  this:setUpdateTime(1.0E-4)
  MyModsEditorFrame_CreateSlotUI()
  UITemplateBaseFuncMgr:registerFunc("MyModsEditorFrameCloseBtn", MyModsEditorFrameCloseBtn_OnClick, "\230\143\146\228\187\182\229\186\147\229\133\179\233\151\173\230\140\137\233\146\174")
  getglobal("MyModsEditorFrameTitleName"):SetText(GetS(3923))
  UITemplateBaseFuncMgr:registerFunc("MyModsEditorFrameHelpBtn", MyModsEditorFrameHelpBtn_OnClick, "\230\143\146\228\187\182\229\186\147\229\184\174\229\138\169\230\140\137\233\146\174")
  TemplateTabBtn_Init("ModEditorTab", m_mymods_editor_leftframeInfo, "MyModsEditorFrameEditorTabs", "topleft", 22, false)
end

function MyModsEditorFrame_CreateSlotUI()
  local planeUI = "EditorSlotBoxPlane"
  local plane = getglobal(planeUI)
  local createCount = Max_Slot_Num
  local type_name = "Button"
  local template_name = "EditorSlotTemplate"
  local parent_name = "EditorSlotBox"
  for i = 1, createCount do
    local name = "EditorSlot" .. i
    local slot = UIFrameMgr:CreateFrameByTemplate(type_name, name, template_name, parent_name)
    if slot then
      slot:Hide()
      slot:SetClientID(i - 1)
      local col = (i - 1) % 8 + 1
      local row = math.ceil(i / 8)
      slot:SetPoint("topleft", "EditorSlotBoxPlane", "topleft", (col - 1) * 130 + 17, (row - 1) * 161 + 17)
    end
  end
end

function MyModsEditorFrame_OnHide()
  AnimMgr:stopAll()
  getglobal("TabSettingFrameEditableCheckerTick"):Hide()
  getglobal("TabSettingFrameLoadOnlyOneCheckerTick"):Hide()
  getglobal("TabSettingFrameModNameEdit"):SetText("")
  getglobal("TabSettingFrameModDescEdit"):SetText("")
  getglobal("TabSettingFrameModDescTip"):Show()
  ModLoadOnly = false
  ModEditable = false
  IconPath = ""
  SetArchiveDealMsg(true)
end

function _MyModsEditorFrame_Show()
  SetAllSlotTemplateDelState("hide")
  Log("MyModsEditorFrame_OnShow")
  if FrameStack.cur().blinkOnShow then
    Log("got blinkOnShow")
    local data = FrameStack.cur().blinkOnShow
    FrameStack.cur().blinkOnShow = nil
    MyModsEditorFrame_BlinkSlotsByIds(data.blockFileNames, data.actorFileNames, data.itemFileNames, data.plotFileNames)
  end
  SetArchiveDealMsg(false)
  getglobal("EditorSlotBox"):setDealMsg(true)
end

function MyModsEditorFrame_OnShow()
  local model = UIActorBodyManager:getAvatarHeadBody()
  model:setBodyType(3)
  model:addAvatarPartModel(2, 1)
  model:addAvatarPartModel(3, 4)
  model:addAvatarPartModel(4, 6)
  _MyModsEditorFrame_Show()
  if FrameStack.cur().isMapMod then
    MyModsEditorFrameClearAvatarIconCache()
  end
  MyModsEditorType = "block"
  if ResourceCenterNewVersionSwitch then
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
  end
end

function MyModsEditorFrame_ToShow()
  _MyModsEditorFrame_Show()
end

function MyModsEditorFrame_OnEnter()
  Log("MyModsEditorFrame_OnEnter")
  local args = FrameStack.cur()
  local uuid = args.uuid
  local mod, moddesc
  if args.isMapMod then
    mod = ModMgr:getMapModByUUID(uuid)
    moddesc = ModMgr:getMapModDescByUUID(uuid)
  else
    mod = ModMgr:findModFromLibrary(uuid)
    moddesc = ModMgr:getModDescByUUID(uuid)
  end
  if mod and moddesc then
    ModEditorMgr:requestEditMod(moddesc, mod)
    getglobal("MyModsEditorFrame"):Show()
    _OpenEditorToEditMod(moddesc)
  else
    if FrameStack.fromFrame then
      getglobal(FrameStack.fromFrame):Show()
    end
    ShowGameTips(GetS(3248), 3)
    return false
  end
end

function MyModsEditorFrame_OnLeave()
  Log("MyModsEditorFrame_OnLeave")
  if getglobal("MyModsEditorFrame", true) then
    getglobal("MyModsEditorFrame"):Hide()
  end
  ModEditorMgr:onleaveEditCurrentMod()
end

function MyModsEditorFrame_OnUpdate()
end

function OpenEditorToCreateNewMod()
  Log("OpenEditorToCreateNewMod")
  getglobal("TabSettingFrameSaveModBtnFont"):SetText(GetS(3935))
  getglobal("ModThumbFrameLogo"):SetTexture("ui/mobile/texture2/bigtex/cjk_tydt02.png", true)
  local nickName = AccountManager:getNickName()
  local modNameEdit = getglobal("TabSettingFrameModNameEdit")
  local modDescEdit = getglobal("TabSettingFrameModDescEdit")
  modNameEdit:SetDefaultText(nickName .. GetS(4057))
  IsCreateNewMod = true
  for i = 2, 8 do
    getglobal("ModEditorTab" .. i .. "Normal"):SetGray(true)
  end
  UpdateMyModsEditorFrame(1)
end

function _OpenEditorToEditMod(moddesc)
  IsCreateNewMod = false
  getglobal("TabSettingFrameSaveModBtnFont"):SetText(GetS(3934))
  local args = FrameStack.cur()
  if args.tabindex then
    Log("_OpenEditorToEditMod args.tabindex:" .. args.tabindex)
  end
  Current_Edit_Mode = args.editmode
  Current_Edit_MapOwid = args.owid
  args.componentCount = 0
  args.modCount = 0
  args.haveModified = false
  args.CustomComponentCount = 0
  ModEditable = moddesc.openedit
  ModLoadOnly = moddesc.standalone
  if moddesc.openedit then
    getglobal("TabSettingFrameEditableCheckerTick"):Show()
  else
    getglobal("TabSettingFrameEditableCheckerTick"):Hide()
  end
  if moddesc.standalone then
    getglobal("TabSettingFrameLoadOnlyOneCheckerTick"):Show()
  else
    getglobal("TabSettingFrameLoadOnlyOneCheckerTick"):Hide()
  end
  lastBlockPage = nil
  lastActorPage = nil
  lastItemPage = nil
  lastPlotPage = nil
  getglobal("TabSettingFrameModNameEdit"):SetText(moddesc.name)
  getglobal("TabSettingFrameModDescEdit"):SetText(moddesc.description)
  local text = ReplaceFilterString(getglobal("TabSettingFrameModDescEdit"):GetText())
  if text == "" then
    getglobal("TabSettingFrameModDescTip"):Show()
  else
    getglobal("TabSettingFrameModDescTip"):Hide()
  end
  if ModEditorMgr:checkFileExist(moddesc.rootDir .. "/icon.png") then
    getglobal("ModThumbFrameLogo"):SetTexture(moddesc.rootDir .. "/icon.png", true)
  else
    getglobal("ModThumbFrameLogo"):SetTexture("ui/mobile/texture2/bigtex/cjk_tydt02.png", true)
  end
  for i = 2, 8 do
    getglobal("ModEditorTab" .. i .. "Normal"):SetGray(false)
  end
  LeaveSelMode()
  local frameTitleText = ""
  local isMapMod = false
  local newBtnMode = 1
  local delBtnMode = 1
  getglobal("MyModsEditorFrameShowMyModsBtn"):Hide()
  getglobal("MyModsEditorFrameSelectMapModsBtn"):Hide()
  getglobal("MyModsEditorFrameAddComponentBtn"):Hide()
  getglobal("MyModsEditorFrameConfirmAddBtn"):Hide()
  getglobal("MyModsEditorFrameMapModStateFrame"):Hide()
  getglobal("MyModsEditorFrameConfirmMapModsBtn"):Hide()
  getglobal("MyModsEditorFrameStartGameBtn"):Hide()
  getglobal("MyModsEditorFrameAddComponentTip"):Hide()
  if Current_Edit_Mode == 1 then
    frameTitleText = GetS(4063)
  elseif Current_Edit_Mode == 2 then
    frameTitleText = GetS(4064)
    getglobal("MyModsEditorFrameShowMyModsBtn"):Show()
  elseif Current_Edit_Mode == 3 then
    isMapMod = true
    frameTitleText = GetS(4065)
    getglobal("MyModsEditorFrameSelectMapModsBtn"):Show()
    getglobal("MyModsEditorFrameMapModStateFrame"):Show()
    getglobal("MyModsEditorFrameConfirmMapModsBtn"):Show()
    newBtnMode = 0
  elseif Current_Edit_Mode == 4 then
    isMapMod = true
    frameTitleText = GetS(4066)
    getglobal("MyModsEditorFrameSelectMapModsBtn"):Show()
    getglobal("MyModsEditorFrameMapModStateFrame"):Show()
    getglobal("MyModsEditorFrameStartGameBtn"):Show()
    newBtnMode = 0
  elseif Current_Edit_Mode == 5 then
    frameTitleText = GetS(4067)
    getglobal("MyModsEditorFrameConfirmAddBtn"):Show()
    getglobal("MyModsEditorFrameAddComponentTip"):Show()
    newBtnMode = 2
    delBtnMode = 0
    EnterSelMode("sel", args.seldata)
  end
  getglobal("BlockGalleryFrameNewBlockBtn"):Hide()
  getglobal("ActorGalleryFrameNewBlockBtn"):Hide()
  getglobal("ItemGalleryFrameNewBlockBtn"):Hide()
  if delBtnMode == 0 then
    getglobal("MyModsEditorFrameDelBtn"):Hide()
  else
    getglobal("MyModsEditorFrameDelBtn"):Show()
  end
  getglobal("MyModsEditorFrameCancelDelBtn"):Hide()
  getglobal("MyModsEditorFrameConfirmDelBtn"):Hide()
  if isMapMod then
  else
  end
  getglobal("MyModsEditorFrameTitleName"):SetText(frameTitleText)
  local isinternal = moddesc.uuid == ModMgr:getUserDefaultModUUID() or moddesc.uuid == ModMgr:getMapDefaultModUUID()
  if not isinternal then
    getglobal("ModEditorTab1"):Show()
  else
    getglobal("ModEditorTab1"):Hide()
  end
  if args.tabindex then
    UpdateMyModsEditorFrame(args.tabindex)
  elseif not isinternal then
    UpdateMyModsEditorFrame(1)
  else
    UpdateMyModsEditorFrame(3)
  end
  TemplateTabBtn_UpdateLayout("ModEditorTab", m_mymods_editor_leftframeInfo, "MyModsEditorFrameEditorTabs", "topleft", 22)
end

function MyModsEditorFrame_BlinkSlotsByIds(blockFileNames, actorFileNames, itemFileNames, plotFileNames)
  Log("MyModsEditorFrame_BlinkSlotsByIds:")
  local duration = 0.3
  local interval = 0.15
  if FrameStack.cur().tabindex == 3 and blockFileNames then
    local totalEntries = ModEditorMgr:getCustomBlockCount()
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      local defindex = slot:GetClientID()
      if slot:IsShown() and totalEntries > defindex then
        local def = ModEditorMgr:getBlockDef(defindex)
        if def and blockFileNames[def.EnglishName] then
          AnimMgr:playBlink(slot:GetName() .. "Icon", duration, interval)
        end
      end
    end
  elseif FrameStack.cur().tabindex == 4 and actorFileNames then
    local totalEntries = ModEditorMgr:getCustomMonsterCount()
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      local defindex = slot:GetClientID()
      if slot:IsShown() and totalEntries > defindex then
        local def = ModEditorMgr:getMonsterDef(defindex)
        if def and actorFileNames[def.EnglishName] then
          AnimMgr:playBlink(slot:GetName() .. "Icon", duration, interval)
        end
      end
    end
  elseif FrameStack.cur().tabindex == 5 and itemFileNames then
    local totalEntries = ModEditorMgr:getCustomItemCount()
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      local defindex = slot:GetClientID()
      if slot:IsShown() and totalEntries > defindex then
        local def = ModEditorMgr:getItemDef(defindex)
        if def and itemFileNames[def.EnglishName] then
          AnimMgr:playBlink(slot:GetName() .. "Icon", duration, interval)
        end
      end
    end
  elseif FrameStack.cur().tabindex == 8 and plotFileNames then
    Log("blinkplot:")
    local totalEntries = ModEditorMgr:getCustomNpcPlotCount()
    Log("totalEntries = " .. totalEntries)
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      local defindex = slot:GetClientID()
      if slot:IsShown() and totalEntries > defindex then
        Log("defindex = " .. defindex)
        local def = ModEditorMgr:getNpcPlotDef(defindex)
        if def and plotFileNames[def.EnglishName] then
          AnimMgr:playBlink(slot:GetName() .. "Icon", duration, interval)
        end
      end
    end
  end
end

function UpdateMapModStateFrame()
  local diff = ModEditorMgr:getCustomBlockCount() > 0 and ModEditorMgr:getCustomBlockCount() or 0
  FrameStack.cur().componentCount = ModEditorMgr:getCustomBlockCount() + ModEditorMgr:getCustomMonsterCount() + ModEditorMgr:getCustomItemCount() + ModEditorMgr:getCustomCraftingCount() + ModEditorMgr:getCustomFurnaceCount() + ModEditorMgr:getCustomNpcPlotCount()
  local modCount = 0
  for i = 1, #MapLoadedMods do
    local uuid = MapLoadedMods[i]
    local moddesc = ModMgr:getModDescByUUID(uuid)
    if moddesc and uuid ~= ModMgr:getUserDefaultModUUID() and uuid ~= ModMgr:getMapDefaultModUUID() and moddesc.modtype == 0 then
      modCount = modCount + 1
    end
  end
  FrameStack.cur().modCount = clamp(modCount, 0, nil)
  local totalActorCount = ModEditorMgr:getCustomMonsterCount()
  local totalBlockCount = ModEditorMgr:getCustomBlockCount()
  local totalItemCount = ModEditorMgr:getCustomItemCount()
  local CustomActorCount, CustomBlockCount, CustomItemCount = 0, 0, 0
  for page = 1, GetActorPageCount() do
    for i = 1, Max_Slot_Num do
      local startIndex = Max_Slot_Num * (page - 1)
      if totalActorCount >= startIndex + i then
        local actorDef = ModEditorMgr:getMonsterDef(startIndex + i - 1)
        if 0 < actorDef.CopyID then
          CustomActorCount = CustomActorCount + 1
        end
      end
    end
  end
  for page = 1, GetBlockPageCount() do
    for i = 1, Max_Slot_Num do
      local startIndex = Max_Slot_Num * (page - 1)
      if totalBlockCount >= startIndex + i then
        local blockDef = ModEditorMgr:getBlockDef(startIndex + i - 1)
        if 0 < blockDef.CopyID then
          CustomBlockCount = CustomBlockCount + 1
        end
      end
    end
  end
  local t_Item = {}
  for i = 1, totalItemCount do
    local def = ModEditorMgr:getItemDef(i - 1)
    if def and def.Type ~= ITEM_TYPE_BLOCK then
      table.insert(t_Item, def)
    end
  end
  totalItemCount = #t_Item
  for page = 1, GetItemPageCount() do
    for i = 1, Max_Slot_Num do
      local startIndex = Max_Slot_Num * (page - 1)
      if totalItemCount >= startIndex + i then
        local itemDef = t_Item[startIndex + i]
        if 0 < itemDef.CopyID then
          CustomItemCount = CustomItemCount + 1
        end
      end
    end
  end
  Log("01" .. tostring(CustomActorCount) .. "02" .. tostring(CustomBlockCount) .. "03" .. tostring(CustomItemCount))
  FrameStack.cur().CustomComponentCount = CustomItemCount + CustomBlockCount + CustomActorCount
  local text = GetS(4096, tostring(FrameStack.cur().componentCount), tostring(FrameStack.cur().modCount))
  getglobal("MyModsEditorFrameMapModStateFrameLine1"):SetText(text)
end

function MyModsEditorFrameSelectMapModsBtn_OnClick()
  FrameStack.enterNewFrame("ChooseModsFrame", {mode = Current_Edit_Mode}, MyModsEditorFrame_OnMapModsSelected)
end

function updateMapModCount(owid)
  if ModMgr:getMapModCount() ~= 0 and not ClientCurGame:isInGame() then
    ModMgr:unLoadCurMods(owid)
    if not ModEditorMgr:ensureMapHasDefualtMod(owid) or ModMgr:loadWorldMods(owid) then
    end
  end
end

function MyModsEditorFrame_OnMapModsSelected(leavingframe, userdata)
  Log("MyModsEditorFrame_OnMapModsSelected owid=" .. tostring(Current_Edit_MapOwid))
  if Current_Edit_Mode == 3 then
  elseif Current_Edit_Mode == 4 and Current_Edit_MapOwid then
    updateMapModCount(Current_Edit_MapOwid)
    local selectedModUuids = leavingframe.selectedModUuids
    for i = 1, ModMgr:getMapModCount() do
      local alreadyDeldte = true
      local deletemoddesc = ModMgr:getMapModDescByIndex(i - 1)
      for j = 1, #selectedModUuids do
        if deletemoddesc.uuid == selectedModUuids[j] then
          alreadyDeldte = false
          break
        end
      end
      if alreadyDeldte then
        ModMgr:requestDeleteModByPath(deletemoddesc.rootDir)
      end
    end
    for i = 1, #selectedModUuids do
      local uuid = selectedModUuids[i]
      local moddesc_inlib = ModMgr:getModDescByUUID(uuid)
      Log(" for " .. uuid)
      local alreadyAdded = false
      for j = 1, ModMgr:getMapModCount() do
        local moddesc = ModMgr:getMapModDescByIndex(j - 1)
        if moddesc.uuid == uuid then
          alreadyAdded = true
          break
        end
      end
      if not alreadyAdded then
        Log(" adding...")
        ModMgr:copyModFromLibraryToWorld(uuid, Current_Edit_MapOwid)
      end
    end
    for i, uuid in ipairs(selectedModUuids) do
    end
  end
end

function MyModsEditorFrameAddComponentBtn_OnClick()
  Log("MyModsEditorFrameAddComponentBtn_OnClick MyModsEditorType:" .. MyModsEditorType)
  local curmoduuid = ModEditorMgr:getCurrentEditModUuid()
  local seldata = {
    selectedBlockFileNames = {},
    selectedActorFileNames = {},
    selectedItemFileNames = {},
    selectedCraftFileNames = {},
    selectedFurnaceFileNames = {},
    disabledBlockFileNames = {},
    disabledActorFileNames = {},
    disabledItemFileNames = {},
    disabledCraftFileNames = {},
    disabledFurnaceFileNames = {},
    disabledPlotFileNames = {},
    selectedPlotFileNames = {},
    disabledTaskFileNames = {},
    selectedTaskFileNames = {},
    disabledStoreFileNames = {},
    selectedStoreFileNames = {}
  }
  for i = 1, ModEditorMgr:getCustomBlockCount() do
    local def = ModEditorMgr:getBlockDef(i - 1)
    seldata.disabledBlockFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomMonsterCount() do
    local def = ModEditorMgr:getMonsterDef(i - 1)
    seldata.disabledActorFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomItemCount() do
    local def = ModEditorMgr:getItemDef(i - 1)
    seldata.disabledItemFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomCraftingCount() do
    local def = ModEditorMgr:getCraftingDef(i - 1)
    seldata.disabledCraftFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomFurnaceCount() do
    local def = ModEditorMgr:getFurnaceDef(i - 1)
    seldata.disabledFurnaceFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomNpcPlotCount() do
    local def = ModEditorMgr:getNpcPlotDef(i - 1)
    seldata.disabledPlotFileNames[def.EnglishName] = def.ID
  end
  for i = 1, ModEditorMgr:getCustomNpcShopCount() do
    local def = ModEditorMgr:getNpcShopDef(i - 1)
    seldata.disabledStoreFileNames[def.EnglishName] = def.ID
  end
  Log("seldata.disabledPlotFileNames:")
  local tabindexMapping = {
    setting = 1,
    block = 3,
    actor = 4,
    item = 5,
    craft = 6,
    furnace = 7,
    plot = 8
  }
  local args = {
    editmode = 5,
    uuid = ModMgr:getUserDefaultModUUID(),
    isMapMod = false,
    tabindex = tabindexMapping[MyModsEditorType],
    seldata = seldata
  }
  FrameStack.enterNewFrame("MyModsEditorFrame", args)
end

function MyModsEditorFrameClearAvatarIconCache()
  for i = 1, Current_Page_Index do
    for j = 1, Max_Slot_Num do
      local index = j + (i - 1) * Max_Slot_Num
      local saveId = "a" .. index
      UIActorBodyManager:releaseAvatarIconBySaveId(saveId)
    end
  end
end

function MyModsEditorFrameConfirmAddBtn_OnClick()
  Log("ConfirmAdd")
  local seldata = FrameStack.cur().CurrentSel
  LeaveSelMode()
  local lastEditorInfo = FrameStack.findLastFrameBefore("MyModsEditorFrame", FrameStack.cur())
  if lastEditorInfo then
    local srcmod = ModEditorMgr:getCurrentEditMod()
    local srcmoddesc = ModEditorMgr:getCurrentEditModDesc()
    Log("srcmoduuid = " .. srcmoddesc.uuid)
    local uuid = lastEditorInfo.uuid
    local dstmoddesc
    if lastEditorInfo.isMapMod then
      dstmoddesc = ModMgr:getMapModDescByUUID(uuid)
      Log("dstmoduuid = " .. dstmoddesc.uuid .. " (map mod)")
    else
      dstmoddesc = ModMgr:getModDescByUUID(uuid)
      Log("dstmoduuid = " .. dstmoddesc.uuid)
    end
    local selBlocks = 0
    local selActors = 0
    local selItems = 0
    local selCrafts = 0
    local selFurnaces = 0
    for fileName, t in pairs(seldata.selectedBlockFileNames) do
      selBlocks = selBlocks + 1
      ModEditorMgr:copyBlock(fileName, srcmoddesc, srcmod, dstmoddesc)
      if t.modelfilename and lastEditorInfo.owid then
        if t.modeltype and t.modeltype == FULLY_BLOCK_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        elseif t.modeltype and t.modeltype == IMPORT_BLOCK_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        end
      end
    end
    MyModsEditorFrameClearAvatarIconCache()
    for fileName, t in pairs(seldata.selectedActorFileNames) do
      selActors = selActors + 1
      ModEditorMgr:copyActor(fileName, srcmoddesc, srcmod, dstmoddesc)
      if t.modelfilename and lastEditorInfo.owid then
        if t.modeltype and t.modeltype == MONSTER_FULLY_CUSTOM_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        elseif t.modeltype and t.modeltype == MONSTER_IMPORT_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename, true)
        end
      end
    end
    for fileName, t in pairs(seldata.selectedItemFileNames) do
      selItems = selItems + 1
      ModEditorMgr:copyItem(fileName, srcmoddesc, srcmod, dstmoddesc)
      local PhysxMatID
      if 0 < t.id then
        local PhysicsActorDef = PhysicsActorCsv:get(t.id)
        if PhysicsActorDef then
          PhysxMatID = PhysicsActorDef.MaterialID
          ModEditorMgr:copyPhyMaterial(PhysxMatID, srcmoddesc, srcmod, dstmoddesc)
        end
      end
      if t.modelfilename and lastEditorInfo.owid then
        if t.modeltype and t.modeltype == FULLY_ITEM_MODEL then
          FullyCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        elseif t.modeltype and t.modeltype == IMPORT_ITEM_MODEL then
          ImportCustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        else
          CustomModelMgr:copyModelFileByMod(lastEditorInfo.owid, t.modelfilename)
        end
      end
    end
    for fileName, _ in pairs(seldata.selectedCraftFileNames) do
      selCrafts = selCrafts + 1
      ModEditorMgr:copyCrafting(fileName, srcmoddesc, srcmod, dstmoddesc)
    end
    for fileName, _ in pairs(seldata.selectedFurnaceFileNames) do
      selFurnaces = selFurnaces + 1
      ModEditorMgr:copyFurnace(fileName, srcmoddesc, srcmod, dstmoddesc)
    end
    local selPlots = 0
    Log("copyPlot:")
    for fileName, _ in pairs(seldata.selectedPlotFileNames) do
      Log("fileName = " .. fileName)
      selPlots = selPlots + 1
      ModEditorMgr:copyPlot(fileName, srcmoddesc, srcmod, dstmoddesc)
    end
    for fileName, _ in pairs(seldata.selectedTaskFileNames) do
      ModEditorMgr:copyTask(fileName, srcmoddesc, srcmod, dstmoddesc)
    end
    for fileName, _ in pairs(seldata.selectedStoreFileNames) do
      ModEditorMgr:copyShop(fileName, srcmoddesc, srcmod, dstmoddesc)
    end
    Log("ConfirmAdd succeed")
    print("MyModsEditorFrameConfirmAddBtn_OnClick", selBlocks, selActors, selItems)
    ShowGameTips(GetS(4079), 3)
    local editmode = lastEditorInfo.editmode
    lastEditorInfo.tabindex = FrameStack.cur().tabindex
    lastEditorInfo.blinkOnShow = {
      blockFileNames = seldata.selectedBlockFileNames,
      actorFileNames = seldata.selectedActorFileNames,
      itemFileNames = seldata.selectedItemFileNames,
      craftFileNames = seldata.selectedCraftFileNames,
      furnaceFileNames = seldata.selectedFurnaceFileNames
    }
    lastEditorInfo.haveModified = true
  else
    Log("error lastEditorInfo not found")
  end
  FrameStack.goBack()
end

function MyModsEditorFrameConfirmMapModsBtn_OnClick()
  if FrameStack.cur().CustomComponentCount > Max_CustomComponent_Num then
    ShowGameTips(GetS(6584))
    Log("CustomComponentCount out of limit:" .. tostring(FrameStack.cur().CustomComponentCount))
    return
  end
  FrameStack.goBack()
end

function MyModsEditorFrameStartGameBtn_OnClick()
  if FrameStack.cur().CustomComponentCount > Max_CustomComponent_Num then
    ShowGameTips(GetS(6584))
    Log("CustomComponentCount out of limit:" .. tostring(FrameStack.cur().CustomComponentCount))
    return
  end
  if ClientCurGame:isInGame() then
    MyModsEditorFrameCloseBtn_OnClick()
    EnterMainMenuInfo.ReLoadGame = {}
    EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
    HideUI2GoMainMenu()
    GetClientGameManagerPtr():gotoGame("MainMenuStage")
    return
  end
  local owid = FrameStack.cur().owid
  print("MyModsEditorFrameStartGameBtn_OnClick", FrameStack.cur())
  local mapIsBreakLaw = BreakLawMapControl:VerifyMapID(owid)
  if mapIsBreakLaw == 1 then
    ShowGameTips(GetS(3632), 3)
    return
  elseif mapIsBreakLaw == 2 then
    ShowGameTips(GetS(10561), 3)
    return
  end
  FrameStack.goBack()
  Log("Enter game: owid = " .. tostring(owid))
  RequestEnterWorld(owid, false, function(succeed)
    if succeed then
      HideLobby()
      ShowLoadingFrame()
    end
  end)
end

function MyModsEditorFrameHelpBtn_OnClick()
  local helpText = ""
  if Current_Edit_Mode == 1 then
    helpText = GetS(4068)
  elseif Current_Edit_Mode == 2 then
    helpText = GetS(4069)
  elseif Current_Edit_Mode == 3 then
    helpText = GetS(4070)
  elseif Current_Edit_Mode == 4 then
    helpText = GetS(4071)
  elseif Current_Edit_Mode == 5 then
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

function MyModsEditorFrameHelpBtnGuide_OnClick()
  AccountManager:setNoviceGuideState("guideeditorhelp", true)
end

function SetModBoxsDeals(isDeal)
  if GetInst("SingleEditorFrameManager"):IsShown() then
  elseif getglobal("EditorSlotBox") then
    getglobal("EditorSlotBox"):setDealMsg(isDeal)
  end
end

function UpdateEditorTypeByPkg(tabIndex)
  if tabIndex == 2 then
    MyModsEditorType = "block"
  elseif tabIndex == 3 then
    MyModsEditorType = "actor"
  elseif tabIndex == 4 then
    MyModsEditorType = "item"
  elseif tabIndex == 5 then
    MyModsEditorType = "craft"
  elseif tabIndex == 6 then
    MyModsEditorType = "furnace"
  elseif tabIndex == 7 then
    MyModsEditorType = "plot"
  end
end

function UpdateEditorSomeFrameStatus(tabindex)
  Log("UpdateEditorSomeFrameStatus " .. tabindex)
  if FrameStack and FrameStack.cur and FrameStack.cur() and FrameStack.cur().tabindex ~= tabindex then
    AnimMgr:stopAll()
    FrameStack.cur().tabindex = tabindex
  end
  if tabindex == 1 then
    MyModsEditorType = "setting"
    getglobal("EditorSlotBox"):Hide()
    getglobal("MyModsEditorFrameBkgTips"):Hide()
  elseif tabindex == 3 then
    MyModsEditorType = "block"
    getglobal("EditorSlotBox"):Show()
  elseif tabindex == 4 then
    MyModsEditorType = "actor"
    getglobal("EditorSlotBox"):Show()
  elseif tabindex == 5 then
    MyModsEditorType = "item"
    getglobal("EditorSlotBox"):Show()
  elseif tabindex == 6 then
    MyModsEditorType = "craft"
    getglobal("EditorSlotBox"):Show()
  elseif tabindex == 7 then
    MyModsEditorType = "furnace"
    getglobal("EditorSlotBox"):Show()
  elseif tabindex == 8 then
    MyModsEditorType = "plot"
    getglobal("EditorSlotBox"):Show()
  end
  local t_FrameName = {
    "TabSettingFrame",
    "",
    "BlockGalleryFrame",
    "ActorGalleryFrame",
    "ItemGalleryFrame",
    "CraftGalleryFrame",
    "FurnaceGalleryFrame",
    "PlotEditFrame"
  }
  for i = 1, #t_FrameName do
    if HasUIFrame(t_FrameName[i]) then
      if i == tabindex then
        print("UpdateEditorSomeFrameStatus ", t_FrameName[i])
        getglobal(t_FrameName[i]):Show()
      else
        getglobal(t_FrameName[i]):Hide()
      end
    end
  end
end

function Interact_SetModEditorType()
  MyModsEditorType = "plot"
end

function SetMyModsEditorType(sType)
  MyModsEditorType = sType
end

function EnterSelMode(mode, seldata)
  FrameStack.cur().CurrentSelMode = mode
  seldata = seldata or {}
  seldata.selectedBlockFileNames = seldata.selectedBlockFileNames or {}
  seldata.selectedActorFileNames = seldata.selectedActorFileNames or {}
  seldata.selectedItemFileNames = seldata.selectedItemFileNames or {}
  seldata.selectedCraftFileNames = seldata.selectedCraftFileNames or {}
  seldata.selectedFurnaceFileNames = seldata.selectedFurnaceFileNames or {}
  seldata.disabledBlockFileNames = seldata.disabledBlockFileNames or {}
  seldata.disabledActorFileNames = seldata.disabledActorFileNames or {}
  seldata.disabledItemFileNames = seldata.disabledItemFileNames or {}
  seldata.disabledCraftFileNames = seldata.disabledCraftFileNames or {}
  seldata.disabledFurnaceFileNames = seldata.disabledFurnaceFileNames or {}
  seldata.disabledPlotFileNames = seldata.disabledPlotFileNames or {}
  seldata.selectedPlotFileNames = seldata.selectedPlotFileNames or {}
  seldata.disabledTaskFileNames = seldata.disabledTaskFileNames or {}
  seldata.selectedTaskFileNames = seldata.selectedTaskFileNames or {}
  seldata.disabledStoreFileNames = seldata.disabledStoreFileNames or {}
  seldata.selectedStoreFileNames = seldata.selectedStoreFileNames or {}
  FrameStack.cur().CurrentSel = seldata
end

function LeaveSelMode()
  FrameStack.cur().CurrentSelMode = nil
  FrameStack.cur().CurrentSel = {
    selectedBlockFileNames = {},
    selectedActorFileNames = {},
    selectedItemFileNames = {},
    selectedCraftFileNames = {},
    selectedFurnaceFileNames = {},
    disabledBlockFileNames = {},
    disabledActorFileNames = {},
    disabledItemFileNames = {},
    disabledCraftFileNames = {},
    disabledFurnaceFileNames = {},
    selectedPlotFileNames = {},
    disabledPlotFileNames = {},
    selectedTaskFileNames = {},
    disabledTaskFileNames = {},
    disabledStoreFileNames = {},
    selectedStoreFileNames = {}
  }
end

function UpdateSlotSelBtn(slotname, fileName, selectedFileNames, disabledFileNames)
  Log("UpdateSlotSelBtn:")
  Log("fileName = " .. fileName)
  if FrameStack.cur().CurrentSelMode ~= nil then
    local slotbtn = getglobal(slotname .. "SelBtn")
    local normal = getglobal(slotname .. "SelBtnNormal")
    local pushed = getglobal(slotname .. "SelBtnPushedBG")
    normal:SetGray(false)
    pushed:SetGray(false)
    if disabledFileNames and disabledFileNames[fileName] then
      slotbtn:Show()
      slotbtn:Disable()
      normal:SetTexUV("btn_circle_yellow_tick")
      pushed:SetTexUV("btn_circle_yellow_tick")
      normal:SetGray(true)
      pushed:SetGray(true)
    elseif selectedFileNames and selectedFileNames[fileName] then
      slotbtn:Show()
      slotbtn:Enable()
      normal:SetTexUV("btn_circle_yellow_tick")
      pushed:SetTexUV("btn_circle_yellow_tick")
    else
      slotbtn:Show()
      slotbtn:Enable()
      normal:SetTexUV("btn_circle_yellow")
      pushed:SetTexUV("btn_circle_yellow")
    end
  else
    getglobal(slotname .. "SelBtn"):Hide()
  end
end

function UpdateBlockSlot(slot, blockdef)
  local slotname = slot:GetName()
  if blockdef then
    if blockdef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    local def = BlockDefCsv:get(blockdef.ID, false)
    local def_item = ModEditorMgr:getBlockItemDefById(blockdef.ID)
    local name, id
    if def_item then
      name = def_item.Name
      id = def_item.ID
    elseif def then
      name = def.Name
      id = def.ID
    end
    if id then
      getglobal(slotname .. "Name"):SetText(name)
      SetItemIcon(getglobal(slotname .. "Icon"), id)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, blockdef.EnglishName, FrameStack.cur().CurrentSel.selectedBlockFileNames, FrameStack.cur().CurrentSel.disabledBlockFileNames)
  end
end

function UpdateActorSlot(slot, actorDef)
  local slotname = slot:GetName()
  if actorDef then
    getglobal(slotname .. "Name"):SetText(actorDef.Name)
    local icon = getglobal(slotname .. "Icon")
    if tonumber(actorDef.ModelType) == 3 then
      local model = string.sub(actorDef.Model, 2, string.len(actorDef.Model))
      local args = FrameStack.cur()
      if args.isMapMod then
        AvatarSetIconByID(actorDef, icon)
      else
        AvatarSetIconByIDEx(model, icon)
      end
    elseif tonumber(actorDef.ModelType) == MONSTER_CUSTOM_MODEL then
      SetModelIcon(icon, actorDef.Model, ACTOR_MODEL)
    elseif tonumber(actorDef.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
      SetModelIcon(icon, actorDef.Model, FULLY_ACTOR_MODEL)
    elseif tonumber(actorDef.ModelType) == MONSTER_IMPORT_MODEL then
      SetModelIcon(icon, actorDef.Model, IMPORT_ACTOR_MODEL)
    else
      SetActorIcon(icon, actorDef.ID)
    end
    if actorDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    UpdateSlotSelBtn(slotname, actorDef.EnglishName, FrameStack.cur().CurrentSel.selectedActorFileNames, FrameStack.cur().CurrentSel.disabledActorFileNames)
  end
end

function UpdateItemSlot(slot, itemDef)
  local slotname = slot:GetName()
  if itemDef then
    getglobal(slotname .. "Name"):SetText(itemDef.Name)
    if itemDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    if itemDef then
      SetItemIcon(getglobal(slotname .. "Icon"), itemDef.ID)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, itemDef.EnglishName, FrameStack.cur().CurrentSel.selectedItemFileNames, FrameStack.cur().CurrentSel.disabledItemFileNames)
  end
end

function UpdateCraftSlot(slot, craftDef)
  local slotname = slot:GetName()
  if craftDef then
    local itemDef = ModEditorMgr:getItemDefById(craftDef.ResultID)
    itemDef = itemDef or ItemDefCsv:get(craftDef.ResultID)
    if itemDef then
      getglobal(slotname .. "Name"):SetText(itemDef.Name)
    end
    if craftDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    if itemDef then
      SetItemIcon(getglobal(slotname .. "Icon"), itemDef.ID)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, craftDef.EnglishName, FrameStack.cur().CurrentSel.selectedCraftFileNames, FrameStack.cur().CurrentSel.disabledCraftFileNames)
  end
end

function UpdatePlotSlot(slot, plotDef)
  Log("UpdatePlotSlot:")
  local slotname = slot:GetName()
  if plotDef then
    if plotDef then
      getglobal(slotname .. "Name"):SetText(plotDef.Name)
    end
    if plotDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    if plotDef then
      NpcPlot_SetPlotIcon(getglobal(slotname .. "Icon"), plotDef.Icon)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, plotDef.EnglishName, FrameStack.cur().CurrentSel.selectedPlotFileNames, FrameStack.cur().CurrentSel.disabledPlotFileNames)
  end
end

function UpdateFurnaceSlot(slot, furnaceDef)
  local slotname = slot:GetName()
  if furnaceDef then
    local itemDef = ModEditorMgr:getItemDefById(furnaceDef.MaterialID)
    itemDef = itemDef or ItemDefCsv:get(furnaceDef.MaterialID)
    if itemDef then
      getglobal(slotname .. "Name"):SetText(itemDef.Name)
    end
    if furnaceDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    if itemDef then
      SetItemIcon(getglobal(slotname .. "Icon"), itemDef.ID)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, furnaceDef.EnglishName, FrameStack.cur().CurrentSel.selectedFurnaceFileNames, FrameStack.cur().CurrentSel.disabledFurnaceFileNames)
  end
end

function UpdateNPCPlotSlot(slot, plotDef)
  Log("UpdateNPCPlotSlot:")
  local slotname = slot:GetName()
  if plotDef then
    local def = plotDef
    if def then
      getglobal(slotname .. "Name"):SetText(def.Name)
    end
    if plotDef.CopyID > 0 then
      getglobal(slotname .. "Checked"):Show()
    else
      getglobal(slotname .. "Checked"):Hide()
    end
    if def then
      NpcPlot_SetPlotIcon(getglobal(slotname .. "Icon"), def.Icon)
    else
      getglobal(slotname .. "Icon"):SetTexture("items/netherbrick.png", true)
    end
    UpdateSlotSelBtn(slotname, plotDef.EnglishName, FrameStack.cur().CurrentSel.selectedPlotFileNames, FrameStack.cur().CurrentSel.disabledPlotFileNames)
  end
end

function EditorSlotTemplateSelBtn_OnClick()
  local index = this:GetParentFrame():GetClientID()
  local seldata = FrameStack.cur().CurrentSel
  if MyModsEditorType == "block" then
    local def = ModEditorMgr:getBlockDef(index)
    if def then
      local id = def.ID
      if seldata.disabledBlockFileNames[def.EnglishName] or seldata.selectedBlockFileNames[def.EnglishName] then
        seldata.selectedBlockFileNames[def.EnglishName] = nil
      elseif tonumber(def.Texture2) then
        local modelType = BLOCK_MODEL
        if def.Type == "fullycustomblock" then
          modelType = FULLY_BLOCK_MODEL
        elseif def.Type == "importmodel" then
          modelType = IMPORT_BLOCK_MODEL
        end
        seldata.selectedBlockFileNames[def.EnglishName] = {
          id = id,
          modelfilename = def.Texture2,
          modeltype = modelType
        }
      else
        seldata.selectedBlockFileNames[def.EnglishName] = {id = id}
      end
      UpdateBlockSlot(this:GetParentFrame(), def)
    end
  elseif MyModsEditorType == "actor" then
    local def = ModEditorMgr:getMonsterDef(index)
    if def then
      local id = def.ID
      if seldata.disabledActorFileNames[def.EnglishName] or seldata.selectedActorFileNames[def.EnglishName] then
        seldata.selectedActorFileNames[def.EnglishName] = nil
      else
        if def.ModelType == MONSTER_CUSTOM_MODEL or def.ModelType == MONSTER_FULLY_CUSTOM_MODEL or def.ModelType == MONSTER_IMPORT_MODEL then
          seldata.selectedActorFileNames[def.EnglishName] = {
            id = id,
            modelfilename = def.Model,
            modeltype = def.ModelType
          }
        else
          seldata.selectedActorFileNames[def.EnglishName] = {id = id}
        end
        AddSelStoreBySelActor(id)
      end
      UpdateActorSlot(this:GetParentFrame(), def)
    end
  elseif MyModsEditorType == "item" then
    local items = {}
    for i = 1, ModEditorMgr:getCustomItemCount() do
      local def = ModEditorMgr:getItemDef(i - 1)
      if def and def.Type ~= ITEM_TYPE_BLOCK then
        table.insert(items, def)
      end
    end
    local def = items[index + 1]
    if def then
      local id = def.ID
      if seldata.disabledItemFileNames[def.EnglishName] or seldata.selectedItemFileNames[def.EnglishName] then
        seldata.selectedItemFileNames[def.EnglishName] = nil
      elseif def.Icon == "customitem" then
        seldata.selectedItemFileNames[def.EnglishName] = {
          id = id,
          modelfilename = def.Model
        }
      elseif def.Icon == "fullycustomitem" then
        seldata.selectedItemFileNames[def.EnglishName] = {
          id = id,
          modelfilename = def.Model,
          modeltype = FULLY_ITEM_MODEL
        }
      else
        seldata.selectedItemFileNames[def.EnglishName] = {id = id}
      end
      UpdateItemSlot(this:GetParentFrame(), def)
    end
  elseif MyModsEditorType == "craft" then
    local def = ModEditorMgr:getCraftingDef(index)
    if def then
      local id = def.ID
      if seldata.disabledCraftFileNames[def.EnglishName] or seldata.selectedCraftFileNames[def.EnglishName] then
        seldata.selectedCraftFileNames[def.EnglishName] = nil
      else
        seldata.selectedCraftFileNames[def.EnglishName] = id
      end
      UpdateCraftSlot(this:GetParentFrame(), def)
    end
  elseif MyModsEditorType == "furnace" then
    local def = ModEditorMgr:getFurnaceDef(index)
    if def then
      local id = def.ID
      if seldata.disabledFurnaceFileNames[def.EnglishName] or seldata.selectedFurnaceFileNames[def.EnglishName] then
        seldata.selectedFurnaceFileNames[def.EnglishName] = nil
      else
        seldata.selectedFurnaceFileNames[def.EnglishName] = id
      end
      UpdateFurnaceSlot(this:GetParentFrame(), def)
    end
  elseif MyModsEditorType == "plot" then
    Log("DeleteLibrary:plot:")
    local def = ModEditorMgr:getNpcPlotDef(index)
    if def then
      local id = def.ID
      if seldata.disabledPlotFileNames[def.EnglishName] or seldata.selectedPlotFileNames[def.EnglishName] then
        seldata.selectedPlotFileNames[def.EnglishName] = nil
      else
        seldata.selectedPlotFileNames[def.EnglishName] = id
        AddSelTaskBySelPlot(id)
      end
      UpdatePlotSlot(this:GetParentFrame(), def)
    end
  end
end

function AddSelStoreBySelActor(id)
  local num = 0
  if id < 1000 then
    local sum = DefMgr:getNpcShopDefNum()
    for i = 0, sum - 1 do
      local def = DefMgr:getNpcShopDefByIndex(i)
      if def and DefMgr:getNpcShopNpcInnerId(def.sInnerKey, def.iShopID / 100, def.iShopID / 100) == id then
        FrameStack.cur().CurrentSel.selectedStoreFileNames[def.EnglishName] = def.iShopID
        num = num + 1
      end
    end
  else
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
        FrameStack.cur().CurrentSel.selectedStoreFileNames[NpcShopDef.EnglishName] = NpcShopDef.iShopID
      end
    end
  end
end

function AddSelTaskBySelPlot(plotId)
  local plotDef = ModEditorMgr:getNpcPlotDefById(plotId)
  if not plotDef then
    return
  end
  local num = plotDef:getCreateTaskIDNum()
  for i = 1, num do
    local taskid = plotDef:getCreateTaskID(i - 1)
    local taskDef = ModEditorMgr:getNpcTaskDefById(taskid)
    if taskDef then
      FrameStack.cur().CurrentSel.selectedTaskFileNames[taskDef.EnglishName] = taskid
    end
  end
end

function EditorSlotTemplate_OnClick()
  if FrameStack.cur().CurrentSelMode then
    return
  end
  local index = this:GetClientID()
  if MyModsEditorType == "block" then
    local blockDef = ModEditorMgr:getBlockDef(index)
    if blockDef then
      Current_Edit_BlockDef = blockDef
    end
  elseif MyModsEditorType == "actor" then
    local monsterDef = ModEditorMgr:getMonsterDef(index)
    if monsterDef then
      Current_Edit_ActorDef = monsterDef
    end
  elseif MyModsEditorType == "item" then
    local itemDef = ModEditorMgr:getItemDef(index)
    if itemDef then
      Current_Edit_ItemDef = itemDef
    end
  elseif MyModsEditorType == "craft" then
    local craftDef = ModEditorMgr:getCraftingDef(index)
    if craftDef then
      Current_Edit_CraftDef = craftDef
    end
  elseif MyModsEditorType == "furnace" then
    local furnaceDef = ModEditorMgr:getFurnaceDef(index)
    if furnaceDef then
      Current_Edit_FurnaceDef = furnaceDef
    end
  elseif MyModsEditorType == "plot" then
    local plotDef = ModEditorMgr:getNpcPlotDef(index)
    if plotDef then
      Current_Edit_NpcPlot = plotDef
    end
    SetSingleEditorFrame("plot", Current_Edit_NpcPlot)
  end
  if MyModsEditorType == "block" then
    SetSingleEditorFrame("block", Current_Edit_BlockDef)
  elseif MyModsEditorType == "actor" then
    SetSingleEditorFrame("actor", Current_Edit_ActorDef)
  elseif MyModsEditorType == "item" then
    SetSingleEditorFrame("item", Current_Edit_ItemDef)
  elseif MyModsEditorType == "craft" then
    SetSingleEditorFrame("craft", Current_Edit_CraftDef)
  elseif MyModsEditorType == "furnace" then
    SetSingleEditorFrame("furnace", Current_Edit_FurnaceDef)
  end
end

function SetAllSlotTemplateDelState(state)
  Log("SetAllSlotTemplateDelState:" .. state)
  for i = 1, Max_Slot_Num do
    local slot = getglobal("EditorSlot" .. i)
    if state ~= "show" or slot:IsShown() then
    else
    end
  end
end

function MyModsEditorFrameDelBtn_OnClick()
  getglobal("MyModsEditorFrameDelBtn"):Hide()
  getglobal("MyModsEditorFrameCancelDelBtn"):Show()
  getglobal("MyModsEditorFrameConfirmDelBtn"):Show()
  EnterSelMode("del")
end

function MyModsEditorFrameCancelDelBtn_OnClick()
  getglobal("MyModsEditorFrameDelBtn"):Show()
  getglobal("MyModsEditorFrameCancelDelBtn"):Hide()
  getglobal("MyModsEditorFrameConfirmDelBtn"):Hide()
  LeaveSelMode()
end

function MyModsEditorFrameConfirmDelBtn_OnClick()
  local seldata = FrameStack.cur().CurrentSel
  if table.num_pairs(seldata.selectedBlockFileNames) == 0 and table.num_pairs(seldata.selectedActorFileNames) == 0 and table.num_pairs(seldata.selectedItemFileNames) == 0 and table.num_pairs(seldata.selectedCraftFileNames) == 0 and table.num_pairs(seldata.selectedFurnaceFileNames) == 0 and table.num_pairs(seldata.selectedPlotFileNames) == 0 then
    getglobal("MyModsEditorFrameDelBtn"):Show()
    getglobal("MyModsEditorFrameCancelDelBtn"):Hide()
    getglobal("MyModsEditorFrameConfirmDelBtn"):Hide()
    LeaveSelMode()
  else
    MessageBox(5, GetS(4700))
    GetInst("MessageBoxFrameMgr"):SetClientString("\229\136\160\233\153\164\230\143\146\228\187\182\233\161\185\231\155\174")
  end
end

function MyModsEditorFrame_DeleteSelComponents()
  getglobal("MyModsEditorFrameDelBtn"):Show()
  getglobal("MyModsEditorFrameCancelDelBtn"):Hide()
  getglobal("MyModsEditorFrameConfirmDelBtn"):Hide()
  local seldata = FrameStack.cur().CurrentSel
  local blockCount = 0
  local actorCount = 0
  local itemCount = 0
  local craftCount = 0
  local furnaceCount = 0
  local mapowid = 0
  if Current_Edit_MapOwid then
    mapowid = Current_Edit_MapOwid
  end
  for fileName, t in pairs(seldata.selectedBlockFileNames) do
    ModEditorMgr:delModSlotFileById(BLOCK_MOD, t.id, mapowid)
    blockCount = blockCount + 1
    local curType1 = PluginDeveloperGetHandleType(t.id, 1)
    ScriptSupportCtrl:delScriptConfig(curType1, FrameStack.cur().owid)
    local curType2 = PluginDeveloperGetHandleType(t.id, 2)
    ScriptSupportCtrl:delScriptConfig(curType2, FrameStack.cur().owid)
  end
  for fileName, t in pairs(seldata.selectedActorFileNames) do
    ModEditorMgr:delModSlotFileById(ACTOR_MOD, t.id, mapowid)
    actorCount = actorCount + 1
    local curType1 = PluginDeveloperGetHandleType(t.id, 1)
    ScriptSupportCtrl:delScriptConfig(curType1, FrameStack.cur().owid)
    local curType2 = PluginDeveloperGetHandleType(t.id, 2)
    ScriptSupportCtrl:delScriptConfig(curType2, FrameStack.cur().owid)
  end
  for fileName, t in pairs(seldata.selectedItemFileNames) do
    ModEditorMgr:delModSlotFileById(ITEM_MOD, t.id, mapowid)
    itemCount = itemCount + 1
  end
  for fileName, id in pairs(seldata.selectedCraftFileNames) do
    ModEditorMgr:delModSlotFileById(CRAFT_MOD, id)
    craftCount = craftCount + 1
  end
  for fileName, id in pairs(seldata.selectedFurnaceFileNames) do
    ModEditorMgr:delModSlotFileById(FURNACE_MOD, id)
    furnaceCount = furnaceCount + 1
  end
  local plotCount = 0
  for fileName, id in pairs(seldata.selectedPlotFileNames) do
    ModEditorMgr:delModSlotFileById(PLOT_MOD, id, mapowid)
    plotCount = plotCount + 1
  end
  for fileName, id in pairs(seldata.selectedTaskFileNames) do
    ModEditorMgr:delModSlotFileById(TASK_MOD, id, mapowid)
  end
  for fileName, id in pairs(seldata.selectedStoreFileNames) do
    ModEditorMgr:delModSlotFileById(SHOP_MOD, id, mapowid)
  end
  local preveditmode = 0
  local f0 = FrameStack.findLastFrameBefore("MyModsEditorFrame", FrameStack.cur())
  if f0 then
    preveditmode = f0.editmode
  end
  FrameStack.cur().haveModified = true
  ShowGameTips(GetS(3992), 3)
  LeaveSelMode()
end

function BlockGalleryFrameNewBtn_OnClick()
  SetChooseModifyAndNewFrame()
end

function BlockGalleryFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastBlockPage then
    Current_Page_Index = clamp(lastBlockPage, 1, GetBlockPageCount())
  else
    Current_Page_Index = GetBlockPageCount()
  end
  UpdateEditorSlot()
end

function BlockGalleryFrame_OnHide()
end

function ActorGalleryFrameNewBtn_OnClick()
  SetChooseModifyAndNewFrame()
end

function ActorGalleryFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastActorPage then
    Current_Page_Index = clamp(lastActorPage, 1, GetActorPageCount())
  else
    Current_Page_Index = GetActorPageCount()
  end
  UpdateEditorSlot()
end

function ActorGalleryFrame_OnHide()
end

function ItemGalleryFrameNewBtn_OnClick()
  SetChooseModifyAndNewFrame()
end

function ItemGalleryFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastItemPage then
    Current_Page_Index = clamp(lastItemPage, 1, GetItemPageCount())
  else
    Current_Page_Index = GetItemPageCount()
  end
  UpdateEditorSlot()
end

function CraftGalleryFrameNewBtn_OnClick()
  SetChooseModifyAndNewFrame()
end

function CraftGalleryFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastItemPage then
    Current_Page_Index = clamp(lastItemPage, 1, GetCraftPageCount())
  else
    Current_Page_Index = GetCraftPageCount()
  end
  UpdateEditorSlot()
end

function FurnaceGalleryFrameNewBtn_OnClick()
  SetChooseModifyAndNewFrame()
end

function FurnaceGalleryFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastItemPage then
    Current_Page_Index = clamp(lastItemPage, 1, GetFurnacePageCount())
  else
    Current_Page_Index = GetFurnacePageCount()
  end
  UpdateEditorSlot()
end

function ChooseComponentFrame_OnShow()
end

function GetBlockPageCount()
  local totalBlockCount = ModEditorMgr:getCustomBlockCount()
  local count = math.ceil(totalBlockCount / Max_Slot_Num)
  if totalBlockCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function GetActorPageCount()
  local totalActorCount = ModEditorMgr:getCustomMonsterCount()
  local count = math.ceil(totalActorCount / Max_Slot_Num)
  if totalActorCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function GetItemPageCount()
  local totalItemCount = ModEditorMgr:getCustomItemCount()
  local count = math.ceil(totalItemCount / Max_Slot_Num)
  if totalItemCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function GetCraftPageCount()
  local totalCraftCount = ModEditorMgr:getCustomCraftingCount()
  local count = math.ceil(totalCraftCount / Max_Slot_Num)
  if totalCraftCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function GetFurnacePageCount()
  local totalFurnaceCount = ModEditorMgr:getCustomFurnaceCount()
  local count = math.ceil(totalFurnaceCount / Max_Slot_Num)
  if totalFurnaceCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function GetNpcPlotPageCount()
  local totalplotCount = ModEditorMgr:getCustomNpcPlotCount()
  local count = math.ceil(totalplotCount / Max_Slot_Num)
  if totalplotCount % Max_Slot_Num == 0 then
    count = count + 1
  end
  return count
end

function UpdateBkgTips(count)
  if count <= 0 then
    getglobal("MyModsEditorFrameBkgTips"):Show()
    local bkgTipsFontStrId = iif(Current_Edit_Mode == 3 or Current_Edit_Mode == 4, 4077, 3996)
    if MyModsEditorType == "block" then
      getglobal("MyModsEditorFrameBkgTipsFont"):SetText(GetS(bkgTipsFontStrId, GetS(3931), GetS(3931)))
    elseif MyModsEditorType == "actor" then
      getglobal("MyModsEditorFrameBkgTipsFont"):SetText(GetS(bkgTipsFontStrId, GetS(3932), GetS(3932)))
    elseif MyModsEditorType == "item" then
      getglobal("MyModsEditorFrameBkgTipsFont"):SetText(GetS(bkgTipsFontStrId, GetS(3933), GetS(3933)))
    end
  else
    getglobal("MyModsEditorFrameBkgTips"):Hide()
  end
end

function UpdateEditorSlot()
  print("UpdateEditorSlot11111 ", Current_Edit_Mode, MyModsEditorType)
  if Current_Edit_Mode == 3 or Current_Edit_Mode == 4 then
    getglobal("EditorSlotCreateBtnName"):SetText(GetS(4094))
  else
    getglobal("EditorSlotCreateBtnName"):SetText(GetS(4093))
  end
  local createBtnPos = 0
  local totalSlotCount = 0
  if MyModsEditorType == "block" then
    local totalBlockCount = ModEditorMgr:getCustomBlockCount()
    UpdateBkgTips(totalBlockCount)
    totalSlotCount = totalBlockCount
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalBlockCount then
        slot:Show()
        local blockDef = ModEditorMgr:getBlockDef(i - 1)
        UpdateBlockSlot(slot, blockDef)
      else
        slot:Hide()
      end
    end
  elseif MyModsEditorType == "actor" then
    local totalActorCount = ModEditorMgr:getCustomMonsterCount()
    UpdateBkgTips(totalActorCount)
    totalSlotCount = totalActorCount
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalActorCount then
        slot:Show()
        local actorDef = ModEditorMgr:getMonsterDef(i - 1)
        UpdateActorSlot(slot, actorDef)
      else
        slot:Hide()
      end
    end
  elseif MyModsEditorType == "item" then
    local t_Item = {}
    local totalItemCount = ModEditorMgr:getCustomItemCount()
    for i = 1, totalItemCount do
      local def = ModEditorMgr:getItemDef(i - 1)
      if def and def.Type ~= ITEM_TYPE_BLOCK then
        table.insert(t_Item, def)
      end
    end
    totalItemCount = #t_Item
    totalSlotCount = totalItemCount
    UpdateBkgTips(totalItemCount)
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalItemCount then
        local itemDef = t_Item[i]
        slot:Show()
        UpdateItemSlot(slot, itemDef)
      else
        slot:Hide()
      end
    end
    lastItemPage = Current_Page_Index
  elseif MyModsEditorType == "craft" then
    local totalCraftCount = ModEditorMgr:getCustomCraftingCount()
    UpdateBkgTips(totalCraftCount)
    totalSlotCount = totalCraftCount
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalCraftCount then
        slot:Show()
        local craftDef = ModEditorMgr:getCraftingDef(i - 1)
        UpdateCraftSlot(slot, craftDef)
      else
        slot:Hide()
      end
    end
  elseif MyModsEditorType == "furnace" then
    local totalFurnaceCount = ModEditorMgr:getCustomFurnaceCount()
    UpdateBkgTips(totalFurnaceCount)
    totalSlotCount = totalFurnaceCount
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalFurnaceCount then
        slot:Show()
        local furnaceDef = ModEditorMgr:getFurnaceDef(i - 1)
        UpdateFurnaceSlot(slot, furnaceDef)
      else
        slot:Hide()
      end
    end
  elseif MyModsEditorType == "plot" then
    Log("LoadCustomPlot: plot:")
    local totalplotCount = ModEditorMgr:getCustomNpcPlotCount()
    UpdateBkgTips(totalplotCount)
    totalSlotCount = totalplotCount
    for i = 1, Max_Slot_Num do
      local slot = getglobal("EditorSlot" .. i)
      if i <= totalplotCount then
        Log("i = " .. i)
        slot:Show()
        local plotdef = ModEditorMgr:getNpcPlotDef(i - 1)
        UpdateNPCPlotSlot(slot, plotdef)
      else
        slot:Hide()
      end
    end
  end
  local totalHeight = math.ceil((totalSlotCount + 1) / 8) * 161 + 17
  if totalHeight < 554 then
    totalHeight = 554
  end
  getglobal("EditorSlotBoxPlane"):SetHeight(totalHeight)
  createBtnPos = totalSlotCount
  if 0 <= createBtnPos then
    getglobal("EditorSlotCreateBtn"):Show()
    local row = math.floor(createBtnPos / 8)
    local col = createBtnPos % 8
    local slot = getglobal("EditorSlotCreateBtn")
    slot:SetPoint("topleft", "EditorSlotBoxPlane", "topleft", col * 130 + 17, row * 161 + 17)
  else
    getglobal("EditorSlotCreateBtn"):Hide()
  end
  if Current_Edit_Mode == 3 or Current_Edit_Mode == 4 then
    UpdateMapModStateFrame()
  end
end

function EditorSlotCreateBtn_OnClick()
  if Current_Edit_Mode == 3 or Current_Edit_Mode == 4 then
    MyModsEditorFrameAddComponentBtn_OnClick()
  else
    SetChooseModifyAndNewFrame()
  end
end

function MyModsEditorFrameBkgTipsGuide_OnClick()
  AccountManager:setNoviceGuideState("modcreatecomponent", true)
  getglobal("MyModsEditorFrameBkgTipsGuide"):Hide()
end

function SetChooseModifyAndNewFrame()
  local modifyBtnText1 = getglobal("ChooseModifyAndNewFrameModifyBtnText1")
  local modifyBtnText2 = getglobal("ChooseModifyAndNewFrameModifyBtnText2")
  local newBtnText1 = getglobal("ChooseModifyAndNewFrameNewBtnText1")
  local newBtnText2 = getglobal("ChooseModifyAndNewFrameNewBtnText2")
  local strID = {
    block = 3931,
    actor = 3932,
    item = 3933,
    craft = 1231,
    furnace = 1230,
    plot = 11006
  }
  modifyBtnText1:SetText(GetS(3952))
  newBtnText1:SetText(GetS(3958))
  modifyBtnText2:SetText(GetS(3955, GetS(strID[MyModsEditorType])))
  newBtnText2:SetText(GetS(3956, GetS(strID[MyModsEditorType])))
  getglobal("ChooseModifyAndNewFrame"):Show()
end

function ChooseModifyAndNewFrame_OnLoad()
  getglobal("ChooseModifyAndNewFrameTitleFrameName"):SetText(GetS(3954))
end

function ChooseModifyAndNewFrameModifyBtn_OnClick()
  getglobal("ChooseModifyAndNewFrame"):Hide()
  SetChooseOriginalFrame()
end

function ChooseModifyAndNewFrameNewBtn_OnClick()
  if MyModsEditorType == "block" then
    SetSelTemplateEditorInfo(MyModsEditorType, false)
  elseif MyModsEditorType == "actor" then
    SetSelTemplateEditorInfo(MyModsEditorType, false)
  else
    SetSelTemplateEditorInfo(MyModsEditorType, false)
  end
end

local CheckedOBName
ChooseOriginalType = nil

function OriginalGridTemplate_OnClick()
  local id = this:GetClientID()
  if CheckedOBName then
    getglobal(CheckedOBName .. "Checked"):Hide()
  end
  CheckedOBName = this:GetName()
  getglobal(CheckedOBName .. "Checked"):Show()
  if ChooseOriginalType == "blockmodel" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local itemDef = ItemDefCsv:get(id, false)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
    end
  elseif ChooseOriginalType == "itemmodel" and CurEditorType == 4 then
    local pModelName = this:GetClientString()
    local index = this:GetClientID()
    getglobal("ChooseOriginalFrameOkBtn"):SetClientString(pModelName)
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(index)
    if GetInst("ModsLibEditorItemPartMgr") then
      local OfficialEquipInfo = GetInst("ModsLibEditorItemPartMgr"):GetOfficialEquipInfoByIndex(index)
      if OfficialEquipInfo and OfficialEquipInfo.name then
        UpdateTipsFrame(OfficialEquipInfo.name, 0)
      end
    end
  elseif ChooseOriginalType == "itemmodel" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local itemDef = ItemDefCsv:get(def.RelevantID)
      if itemDef then
        if itemDef.gamemod and itemDef.gamemod:isExportMod() then
          UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(itemDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "actormodel" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local chooseDef
      if CurEditorType == 2 then
        chooseDef = DefMgr:getRoleDef(def.RelevantID, 0)
      elseif CurEditorType == 3 then
        chooseDef = RoleSkinCsv:get(id)
      elseif CurEditorType == 4 then
        local avatarInfoTable = GetTable2EditType(CurEditorType)
        for i = 1, #avatarInfoTable do
          if avatarInfoTable[i].id == id then
            local avatarInfo = avatarInfoTable[i]
            chooseDef = {}
            chooseDef.Name = avatarInfo.name
          end
        end
      elseif CurEditorType == 7 then
      else
        chooseDef = MonsterCsv:get(def.RelevantID)
      end
      if chooseDef then
        if chooseDef.gamemod and chooseDef.gamemod:isExportMod() then
          UpdateTipsFrame(chooseDef.Name .. "-#cFFFFFF" .. chooseDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(chooseDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "craftresult" or ChooseOriginalType == "craftmaterial" or ChooseOriginalType == "craft_tool" or ChooseOriginalType == "furnaceresult" or ChooseOriginalType == "furnacematerial" or ChooseOriginalType == "PlotItemID" or ChooseOriginalType == "TaskContents_Item" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "transferticket" or ChooseOriginalType == "transferban" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local itemDef = ModMgr:tryGetItemDef(id) or ItemDefCsv:get(id)
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "projectilemodel" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local def = ModEditorMgr:getModModelDef(id)
    if def then
      local itemDef = ItemDefCsv:get(def.RelevantID)
      if itemDef then
        if itemDef.gamemod and itemDef.gamemod:isExportMod() then
          UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
        else
          UpdateTipsFrame(itemDef.Name, 0)
        end
      end
    end
  elseif ChooseOriginalType == "projectile" or ChooseOriginalType == "bullet" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local itemDef = ModEditorMgr:getItemDefById(id)
    if itemDef == nil then
      itemDef = ItemDefCsv:get(id)
    end
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "atkbuff" then
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    local buffDef = DefMgr:getStatusDef(id)
    if buffDef then
      UpdateTipsFrame(buffDef.Name, 0)
    end
  elseif ChooseOriginalType == "featureai" then
    Current_Edit_AiItem = t_OriginalInfo[1].t[id]
    UpdateTipsFrame(GetS(Current_Edit_AiItem.NameStringId), 0)
  elseif ChooseOriginalType == "featureitemskill" then
    Current_Edit_ItemSkill = t_OriginalInfo[1].t[id]
    UpdateTipsFrame(GetS(Current_Edit_ItemSkill.NameStringId), 0)
  elseif ChooseOriginalType == "ai_projectile" then
    Current_Edit_AiItem = id
    local itemDef = ModEditorMgr:getItemDefById(id)
    if itemDef == nil then
      itemDef = ItemDefCsv:get(id)
    end
    if itemDef then
      if itemDef.gamemod and itemDef.gamemod:isExportMod() then
        UpdateTipsFrame(itemDef.Name .. "-#cFFFFFF" .. itemDef.gamemod:getName(), 0)
      else
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "ai_block" then
    Current_Edit_AiItem = id
    local def = ModEditorMgr:getBlockItemDefById(id)
    if def == nil then
      def = ItemDefCsv:get(id)
    end
    if def then
      if def.gamemod and def.gamemod:isExportMod() then
        UpdateTipsFrame(def.Name .. "-#cFFFFFF" .. def.gamemod:getName(), 0)
      else
        UpdateTipsFrame(def.Name, 0)
      end
    end
  elseif ChooseOriginalType == "ai_buff" then
    Current_Edit_AiItem = id
    local buffDef = DefMgr:getStatusDef(id)
    if buffDef then
      UpdateTipsFrame(buffDef.Name, 0)
    end
  elseif ChooseOriginalType == "ai_food" then
    Current_Edit_AiItem = id
    local def
    if CurEditorType ~= 2 then
      def = ItemDefCsv:get(id)
    else
      def = ModEditorMgr:getItemDefById(id)
      if not def then
        def = ModEditorMgr:getBlockItemDefById(id)
        if not def then
          def = ModEditorMgr:getBlockItemDefById(id)
          def = def or ItemDefCsv:get(id)
        end
      end
    end
    if def then
      UpdateTipsFrame(def.Name, 0)
    end
  elseif ChooseOriginalType == "ai_actor" then
    Current_Edit_AiItem = id
    local def = ModEditorMgr:getMonsterDefById(id)
    def = def or MonsterCsv:get(id)
    if def then
      UpdateTipsFrame(def.Name, 0)
    end
  elseif ChooseOriginalType == "ai_container" or ChooseOriginalType == "ai_targetblock" or ChooseOriginalType == "ai_useitem" or ChooseOriginalType == "ai_dropitem" then
    Current_Edit_AiItem = id
    local itemDef = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
    end
  elseif ChooseOriginalType == "ai_craft" then
    Current_Edit_AiItem = id
    local craftDef = ModEditorMgr:getCraftingDefById(id)
    craftDef = craftDef or DefMgr:getCraftingDef(id)
    if craftDef then
      local itemDef = ModEditorMgr:getItemDefById(craftDef.ResultID)
      itemDef = itemDef or ItemDefCsv:get(craftDef.ResultID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
    end
  elseif ChooseOriginalType == "PlotIcon" then
    Log("LLTODO:clickCeil: CurEditorType = " .. CurEditorType)
    if CurEditorType == 1 then
      local def = ModEditorMgr:getModModelDef(id)
      if def then
        local monsterDef
        monsterDef = MonsterCsv:get(def.RelevantID)
        if monsterDef then
          getglobal("ChooseOriginalFrameOkBtn"):SetClientID(def.RelevantID)
          Current_Edit_ActorDef = monsterDef
          UpdateTipsFrame(monsterDef.Name, 0)
        end
      end
    elseif CurEditorType == 2 then
      Log("id = " .. id)
      Current_Edit_ItemDef = nil
      local itemDef = ModEditorMgr:getItemDefById(id)
      itemDef = itemDef or ItemDefCsv:get(id)
      if itemDef then
        getglobal("ChooseOriginalFrameOkBtn"):SetClientID(itemDef.ID)
        UpdateTipsFrame(itemDef.Name, 0)
        Current_Edit_ItemDef = itemDef
      end
    end
  elseif ChooseOriginalType == "PlotInteractID" or ChooseOriginalType == "TaskContents_Monster" then
    Log("LLTODO:clickCeil: CurEditorType = " .. CurEditorType)
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(id)
    Current_Edit_ActorDef = nil
    local monsterDef = ModEditorMgr:getMonsterDefById(id)
    monsterDef = monsterDef or MonsterCsv:get(id)
    if monsterDef then
      UpdateTipsFrame(monsterDef.Name, 0)
      Current_Edit_ActorDef = monsterDef
    end
  elseif MyModsEditorType == "block" then
    Current_Edit_BlockDef = nil
    local itemDef = ModEditorMgr:getBlockItemDefById(id)
    local blockDef = ModEditorMgr:getBlockDefById(id)
    itemDef = itemDef or ModEditorMgr:getItemDefById(id)
    itemDef = itemDef or ItemDefCsv:get(id)
    blockDef = blockDef or BlockDefCsv:get(id, false)
    if blockDef and itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
      Current_Edit_BlockDef = blockDef
    end
  elseif MyModsEditorType == "actor" then
    Current_Edit_ActorDef = nil
    local monsterDef = ModEditorMgr:getMonsterDefById(id)
    monsterDef = monsterDef or MonsterCsv:get(id)
    if monsterDef then
      UpdateTipsFrame(monsterDef.Name, 0)
      Current_Edit_ActorDef = monsterDef
    end
  elseif MyModsEditorType == "item" then
    Current_Edit_ItemDef = nil
    local itemDef = ModEditorMgr:getItemDefById(id)
    itemDef = itemDef or ItemDefCsv:get(id)
    if itemDef then
      UpdateTipsFrame(itemDef.Name, 0)
      Current_Edit_ItemDef = itemDef
    end
  elseif MyModsEditorType == "craft" then
    Current_Edit_CraftDef = nil
    local craftDef = ModEditorMgr:getCraftingDefById(id)
    craftDef = craftDef or DefMgr:getCraftingDef(id)
    if craftDef then
      local itemDef = ModEditorMgr:getItemDefById(craftDef.ResultID)
      itemDef = itemDef or ItemDefCsv:get(craftDef.ResultID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
      Current_Edit_CraftDef = craftDef
    end
  elseif MyModsEditorType == "furnace" then
    Current_Edit_FurnaceDef = nil
    local furnaceDef = ModEditorMgr:getFurnaceDefById(id)
    furnaceDef = furnaceDef or DefMgr:getFurnaceDef(id)
    if furnaceDef then
      local itemDef = ModEditorMgr:getItemDefById(furnaceDef.MaterialID)
      itemDef = itemDef or ItemDefCsv:get(furnaceDef.MaterialID)
      if itemDef then
        UpdateTipsFrame(itemDef.Name, 0)
      end
      Current_Edit_FurnaceDef = furnaceDef
    end
  elseif MyModsEditorType == "plot" then
    Current_Edit_FurnaceDef = nil
    local plotDef = ModEditorMgr:getNpcPlotDefById(id)
    plotDef = plotDef or DefMgr:getNpcPlotDef(id)
    if plotDef then
      UpdateTipsFrame(ConvertDialogueStr(plotDef.Name), 0)
      Current_Edit_NpcPlot = plotDef
    end
  end
end

function SetChooseOriginalFrame(type, miniuiCallback)
  ChooseOriginalType = type
  if SingleEditorFrame_Switch_New then
    if ChooseOriginalType == "atkbuff" then
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(1007, false)
      if strType == "ok" then
        if GetInst("SingleEditorFrameManager"):IsShown() then
          GetInst("SingleEditorFrameManager"):GetCtrl():OnCurEditorUICallBack("atkbuff", id)
          return
        end
        local index = getglobal(CurEditorUIName):GetParentFrame():GetClientID()
        local btnIdx = getglobal(CurEditorUIName):GetClientID()
        local t = modeditor.config[CurEditorClass][CurTabIndex].Attr[index]
        local icon = getglobal(CurEditorUIName .. "Icon")
        local addIcon = getglobal(CurEditorUIName .. "AddIcon")
        local delBtn = getglobal(CurEditorUIName .. "Del")
        if not icon:IsShown() then
          icon:Show()
          addIcon:Hide()
          delBtn:Show()
        end
        local path = GetInst("ModsLibDataManager"):GetStatusIconPath(id)
        if path ~= "" then
          icon:SetTexture(path, true)
        end
        t.CurVal[btnIdx] = id
      end
      return
    elseif ChooseOriginalType == "ai_buff" then
      local isEditModLIb = false
      local CurEditMod = ModEditorMgr:getCurrentEditMod()
      if CurEditMod then
        isEditModLIb = not CurEditMod:isExportMod()
      end
      local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(1007, false, nil, nil, isEditModLIb)
      if strType == "ok" then
        local feature_item_data = CurEditFeatureItemData
        local feature_item_uidata = GetFeatureTableItem(feature_item_data.name)
        local param_uidata = feature_item_uidata.Parameters[CurEditFeatureParamIndex]
        param_uidata.Save(feature_item_data, param_uidata.Name, id)
        if GetInst("UIManager"):GetCtrl("ModsLibFeatureEdit") then
          GetInst("UIManager"):GetCtrl("ModsLibFeatureEdit"):RefreshByParam()
        end
      end
      return
    end
  end
  local param = {type = type, callback = miniuiCallback}
  SceneEditorUIInterface:OpenUI("OriginalChoose", "miniui/miniworld/ugc_libChoose", "OriginalChooseAutoGen", param)
end

function SetChooseOriginalFrameWithCallback(type, callback)
  MyModsEditorCallback = callback
  SetChooseOriginalFrame(type)
end

function UpdateUpDownStatus()
  local num = #t_OriginalInfo
  local id = getglobal("ChooseOriginalFrameTabs1"):GetClientID()
  Log("UpdateUpDownStatus id" .. id)
  if 5 <= id then
    getglobal("ChooseOriginalFrameTabsUpBtn"):Show()
  else
    getglobal("ChooseOriginalFrameTabsUpBtn"):Hide()
  end
  if num >= id + 5 then
    getglobal("ChooseOriginalFrameTabsDownBtn"):Show()
  else
    getglobal("ChooseOriginalFrameTabsDownBtn"):Hide()
  end
end

function ChooseOriginalFrame_OnLoad()
  for i = 1, Max_OriginalBlock_Num / 9 do
    for j = 1, 9 do
      local index = (i - 1) * 9 + j
      local grid = getglobal("OriginalGrid" .. index)
      grid:SetPoint("topleft", "OriginalGridBoxPlane", "topleft", (j - 1) * 84, (i - 1) * 84)
    end
  end
  for i = 1, 12 do
    for j = 1, 4 do
      local index = (i - 1) * 4 + j
      local classUI = getglobal("ModCustomModelClassBoxClass" .. index)
      classUI:SetPoint("topleft", "ModCustomModelClassBoxPlane", "topleft", (j - 1) * 187, (i - 1) * 225)
    end
  end
  for i = 1, 55 do
    for j = 1, 8 do
      local index = (i - 1) * 8 + j
      local itemUI = getglobal("ModCustomModelListBoxGrid" .. (i - 1) * 8 + j)
      itemUI:SetPoint("topleft", "ModCustomModelListBoxPlane", "topleft", (j - 1) * 92, (i - 1) * 92)
    end
  end
end

function GetTable2EditType(editType)
  for i = 1, #t_OriginalInfo do
    if editType == t_OriginalInfo[i].EditType then
      return t_OriginalInfo[i].t
    end
  end
  return nil
end

function SetTable2EditType(editType, t)
  for i = 1, #t_OriginalInfo do
    if editType == t_OriginalInfo[i].EditType then
      t_OriginalInfo[i].t = t
      break
    end
  end
end

function CanShowActorModel(def)
  print("kekeke CanShowActorModel RelevantID", def.RelevantID)
  if def.Class == 2 then
    if GetInst("GeniusMgr"):IsOpenGeniusSys() then
      return false
    end
    if AccountManager:getAccountData():getGenuisLv(def.RelevantID) > -1 then
      return true
    end
    return false
  elseif def.Class == 3 then
    if AccountManager:getAccountData():getSkinTime(def.RelevantID) == -1 then
      return true
    end
    return false
  else
    return true
  end
end

local function InsertDef2Cache(cache, def, _type)
  if def and _type and 0 < _type then
    local t = cache[_type]
    if t == nil then
      cache[_type] = {def}
    else
      table.insert(t, def)
    end
  end
end

local function InsertTab2Cache(cache, tab, _type)
  if tab and _type and 0 < _type then
    cache[_type] = tab
  end
end

function LoadActorModModelDef(cache)
  local num = ModEditorMgr:getModModelDefCount()
  for i = 1, num do
    local def = ModEditorMgr:getModModelDef(i)
    if def and def.Type == 2 and CanShowActorModel(def) then
      InsertDef2Cache(cache, def, def.Class)
    end
  end
  local num = RoleSkinCsv:getNum()
  for i = 1, num do
    local skinDef = RoleSkinCsv:getByIndex(i - 1)
    if skinDef and AccountManager:getAccountData():getSkinTime(skinDef.ID) == -1 then
      local def = {
        ID = skinDef.ID,
        RelevantID = skinDef.ID,
        ClassNameID = 4787
      }
      InsertDef2Cache(cache, def, t_EditorTypesName.actor.others)
    end
  end
  AvatarSelectTable = {}
  local avatarPlugins = AvatarGetPlugins()
  if avatarPlugins and 0 < #avatarPlugins then
    for i = 1, #avatarPlugins do
      local aAvatarPlugin = avatarPlugins[i]
      InsertDef2Cache(cache, aAvatarPlugin, t_EditorTypesName.actor.avatar)
      AvatarSelectTable[i] = false
    end
  else
    local extraOriginalInfo = {}
    extraOriginalInfo.EditType = 4
    extraOriginalInfo.t = {}
    InsertTab2Cache(cache, extraOriginalInfo, t_EditorTypesName.actor.avatar)
  end
  if ClientCurGame:isInGame() then
    if not GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
      InsertTab2Cache(cache, "currentmapactormodel", t_EditorTypesName.actor.curmap)
    elseif GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
      InsertTab2Cache(cache, "currentmapactormodel", t_EditorTypesName.actor.curmap)
    end
  end
  InsertTab2Cache(cache, "customactormodel", t_EditorTypesName.actor.resLib)
  local horseInfos = AccountManager:getAccountData():getHorse_all()
  for i = 1, #horseInfos do
    local horseInfo = horseInfos[i]
    local editType = MONSTER_HORSE_MODEL
    local horseID = horseInfo.RiderID
    local stringID = 4788
    local level = horseInfo.RiderLevel
    for curLv = 1, level do
      local realHorseId = horseID + curLv
      local horseDef = DefMgr:getHorseDef(realHorseId)
      local mobdef = DefMgr:getMonsterDef(realHorseId)
      if horseDef.HorseType ~= 1 and mobdef and mobdef.TriggerType ~= 0 then
        local def = {
          ID = realHorseId,
          RelevantID = realHorseId,
          ClassNameID = stringID
        }
        InsertDef2Cache(cache, def, editType)
      end
    end
  end
end

function LoadItemModModelDef(cache)
  local num = ModEditorMgr:getModModelDefCount()
  for i = 1, num do
    local def = ModEditorMgr:getModModelDef(i)
    if def and def.Type == 1 then
      InsertDef2Cache(cache, def, def.Class)
    end
  end
  if SingleEditorFrame_Switch_New then
    InsertTab2Cache(cache, "custommodel_equip", t_EditorTypesName.item.equip)
  end
  if ClientCurGame:isInGame() then
    if not GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
      InsertTab2Cache(cache, "currentmapitemmodel", t_EditorTypesName.item.curmap)
    elseif GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
      InsertTab2Cache(cache, "currentmapitemmodel", t_EditorTypesName.item.curmap)
    end
  end
  InsertTab2Cache(cache, "customitemmodel", t_EditorTypesName.item.resLib)
end

function LoadProjectileModModelDef(cache)
  local num = ModEditorMgr:getModModelDefCount()
  for i = 1, num do
    local def = ModEditorMgr:getModModelDef(i)
    if def and def.Type == 3 then
      InsertDef2Cache(cache, def, def.Class)
    end
  end
end

function LoadDropItemDef(cache, needFilter, isEditModLIb)
  local iNum = ItemDefCsv:getNum()
  for i = 1, iNum do
    local def = ItemDefCsv:get(i - 1)
    if def and def.CopyID <= 0 then
      local copyItem = ModEditorMgr:getItemDefById(def.ID)
      if copyItem then
        def = copyItem
      end
      InsertDef2Cache(cache, def, def.DropType)
    end
  end
  if needFilter then
    local list = GetInst("ModsLibPkgManager"):SelectCustomBlockPlugins()
    for index, value in ipairs(list) do
      local def = ModEditorMgr:getBlockItemDefById(value.ID)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
    list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
    for index, value in ipairs(list) do
      local def = ModEditorMgr:getItemDefById(value.ID)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  elseif isEditModLIb then
    iNum = ModEditorMgr:getCustomItemCount()
    for i = 1, iNum do
      local def = ModEditorMgr:getItemDef(i - 1)
      if def and def.CopyID > 0 and def.Type ~= ITEM_TYPE_BLOCK then
        InsertDef2Cache(cache, def, 5)
      end
    end
    iNum = ModEditorMgr:getCustomBlockCount()
    for i = 1, iNum do
      local def = ModEditorMgr:getBlockDef(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  else
    iNum = ModMgr:getItemCountEx()
    for i = 1, iNum do
      local def = ModMgr:tryGetItemDefByIndexEx(i - 1)
      if def and def.CopyID > 0 and def.Type ~= ITEM_TYPE_BLOCK then
        InsertDef2Cache(cache, def, 5)
      end
    end
    iNum = ModMgr:getBlockCountEx()
    for i = 1, iNum do
      local def = ModMgr:tryGetBlockDefByIndexEx(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  end
end

function LoadCraftTool(cache)
  local toolNum = ToolDefCsv:getNum()
  for i = 1, toolNum do
    local def = ToolDefCsv:getByIndex(i - 1)
    if def then
      if def.Type == 27 then
        if ItemDefCsv:get(def.ID) then
          InsertDef2Cache(cache, def, 1)
        end
      elseif def.Type == 28 and ItemDefCsv:get(def.ID) then
        InsertDef2Cache(cache, def, 2)
      end
    end
  end
end

function LoadTransferDef(cache)
  local iNum = ItemDefCsv:getNum()
  for i = 1, iNum do
    local def = ItemDefCsv:get(i - 1)
    if def then
      InsertDef2Cache(cache, def, def.DropType)
    end
  end
  local iNum = ModMgr:getItemCount()
  for i = 1, iNum do
    local def = ModMgr:tryGetItemDefByIndex(i - 1)
    if def then
      local item = ModMgr:tryGetItemDef(def.ID)
      if item and item.CopyID > 0 then
        InsertDef2Cache(cache, item, 5)
      end
    end
  end
end

function LoadProjectileDef(cache, needFilter, isEditModLIb)
  local iNum = ProjectileDefCsv:getNum()
  for i = 1, iNum do
    local def = ProjectileDefCsv:getByIndex(i - 1)
    if def and def.BeAmmunition == 1 then
      InsertDef2Cache(cache, def, 1)
    end
  end
  if needFilter then
    local list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
    for index, value in ipairs(list) do
      local itemDef = ModEditorMgr:getItemDefById(value.ID)
      if itemDef and (itemDef.Type == ITEM_TYPE_PROJECTILE or itemDef.Type == ITEM_TYPE_TOOL_PROJECTILE) then
        local def = ModEditorMgr:getProjectileDefById(itemDef.ID)
        if def and itemDef.CopyID > 0 then
          InsertDef2Cache(cache, def, 2)
        end
      end
    end
  elseif isEditModLIb then
    local iNum = ModEditorMgr:getCustomItemCount()
    for i = 1, iNum do
      local itemDef = ModEditorMgr:getItemDef(i - 1)
      if itemDef and (itemDef.Type == ITEM_TYPE_PROJECTILE or itemDef.Type == ITEM_TYPE_TOOL_PROJECTILE) then
        local def = ModEditorMgr:getProjectileDefById(itemDef.ID)
        if def and itemDef.CopyID > 0 then
          InsertDef2Cache(cache, def, 2)
        end
      end
    end
  else
    local iNum = ModMgr:getItemCountEx()
    for i = 1, iNum do
      local itemDef = ModMgr:tryGetItemDefByIndexEx(i - 1)
      if itemDef and (itemDef.Type == ITEM_TYPE_PROJECTILE or itemDef.Type == ITEM_TYPE_TOOL_PROJECTILE) then
        local def = ModEditorMgr:getProjectileDefById(itemDef.ID)
        if def and itemDef.CopyID > 0 then
          InsertDef2Cache(cache, def, 2)
        end
      end
    end
  end
end

function LoadAiActor(cache, needFilter, isEditModLIb)
  if MyModsEditorType == "actor" or MyModsEditorType == "plot" then
    for i = 1, #AiParameterActors do
      local actor = AiParameterActors[i]
      for j = 1, #actor.t do
        local def = ModEditorMgr:getMonsterDefById(actor.t[j]) or MonsterCsv:get(actor.t[j])
        if def then
          InsertDef2Cache(cache, def, actor.EditType)
        end
      end
    end
  elseif MyModsEditorType == "item" then
    for i = 1, #ItemSkillParameterActors do
      local actor = ItemSkillParameterActors[i]
      for j = 1, #actor.t do
        local def = ModEditorMgr:getMonsterDefById(actor.t[j]) or MonsterCsv:get(actor.t[j])
        if def then
          InsertDef2Cache(cache, def, actor.EditType)
        end
      end
    end
  end
  if needFilter then
    local list = GetInst("ModsLibPkgManager"):SelectCustomActorPlugins()
    for index, value in ipairs(list) do
      local def = ModEditorMgr:getMonsterDefById(value.ID)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 2)
      end
    end
  elseif isEditModLIb then
    local iNum = ModEditorMgr:getCustomMonsterCount()
    for i = 1, iNum do
      local def = ModEditorMgr:getMonsterDef(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 2)
      end
    end
  else
    local iNum = ModMgr:getMonsterCountEx()
    for i = 1, iNum do
      local def = ModMgr:tryGetMonsterDefByIndexEx(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 2)
      end
    end
  end
end

function LoadAiBlock(cache, needFilter, isEditModLIb)
  if MyModsEditorType == "actor" then
    for i = 1, #AiParameterBlocks do
      local block = AiParameterBlocks[i]
      for j = 1, #block.t do
        local def = BlockDefCsv:get(block.t[j])
        if def then
          local tmp = ModEditorMgr:getBlockDefById(def.ID)
          if tmp then
            def = tmp
          end
          InsertDef2Cache(cache, def, block.EditType)
        end
      end
    end
  elseif MyModsEditorType == "item" then
    for i = 1, #ItemSkillParameterBlocks do
      local item = ItemSkillParameterBlocks[i]
      for j = 1, #item.t do
        local def = BlockDefCsv:get(item.t[j])
        if def then
          local tmp = ModEditorMgr:getBlockDefById(def.ID)
          if tmp then
            def = tmp
          end
          InsertDef2Cache(cache, def, item.EditType)
        end
      end
    end
  elseif MyModsEditorType == "status" then
    for i = 1, #ItemSkillParameterBlocks do
      local item = ItemSkillParameterBlocks[i]
      for j = 1, #item.t do
        local def = BlockDefCsv:get(item.t[j])
        if def then
          local tmp = ModEditorMgr:getBlockDefById(def.ID)
          if tmp then
            def = tmp
          end
          InsertDef2Cache(cache, def, item.EditType)
        end
      end
    end
  end
  if needFilter then
    local list = GetInst("ModsLibPkgManager"):SelectCustomBlockPlugins()
    for index, value in ipairs(list) do
      local def = ModEditorMgr:getBlockItemDefById(value.ID)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  elseif isEditModLIb then
    local iNum = ModEditorMgr:getCustomBlockCount()
    for i = 1, iNum do
      local def = ModEditorMgr:getBlockDef(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  else
    local iNum = ModMgr:getBlockCountEx()
    for i = 1, iNum do
      local def = ModMgr:tryGetBlockDefByIndexEx(i - 1)
      if def and def.CopyID > 0 then
        InsertDef2Cache(cache, def, 5)
      end
    end
  end
end

function LoadAiFood(cache, needFilter, isEditModLIb)
  local TypeHaveSet = 1
  if MyModsEditorType == "actor" then
    for i = 1, #AiParameterFoods do
      local food = AiParameterFoods[i]
      for j = 1, #food.t do
        local def = ModEditorMgr:getItemDefById(food.t[j]) or ItemDefCsv:get(food.t[j])
        if def then
          InsertDef2Cache(cache, def, food.EditType)
        end
      end
      TypeHaveSet = food.EditType + 1
    end
    if needFilter then
      local list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
      for index, value in ipairs(list) do
        local def = ModEditorMgr:getItemDefById(value.ID)
        if def and def.CopyID > 0 and def.Type == ITEM_TYPE_FOOD then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    elseif isEditModLIb then
      local iNum = ModEditorMgr:getCustomItemCount()
      for i = 1, iNum do
        local def = ModEditorMgr:getItemDef(i - 1)
        if def and def.CopyID > 0 and def.Type == ITEM_TYPE_FOOD then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    else
      local iNum = ModMgr:getItemCountEx()
      for i = 1, iNum do
        local def = ModMgr:tryGetItemDefByIndexEx(i - 1)
        if def and def.CopyID > 0 and def.Type == ITEM_TYPE_FOOD then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    end
  elseif MyModsEditorType == "item" then
    for i = 1, #ItemSkillParameterFoods do
      local food = ItemSkillParameterFoods[i]
      for j = 1, #food.t do
        local def = ModEditorMgr:getItemDefById(food.t[j]) or ItemDefCsv:get(food.t[j])
        if def then
          InsertDef2Cache(cache, def, food.EditType)
        end
      end
      TypeHaveSet = food.EditType + 1
    end
    if needFilter then
      local list = GetInst("ModsLibPkgManager"):SelectCustomItemPlugins()
      for index, value in ipairs(list) do
        local def = ModEditorMgr:getItemDefById(value.ID)
        if def and def.CopyID > 0 then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    elseif isEditModLIb then
      local iNum = ModEditorMgr:getCustomItemCount()
      for i = 1, iNum do
        local def = ModEditorMgr:getItemDef(i - 1)
        if def and def.CopyID > 0 then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    else
      local iNum = ModMgr:getItemCountEx()
      for i = 1, iNum do
        local def = ModMgr:tryGetItemDefByIndexEx(i - 1)
        if def and def.CopyID > 0 then
          InsertDef2Cache(cache, def, TypeHaveSet)
        end
      end
    end
  end
end

function LoadAiContainer(cache)
  if MyModsEditorType == "actor" then
    for i = 1, #AiParameterContainer do
      local container = AiParameterContainer[i]
      for j = 1, #container.t do
        local def = ModEditorMgr:getItemDefById(container.t[j]) or ItemDefCsv:get(container.t[j])
        if def then
          InsertDef2Cache(cache, def, container.EditType)
        end
      end
    end
  end
end

function LoadAiCraft(cache, needFilter)
  if MyModsEditorType == "actor" then
    local num = DefMgr:getCraftingDefNum()
    for i = 1, num do
      local def = DefMgr:getCraftingDefByIndex(i - 1)
      if def then
        local EditType = 0
        if def.getTypeSize and def.getTypeValue then
          if 0 < def:getTypeSize() then
            EditType = def:getTypeValue(0)
          end
        elseif type(def.Type) == "number" then
          EditType = def.Type
        end
        InsertDef2Cache(cache, def, EditType)
      end
    end
    if needFilter then
      local list = GetInst("ModsLibPkgManager"):SelectCustomCraftingPlugins()
      for index, value in ipairs(list) do
        local def = ModEditorMgr:getCraftingDefById(value.ID)
        if def and 0 < def.CopyID then
          InsertDef2Cache(cache, def, 5)
        end
      end
    else
      local num = ModEditorMgr:getCustomCraftingCount()
      for i = 1, num do
        local def = ModEditorMgr:getCraftingDef(i - 1)
        if def then
          InsertDef2Cache(cache, def, 5)
        end
      end
    end
  end
end

function LoadAiTargetBlock(cache)
  for i = 1, #AiParameterTargetBlock do
    local block = AiParameterTargetBlock[i]
    for j = 1, #block.t do
      local def = BlockDefCsv:get(block.t[j])
      if def then
        local tmp = ModEditorMgr:getBlockDefById(def.ID)
        if tmp then
          def = tmp
        end
        InsertDef2Cache(cache, def, block.EditType)
      end
    end
  end
end

function LoadAiUseItem(cache)
  for i = 1, #AiParameterUseItem do
    local item = AiParameterUseItem[i]
    for j = 1, #item.t do
      local id = item.t[j]
      local def = ModEditorMgr:getItemDefById(id) or ModEditorMgr:getBlockItemDefById(id) or ItemDefCsv:get(id)
      if def then
        InsertDef2Cache(cache, def, item.EditType)
      end
    end
  end
end

function LoadOriginalItemDef(cache)
  if MyModsEditorType == "block" then
    local num = BlockDefCsv:getNum()
    for i = 1, num do
      local def = BlockDefCsv:get(i - 1, false)
      if def then
        InsertDef2Cache(cache, def, def.EditType)
      end
    end
  elseif MyModsEditorType == "actor" then
    local num = MonsterCsv:getNum()
    for i = 1, num do
      local def = MonsterCsv:getByIndex(i - 1)
      if def then
        InsertDef2Cache(cache, def, def.EditType)
      end
    end
  elseif MyModsEditorType == "item" then
    local num = ItemDefCsv:getNum()
    for i = 1, num do
      local def = ItemDefCsv:get(i - 1)
      if def and (not (not (def.UnlockFlag > 0) or isItemUnlockByItemId(def.ID)) or def.Type == ITEM_TYPE_BLOCK) then
        def = nil
      end
      if def then
        InsertDef2Cache(cache, def, def.EditType)
      end
    end
  elseif MyModsEditorType == "craft" then
    local num = DefMgr:getCraftingDefNum()
    for i = 1, num do
      local def = DefMgr:getCraftingDefByIndex(i - 1)
      if def then
        InsertDef2Cache(cache, def, def.EditType)
      end
    end
  elseif MyModsEditorType == "furnace" then
    local num = DefMgr:getFurnaceDefNum()
    for i = 1, num do
      local def = DefMgr:getFurnaceDefByIndex(i - 1)
      if def then
        InsertDef2Cache(cache, def, def.EditType)
      end
    end
  elseif MyModsEditorType == "plot" then
    if ChooseOriginalType == "PlotIcon" then
      local num = ModEditorMgr:getModModelDefCount()
      for i = 1, num do
        local def = ModEditorMgr:getModModelDef(i - 1)
        if def and def.Type == 2 and def.Class == 1 then
          InsertDef2Cache(cache, def, 1)
        end
      end
      num = ItemDefCsv:getNum()
      for i = 1, num do
        local def = ItemDefCsv:get(i - 1)
        if def and def.EditType > 0 then
          InsertDef2Cache(cache, def, 2)
        end
      end
    else
      local num = DefMgr:getNpcPlotDefNum()
      for i = 1, num do
        local def = DefMgr:getNpcPlotDefByIndex(i - 1)
        if not def.IsTemplate or 0 < def.CopyID then
          def = nil
        end
        if def then
          InsertDef2Cache(cache, def, def.EditType)
        end
      end
    end
  end
  if ChooseOriginalType == "blockmodel" then
    if ClientCurGame:isInGame() then
      if not GetInst("ModsLibPkgManager"):CheckIsEditPluginInPkg() then
        InsertTab2Cache(cache, "currentmapblockmodel", t_EditorTypesName.block.curmap)
      elseif GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
        InsertTab2Cache(cache, "currentmapblockmodel", t_EditorTypesName.block.curmap)
      end
    end
    InsertTab2Cache(cache, "customblockmodel", t_EditorTypesName.block.resLib)
  end
end

function LoadOriginalDef()
  Log("LoadOriginalDef:")
  t_OriginalInfo = {}
  local needFilter = GetInst("ModsLibPkgManager"):IsNeedFilterCustomItem()
  local isEditModLIb = true
  if ClientCurGame:isInGame() then
    local CurEditMod = ModEditorMgr:getCurrentEditMod()
    if CurEditMod then
      isEditModLIb = CurEditMod:isExportMod()
    end
  end
  local cache = {}
  if ChooseOriginalType == "itemmodel" then
    LoadItemModModelDef(cache)
  elseif ChooseOriginalType == "actormodel" then
    LoadActorModModelDef(cache)
  elseif ChooseOriginalType == "projectilemodel" then
    LoadProjectileModModelDef(cache)
  elseif ChooseOriginalType == "dropitem" or ChooseOriginalType == "ai_dropitem" or ChooseOriginalType == "craftresult" or ChooseOriginalType == "craftmaterial" or ChooseOriginalType == "furnaceresult" or ChooseOriginalType == "furnacematerial" or ChooseOriginalType == "PlotItemID" or ChooseOriginalType == "TaskContents_Item" or ChooseOriginalType == "StoreItem" or ChooseOriginalType == "StoreAddItem" or ChooseOriginalType == "PackAddItem" then
    LoadDropItemDef(cache, needFilter, isEditModLIb)
  elseif ChooseOriginalType == "transferticket" or ChooseOriginalType == "transferban" then
    LoadTransferDef(cache)
  elseif ChooseOriginalType == "projectile" or ChooseOriginalType == "bullet" or ChooseOriginalType == "ai_projectile" then
    LoadProjectileDef(cache, needFilter, isEditModLIb)
  elseif ChooseOriginalType == "atkbuff" or ChooseOriginalType == "ai_buff" then
  elseif ChooseOriginalType == "featureai" then
    InsertTab2Cache(cache, OpenAiTable.GetSortOpenFeature2Class(3), 3)
  elseif ChooseOriginalType == "featureitemskill" then
    local def = GetCurrentEditDef()
    if def.Type == 8 or def.Type == 12 then
      InsertTab2Cache(cache, ItemSkillTable.GetSortOpenFeature2Class(2), 2)
    else
      InsertTab2Cache(cache, ItemSkillTable.GetSortOpenFeature2Class(1), 1)
    end
  elseif ChooseOriginalType == "ai_actor" or ChooseOriginalType == "PlotInteractID" or ChooseOriginalType == "TaskContents_Monster" then
    LoadAiActor(cache, needFilter, isEditModLIb)
  elseif ChooseOriginalType == "ai_block" then
    LoadAiBlock(cache, needFilter, isEditModLIb)
  elseif ChooseOriginalType == "ai_food" then
    LoadAiFood(cache, needFilter, isEditModLIb)
  elseif ChooseOriginalType == "ai_container" then
    LoadAiContainer(cache)
  elseif ChooseOriginalType == "ai_craft" then
    LoadAiCraft(cache, needFilter)
  elseif ChooseOriginalType == "ai_targetblock" then
    LoadAiTargetBlock(cache)
  elseif ChooseOriginalType == "ai_useitem" then
    LoadAiUseItem(cache)
  elseif ChooseOriginalType == "craft_tool" then
    LoadCraftTool(cache)
  else
    LoadOriginalItemDef(cache)
  end
  for type, tab in pairs(cache) do
    table.insert(t_OriginalInfo, {EditType = type, t = tab})
  end
  table.sort(t_OriginalInfo, function(a, b)
    return a.EditType < b.EditType
  end)
end

local t_ResModelClass = {}
local CurModSelModelUIName

function ModCustomModelClassClick(index)
  if t_ResModelClass[index] then
    CurModelClassIndex = index
    local className = t_ResModelClass[index].classname
    getglobal("ChooseOriginalFrameCustomModelListFrameName"):SetText(GetRealClassName(className))
    UpdateModCustomModelList(t_ResModelClass[index])
    getglobal("ModCustomModelClassBox"):Hide()
    if CurModSelModelUIName then
      getglobal(CurModSelModelUIName .. "Check"):Hide()
    end
    getglobal("ChooseOriginalFrameCustomModelListFrame"):Show()
  end
end

function UpdateModCustomModelList(t_OneClassModelList)
  for i = 1, 440 do
    local gridUI = getglobal("ModCustomModelListBoxGrid" .. i)
    if i <= #t_OneClassModelList.info then
      gridUI:Show()
      local icon = getglobal(gridUI:GetName() .. "Icon")
      print("kekeke t_OneClassModelList info", t_OneClassModelList.info)
      local modelType = t_OneClassModelList.info[i].modeltype and t_OneClassModelList.info[i].modeltype or -1
      SetModelIcon(icon, t_OneClassModelList.info[i].filename, modelType)
      if t_OneClassModelList.info[i].canchoose then
        icon:SetGray(false)
      else
        icon:SetGray(true)
      end
      gridUI:SetClientString(t_OneClassModelList.info[i].filename)
      gridUI:SetClientUserData(0, modelType)
      local bkg = getglobal(gridUI:GetName() .. "Bkg")
      if t_OneClassModelList.info[i].status == DOWNLOAD_STATUS then
        bkg:SetTexUV("img_icon_lignt_y")
      else
        bkg:SetTexUV("img_icon_lignt")
      end
      local ui_state = getglobal(gridUI:GetName() .. "State")
      local isInBanResList = IsResourceInBanResList(t_OneClassModelList.info[i].resId)
      if ui_state then
        if isInBanResList then
          ui_state:SetAngle(0)
          ui_state:Show()
          ui_state:SetTexUV("icon_report")
          ui_state:SetWidth(17)
          ui_state:SetHeight(14)
        elseif t_OneClassModelList.info[i].status == DOWNLOAD_STATUS then
          ui_state:SetAngle(180)
          ui_state:Show()
          ui_state:SetTexUV("icon_top_b")
          ui_state:SetWidth(14)
          ui_state:SetHeight(16)
        else
          ui_state:Hide()
        end
      end
    else
      gridUI:Hide()
    end
  end
  if #t_OneClassModelList.info <= 24 then
    getglobal("ModCustomModelListBoxPlane"):SetHeight(270)
  else
    local addline = math.ceil((#t_OneClassModelList.info - 24) / 8)
    local height = addline * 92 + 270
    getglobal("ModCustomModelListBoxPlane"):SetHeight(height)
  end
end

function ModCustomModelGridTemplate_OnClick()
  local btnName = this:GetName()
  local iconUI = getglobal(btnName .. "Icon")
  local iconState = getglobal(btnName .. "State")
  if iconState and iconState:IsShown() and iconState:GetAngle() < 1 then
    ShowGameTips(GetS(16359))
    return
  end
  if iconUI and iconUI:IsGray() then
    ShowGameTips(GetS(12538))
    return
  end
  if string.find(btnName, "ActorEditSelectModelGrid") then
    ActorEditMgr:ActorEditSelectModelGridClick(btnName, this:GetClientString(), this:GetClientUserData(0))
  elseif string.find(btnName, "FullyCustomModelEditorSelectModelGrid") then
    GetInst("UIManager"):GetCtrl("FullyCustomModelEditor"):SelectModelFrameModelGridClicked(this:GetClientID(), this:GetClientString(), this:GetClientUserData(0))
  elseif string.find(btnName, "FullyCustomModelImportModelGrid") then
    GetInst("UIManager"):GetCtrl("FullyCustomModelImport"):GridBtnClicked(this:GetClientID(), this:GetClientString(), this:GetClientUserData(0))
  else
    if CurModSelModelUIName then
      getglobal(CurModSelModelUIName .. "Check"):Hide()
    end
    CurModSelModelUIName = this:GetName()
    getglobal(CurModSelModelUIName .. "Check"):Show()
    getglobal("ChooseOriginalFrameOkBtn"):SetClientString(this:GetClientString())
    getglobal("ChooseOriginalFrameOkBtn"):SetClientID(this:GetClientUserData(0))
    local modeltype = this:GetClientUserData(0)
    local filename = this:GetClientString()
    if modeltype >= FULLY_BLOCK_MODEL or modeltype == -1 then
      local fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(RES_MODEL_CLASS, filename, true)
      if nil == fullyCustomModel then
        fullyCustomModel = FullyCustomModelMgr:findFullyCustomModel(MAP_MODEL_CLASS, filename, true)
      end
      if fullyCustomModel then
        local name = fullyCustomModel:getName()
        UpdateTipsFrame(name, 0)
      end
    end
    if modeltype < FULLY_BLOCK_MODEL then
      local customModel = CustomModelMgr:getCustomModel(RES_MODEL_CLASS, filename)
      if nil == customModel then
        CustomModelMgr:getCustomModel(MAP_MODEL_CLASS, filename)
      end
      if customModel then
        local name = customModel:getModelName()
        UpdateTipsFrame(name, 0)
      end
    end
  end
end

function ChooseOriginalCustomModelListBackBtn_OnClick()
  getglobal("ChooseOriginalFrameCustomModelListFrame"):Hide()
  getglobal("ModCustomModelClassBox"):Show()
end

function PlotEditFrameNewBtn_OnClick()
end

function PlotEditFrame_OnShow()
  SetAllSlotTemplateDelState("hide")
  if lastPlotPage then
    Current_Page_Index = clamp(lastPlotPage, 1, GetNpcPlotPageCount())
  else
    Current_Page_Index = GetNpcPlotPageCount()
  end
end

AvatarSelectTable = nil

function DeleteAvatarBtnOnClick()
  getglobal("ChooseOriginalFrameDelBtn"):Hide()
  getglobal("ChooseOriginalFrameCancelDelBtn"):Show()
  getglobal("ChooseOriginalFrameConfirmDelBtn"):Show()
  ShowAvatarSelBtn(true)
end

function CancelDeleteAvatarBtnOnClick()
  getglobal("ChooseOriginalFrameDelBtn"):Show()
  getglobal("ChooseOriginalFrameCancelDelBtn"):Hide()
  getglobal("ChooseOriginalFrameConfirmDelBtn"):Hide()
  ShowAvatarSelBtn(false)
  ResetAvatarSelectTable()
end

function AvatarSelectBtnOnClick()
  local id = this:GetParentFrame():GetClientID()
  local avatarPlugins = AvatarGetPlugins()
  local index
  if avatarPlugins then
    for i = 1, #avatarPlugins do
      if avatarPlugins[i].id == id then
        index = i
        break
      end
    end
  end
  local gridSelBtnNormal = getglobal("OriginalGrid" .. index .. "SelBtnNormal")
  local gridSelBtnPushedBG = getglobal("OriginalGrid" .. index .. "SelBtnPushedBG")
  if not AvatarSelectTable[index] then
    AvatarSelectTable[index] = true
    gridSelBtnNormal:SetTexUV("bjjm_anniu01")
    gridSelBtnPushedBG:SetTexUV("bjjm_anniu01")
  else
    AvatarSelectTable[index] = false
    gridSelBtnNormal:SetTexUV("bjjm_anniudi")
    gridSelBtnPushedBG:SetTexUV("bjjm_anniudi")
  end
end

function ResetAvatarSelectTable()
  AvatarSelectTable = {}
  local avatarInfoTable = GetTable2EditType(4)
  for i = 1, #avatarInfoTable do
    AvatarSelectTable[i] = false
  end
end

function IsAvatarTab(showType)
  local showType = showType or CurEditorType
  if ChooseOriginalType == "actormodel" and showType == 4 then
    return true
  else
    return false
  end
end

function ShowBtnByAvatar()
  local avatarInfoTable = GetTable2EditType(CurEditorType)
  local addBtnIndex = #avatarInfoTable
  local row = math.floor(addBtnIndex / 9)
  local mor = addBtnIndex % 9
  if mor ~= 0 then
    getglobal("OriginalGridAdd"):SetPoint("topleft", "OriginalGrid" .. addBtnIndex, "topleft", 86, 1)
  else
    getglobal("OriginalGridAdd"):SetPoint("topleft", "OriginalGrid1", "topleft", 1, row * 86 + 1)
  end
  getglobal("OriginalGridAdd"):Show()
  getglobal("ChooseOriginalFrameDelBtn"):Show()
  getglobal("ChooseOriginalFrameCancelDelBtn"):Hide()
  getglobal("ChooseOriginalFrameConfirmDelBtn"):Hide()
end

function HideBtnByAvatar()
  getglobal("OriginalGridAdd"):Hide()
  getglobal("ChooseOriginalFrameDelBtn"):Hide()
  getglobal("ChooseOriginalFrameCancelDelBtn"):Hide()
  getglobal("ChooseOriginalFrameConfirmDelBtn"):Hide()
  ShowAvatarSelBtn(false)
end

function ShowAvatarSelBtn(isShow)
  local avatarInfoTable = GetTable2EditType(CurEditorType)
  for i = 1, Max_OriginalBlock_Num do
    local gridSelBtn = getglobal("OriginalGrid" .. i .. "SelBtn")
    local gridSelBtnNormal = getglobal("OriginalGrid" .. i .. "SelBtnNormal")
    local gridSelBtnPushedBG = getglobal("OriginalGrid" .. i .. "SelBtnPushedBG")
    if i <= #avatarInfoTable then
      if isShow then
        gridSelBtn:Show()
        if AvatarSelectTable[i] then
          gridSelBtnNormal:SetTexUV("bjjm_anniu01")
          gridSelBtnPushedBG:SetTexUV("bjjm_anniu01")
        else
          gridSelBtnNormal:SetTexUV("bjjm_anniudi")
          gridSelBtnPushedBG:SetTexUV("bjjm_anniudi")
        end
      else
        gridSelBtn:Hide()
      end
    end
  end
end

function ShowSingleEditorNPCStoreItemSet(CurEditFeatureIndex, shopID)
  if 100 < CurEditFeatureIndex then
    local modelView = GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetNewEditorModelView")
    local modelViewOri = modelView:getOrInitModelView()
    local body = modelViewOri:getActorBody()
    body = tolua.cast(body, "ActorBody")
    if body then
      if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
        modelViewOri:detachActorBody(body)
      else
        body:detachUIModelView(modelViewOri)
      end
    end
    local interactNum = interactData.GetAllNum()
    local num = CurEditFeatureIndex - 100 - interactNum - 1
    print("NPCStoreItemSet shopID:", shopID)
    local def = ModEditorMgr:getNpcShopDefById(shopID)
    NpcStoreTable.itemList = {}
    NpcStore.iShopID = def.iShopID
    NpcStore.sShopName = def.sShopName
    NpcStore.sShopDesc = def.sShopDesc
    NpcStore.EnglishName = def.EnglishName
    NpcStore.sInnerKey = def.sInnerKey
    NpcStoreTable.config.Name = NpcStore.sShopName
    NpcStoreTable.config.Desc = NpcStore.sShopDesc
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreNameEditEdit"):setText(NpcStore.sShopName)
    GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFrameBaseSetStoreDescEditEdit"):setText(NpcStore.sShopDesc)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameSortBtn", false)
    local num = def:getSkuSize()
    if 0 < num then
      for i = 0, num - 1 do
        local skuDef = def:getNpcShopSkuDefByIdx(i)
        local itemID = skuDef.iItemID
        local iItemInfo1 = skuDef.iCostItemInfo1
        local iItemInfo2 = skuDef.iCostItemInfo2
        NpcStoreTable.config.ItemID = itemID
        NpcStoreTable.config.Attr[1].CurVal = math.modf(iItemInfo1 / 1000)
        NpcStoreTable.config.Attr[1].CurNum = iItemInfo1 % 1000
        NpcStoreTable.config.Attr[2].CurVal = math.modf(iItemInfo2 / 1000)
        NpcStoreTable.config.Attr[2].CurNum = iItemInfo2 % 1000
        NpcStoreTable.config.Attr[3].CurVal = skuDef.iStarNum
        NpcStoreTable.config.Attr[4].CurVal = skuDef.iOnceBuyNum
        NpcStoreTable.config.Attr[5].CurVal = skuDef.iMaxCanBuyCount
        NpcStoreTable.config.Attr[6].CurVal = skuDef.iRefreshDuration
        if skuDef.iRefreshDuration == 0 then
          NpcStoreTable.config.Attr[7].CurVal = 0
        else
          NpcStoreTable.config.Attr[7].CurVal = 1
        end
        NpcStoreTable.config.Attr[8].CurVal = skuDef.iShowAD
        table.insert(NpcStoreTable.itemList, deep_copy_table(NpcStoreTable.config))
      end
      SaveNpcStoreItemList(def.EnglishName)
    else
      NpcStoreTable.itemList = {}
      NpcStore.shopItemMap = {}
    end
    SetSingleEditorFrame("store", GetCurrentEditDef())
    ChangeSingleEditor2Tab(1)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorFrameDelBtn", true)
    GetInst("SingleEditorFrameManager"):setWidgetsVisible("singleEditorInteraction", false)
    return
  end
end

function CheckChooseOriginalFrameTabsDisabled(tabindex)
  if not tabindex then
    return false
  end
  local tempCurEditorType = t_OriginalInfo[tabindex] and t_OriginalInfo[tabindex].EditType or -1
  if (ChooseOriginalType == "blockmodel" and (tempCurEditorType == 5 or tempCurEditorType == 6) or ChooseOriginalType == "itemmodel" and (tempCurEditorType == 5 or tempCurEditorType == 6) or ChooseOriginalType == "actormodel" and (tempCurEditorType == 5 or tempCurEditorType == 6)) and PluginInputDisabled("") then
    return true
  end
  return false
end
