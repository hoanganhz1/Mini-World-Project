local ResourceSidebarComponentSelector = ClassEx("ResourceSidebarComponentSelector")
local ItemContentConfig = {Title = 1, Component = 2}
local FirstTypeConfig = {
  [1] = {
    name = GetS(587),
    icon = "ui://ugc_resourcesidebar/Image/icons_component/baseIcon"
  },
  [2] = {
    name = GetS(16185),
    icon = "ui://ugc_resourcesidebar/Image/icons_component/gamePlayIcon"
  },
  [3] = {
    name = GetS(8627),
    icon = "ui://ugc_resourcesidebar/Image/Image/icons_component/effectIcon"
  }
}
local SecondTypeConfig = {
  [1] = {
    name = GetS(8507),
    unselect = "ui://ugc_resourcesidebar/Image/icons_component/normalSelect",
    select = "ui://ugc_resourcesidebar/Image/icons_component/normalUnSelect"
  },
  [2] = {
    name = GetS(307000),
    unselect = "ui://ugc_resourcesidebar/Image/icons_component/normalSelect",
    select = "ui://ugc_resourcesidebar/Image/icons_component/normalUnSelect"
  }
}

function ResourceSidebarComponentSelector:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
    self.customIcon = "icons_component/temp1"
    self:InitUI()
    self._msgHandler = GetInst("SceneEditorMsgHandler")
    self.eventData = self:GetEvents()
    self._msgHandler:regByEventTab(self.eventData)
  end
end

function ResourceSidebarComponentSelector:GetEvents()
  local events = {
    [SceneEditorUIDef.common.show_scenenode_selector] = function(eventName, param)
      self:Show(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_selector] = function(eventName, param)
      self:Hide(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_inspector] = function(eventName, param)
      self:Hide(param)
    end,
    [SceneEditorUIDef.common.Goto_Component_List_View] = function(eventName, param)
      self:GoToObjectListView()
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.Scroll_ComponentList_ToIndex)
    end,
    [SceneEditorUIDef.common.return_scenenode_search] = function(eventName, param)
      self:GoToObjectListView()
    end
  }
  return events
end

function ResourceSidebarComponentSelector:MegerComponentConfigData(componentList)
  local configs = {}
  local configsMap = {}
  local csvConfig = GetInst("CsvConfig")
  local lineSize = csvConfig:GetLineNum("ComponentConfig")
  for i = 1, lineSize do
    local row = csvConfig:GetOneLineValues("ComponentConfig", i)
    table.insert(configs, row)
    if row.ScriptPath then
      configsMap[row.ScriptPath] = row
    end
  end
  local megerComponents = {}
  for _, component in ipairs(componentList or {}) do
    local name = component.name
    if component.isDev then
      local temp = {
        IsDev = component.isDev,
        displayName = component.displayName,
        name = name,
        FirstType = 4,
        SecondType = 1,
        ScriptPath = name,
        Icon = self.customIcon,
        SortId = 0
      }
      table.insert(megerComponents, temp)
    elseif name and configsMap[name] then
      local temp = deep_copy_table(configsMap[name])
      temp.isDev = component.isDev
      temp.displayName = component.displayName
      temp.name = name
      table.insert(megerComponents, temp)
    end
  end
  return megerComponents
end

function ResourceSidebarComponentSelector:ConverFirstListData(configs)
  local tempDatas = {}
  for i, row in ipairs(configs or {}) do
    local first = row.FirstType
    local second = row.SecondType
    if not tempDatas[first] then
      tempDatas[first] = {}
    end
    if not tempDatas[first][second] then
      tempDatas[first][second] = {}
    end
    local data = deep_copy_table(row)
    data.idx = i
    table.insert(tempDatas[first][second], data)
  end
  local datas = {}
  for first, firstList in pairs(tempDatas) do
    for second, secondList in pairs(firstList) do
      if 1 < #secondList then
        table.sort(secondList, function(a, b)
          return a.SortId > b.SortId
        end)
      end
      local startIdx = 0
      if datas[first] then
        startIdx = #datas[first]
      end
      for i, row in ipairs(secondList) do
        local first = row.FirstType
        local second = row.SecondType
        if not datas[first] then
          datas[first] = {}
        end
        if i == 1 then
          table.insert(datas[first], {
            itemType = ItemContentConfig.Title,
            SecondType = row.SecondType,
            name = SecondTypeConfig[second].name
          })
        end
        local idx = math.ceil(i / 3) + 1
        idx = idx + startIdx
        if not datas[first][idx] then
          datas[first][idx] = {
            itemType = ItemContentConfig.Component,
            SecondType = row.SecondType
          }
        end
        table.insert(datas[first][idx], row)
      end
    end
  end
  return tempDatas, datas
end

function ResourceSidebarComponentSelector:GetSecondListData(first)
  local datas = {}
  for i, itemList in ipairs(self.uiDatas[first] or {}) do
    table.insert(datas, itemList)
  end
  return datas
end

function ResourceSidebarComponentSelector:GetSecondType(first, index)
  if not (self.uiDatas and self.uiDatas[first]) or not self.uiDatas[first][index] then
    return -1
  end
  return self.uiDatas[first][index].SecondType
end

function ResourceSidebarComponentSelector:GetScrollViewIndex(first, second)
  local datas = self:GetSecondListData(first)
  for idx, itemList in ipairs(datas or {}) do
    if itemList.SecondType == second then
      return idx
    end
  end
  return -1
end

function ResourceSidebarComponentSelector:SelectFirstPage(first)
  if not (first and self.curPage) or first > #FirstTypeConfig then
    return
  end
  self.curPage.first = first
  local firstChilds = self.widgets.selectorFirstList:getChildren()
  for idx, child in ipairs(firstChilds or {}) do
    local index = child:getCustomData()
    if index == first then
      child:setSelected(true)
    else
      child:setSelected(false)
    end
  end
end

function ResourceSidebarComponentSelector:SelectSecondPage(second)
  if not (second and self.curPage) or second > #SecondTypeConfig then
    return
  end
  self.curPage.second = second
  local secondChilds = self.widgets.selectorSecondList:getChildren()
  for idx, child in ipairs(secondChilds or {}) do
    if idx == second then
      child:setSelected(true)
    else
      child:setSelected(false)
    end
  end
end

function ResourceSidebarComponentSelector:SelectPage(datas, first, second)
  if not datas then
    return
  end
  first = first or 1
  second = second or 1
  if not datas[first] or not datas[first][second] then
    return
  end
  self.curPage.first = first
  self.curPage.second = second
  local count = 0
  self.firstDatas = {}
  for key, value in pairs(datas or {}) do
    count = count + 1
    table.insert(self.firstDatas, {index = key, data = value})
  end
  self.widgets.selectorFirstList:setNumItems(count)
  if self.classifyData and self.classifyData[first] then
    self.widgets.selectorSecondList:setNumItems(#self.classifyData[first])
  else
    self.widgets.selectorSecondList:setNumItems(0)
  end
  local secondList = self:GetSecondListData(first)
  self.widgets.selectorItemList:setNumItems(#secondList)
  for idx, item in ipairs(secondList) do
    if item.SecondType == second then
      self.widgets.selectorItemList:scrollToView(idx, false, false)
      break
    end
  end
  self:SelectFirstPage(first)
  self:SelectSecondPage(second)
end

function ResourceSidebarComponentSelector:ShowMainComponents()
  local objId = GetInst("ParamsManager"):GetObjId()
  if objId then
    local componentList = UGCGetInst("RuleMgr"):GetCanAddComponentList(objId)
    if not componentList or #componentList == 0 then
      ShowGameTips(GetS(300542))
      return false
    end
    self.configs = self:MegerComponentConfigData(componentList)
    self.classifyData, self.uiDatas = self:ConverFirstListData(self.configs)
    if not self.uiDatas then
      return false
    end
    self.curPage = {first = 1, second = 1}
    for idx, value in ipairs(FirstTypeConfig or {}) do
      if self.uiDatas[idx] then
        self.curPage.first = idx
        break
      end
    end
    self:SelectPage(self.uiDatas, self.curPage.first, self.curPage.second)
    self.root:setVisible(true)
    return true
  end
  return false
end

function ResourceSidebarComponentSelector:ShowSearchComponents()
  local searchList = {}
  self.classifyData, self.uiDatas = self:ConverFirstListData(searchList)
  self:SelectPage(self.uiDatas, 1, 1)
end

function ResourceSidebarComponentSelector:Show(param)
  if param and param.objId then
    self.objId = param.objId
  end
  if not self:ShowMainComponents() then
    self:GoToObjectListView()
  end
end

function ResourceSidebarComponentSelector:Hide()
  self.root:setVisible(false)
end

function ResourceSidebarComponentSelector:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.selectorFirstList = self.root:getChildByPath("firstList")
    self.widgets.selectorSecondList = self.root:getChildByPath("secondList")
    self.widgets.selectorItemList = self.root:getChildByPath("itemList")
    self.widgets.selectorSearch = self.root:getChildByPath("search")
    self.widgets.mask = self.root:getChildByPath("mask")
    self:RegisterUIEvents()
    self.root:setVisible(false)
  end
end

function ResourceSidebarComponentSelector:OnRemove()
  self._msgHandler:unregByEventTab(self.eventData)
  self:UnRegisterUIEvents()
  self.configs = nil
  self.uiDatas = nil
  self.curPage = nil
end

function ResourceSidebarComponentSelector:Reset()
end

function ResourceSidebarComponentSelector:FirstListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  if idx <= #FirstTypeConfig and self.uiDatas[idx] and #self.uiDatas[idx] >= 1 then
    self.curPage.first = idx
    self.curPage.second = 1
    if self.classifyData and self.classifyData[idx] then
      self.widgets.selectorSecondList:setNumItems(#self.classifyData[idx])
    else
      self.widgets.selectorSecondList:setNumItems(0)
    end
    local secondList = self:GetSecondListData(idx)
    self.widgets.selectorItemList:setNumItems(#secondList)
    self.widgets.selectorItemList:scrollToView(0, false, false)
    self:SelectFirstPage(idx)
    self:SelectSecondPage(1)
  end
end

function ResourceSidebarComponentSelector:FirstListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.firstDatas and self.firstDatas[idx] then
    local firstIdx = self.firstDatas[idx].index
    if firstIdx then
      item:setCustomData(firstIdx)
      local icon = item:getChild("icon")
      local title = item:getChild("title")
      if FirstTypeConfig[firstIdx] and FirstTypeConfig[firstIdx].icon and FirstTypeConfig[firstIdx].name then
        icon:setIcon(FirstTypeConfig[firstIdx].icon)
        title:setText(FirstTypeConfig[firstIdx].name)
      end
    end
  end
end

function ResourceSidebarComponentSelector:SecondListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  if not self.curPage.first or self.curPage.first > #self.uiDatas then
    return
  end
  if idx <= #SecondTypeConfig and idx <= #self.uiDatas[self.curPage.first] then
    self.curPage.second = idx
    local secondList = self:GetSecondListData(self.curPage.first)
    self.widgets.selectorItemList:setNumItems(#secondList)
    local scrollToIdx = self:GetScrollViewIndex(self.curPage.first, idx)
    if -1 < scrollToIdx then
      self.widgets.selectorItemList:scrollToView(scrollToIdx, false, false)
    end
    self:SelectSecondPage(idx)
  end
end

function ResourceSidebarComponentSelector:SecondListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and SecondTypeConfig[idx] then
    item:setCustomData(idx)
    local icon = item:getChild("icon")
    local title = item:getChild("title")
    if SecondTypeConfig[idx].select then
      item:setIcon(SecondTypeConfig[idx].select)
    end
    if SecondTypeConfig[idx].unselect then
      item:setSelectedIcon(SecondTypeConfig[idx].unselect)
    end
    title:setText(SecondTypeConfig[idx].name)
  end
end

function ResourceSidebarComponentSelector:ListItemClick(obj, context)
  if not (self.curPage and self.curPage.first) or not self.curPage.second then
    return
  end
  local item = tolua.cast(obj, "miniui.GObject")
  if item then
    local idx = item:getCustomData()
    if self.configs and self.configs[idx] then
      local data = self.configs[idx]
      local id = data.id
      local scriptPath = data.ScriptPath
      local SceneProject = GetInst("SceneProjectMgr"):GetCurProject()
      local sceneNode = SceneProject:GetNodeByInstanceId(GetInst("ParamsManager"):GetObjId())
      if sceneNode then
        local component = sceneNode:GetComponentByName(scriptPath)
        if component then
          return
        end
      end
      if scriptPath == "ActionGroup" or scriptPath == "Rebound" then
        if game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType].getValue then
          local value = game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]:getValue()
          if not value then
            local param = {
              rihtCallback = function()
                if game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerCollision]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerCollision].setValue then
                  game_setting[GameBaseSettingUtils.RuleId.PlayerCollision]:setValue(true)
                end
                if game_setting and type(game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]) == "table" and game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType].setValue then
                  game_setting[GameBaseSettingUtils.RuleId.PlayerPhysType]:setValue(true)
                end
                local curCmd = ClassList.SceneTreeCmdComponentAdd.new({
                  objId = GetInst("ParamsManager"):GetObjId(),
                  componentId = scriptPath
                })
                GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
                self:GoToObjectListView()
                GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "AddComp", "click", {
                  standby1 = scriptPath,
                  standby2 = string.format("%d#%d", data.FirstType, data.SecondType)
                })
              end,
              leftCallback = function(data)
              end,
              width = 654,
              fontSize = 24,
              showText = GetS(300629)
            }
            GetInst("ComDiaLogMgr"):ShowDialog(param)
          else
            local curCmd = ClassList.SceneTreeCmdComponentAdd.new({
              objId = GetInst("ParamsManager"):GetObjId(),
              componentId = scriptPath
            })
            GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
            self:GoToObjectListView()
            GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "AddComp", "click", {
              standby1 = scriptPath,
              standby2 = string.format("%d#%d", data.FirstType, data.SecondType)
            })
          end
        end
      else
        local curCmd = ClassList.SceneTreeCmdComponentAdd.new({
          objId = GetInst("ParamsManager"):GetObjId(),
          componentId = scriptPath
        })
        GetInst("SceneEditorCmdManager"):AddAndExecuteCmd(curCmd)
        self:GoToObjectListView()
        GetInst("UGCCommon"):UGCStandReportEvent("5008", "OBJECT_CARD", "AddComp", "click", {
          standby1 = scriptPath,
          standby2 = string.format("%d#%d", data.FirstType, data.SecondType)
        })
      end
    end
  end
end

function ResourceSidebarComponentSelector:ListItemRenderer(comp, idx, obj)
  if not (self.curPage and self.curPage.first) or not self.curPage.second then
    return
  end
  local itemPanel = tolua.cast(obj, "miniui.GObject")
  if itemPanel then
    local first = self.curPage.first
    local second = self.curPage.second
    local secondList = self:GetSecondListData(first)
    if secondList then
      idx = idx + 1
      local itemList = secondList[idx]
      if itemList then
        if itemList.itemType == ItemContentConfig.Title then
          local text = itemPanel:getChild("title")
          text:setText(itemList.name)
        elseif itemList.itemType == ItemContentConfig.Component then
          for i = 1, 3 do
            local item = itemPanel:getChild("item" .. i)
            item:setVisible(false)
          end
          local objId = GetInst("ParamsManager"):GetObjId()
          local gameObject = UGCGetInst("GameObjectMgr"):GetGameObject(objId)
          for i, itemData in ipairs(itemList) do
            local item = itemPanel:getChild("item" .. i)
            item:setVisible(true)
            local controller = item:getController("status")
            if controller and gameObject then
              if gameObject:HasComponent(itemData.ScriptPath) then
                controller:setSelectedIndex(1)
              else
                controller:setSelectedIndex(0)
              end
            end
            local icon = item:getChild("icon")
            local text = item:getChild("text")
            local url = string.format("ui://ugc_resourcesidebar/Image/%s", itemData.Icon)
            icon:setIcon(url)
            if itemData.isDev then
              text:setText(itemData.displayName or "")
            else
              text:setText(GetS(itemData.NameId))
            end
            item:setCustomData(itemData.idx)
            if item.clickHandle then
              GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.clickHandle)
              item.clickHandle = nil
            end
            item.clickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
              self:ListItemClick(obj, context)
            end)
          end
        end
      end
    end
  end
end

function ResourceSidebarComponentSelector:ListItemProvider(comp, idx)
  if not (self.curPage and self.curPage.first) or not self.curPage.second then
    return "ui://ugc_resourcesidebar/itemPanel"
  end
  local first = self.curPage.first
  local second = self.curPage.second
  idx = idx + 1
  if self.uiDatas[first] and self.uiDatas[first][idx] then
    local itemList = self.uiDatas[first][idx]
    if itemList.itemType == ItemContentConfig.Component then
      return "ui://ugc_resourcesidebar/itemPanel"
    elseif itemList.itemType == ItemContentConfig.Title then
      return "ui://ugc_resourcesidebar/TitlePanel"
    end
  end
  return "ui://ugc_resourcesidebar/itemPanel"
end

function ResourceSidebarComponentSelector:MaskClick()
  self:GoToObjectListView()
end

function ResourceSidebarComponentSelector:GoToObjectListView()
  self:Hide()
  self._msgHandler:dispatcher(SceneEditorUIDef.common.hide_scenenode_search)
  self._msgHandler:dispatcher(SceneEditorUIDef.common.show_scenenode_inspector_2, {
    objId = self.objId
  })
end

function ResourceSidebarComponentSelector:RegisterUIEvents()
  self.fisstListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectorFirstList, UIEventType_ClickItem, function(obj, context)
    if self.FirstListClickItem then
      self:FirstListClickItem(obj, context)
    end
  end)
  self.firstListRendered = GetInst("MiniUIComponents"):setCallback(self.widgets.selectorFirstList, "GList.itemRenderer", function(comp, idx, obj)
    if self.FirstListItemRenderer then
      self:FirstListItemRenderer(comp, idx, obj)
    end
  end)
  self.secondListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectorSecondList, UIEventType_ClickItem, function(obj, context)
    if self.SecondListClickItem then
      self:SecondListClickItem(obj, context)
    end
  end)
  self.secondListRenderer = GetInst("MiniUIComponents"):setCallback(self.widgets.selectorSecondList, "GList.itemRenderer", function(comp, idx, obj)
    if self.SecondListItemRenderer then
      self:SecondListItemRenderer(comp, idx, obj)
    end
  end)
  self.itemListRendered = GetInst("MiniUIComponents"):setCallback(self.widgets.selectorItemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.itemListProvider = GetInst("MiniUIComponents"):setCallback(self.widgets.selectorItemList, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.widgets.selectorItemList:setVirtual()
  self.searchClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.selectorSearch, UIEventType_Click, function(obj, context)
    if self.SearchClick then
      self:SearchClick(obj, context)
    end
  end)
  self.maskClickHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.mask, UIEventType_Click, function(obj, context)
    if self.MaskClick then
      self:MaskClick(obj, context)
    end
  end)
end

function ResourceSidebarComponentSelector:UnRegisterUIEvents()
  if self.fisstListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorFirstList, self.fisstListClick)
    self.fisstListClick = nil
  end
  if self.firstListRendered then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorFirstList, self.firstListRendered)
    self.firstListRendered = nil
  end
  if self.secondListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorSecondList, self.secondListClick)
    self.secondListClick = nil
  end
  if self.secondListRenderer then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorSecondList, self.secondListRenderer)
    self.secondListRenderer = nil
  end
  if self.itemListRendered then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorItemList, self.itemListRendered)
    self.itemListRendered = nil
  end
  if self.itemListProvider then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorItemList, self.itemListProvider)
    self.itemListProvider = nil
  end
  if self.searchClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.selectorSearch, self.searchClickHandle)
    self.searchClickHandle = nil
  end
  if self.maskClickHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.mask, self.maskClickHandle)
    self.maskClickHandle = nil
  end
end

function ResourceSidebarComponentSelector:getSearchResult(text)
  if not text or string.len(text) == 0 or not self.configs then
    return {}
  end
  local searchList = {
    ItemNameList = {}
  }
  for idx, row in ipairs(self.configs) do
    table.insert(searchList.ItemNameList, GetS(row.NameId))
  end
  local idxs = SearchAlgorithm.Search(text, searchList, false)
  local uiDatas = {}
  for i = #idxs, 1, -1 do
    local idx = idxs[i]
    if self.configs[idx] then
      local data = deep_copy_table(self.configs[idx])
      data.itemType = ItemContentConfig.Component
      table.insert(uiDatas, data)
    end
  end
  return uiDatas
end

function ResourceSidebarComponentSelector:SearchClick(obj, context)
  if not self.configs then
    return
  end
  self._msgHandler:dispatcher(SceneEditorUIDef.common.show_scenenode_search, {
    objId = self.objId,
    configs = self.configs,
    typeConfig = FirstTypeConfig
  })
end
