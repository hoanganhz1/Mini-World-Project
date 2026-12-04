local ModsLibPkgView = ClassEx("ModsLibPkgView", ClassList.UIBaseView)
local frames = {
  "ResourceCenterPluginPkgMgr",
  "ResourceCenter"
}
local miniuiframes = {
  "ModsLibAutoGen"
}

function ModsLibPkgView:Create(param)
  return ClassList.ModsLibPkgView.new(param)
end

function ModsLibPkgView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(2201)
  end
  self.creat = {}
  self.edit = {}
  self.frameHeight = 85
end

function ModsLibPkgView:GetHandleNodes()
  self.helpBtn = self.root:getChild("HelpBtn")
  self.closeBtn = self.root:getChild("CloseBtn")
  self.tableList = self.root:getChild("Tabs")
  self.title = self.root:getChildByPath("Title.BkgName")
  self.infoEdit = self.root:getChild("InfoEdit")
  self.list = self.root:getChildByPath("List")
  self.pluginList = self.root:getChildByPath("List.List")
  self.confirmAddBtn = self.root:getChildByPath("Groups1.ConfirmAddBtn")
  self.createBtn = self.root:getChildByPath("Groups2.CreateBtn")
  self.reSelectBtn = self.root:getChildByPath("Groups2.ReSelectBtn")
  self.saveBtn = self.root:getChildByPath("Groups3.SaveBtn")
  self.managerBtn = self.root:getChildByPath("Groups3.ManagerBtn")
  self.enableBtn = self.root:getChildByPath("Groups3.EnableBtn")
  self.disableBtn = self.root:getChildByPath("Groups3.DisableBtn")
  self.showMapPic = self.root:getChildByPath("InfoEdit.ShowMap.Picture")
  self.camera = self.root:getChildByPath("InfoEdit.ShowMap.Camera")
  self.creatShowMap = self.root:getChildByPath("InfoEdit.ShowMap.Creat")
  self.editShowMap = self.root:getChildByPath("InfoEdit.ShowMap.Editor")
  self.name = self.root:getChildByPath("InfoEdit.NameEdit")
  self.description = self.root:getChildByPath("InfoEdit.Desc.Edit")
  self.editBtn = self.root:getChildByPath("InfoEdit.Editor")
  self.descMask = self.root:getChildByPath("InfoEdit.MaskDesc")
  self.editTouch = self.root:getChildByPath("InfoEdit.Editor.Name")
  self.editSwitch = self.root:getChildByPath("InfoEdit.Editor.Btn")
  self.editTips = self.root:getChildByPath("InfoEdit.Editor.Tips")
  self.editTipsText = self.root:getChildByPath("InfoEdit.Editor.Tips.Text")
  self.editTipsTitle = self.root:getChildByPath("InfoEdit.Editor.Name.Title")
  self.createInfoBtn = self.root:getChildByPath("InfoEdit.CreateBtn")
  self.saveInfoBtn = self.root:getChildByPath("InfoEdit.SaveBtn")
  self.importBtn = self.root:getChildByPath("InfoEdit.ImportBtn")
  self.reSelectBtn_infoEdit = self.root:getChildByPath("InfoEdit.ReSelectBtn")
  self.forHideFrames = {
    self.root:getChild("Bkg1"),
    self.root:getChild("BkgWhite"),
    self.root:getChild("TabBkg"),
    self.root:getChild("Title"),
    self.helpBtn,
    self.closeBtn,
    self.tableList,
    self.root:getChild("Groups1"),
    self.root:getChild("Groups2"),
    self.root:getChild("Groups3"),
    self.infoEdit,
    self.list
  }
  self.hidedHrames = {}
  self.screenShot = self.root:getChild("ScreenShot")
  self.screenShotViewBtn = self.screenShot:getChild("ViewBtn")
  self.screenShotCameraBtn = self.screenShot:getChild("CameraBtn")
  self.screenShotCloseBtn = self.screenShot:getChild("CloseBtn")
end

function ModsLibPkgView:TableListItemRenderer(enterType, comp, idx, obj)
  local index = idx + self.define.firstTabIndex
  local def = self.define.tabs[index]
  local btn = tolua.cast(obj, "miniui.GButton")
  if not tolua.isnull(btn) then
    btn:setTitle(def.title)
  end
end

function ModsLibPkgView:InitTabs(enterType, selectTabType)
  if enterType == self.define.enterType.sel then
    self.define.firstTabIndex = 2
    self.define.tabNum = #self.define.tabs - 1
  else
    self.define.firstTabIndex = 1
    self.define.tabNum = #self.define.tabs
  end
  self.tableList:setNumItems(self.define.tabNum)
  self.tableList:setSelectedIndex(selectTabType - self.define.firstTabIndex)
end

function ModsLibPkgView:UpdateTitle(enterType)
  self.title:setText(self.define.titles[enterType])
end

function ModsLibPkgView:UpdateBottomBtns(enterType, isManaging, selectTabPluginIndexs, isTotal, isReadOnly)
  local function isSelectedPlugin()
    for k, v in pairs(selectTabPluginIndexs) do
      for k2, v2 in pairs(v) do
        if v2 then
          return true
        end
      end
    end
    return false
  end
  
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  for i = 1, #self.define.titles do
    local aGroup = self.root:getChild("Groups" .. i)
    if enterType == i then
      if enterType == self.define.enterType.editAfterCreate then
        aGroup:getChild("ManagerBtn"):setVisible(not isTotal)
        if isManaging then
          aGroup:getChild("ManagerBtn"):setTitle(GetS(33158))
          aGroup:getChild("ManagerBg"):setVisible(true)
          local isSelectedPlugin = isSelectedPlugin()
          aGroup:getChild("ManagerTips"):setVisible(not isSelectedPlugin)
          aGroup:getChild("EnableBtn"):setVisible(isSelectedPlugin)
          aGroup:getChild("DisableBtn"):setVisible(isSelectedPlugin)
        else
          aGroup:getChild("ManagerBtn"):setTitle(GetS(3461))
          aGroup:getChild("ManagerBg"):setVisible(false)
          aGroup:getChild("ManagerTips"):setVisible(false)
          aGroup:getChild("EnableBtn"):setVisible(false)
          aGroup:getChild("DisableBtn"):setVisible(false)
        end
        aGroup:getChild("ManagerBg"):setVisible(false)
        aGroup:getChild("ManagerBg"):setVisible(false)
        aGroup:getChildByPath("SaveBtn.icon"):setGrayed(isReadOnly)
        aGroup:getChildByPath("SaveBtn.title"):setGrayed(isReadOnly)
      end
      aGroup:setVisible(true)
    else
      aGroup:setVisible(false)
    end
  end
end

function ModsLibPkgView:RefreshTabTag(pluginInfo, tabType, uuid, enterType)
  local index = tabType - self.define.firstTabIndex
  if index < 0 then
    return
  end
  self.hasRedPoint = false
  local childIdx = self.tableList:itemIndexToChildIndex(index)
  local parentUI = self.tableList:getChildAt(childIdx)
  local redtag = parentUI:getChild("RedTag")
  local sightag = parentUI:getChild("SighTag")
  if enterType == self.define.enterType.sel or enterType == self.define.enterType.none then
    redtag:setVisible(false)
    sightag:setVisible(false)
    return
  end
  if enterType == self.define.enterType.editAfterCreate then
    local currMod = ModEditorMgr:getCurrentEditMod()
    if currMod and currMod:getIsCCModType(CCModType_LibPool) then
      redtag:setVisible(false)
      sightag:setVisible(false)
      return
    end
  end
  local pluginId
  if pluginInfo then
    if pluginInfo.sType == 4 or pluginInfo.sType == 5 then
      pluginId = pluginInfo.realID
    else
      pluginId = pluginInfo.ID
    end
  end
  local checkSigh, checkRedPt = false, false
  if enterType == self.define.enterType.editAfterCreate then
    local modtype = self.define.keyType[tabType]
    checkRedPt = GetInst("ModsLibPkgRedPoint"):GetModRedSignCheck(uuid, modtype, "tab")
    checkSigh = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, pluginId, nil)
  else
    checkRedPt = GetInst("ModsLibPkgRedPoint"):GetIsShowRedSign(tabType)
    checkSigh = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, pluginId, nil)
  end
  redtag:setVisible(checkRedPt)
  self.hasRedPoint = checkRedPt
  sightag:setVisible(checkSigh)
  local allShow = parentUI:getController("all")
  if checkRedPt and checkSigh then
    allShow:setSelectedIndex(1)
  else
    allShow:setSelectedIndex(0)
  end
end

function ModsLibPkgView:ShowPluginList()
  if self.list then
    self.list:setVisible(true)
  end
end

function ModsLibPkgView:HidePluginList()
  if self.list then
    self.list:setVisible(false)
  end
end

function ModsLibPkgView:UpdatePluginList(num)
  if self.pluginList then
    self.pluginList:setNumItems(num)
    self.pluginList:setSelectedIndex(0)
  end
end

function ModsLibPkgView:UpdatePluginCellInfo(cell, index, tabPluginInfo, selectTabPluginIndexs, handleType, tabType, enableStates, paketuuid, enterType, disablelist)
  local index = index + 1
  local pluginInfo = tabPluginInfo[index]
  if pluginInfo then
    cell:getChild("Name"):setText(pluginInfo.Name)
    cell:getChild("AddIcon"):setVisible(false)
    if pluginInfo.CopyID and pluginInfo.CopyID > 0 then
      cell:getChild("Checked"):setVisible(true)
    else
      cell:getChild("Checked"):setVisible(false)
    end
    local selectState = false
    if selectTabPluginIndexs and selectTabPluginIndexs[index] then
      selectState = true
    end
    self:UpdatePluginSelectState(cell, selectState, handleType, disablelist[index] or false)
    self:UpdatePluginEnableState(cell, enableStates, index)
    local icon = cell:getChild("icon")
    icon:setVisible(true)
    if tabType == self.define.tabType.actor then
      if tonumber(pluginInfo.ModelType) == 3 then
        local model = string.sub(pluginInfo.Model, 2, string.len(pluginInfo.Model))
        local id = pluginInfo.ID
        local def = ModEditorMgr:getMonsterDefById(id)
        if def and def.gamemod then
          local avatarJson = def.gamemod:getModAvatarInfo(def.ID)
          avatarJson = JSON:decode(avatarJson)
          HeadCtrl:SetAvatarHeadIcon(icon, avatarJson, id)
        else
          MiniuiAvatarSetIconByIDEx(model, icon)
        end
      elseif tonumber(pluginInfo.ModelType) == MONSTER_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, pluginInfo.Model, ACTOR_MODEL)
      elseif tonumber(pluginInfo.ModelType) == MONSTER_FULLY_CUSTOM_MODEL then
        MiniuiSetModelIcon(icon, pluginInfo.Model, FULLY_ACTOR_MODEL)
      elseif tonumber(pluginInfo.ModelType) == MONSTER_IMPORT_MODEL then
        MiniuiSetModelIcon(icon, pluginInfo.Model, IMPORT_ACTOR_MODEL)
      else
        MiniuiSetActorIcon(icon, pluginInfo.ID)
      end
    elseif tabType == self.define.tabType.plot then
      MiniuiNpcPlotSetPlotIcon(icon, pluginInfo.Icon)
    elseif tabType == self.define.tabType.status then
      local path = "ui/bufficons/" .. pluginInfo.IconName .. ".png"
      if pluginInfo.Status ~= nil and pluginInfo.Status.IconID ~= nil then
        local def = DefMgr:getIconLibDef(tonumber(pluginInfo.Status.IconID))
        if def and def.Type then
          local define = GetInst("ModsLibSelectorMgr").define
          local stateIconCfg = define.SelectorCfg[define.SelectorType.StateIcon]
          path = "ui/" .. stateIconCfg.filePath[def.Type] .. "/" .. def.IconName .. ".png"
        end
      end
      local gloader = tolua.cast(icon, "miniui.GLoader")
      if not tolua.isnull(gloader) then
        gloader:setURL(path)
      end
    else
      MiniuiSetItemIcon(pluginInfo.ID, icon)
    end
    local pluginId = pluginInfo.ID
    if pluginInfo.sType == 4 or pluginInfo.sType == 5 then
      pluginId = pluginInfo.realID
    end
    self:RefreshCellTag(cell, tabType, index, paketuuid, enterType, pluginId)
  end
end

function ModsLibPkgView:UpdatePluginSelectState(cell, selectState, handleType, disable)
  local selBtn = cell:getChild("Sel")
  if handleType == self.define.handleType.preview then
    selBtn:setVisible(false)
  elseif disable == true then
    selBtn:setVisible(true)
    selBtn:setGrayed(true)
  else
    selBtn:setVisible(true)
    selBtn:setGrayed(false)
    selBtn:getChild("Select"):setVisible(selectState)
    selBtn:getChild("UnSelect"):setVisible(not selectState)
  end
end

function ModsLibPkgView:UpdatePluginEnableState(cell, enableStates, index)
  local enableState = true
  if enableStates and enableStates[index] == false then
    enableState = false
  end
  cell:getChild("Forbidden"):setVisible(not enableState)
end

function ModsLibPkgView:RefreshCellTag(cell, tabType, index, uuid, enterType, ID)
  local checkRed, checkTan = false, false
  local isEditMapmod = GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg()
  if enterType ~= self.define.enterType.sel and isEditMapmod then
    if not uuid then
      checkRed = GetInst("ModsLibPkgRedPoint"):GetIsShowRedSign(tabType, ID)
    else
      local modtype = self.define.keyType[tabType]
      checkRed = GetInst("ModsLibPkgRedPoint"):GetModRedSignCheck(uuid, modtype, "cell", ID)
    end
    checkTan = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(tabType - 1, ID, nil)
  end
  self:ShowCellSignTag(cell, checkRed, checkTan)
end

function ModsLibPkgView:ShowCellSignTag(parentUI, checkRedPt, checkSigh)
  local redtag = parentUI:getChild("RedTag")
  local sightag = parentUI:getChild("SighTag")
  if not redtag or not sightag then
    return
  end
  redtag:setVisible(checkRedPt)
  sightag:setVisible(checkSigh)
  local allShow = parentUI:getController("c1")
  if checkRedPt and checkSigh then
    allShow:setSelectedIndex(1)
  else
    allShow:setSelectedIndex(0)
  end
end

function ModsLibPkgView:HasRedPoint()
  return self.hasRedPoint
end

function ModsLibPkgView:ShowEditBtn(uin, entertype, isTotal, openedit)
  if entertype == self.define.enterType.editAfterCreate then
    if uin and uin ~= AccountManager:getUin() then
      self.editBtn:setVisible(false)
      return
    end
    if not isTotal then
      self.editBtn:setVisible(false)
      return
    end
  end
  self.editBtn:setVisible(true)
end

function ModsLibPkgView:IsShowCamera(isTotal, enterType, openedit, uin)
  if enterType == self.define.enterType.editAfterCreate then
    if isTotal and isTotal == true or not openedit and uin ~= AccountManager:getUin() then
      self.camera:setVisible(false)
    else
      self.camera:setVisible(true)
    end
  else
    self.camera:setVisible(true)
  end
  if not self.canEdit then
    self.camera:setVisible(false)
  end
end

function ModsLibPkgView:CreatOrEditFrameByType(enterType, isTotal, isReadOnly)
  if enterType then
    if enterType == self.define.enterType.editBeforeCreate then
      self.createInfoBtn:setVisible(true)
      self.reSelectBtn_infoEdit:setVisible(true)
      self.creatShowMap:setVisible(true)
      self.saveInfoBtn:setVisible(false)
      self.importBtn:setVisible(false)
      self.editShowMap:setVisible(false)
    elseif enterType == self.define.enterType.editAfterCreate then
      self.createInfoBtn:setVisible(false)
      self.reSelectBtn_infoEdit:setVisible(false)
      self.creatShowMap:setVisible(false)
      if self.canEdit then
        self.saveInfoBtn:setVisible(true)
        self.saveInfoBtn:setGrayed(isReadOnly)
        self.editShowMap:setVisible(true)
      else
        self.saveInfoBtn:setVisible(false)
      end
      if isTotal then
        self.importBtn:setVisible(true)
      else
        self.importBtn:setVisible(false)
      end
    end
  end
end

function ModsLibPkgView:EditBoxEnableEdit(openedit, enterType, uin)
  if self.canEdit then
    if openedit and openedit == true or enterType == self.define.enterType.editBeforeCreate or uin == AccountManager:getUin() then
      self.name:setTouchable(true)
      self.description:setTouchable(true)
      return
    end
    self.name:setTouchable(false)
    self.description:setTouchable(false)
  end
end

function ModsLibPkgView:SetModsPkgInfo(enterType, pkgDesc, isTotal, isReadOnly)
  local opentype = GetInst("ResourceDataManager"):GetIsFromLobby()
  self.canEdit = opentype == ResourceCenterOpenFrom.FromMap or isTotal
  self:CreatOrEditFrameByType(enterType, isTotal, isReadOnly)
  local path
  if enterType == self.define.enterType.editAfterCreate and pkgDesc then
    self.edit.author = self.editShowMap:getChild("AuthorName")
    self.edit.time = self.editShowMap:getChild("Time")
    self.edit.apiVersion = self.editShowMap:getChild("ApiVersionText")
    self.edit.size = self.editShowMap:getChild("PkgRealSize")
    self.edit.author:setText(pkgDesc.author)
    local size = string.format("%.2f", pkgDesc.size / 1024 / 1024)
    if size == "0.00" then
      size = "0.01"
    end
    self.edit.size:setText(size .. "M")
    local time = tostring(pkgDesc.timeStamp)
    time = os.date("%Y/%m/%d %H:%M:%S", time)
    self.edit.time:setText(time)
    self.edit.apiVersion:setText(GetClientInfo():clientVersionToStr(pkgDesc.apiVersion))
    self:SetTextSafe(self.name, pkgDesc.name)
    self:SetTextSafe(self.description, pkgDesc.description)
    path = pkgDesc.rootDir .. "/icon.png_"
  elseif enterType == self.define.enterType.editBeforeCreate then
    self.creat.author = self.creatShowMap:getChild("AuthorName")
    self.creat.nowVersion = self.creatShowMap:getChild("NowRealVersion")
    self.creat.author:setText(pkgDesc.author)
    self.creat.nowVersion:setText(GetClientInfo():clientVersionToStr(pkgDesc.nowVersion))
    self:SetTextSafe(self.name, pkgDesc.name)
    self:SetTextSafe(self.description, pkgDesc.description)
    path = pkgDesc.snapshotPath
  end
  if not path or not gFunc_isStdioFileExist(path) then
    path = "ui/mobile/texture0/bigtex/cjk_tydt02.png"
  end
  self.showMapPic:setURL(path)
end

function ModsLibPkgView:CloseFrame()
  for idx = 1, #frames do
    if GetInst("UIManager"):GetCtrl(frames[idx], "uiCtrlOpenList") then
      getglobal(frames[idx]):Hide()
    end
  end
  for idx = 1, #miniuiframes do
    if GetInst("MiniUIManager"):IsShown(frames[idx]) then
      GetInst("MiniUIManager"):HideUI(frames[idx])
    end
  end
  for _, frame in ipairs(self.forHideFrames) do
    if frame:isVisible() then
      frame:setVisible(false)
      table.insert(self.hidedHrames, frame)
    end
  end
  if self.ToolModeFrameHide then
    getglobal("ToolModeFrame"):Show()
    self.ToolModeFrameHide = false
  end
end

function ModsLibPkgView:ShowFrame()
  for idx = 1, #frames do
    if GetInst("UIManager"):GetCtrl(frames[idx], "uiCtrlOpenList") and not getglobal(frames[idx]):IsShown() then
      getglobal(frames[idx]):Show()
    end
  end
  for idx = 1, #miniuiframes do
    if not GetInst("MiniUIManager"):IsShown(frames[idx]) then
      GetInst("MiniUIManager"):ShowUI(frames[idx])
    end
  end
  for _, frame in ipairs(self.hidedHrames) do
    frame:setVisible(true)
  end
  self.hidedHrames = {}
  if getglobal("ToolModeFrame"):IsShown() then
    getglobal("ToolModeFrame"):Hide()
    self.ToolModeFrameHide = true
  else
    self.ToolModeFrameHide = false
  end
end

function ModsLibPkgView:ShowShotFrame()
  self.screenShot:setVisible(true)
  if UGCModeMgr and UGCModeMgr:IsEditing() then
    self.screenShotViewBtn:setVisible(false)
  else
    self.screenShotViewBtn:setVisible(true)
  end
end

function ModsLibPkgView:HideShotFrame()
  self.screenShot:setVisible(false)
end

function ModsLibPkgView:IsShotFrameShown()
  return self.screenShot:isVisible()
end

function ModsLibPkgView:ResetSnapshotPic(path)
  self.showMapPic:setForceIcon(path)
end

function ModsLibPkgView:ShowOpenEditTips()
  self.editTips:setVisible(true)
end

function ModsLibPkgView:CloseOpenEditTips()
  self.editTips:setVisible(false)
end

function ModsLibPkgView:GetModsLibPkgData()
  local infoList = {}
  infoList.name = self:ClampString(self.name:getText())
  infoList.description = self.description:getText()
  return infoList
end

function ModsLibPkgView:DescMaskShow(show)
  if show then
    self.descMask:setVisible(true)
  else
    self.descMask:setVisible(false)
  end
end

function ModsLibPkgView:SetTextSafe(obj, text)
  text = DefMgr:filterString(text)
  obj:setText(text)
end

function ModsLibPkgView:ClampString(str)
  local resStr = str
  local lenInByte = #str
  local count = 0
  local i = 1
  while true do
    local curByte = string.byte(str, i)
    if lenInByte < i then
      break
    end
    local byteCount = 1
    if 0 < curByte and curByte < 128 then
      byteCount = 1
    elseif 128 <= curByte and curByte < 224 then
      byteCount = 2
    elseif 224 <= curByte and curByte < 240 then
      byteCount = 3
    elseif 240 <= curByte and curByte <= 247 then
      byteCount = 4
    else
      break
    end
    i = i + byteCount
    if byteCount == 3 then
      count = count + 3
    else
      count = count + 1
    end
    if 24 <= count then
      resStr = string.sub(resStr, 1, i - 1)
      break
    end
  end
  return resStr
end
