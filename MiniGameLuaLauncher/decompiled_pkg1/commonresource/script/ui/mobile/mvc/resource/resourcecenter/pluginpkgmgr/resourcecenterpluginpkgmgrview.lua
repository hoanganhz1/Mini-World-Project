local ResourceCenterPluginPkgMgrView = Class("ResourceCenterPluginPkgMgrView", ClassList.UIBaseView)

function ResourceCenterPluginPkgMgrView:Create(param)
  return ClassList.ResourceCenterPluginPkgMgrView.new(param)
end

function ResourceCenterPluginPkgMgrView:ShowBts(states)
  self:HideAllHandleButtons()
  getglobal("ResourceCenterPluginPkgMgrFooterHandleAreaBts"):Show()
  local left = self.define.BtOffset
  local haveChange = false
  for index = 1, self.define.BtNum do
    if 0 < states[index] then
      haveChange = true
      if index == 6 and 0 < states[5] then
      else
        self:ShowHandleButton(index, left)
        left = left + self.define.BtWidth + self.define.BtSpace
      end
    end
  end
  if haveChange then
    getglobal("ResourceCenterPluginPkgMgrFooterHandleAreaGuide"):Hide()
  else
    getglobal("ResourceCenterPluginPkgMgrFooterHandleAreaGuide"):Show()
  end
end

function ResourceCenterPluginPkgMgrView:HideAllHandleButtons()
  for index = 1, self.define.HandleBtNum do
    self:HideHandleButton(index)
  end
end

function ResourceCenterPluginPkgMgrView:HideHandleButton(index)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Hide()
    end
  end
end

function ResourceCenterPluginPkgMgrView:ShowHandleButton(index, left)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Show()
      bt:SetPoint("left", "ResourceCenterPluginPkgMgrFooterHandleAreaBts", "left", left, 0)
      if name == "ResourceCenterPluginPkgMgrFooterHandleAreaBtsSyn" then
      end
    end
  end
end

function ResourceCenterPluginPkgMgrView:GetSearchInputText()
  local input = getglobal("ResourceCenterPluginPkgMgrTopSearchEdit"):GetText()
  return input
end

function ResourceCenterPluginPkgMgrView:UpdateSearchInput(roleMaxCount, mapMaxCount)
  local input = getglobal("ResourceCenterPluginPkgMgrTopSearchEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("ResourceCenterPluginPkgMgrTopSearchBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
end

function ResourceCenterPluginPkgMgrView:SelectEnter(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function ResourceCenterPluginPkgMgrView:SelectLeave(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function ResourceCenterPluginPkgMgrView:UpdateSelectTop(id)
  if id == nil then
    return
  end
  local txt = self.define.SelectTypeName[id]
  if txt ~= nil then
    getglobal("ResourceCenterPluginPkgMgrTopSelectTopText"):SetText(txt)
    return true
  end
  return false
end

function ResourceCenterPluginPkgMgrView:UpdateSelectContent(CurType, hide)
  if getglobal("ResourceCenterPluginPkgMgrTopSelectContent"):IsShown() or hide == true then
    getglobal("ResourceCenterPluginPkgMgrTopSelectContent"):Hide()
    getglobal("ResourceCenterPluginPkgMgrTopSelectTopIconUp"):Hide()
    getglobal("ResourceCenterPluginPkgMgrTopSelectTopIconDown"):Show()
    getglobal("ResourceCenterPluginPkgMgrTopSelect"):SetHeight(46)
  else
    getglobal("ResourceCenterPluginPkgMgrTopSelectContent"):Show()
    getglobal("ResourceCenterPluginPkgMgrTopSelectTopIconDown"):Hide()
    getglobal("ResourceCenterPluginPkgMgrTopSelectTopIconUp"):Show()
    getglobal("ResourceCenterPluginPkgMgrTopSelect"):SetHeight(self.selectHeight)
    for index = 1, self.define.SelectContentNum do
      local ui = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. index)
      if ui ~= nil and ui:IsShown() then
        if index == CurType then
          self:SelectEnter(index)
        else
          self:SelectLeave(index)
        end
      end
    end
  end
end

function ResourceCenterPluginPkgMgrView:GetKb(num)
  if num == nil then
    return
  end
  num = num / 1024
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    ret = tonumber(string.format("%0.2f", 0.01))
  end
  return ret
end

function ResourceCenterPluginPkgMgrView:GetMb(num)
  if num == nil then
    return
  end
  local orignal = num
  local kb = false
  num = num / 1048576
  local ret = tonumber(string.format("%0.2f", num))
  if ret <= 0 then
    kb = true
    ret = self:GetKb(orignal)
  end
  return ret, kb
end

function ResourceCenterPluginPkgMgrView:GetMbString(num)
  local num, kb = self:GetMb(num)
  if num == nil then
    return GetS(4896) .. "M"
  else
    local str = kb and "kb" or "M"
    return num .. str
  end
end

function ResourceCenterPluginPkgMgrView:SetItem(data, uiName, ItemState, IsTotal)
  function ItemShow(uiName)
    local ui = getglobal(uiName)
    
    if ui then
      ui:Show()
      getglobal(uiName .. "CheckMask"):Hide()
      getglobal(uiName .. "Forbidden"):Hide()
      getglobal(uiName .. "Empty"):Hide()
      getglobal(uiName .. "Use"):Hide()
      getglobal(uiName .. "Tip"):Hide()
      getglobal(uiName .. "RTag"):Hide()
      getglobal(uiName .. "RedDot"):Hide()
      return true
    end
    return false
  end
  
  ItemState = ItemState or {}
  local ui = getglobal(uiName)
  if ItemState.Empty == true then
    if ItemShow(uiName) then
      getglobal(uiName .. "Empty"):Show()
      getglobal(uiName .. "Content"):Hide()
    end
    return false
  else
    if data ~= nil then
      ItemShow(uiName)
      getglobal(uiName .. "Content"):Show()
      local label = getglobal(uiName .. "ContentTopLabel")
      local author = getglobal(uiName .. "ContentTopMessageAuthor")
      local size = getglobal(uiName .. "ContentTopMessageSize")
      local image = getglobal(uiName .. "ContentTopImage")
      local name = getglobal(uiName .. "ContentBottomText")
      local tip = getglobal(uiName .. "Tip")
      local tipText = getglobal(uiName .. "TipText")
      if IsTotal then
        local state = 0
        if data.state == PluginPackageFlag.LOCAL then
          state = 0
        else
          state = data.state
        end
        if data.state2 == PluginPackageFlag.BAN then
          state = data.state2
        end
        if state == nil or state <= 0 or IsTotal ~= true then
          label:Hide()
        else
          label:Show()
          local labelBg = getglobal(uiName .. "ContentTopLabelBg")
          local labelText = getglobal(uiName .. "ContentTopLabelText")
          local bg = self.define.LabelBg[state]
          local text = self.define.LabelIds[state]
          local my_bg = bg or "nil"
          local my_text = text or "nil"
          if bg and text and labelBg and labelText then
            labelBg:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
            labelBg:SetTexUV(bg)
            labelText:SetText(text)
          end
        end
        if state == 0 then
          if data.uploadState == self.define.NetState.failed then
            tip:Show()
            tipText:SetText(GetS(16123))
          elseif data.uploadState == self.define.NetState.doing then
            tip:Show()
            tipText:SetText(GetS(33199))
          else
            tip:Hide()
          end
        else
          tip:Hide()
        end
        if data.export == true and self.define.isLobby ~= ResourceCenterOpenFrom.FromLobby then
          getglobal(uiName .. "Use"):Show()
        end
      else
        label:Hide()
        tip:Hide()
        if data.enable == false then
          getglobal(uiName .. "Forbidden"):Show()
        end
        if data.redExFlag == true then
          getglobal(uiName .. "RTag"):Show()
        else
          getglobal(uiName .. "RTag"):Hide()
        end
        if data.redFlag == true then
          getglobal(uiName .. "RedDot"):Show()
        else
          getglobal(uiName .. "RedDot"):Hide()
        end
      end
      if IsTotal and data.download == 0 and (data.state == PluginPackageFlag.PUBLISHED or data.state == PluginPackageFlag.UPLOADED) then
        image:SetTexture("ui/snap_empty.png")
        name:SetText(GetS(33139))
        author:SetText(GetS(352))
        size:SetText(self:GetMbString(data.size))
        if data.downloadState == self.define.NetState.failed then
          tip:Show()
          tipText:SetText(GetS(12604))
        elseif data.downloadState == self.define.NetState.doing then
          tip:Show()
          tipText:SetText(GetS(12602))
        else
          tip:Hide()
        end
      else
        if data.rootDir then
          image:ReleaseTexture(data.rootDir .. "/icon.png_")
        end
        if data.rootDir and ModEditorMgr:checkFileExist(data.rootDir .. "/icon.png_") then
          image:SetTexture(data.rootDir .. "/icon.png_")
        else
          image:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
        end
        local textname = data.name or GetS(4896)
        if DefMgr then
          textname = DefMgr:filterString(textname, false)
        end
        name:SetText(textname)
        author:SetText(data.author or GetS(352))
        size:SetText(self:GetMbString(data.size))
      end
    else
      ui:Hide()
    end
    return true
  end
end

function ResourceCenterPluginPkgMgrView:SetListItem(data, uiName)
  local label = getglobal(uiName .. "ContentTopLabel")
  local author = getglobal(uiName .. "ContentTopMessageAuthor")
  local size = getglobal(uiName .. "ContentTopMessageSize")
  local image = getglobal(uiName .. "ContentTopImage")
  local name = getglobal(uiName .. "ContentBottomText")
  label:Hide()
  if data.rootDir and ModEditorMgr:checkFileExist(data.rootDir .. "/icon.png_") then
    image:SetTexture(data.rootDir .. "/icon.png_")
  else
    image:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
  end
  local textname = data.name or GetS(4896)
  if DefMgr then
    textname = DefMgr:filterString(textname, false)
  end
  name:SetText(textname)
  author:SetText(data.author or GetS(352))
  size:SetText(self:GetMbString(data.size))
end

function ResourceCenterPluginPkgMgrView:UpdatePage(datas, page, IsTotal, pageNum, curType, maxPage)
  local index = (page - 1) * pageNum + 1
  if index == 0 then
    index = 1
  end
  self:SetPageIndex(page, maxPage)
  local start = IsTotal and 1 or 2
  self.start = start
  for i = 1, self.define.pageNum do
    local data = datas[index]
    local uiName = "ResourceCenterPluginPkgMgrPageItem" .. i
    if IsTotal == false and i == 1 then
      self:SetItem(data, uiName, {Empty = true}, IsTotal)
    else
      self:SetItem(data, uiName, nil, IsTotal)
      index = index + 1
    end
  end
  if IsTotal and #datas <= 0 then
    getglobal("ResourceCenterPluginPkgMgrEmpty"):Show()
    if curType == PluginPackageType.ALL or curType == PluginPackageType.LOCAL then
      getglobal("ResourceCenterPluginPkgMgrEmptyTips"):SetText(GetS(33134))
      if self.define.isLobby == ResourceCenterOpenFrom.FromMap then
        getglobal("ResourceCenterPluginPkgMgrEmptyCreate"):Hide()
      else
        getglobal("ResourceCenterPluginPkgMgrEmptyCreate"):Show()
      end
    else
      getglobal("ResourceCenterPluginPkgMgrEmptyTips"):SetText(GetS(33135))
      getglobal("ResourceCenterPluginPkgMgrEmptyCreate"):Hide()
    end
  else
    getglobal("ResourceCenterPluginPkgMgrEmpty"):Hide()
  end
end

function ResourceCenterPluginPkgMgrView:SetPageIndex(index, maxPage)
  local pageText = tostring(index) .. "/" .. maxPage
  getglobal("ResourceCenterPluginPkgMgrFooterPageIndexText"):SetText(pageText)
end

function ResourceCenterPluginPkgMgrView:CancelBtClick()
  getglobal("ResourceCenterPluginPkgMgrTopBt"):Show()
  getglobal("ResourceCenterPluginPkgMgrTopRightTopButtons"):Hide()
  getglobal("ResourceCenterPluginPkgMgrFooterHandleArea"):Hide()
  getglobal("ResourceCenterPluginPkgMgrFooterHandleAreaBts"):Hide()
  getglobal("ResourceCenterPluginPkgMgrFooterHandleAreaGuide"):Show()
  for index = self.start, self.define.pageNum do
    local ui = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMask")
    if ui then
      ui:Hide()
    end
  end
end

function ResourceCenterPluginPkgMgrView:ManageBtClick()
  getglobal("ResourceCenterPluginPkgMgrTopBt"):Hide()
  getglobal("ResourceCenterPluginPkgMgrTopRightTopButtons"):Show()
  getglobal("ResourceCenterPluginPkgMgrFooterHandleArea"):Show()
  for index = self.start, self.define.pageNum do
    local ui = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMask")
    if ui then
      ui:Show()
      self:ItemUnCheck(index)
    end
  end
end

function ResourceCenterPluginPkgMgrView:ShowCheckMask(index, check)
  local ui = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMask")
  if ui then
    ui:Show()
    if check == true then
      self:ItemCheck(index)
    else
      self:ItemUnCheck(index)
    end
  end
end

function ResourceCenterPluginPkgMgrView:ItemUnCheck(index)
  local unCheck = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Show()
  end
  if check then
    check:Hide()
  end
end

function ResourceCenterPluginPkgMgrView:ItemCheck(index)
  local unCheck = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Hide()
  end
  if check then
    check:Show()
  end
end

function ResourceCenterPluginPkgMgrView:ItemForbidden(index)
  local forbidden = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "Use")
  if use then
    use:Hide()
  end
  if forbidden then
    forbidden:Show()
  end
end

function ResourceCenterPluginPkgMgrView:ItemUse(index)
  local forbidden = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterPluginPkgMgrPageItem" .. index .. "Use")
  if use then
    use:Show()
  end
  if forbidden then
    forbidden:Hide()
  end
end

function ResourceCenterPluginPkgMgrView:SetMessageText1(text)
  getglobal("PluginMessageBoxFrameContentTitle1"):SetText(text)
end

function ResourceCenterPluginPkgMgrView:SetMessageText2(text)
  getglobal("PluginMessageBoxFrameContentTitle2"):SetText(text)
end

function ResourceCenterPluginPkgMgrView:MessageBoxShow()
  getglobal("PluginMessageBoxFrame"):Show()
end

function ResourceCenterPluginPkgMgrView:ResetCellItemData(cellItem, index)
  local cellname = cellItem:GetName()
  self.listData = self.listData or {}
  local data = self.listData[index]
  if data == nil then
    cellItem:Hide()
    return
  else
    self:SetListItem(data, cellname)
  end
  cellItem:SetClientString(data.uuid or "")
end

function ResourceCenterPluginPkgMgrView:UpdatePartCell(tableView, idx, list)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "Plugin" .. list .. "Item" .. uiidx
    if list == "Syn" or list == "Export" then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "PluginShowTemplate3", tableView:GetName())
      local tips = getglobal(cell_name .. "Tips")
      if tips == nil then
        tips = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name .. "Tips", "PluginSynTipsTemplate", "Plugins" .. list .. "ContentBottom")
      end
      if tips then
        tips:SetPoint("topleft", cell_name, "center", 0, 0)
      end
      cell:SetClientUserData(0, idx)
    else
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "PluginShowTemplate2", tableView:GetName())
    end
  else
    cell:Show()
  end
  self:ResetCellItemData(cell, idx)
  return cell
end

function ResourceCenterPluginPkgMgrView:GetPartCellCount()
  return self.SelectNum or 0
end

function ResourceCenterPluginPkgMgrView:HidePluginExport()
  getglobal("PluginsExport"):Hide()
end

function ResourceCenterPluginPkgMgrView:ExportGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 50 + colidx * 268, 0, 258, 200
end

function ResourceCenterPluginPkgMgrView:PluginExport(data, num, export)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("PluginsExport"):Show()
  getglobal("PluginsExportContentBottomListView"):initData(888, line * 200, line, 3)
  if export == true then
    getglobal("PluginsExportContentBottomCover"):Show()
    getglobal("PluginsExportContentBottomJump"):Show()
    getglobal("PluginsExportContentBottomConfirm"):Hide()
    getglobal("PluginsExportContentBottomText"):SetText(GetS(33156))
  else
    getglobal("PluginsExportContentBottomCover"):Hide()
    getglobal("PluginsExportContentBottomJump"):Hide()
    getglobal("PluginsExportContentBottomConfirm"):Show()
    getglobal("PluginsExportContentBottomText"):SetText(GetS(33168))
  end
  getglobal("PluginsExportContentBottomListView"):scrollTo(-1)
end

function ResourceCenterPluginPkgMgrView:HideUploadExport()
  getglobal("PluginsUpload"):Hide()
end

function ResourceCenterPluginPkgMgrView:PluginUpload(data, num)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("PluginsUpload"):Show()
  getglobal("PluginsUploadContentBottomListView"):initData(808, line * 200, line, 3)
  getglobal("PluginsUploadContentBottomDealTick"):Show()
  getglobal("PluginsUploadContentBottomConfirm"):Enable(true)
end

function ResourceCenterPluginPkgMgrView:UploadGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 8 + colidx * 268, 0, 258, 200
end

function ResourceCenterPluginPkgMgrView:HidePluginSyn()
  getglobal("PluginsSyn"):Hide()
end

function ResourceCenterPluginPkgMgrView:SynGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 50 + colidx * 268, 0, 258, 200
end

function ResourceCenterPluginPkgMgrView:PluginSyn(data, num, upload)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("PluginsSyn"):Show()
  getglobal("PluginsSynContentBottomListView"):initData(888, line * 200, line, 3)
  if upload == true then
    getglobal("PluginsSynContentBottomCover"):Hide()
    getglobal("PluginsSynContentBottomSyn"):Show()
    getglobal("PluginsSynContentBottomSynUpload"):Show()
    getglobal("PluginsSynContentBottomText"):SetText(GetS(33183))
  else
    getglobal("PluginsSynContentBottomCover"):Show()
    getglobal("PluginsSynContentBottomSyn"):Hide()
    getglobal("PluginsSynContentBottomSynUpload"):Hide()
    getglobal("PluginsSynContentBottomText"):SetText(GetS(33181))
  end
  getglobal("PluginsSynContentBottomCancel"):Show()
  getglobal("PluginsSynContentBottomListView"):scrollTo(-1)
end

function ResourceCenterPluginPkgMgrView:TipsShow(id, time1, time2, type)
  local pname = "Plugin" .. type .. "Item"
  local frame = getglobal(pname .. id .. "Tips")
  if frame and frame:IsShown() == false then
    frame:Show()
    local frameTime1 = getglobal(pname .. id .. "TipsTime1")
    local frameTime2 = getglobal(pname .. id .. "TipsTime2")
    frameTime1:SetText(GetS(16101) .. ":        " .. self:TransTime(time1))
    frameTime2:SetText(GetS(16100) .. ":     " .. self:TransTime(time2))
  end
end

function ResourceCenterPluginPkgMgrView:TipsHide(id, type)
  local frame = getglobal("Plugin" .. type .. "Item" .. id .. "Tips")
  if frame and frame:IsShown() == true then
    frame:Hide()
  end
end

function ResourceCenterPluginPkgMgrView:TransTime(time)
  local time = os.date("%Y/%m/%d/%H:%M:%S", time)
  return time or ""
end

function ResourceCenterPluginPkgMgrView:AgreentBtOnClick()
  if getglobal("PluginsUploadContentBottomDealTick"):IsShown() then
    getglobal("PluginsUploadContentBottomDealTick"):Hide()
    getglobal("PluginsUploadContentBottomConfirm"):Disable(true)
  else
    getglobal("PluginsUploadContentBottomDealTick"):Show()
    getglobal("PluginsUploadContentBottomConfirm"):Enable(true)
  end
end

function ResourceCenterPluginPkgMgrView:MessageBoxHide()
  getglobal("PluginMessageBoxFrame"):Hide()
end

function ResourceCenterPluginPkgMgrView:InitSelectContent()
  local has = 0
  for index = 1, self.define.SelectContentNum do
    local ui = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. index)
    if ui ~= nil then
      ui:Show()
      local txt = getglobal("ResourceCenterPluginPkgMgrTopSelectContentItem" .. index .. "Text")
      if txt ~= nil and self.define.SelectTypeName[index] ~= nil then
        txt:SetText(self.define.SelectTypeName[index])
        has = has + 1
      else
        ui:Hide()
      end
    end
  end
  self.selectHeight = has * 50 + 46
end

function ResourceCenterPluginPkgMgrView:InitOtherText()
  getglobal("PluginsUploadContentBottomDealTips"):SetText(GetS(16122))
end

function ResourceCenterPluginPkgMgrView:Init(param)
  self.pageNum = 8
  self:InitSelectContent()
  self:InitOtherText()
end

function ResourceCenterPluginPkgMgrView:SetDelBtnState(state)
  local delBtn = self:GetChild("TopSearchDelBtn")
  if state then
    delBtn:Show()
  else
    delBtn:Hide()
  end
end
