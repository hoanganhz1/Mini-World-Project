local QuickAddNode = ClassEx("QuickAddNode", ClassList.UIEditorBaseNode)

function QuickAddNode:Init(param)
  if param then
    self.parent = param.parent
    self.rootNode = param.rootNode
    self.model = param.model
  end
  self.widget = {}
  self.LEFTTYPE = {
    ADDNEW = 1,
    OFFICIAL = 2,
    SELF = 3
  }
  self.leftTitle = {}
  self.leftTitle[self.LEFTTYPE.ADDNEW] = {
    name = GetS(100974)
  }
  self.leftTitle[self.LEFTTYPE.OFFICIAL] = {
    name = GetS(100975)
  }
  self.leftTitle[self.LEFTTYPE.SELF] = {
    name = GetS(100976)
  }
  self.leftItems = {}
  self.leftType = self.LEFTTYPE.ADDNEW
  self.widget.iconTexture = self.rootNode:getChild("IconPic")
  self.widget.iconText = self.rootNode:getChild("iconText")
  self.widget.iconButton = self.rootNode:getChild("iconButton")
  self.widget.iconInput = self.rootNode:getChild("iconInput")
  self.addNewInfos = {}
  self.addNewInfos[1] = {
    name = GetS(101025),
    desc = GetS(100979),
    icon = self.widget.iconButton:getResourceURL(),
    type = UICOMPONENT_BUTTON
  }
  self.addNewInfos[2] = {
    name = GetS(16105),
    desc = GetS(100977),
    icon = self.widget.iconTexture:getResourceURL(),
    type = UICOMPONENT_TEXTURE
  }
  self.addNewInfos[3] = {
    name = GetS(101028),
    desc = GetS(100978),
    icon = self.widget.iconText:getResourceURL(),
    type = UICOMPONENT_LABEL
  }
  self.addNewInfos[4] = {
    name = GetS(100970),
    desc = GetS(100971),
    icon = self.widget.iconInput:getResourceURL(),
    type = UICOMPONENT_INPUT
  }
  self.data = {}
  self.data.templateList = {}
  self.data.isAddChild = true
  self.data.selectID = {}
  self.widget.leftList = self.rootNode:getChild("leftList")
  self.widget.addNode = self.rootNode:getChild("addNode")
  if self.widget.addNode then
    self.widget.addNewList = self.widget.addNode:getChild("addNewList")
  end
  self.widget.templateList = self.rootNode:getChild("templateList")
  self.widget.closeBtn = self.rootNode:getChild("CloseBtn")
  if self.widget.closeBtn then
    self:AddEventListener(self.widget.closeBtn, UIEventType_Click, function(context)
      if self.parent and self.parent.CloseUI then
        self.parent:CloseUI()
      end
    end)
  end
  self.btnKey = {}
  self.widget.buttonBlue = self.rootNode:getChild("buttonBlue")
  if self.widget.buttonBlue then
    self.widget.buttonBlue:setVisible(false)
    self.widget.buttonBlue:setTitle(GetS(3461))
    self:AddEventListener(self.widget.buttonBlue, UIEventType_Click, function(context)
      self:OnManagerDown()
    end)
  end
  self.widget.buttonRed = self.rootNode:getChild("buttonRed")
  if self.widget.buttonRed then
    self.widget.buttonRed:setVisible(false)
    self:AddEventListener(self.widget.buttonRed, UIEventType_Click, function(context)
      self:OnDeleteDown()
    end)
  end
  self.widget.buttonYellow = self.rootNode:getChild("buttonYellow")
  if self.widget.buttonYellow then
    self.widget.buttonYellow:setVisible(false)
    self:AddEventListener(self.widget.buttonYellow, UIEventType_Click, function(context)
      self:OnAddTemplate()
    end)
  end
  self.widget.noTip = self.rootNode:getChild("noTip")
  self.widget.noTipText = self.rootNode:getChild("noTipText")
  if self.widget.noTipText then
    self.widget.noTipText:setText(GetS(100972))
  end
  self.widget.checkbutton = self.rootNode:getChild("checkbutton")
  self:AddEventListener(self.widget.checkbutton, UIEventType_Changed, function(context)
    self:onCheckButtonChanged(self.widget.checkbutton, context, self)
  end)
  self.widget.checkbutton:setSelected(true)
  self.widget.checkbuttonText = self.rootNode:getChild("checkbuttonText")
end

function QuickAddNode:InitUI(openType)
  local roomDesc = AccountManager:getCurWorldDesc()
  if roomDesc and roomDesc.editorSceneSwitch and roomDesc.editorSceneSwitch == 1 then
    self.leftTitle[self.LEFTTYPE.OFFICIAL] = nil
    self.leftTitle[self.LEFTTYPE.SELF] = nil
  else
    self.leftTitle[self.LEFTTYPE.OFFICIAL] = {
      name = GetS(100975)
    }
    self.leftTitle[self.LEFTTYPE.SELF] = {
      name = GetS(100976)
    }
  end
  self:RefreshLeftUI()
end

function QuickAddNode:RefreshLeftUI()
  if self.widget.leftList then
    self.widget.leftList:removeChildren()
    self.leftItems = {}
    for index, value in ipairs(self.leftTitle) do
      local item = self.widget.leftList:addItemFromPool()
      if item then
        self.leftItems[index] = item
        local title = item:getChild("title")
        if title then
          title:setText(value.name)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          self.leftType = index
          self:SelectLeftItem(index)
        end)
      end
    end
    self:SelectLeftItem(self.leftType)
  end
end

function QuickAddNode:SelectLeftItem(listType)
  if self.lastLeftType == listType then
    return
  end
  for index, value in pairs(self.leftItems) do
    local curType = index
    local item = value
    local selected = item:getChild("selected")
    if selected then
      if curType == listType then
        selected:setVisible(true)
      else
        selected:setVisible(false)
      end
    end
  end
  self:ShowList(listType)
  self.lastLeftType = listType
end

function QuickAddNode:ShowList(listType)
  if self.LEFTTYPE.ADDNEW == listType then
    self:RefreshAddNew()
  elseif self.LEFTTYPE.OFFICIAL == listType then
    self:RefreshOfficialTemplate()
  elseif self.LEFTTYPE.SELF == listType then
    self:RefreshSelfTemplate()
  end
end

function QuickAddNode:RefreshAddNew()
  self.widget.addNode:setVisible(true)
  self.widget.templateList:setVisible(false)
  self.widget.templateList:setTouchable(false)
  self.widget.buttonBlue:setVisible(false)
  self.widget.buttonRed:setVisible(false)
  self.widget.buttonYellow:setVisible(false)
  if self.model and self.model.getCurrentNodeData then
    local currentNode = self.model:getCurrentNodeData()
    self.widget.checkbutton:setVisible(nil ~= currentNode)
    self.widget.checkbuttonText:setVisible(nil ~= currentNode)
  end
  self.data.selectList = {}
  self.data.selectNum = 0
  if self.widget.addNewList then
    self.widget.addNewList:removeChildren()
    self.addNewItems = {}
    for index, value in ipairs(self.addNewInfos) do
      local item = self.widget.addNewList:addItemFromPool()
      if item then
        self.addNewItems[value.type] = item
        local title = item:getChild("title")
        if title then
          title:setText(value.name)
        end
        local desc = item:getChild("desc")
        if desc then
          desc:setText(value.desc)
        end
        local icon = item:getChild("icon")
        if icon then
          icon:setIcon(value.icon)
        end
        self:AddEventListener(item, UIEventType_Click, function(context)
          self:SelectAddNewItem(value.type)
        end)
      end
    end
  end
  self.widget.noTip:setVisible(false)
  self.widget.noTipText:setVisible(false)
end

function QuickAddNode:SelectAddNewItem(type)
  if self.parent and self.parent.ShowAddNew then
    self.parent:ShowAddNew(type, self.data.isAddChild)
  end
end

function QuickAddNode:onCheckButtonChanged(context, node)
  local selected = context:isSelected()
  self.data.isAddChild = selected
end

function QuickAddNode:RefreshOfficialTemplate()
  self.widget.addNode:setVisible(false)
  self.widget.templateList:setVisible(true)
  self.widget.templateList:setTouchable(true)
  self.widget.buttonRed:setVisible(false)
  if self.model and self.model.getCurrentNodeData then
    local currentNode = self.model:getCurrentNodeData()
    self.widget.checkbutton:setVisible(nil ~= currentNode)
    self.widget.checkbuttonText:setVisible(nil ~= currentNode)
  end
  self.data.selectList = {}
  self.data.selectNum = 0
  self.data.templateList = {}
  self.data.templateList = GetInst("UIEditorModelManager"):getOfficialModel()
  self:SortOfficealTemplate()
  self:ShowTemplateList()
end

function QuickAddNode:SortOfficealTemplate()
  local ret = {}
  local sortIds = {}
  local removeIds = {}
  local ugcCfg = UGCGetInst("UGCRemoteConfig"):GetConfigByKey(UGCGetInst("UGCRemoteConfig").uiOfficalTemplete)
  if not ugcCfg then
    return
  end
  for index, value in ipairs(ugcCfg) do
    if check_apiid_ver_conditions(value) then
      sortIds[value.uiid] = index
    else
      removeIds[value.uiid] = 1
    end
  end
  local cfgIdx = #ugcCfg + 1
  local templateList = self.data.templateList
  local removeIndexs = {}
  for index, templete in pairs(templateList) do
    if templete.getUiid and removeIds[templete:getUiid()] then
      table.insert(removeIndexs, index)
    elseif not sortIds[templete:getUiid()] then
      sortIds[templete:getUiid()] = cfgIdx
      cfgIdx = cfgIdx + 1
    end
  end
  for i = #removeIndexs, 1, -1 do
    table.remove(templateList, removeIndexs[i])
  end
  table.sort(templateList, function(a, b)
    local aSortId = a.getUiid and a:getUiid() and sortIds[a:getUiid()] or 10000
    local bSortId = b.getUiid and b:getUiid() and sortIds[b:getUiid()] or 10000
    return aSortId < bSortId
  end)
  self.data.templateList = templateList
end

function QuickAddNode:RefreshSelfTemplate()
  self:OnCancelDown()
  self.widget.addNode:setVisible(false)
  self.widget.templateList:setVisible(true)
  self.widget.templateList:setTouchable(true)
  self.widget.buttonRed:setVisible(false)
  if self.model and self.model.getCurrentNodeData then
    local currentNode = self.model:getCurrentNodeData()
    self.widget.checkbutton:setVisible(nil ~= currentNode)
    self.widget.checkbuttonText:setVisible(nil ~= currentNode)
  end
  self.data.selectList = {}
  self.data.selectNum = 0
  self.data.templateList = {}
  self.data.templateList = GetInst("UIEditorModelManager"):getTemplateModel()
  self:SortTemplateList()
  self:ShowTemplateList()
end

function QuickAddNode:SortTemplateList()
  if self.data.templateList then
    table.sort(self.data.templateList, function(a, b)
      return a.data.modifyTime > b.data.modifyTime
    end)
  end
end

function QuickAddNode:ShowTemplateList()
  if nil == self.data.selectID[self.leftType] and nil ~= next(self.data.templateList) then
    local index = next(self.data.templateList)
    if self.data.templateList[index] and self.data.templateList[index].getUiid then
      local uuid = self.data.templateList[index]:getUiid()
      self.data.selectID[self.leftType] = uuid
    end
  end
  self.widget.templateList:removeChildren()
  for index, value in pairs(self.data.templateList) do
    local item = self.widget.templateList:addItemFromPool()
    self:ShowTemplateItem(item, value)
  end
  if self.data.selectID[self.leftType] then
    self:SelectTemplate(self.data.selectID[self.leftType])
  end
  local b_empty = next(self.data.templateList) == nil
  self.widget.buttonYellow:setVisible(not b_empty)
  self.widget.buttonYellow:setTitle(GetS(4094))
  self.widget.buttonBlue:setVisible(not b_empty and self.LEFTTYPE.SELF == self.leftType)
  self.widget.buttonBlue:setTitle(GetS(3461))
  self.widget.noTip:setVisible(b_empty)
  self.widget.noTipText:setVisible(b_empty)
end

function QuickAddNode:ShowTemplateItem(item, data)
  if item then
    local icon = item:getChild("icon")
    local name = item:getChild("name")
    local buttonEditName = item:getChild("buttonEditName")
    local buttonSelect = item:getChild("buttonSelect")
    local img = data:getPicPath()
    local nameTxt = data:getName()
    local uuid = data:getUiid()
    if icon and img and gFunc_isFileExist(img) then
      icon:setIcon(img)
    else
      icon:setIcon("ui/mobile/texture0/bigtex/cjk_tydt02.png")
    end
    if nameTxt and name then
      name:setText(nameTxt)
    end
    if uuid then
      item:setCustomData(uuid)
      self:AddEventListener(item, UIEventType_Click, function(context)
        self:SelectTemplate(uuid)
      end)
      if buttonEditName then
        buttonEditName:setVisible(self.LEFTTYPE.SELF == self.leftType)
        self:AddEventListener(buttonEditName, UIEventType_Click, function(context)
          self:ShowChangeName(uuid)
        end)
      end
      if buttonSelect then
        self:AddEventListener(buttonSelect, UIEventType_Click, function(context)
          self:MulSelectTemplate(uuid, obj)
        end)
      end
    end
  end
end

function QuickAddNode:ShowChangeName(uuid)
  GetInst("MINIUIMessageBox"):ShowRenameBox(self, self.OnRename, nil, uuid)
end

function QuickAddNode:OnRename(text, param)
  GetInst("UIEditorModelManager"):changeTempName(param, text)
  if self.data.rename_key then
    GetInst("MiniUIScheduler"):unreg(self.data.rename_key)
    self.data.rename_key = nil
  end
  self.data.rename_key = GetInst("MiniUIScheduler"):regGloabel(function()
    self.data.rename_key = nil
    self:ShowList(self.leftType)
  end, 0.1, 0, 0, false)
end

function QuickAddNode:SelectTemplate(uuid)
  if self.b_manager then
    return
  end
  self.data.selectID[self.leftType] = uuid
  local children = self.widget.templateList:getChildren()
  for key, value in pairs(children) do
    local node = value
    if node then
      local node_uuid = node:getCustomData()
      local selected = node:getChild("selectedRect")
      if node_uuid and selected then
        if node_uuid == uuid then
          selected:setVisible(true)
        else
          selected:setVisible(false)
        end
      end
    end
  end
end

function QuickAddNode:MulSelectTemplate(uuid, obj)
  local bVisible = false
  if not self.data.selectList[uuid] then
    self.data.selectList[uuid] = uuid
    self.data.selectNum = self.data.selectNum + 1
    bVisible = true
  else
    self.data.selectList[uuid] = nil
    self.data.selectNum = self.data.selectNum - 1
    bVisible = false
  end
  if obj then
    local node = tolua.cast("miniui.GButton")
    if node and node:getParent() then
      local selected = node:getParent():getChild("selected")
      selected:setVisible(bVisible)
    end
  end
  if self.widget.buttonRed then
    self.widget.buttonRed:setVisible(self.data.selectNum > 0)
  end
end

function QuickAddNode:OnManagerDown()
  if self.widget.buttonBlue then
    self.widget.buttonBlue:setTitle(GetS(3798))
    self:AddEventListener(self.widget.buttonBlue, UIEventType_Click, function(context)
      self:OnSelectAll()
    end)
  end
  if self.widget.buttonRed then
    self.widget.buttonRed:setVisible(self.data.selectNum > 0)
  end
  if self.widget.buttonYellow then
    self.widget.buttonYellow:setVisible(true)
    self.widget.buttonYellow:setTitle(GetS(970))
    self:AddEventListener(self.widget.buttonYellow, UIEventType_Click, function(context)
      self:OnCancelDown()
    end)
  end
  self.widget.checkbutton:setVisible(false)
  self.widget.checkbuttonText:setVisible(false)
  self.b_manager = true
  local children = self.widget.templateList:getChildren()
  for key, value in pairs(children) do
    local item = tolua.cast(value, "miniui.GButton")
    if item then
      local unselected = item:getChild("unselected")
      if unselected then
        unselected:setVisible(true)
      end
      local buttonSelect = item:getChild("buttonSelect")
      if buttonSelect then
        buttonSelect:setVisible(true)
      end
      local buttonEditName = item:getChild("buttonEditName")
      if buttonEditName then
        buttonEditName:setVisible(false)
      end
      local selectedRect = item:getChild("selectedRect")
      if selectedRect then
        selectedRect:setVisible(false)
      end
    end
  end
end

function QuickAddNode:OnCancelDown()
  self.data.selectList = {}
  self.data.selectNum = 0
  if self.widget.buttonBlue then
    self.widget.buttonBlue:setTitle(GetS(3461))
    self:AddEventListener(self.widget.buttonBlue, UIEventType_Click, function(context)
      self:OnManagerDown()
    end)
  end
  if self.widget.buttonRed then
    self.widget.buttonRed:setVisible(false)
  end
  if self.widget.buttonYellow then
    local b_empty = next(self.data.templateList) == nil
    self.widget.buttonYellow:setVisible(not b_empty)
    self.widget.buttonYellow:setTitle(GetS(4094))
    self:AddEventListener(self.widget.buttonYellow, UIEventType_Click, function(context)
      self:OnAddTemplate()
    end)
  end
  if self.model and self.model.getCurrentNodeData then
    local currentNode = self.model:getCurrentNodeData()
    self.widget.checkbutton:setVisible(nil ~= currentNode)
    self.widget.checkbuttonText:setVisible(nil ~= currentNode)
  end
  self.b_manager = false
  local children = self.widget.templateList:getChildren()
  for key, value in pairs(children) do
    local item = tolua.cast(value, "miniui.GButton")
    if item then
      local unselected = item:getChild("unselected")
      if unselected then
        unselected:setVisible(false)
      end
      local selected = item:getChild("selected")
      if selected then
        selected:setVisible(false)
      end
      local buttonSelect = item:getChild("buttonSelect")
      if buttonSelect then
        buttonSelect:setVisible(false)
      end
      local buttonEditName = item:getChild("buttonEditName")
      if buttonEditName then
        buttonEditName:setVisible(true)
      end
    end
  end
  self:SelectTemplate(self.data.selectID[self.leftType])
end

function QuickAddNode:OnSelectAll()
  self.data.selectList = {}
  self.data.selectNum = 0
  for key, value in pairs(self.data.templateList) do
    local data = value
    local uuid = data:getUiid()
    self.data.selectList[uuid] = uuid
    self.data.selectNum = self.data.selectNum + 1
  end
  if self.widget.buttonRed then
    self.widget.buttonRed:setVisible(true)
  end
  local children = self.widget.templateList:getChildren()
  for key, value in pairs(children) do
    local node = tolua.cast(value, "miniui.GButton")
    if node then
      local selected = node:getChild("selected")
      if selected then
        selected:setVisible(true)
      end
      local buttonSelect = node:getChild("buttonSelect")
      if buttonSelect then
        buttonSelect:setVisible(true)
      end
    end
  end
end

function QuickAddNode:OnDeleteDown()
  g_developerUI:ShowMessageBox(2, nil, GetS(100973), {
    GetS(969),
    GetS(970)
  }, self, {
    self.OnButtonDeleteSure,
    self.OnButtonDeleteCancel
  }, nil)
end

function QuickAddNode:OnButtonDeleteSure()
  for key, value in pairs(self.data.selectList) do
    local uuid = key
    GetInst("UIEditorModelManager"):delTemplateModel(uuid)
  end
  self:ShowList(self.leftType)
  g_developerUI:HideMessageBox()
end

function QuickAddNode:OnButtonDeleteCancel()
  g_developerUI:HideMessageBox()
end

function QuickAddNode:OnAddTemplate()
  if self.data.selectID[self.leftType] then
    local param = {}
    param.id = self.data.selectID[self.leftType]
    param.isAddToRoot = true
    param.isOfficial = self.leftType == self.LEFTTYPE.OFFICIAL
    if self.data.isAddChild then
      param.isAddToRoot = not self.data.isAddChild
    end
    self:dispatcher(UIEditorMsg.UIEDITOR_MSG.set_ui_add_template_node_ctl, param)
  end
  self.parent:CloseUI()
end
