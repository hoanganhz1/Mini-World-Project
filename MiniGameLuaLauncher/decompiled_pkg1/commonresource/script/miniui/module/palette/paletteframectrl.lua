local PaletteFrameCtrl = Class("PaletteFrameCtrl", ClassList.UIBaseCtrl)

function PaletteFrameCtrl:Create(param)
  return ClassList.PaletteFrameCtrl.new(param)
end

function PaletteFrameCtrl:Init(param)
  self.define.numPerRow = 18
  self.define.numTotal = 252
  self.define.lastShortcut = 1
  self.define.selectionType = 0
  self.define.curSelectedColor = "-1"
  self.define.curSelectedIndex = 36
  self.define.curSelectedHistoryIndex = 0
  self.define.curSavableHistoryMaxCount = 5
  self.define.selectColorCallback = nil
  self.define.selectType = 0
  self.define.historyCount = 5
end

function PaletteFrameCtrl:Start()
end

function PaletteFrameCtrl:Refresh()
  local param = self.model:GetIncomingParam()
  if not param then
    self.define.selectColorCallback = nil
    self.define.selectType = 0
  else
    self.define.selectColorCallback = param.callback
    self.define.selectType = param.selecttype
    if param.curColor then
      self.define.curSelectedColor = string.lower(param.curColor)
    end
  end
  self.view:RefreshUI()
end

function PaletteFrameCtrl:Reset()
  if self.define.curSelectedIndex ~= 0 then
    self.define.curSelectedIndex = 0
  end
  if self.define.curSelectedHistoryIndex ~= 0 then
    self.define.curSelectedHistoryIndex = 0
  end
  if 0 < string.len(self.define.curSelectedColor) then
    local found = false
    for i = 1, 5 do
      if HistoryColorTable[i] == self.define.curSelectedColor then
        found = true
        break
      end
    end
    if not found then
      local max = self.define.curSavableHistoryMaxCount
      table.remove(HistoryColorTable, max)
      table.insert(HistoryColorTable, 1, self.define.curSelectedColor)
    end
  end
  if self.define.selectColorCallback then
    return
  end
  SetGunMagazine(0, 0)
  ShowMainFrame()
  getglobal("GunMagazine"):Show()
end

function PaletteFrameCtrl:CloseBtnClicked()
  GetInst("MiniUIManager"):CloseUI("PaletteFrameAutoGen")
end

function PaletteFrameCtrl:SaveBtnClicked()
  if self.define.selectColorCallback then
    self.define.selectColorCallback(self.define.curSelectedColor)
    self.define.selectColorCallback = nil
  end
  GetInst("MiniUIManager"):CloseUI("PaletteFrameAutoGen")
end

function PaletteFrameCtrl:ColorListClickItem(obj, context)
  local selectedIndex = self.view.m_colorList:getSelectedIndex() + 1
  if selectedIndex == self.define.curSelectedIndex then
    return
  end
  if self.define.curSelectedIndex ~= 0 then
    self.define.curSelectedIndex = 0
  end
  if self.define.curSelectedHistoryIndex ~= 0 then
    self.define.curSelectedHistoryIndex = 0
    self.view.m_historyColorList:setSelectedIndex(-1)
  end
  self.define.curSelectedIndex = selectedIndex
  self.define.curSelectedColor = ColorTable[selectedIndex]
  UpdateTipsFrame(GetS(6056) .. ":" .. GetColorTipsString(tonumber(self.define.curSelectedColor, 16)), 0)
  self:DoSaveCurrentColor()
end

function PaletteFrameCtrl:HistoryListClickItem(obj, context)
  local selectedIndex = self.view.m_historyColorList:getSelectedIndex() + 1
  if selectedIndex == self.define.curSelectedHistoryIndex then
    return
  end
  if self.define.curSelectedIndex ~= 0 then
    self.define.curSelectedIndex = 0
    self.view.m_colorList:setSelectedIndex(-1)
  end
  if self.define.curSelectedHistoryIndex ~= 0 then
    self.define.curSelectedHistoryIndex = 0
  end
  self.define.curSelectedHistoryIndex = selectedIndex
  self.define.curSelectedColor = HistoryColorTable[selectedIndex]
  UpdateTipsFrame(GetS(6056) .. ":" .. GetColorTipsString(tonumber(self.define.curSelectedColor, 16)), 0)
  self:DoSaveCurrentColor()
end

function PaletteFrameCtrl:DoSaveCurrentColor()
  if string.len(self.define.curSelectedColor) > 0 then
    if 0 < self.define.curSelectedIndex then
      self.define.selectionType = 0
    else
      self.define.selectionType = 1
    end
    if self.define.selectColorCallback then
      self.view:SetCurColor(self.define.curSelectedColor)
    else
      if self.define.curSelectedColor == "-1" then
        CurMainPlayer:setSelectedColor(-1)
        SetColoredGunOrEggSelectedColor(-1)
        local toolId = CurMainPlayer:getCurToolID()
        if IsDyeableBlockLua(toolId) then
          local index = CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex()
          local new_blockid = GetDefaultBlockId(toolId)
          local bp = CurMainPlayer:getBackPack()
          bp:replaceItemByNum(index, new_blockid, bp:getGridNum(index))
          if CurWorld and CurWorld:isRemoteMode() then
            local params = {
              playerid = CurMainPlayer:getObjId(),
              itemid = new_blockid,
              itemnum = bp:getGridNum(index),
              userdata = "",
              index = index
            }
            SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.REPLACE_GRID_WITH_USERDATASTR, params)
          end
        end
      else
        CurMainPlayer:setSelectedColor(tonumber(self.define.curSelectedColor, 16))
        SetColoredGunOrEggSelectedColor(tonumber(self.define.curSelectedColor, 16))
        local toolId = CurMainPlayer:getCurToolID()
        if IsDyeableBlockLua(toolId) then
          local index = CurMainPlayer:getCurShortcut() + CurMainPlayer:getShortcutStartIndex()
          local new_blockid, new_blockdata = Color2BlockInfo(tonumber(self.define.curSelectedColor, 16), toolId)
          local bp = CurMainPlayer:getBackPack()
          local data = GridCopyData()
          data.resid = new_blockid
          data.num = bp:getGridNum(index)
          data.userdata_str = tostring(new_blockdata)
          bp:replaceItem_byGridCopyData(data, index)
          if CurWorld and CurWorld:isRemoteMode() then
            local params = {
              playerid = CurMainPlayer:getObjId(),
              itemid = new_blockid,
              itemnum = bp:getGridNum(index),
              userdata = tostring(new_blockdata),
              index = index
            }
            SandboxLuaMsg.sendToHost(_G.SANDBOX_LUAMSG_NAME.GLOBAL.REPLACE_GRID_WITH_USERDATASTR, params)
          end
        end
      end
      self.view:SetCurColor(self.define.curSelectedColor)
    end
  end
end

function PaletteFrameCtrl:SetCurSelectedColor(color)
  local colorStr = string.format("%x", color)
  local lackLen = 6 - string.len(colorStr)
  for i = 1, lackLen do
    colorStr = "0" .. colorStr
  end
  self.define.curSelectedColor = colorStr
end
