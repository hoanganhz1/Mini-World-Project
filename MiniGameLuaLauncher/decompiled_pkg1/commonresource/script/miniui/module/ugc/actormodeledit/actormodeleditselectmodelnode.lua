local ActorModelEditSelectModelNode = ClassEx("ActorModelEditSelectModelNode")

function ActorModelEditSelectModelNode:Create(param)
  return ClassList.ActorModelEditSelectModelNode.new(param)
end

function ActorModelEditSelectModelNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ActorModelEditSelectModelNode:Start()
  self:LinkUI()
  if self.widgets.typeList and self.widgets.typeList:getNumItems() >= 2 then
    self.widgets.typeList:getChildAt(0):setTitle(GetS(3698))
    self.widgets.typeList:getChildAt(1):setTitle(GetS(3627))
  end
  self:RegisterEvents()
end

function ActorModelEditSelectModelNode:OnShow()
  self:ShowUI()
  self.widgets.modelList:setNumItems(0)
  self:UpdateActorEditSelectModelFrame(1)
end

function ActorModelEditSelectModelNode:LinkUI()
  self.widgets = {}
  self.widgets.typeList = self.root:getChildByPath("typeList")
  self.widgets.modelList = self.root:getChildByPath("modelList")
  self.widgets.modelClassList = self.root:getChildByPath("modelClassList")
  self.widgets.confirmBtn = self.root:getChildByPath("confirmBtn")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.modeListName = self.root:getChildByPath("name")
  self.widgets.returnBtn = self.root:getChildByPath("returnBtn")
  self.modelStateController = self.root:getController("cModelListState")
  self.modelStateController:setSelectedIndex(0)
end

function ActorModelEditSelectModelNode:Reset()
  self.root:setVisible(false)
end

function ActorModelEditSelectModelNode:onRemove()
  self:UnRegisterEvents()
end

function ActorModelEditSelectModelNode:GetEvents()
  local events = {}
  return events
end

function ActorModelEditSelectModelNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeyConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.confirmBtn, UIEventType_Click, function(obj, context)
    if self.OnConfirmBtnClicked then
      self:OnConfirmBtnClicked()
    end
  end)
  self.evKeyReturnBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.returnBtn, UIEventType_Click, function(obj, context)
    if self.OnReturnBtnClicked then
      self:OnReturnBtnClicked()
    end
  end)
  self.evKeyTypeListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    if self.OnTypeListItemClicked then
      self:OnTypeListItemClicked()
    end
  end)
  self.evKeyModelListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelList, UIEventType_ClickItem, function(obj, context)
    if self.OnModelListItemClicked then
      self:OnModelListItemClicked(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.modelList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnModelListItemRenderer then
      self:OnModelListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyModelClassListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelClassList, UIEventType_ClickItem, function(obj, context)
    if self.OnModelClassListItemClicked then
      self:OnModelClassListItemClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.modelClassList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnModelClassListItemRenderer then
      self:OnModelClassListItemRenderer(comp, idx, obj)
    end
  end)
end

function ActorModelEditSelectModelNode:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeyConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.confirmBtn, self.evKeyConfirmBtnClicked)
    self.evKeyConfirmBtnClicked = nil
  end
  if self.evKeyReturnBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.returnBtn, self.evKeyReturnBtnClicked)
    self.evKeyReturnBtnClicked = nil
  end
  if self.evKeyTypeListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.typeList, self.evKeyTypeListItemClicked)
    self.evKeyTypeListItemClicked = nil
  end
  if self.evKeyModelListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelList, self.evKeyModelListItemClicked)
    self.evKeyModelListItemClicked = nil
  end
  if self.evKeyModelClassListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelClassList, self.evKeyModelClassListItemClicked)
    self.evKeyModelClassListItemClicked = nil
  end
end

function ActorModelEditSelectModelNode:ShowUI()
  self.root:setVisible(true)
end

function ActorModelEditSelectModelNode:OnCloseBtnClicked()
  self:Reset()
end

function ActorModelEditSelectModelNode:OnConfirmBtnClicked()
  local index = self.widgets.modelClassList:getSelectedIndex() + 1
  local modelIndex = self.widgets.modelList:getSelectedIndex() + 1
  if index <= 0 or modelIndex <= 0 then
    return
  end
  local dataList = self.model.data.t_ResModelClass
  if self.model.data.curSelectTapsIndex == 1 then
    dataList = self.model.data.t_MapModelClass
  end
  if not dataList[index] or not dataList[index].info then
    return
  end
  local curInfo = dataList[index].info[modelIndex]
  if not curInfo then
    return
  end
  local fileName = curInfo.filename
  if fileName ~= "" then
    if CustomModelMgr:isDownloadCM(fileName) then
      MessageBox(5, GetS(16130), function(btn)
        if btn == "left" then
          self:ActorEditSelectModelHandle(fileName)
        elseif btn == "right" then
        end
      end)
    else
      self:ActorEditSelectModelHandle(fileName)
    end
  end
end

function ActorModelEditSelectModelNode:OnReturnBtnClicked()
  self.modelStateController:setSelectedIndex(0)
  self.prevModelListSelectedIndex = nil
end

function ActorModelEditSelectModelNode:OnTypeListItemClicked()
  if AccountManager:getMultiPlayer() == 2 then
    ShowGameTips(GetS(3945, 3))
    self.widgets.typeList:setSelectedIndex(0)
    return
  end
  local selectedIdx = self.widgets.typeList:getSelectedIndex()
  self:SetTypeListSelectedIndex(selectedIdx + 1)
end

function ActorModelEditSelectModelNode:OnModelListItemClicked(obj, context)
  local clickedItem = tolua.cast(context:getData(), "miniui.GObject")
  if not clickedItem then
    return
  end
  local clickedItemIcon = clickedItem:getChild("icon")
  if clickedItemIcon and clickedItemIcon:isGrayed() then
    ShowGameTips(GetS(12538))
    if self.prevModelListSelectedIndex then
      self.widgets.modelList:setSelectedIndex(self.prevModelListSelectedIndex)
    else
      self.widgets.modelList:clearSelection()
    end
    return
  end
  self.prevModelListSelectedIndex = self.widgets.modelList:getSelectedIndex()
  local index = self.widgets.modelClassList:getSelectedIndex() + 1
  local dataList = self.model.data.t_ResModelClass
  if self.model.data.curSelectTapsIndex == 1 then
    dataList = self.model.data.t_MapModelClass
  end
  self:ActorEditSelectModelGridClick(dataList, index)
end

function ActorModelEditSelectModelNode:OnModelListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local dataList = self.model.data.t_ResModelClass
  if self.model.data.curSelectTapsIndex == 1 then
    dataList = self.model.data.t_MapModelClass
  end
  local icon = item:getChild("icon")
  local state = item:getChild("state")
  local bg = item:getChild("bg")
  if not (dataList and icon and state) or not bg then
    return
  end
  local index = self.widgets.modelClassList:getSelectedIndex() + 1
  local curInfo
  if dataList[index] and dataList[index].info and idx < #dataList[index].info then
    curInfo = dataList[index].info[idx + 1]
    local modeltype = curInfo.modeltype and curInfo.modeltype or -1
    MiniuiSetModelIcon(icon, curInfo.filename, modeltype)
    icon:setGrayed(not curInfo.canchoose)
    if curInfo.status == DOWNLOAD_STATUS then
      bg:setURL("ui://common/img_icon_lignt_y")
    else
      bg:setURL("ui://common/common2/img_icon_lignt")
    end
    local isInBanResList = IsResourceInBanResList(curInfo.resId)
    if isInBanResList then
      state:setVisible(true)
      state:setURL("ui://common/common_icon0/icon_report")
      state:setRotation(0)
      state:setWidth(17)
      state:setHeight(14)
    elseif curInfo.status == DOWNLOAD_STATUS then
      state:setVisible(true)
      state:setURL("ui://common/common_icon0/icon_top_b")
      state:setRotation(180)
      state:setWidth(14)
      state:setHeight(16)
    else
      state:setVisible(false)
    end
  end
end

function ActorModelEditSelectModelNode:OnModelClassListItemClicked()
  self:ActorEditSelectModelClassClick()
end

function ActorModelEditSelectModelNode:OnModelClassListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local tabIndex = self.widgets.typeList:getSelectedIndex() + 1
  local t = self.model.data.t_ResModelClass
  local classType = RES_MODEL_CLASS
  if tabIndex == 1 then
    t = self.model.data.t_MapModelClass
  end
  local data = t[idx + 1]
  if not data then
    return
  end
  local nameText = item:getChild("name")
  if nameText then
    nameText:setText(self:GetRealClassName(t[idx + 1].classname))
  end
  local emptyIcon = item:getChild("emptyIcon")
  local list = item:getChild("list")
  if not emptyIcon or not list then
    return
  end
  local num = #data.info
  if 0 < num then
    list:setVisible(true)
    self:UpdateOneModelClassList(data.info, list, classType)
    emptyIcon:setVisible(false)
  else
    list:setVisible(false)
    emptyIcon:setVisible(true)
  end
end

function ActorModelEditSelectModelNode:SetTypeListSelectedIndex(index)
  self:UpdateActorEditSelectModelFrame(index, self.model.data.curSelectOpetateType)
end

function ActorModelEditSelectModelNode:UpdateActorEditSelectModelFrame(tabIndex)
  self.widgets.typeList:setSelectedIndex(tabIndex - 1)
  self.model.data.curSelectTapsIndex = tabIndex
  self:UpdateActorEditSelectModelBox(tabIndex)
end

function ActorModelEditSelectModelNode:UpdateActorEditSelectModelBox(tabIndex)
  self.modelStateController:setSelectedIndex(0)
  local t = self.model.data.t_ResModelClass
  if tabIndex == 1 then
    t = self.model.data.t_MapModelClass
  end
  local num = #t
  self.widgets.modelClassList:setNumItems(num)
end

function ActorModelEditSelectModelNode:GetRealClassName(classname)
  if classname == "default" then
    return GetS(3462)
  end
  local filtered_classname = DefMgr:filterString(classname)
  return filtered_classname
end

function ActorModelEditSelectModelNode:UpdateOneModelClassList(t, listui)
  listui:setNumItems(#t)
  local modelType = RES_MODEL_CLASS
  for i = 1, #t do
    local item = listui:getChildAt(i - 1)
    if item then
      local icon = item:getChild("icon")
      modelType = t[i].modeltype and t[i].modeltype or RES_MODEL_CLASS
      MiniuiSetModelIcon(icon, t[i].filename, modelType)
      icon:setGrayed(not t[i].canchoose)
    end
  end
end

function ActorModelEditSelectModelNode:ActorEditSelectModelClassClick()
  local t = self.model.data.t_ResModelClass
  if self.model.data.curSelectTapsIndex == 1 then
    t = self.model.data.t_MapModelClass
  end
  local index = self.widgets.modelClassList:getSelectedIndex() + 1
  if t[index] then
    local className = t[index].classname
    self.widgets.modeListName:setText(self:GetRealClassName(className))
    self.widgets.modelList:setNumItems(#t[index].info)
    self.modelStateController:setSelectedIndex(1)
  end
end

function ActorModelEditSelectModelNode:ActorEditSelectModelGridClick(dataList, classIndex)
  local gridIndex = self.widgets.modelList:getSelectedIndex() + 1
  if dataList[classIndex] and dataList[classIndex].info[gridIndex] and dataList[classIndex].info[gridIndex].modelname and dataList[classIndex].info[gridIndex].modelname ~= "" then
    UpdateTipsFrame(dataList[classIndex].info[gridIndex].modelname, 0)
  else
    UpdateTipsFrame(GetS(12537), 0)
  end
end

function ActorModelEditSelectModelNode:ActorEditSelectModelHandle(fileName)
  if CurWorld and self.model.data.curSelectTapsIndex == 2 then
    CustomModelMgr:copyModelFileByMod(CurWorld:getOWID(), fileName)
  end
  if self.model.data.curSelectOpetateType == "add" then
    self:ActorBindModel(fileName)
  else
    self:UpdateBindModel(fileName)
  end
end

function ActorModelEditSelectModelNode:ActorBindModel(fileName)
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    return
  end
  self:Reset()
  if self.parent then
    self.parent:OnSelectModelReturn(fileName)
  end
end

function ActorModelEditSelectModelNode:UpdateBindModel(fileName)
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    return
  end
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx] then
    return
  end
  self:Reset()
  if self.parent then
    self.parent:OnSelectModelReturn(fileName)
  end
end
