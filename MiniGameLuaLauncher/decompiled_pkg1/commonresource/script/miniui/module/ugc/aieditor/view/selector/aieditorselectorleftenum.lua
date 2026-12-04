local AIEditorSelectorLeftEnum = ClassEx("AIEditorSelectorLeftEnum", ClassList.AIEditorSelectorLeftCommon)

function AIEditorSelectorLeftEnum:Init(param)
  if not param.root then
    return
  end
  self.m_parentview = param.view
  self.mainPanel = param.root
  self.btnPadding = {width = 3, height = 0}
  self.btnOriSize = {width = 80, height = 80}
  self:LinkUI()
  self:RegisterEvent()
end

function AIEditorSelectorLeftEnum:OnShow(paramData, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  if isInit then
    self.result = nil
    if paramData then
      self.paramData = paramData
      self.m_Data = GetInst("VisualCodeDataManager"):GetEnumDefByType(self.paramData.itype)
      self:InitList(self.m_Data, self.paramData.defaultValue)
      self.widgets.titleText:setText(self.paramData.name)
    end
  end
end

function AIEditorSelectorLeftEnum:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function AIEditorSelectorLeftEnum:OnRemove()
  self:UnRegisterEvent()
end

function AIEditorSelectorLeftEnum:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.titleText = self.mainPanel:getChild("title")
  self.widgets.enumBtnList = self.mainPanel:getChild("btnList")
  self.widgets.searchBtn = self.mainPanel:getChild("searchBtn")
end

function AIEditorSelectorLeftEnum:RegisterEvent()
  self.widgets.enumBtnList:addEventListener(UIEventType_ClickItem, function(context)
    self:OnEnumListItemClicked(context)
  end)
  GetInst("AIEditorFunction"):SetCallBack(self.widgets.enumBtnList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnEnumListItemRenderer(comp, idx, obj)
  end)
  self.widgets.searchBtn:addEventListener(UIEventType_Click, function(context)
    self:OnSearchBtnClicked()
  end)
end

function AIEditorSelectorLeftEnum:UnRegisterEvent()
end

function AIEditorSelectorLeftEnum:OnEnumListItemClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local index = self.widgets.enumBtnList:getSelectedIndex()
  self:SetResult(self.m_Data[index + 1])
end

function AIEditorSelectorLeftEnum:OnEnumListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.m_Data[idx + 1] and self.m_Data[idx + 1].Name then
    self:UpdateItemUI(item, self.m_Data[idx + 1])
  end
end

function AIEditorSelectorLeftEnum:UpdateItemUI(item, data, index)
  item:setText(data.Name)
  item:setTitleFontSize(18)
  item:setCustomData(index)
end

function AIEditorSelectorLeftEnum:InitList(m_Data, defaultValue)
  if not m_Data then
    return
  end
  if self.widgets.enumBtnList then
    self.widgets.enumBtnList:setNumItems(#m_Data)
    self:SetChecked(defaultValue, false)
  end
end

function AIEditorSelectorLeftEnum:CalcItemSize(btnSize, titleSize)
  local newSize = btnSize
  local fullSize = titleSize.width + self.btnPadding.width * 2
  if fullSize < self.btnOriSize.width then
    return self.btnOriSize
  elseif fullSize > btnSize.width then
    newSize.width = fullSize
  end
  return newSize
end

function AIEditorSelectorLeftEnum:SetChecked(value, isSendMsg)
  if not value or not self.m_Data then
    self.widgets.enumBtnList:clearSelection()
    return
  end
  local index = 0
  if value and type(value) == "number" then
    for i = 1, #self.m_Data do
      if self.m_Data[i].ID == value then
        index = i
        self.widgets.enumBtnList:setSelectedIndex(i - 1)
        break
      end
    end
  end
  self.result = self.m_Data[index]
  if isSendMsg then
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = self.result.ID
    }
    GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function AIEditorSelectorLeftEnum:SetResult(value)
  self.result = value
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result.ID
  }
  GetInst("UgcMsgHandler"):GetAIEditor():dispatcher(AIDefine.msg.SET_BLOCK_PARAMS, paramList)
end

function AIEditorSelectorLeftEnum:OnSearchBtnClicked()
  self.m_parentview:ShowSearchView(self, AIDefine.selectorEnum.Enum, "enum")
end

function AIEditorSelectorLeftEnum:IsVisible()
  return self.mainPanel:isVisible()
end
