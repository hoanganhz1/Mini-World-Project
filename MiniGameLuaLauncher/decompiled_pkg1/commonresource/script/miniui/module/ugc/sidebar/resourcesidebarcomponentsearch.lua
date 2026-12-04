local ResourceSidebarComponentSearch = ClassEx("ResourceSidebarComponentSearch")
local ItemContentConfig = {Title = 1, Component = 2}
local FirstTypeConfig = {
  [1] = {
    name = "\229\159\186\231\161\128",
    icon = "ui://ugc_resourcesidebar/Image/icons/icon_music_1"
  },
  [2] = {
    name = "\231\142\169\230\179\149",
    icon = "ui://ugc_resourcesidebar/Image/icons/icon_music_2"
  },
  [3] = {
    name = "\230\149\136\230\158\156",
    icon = "ui://ugc_resourcesidebar/Image/icons/icon_music_3"
  },
  [4] = {
    name = "\232\135\170\229\174\154\228\185\137",
    icon = "ui://ugc_resourcesidebar/Image/icons/icon_music_3"
  }
}
local MaxHistoryCount = 10

function ResourceSidebarComponentSearch:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self:InitUI()
    self._msgHandler = GetInst("SceneEditorMsgHandler")
    self.eventData = self:GetEvents()
    self._msgHandler:regByEventTab(self.eventData)
  end
  self.typeConfig = FirstTypeConfig
  self.resualTypes = {}
end

function ResourceSidebarComponentSearch:GetEvents()
  local events = {
    [SceneEditorUIDef.common.show_scenenode_search] = function(eventName, param)
      self:Show(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_search] = function(eventName, param)
      self:Hide(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_selector] = function(eventName, param)
      self:Hide(param)
    end,
    [SceneEditorUIDef.common.hide_scenenode_inspector] = function(eventName, param)
      self:Hide(param)
    end
  }
  return events
end

function ResourceSidebarComponentSearch:Show(param)
  if not self.root then
    return
  end
  self.root:setVisible(true)
  if param then
    if param.objId then
      self.objId = param.objId
    end
    if param.configs then
      self.configs = param.configs
    end
    if param.typeConfig then
      self.typeConfig = param.typeConfig
    end
  end
  self:ShowRecentSearchRecords()
end

function ResourceSidebarComponentSearch:Hide()
  if self.root then
    self.root:setVisible(false)
  end
  self:UnRegSearchSchedule()
end

function ResourceSidebarComponentSearch:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.searchCatList = self.root:getChildByPath("catList")
    self.widgets.searchHistoryList = self.root:getChildByPath("recentSearchList")
    self.widgets.searchItemList = self.root:getChildByPath("resultList")
    self.widgets.searchClose = self.root:getChildByPath("closeBtn")
    self.widgets.searchClear = self.root:getChildByPath("clearBtn")
    self.widgets.searchInput = self.root:getChildByPath("searchInput")
    self.searchController = self.root:getController("type")
    self:RegisterUIEvents()
    self.root:setVisible(false)
  end
end

function ResourceSidebarComponentSearch:OnRemove()
  self._msgHandler:unregByEventTab(self.eventData)
  self:UnRegisterUIEvents()
  self:UnRegSearchSchedule()
  self.configs = nil
  self.uiDatas = nil
  self.resultDatas = nil
  self.classifyData = nil
  self.resualTypes = nil
end

function ResourceSidebarComponentSearch:Reset()
end

function ResourceSidebarComponentSearch:ShowRecentSearchRecords()
  if self.searchController then
    self.searchController:setSelectedIndex(0)
  end
  local list = getkv("ResourceSideComponentSearch_records") or {}
  self.recentSearchTextList = {}
  for key, value in pairs(list) do
    self.recentSearchTextList[key] = {
      name = value.name
    }
  end
  self.widgets.searchHistoryList:setNumItems(#self.recentSearchTextList)
end

function ResourceSidebarComponentSearch:SearchHistoryListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  text = DefMgr:filterString(text, false)
  self.widgets.searchInput:setText(text)
  self:SearchClick(obj, context)
end

function ResourceSidebarComponentSearch:SearchHistoryListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchTextList[idx + 1] then
    local text = DefMgr:filterString(self.recentSearchTextList[idx + 1].name, false)
    item:setText(text)
  end
end

function ResourceSidebarComponentSearch:searchClearClick()
  self.recentSearchTextList = {}
  setkv("ResourceSideComponentSearch_records", self.recentSearchTextList)
  self:ShowRecentSearchRecords()
end

function ResourceSidebarComponentSearch:searchCloseClick()
  self:Hide()
end

function ResourceSidebarComponentSearch:InputBarKeyReturn(obj, context)
  self:SearchClick(obj, context)
end

function ResourceSidebarComponentSearch:InputBarTextChange(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "[\r\n]+", "")
  if text == "" then
    self:ShowRecentSearchRecords()
  end
  self:RegSearchSchedule()
end

function ResourceSidebarComponentSearch:InputBarGainFocus(obj, context)
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "[\r\n]+", "")
  self.widgets.searchInput:setText(text)
end

function ResourceSidebarComponentSearch:InputBarLostFocus(obj, context)
end

function ResourceSidebarComponentSearch:UnRegSearchSchedule()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
end

function ResourceSidebarComponentSearch:RegSearchSchedule()
  self:UnRegSearchSchedule()
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:SearchClick()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
end

function ResourceSidebarComponentSearch:GoToObjectListView()
  self:Hide()
  self._msgHandler:dispatcher(SceneEditorUIDef.common.return_scenenode_search)
end

function ResourceSidebarComponentSearch:RegisterUIEvents()
  self.searchClearHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchClear, UIEventType_Click, function(obj, context)
    if self.searchClearClick then
      self:searchClearClick(obj, context)
    end
  end)
  self.searchCloseHandle = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchClose, UIEventType_Click, function(obj, context)
    if self.searchCloseClick then
      self:searchCloseClick(obj, context)
    end
  end)
  self.searchCatListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchCatList, UIEventType_ClickItem, function(obj, context)
    if self.SearchCatListClickItem then
      self:SearchCatListClickItem(obj, context)
    end
  end)
  self.searchCatListRenderer = GetInst("MiniUIComponents"):setCallback(self.widgets.searchCatList, "GList.itemRenderer", function(comp, idx, obj)
    if self.SearchCatListItemRenderer then
      self:SearchCatListItemRenderer(comp, idx, obj)
    end
  end)
  self.searchHistoryListClick = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchHistoryList, UIEventType_ClickItem, function(obj, context)
    if self.SearchHistoryListClickItem then
      self:SearchHistoryListClickItem(obj, context)
    end
  end)
  self.searchHistoryListRenderer = GetInst("MiniUIComponents"):setCallback(self.widgets.searchHistoryList, "GList.itemRenderer", function(comp, idx, obj)
    if self.SearchHistoryListItemRenderer then
      self:SearchHistoryListItemRenderer(comp, idx, obj)
    end
  end)
  self.itemListRendered = GetInst("MiniUIComponents"):setCallback(self.widgets.searchItemList, "GList.itemRenderer", function(comp, idx, obj)
    if self.ListItemRenderer then
      self:ListItemRenderer(comp, idx, obj)
    end
  end)
  self.itemListProvider = GetInst("MiniUIComponents"):setCallback(self.widgets.searchItemList, "GList.itemProvider", function(comp, index)
    if self.ListItemProvider then
      return self:ListItemProvider(comp, index)
    end
  end)
  self.widgets.searchItemList:setVirtual()
  self.evKeyInputKeyReturn = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_KeyReturn, function(obj, context)
    if self.InputBarKeyReturn then
      self:InputBarKeyReturn(obj, context)
    end
  end)
  self.evKeyInputTextChange = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_TextChange, function(obj, context)
    if self.InputBarTextChange then
      self:InputBarTextChange(obj, context)
    end
  end)
  self.evKeyInputGainFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_GainFocus, function(obj, context)
    if self.InputBarGainFocus then
      self:InputBarGainFocus(obj, context)
    end
  end)
  self.evKeyInputLostFocus = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.searchInput, UIEventType_LostFocus, function(obj, context)
    if self.InputBarLostFocus then
      self:InputBarLostFocus(obj, context)
    end
  end)
end

function ResourceSidebarComponentSearch:UnRegisterUIEvents()
  if self.searchClearHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchClear, self.searchClearHandle)
    self.searchClearHandle = nil
  end
  if self.searchCloseHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchClose, self.searchCloseHandle)
    self.searchCloseHandle = nil
  end
  if self.searchCatListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchCatList, self.searchCatListClick)
    self.searchCatListClick = nil
  end
  if self.searchCatListRenderer then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchCatList, self.searchCatListRenderer)
    self.searchCatListRenderer = nil
  end
  if self.searchHistoryListClick then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchHistoryList, self.searchHistoryListClick)
    self.searchHistoryListClick = nil
  end
  if self.searchHistoryListRenderer then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchHistoryList, self.searchHistoryListRenderer)
    self.searchHistoryListRenderer = nil
  end
  if self.itemListRendered then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchItemList, self.itemListRendered)
    self.itemListRendered = nil
  end
  if self.itemListProvider then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchItemList, self.itemListProvider)
    self.itemListProvider = nil
  end
  if self.evKeyInputKeyReturn then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.evKeyInputKeyReturn)
    self.evKeyInputKeyReturn = nil
  end
  if self.evKeyInputTextChange then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.evKeyInputTextChange)
    self.evKeyInputTextChange = nil
  end
  if self.evKeyInputGainFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.evKeyInputGainFocus)
    self.evKeyInputGainFocus = nil
  end
  if self.evKeyInputLostFocus then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.searchInput, self.evKeyInputLostFocus)
    self.evKeyInputLostFocus = nil
  end
end

function ResourceSidebarComponentSearch:SearchClick(obj, context)
  self:UnRegSearchSchedule()
  self.resultDatas = nil
  self.classifyData = nil
  self.resualTypes = nil
  self.uiDatas = nil
  local text = self.widgets.searchInput:getText()
  text = string.gsub(text, "^%s*(.-)%s*$", "%1")
  text = DefMgr:filterString(text, false)
  if not text or text == "" then
    return
  end
  self.widgets.searchInput:setText(text)
  self:AddRecentSearch(text)
  if self.configs then
    local searchList = {
      ItemNameList = {}
    }
    for idx, row in ipairs(self.configs) do
      table.insert(searchList.ItemNameList, GetS(row.NameId))
    end
    local idxs = SearchAlgorithm.Search(text, searchList, false)
    local datas = {}
    for i = #idxs, 1, -1 do
      local idx = idxs[i]
      if self.configs[idx] then
        local data = deep_copy_table(self.configs[idx])
        data.itemType = ItemContentConfig.Component
        table.insert(datas, data)
      end
    end
    if #datas == 0 then
      if self.searchController then
        self.searchController:setSelectedIndex(2)
      end
      return
    else
      if self.searchController then
        self.searchController:setSelectedIndex(1)
      end
      self.resultDatas = datas
      self.classifyData, self.resualTypes, self.uiDatas = self:ConverListData(datas)
      self:ShowSearchResult()
      return
    end
  elseif self.searchController then
    self.searchController:setSelectedIndex(2)
  end
end

function ResourceSidebarComponentSearch:ConverListData(datas)
  local classifyData = {}
  for i, row in ipairs(datas or {}) do
    local first = row.FirstType
    if not classifyData[first] then
      classifyData[first] = {}
    end
    local data = deep_copy_table(row)
    data.idx = i
    table.insert(classifyData[first], data)
  end
  local types = {}
  local uiDatas = {}
  for first, firstList in pairs(classifyData) do
    table.insert(types, first)
    if 1 < #firstList then
      table.sort(firstList, function(a, b)
        return a.SortId > b.SortId
      end)
    end
    local startIdx = 0
    if uiDatas then
      startIdx = #uiDatas
    end
    for i, row in ipairs(firstList) do
      local first = row.FirstType
      if i == 1 then
        table.insert(uiDatas, {
          itemType = ItemContentConfig.Title,
          FirstType = row.FirstType,
          name = self.typeConfig[first].name
        })
      end
      local idx = math.ceil(i / 3) + 1
      idx = idx + startIdx
      if not uiDatas[idx] then
        uiDatas[idx] = {
          itemType = ItemContentConfig.Component,
          FirstType = row.FirstType
        }
      end
      table.insert(uiDatas[idx], row)
    end
  end
  return classifyData, types, uiDatas
end

function ResourceSidebarComponentSearch:AddRecentSearch(text)
  if text == "" then
    return
  end
  if not self.recentSearchTextList then
    self.recentSearchTextList = {}
  end
  for index, value in ipairs(self.recentSearchTextList) do
    if value.name == text then
      return
    end
  end
  table.insert(self.recentSearchTextList, 1, {name = text})
  if #self.recentSearchTextList > MaxHistoryCount then
    self.recentSearchTextList[MaxHistoryCount + 1] = nil
  end
  setkv("ResourceSideComponentSearch_records", self.recentSearchTextList)
end

function ResourceSidebarComponentSearch:GetScrollViewIndex(idx)
  local datas = self.uiDatas
  for idx, itemList in ipairs(datas or {}) do
    if itemList.SecondType == second then
      return idx
    end
  end
  return -1
end

function ResourceSidebarComponentSearch:SelectPage(page)
  if not page or page > #self.resualTypes then
    return
  end
  self.widgets.searchCatList:setNumItems(#self.resualTypes)
  local childs = self.widgets.searchCatList:getChildren()
  for idx, child in ipairs(childs or {}) do
    local index = child:getCustomData()
    if idx == index then
      child:setSelected(true)
    else
      child:setSelected(false)
    end
  end
  self.widgets.searchItemList:setNumItems(#self.uiDatas)
  local scrollToIdx = self:GetScrollViewIndex(idx)
  if -1 < scrollToIdx then
    self.widgets.searchItemList:scrollToView(scrollToIdx, false, false)
  end
end

function ResourceSidebarComponentSearch:ShowSearchResult()
  if not self.uiDatas or not self.resualTypes then
    return
  end
  self:SelectPage(1)
end

function ResourceSidebarComponentSearch:SearchCatListItemRenderer(comp, idx, obj)
  idx = idx + 1
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.resualTypes and self.resualTypes[idx] then
    local firstType = self.resualTypes[idx]
    item:setCustomData(idx)
    local icon = item:getChild("icon")
    local title = item:getChild("title")
    icon:setIcon(self.typeConfig[firstType].icon)
    title:setText(self.typeConfig[firstType].name)
  end
end

function ResourceSidebarComponentSearch:SearchCatListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local idx = item:getCustomData()
  self:SelectPage(idx)
end

function ResourceSidebarComponentSearch:ListItemProvider(comp, idx)
  idx = idx + 1
  if self.uiDatas and self.uiDatas[idx] then
    local itemList = self.uiDatas[idx]
    if itemList.itemType == ItemContentConfig.Component then
      return "ui://ugc_resourcesidebar/itemPanel"
    elseif itemList.itemType == ItemContentConfig.Title then
      return "ui://ugc_resourcesidebar/TitlePanel"
    end
  end
  return "ui://ugc_resourcesidebar/itemPanel"
end

function ResourceSidebarComponentSearch:ListItemRenderer(comp, idx, obj)
  local itemPanel = tolua.cast(obj, "miniui.GObject")
  if itemPanel and self.uiDatas then
    idx = idx + 1
    local itemList = self.uiDatas[idx]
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

function ResourceSidebarComponentSearch:ListItemClick(obj, context)
  local item = tolua.cast(obj, "miniui.GObject")
  if item then
    local idx = item:getCustomData()
    if self.resultDatas and self.resultDatas[idx] then
      local data = self.resultDatas[idx]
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
