local INSTRUCTION_PARSER_GRID_MAX = 30

function InstructionParserFrame_OnLoad()
  for i = 1, 4 do
    local bkg = getglobal("InstructionParserFrameInstructionItem" .. i .. "Bkg")
    bkg:SetTextureHuiresXml("ui/mobile/texture2/common.xml")
    bkg:SetTexUV("img_icon_lignt.png")
  end
  for i = 1, INSTRUCTION_PARSER_GRID_MAX / 6 do
    for j = 1, 6 do
      local itembtn = getglobal("InstructionStuffBoxItem" .. (i - 1) * 6 + j)
      itembtn:SetPoint("topleft", "InstructionStuffBoxPlane", "topleft", (j - 1) * 106, (i - 1) * 120)
    end
  end
end

function UpdateInstructionParserFrame()
  if not ClientBackpack then
    return
  end
  local InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable, grid, str
  local t_InstructionStuff = {}
  for i = 1, INSTRUCTION_PARSER_GRID_MAX do
    local grid_index = BACKPACK_START_INDEX + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 11809 then
      table.insert(t_InstructionStuff, grid_index)
    end
  end
  local maxCount = ClientBackpack:getShortcutGridCount()
  for i = 1, maxCount do
    local grid_index = ClientBackpack:getShortcutStartIndex() + i - 1
    local itemId = ClientBackpack:getGridItem(grid_index)
    if itemId == 11809 then
      table.insert(t_InstructionStuff, grid_index)
    end
  end
  for i = 1, INSTRUCTION_PARSER_GRID_MAX do
    local stuffItem = getglobal("InstructionStuffBoxItem" .. i)
    local stuffItemIcon = getglobal("InstructionStuffBoxItem" .. i .. "Icon")
    local stuffItemNum = getglobal("InstructionStuffBoxItem" .. i .. "Count")
    local stuffItemDurbkg = getglobal("InstructionStuffBoxItem" .. i .. "DurBkg")
    local stuffItemDurbar = getglobal("InstructionStuffBoxItem" .. i .. "Duration")
    local stuffItemName = getglobal("InstructionStuffBoxItem" .. i .. "Name")
    if i <= #t_InstructionStuff then
      grid = CurMainPlayer:getBackPack():index2Grid(t_InstructionStuff[i])
      str = grid:getUserdataStr()
      InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(str)
      if InstructionTitle ~= "" then
        stuffItemName:SetText(InstructionTitle)
      else
        stuffItemName:SetText(GetS(1127))
      end
      stuffItemName:Show()
      stuffItem:SetClientID(t_InstructionStuff[i] + 1)
      UpdateGridContent(stuffItemIcon, stuffItemNum, stuffItemDurbkg, stuffItemDurbar, t_InstructionStuff[i])
    else
      stuffItemName:Hide()
      stuffItem:SetClientID(0)
      stuffItemIcon:SetTextureHuires(GetItemIconMgr():getNullItemIcon())
      stuffItemNum:SetText("")
      stuffItemDurbar:Hide()
      stuffItemDurbkg:Hide()
    end
  end
  for i = 1, 4 do
    local fuelItem = getglobal("InstructionParserFrameInstructionItem" .. i)
    local fuelItemIcon = getglobal("InstructionParserFrameInstructionItem" .. i .. "Icon")
    local fuelItemNum = getglobal("InstructionParserFrameInstructionItem" .. i .. "Count")
    local fuelItemDurbkg = getglobal("InstructionParserFrameInstructionItem" .. i .. "DurBkg")
    local fuelItemDurbar = getglobal("InstructionParserFrameInstructionItem" .. i .. "Duration")
    local fuelItemName = getglobal("InstructionParserFrameInstructionItem" .. i .. "Name")
    if 0 < ClientBackpack:getGridItem(24999 + i) then
      grid = CurMainPlayer:getBackPack():index2Grid(24999 + i)
      str = grid:getUserdataStr()
      InstructionTitle, InstructionValue, InstructionTable, InstructionSwitchTable = InstructionParse(str)
      if InstructionTitle ~= "" then
        fuelItemName:SetText(InstructionTitle)
      else
        fuelItemName:SetText(GetS(1127))
      end
      fuelItemName:Show()
    else
      fuelItemName:Hide()
    end
    fuelItem:SetClientID(i + INTERPRETER_START_INDEX)
    UpdateGridContent(fuelItemIcon, fuelItemNum, fuelItemDurbkg, fuelItemDurbar, i + (INTERPRETER_START_INDEX - 1))
  end
end

function UpdateInstructionParserRightFrame(grid_index)
  local itemId = ClientBackpack:getGridItem(grid_index)
  local num = ClientBackpack:getGridNum(grid_index)
  if itemId < 1 then
    return
  end
  if CurWorld:isGodMode() then
    local index = ClientBackpack:getEmptyShortcutIndex()
    if index ~= -1 then
      CurMainPlayer:moveItem(grid_index, index, 1)
      SandboxLua.eventDispatcher:Emit(CurMainPlayer, "AddItem_SceneEditor", MNSandbox.SandboxContext():SetData_Number("itemId", itemId))
      return
    end
    ShowGameTips(GetS(3245), 3)
  else
    BackPackAddItem(grid_index, num, 1)
  end
end

function InstructionParserFrameCloseBtn_OnClick()
  getglobal("InstructionParserFrame"):Hide()
end

function InstructionParserFrame_OnShow()
  HideAllFrame("InstructionParserFrame", true)
  UpdateInstructionParserFrame()
  getglobal("InstructionStuffBox"):setCurOffsetY(0)
  if not getglobal("InstructionParserFrame"):IsReshow() then
    ClientCurGame:setOperateUI(true)
  end
end

function InstructionParserFrame_OnHide()
  if not getglobal("InstructionParserFrame"):IsRehide() then
    ClientCurGame:setOperateUI(false)
  end
  ShowMainFrame()
end

function InstructionParserFrame_OnUpdate()
  UpdateInstructionParserFrame()
end
