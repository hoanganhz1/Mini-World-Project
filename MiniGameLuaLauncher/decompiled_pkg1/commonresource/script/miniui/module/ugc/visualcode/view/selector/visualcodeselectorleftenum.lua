local VisualCodeSelectorLeftEnum = ClassEx("VisualCodeSelectorLeftEnum", ClassList.VisualCodeSelectorLeftCommon)

function VisualCodeSelectorLeftEnum:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.btnPadding = {width = 3, height = 0}
  self.btnOriSize = {width = 80, height = 80}
  self:LinkUI()
  self:RegisterEvent()
end

function VisualCodeSelectorLeftEnum:OnShow(paramData, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  if isInit then
    self.result = nil
    if paramData then
      self.paramData = paramData
      self.enumData = GetInst("VisualCodeDataManager"):GetEnumDefByType(self.paramData.itype)
      self:InitList(self.enumData, self.paramData.defaultValue)
      self.widgets.titleText:setText(self.paramData.name)
    end
  end
end

function VisualCodeSelectorLeftEnum:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function VisualCodeSelectorLeftEnum:OnRemove()
  self:UnRegisterEvent()
end

function VisualCodeSelectorLeftEnum:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.titleText = self.mainPanel:getChild("title")
  self.widgets.enumBtnList = self.mainPanel:getChild("btnList")
  self.widgets.searchBtn = self.mainPanel:getChild("searchBtn")
end

function VisualCodeSelectorLeftEnum:RegisterEvent()
  FuiRegEventAutoRecycle(self.widgets.enumBtnList, UIEventType_ClickItem, cc.handler(self, function(obj, context)
    self:OnEnumListItemClicked(context)
  end))
  FuiRegCallBack(self.widgets.enumBtnList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnEnumListItemRenderer(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.widgets.searchBtn, UIEventType_Click, cc.handler(self, function(obj, context)
    self:OnSearchBtnClicked()
  end))
end

function VisualCodeSelectorLeftEnum:UnRegisterEvent()
  UnFuiRegisterEvent(self.widgets.enumBtnList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.searchBtn, UIEventType_Click)
end

function VisualCodeSelectorLeftEnum:OnEnumListItemClicked(context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  local index = self.widgets.enumBtnList:getSelectedIndex()
  self:SetResult(self.enumData[index + 1])
end

function VisualCodeSelectorLeftEnum:OnEnumListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item and self.enumData[idx + 1] and self.enumData[idx + 1].Name then
    item:setText(self.enumData[idx + 1].Name)
    item:setTitleFontSize(18)
  end
end

function VisualCodeSelectorLeftEnum:InitList(enumData, defaultValue)
  if not enumData then
    return
  end
  if self.widgets.enumBtnList then
    self.widgets.enumBtnList:setNumItems(#enumData)
    self:SetChecked(defaultValue, false)
  end
end

function VisualCodeSelectorLeftEnum:CalcItemSize(btnSize, titleSize)
  local newSize = btnSize
  local fullSize = titleSize.width + self.btnPadding.width * 2
  if fullSize < self.btnOriSize.width then
    return self.btnOriSize
  elseif fullSize > btnSize.width then
    newSize.width = fullSize
  end
  return newSize
end

function VisualCodeSelectorLeftEnum:SetChecked(value, isSendMsg)
  if not value or not self.enumData then
    self.widgets.enumBtnList:clearSelection()
    return
  end
  local index = 0
  if value and type(value) == "number" then
    for i = 1, #self.enumData do
      if self.enumData[i].ID == value then
        index = i
        self.widgets.enumBtnList:setSelectedIndex(i - 1)
        break
      end
    end
  end
  self.result = self.enumData[index]
  if isSendMsg then
    local paramList = {
      paramid = self.paramData.paramId,
      valuetype = self.paramData.valueType,
      value = self.result.ID
    }
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
  end
end

function VisualCodeSelectorLeftEnum:SetResult(value)
  self.result = value
  local paramList = {
    paramid = self.paramData.paramId,
    valuetype = self.paramData.valueType,
    value = self.result.ID
  }
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.SET_BLOCK_PARAMS, paramList)
end

function VisualCodeSelectorLeftEnum:OnSearchBtnClicked()
  local param = {
    searchType = VisualCodeDef.VCSearchResultType.EnumSelector,
    blockTypeID = nil,
    model = self,
    paramId = self.paramData.paramId
  }
  param.pos = self:GetRightTopPos()
  param.size = self.mainPanel:getSize()
  GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CLICK_SEARCH_CBSELECTOR, param)
end

function VisualCodeSelectorLeftEnum:IsVisible()
  return self.mainPanel:isVisible()
end

function VisualCodeSelectorLeftEnum:GetSearchData()
  return self.enumData
end
