local ResourceObjSearch = ClassEx("ResourceObjSearch")

function ResourceObjSearch:Init(panel)
  self.root = panel
  self.eventkeys = {}
  self:InitData()
  self:InitUI(panel)
  self.searchText = ""
end

function ResourceObjSearch:InitData()
  local list = getkv("ResourceSideBarObjSearch_records") or {}
  self.recentSearchData = {}
  for key, value in pairs(list) do
    self.recentSearchData[key] = value
  end
end

function ResourceObjSearch:SetModel(model)
  self.model = model
end

function ResourceObjSearch:InitUI(panel)
  self.btnBlack = panel:getChild("btnBlack")
  self.btnClear = panel:getChild("btnClear")
  self.resultTips = panel:getChild("resultTips")
  self.searchInput = panel:getChild("searchInput")
  self.resultList = panel:getChild("resultList")
  self.emptyTip = panel:getChild("emptyTip")
  self.btnClear:setVisible(false)
  self.emptyTip:setVisible(false)
  self.btnDelete = panel:getChild("btnDelete")
  self.recentSearchList = panel:getChild("recentSearchList")
  self.recentSearchText = panel:getChild("recentSearchText")
  local key = FuiRegisterEvent(self.btnDelete, UIEventType_Click, cc.handler(self, function(this, obj, context)
    this:ClearnRecentSearch()
  end))
  table.insert(self.eventkeys, key)
  key = FuiRegisterEvent(self.btnClear, UIEventType_Click, cc.handler(self, function(this, obj, context)
    this:Clear()
  end))
  table.insert(self.eventkeys, key)
  key = FuiRegisterEvent(self.btnBlack, UIEventType_Click, cc.handler(self, function(this, obj, context)
    this:Hide()
  end))
  table.insert(self.eventkeys, key)
  self.accordionSearchMenu = ClassList.AccordionMenu.new(self.resultList)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.searchInput, UIEventType_KeyReturn, function(obj, context)
    self:OnSearch()
  end)
  table.insert(self.eventkeys, key)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.searchInput, UIEventType_LostFocus, function(obj, context)
    self:OnSearch()
  end)
  table.insert(self.eventkeys, key)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.searchInput, UIEventType_TextChange, function(obj, context)
    if self.InputBarTextChange then
      self:InputBarTextChange(obj, context)
    end
  end)
  table.insert(self.eventkeys, key)
  self.evKeyRecentSearchListItemRender = GetInst("MiniUIComponents"):setCallback(self.recentSearchList, "GList.itemRenderer", function(comp, idx, obj)
    if self.RecentSearchListItemRenderer then
      self:RecentSearchListItemRenderer(comp, idx, obj)
    end
  end)
  self:SetRecentSearchVisable(true)
  self:SetSearchListVisable(false)
  key = GetInst("MiniUIEventDispatcher"):addEventListener(self.recentSearchList, UIEventType_ClickItem, function(obj, context)
    if self.RecentSearchListClickItem then
      self:RecentSearchListClickItem(obj, context)
    end
  end)
  table.insert(self.eventkeys, key)
  self.recentSearchList:setNumItems(#self.recentSearchData)
end

function ResourceObjSearch:Show()
  self:Clear()
  self.root:setVisible(true)
end

function ResourceObjSearch:Hide()
  self.root:setVisible(false)
  if self.closeCallBack then
    self.closeCallBack()
  end
  self.searchClickData = nil
end

function ResourceObjSearch:IsOpen()
  return self.root:isVisible()
end

function ResourceObjSearch:GetSerachMenu()
  return self.accordionSearchMenu
end

function ResourceObjSearch:SetCloseCallBakc(fn)
  self.closeCallBack = fn
end

function ResourceObjSearch:Refresh()
  local data = self.model:SearchObj(self.searchText)
  if 0 < #data then
    self:SetSearchListVisable(true)
    self.emptyTip:setVisible(false)
    self.accordionSearchMenu:SetData(data)
    self.accordionSearchMenu:Refresh()
  else
    self:SetSearchListVisable(false)
    self.emptyTip:setVisible(true)
  end
end

function ResourceObjSearch:Clear()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.searchInput:setText("")
  self.btnClear:setVisible(false)
  self:SetRecentSearchVisable(true)
  self:SetSearchListVisable(false)
  self.emptyTip:setVisible(false)
end

function ResourceObjSearch:OnSearch()
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.accordionSearchMenu:ClearSelect()
  local text = self.searchInput:getText()
  text = DefMgr:filterString(text, false)
  self.searchInput:setText(text)
  self.searchText = text or ""
  GetInst("UGCCommon"):UGCStandReportEvent("5008", "MINI_ADVANCEDMODEACTOR_OBJSEARCH", "ObjSearchkeyword", "click", {search_keyword = text})
  if text and text ~= "" then
    self.btnClear:setVisible(true)
  end
  self:AddRecentSearch(text)
  self:SetRecentSearchVisable(false)
  self:SetSearchListVisable(true)
  self:Refresh()
end

function ResourceObjSearch:InputBarTextChange(obj, context)
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  if self.searchInput:getText() == "" then
    self:Clear()
    return
  end
  self.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
    self:OnSearch()
    self.schedulerKey = nil
  end, 1, 0, 0, false)
  local text = self.searchInput:getText()
  text = DefMgr:filterString(text, false)
  self.searchInput:setText(text)
end

function ResourceObjSearch:AddRecentSearch(text)
  if text and text ~= "" then
    if not self.recentSearchData then
      self.recentSearchData = {}
    end
    for index, value in ipairs(self.recentSearchData) do
      if value == text then
        return
      end
    end
    table.insert(self.recentSearchData, 1, text)
    if #self.recentSearchData > 10 then
      self.recentSearchData[11] = nil
    end
    setkv("ResourceSideBarObjSearch_records", self.recentSearchData)
    self.recentSearchList:setNumItems(#self.recentSearchData)
  end
end

function ResourceObjSearch:ClearnRecentSearch()
  self.recentSearchData = {}
  setkv("ResourceSideBarObjSearch_records", self.recentSearchData)
  self.recentSearchList:setNumItems(#self.recentSearchData)
  self:SetRecentSearchVisable(false)
end

function ResourceObjSearch:SetRecentSearchVisable(isVisible)
  self.recentSearchList:setVisible(isVisible)
  self.recentSearchText:setVisible(isVisible)
  self.btnDelete:setVisible(isVisible)
  if isVisible and self.recentSearchData and #self.recentSearchData == 0 then
    self.recentSearchText:setVisible(false)
    self.btnDelete:setVisible(false)
  end
end

function ResourceObjSearch:SetSearchListVisable(isVisible)
  self.resultTips:setVisible(isVisible)
  self.resultList:setVisible(isVisible)
end

function ResourceObjSearch:RecentSearchListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.recentSearchData[idx + 1] then
    local text = DefMgr:filterString(self.recentSearchData[idx + 1])
    item:setText(text)
  end
end

function ResourceObjSearch:RecentSearchListClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local text = item:getText()
  text = DefMgr:filterString(text, false)
  self.searchInput:setText(text)
  self:OnSearch()
end

function ResourceObjSearch:SetItemClickData(data)
  self.searchClickData = data
end

function ResourceObjSearch:GetItemClickData()
  return self.searchClickData
end

function ResourceObjSearch:OnRemove()
  local dispatcher = GetInst("MiniUIEventDispatcher")
  if dispatcher then
    for i = 1, #self.eventkeys do
      dispatcher:clearCallback(self.eventkeys[i])
    end
  end
  self.eventkeys = {}
  self.accordionSearchMenu:OnRemove()
  self.accordionSearchMenu = nil
  if self.schedulerKey then
    GetInst("MiniUIScheduler"):unreg(self.schedulerKey)
    self.schedulerKey = nil
  end
  self.closeCallBack = nil
end
