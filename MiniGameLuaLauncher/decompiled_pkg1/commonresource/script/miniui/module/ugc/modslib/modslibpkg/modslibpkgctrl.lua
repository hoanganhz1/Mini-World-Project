local ModsLibPkgCtrl = ClassEx("ModsLibPkgCtrl", ClassList.UIBaseCtrl)

function ModsLibPkgCtrl:Create(param)
  return ClassList.ModsLibPkgCtrl.new(param)
end

function ModsLibPkgCtrl:Init(param)
  self.super:Init(param)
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
  self.define.firstTabIndex = 1
  self.define.tabNum = #self.define.tabs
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
  self.msgHandler = GetInst("UgcMsgHandler"):GetGameUI()
  self.define.uin = AccountManager:getUin()
  self.define.flag = false
  self.define.frameList = {}
  self.importClick = false
end

function ModsLibPkgCtrl:Start()
  self.super:Start()
  self:RegisterEvents()
end

function ModsLibPkgCtrl:RegisterEvents()
  self.eventData = self:GetEvents()
  self.msgHandler:regByEventTab(self.eventData)
end

function ModsLibPkgCtrl:UnRegisterEvents()
  self.msgHandler:unregByEventTab(self.eventData)
end

function ModsLibPkgCtrl:GetEvents()
  local events = {}
  return events
end

function ModsLibPkgCtrl:RegisterUIEvents()
  local miniUIEventDispatcher = GetInst("MiniUIEventDispatcher")
  if miniUIEventDispatcher then
    miniUIEventDispatcher:addEventListener(self.view.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.helpBtn, UIEventType_Click, function(obj, context)
      self:HelpBtnClicked()
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.tableList, "GList.itemRenderer", function(comp, idx, obj)
      if self.view.TableListItemRenderer then
        self.view:TableListItemRenderer(self.model:GetEnterType(), comp, idx, obj)
      end
    end)
    miniUIEventDispatcher:addEventListener(self.view.tableList, UIEventType_ClickItem, function(obj, context)
      if self.ChangeTab then
        local index = self.view.tableList:getSelectedIndex() + self.define.firstTabIndex
        self:ChangeTab(index)
      end
    end)
    GetInst("MiniUIComponents"):setCallback(self.view.pluginList, "GList.itemRenderer", function(comp, idx, obj)
      if self.UpdatePluginCell then
        local selBtn = obj:getChild("Sel")
        local btn = tolua.cast(selBtn, "miniui.GButton")
        if not tolua.isnull(btn) then
          btn:addClickListener(function(context)
            self:PluginSelBtnClicked(idx, obj)
            context:stopPropagation()
          end, 101)
        end
        self:UpdatePluginCell(idx, obj)
      end
    end)
    miniUIEventDispatcher:addEventListener(self.view.pluginList, UIEventType_ClickItem, function(obj, context)
      if self.PluginBtnClicked then
        local index = self.view.pluginList:getSelectedIndex() + 1
        self:PluginBtnClicked(index)
      end
    end)
    miniUIEventDispatcher:addEventListener(self.view.confirmAddBtn, UIEventType_Click, function(obj, context)
      threadpool:work(function()
        self:ConfirmAddBtnClicked()
      end)
    end)
    miniUIEventDispatcher:addEventListener(self.view.reSelectBtn, UIEventType_Click, function(obj, context)
      self:ReSelectBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.reSelectBtn_infoEdit, UIEventType_Click, function(obj, context)
      self:ReSelectBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.createBtn, UIEventType_Click, function(obj, context)
      self:CreateBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveBtn, UIEventType_Click, function(obj, context)
      self:SaveBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.managerBtn, UIEventType_Click, function(obj, context)
      self:ManagerBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.enableBtn, UIEventType_Click, function(obj, context)
      self:EnableBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.disableBtn, UIEventType_Click, function(obj, context)
      self:DisableBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.disableBtn, UIEventType_Click, function(obj, context)
      self:DisableBtnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.editSwitch, UIEventType_Click, function(obj, context)
      self:OpenEditorOnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.descMask, UIEventType_Click, function(obj, context)
      self:MaskDescOnClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.camera, UIEventType_Click, function(obj, context)
      self:ShowMapCameraOnClicked()
    end)
    miniUIEventDispatcher:addEventListener(self.view.screenShotViewBtn, UIEventType_Click, function(obj, context)
      self:ChangeViewClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.screenShotCameraBtn, UIEventType_Click, function(obj, context)
      self:ScreenShotClick()
    end)
    miniUIEventDispatcher:addEventListener(self.view.screenShotCloseBtn, UIEventType_Click, function(obj, context)
      self:ScreenShotClose()
    end)
    miniUIEventDispatcher:addEventListener(self.view.saveInfoBtn, UIEventType_Click, function(obj, context)
      self:SaveModslibPkg()
    end)
    miniUIEventDispatcher:addEventListener(self.view.createInfoBtn, UIEventType_Click, function(obj, context)
      self:CreateModslibPkg()
    end)
    miniUIEventDispatcher:addEventListener(self.view.importBtn, UIEventType_Click, function(obj, context)
      self:ImportBtnClicked()
    end)
    if GetClientInfo():isPC() then
      miniUIEventDispatcher:addEventListener(self.view.editTouch, UIEventType_RollOver, cc.handler(self, function(_self, obj, context)
        _self:ShowOpenEditTips()
      end))
      miniUIEventDispatcher:addEventListener(self.view.editTouch, UIEventType_RollOut, cc.handler(self, function(_self, obj, context)
        _self:CloseOpenEditTips()
      end))
    else
      miniUIEventDispatcher:addEventListener(self.view.editTouch, UIEventType_Click, function(obj, context)
        self:ShowOpenEditTipsOnClick()
      end)
    end
    miniUIEventDispatcher:addEventListener(self.view.name, UIEventType_LostFocus, function(obj, context)
      self:SetTextSafe(obj, "name")
    end)
    miniUIEventDispatcher:addEventListener(self.view.name, UIEventType_KeyReturn, function(obj, context)
      self:SetTextSafe(obj, "name")
    end)
    miniUIEventDispatcher:addEventListener(self.view.name, UIEventType_GainFocus, function(obj, context)
      self:EditGainFocus(obj, "name")
    end)
    miniUIEventDispatcher:addEventListener(self.view.description, UIEventType_LostFocus, function(obj, context)
      self:SetTextSafe(obj, "desc")
    end)
    miniUIEventDispatcher:addEventListener(self.view.description, UIEventType_KeyReturn, function(obj, context)
      self:SetTextSafe(obj, "desc")
    end)
    miniUIEventDispatcher:addEventListener(self.view.description, UIEventType_GainFocus, function(obj, context)
      self:EditGainFocus(obj, "desc")
    end)
  end
end

function ModsLibPkgCtrl:Refresh()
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
  self.view:InitTabs(enterType, selectTabType)
  self:ChangeTab(selectTabType, true)
  self:RefreshHelpBtn(enterType)
  self:RefreshTabTag(enterType)
  GetInst("ModsLibPkgManager"):SetPluginModify(false)
  self:InitSelectPluginNum()
  GetInst("ModsLibPkgManager"):SetEnterType(enterType)
  self:SaveEditPluginDir(pkgDesc)
  self.define.formMgr = self.model:IsFromMgr()
end

function ModsLibPkgCtrl:Reset()
  GetInst("ModsLibPkgManager"):SetEnterType(-1)
end

function ModsLibPkgCtrl:OnRemove()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
  self:UnRegisterEvents()
end

function ModsLibPkgCtrl:FGUIHandleEvent(eventName)
end

function ModsLibPkgCtrl:ChangeEnterType(enterType)
  self.model:GetIncomingParam().enterType = enterType
  self:Refresh()
end

function ModsLibPkgCtrl:GetDefaultSelectTabType()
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

function ModsLibPkgCtrl:ChangeTab(clickTabType, isFirst)
  local selectTabType = self.model:GetSelectTabType()
  if clickTabType ~= selectTabType then
    UpdateEditorTypeByPkg(clickTabType)
    self.model:SetSelectTabType(clickTabType)
    local enterType = self.model:GetEnterType()
    if clickTabType == self.define.tabType.pkg then
      self:ShowInfoEdit(isFirst)
      self.view:HidePluginList()
    else
      self:HideInfoEdit()
      self.view:ShowPluginList()
      self:UpdatePluginList()
    end
  end
end

function ModsLibPkgCtrl:HelpBtnClicked()
  GetInst("UIManager"):Open("CommonHelp", {
    textTitle = self.define.help.title,
    textContent = self.define.help.content
  })
end

function ModsLibPkgCtrl:CloseBtnClicked()
  local openType = GetInst("ResourceDataManager"):GetIsFromLobby()
  if self.define.formMgr and openType ~= ResourceCenterOpenFrom.FromMap and not self.model:GetIsTotal() then
    GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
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
          self:SavePluginPkgInfo()
        end
      end
      self.view:ShowPluginList()
      GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
    end, nil, nil, nil, true)
    GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(33129))
    GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(33128))
  else
    self:SaveModslibPkg(true)
    ModEditorMgr:onleaveEditCurrentMod()
  end
end

function ModsLibPkgCtrl:SavePluginPkgInfo()
  if self.model.data.enterType == self.define.enterType.editBeforeCreate then
    local pkgDesc = self.model:GetModEditData()
    GetInst("ModsLibPkgManager"):SaveTmpPkgInfo(pkgDesc)
  end
end

function ModsLibPkgCtrl:ResetAllBoughtModel(tabIndex)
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

function ModsLibPkgCtrl:RefreshHelpBtn(enterType)
  if enterType == self.define.enterType.editAfterCreate then
    self.define.help.title = GetS(33175)
    self.define.help.content = GetS(33176)
  elseif enterType == self.define.enterType.editBeforeCreate or enterType == self.define.enterType.sel then
    self.define.help.title = GetS(33173)
    self.define.help.content = GetS(33174)
  end
end

function ModsLibPkgCtrl:RefreshTabTag(enterType, tabIndex)
  local paketuuid
  if self.model:GetIncomingParam().pkgDesc then
    paketuuid = self.model:GetIncomingParam().pkgDesc.uuid
  end
  if tabIndex then
    tabIndex = self.model:GetSelectTabType()
    self:ResetAllBoughtModel(tabIndex)
    self:UpdatePluginList()
    local pluginInfo = self.model:GetTabPluginInfo(tabIndex)
    self.view:RefreshTabTag(pluginInfo, tabIndex, paketuuid, enterType)
    return
  end
  for index = self.define.firstTabIndex, #self.define.tabs do
    local pluginInfo = self.model:GetTabPluginInfo(index)
    self.view:RefreshTabTag(pluginInfo, index, paketuuid, enterType)
  end
end

function ModsLibPkgCtrl:InitSelectPluginNum()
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

function ModsLibPkgCtrl:IsEditAfterCreate()
  return self.model:GetIncomingParam().enterType == self.define.enterType.editAfterCreate
end

function ModsLibPkgCtrl:GetEnterType()
  return self.model:GetEnterType()
end

function ModsLibPkgCtrl:SetTabDataByType()
  local selectTabType = self.model:GetSelectTabType()
  self.model:SetTabDataByType(selectTabType, self.define.selectPluginIndex)
end

function ModsLibPkgCtrl:isEnable(pItemID)
  return self.model:isEnable(pItemID)
end

function ModsLibPkgCtrl:SaveEditPluginDir(pluginDesc)
  if self.model:GetEnterType() == self.define.enterType.editAfterCreate then
    GetInst("ModsLibPkgManager"):SaveEditPluginDir(pluginDesc.rootDir)
  end
end

function ModsLibPkgCtrl:GetSelectPluginNum()
  return self.model:GetSelectPluginNum()
end

function ModsLibPkgCtrl:updateSelectMod(modlist)
  self.model:resetModinfo(modlist)
  self.model:SetSelectTabType(self.define.tabType.none)
  self:ChangeTab(self.define.tabType.none)
end

function ModsLibPkgCtrl:UpdatePluginCell(index, cell)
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
  return self.view:UpdatePluginCellInfo(cell, index, tabPluginInfo, selectTabPluginIndexs, handleType, selectTabType, enableStates, paketuuid, enterType, dislist)
end

function ModsLibPkgCtrl:GetPluginCellCount()
  local selectTabType = self.model:GetSelectTabType()
  local pluginInfo = self.model:GetTabPluginInfo(selectTabType)
  local count = pluginInfo and #pluginInfo or 0
  return count
end

function ModsLibPkgCtrl:UpdatePluginList()
  local selectTabType = self.model:GetSelectTabType()
  local pluginInfo = self.model:GetTabPluginInfo(selectTabType)
  local count = pluginInfo and #pluginInfo or 0
  self.view:UpdatePluginList(count)
end

function ModsLibPkgCtrl:PluginSelBtnClicked(index, cell)
  if tolua.isnull(cell) then
    return
  end
  index = index + 1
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

function ModsLibPkgCtrl:PluginBtnClicked(pluginIndex)
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  if self.define.formMgr and opentype ~= ResourceCenterOpenFrom.FromMap and not self.model:GetIsTotal() then
    ShowGameTipsWithoutFilter(GetS(36004))
    return
  end
  local enterType = self.model:GetEnterType()
  if enterType ~= self.define.enterType.sel then
    local isReadOnly = self.model:GetIsReadOnly()
    if not isReadOnly or IsUserOuterChecker(self.define.uin) then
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

function ModsLibPkgCtrl:ConfirmAddBtnClicked()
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
    self:UpdatePluginList()
    return false
  elseif ret == MakeModPacket.Warning then
    local strType = MessageBoxExt(5, GetS(33103))
    if strType == "left" then
    elseif strType == "right" then
      self.model:AddReliantList2SelectedList(tmps)
      self:UpdatePluginList()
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
    SceneEditorUIInterface:OpenUI("ModsLibVarSelect", "miniui/miniworld/ugc_modsLib", "ModsLibVarSelectAutoGen", param)
  else
    self.model:SaveSelectTabPluginInfo(true)
    self:ChangeEnterType(self.define.enterType.editBeforeCreate)
  end
end

function ModsLibPkgCtrl:ReSelectBtnClicked()
  self:ChangeEnterType(self.define.enterType.sel)
  self:UpdatePluginList()
  local selectTabType = self.model:GetSelectTabType()
  self.view:InitTabs(self.define.enterType.sel, selectTabType)
end

function ModsLibPkgCtrl:CreateBtnClicked()
  self:CreateModslibPkg()
end

function ModsLibPkgCtrl:ManagerBtnClicked()
  local isManaging = self.model:GetIsManaging()
  self.model:SetIsManaging(not isManaging)
  self:Refresh()
  self:UpdatePluginList()
end

function ModsLibPkgCtrl:SaveBtnClicked()
  self:SaveModslibPkg()
end

function ModsLibPkgCtrl:EnableBtnClicked()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  for k, v in pairs(selectTabPluginIndexs) do
    for k2, v2 in pairs(v) do
      if v2 then
        self.model:SetTabPluginEnableState(k2, k, true)
      end
    end
  end
  self:UpdatePluginList()
  self:PopEnterGameView(33187)
end

function ModsLibPkgCtrl:DisableBtnClicked()
  local selectTabPluginIndexs = self.model:GetAllSelectTabPluginIndexs()
  for k, v in pairs(selectTabPluginIndexs) do
    for k2, v2 in pairs(v) do
      if v2 then
        self.model:SetTabPluginEnableState(k2, k, false)
      end
    end
  end
  self:UpdatePluginList()
  self:PopEnterGameView(33188)
end

function ModsLibPkgCtrl:PopEnterGameView(stringId)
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
      GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
      EnterMainMenuInfo.ReLoadGame = {}
      EnterMainMenuInfo.ReLoadGame.owid = CurWorld:getOWID()
      HideUI2GoMainMenu()
      GetClientGameManagerPtr():gotoGame("MainMenuStage")
    end
  end)
  GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameLeftBtnName"):setText(GetS(33154))
  GetInst("MessageBoxFrameMgr"):getWidgets("messageBoxFrameRightBtnName"):setText(GetS(4102))
end

function ModsLibPkgCtrl:HideInfoEdit()
  self.view.infoEdit:setVisible(false)
  self.view.editSwitch:setSelected(false)
end

function ModsLibPkgCtrl:ShowInfoEdit(isFirst)
  self.view.infoEdit:setVisible(true)
  local pkgDesc = self.model:GetIncomingParam().pkgDesc or {}
  local enterType = self.model:GetEnterType()
  if enterType then
    if not isFirst then
      pkgDesc = self.model:GetModEditData()
    elseif enterType == self.define.enterType.editBeforeCreate then
      pkgDesc = deep_copy_table(GetInst("ModsLibPkgManager"):LoadTmpPkgInfo())
      if pkgDesc then
        self.model:SetModEditData(pkgDesc)
      else
        self.model:InitCreatPkgInfo()
      end
      if self.model:GetModEditData() == nil then
        self.view.editSwitch:setSelected(false)
      end
      pkgDesc = self.model:GetModEditData()
    elseif enterType == self.define.enterType.editAfterCreate then
      self.tmpModEditData = {}
      self.tmpModEditData.name = pkgDesc.name
      self.tmpModEditData.description = pkgDesc.description
      self.tmpModEditData.openedit = pkgDesc.openedit
      self.tmpModEditData.standalone = pkgDesc.standalone
      self.tmpModEditData.headicon = pkgDesc.headicon
    end
    local uin = pkgDesc.authorUin
    local isTotal = self.model:GetIsTotal() or false
    local openedit = not self.model:GetIsReadOnly()
    self.view:SetModsPkgInfo(enterType, pkgDesc, isTotal)
    self.view:ShowEditBtn(uin, enterType, isTotal, openedit)
    self.view:IsShowCamera(isTotal, enterType, openedit, uin)
    self.view:EditBoxEnableEdit(openedit, enterType, uin)
  end
  self:DescOnShow()
  self.model:SetModEditData(pkgDesc)
  self.importClick = false
end

function ModsLibPkgCtrl:ResetInfoEdit()
  local pkgDesc = self.model:GetModEditData()
  local enterType = self.model:GetEnterType()
  if pkgDesc and enterType == self.define.enterType.editBeforeCreate then
    local infolist = self.view:GetModsLibPkgData()
    pkgDesc.name = infolist.name
    pkgDesc.description = infolist.description
    self.model:SetModEditData(pkgDesc)
  end
end

function ModsLibPkgCtrl:OpenEditorOnClick()
  if not ResourceCenterIsInMap() and not self.model:GetIsTotal() then
    return
  end
  local select = self.view.editSwitch:isSelected()
  self.model:SetModEditOpenEdit(not select)
end

function ModsLibPkgCtrl:DescOnShow()
  if not ResourceCenterIsInMap() and not self.model:GetIsTotal() then
    self.view:DescMaskShow(true)
  else
    self.view:DescMaskShow(false)
  end
end

function ModsLibPkgCtrl:MaskDescOnClick()
  if not ResourceCenterIsInMap() and not self.model:GetIsTotal() then
    ShowGameTipsWithoutFilter(GetS(36004))
  end
end

function ModsLibPkgCtrl:IsShotFrameShown()
  return self.view:IsShotFrameShown()
end

function ModsLibPkgCtrl:ShowMapCameraOnClicked()
  self:HideUI()
  self.view:CloseFrame()
  self.view:ShowShotFrame()
end

function ModsLibPkgCtrl:ScreenShotClick()
  self.view:HideShotFrame()
  self.define.flag = true
  SnapshotForGame:requestSaveSnapshot()
  if self.updateTimer then
    GetInst("MiniUIScheduler"):unreg(self.updateTimer)
    self.updateTimer = nil
  end
  self.updateTimer = GetInst("MiniUIScheduler"):regPrivate(self.view.root, function(dt)
    self:ScreenShotUpdate()
  end, 0.1, -1, 0, false)
end

function ModsLibPkgCtrl:ChangeViewClick()
  if CurMainPlayer then
    local mode = CurMainPlayer:getViewMode()
    CurMainPlayer:setViewMode((mode + 1) % CurMainPlayer:getViewModeNum())
  end
end

function ModsLibPkgCtrl:ScreenShotUpdate()
  if self.define.flag == true and SnapshotForGame:isSnapshotFinished() then
    self:ScreenShotClickBack()
    self.view:ShowFrame()
    self:ShowUI()
    self.define.flag = false
  end
end

function ModsLibPkgCtrl:ScreenShotClickBack()
  local enterType = self.model:GetEnterType()
  local snapshotPath = "data/modpkg/tmpImage.png"
  if enterType ~= self.define.enterType.editBeforeCreate then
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
    if enterType == self.define.enterType.editBeforeCreate then
      self.model:SetSnapshotPath(snapshotPath)
    end
  else
    self.view:HideShotFrame()
  end
end

function ModsLibPkgCtrl:ShowUI()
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
  GetInst("MiniUIManager"):RevertAllUIHided()
end

function ModsLibPkgCtrl:HideUI()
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
  GetInst("MiniUIManager"):HideAllUIWithoutFrameName({
    "ModsLibPkgAutoGen"
  })
end

function ModsLibPkgCtrl:ScreenShotClose()
  self.view:HideShotFrame()
  self.view:ShowFrame()
  self:ShowUI()
end

function ModsLibPkgCtrl:CreateModslibPkg()
  local modEditInfo = self:GetModEditInfo()
  if not modEditInfo then
    return
  end
  local infoList = self.view:GetModsLibPkgData(self.define.enterType.editBeforeCreate)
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
    self:updateSelectMod(plugins)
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
        GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
        ModsLib_Close()
        ModEditorMgr:onleaveEditCurrentMod()
      else
        ModMgr:copyModFromLibraryToWorld(uuidStr, WorldMgr:getWorldId())
        MessageBox(MessageBoxType.pluginForce, GetS(33153), function(btn)
          if ClientCurGame:isInGame() then
            if IsUIFrameShown("ResourceCenter") then
              GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
            end
            GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
            ModsLib_Close()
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
  
  if self.view:HasRedPoint() then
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

function ModsLibPkgCtrl:SaveModslibPkg(justForClose)
  local succeed
  local modEditData = self.model:GetModEditData()
  local enterType = self.model:GetEnterType()
  local isReadOnly = self.model:GetIsReadOnly()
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
  local disablePluginIds = self.model:GetDisablePluginIds()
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
  if self.model:GetIsTotal() == true then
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
        self:ClostPkgInfoEdit()
      elseif btn == "right" and ClientCurGame:isInGame() then
        GetInst("UIManager"):GetCtrl("ResourceCenter"):CloseBtnClicked()
        self:ClostPkgInfoEdit()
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

function ModsLibPkgCtrl:ImportPluginPkg(uuid)
  ResourceCenterImportPluginPkg(uuid)
end

function ModsLibPkgCtrl:ImportBtnClicked()
  local modEditData = self.model:GetModEditData()
  if not modEditData then
    return
  end
  local uuid = modEditData.uuid
  if not uuid then
    return
  end
  local isReadOnly = self.model:GetIsReadOnly()
  if not ResourceCenterIsInMap() then
    isReadOnly = true
  end
  if not isReadOnly then
    local enterType = self.model:GetIncomingParam().enterType
    local disablePluginIds = self.model:GetDisablePluginIds()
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

function ModsLibPkgCtrl:ClostPkgInfoEdit()
  GetInst("MiniUIManager"):CloseUI("ModsLibPkgAutoGen")
end

function ModsLibPkgCtrl:requestCreateMods(modEditInfo)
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

function ModsLibPkgCtrl:PackDeveloperModPacket(uuidStr, plugins)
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

function ModsLibPkgCtrl:GetModEditInfo()
  local modEditData = self.model:GetModEditData()
  modEditData.standalone = false
  modEditData.headicon = GetHeadIconIndex()
  return modEditData
end

function ModsLibPkgCtrl:CheckPerCenter()
  local uin = self.model:GetModEditData().authorUin
  if uin then
    OpenNewPlayerCenter(uin)
    SearchWatchUin = uin
  end
end

function ModsLibPkgCtrl:ShowOpenEditTips()
  self.view:ShowOpenEditTips()
end

function ModsLibPkgCtrl:CloseOpenEditTips()
  self.view:CloseOpenEditTips()
end

function ModsLibPkgCtrl:ShowOpenEditTipsOnClick()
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

function ModsLibPkgCtrl:JumpToResourCenter(labID, LabLabelID)
  self:ClostPkgInfoEdit()
  ModsLib_Close()
  GetInst("UIManager"):Open("ResourceCenter", {UpdateView = true})
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabBtnClicked(labID)
  GetInst("UIManager"):GetCtrl("ResourceCenter"):LabLabelBtnCLicked(LabLabelID)
end

function ModsLibPkgCtrl:SetTextSafe(this, tag)
  local text = this:getText()
  if tag == "name" then
    self.model:SetName(text)
  elseif tag == "desc" then
    self.model:SetDesc(text)
  end
  self.view:SetTextSafe(this, text)
end

function ModsLibPkgCtrl:EditGainFocus(this, tag)
  if ResourceCenterInputDisabled("") then
    local input = tolua.cast(this, "miniui.GTextInput")
    if input then
      local curText = input:getText()
      input:setFocus(false)
      input:setText(curText or "")
      return
    end
  end
end

function ModsLibPkgCtrl:ResetPkgDesc()
  local pkgDesc = self.model:GetModEditData()
  if pkgDesc and self.tmpModEditData then
    pkgDesc.name = self.tmpModEditData.name
    pkgDesc.description = self.tmpModEditData.description
    pkgDesc.openedit = self.tmpModEditData.openedit
    pkgDesc.standalone = self.tmpModEditData.standalone
    pkgDesc.headicon = self.tmpModEditData.headicon
  end
end

function ModsLibPkgCtrl:IsPluginModify(modEditData)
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
