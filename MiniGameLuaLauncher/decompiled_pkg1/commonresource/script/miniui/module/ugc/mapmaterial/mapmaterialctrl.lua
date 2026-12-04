local MapMaterialCtrl = Class("MapMaterialCtrl", ClassList.UIBaseCtrl)

function MapMaterialCtrl:Create(param)
  return ClassList.MapMaterialCtrl.new(param)
end

function MapMaterialCtrl:Init(param)
  self.super:Init(param)
end

function MapMaterialCtrl:Start()
  self:RegisterEvents()
  self.itemEventKeys = {}
end

function MapMaterialCtrl:Refresh()
  self.super:Refresh()
  local param = {
    parent = self,
    model = self.model
  }
  param.root = self.view.widgets.materialInfo
  if not self.materialInfoFrameComponent then
    self.materialInfoFrameComponent = ClassList.MapMaterialInfoFrameNode.new(param)
  end
  self:OnShow()
end

function MapMaterialCtrl:Reset()
  self.super:Reset()
  self.model:ResetData()
end

function MapMaterialCtrl:onRemove()
  self:UnRegisterEvents()
  self.model:ResetData()
  if self.materialInfoFrameComponent then
    self.materialInfoFrameComponent:OnRemove()
  end
end

function MapMaterialCtrl:RegisterEvents()
  if self.view.widgets.tabList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.tabList, "GList.itemRenderer", function(comp, idx, obj)
      if self.TabListCellRenderer then
        self:TabListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_tablist_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.tabList, UIEventType_ClickItem, function(obj, context)
      if self.TablistClickItem then
        self:TablistClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.materialModList then
    GetInst("MiniUIComponents"):setCallback(self.view.widgets.materialModList, "GList.itemRenderer", function(comp, idx, obj)
      if self.MaterialModListCellRenderer then
        self:MaterialModListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_materialModList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.materialModList, UIEventType_ClickItem, function(obj, context)
      if self.MaterialModListClickItem then
        self:MaterialModListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.view.widgets.closeBtn then
    self.click_closeBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.closeBtn, UIEventType_Click, function(obj, context)
      self:CloseUIWithCallBack()
      context:stopPropagation()
    end)
  end
  if self.view.widgets.startBtn then
    self.click_startBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.startBtn, UIEventType_Click, function(obj, context)
      self:OnGameStartClick()
      context:stopPropagation()
    end)
  end
end

function MapMaterialCtrl:UnRegisterEvents()
  if self.view.widgets.closeBtn and self.click_closeBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.closeBtn, self.click_closeBtn_key)
    self.click_closeBtn_key = nil
  end
  if self.view.widgets.startBtn and self.click_startBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.startBtn, self.click_startBtn_key)
    self.click_startBtn_key = nil
  end
  if self.view.widgets.tabList and self.click_tablist_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.tabList, self.click_tablist_key)
    self.click_tablist_key = nil
  end
  if self.view.widgets.materialModList and self.click_materialModList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.view.widgets.materialModList, self.click_materialModList_key)
    self.click_materialModList_key = nil
  end
  for key, value in pairs(self.itemEventKeys) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(key, value)
  end
  self.itemEventKeys = {}
end

function MapMaterialCtrl:CloseUI()
  MapMaterialFrame_EndEdit()
  self:OnHide()
end

function MapMaterialCtrl:CloseUIWithCallBack()
  local cancelCallBack = self.model:GetIncomingParam().cancelCallBack
  if cancelCallBack then
    cancelCallBack()
  end
  self:CloseUI()
end

function MapMaterialCtrl:SetFrameStrataAndLevel(param)
  self.view:SetFrameStrataAndLevel(param)
end

function MapMaterialCtrl:OnShow()
  if self.model:GetIncomingParam() then
    self.model.modsData = self.model:GetIncomingParam().allMatModDescs
    self.model.curWorldMatModDesc = self.model:GetIncomingParam().curWorldMatModDesc
    self.model.originWorldMatModDesc = self.model:GetIncomingParam().originWorldMatModDesc
    self.model.defaultMatModDesc = self.model:GetIncomingParam().defaultMatModDesc
    self.model.curWorldOwid = self.model:GetIncomingParam().curWorldOwid
  end
  if self.view.materialInfo then
    self.view.materialInfo:setVisible(false)
  end
  self:RefreshTabList()
  self:RefreshMaterialModList()
end

function MapMaterialCtrl:OnHide()
  ModEditorMgr:onleaveEditCurrentMod()
end

function MapMaterialCtrl:RefreshTabList()
  if self.view.widgets.tabList then
    self.view.widgets.tabList:setNumItems(1)
  end
end

function MapMaterialCtrl:TabListCellRenderer(comp, idx, obj)
  local cellData = {}
  cellData.nameID = 4777
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell then
    local tabItemNameText = cell:getChild("lbl_name")
    if tabItemNameText then
      if cellData.nameID then
        tabItemNameText:setText(GetS(cellData.nameID))
      else
        tabItemNameText:setText("")
      end
    end
  end
end

function MapMaterialCtrl:TablistClickItem(obj, context)
end

function MapMaterialCtrl:RefreshMaterialModList()
  if self.view.widgets.materialModList then
    local modsData = self.model.modsData
    self.view.widgets.materialModList:setNumItems(#modsData)
  end
end

function MapMaterialCtrl:MaterialModListCellRenderer(comp, idx, obj)
  local index = idx + 1
  local cellData = self.model.modsData[index]
  local cell = tolua.cast(obj, "miniui.GComponent")
  if cell and cellData then
    cell:setCustomData(index)
    local modPic = cell:getChild("modPic")
    if modPic then
      if cellData.rootDir then
        if ModEditorMgr:checkFileExist(cellData.rootDir .. "/icon.png") then
          modPic:setURL(cellData.rootDir .. "/icon.png")
        elseif ModEditorMgr:checkFileExist(cellData.rootDir .. "/icon.png_") then
          modPic:setURL(cellData.rootDir .. "/icon.png_")
        else
          modPic:setURL("ui/mobile/texture0/bigtex/materialmodthumb.png")
        end
      else
        modPic:setURL("ui/mobile/texture0/bigtex/materialmodthumb.png")
      end
    end
    local NameText = cell:getChild("Name")
    if NameText then
      if cellData.name then
        NameText:setText(cellData.name)
      else
        NameText:setText("")
      end
    end
    local AuthorName = cell:getChild("AuthorName")
    if AuthorName then
      if cellData.author then
        AuthorName:setText(cellData.author)
      else
        AuthorName:setText("")
      end
    end
    local DescText = cell:getChild("Desc")
    if DescText then
      if cellData.description then
        DescText:setText(cellData.description)
      else
        DescText:setText("")
      end
    end
    local useTag = cell:getChild("useTag")
    if useTag then
      if self.model.originWorldMatModDesc and self.model.originWorldMatModDesc.uuid == cellData.uuid then
        useTag:setVisible(true)
      elseif self.model.originWorldMatModDesc == nil and cellData == self.model.defaultMatModDesc then
        useTag:setVisible(true)
      else
        useTag:setVisible(false)
      end
    end
    local checkBtn = cell:getChild("checkBtn")
    if checkBtn then
      checkBtn:setCustomData(index)
      self:RegisterItemEvent(checkBtn)
      if self.model.curWorldMatModDesc and self.model.curWorldMatModDesc.uuid == cellData.uuid then
        self:SetCheckBtnStated(checkBtn, true)
      elseif self.model.curWorldMatModDesc == nil and cellData == self.model.defaultMatModDesc then
        self:SetCheckBtnStated(checkBtn, true)
      else
        self:SetCheckBtnStated(checkBtn, false)
      end
    end
    local downloadIcon = cell:getChild("downloadIcon")
    if downloadIcon then
      downloadIcon:setVisible(false)
    end
    local downloadNum = cell:getChild("downloadNum")
    if downloadNum then
      downloadNum:setVisible(false)
      local download_num = cellData.download_count or 0
      if lang_show_as_K() and 1000 < download_num then
        downloadNum:setText(string.format("%0.1f", download_num / 1000) .. "K")
      elseif 10000 < download_num then
        downloadNum:setText(string.format("%0.1f", download_num / 10000) .. GetS(3841))
      else
        downloadNum:setText(tostring(download_num))
      end
    end
  end
end

function MapMaterialCtrl:MaterialModListClickItem(obj, context)
  local cell = tolua.cast(context:getData(), "miniui.GComponent")
  if cell then
    local index = cell:getCustomData()
    local modData = self.model.modsData[index]
    if self.materialInfoFrameComponent then
      self.materialInfoFrameComponent:ShowUI(modData)
    end
  end
end

function MapMaterialCtrl:RegisterItemEvent(btn)
  if btn and not self.itemEventKeys[btn] then
    self.itemEventKeys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
      if not btn then
        return
      end
      local index = btn:getCustomData()
      local moddesc = self.model.modsData[index]
      local owid = self.model.curWorldOwid
      local worldInfo = AccountManager:getMyWorldList():findWorldDesc(owid)
      if moddesc == self.model.defaultMatModDesc then
        self.model.curWorldMatModDesc = nil
        self:RefreshMaterialModList()
      elseif moddesc.modtype == ModType_MaterialNonFree then
        ReqGetMaterialModUnlocked(moddesc.uuid, function(isunlocked, moddesc)
          if isunlocked then
            self.model.curWorldMatModDesc = moddesc
            self:RefreshMaterialModList()
          else
            MessageBox(19, isAbroadEvn() and GetS(4781) or GetS(234060), function(btn)
              if btn == "left" then
                HideLobby()
                self:CloseUI()
                g_jump_ui_switch[18]()
              end
            end)
          end
        end, moddesc)
      end
      context:stopPropagation()
    end)
  end
end

function MapMaterialCtrl:SetCheckBtnStated(btn, isChecked)
  if not btn then
    return
  end
  local checkOnIcon = btn:getChild("check_on")
  if isChecked then
    checkOnIcon:setVisible(true)
  else
    checkOnIcon:setVisible(false)
  end
end

function MapMaterialCtrl:OnGameStartClick()
  local owid = self.model.curWorldOwid
  if self.model.originWorldMatModDesc ~= self.model.curWorldMatModDesc then
    Log("applying material mod, owid=" .. self.model.curWorldOwid)
    if self.model.originWorldMatModDesc then
      ModMgr:deleteMapMaterialModByUUID(self.model.originWorldMatModDesc.uuid, self.model.curWorldOwid)
    end
    if self.model.curWorldMatModDesc then
      ModMgr:copyModFromLibraryToWorld(self.model.curWorldMatModDesc.uuid, self.model.curWorldOwid)
    end
    Log("applying succeed")
  end
  MapMaterialFrame_EndEdit()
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
