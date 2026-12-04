local ModsLibPkgPluginEditCtrl = Class("ModsLibPkgPluginEditCtrl", ClassList.UIBaseCtrl)

function ModsLibPkgPluginEditCtrl:Create(param)
  return ClassList.ModsLibPkgPluginEditCtrl.new(param)
end

function ModsLibPkgPluginEditCtrl:Init(param)
  self.define.titles = {
    GetS(33101),
    GetS(33101),
    GetS(33165)
  }
  self.define.enterType = {
    none = 0,
    sel = 1,
    editBeforeCreate = 2,
    editAfterCreate = 3
  }
  self.define.handleType = {
    none = 0,
    sel = 1,
    preview = 2
  }
  self.define.tabs = {
    {
      index = 1,
      title = GetS(33110),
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
      }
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
      }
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
      }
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
      }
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
      }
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
      }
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
      }
    }
  }
  self.define.tabType = {
    none = 0,
    pkg = 1,
    block = 2,
    actor = 3,
    item = 4,
    recipe = 5,
    smelting = 6,
    plot = 7,
    status = 8
  }
  self.define.keyType = {
    "setting",
    "block",
    "actor",
    "item",
    "craft",
    "furnace",
    "plot",
    "status"
  }
  self.define.help = {
    title = GetS(31045),
    content = GetS(31046)
  }
  self.define.maxSelectPlugin = 200
  self.define.selectPluginIndex = 0
  self.define.isModleMap = false
  self.define.disableSelectMod = {}
end

function ModsLibPkgPluginEditCtrl:Start()
  UITemplateBaseFuncMgr:registerFunc("ModsLibPkgPluginEditHelpBtn", function()
    self:HelpBtnClicked()
  end)
  UITemplateBaseFuncMgr:registerFunc("ModsLibPkgPluginEditCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self.view:InitTabs()
end

function ModsLibPkgPluginEditCtrl:Refresh()
  local IsBeyond = self.model:GetIncomingParam() and self.model:GetIncomingParam().IsBeyond
  if IsBeyond == true then
    MessageBox(4, GetS(33198), function(btn)
    end)
  end
  local worldDesc = AccountManager:getCurWorldDesc()
  if worldDesc and worldDesc.gwid and worldDesc.gwid and (worldDesc.gwid > 0 or worldDesc.gwid > 0) then
    self.define.isModleMap = true
  else
    self.define.isModleMap = false
  end
  local enterType = self.model:GetIncomingParam() and self.model:GetIncomingParam().enterType or self.define.enterType.sel
  self.model:SetEnterType(enterType)
  self.define.disableSelectMod = {}
  if enterType == self.define.enterType.sel then
    self.model:SetHandleType(self.define.handleType.sel)
  elseif enterType == self.define.enterType.editBeforeCreate then
    self.model:SetHandleType(self.define.handleType.preview)
  elseif enterType == self.define.enterType.editAfterCreate then
    local isManaging = self.model:GetIsManaging()
    if isManaging then
      self.model:SetHandleType(self.define.handleType.sel)
    else
      self.model:SetHandleType(self.define.handleType.preview)
    end
  end
  local isTotal = self.model:GetIncomingParam() and self.model:GetIncomingParam().isTotal or false
  self.model:SetIsTotal(isTotal)
  local pkgOwnerType = self.model:GetIncomingParam() and self.model:GetIncomingParam().pkgOwnerType
  self.model:SetOwnerType(pkgOwnerType)
  local pkgState = self.model:GetIncomingParam() and self.model:GetIncomingParam().pkgState
  self.model:SetState(pkgState)
  local pkgData = self.model:GetIncomingParam() and self.model:GetIncomingParam().pkgData
  local pkgDesc = self.model:GetIncomingParam() and self.model:GetIncomingParam().pkgDesc
  self.model:SetPkgData(pkgData, pkgDesc)
  self.model:InitTabPluginInfo()
  self.model:InitEnableStates()
  self.view:UpdateTitle(enterType)
  local isManaging = self.model:GetIsManaging()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  local isTotal = self.model:GetIsTotal()
  local isReadOnly = self.model:GetIsReadOnly()
  self.view:UpdateBottomBtns(enterType, isManaging, selectTabPluginIndexs, isTotal, isReadOnly)
  self:ResetAllBoughtModel()
  local selectTabType = self:GetDefaultSelectTabType()
  self:ChangeTab(selectTabType, true)
  self:RefreshHelpBtn(enterType)
  self:RefreshTabTag(enterType)
  GetInst("ModsLibPkgManager"):SetPluginModify(false)
  self:InitSelectPluginNum()
  GetInst("ModsLibPkgManager"):SetEnterType(enterType)
  self:SaveEditPluginDir(pkgDesc)
  self.define.formMgr = self.model:IsFromMgr()
end

function ModsLibPkgPluginEditCtrl:Reset()
  self.model:Init()
  GetInst("ModsLibPkgManager"):SetEnterType(-1)
end

function ModsLibPkgPluginEditCtrl:ChangeEnterType(enterType)
  self.model:GetIncomingParam().enterType = enterType
  self:Refresh()
end

function ModsLibPkgPluginEditCtrl:ChangeTab(tabType, isFirst)
  local clickTabType = tabType or this:GetClientID()
  local selectTabType = self.model:GetSelectTabType()
  if clickTabType ~= selectTabType then
    UpdateEditorTypeByPkg(clickTabType)
    self.model:SetSelectTabType(clickTabType)
    local enterType = self.model:GetEnterType()
    self.view:UpdateTabs(enterType, clickTabType)
    if clickTabType == self.define.tabType.pkg then
      if isFirst then
        GetInst("UIManager"):Open("ModsLibPkgInfoEdit", {
          enterType = self.model:GetEnterType(),
          pkgDesc = self.model:GetIncomingParam().pkgDesc,
          pkgState = self.model:GetState(),
          isTotal = self.model:GetIsTotal(),
          isFirst = isFirst
        })
      else
        GetInst("UIManager"):Open("ModsLibPkgInfoEdit", {
          enterType = self.model:GetEnterType(),
          pkgState = self.model:GetState(),
          isTotal = self.model:GetIsTotal(),
          isFirst = isFirst
        })
      end
      local list = self.view:GetPluginList()
      if list then
        list:Hide()
      end
    else
      local list = self.view:GetPluginList()
      if list then
        list:Show()
      end
      self.view:UpdatePluginList()
      if GetInst("UIManager"):GetCtrl("ModsLibPkgInfoEdit", "uiCtrlOpenList") then
        GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
      end
    end
  end
end

function ModsLibPkgPluginEditCtrl:RefreshTab()
  local selectTabType = self.model:GetSelectTabType()
  UpdateEditorTypeByPkg(selectTabType)
  local enterType = self.model:GetEnterType()
  self.view:UpdateTabs(enterType, selectTabType)
  if selectTabType == self.define.tabType.pkg then
    if isFirst then
      GetInst("UIManager"):Open("ModsLibPkgInfoEdit", {
        enterType = self.model:GetEnterType(),
        pkgDesc = self.model:GetIncomingParam().pkgDesc,
        pkgState = self.model:GetState(),
        isTotal = self.model:GetIsTotal(),
        isFirst = isFirst
      })
    else
      GetInst("UIManager"):Open("ModsLibPkgInfoEdit", {
        enterType = self.model:GetEnterType(),
        pkgState = self.model:GetState(),
        isTotal = self.model:GetIsTotal(),
        isFirst = isFirst
      })
    end
  else
    self.view:UpdatePluginList()
    if GetInst("UIManager"):GetCtrl("ModsLibPkgInfoEdit", "uiCtrlOpenList") then
      GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
    end
  end
end

function ModsLibPkgPluginEditCtrl:GetDefaultSelectTabType()
  local defaultSelectTabType = self.define.tabType.none
  local enterType = self.model:GetEnterType()
  if enterType == self.define.enterType.sel then
    defaultSelectTabType = self.define.tabType.block
  elseif enterType == self.define.enterType.editBeforeCreate then
    defaultSelectTabType = self.define.tabType.pkg
  elseif enterType == self.define.enterType.editAfterCreate then
    local selectTabType = self.model:GetSelectTabType()
    if selectTabType == self.define.tabType.none then
      defaultSelectTabType = self.define.tabType.pkg
    else
      defaultSelectTabType = selectTabType
    end
  end
  return defaultSelectTabType
end

function ModsLibPkgPluginEditCtrl:ConfirmAddBtnClicked()
  local pluginInfo = self.model:GetSelectTabPluginInfo()
  local isSelected = false
  for k, v in pairs(pluginInfo) do
    for k1, v1 in pairs(v) do
      isSelected = true
      break
    end
    if isSelected then
      break
    end
  end
  if not isSelected then
    ShowGameTipsWithoutFilter(GetS(33213))
    return false
  end
  local originalList = self.model:FormatInfo2RedPointParam(pluginInfo)
  local ret, tmps = inspectSelectMod(originalList)
  if ret == MakeModPacket.Fail then
    local mods = copy_table(pluginInfo)
    local itemname = {}
    for i = 1, #tmps do
      local tabType = tmps[i].orginType + 1
      local id = tmps[i].orginID or 0
      for j = #mods[tabType], 1, -1 do
        if mods[tabType][j].id == id or mods[tabType][j].realID and mods[tabType][j].realID == id then
          table.insert(itemname, "#cFF0000" .. mods[tabType][j].Name)
          table.remove(mods[tabType], j)
          break
        end
      end
    end
    MessageBoxFrameList(GetS(33200), itemname)
    self.model:DisReliantList2SelectedList(tmps)
    self.view:UpdatePluginList()
    return false
  elseif ret == MakeModPacket.Warning then
    local strType = MessageBoxExt(5, GetS(33103))
    if strType == "left" then
    elseif strType == "right" then
      self.model:AddReliantList2SelectedList(tmps)
      self.view:UpdatePluginList()
      return false
    end
  end
  if not GetInst("ModsLibPkgRedPoint"):IsModelExist(originalList) then
    local strType = MessageBoxExt(4, GetS(33231), true)
    if strType == "left" then
      return false
    elseif strType == "right" then
    end
  end
  local shopInfos = GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel(originalList)
  if shopInfos and 0 < #shopInfos then
    local strType = MessageBoxExt(4, GetS(33106), true)
    if strType == "left" then
      return
    elseif strType == "right" then
      sellFlag = false
    end
  end
  local triggerDataList = GetInst("ModsLibPkgVarSelectInterface"):OrganizeDataList()
  if triggerDataList and 0 < #triggerDataList then
    local param = {
      onClose = function()
      end,
      onConfirm = function()
        self.model:SaveSelectTabPluginInfo(true)
        self:ChangeEnterType(self.define.enterType.editBeforeCreate)
      end
    }
    GetInst("UIManager"):Open("ModsLibPkgVarSelect", param)
  else
    self.model:SaveSelectTabPluginInfo(true)
    self:ChangeEnterType(self.define.enterType.editBeforeCreate)
  end
end

function ModsLibPkgPluginEditCtrl:ReSelectBtnClicked()
  self:ChangeEnterType(self.define.enterType.sel)
  self.view:UpdatePluginList()
  local selectTabType = self.model:GetSelectTabType()
  self.view:UpdateTabs(self.define.enterType.sel, selectTabType)
end

function ModsLibPkgPluginEditCtrl:CreateBtnClicked()
  GetInst("UIManager"):GetCtrl("ModsLibPkgInfoEdit"):CreateModslibPkg()
end

function ModsLibPkgPluginEditCtrl:CloseBtnClicked(nType)
  if self.define.formMgr and openType ~= ResourceCenterOpenFrom.FromMap and not self.model:GetIsTotal() then
    GetInst("UIManager"):Close(self.define.uiName)
    GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
    ModEditorMgr:onleaveEditCurrentMod()
    return
  end
  local enterType = self.model:GetEnterType()
  if enterType ~= self.define.enterType.editAfterCreate then
    MessageBox(5, GetS(33126), function(btn)
      if btn == "left" then
      elseif btn == "right" then
        local pluginInfo = self.model:GetSelectTabPluginInfo()
        if enterType == self.define.enterType.sel then
          self.model:SaveSelectTabPluginInfo()
        elseif enterType == self.define.enterType.editBeforeCreate then
          self.model:SavePluginPkgInfo()
        end
      end
      GetInst("UIManager"):Close(self.define.uiName)
      GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
      local list = self.view:GetPluginList()
      if list then
        list:Show()
      end
    end, nil, nil, nil, true)
    GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(33129))
    GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(33128))
  else
    GetInst("UIManager"):GetCtrl("ModsLibPkgInfoEdit"):SaveModslibPkg(true)
    ModEditorMgr:onleaveEditCurrentMod()
  end
end

function ModsLibPkgPluginEditCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = self.define.help.title,
    textContent = self.define.help.content
  })
end

function ModsLibPkgPluginEditCtrl:PluginBtnClicked()
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  if self.define.formMgr and opentype ~= ResourceCenterOpenFrom.FromMap and not self.model:GetIsTotal() then
    ShowGameTipsWithoutFilter(GetS(36004))
    return
  end
  local enterType = self.model:GetEnterType()
  if enterType ~= self.define.enterType.sel then
    local isReadOnly = self.model:GetIsReadOnly()
    if not isReadOnly or IsUserOuterChecker(AccountManager:getUin()) then
      local pluginIndex = this:GetClientID() + 1
      local selectTabType = self.model:GetSelectTabType()
      local pluginDef = self.model:GetCompletePluginInfo(selectTabType, pluginIndex)
      local paketuuid
      local pkgDesc = self.model:GetIncomingParam().pkgDesc
      if pkgDesc then
        paketuuid = pkgDesc.uuid
      end
      SetSingleEditorFrame(self.define.keyType[selectTabType], pluginDef, false, self.model:GetIsTotal(), paketuuid)
      self.define.selectPluginIndex = pluginIndex
    else
      ShowGameTipsWithoutFilter(GetS(33172))
    end
  end
end

function ModsLibPkgPluginEditCtrl:PluginSelBtnClicked()
  local index = this:GetParentFrame():GetClientID() + 1
  local cell = this:GetParentFrame()
  if cell then
    local selectTabType = self.model:GetSelectTabType()
    local disable = false
    if self.define.disableSelectMod[selectTabType] then
      disable = self.define.disableSelectMod[selectTabType][index] or false
    end
    local selectState = false
    if disable == false then
      self.model:SetSelectTabPluginIndexs(index)
      local selectTabPluginIndexs = self.model:GetSelectTabPluginIndexs()
      if selectTabPluginIndexs and selectTabPluginIndexs[index] then
        selectState = true
      end
    else
      ShowGameTips(GetS(33225), 3)
    end
    local handleType = self.model:GetHandleType()
    self.view:UpdatePluginSelectState(cell, selectState, handleType, disable)
  end
  local enterType = self.model:GetEnterType()
  local isManaging = self.model:GetIsManaging()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  local isTotal = self.model:GetIsTotal()
  local isReadOnly = self.model:GetIsReadOnly()
  self.view:UpdateBottomBtns(enterType, isManaging, selectTabPluginIndexs, isTotal, isReadOnly)
  if self.define.isOverMaxSelectNum then
    ShowGameTips(GetS(33194))
  end
end

function ModsLibPkgPluginEditCtrl:ManagerBtnClicked()
  local isManaging = self.model:GetIsManaging()
  self.model:SetIsManaging(not isManaging)
  self:Refresh()
  self.view:UpdatePluginList()
end

function ModsLibPkgPluginEditCtrl:SaveBtnClicked()
  GetInst("UIManager"):GetCtrl("ModsLibPkgInfoEdit"):SaveModslibPkg()
end

function ModsLibPkgPluginEditCtrl:EnableBtnClicked()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  for k, v in pairs(selectTabPluginIndexs) do
    for k2, v2 in pairs(v) do
      if v2 then
        self.model:SetTabPluginEnableState(k2, k, true)
      end
    end
  end
  self.view:UpdatePluginList()
  self:PopEnterGameView(33187)
end

function ModsLibPkgPluginEditCtrl:DisableBtnClicked()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  for k, v in pairs(selectTabPluginIndexs) do
    for k2, v2 in pairs(v) do
      if v2 then
        self.model:SetTabPluginEnableState(k2, k, false)
      end
    end
  end
  self.view:UpdatePluginList()
  self:PopEnterGameView(33188)
end

function ModsLibPkgPluginEditCtrl:PopEnterGameView(stringId)
  if not ResourceCenterIsInMap() then
    return
  end
  MessageBox(5, GetS(stringId), function(btn)
    if btn == "left" then
    elseif btn == "right" and ClientCurGame:isInGame() then
      local uuid = self.model:GetIncomingParam().pkgDesc.uuid
      local disablePluginIds = self.model:GetDisablePluginIds()
      local strdataArr = JSON:encode({data = disablePluginIds})
      ModEditorMgr:resetDisableIDListFile(strdataArr, uuid)
      GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
      GetInst("UIManager"):Close(self.define.uiName)
      GetInst("UIManager"):Close("ModsLibPkgInfoEdit")
      EnterMainMenuInfo.ReLoadGame = {}
      EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
      HideUI2GoMainMenu()
      GetClientGameManagerPtr():gotoGame("MainMenuStage")
    end
  end)
  GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(33154))
  GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(4102))
end

function ModsLibPkgPluginEditCtrl:UpdatePluginCell(index)
  local selectTabType = self.model:GetSelectTabType()
  local tabPluginInfo = self.model:GetTabPluginInfo(selectTabType)
  local handleType = self.model:GetHandleType()
  local selectTabPluginIndexs = self.model:GetSelectTabPluginIndexs()
  local enterType = self.model:GetEnterType()
  local enableStates = self.model:GetTabPluginEnableStates()[selectTabType]
  local paketuuid
  if self.model:GetIncomingParam().pkgDesc then
    paketuuid = self.model:GetIncomingParam().pkgDesc.uuid
  end
  local dislist = self.define.disableSelectMod[selectTabType] or {}
  return self.view:UpdatePluginCell(index, tabPluginInfo, selectTabPluginIndexs, handleType, selectTabType, enableStates, paketuuid, enterType, dislist)
end

function ModsLibPkgPluginEditCtrl:GetPluginCellCount()
  local selectTabType = self.model:GetSelectTabType()
  local pluginInfo = self.model:GetTabPluginInfo(selectTabType)
  local count = pluginInfo and #pluginInfo or 0
  return count
end

function ModsLibPkgPluginEditCtrl:GetPluginCellSize(index)
  local colIndex = math.mod(index, 8)
  local width = self.view:GetListRealSize()
  local offsetX = math.floor((width - 1032) / 2)
  return offsetX + 130 * colIndex, 10, 122, 152
end

function ModsLibPkgPluginEditList_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit"):UpdatePluginCell(index)
end

function ModsLibPkgPluginEditList_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit"):GetPluginCellCount()
end

function ModsLibPkgPluginEditList_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("ModsLibPkgPluginEdit"):GetPluginCellSize(index)
end

function ModsLibPkgPluginEditList_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function ModsLibPkgPluginEditCtrl:RefreshHelpBtn(enterType)
  if enterType == self.define.enterType.editAfterCreate then
    self.define.help.title = GetS(33175)
    self.define.help.content = GetS(33176)
  elseif enterType == self.define.enterType.editBeforeCreate or enterType == self.define.enterType.sel then
    self.define.help.title = GetS(33173)
    self.define.help.content = GetS(33174)
  end
end

function ModsLibPkgPluginEditCtrl:RefreshTabTag(enterType, tabIndex)
  local paketuuid
  if self.model:GetIncomingParam().pkgDesc then
    paketuuid = self.model:GetIncomingParam().pkgDesc.uuid
  end
  if tabIndex then
    tabIndex = self.model:GetSelectTabType()
    self:ResetAllBoughtModel(tabIndex)
    self.view:UpdatePluginList()
    local pluginInfo = self.model:GetTabPluginInfo(tabIndex)
    self.view:RefreshTabTag(pluginInfo, tabIndex, paketuuid, enterType)
    return
  end
  for index = 1, #self.define.tabs do
    local pluginInfo = self.model:GetTabPluginInfo(index)
    self.view:RefreshTabTag(pluginInfo, index, paketuuid, enterType)
  end
end

function ModsLibPkgPluginEditCtrl:ResetAllBoughtModel(tabIndex)
  local pluginInfo = {}
  local count = tabIndex or #self.define.tabs
  for index = 2, count do
    local pluginInfoTemp = self.model:GetTabPluginInfo(index)
    if pluginInfoTemp and 0 < #pluginInfoTemp then
      for i = 1, #pluginInfoTemp do
        pluginInfoTemp[i].sType = index - 1
        pluginInfoTemp[i].id = pluginInfoTemp[i].ID
        table.insert(pluginInfo, pluginInfoTemp[i])
      end
    end
  end
  return GetInst("ModsLibPkgRedPoint"):FindAllBoughtModel(pluginInfo)
end

function ModsLibPkgPluginEditCtrl:InitSelectPluginNum()
  local selectNum = 0
  local selects = self.model:GetAllSelectTabPluginIndexs()
  for key, value in pairs(selects) do
    for key2, value2 in pairs(value) do
      if value2 then
        selectNum = selectNum + 1
      end
    end
  end
  self.model:SetSelectPluginNum(selectNum)
  self.define.isOverMaxSelectNum = false
end

function ModsLibPkgPluginEditCtrl:IsEditAfterCreate()
  return self.model:GetIncomingParam().enterType == self.define.enterType.editAfterCreate
end

function ModsLibPkgPluginEditCtrl:GetEnterType()
  return self.model:GetEnterType()
end

function ModsLibPkgPluginEditCtrl:SetTabDataByType()
  local selectTabType = self.model:GetSelectTabType()
  self.model:SetTabDataByType(selectTabType, self.define.selectPluginIndex)
end

function ModsLibPkgPluginEditCtrl:isEnable(pItemID)
  return self.model:isEnable(pItemID)
end

function ModsLibPkgPluginEditCtrl:SaveEditPluginDir(pluginDesc)
  if self.model:GetEnterType() == self.define.enterType.editAfterCreate then
    GetInst("ModsLibPkgManager"):SaveEditPluginDir(pluginDesc.rootDir)
  end
end

function ModsLibPkgPluginEditCtrl:GetSelectPluginNum()
  return self.model:GetSelectPluginNum()
end

function ModsLibPkgPluginEditCtrl:updateSelectMod(modlist)
  self.model:resetModinfo(modlist)
  self.model:SetSelectTabType(self.define.tabType.none)
  self:ChangeTab(self.define.tabType.none)
end
