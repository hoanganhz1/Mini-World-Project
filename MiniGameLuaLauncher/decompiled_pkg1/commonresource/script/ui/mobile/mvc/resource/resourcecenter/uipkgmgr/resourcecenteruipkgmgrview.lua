local ResourceCenterUIPkgMgrView = Class("ResourceCenterUIPkgMgrView", ClassList.UIBaseView)

function ResourceCenterUIPkgMgrView:Create(param)
  return ClassList.ResourceCenterUIPkgMgrView.new(param)
end

function ResourceCenterUIPkgMgrView:ShowBts(states)
  self:HideAllHandleButtons()
  getglobal("ResourceCenterUIPkgMgrFooterHandleAreaBts"):Show()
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
    getglobal("ResourceCenterUIPkgMgrFooterHandleAreaGuide"):Hide()
  else
    getglobal("ResourceCenterUIPkgMgrFooterHandleAreaGuide"):Show()
  end
end

function ResourceCenterUIPkgMgrView:HideAllHandleButtons()
  for index = 1, self.define.HandleBtNum do
    self:HideHandleButton(index)
  end
end

function ResourceCenterUIPkgMgrView:HideHandleButton(index)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Hide()
    end
  end
end

function ResourceCenterUIPkgMgrView:ShowHandleButton(index, left)
  local name = self.define.HandleBtNames[index]
  if name then
    local bt = getglobal(name)
    if bt then
      bt:Show()
      bt:SetPoint("left", "ResourceCenterUIPkgMgrFooterHandleAreaBts", "left", left, 0)
      if name == "ResourceCenterUIPkgMgrFooterHandleAreaBtsSyn" then
      end
    end
  end
end

function ResourceCenterUIPkgMgrView:GetSearchInputText()
  local input = getglobal("ResourceCenterUIPkgMgrTopSearchEdit"):GetText()
  return input
end

function ResourceCenterUIPkgMgrView:UpdateSearchInput(roleMaxCount, mapMaxCount)
  local input = getglobal("ResourceCenterUIPkgMgrTopSearchEdit"):GetText()
  if input == nil or input == "" then
    ShowGameTips(GetS(21739), 3)
    return
  end
  input = LuaReomve(input, " ")
  input = LuaReomve(input, "\r")
  input = LuaReomve(input, "\n")
  if CheckFilterString(input) and not getglobal("ResourceCenterUIPkgMgrTopSearchBtn"):IsShown() then
    return
  end
  if not CanUseNet() then
    return
  end
end

function ResourceCenterUIPkgMgrView:SelectEnter(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function ResourceCenterUIPkgMgrView:SelectLeave(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function ResourceCenterUIPkgMgrView:UpdateSelectTop(id)
  if id == nil then
    return
  end
  local txt = self.define.SelectTypeName[id]
  if txt ~= nil then
    getglobal("ResourceCenterUIPkgMgrTopSelectTopText"):SetText(txt)
    return true
  end
  return false
end

function ResourceCenterUIPkgMgrView:UpdateSelectContent(CurType, hide)
  if getglobal("ResourceCenterUIPkgMgrTopSelectContent"):IsShown() or hide == true then
    getglobal("ResourceCenterUIPkgMgrTopSelectContent"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopSelectTopIconUp"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopSelectTopIconDown"):Show()
    getglobal("ResourceCenterUIPkgMgrTopSelect"):SetHeight(46)
  else
    getglobal("ResourceCenterUIPkgMgrTopSelectContent"):Show()
    getglobal("ResourceCenterUIPkgMgrTopSelectTopIconDown"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopSelectTopIconUp"):Show()
    getglobal("ResourceCenterUIPkgMgrTopSelect"):SetHeight(self.selectHeight)
    for index = 1, self.define.SelectContentNum do
      local ui = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. index)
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

function ResourceCenterUIPkgMgrView:OrderEnter(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Show()
    end
    local txt = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(255, 255, 255)
    end
  end
end

function ResourceCenterUIPkgMgrView:OrderLeave(id)
  if id == nil then
    return
  end
  local ui = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id)
  if ui then
    local enter = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id .. "EnterBg")
    if enter ~= nil then
      enter:Hide()
    end
    local txt = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. id .. "Text")
    if txt ~= nil then
      txt:SetTextColor(185, 185, 185)
    end
  end
end

function ResourceCenterUIPkgMgrView:UpdateOrderTop(id)
  if id == nil then
    return
  end
  local txt = self.define.OrderTypeName[id]
  if txt ~= nil then
    getglobal("ResourceCenterUIPkgMgrTopOrderTopText"):SetText(txt)
    return true
  end
  return false
end

function ResourceCenterUIPkgMgrView:UpdateOrderContent(CurType, hide)
  if getglobal("ResourceCenterUIPkgMgrTopOrderContent"):IsShown() or hide == true then
    getglobal("ResourceCenterUIPkgMgrTopOrderContent"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopOrderTopIconUp"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopOrderTopIconDown"):Show()
    getglobal("ResourceCenterUIPkgMgrTopOrder"):SetHeight(46)
  else
    getglobal("ResourceCenterUIPkgMgrTopOrderContent"):Show()
    getglobal("ResourceCenterUIPkgMgrTopOrderTopIconDown"):Hide()
    getglobal("ResourceCenterUIPkgMgrTopOrderTopIconUp"):Show()
    getglobal("ResourceCenterUIPkgMgrTopOrder"):SetHeight(self.orderHeight)
    for index = 1, self.define.OrderContentNum do
      local ui = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. index)
      if ui ~= nil and ui:IsShown() then
        if index == CurType then
          self:OrderEnter(index)
        else
          self:OrderLeave(index)
        end
      end
    end
  end
end

function ResourceCenterUIPkgMgrView:GetKb(num)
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

function ResourceCenterUIPkgMgrView:GetMb(num)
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

function ResourceCenterUIPkgMgrView:GetMbString(num)
  local num, kb = self:GetMb(num)
  if num == nil then
    return GetS(4896) .. "M"
  else
    local str = kb and "kb" or "M"
    return num .. str
  end
end

function ResourceCenterUIPkgMgrView:SetItem(data, uiName, ItemState, IsTotal)
  local function ItemShow(uiName)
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
      local labelBg = getglobal(uiName .. "ContentTopLabelBg")
      local labelText = getglobal(uiName .. "ContentTopLabelText")
      local author = getglobal(uiName .. "ContentTopMessageAuthor")
      local size = getglobal(uiName .. "ContentTopMessageSize")
      local image = getglobal(uiName .. "ContentTopImage")
      local name = getglobal(uiName .. "ContentBottomText")
      local tip = getglobal(uiName .. "Tip")
      local tipText = getglobal(uiName .. "TipText")
      tip:Hide()
      image:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
      if gFunc_isFileExist(data.img) then
        image:ReleaseTexture(data.img)
        image:SetTexture(data.img)
      end
      local textname = data.name or GetS(4896)
      if DefMgr then
        textname = DefMgr:filterString(textname)
      end
      name:SetText(textname)
      author:SetText(data.author or GetS(352))
      size:SetText(self:GetMbString(data.size))
      if data.uitype == 1 then
        label:Show()
        labelBg:SetTexUV("label_information_green")
        labelText:SetText(GetS(101017))
      elseif data.uitype == 2 then
        label:Show()
        labelBg:SetTexUV("label_information_download")
        labelText:SetText(GetS(101016))
      else
        label:Hide()
      end
      label:Hide()
      if IsTotal and data.export == true and self.define.isLobby ~= ResourceCenterOpenFrom.FromLobby then
        getglobal(uiName .. "Use"):Show()
      end
    else
      ui:Hide()
    end
    return true
  end
end

function ResourceCenterUIPkgMgrView:SetListItem(data, uiName)
  local label = getglobal(uiName .. "ContentTopLabel")
  local labelBg = getglobal(uiName .. "ContentTopLabelBg")
  local labelText = getglobal(uiName .. "ContentTopLabelText")
  local author = getglobal(uiName .. "ContentTopMessageAuthor")
  local size = getglobal(uiName .. "ContentTopMessageSize")
  local image = getglobal(uiName .. "ContentTopImage")
  local name = getglobal(uiName .. "ContentBottomText")
  image:SetTexture("ui/mobile/texture0/bigtex/cjk_tydt02.png")
  if gFunc_isFileExist(data.img) then
    image:ReleaseTexture(data.img)
    image:SetTexture(data.img)
  end
  local textname = data.name or GetS(4896)
  if DefMgr then
    textname = DefMgr:filterString(textname)
  end
  name:SetText(textname)
  author:SetText(data.author or GetS(352))
  size:SetText(self:GetMbString(data.size))
  if data.uitype == 1 then
    label:Show()
    labelBg:SetTexUV("label_information_green")
    labelText:SetText(GetS(101017))
  elseif data.uitype == 2 then
    label:Show()
    labelBg:SetTexUV("label_information_download")
    labelText:SetText(GetS(101016))
  else
    label:Hide()
  end
  label:Hide()
end

function ResourceCenterUIPkgMgrView:UpdatePage(datas, page, IsTotal, pageNum, curType, maxPage)
  local index = (page - 1) * pageNum + 1
  if index == 0 then
    index = 1
  end
  self:SetPageIndex(page, maxPage)
  local start = IsTotal and 1 or 2
  self.start = start
  for i = 1, self.define.pageNum do
    local data = datas[index]
    local uiName = "ResourceCenterUIPkgMgrPageItem" .. i
    if IsTotal == false and i == 1 then
      self:SetItem(data, uiName, {Empty = true}, IsTotal)
    else
      self:SetItem(data, uiName, nil, IsTotal)
      index = index + 1
    end
  end
  if IsTotal and #datas <= 0 then
    getglobal("ResourceCenterUIPkgMgrEmpty"):Show()
    if curType == UIPackageType.ALL or curType == UIPackageType.LOCAL then
      getglobal("ResourceCenterUIPkgMgrEmptyTips"):SetText(GetS(101002))
      getglobal("ResourceCenterUIPkgMgrEmptyCreate"):Hide()
    else
      getglobal("ResourceCenterUIPkgMgrEmptyCreate"):Hide()
    end
  else
    getglobal("ResourceCenterUIPkgMgrEmpty"):Hide()
  end
end

function ResourceCenterUIPkgMgrView:SetPageIndex(index, maxPage)
  local pageText = tostring(index) .. "/" .. maxPage
  getglobal("ResourceCenterUIPkgMgrFooterPageIndexText"):SetText(pageText)
end

function ResourceCenterUIPkgMgrView:UpdateCheckNum(num)
  getglobal("ResourceCenterUIPkgMgrFooterHandleAreaSelect"):SetText("#c515555\233\128\137\228\184\173:#n#cff0000" .. num)
end

function ResourceCenterUIPkgMgrView:CancelBtClick()
  getglobal("ResourceCenterUIPkgMgrTopBt"):Show()
  getglobal("ResourceCenterUIPkgMgrTopRightTopButtons"):Hide()
  getglobal("ResourceCenterUIPkgMgrFooterHandleArea"):Hide()
  getglobal("ResourceCenterUIPkgMgrFooterHandleAreaBts"):Hide()
  getglobal("ResourceCenterUIPkgMgrFooterHandleAreaGuide"):Show()
  for index = self.start, self.define.pageNum do
    local ui = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMask")
    if ui then
      ui:Hide()
    end
    local label = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "ContentTopLabel")
    if label then
      label:Show()
    end
    label:Hide()
  end
end

function ResourceCenterUIPkgMgrView:ManageBtClick()
  getglobal("ResourceCenterUIPkgMgrTopBt"):Hide()
  getglobal("ResourceCenterUIPkgMgrTopRightTopButtons"):Show()
  getglobal("ResourceCenterUIPkgMgrFooterHandleArea"):Show()
  for index = self.start, self.define.pageNum do
    local ui = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMask")
    if ui then
      ui:Show()
      self:ItemUnCheck(index)
    end
    local label = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "ContentTopLabel")
    if label then
      label:Hide()
    end
  end
end

function ResourceCenterUIPkgMgrView:ShowCheckMask(index, check)
  local ui = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMask")
  if ui then
    ui:Show()
    if check == true then
      self:ItemCheck(index)
    else
      self:ItemUnCheck(index)
    end
  end
end

function ResourceCenterUIPkgMgrView:ItemUnCheck(index)
  local unCheck = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Show()
  end
  if check then
    check:Hide()
  end
end

function ResourceCenterUIPkgMgrView:ItemCheck(index)
  local unCheck = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMaskUnCheckBt")
  local check = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "CheckMaskCheckBt")
  if unCheck then
    unCheck:Hide()
  end
  if check then
    check:Show()
  end
end

function ResourceCenterUIPkgMgrView:ItemForbidden(index)
  local forbidden = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "Use")
  if use then
    use:Hide()
  end
  if forbidden then
    forbidden:Show()
  end
end

function ResourceCenterUIPkgMgrView:ItemUse(index)
  local forbidden = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "Forbidden")
  local use = getglobal("ResourceCenterUIPkgMgrPageItem" .. index .. "Use")
  if use then
    use:Show()
  end
  if forbidden then
    forbidden:Hide()
  end
end

function ResourceCenterUIPkgMgrView:SetMessageText1(text)
  getglobal("UIMessageBoxFrameContentTitle1"):SetText(text)
end

function ResourceCenterUIPkgMgrView:SetMessageText2(text)
  getglobal("UIMessageBoxFrameContentTitle2"):SetText(text)
end

function ResourceCenterUIPkgMgrView:MessageBoxShow()
  getglobal("UIMessageBoxFrame"):Show()
end

function ResourceCenterUIPkgMgrView:ResetCellItemData(cellItem, index)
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

function ResourceCenterUIPkgMgrView:UpdatePartCell(tableView, idx, list)
  local cell, uiidx = tableView:dequeueCell(0)
  if not cell then
    local cell_name = "UI" .. list .. "Item" .. uiidx
    if list == "Syn" or list == "Export" then
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "UIShowTemplate3", tableView:GetName())
      local tips = getglobal(cell_name .. "Tips")
      if tips == nil then
        tips = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name .. "Tips", "UISynTipsTemplate", "UIs" .. list .. "ContentBottom")
      end
      if tips then
        tips:SetPoint("topleft", cell_name, "center", 0, 0)
      end
      cell:SetClientUserData(0, idx)
    else
      cell = UIFrameMgr:CreateFrameByTemplate("Frame", cell_name, "UIShowTemplate2", tableView:GetName())
    end
  else
    cell:Show()
  end
  self:ResetCellItemData(cell, idx)
  return cell
end

function ResourceCenterUIPkgMgrView:GetPartCellCount()
  return self.SelectNum or 0
end

function ResourceCenterUIPkgMgrView:HideUIExport()
  getglobal("UIsExport"):Hide()
end

function ResourceCenterUIPkgMgrView:ExportGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 50 + colidx * 268, 0, 258, 200
end

function ResourceCenterUIPkgMgrView:UIExport(data, num, export)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("UIsExport"):Show()
  getglobal("UIsExportContentBottomListView"):initData(888, line * 200, line, 3)
  if export == true then
    getglobal("UIsExportContentBottomCover"):Show()
    getglobal("UIsExportContentBottomJump"):Show()
    getglobal("UIsExportContentBottomConfirm"):Hide()
    getglobal("UIsExportContentBottomText"):SetText(GetS(101006))
  else
    getglobal("UIsExportContentBottomCover"):Hide()
    getglobal("UIsExportContentBottomJump"):Hide()
    getglobal("UIsExportContentBottomConfirm"):Show()
    getglobal("UIsExportContentBottomText"):SetText(GetS(33168))
  end
  getglobal("UIsExportContentBottomListView"):scrollTo(-1)
end

function ResourceCenterUIPkgMgrView:HideUploadExport()
  getglobal("UIsUpload"):Hide()
end

function ResourceCenterUIPkgMgrView:UIUpload(data, num)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("UIsUpload"):Show()
  getglobal("UIsUploadContentBottomListView"):initData(808, line * 200, line, 3)
  getglobal("UIsUploadContentBottomDealTick"):Show()
  getglobal("UIsUploadContentBottomConfirm"):Enable(true)
end

function ResourceCenterUIPkgMgrView:UploadGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 8 + colidx * 268, 0, 258, 200
end

function ResourceCenterUIPkgMgrView:HideUISyn()
  getglobal("UIsSyn"):Hide()
end

function ResourceCenterUIPkgMgrView:SynGetPartCellSize(index)
  local colidx = math.mod(index, 3)
  return 50 + colidx * 268, 0, 258, 200
end

function ResourceCenterUIPkgMgrView:UISyn(data, num, upload)
  self.listData = data
  self.SelectNum = num
  local line = math.ceil(num / 3) + 1
  getglobal("UIsSyn"):Show()
  getglobal("UIsSynContentBottomListView"):initData(888, line * 200, line, 3)
  if upload == true then
    getglobal("UIsSynContentBottomCover"):Hide()
    getglobal("UIsSynContentBottomSyn"):Show()
    getglobal("UIsSynContentBottomSynUpload"):Show()
    getglobal("UIsSynContentBottomText"):SetText(GetS(33183))
  else
    getglobal("UIsSynContentBottomCover"):Show()
    getglobal("UIsSynContentBottomSyn"):Hide()
    getglobal("UIsSynContentBottomSynUpload"):Hide()
    getglobal("UIsSynContentBottomText"):SetText(GetS(101005))
  end
  getglobal("UIsSynContentBottomCancel"):Show()
  getglobal("UIsSynContentBottomListView"):scrollTo(-1)
end

function ResourceCenterUIPkgMgrView:TipsShow(id, time1, time2, type)
  local pname = "UI" .. type .. "Item"
  local frame = getglobal(pname .. id .. "Tips")
  if frame and frame:IsShown() == false then
    frame:Show()
    local frameTime1 = getglobal(pname .. id .. "TipsTime1")
    local frameTime2 = getglobal(pname .. id .. "TipsTime2")
    frameTime1:SetText(GetS(16101) .. ":        " .. self:TransTime(time1))
    frameTime2:SetText(GetS(16100) .. ":     " .. self:TransTime(time2))
  end
end

function ResourceCenterUIPkgMgrView:TipsHide(id, type)
  local frame = getglobal("UI" .. type .. "Item" .. id .. "Tips")
  if frame and frame:IsShown() == true then
    frame:Hide()
  end
end

function ResourceCenterUIPkgMgrView:TransTime(time)
  local time = os.date("%Y/%m/%d/%H:%M:%S", time)
  return time or ""
end

function ResourceCenterUIPkgMgrView:AgreentBtOnClick()
  if getglobal("UIsUploadContentBottomDealTick"):IsShown() then
    getglobal("UIsUploadContentBottomDealTick"):Hide()
    getglobal("UIsUploadContentBottomConfirm"):Disable(true)
  else
    getglobal("UIsUploadContentBottomDealTick"):Show()
    getglobal("UIsUploadContentBottomConfirm"):Enable(true)
  end
end

function ResourceCenterUIPkgMgrView:MessageBoxHide()
  getglobal("UIMessageBoxFrame"):Hide()
end

function ResourceCenterUIPkgMgrView:InitSelectContent()
  local has = 0
  for index = 1, self.define.SelectContentNum do
    local ui = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. index)
    if ui ~= nil then
      ui:Show()
      local txt = getglobal("ResourceCenterUIPkgMgrTopSelectContentItem" .. index .. "Text")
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

function ResourceCenterUIPkgMgrView:InitOrderContent()
  local has = 0
  for index = 1, self.define.OrderContentNum do
    local ui = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. index)
    if ui ~= nil then
      ui:Show()
      local txt = getglobal("ResourceCenterUIPkgMgrTopOrderContentItem" .. index .. "Text")
      if txt ~= nil and self.define.OrderTypeName[index] ~= nil then
        txt:SetText(self.define.OrderTypeName[index])
        has = has + 1
      else
        ui:Hide()
      end
    end
  end
  self.orderHeight = has * 50 + 46
end

function ResourceCenterUIPkgMgrView:InitOtherText()
  getglobal("UIsUploadContentBottomDealTips"):SetText(GetS(16122))
end

function ResourceCenterUIPkgMgrView:Init(param)
  self.pageNum = 8
  self:InitOrderContent()
  self:InitOtherText()
end

function ResourceCenterUIPkgMgrView:SetDelBtnState(state)
  local delBtn = self:GetChild("TopSearchDelBtn")
  if state then
    delBtn:Show()
  else
    delBtn:Hide()
  end
end
