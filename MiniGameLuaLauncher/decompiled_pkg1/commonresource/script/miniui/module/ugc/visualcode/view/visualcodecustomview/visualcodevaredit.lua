local VisualCodeVarEdit = ClassEx("VisualCodeVarEdit")
local varEditCfg = {
  {
    ID = 1,
    checktype = 3,
    name = "\228\189\141\231\189\174",
    paramID = 1002,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 2,
    checktype = 2,
    name = "\229\140\186\229\159\159",
    paramID = 1001,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 3,
    checktype = 6,
    name = "\230\149\176\229\128\188",
    paramID = 1005,
    valType = 2,
    defaultVal = 0
  },
  {
    ID = 4,
    checktype = 11,
    name = "\229\173\151\231\172\166\228\184\178",
    paramID = 1010,
    valType = 3,
    defaultVal = ""
  },
  {
    ID = 5,
    checktype = 13,
    name = "\229\184\131\229\176\148\229\128\188",
    paramID = 1014,
    valType = 4,
    defaultVal = false
  },
  {
    ID = 6,
    checktype = 17,
    name = "\231\142\169\229\174\182",
    paramID = 1018,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 8,
    checktype = 24,
    name = "\230\150\185\229\157\151\231\177\187\229\158\139",
    paramID = 1025,
    valType = 1,
    defaultVal = 101,
    resType = VisualCodeDef.selectorResource.block
  },
  {
    ID = 9,
    checktype = 27,
    name = "\233\129\147\229\133\183\231\177\187\229\158\139",
    paramID = 1028,
    valType = 1,
    defaultVal = 101,
    resType = VisualCodeDef.selectorResource.item
  },
  {
    ID = 10,
    checktype = 30,
    name = "\231\148\159\231\137\169",
    paramID = 1031,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 11,
    checktype = 31,
    name = "\231\148\159\231\137\169\231\177\187\229\158\139",
    paramID = 1032,
    valType = 1,
    defaultVal = 3401,
    resType = VisualCodeDef.selectorResource.creature
  },
  {
    ID = 13,
    checktype = 39,
    name = "\232\174\161\230\151\182\229\153\168",
    paramID = 1040,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 14,
    checktype = 44,
    name = "\231\137\185\230\149\136\231\177\187\229\158\139",
    paramID = 1045,
    valType = 1,
    defaultVal = 1001,
    resType = VisualCodeDef.selectorResource.effect
  }
}
local varEditGroupCfg = {
  {
    ID = 15,
    checktype = 61,
    name = "\228\189\141\231\189\174\231\187\132",
    paramID = 1062,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 16,
    checktype = 62,
    name = "\229\140\186\229\159\159\231\187\132",
    paramID = 1063,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 17,
    checktype = 63,
    name = "\230\149\176\229\128\188\231\187\132",
    paramID = 1064,
    valType = 2,
    defaultVal = 0
  },
  {
    ID = 18,
    checktype = 64,
    name = "\229\173\151\231\172\166\228\184\178\231\187\132",
    paramID = 1065,
    valType = 3,
    defaultVal = ""
  },
  {
    ID = 19,
    checktype = 65,
    name = "\229\184\131\229\176\148\229\128\188\231\187\132",
    paramID = 1066,
    valType = 4,
    defaultVal = false
  },
  {
    ID = 7,
    checktype = 18,
    name = "\231\142\169\229\174\182\231\187\132",
    paramID = 1019,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 20,
    checktype = 66,
    name = "\230\150\185\229\157\151\231\177\187\229\158\139\231\187\132",
    paramID = 1067,
    valType = 1,
    defaultVal = 101,
    resType = VisualCodeDef.selectorResource.block
  },
  {
    ID = 21,
    checktype = 67,
    name = "\233\129\147\229\133\183\231\177\187\229\158\139\231\187\132",
    paramID = 1068,
    valType = 1,
    defaultVal = 101,
    resType = VisualCodeDef.selectorResource.item
  },
  {
    ID = 12,
    checktype = 32,
    name = "\231\148\159\231\137\169\231\187\132",
    paramID = 1033,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 22,
    checktype = 68,
    name = "\231\148\159\231\137\169\231\177\187\229\158\139\231\187\132",
    paramID = 1069,
    valType = 1,
    defaultVal = 3401,
    resType = VisualCodeDef.selectorResource.creature
  },
  {
    ID = 23,
    checktype = 69,
    name = "\232\174\161\230\151\182\229\153\168\231\187\132",
    paramID = 1070,
    valType = 1,
    defaultVal = nil
  },
  {
    ID = 24,
    checktype = 70,
    name = "\231\137\185\230\149\136\231\177\187\229\158\139\231\187\132",
    paramID = 1071,
    valType = 1,
    defaultVal = 1001,
    resType = VisualCodeDef.selectorResource.effect
  },
  {
    ID = 25,
    checktype = 83,
    name = "\230\156\137\229\186\143\229\136\151\232\161\168",
    paramID = 1084,
    valType = 5,
    defaultVal = nil
  },
  {
    ID = 26,
    checktype = 84,
    name = "\230\151\160\229\186\143\229\136\151\232\161\168",
    paramID = 1085,
    valType = 5,
    defaultVal = nil
  }
}

function VisualCodeVarEdit:Init(param)
  if not param.root then
    return
  end
  self.root = param.root
  self.parent = param.parent
  self.cloudIcon = param.cloudIcon
  self.model = GetInst("VisualCodeSelectorVarlibData")
  self.model:InitMopkg()
  self:InitVarTypeCfg()
  self:LinkUI()
  self.itemSize = {width = 328, height = 80}
  self.oriListSize = self.widgets.itemList:getSize()
  self.ListStretchItemNum = 2
  self.curTypeIndex = 1
  self.typeBtnList = {}
  self.defValTextUIList = {}
  self.varData = {}
  self.isGroup = true
  self.isGlobal = false
  self.isEdit = false
  self._EventList = self:EventTab()
  self._msgHandler = GetInst("VisualCodeMsgHandler")
  self._msgHandler:regByEventTab(self._EventList)
  self:RegisterEvent()
end

function VisualCodeVarEdit:OnShow(paramData)
  if self.root then
    self.root:setVisible(true)
  end
  self:RegisterEventOnShow()
  self.curMenuEditItemIdx = nil
  self.curSelectorEditItem = nil
  self.paramData = paramData
  self.oriListSize = self.widgets.itemList:getSize()
  self:Reinit(paramData)
end

function VisualCodeVarEdit:OnHide()
  if self.root then
    self.root:setVisible(false)
    self.widgets.itemList:setSize(self.oriListSize.width, self.oriListSize.height)
  end
end

function VisualCodeVarEdit:OnRemove()
  self._msgHandler:unregByEventTab(self._EventList)
  self:UnRegisterEvent()
end

function VisualCodeVarEdit:EventTab()
  local switch = {
    [VisualCodeDef.msg.VAREDIT_CLICK_RESOURCE] = function(eventName, param)
      if param then
        self:OnSelectorResourceClicked(param)
      end
    end,
    [VisualCodeDef.msg.ITEM_MENU_BTN_INSERT_VAR] = function(eventName, param)
      if self.curMenuEditItemIdx then
        self:OnAddItem(self.curMenuEditItemIdx)
      end
      self.curMenuEditItemIdx = nil
    end,
    [VisualCodeDef.msg.ITEM_MENU_BTN_COPY_VAR] = function(eventName, param)
      if self.curMenuEditItemIdx then
        self:OnCopyItem(self.curMenuEditItemIdx)
      end
      self.curMenuEditItemIdx = nil
    end,
    [VisualCodeDef.msg.ITEM_MENU_BTN_DELETE_VAR] = function(eventName, param)
      if self.curMenuEditItemIdx then
        self:OnDeleteItem(self.curMenuEditItemIdx)
      end
      self.curMenuEditItemIdx = nil
    end
  }
  return switch
end

function VisualCodeVarEdit:RegisterEvent()
  FuiRegEventAutoRecycle(self.widgets.itemList, UIEventType_ClickItem, function(this, context)
    self:OnItemListPanelItemClicked(this, context)
  end)
  FuiRegCallBack(self.widgets.itemList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnItemListPanelRenderer(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.widgets.typeList, UIEventType_ClickItem, function(obj, context)
    self:OnTypeListPanelItemClicked(obj, context)
  end)
  FuiRegCallBack(self.widgets.typeList, "GList.itemRenderer", function(comp, idx, obj)
    self:OnTypeListPanelPanelRenderer(comp, idx, obj)
  end)
  FuiRegEventAutoRecycle(self.widgets.groupAddBtn, UIEventType_Click, function(obj, context)
    self:OnGroupAddBtnClicked(obj, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.groupAddBtnFloat, UIEventType_Click, function(obj, context)
    self:OnGroupAddBtnClicked(obj, context)
  end)
  FuiRegEventAutoRecycle(self.widgets.scriptVarPanel, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnScriptVarPanelClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.scriptEditBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnScriptEditBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.scriptQMarkBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnScriptQMarkBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.cloudVarSwitchBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnCloudVarSwitcBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.cloudSwitchBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnCloudSwitcBtnClicked(context)
  end))
  FuiRegEventAutoRecycle(self.widgets.mainPanel, UIEventType_TouchBegin, cc.handler(self, function(this, context)
    context:stopPropagation()
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_ITEMMENU)
    self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_CENTERTIPS)
  end))
  FuiRegEventAutoRecycle(self.widgets.mainPanel, UIEventType_Scroll, cc.handler(self, function(this, context)
    context:stopPropagation()
    self:OnMainPanelScroll()
  end))
  FuiRegEventAutoRecycle(self.widgets.scriptDefaultValText, UIEventType_TextChange, cc.handler(self, function(this, context)
    self:OnScriptDefaultValTextChanged()
  end))
  FuiRegEventAutoRecycle(self.widgets.cloudQMarkBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnCloudQMarkBtnClicked(context)
  end))
end

function VisualCodeVarEdit:RegisterEventOnShow()
  FuiRegCallBack(self.widgets.itemList, "GList.itemProvider", function(comp, index)
    return self:OnItemListPanelProvider(comp, index)
  end)
end

function VisualCodeVarEdit:UnRegisterEvent()
  UnFuiRegisterEvent(self.widgets.itemList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.typeList, UIEventType_ClickItem)
  UnFuiRegisterEvent(self.widgets.groupAddBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.groupAddBtnFloat, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.scriptVarPanel, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.scriptEditBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.scriptQMarkBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.cloudVarSwitchBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.cloudSwitchBtn, UIEventType_Click)
  UnFuiRegisterEvent(self.widgets.mainPanel, UIEventType_TouchBegin)
  UnFuiRegisterEvent(self.widgets.mainPanelScrollPane, UIEventType_Scroll)
  UnFuiRegisterEvent(self.widgets.scriptDefaultValText, UIEventType_TextChange)
  UnFuiRegisterEvent(self.widgets.cloudQMarkBtn, UIEventType_Click)
end

function VisualCodeVarEdit:LinkUI()
  self.widgets = {}
  if not self.root then
    return
  end
  self.widgets.mainPanel = self.root:getChild("main")
  self.widgets.groupAddBtnFloat = self.root:getChild("addCircleBtn")
  self.widgets.titleText = self.widgets.mainPanel:getChild("titleText")
  self.widgets.typeList = self.widgets.mainPanel:getChild("typeList")
  self.widgets.cloudVarSwitchBtn = self.widgets.mainPanel:getChild("cloudVarSwitchBtn")
  self.widgets.cloudQMarkBtn = self.widgets.cloudVarSwitchBtn:getChild("qMarkBtn")
  self.widgets.cloudSwitchBtn = self.widgets.cloudVarSwitchBtn:getChild("cloudSwitchBtn")
  self.widgets.groupAddBtn = self.widgets.mainPanel:getChild("groupAddBtn")
  self.widgets.itemList = self.widgets.mainPanel:getChild("itemList")
  self.widgets.scriptQMarkBtn = self.widgets.mainPanel:getChild("scriptQMarkBtn")
  self.widgets.scriptVarPanel = self.widgets.mainPanel:getChild("scriptVarPanel")
  self.widgets.scriptDefaultValText = self.widgets.scriptVarPanel:getChild("scriptDefText")
  self.widgets.scriptEditBtn = self.widgets.mainPanel:getChild("scriptEditBtn")
  self.widgets.mainPanelScrollPane = self.widgets.mainPanel:getScrollPane()
  self.uiController = self.widgets.mainPanel:getController("cUI")
end

function VisualCodeVarEdit:IsVisible()
  return self.root:isVisible()
end

function VisualCodeVarEdit:OnTypeListPanelPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  if obj then
    local curIdx = idx
    if self.isEdit or not self.allowChangeType then
      curIdx = self.curTypeIndex - 1
    end
    local data = {}
    if not self.isGroup then
      data = varEditCfg[curIdx + 1]
    else
      data = varEditGroupCfg[curIdx + 1]
    end
    obj:setTitle(data.name)
    obj:setCustomData(curIdx + 1)
    local itype = data.checktype
    if itype == 32 then
      itype = 68
    end
    if self.curTypeIndex == curIdx + 1 then
      obj:setIcon("ui://ugc_visualcode/icon_var_" .. itype .. 1)
      local icon = obj:getChild("icon")
      if icon then
        icon:setColor({
          r = 38,
          g = 128,
          b = 236
        })
      end
    else
      obj:setIcon("ui://ugc_visualcode/icon_var_" .. itype .. 1)
      local icon = obj:getChild("icon")
      if icon then
        icon:setColor({
          r = 44,
          g = 44,
          b = 44
        })
      end
    end
    self.typeBtnList[curIdx + 1] = obj
  end
end

function VisualCodeVarEdit:OnTypeListPanelItemClicked(obj, context)
  if self.isEdit or not self.allowChangeType then
    return
  end
  local obj = tolua.cast(context:getData(), "miniui.GButton")
  if obj then
    local itemIndex = obj:getCustomData()
    if itemIndex == nil then
      return
    end
    self:UpdateTypeListCheck(itemIndex, false)
    self:OnSwitchVarType()
  end
end

function VisualCodeVarEdit:OnItemListPanelItemClicked(this, context)
  local obj = tolua.cast(context:getData(), "miniui.GButton")
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  if varTypeCfg.valType == 1 and varTypeCfg.defaultVal == nil then
    return
  end
  local defaultValPanel = obj:getChild("defaultValPanel")
  if not defaultValPanel then
    return
  end
  local defValText = defaultValPanel:getChild("text")
  if not defValText then
    return
  end
  local valIdx = obj:getCustomData()
  if varTypeCfg.valType == 1 then
    if varTypeCfg.defaultVal then
      self.curSelectorEditItem = defaultValPanel
      local paramList = {
        itype = varTypeCfg.resType,
        pos = self.root:getPosition()
      }
      if valIdx and self.varData.defaultVal[valIdx] then
        paramList.defaultValue = self.varData.defaultVal[valIdx]
      end
      self._msgHandler:dispatcher(VisualCodeDef.msg.VAREDIT_SHOW_SELECTOR, paramList)
    end
  elseif varTypeCfg.valType == 2 or varTypeCfg.valType == 3 then
    defValText:setFocus(true)
  else
    local switchBtn = defaultValPanel:getChild("switchBtn")
    self:ToggleBoolSwitch(switchBtn, defValText, true)
  end
end

function VisualCodeVarEdit:OnItemListPanelRenderer(comp, idx, obj)
  local obj = tolua.cast(obj, "miniui.GButton")
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg or idx > #self.varData.defaultVal then
    return
  end
  local defaultValPanel = obj:getChild("defaultValPanel")
  if not defaultValPanel then
    return
  end
  local defValTextUI = defaultValPanel:getChild("text")
  if not defValTextUI then
    return
  end
  obj:setSelected(false)
  self.defValTextUIList[idx + 1] = defValTextUI
  local title = obj:getChild("title")
  local menuBtn = obj:getChild("menu")
  local isVarItem = idx == 0 and not self.isGroup
  local isNullDef = idx == 0 and varTypeCfg.defaultVal == nil
  self:UpdateItemUIAttrib(isVarItem, isNullDef, defaultValPanel, idx, title, menuBtn)
  obj:setCustomData(idx + 1)
  defValTextUI:setCustomData(idx + 1)
  menuBtn:setCustomData(idx + 1)
  FuiRegEventAutoRecycle(defValTextUI, UIEventType_GainFocus, cc.handler(self, function(this, context)
    self:OnDefValGainFocus(defValTextUI)
  end))
  FuiRegEventAutoRecycle(defValTextUI, UIEventType_LostFocus, cc.handler(self, function(this, context)
    self:OnDefValLostFocus(defValTextUI)
  end))
  FuiRegEventAutoRecycle(menuBtn, UIEventType_Click, cc.handler(self, function(this, context)
    self:OnMenuBtnClicked(menuBtn, context)
  end))
  local color = {
    r = 44,
    g = 44,
    b = 44
  }
  local defValText = self.varData.defaultVal[idx + 1]
  local keyboardType = UGCENUM.KEYBOARDTYPE.KT_ANY
  local isTouchable = true
  if varTypeCfg.valType == 1 then
    if varTypeCfg.defaultVal == nil then
      color = {
        r = 202,
        g = 202,
        b = 202
      }
      isTouchable = false
    else
      local icon = defaultValPanel:getChild("icon")
      if type(defValText) == "number" then
        GetInst("UGCCommon"):RefItemIcon(icon, varTypeCfg.resType, defValText)
        defValText = GetInst("VisualCodeDataManager"):GetResoureName(varTypeCfg.resType, defValText)
      else
        icon:setURL("")
      end
      isTouchable = false
    end
  elseif varTypeCfg.valType == 2 then
    defValText = tostring(self.varData.defaultVal[idx + 1])
    keyboardType = UGCENUM.KEYBOARDTYPE.KT_NUMERIC_AND_PUNCTUATION
  elseif varTypeCfg.valType == 3 then
  elseif varTypeCfg.valType == 5 then
  else
    defValText = self:GetBoolString(self.varData.defaultVal[idx + 1])
    isTouchable = false
    local switchBtn = defaultValPanel:getChild("switchBtn")
    if switchBtn then
      switchBtn:setCustomData(idx + 1)
      switchBtn:setSelected(self.varData.defaultVal[idx + 1])
      FuiRegEventAutoRecycle(switchBtn, UIEventType_Click, cc.handler(self, function(this, context)
        self:OnSwitchBtnClicked(switchBtn, context)
      end))
    end
  end
  self:SetDefValTextAttribute(defValTextUI, color, keyboardType, defValText, isTouchable)
end

function VisualCodeVarEdit:SetDefValTextAttribute(defValTextUI, color, keyboardType, text, isTouchable)
  defValTextUI:setColor(color)
  if defValTextUI.setKeyboardType then
    defValTextUI:setKeyboardType(keyboardType)
  end
  defValTextUI:setText(text)
  defValTextUI:setTouchable(isTouchable)
end

function VisualCodeVarEdit:OnItemListPanelProvider(comp, index)
  if not self.curTypeIndex then
    return "ui://ugc_visualcode/varItem_text"
  end
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return "ui://ugc_visualcode/varItem_text"
  end
  if varTypeCfg.valType == 1 then
    if varTypeCfg.defaultVal == nil then
      return "ui://ugc_visualcode/varItem_text"
    else
      return "ui://ugc_visualcode/varItem_iconText"
    end
  elseif varTypeCfg.valType == 2 or varTypeCfg.valType == 3 then
    return "ui://ugc_visualcode/varItem_text"
  else
    return "ui://ugc_visualcode/varItem_switchText"
  end
end

function VisualCodeVarEdit:InitVarTypeCfg()
  for index = 1, #varEditCfg do
    local paramname = ""
    local paramCsvdef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", varEditCfg[index].paramID)
    if paramCsvdef then
      paramname = paramCsvdef.Name
    end
    varEditCfg[index].name = paramname
  end
  for index = 1, #varEditGroupCfg do
    local paramname = ""
    local paramCsvdef = GetInst("CsvConfig"):GetOneLineById("CodeBlockParam", varEditGroupCfg[index].paramID)
    if paramCsvdef then
      paramname = paramCsvdef.Name
    end
    varEditGroupCfg[index].name = paramname
  end
end

function VisualCodeVarEdit:UpdateTypeListCheck(typeIndex, scrollTo)
  if self.curTypeIndex == typeIndex then
    return
  end
  if self.typeBtnList[self.curTypeIndex] and self.typeBtnList[typeIndex] then
    local prevObj = self.typeBtnList[self.curTypeIndex]
    local nextObj = self.typeBtnList[typeIndex]
    local varTypeCfg = self:GetCurVarTypeCfg()
    if not varTypeCfg then
      return
    end
    local itype = varTypeCfg.checktype
    if itype == 32 then
      itype = 68
    end
    if prevObj then
      prevObj:setIcon("ui://ugc_visualcode/icon_var_" .. itype .. 1)
      local icon = prevObj:getChild("icon")
      if icon then
        icon:setColor({
          r = 44,
          g = 44,
          b = 44
        })
      end
    end
    local newVarTypeCfg = self:GetVarTypeCfg(typeIndex)
    if not newVarTypeCfg then
      return
    end
    itype = newVarTypeCfg.checktype
    if itype == 32 then
      itype = 68
    end
    self.widgets.typeList:setSelectedIndex(typeIndex - 1)
    nextObj:setIcon("ui://ugc_visualcode/icon_var_" .. itype .. 1)
    local icon = nextObj:getChild("icon")
    if icon then
      icon:setColor({
        r = 38,
        g = 128,
        b = 236
      })
    end
    if scrollTo then
      self.widgets.typeList:scrollToView(typeIndex - 1, false)
    end
    self.curTypeIndex = typeIndex
  end
end

function VisualCodeVarEdit:Reinit(paramData)
  self.typeBtnList = {}
  self.defValTextUIList = {}
  self.varData = {}
  self.isGlobal = true
  self.isGroup = true
  self.curTypeIndex = 1
  self.allowChangeType = true
  self.isEdit = false
  if paramData.isEdit then
    self.isEdit = paramData.isEdit
  end
  if paramData.scope then
    self.isGlobal = paramData.scope == 1
  end
  if paramData.allowChangeType ~= nil then
    self.allowChangeType = paramData.allowChangeType
  end
  if paramData.varType then
    self.isGroup = self:IsVarTypeGroup(paramData.varType)
    self.curTypeIndex = self:GetVarIndexByID(paramData.varType)
  end
  if self.isEdit then
    self.editParamData = {
      ID = paramData.id,
      name = paramData.name,
      def = paramData.def,
      iscloud = paramData.iscloud
    }
  else
    self.editParamData = nil
  end
  self.widgets.typeList:setNumItems(0)
  if not self.isEdit and self.allowChangeType then
    if self.isGroup then
      self.widgets.typeList:setVirtual()
      if not self.isGlobal then
        self.widgets.typeList:setNumItems(#varEditGroupCfg - 2)
      else
        self.widgets.typeList:setNumItems(#varEditGroupCfg)
      end
    else
      self.widgets.typeList:setVirtual()
      self.widgets.typeList:setNumItems(#varEditCfg)
    end
  else
    self.widgets.typeList:setVirtual()
    self.widgets.typeList:setNumItems(1)
  end
  self.widgets.itemList:setVirtual()
  self:OnSwitchVarType()
  self:UpdateCloudSwitchVisibility()
  if not paramData.allowChangeType or self.isEdit then
    self.widgets.typeList:setSelectedIndex(0)
  else
    self.widgets.typeList:setSelectedIndex(self.curTypeIndex - 1)
  end
  self.widgets.mainPanelScrollPane:scrollTop(false)
  self.widgets.itemList:clearSelection()
end

function VisualCodeVarEdit:OnSwitchVarType()
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  self.varData = {}
  local rankName
  local isVarList = self:IsValTypeList(varTypeCfg)
  if self.isEdit and self.editParamData then
    self.varData = {
      cfgIndex = self.curTypeIndex,
      varID = self.editParamData.ID,
      name = self.editParamData.name,
      defaultVal = self.editParamData.def,
      isCloud = self.editParamData.iscloud
    }
    local isRes = varTypeCfg.valType == 1 and varTypeCfg.defaultVal ~= nil
    if isRes and self.editParamData.def == 0 then
      self.varData.defaultVal = {
        varTypeCfg.defaultVal
      }
    elseif self:IsValTypeList(varTypeCfg) then
      if self.editParamData.def then
        self:SetScriptDefValText(self.editParamData.def)
        self.varData.defaultVal = self.editParamData.def
      end
    elseif self.editParamData.def ~= nil and type(self.editParamData.def) ~= "table" then
      self.varData.defaultVal = {
        self.editParamData.def
      }
    end
  else
    local list = self:CreateNewVarNameAndNameID(varTypeCfg.name)
    local newName = list.varName
    rankName = list.rankName
    self.varData = {
      cfgIndex = self.curTypeIndex,
      varID = list.varID,
      name = newName,
      defaultVal = {},
      isCloud = false
    }
    if isVarList then
      self:SetScriptDefValText(rankName)
      if rankName then
        self.varData.defaultVal = rankName
      end
    end
  end
  if not isVarList and varTypeCfg.defaultVal == nil then
    self.varData.defaultVal = {
      GetS(15014)
    }
  elseif not self.isEdit and not self.isGroup then
    self.varData.defaultVal[1] = varTypeCfg.defaultVal
  end
  self.widgets.groupAddBtnFloat:setVisible(false)
  self:SwitchUIMode(self.curTypeIndex)
  self:SwitchGroupMode()
  self:UpdateItemLIstSize()
  if self.varData then
    if self.parent then
      self.parent:RefreshBlock(self.varData.name)
      self.parent:ChangeBG(self:IsBoolType(varTypeCfg))
    end
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CUSTOMVAR_NAMECHANGED, {
      text = self.varData.name
    })
  end
end

function VisualCodeVarEdit:SwitchUIMode(cfgIndex)
  if not self.isGlobal then
    self.uiController:setSelectedPage("private")
  elseif not (self.isGroup and varEditGroupCfg[cfgIndex]) or varEditGroupCfg[cfgIndex].ID < 25 then
    self.uiController:setSelectedPage("global")
  else
    self.uiController:setSelectedPage("globalScript")
  end
end

function VisualCodeVarEdit:SwitchGroupMode()
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  if self.isGroup then
    if not self:IsValTypeList(varTypeCfg) then
      if varTypeCfg.defaultVal ~= nil then
        if self.varData.defaultVal then
          self.widgets.itemList:setNumItems(#self.varData.defaultVal)
        end
        self.widgets.groupAddBtn:setVisible(true)
      else
        self.widgets.itemList:setNumItems(1)
        self.widgets.groupAddBtn:setVisible(false)
      end
    else
      self.widgets.groupAddBtn:setVisible(false)
    end
  else
    self.widgets.itemList:setNumItems(1)
    self.widgets.groupAddBtn:setVisible(false)
  end
end

function VisualCodeVarEdit:OnGroupAddBtnClicked(obj, context)
  self:OnAddItem()
end

function VisualCodeVarEdit:OnAddItem(itemIdx)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  if type(self.varData.defaultVal) == "table" then
    local defVal = varTypeCfg.defaultVal
    if varTypeCfg.defaultVal == nil then
      defVal = GetS(15014)
    end
    if itemIdx then
      table.insert(self.varData.defaultVal, itemIdx, defVal)
    else
      table.insert(self.varData.defaultVal, defVal)
    end
    local curSelectedIdx = self.widgets.itemList:getSelectedIndex()
    self:UpdateItemLIstSize()
    self.widgets.itemList:setNumItems(#self.varData.defaultVal)
    if not itemIdx then
      self.widgets.mainPanelScrollPane:scrollBottom(true)
    end
    if curSelectedIdx then
      self.widgets.itemList:setSelectedIndex(curSelectedIdx)
    end
  end
end

function VisualCodeVarEdit:OnCopyItem(itemIdx)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  if not itemIdx or not self.varData.defaultVal[itemIdx] then
    return
  end
  if type(self.varData.defaultVal) == "table" then
    local defVal = varTypeCfg.defaultVal
    if varTypeCfg.defaultVal == nil then
      defVal = GetS(15014)
    end
    local newDefVal = self.varData.defaultVal[itemIdx]
    table.insert(self.varData.defaultVal, newDefVal)
    local curSelectedIdx = self.widgets.itemList:getSelectedIndex()
    self:UpdateItemLIstSize()
    self.widgets.itemList:setNumItems(#self.varData.defaultVal)
    self.widgets.mainPanelScrollPane:scrollBottom(true)
    if curSelectedIdx then
      self.widgets.itemList:setSelectedIndex(curSelectedIdx)
    end
  end
end

function VisualCodeVarEdit:OnDeleteItem(itemIdx)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  if type(self.varData.defaultVal) == "table" then
    local curSelectedIdx = self.widgets.itemList:getSelectedIndex() + 1
    if curSelectedIdx == itemIdx then
      self.curSelectorEditItem = nil
      self._msgHandler:dispatcher(VisualCodeDef.msg.CLOSE_SELECTOR)
    end
    if itemIdx then
      table.remove(self.varData.defaultVal, itemIdx)
    else
      table.remove(self.varData.defaultVal)
    end
    self:UpdateItemLIstSize()
    self.widgets.itemList:setNumItems(#self.varData.defaultVal)
    if curSelectedIdx then
      self.widgets.itemList:setSelectedIndex(curSelectedIdx - 1)
    end
  end
end

function VisualCodeVarEdit:GetCurVarTypeCfg()
  local varTypeCfg
  if self.isGroup then
    varTypeCfg = varEditGroupCfg[self.curTypeIndex]
  else
    varTypeCfg = varEditCfg[self.curTypeIndex]
  end
  return varTypeCfg
end

function VisualCodeVarEdit:GetVarTypeCfg(index)
  local varTypeCfg
  if self.isGroup then
    varTypeCfg = varEditGroupCfg[index]
  else
    varTypeCfg = varEditCfg[index]
  end
  return varTypeCfg
end

function VisualCodeVarEdit:CalcNewIDAndNameID(scope, vtype)
  if not scope or not vtype then
    return
  end
  local varlocalid
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.model:GetModPaketId())
  if SSLibVar then
    local libvarid = SSLibVar:CalcNewLibvarid(scope, vtype)
    if libvarid then
      varlocalid = SSLibVar:Libvarid2Localid(libvarid)
    else
      libvarid = 0
    end
    return libvarid, varlocalid
  end
end

function VisualCodeVarEdit:CreateNewVarNameAndNameID(namehead)
  local varName, varName2
  namehead = namehead or GetS(15005)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  local scope = self.isGlobal and 1 or 2
  local varID, newnameID = self:CalcNewIDAndNameID(scope, varTypeCfg.ID)
  newnameID = newnameID or 1
  repeat
    varName = namehead .. string.format("%02d", newnameID)
    newnameID = newnameID + 1
  until not self:IsSameName(scope, varTypeCfg.ID, varName)
  if varTypeCfg.ID == 25 then
    varName2 = "rank_" .. os.time()
  elseif varTypeCfg.ID == 26 then
    varName2 = "datalist_" .. os.time()
  end
  return {
    varName = varName,
    rankName = varName2,
    varID = varID
  }
end

function VisualCodeVarEdit:CalcItemListNewSize()
  if self.isGroup and self.varData then
    local itemNum = #self.varData.defaultVal
    local newHeight = self.oriListSize.height
    if itemNum > self.ListStretchItemNum then
      local deltaNum = itemNum - self.ListStretchItemNum
      newHeight = newHeight + deltaNum * (self.itemSize.height + self.widgets.itemList:getLineGap())
    end
    return {
      width = self.oriListSize.width,
      height = newHeight
    }
  else
    return self.oriListSize
  end
end

function VisualCodeVarEdit:IsSameName(scope, vtype, name, seat)
  local SSLibVar = SSMgrResource and SSMgrResource:GetVarLibIns(self.model:GetModPaketId())
  if SSLibVar then
    return SSLibVar:CheckLibvarSameName(scope, vtype, name, seat)
  end
  return false
end

function VisualCodeVarEdit:IsValTypeList(cfg)
  return cfg.valType == 5
end

function VisualCodeVarEdit:GetBoolString(bool)
  return bool and GetS(13072) or GetS(13073)
end

function VisualCodeVarEdit:OnDefValGainFocus(textUI)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg or not textUI then
    return
  end
  if varTypeCfg.valType == 3 then
    self.lastText = textUI:getText()
  end
end

function VisualCodeVarEdit:OnDefValLostFocus(textUI)
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg or not textUI then
    return
  end
  local text = textUI:getText()
  local dataIdx = textUI:getCustomData()
  if not dataIdx then
    return
  end
  if varTypeCfg.valType == 2 then
    local number = tonumber(text)
    number = number or 0
    if self.varData.defaultVal[dataIdx] then
      local newText = tostring(number)
      if newText ~= text then
        if newText == nil or newText == "" then
          textUI:setText(varTypeCfg.defaultVal)
        else
          textUI:setText(newText)
        end
      end
      self.varData.defaultVal[dataIdx] = number
    end
  elseif varTypeCfg.valType == 3 then
    if AdvancedCreationPlayInputDisabled("") then
      if self.lastText then
        textUI:setText(self.lastText)
      end
      return
    end
    local newText = GetInst("UGCCommon"):ClampString(text, 60, 3)
    newText = DefMgr:filterString(newText, false)
    textUI:setText(newText)
    if self.varData.defaultVal[dataIdx] then
      self.varData.defaultVal[dataIdx] = newText
    end
  end
end

function VisualCodeVarEdit:ToggleBoolSwitch(switchBtn, textUI)
  local newText = GetS(13073)
  local newBool = false
  if switchBtn:isSelected() then
    switchBtn:setSelected(false)
  else
    switchBtn:setSelected(true)
    newBool = true
    newText = GetS(13072)
  end
  textUI:setText(newText)
  local dataIdx = textUI:getCustomData()
  if dataIdx and type(self.varData.defaultVal) == "table" and self.varData.defaultVal[dataIdx] then
    self.varData.defaultVal[dataIdx] = newBool
  end
end

function VisualCodeVarEdit:OnSwitchBtnClicked(switchBtn, context)
  context:stopPropagation()
  if not switchBtn then
    return
  end
  local itemIdx = switchBtn:getCustomData()
  if itemIdx and self.defValTextUIList[itemIdx] then
    local newText = GetS(13072)
    local newBool = true
    if switchBtn:isSelected() then
    else
      newBool = false
      newText = GetS(13073)
    end
    self.defValTextUIList[itemIdx]:setText(newText)
    if self.varData.defaultVal[itemIdx] ~= nil then
      self.varData.defaultVal[itemIdx] = newBool
    end
  end
end

function VisualCodeVarEdit:OnScriptVarPanelClicked(context)
  if self.widgets.scriptDefaultValText then
    self.widgets.scriptDefaultValText:setFocus(true)
  end
end

function VisualCodeVarEdit:OnScriptEditBtnClicked(context)
  context:stopPropagation()
  if self.widgets.scriptDefaultValText then
    self.widgets.scriptDefaultValText:setFocus(true)
  end
end

function VisualCodeVarEdit:OnScriptQMarkBtnClicked(context)
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_CENTERTIPS, {
    title = GetS(15021),
    desc = GetS(15022)
  })
end

function VisualCodeVarEdit:UpdateItemUIAttrib(isVarItem, isNullDef, defaultValPanel, idx, title, menu)
  local ringBg = defaultValPanel:getChild("ringBG")
  local showRing = true
  local showMenu = true
  local showTitle = true
  local ValPanelPosX = 102
  local ValPanelPosY = 16
  if isNullDef then
    showTitle = false
    showMenu = false
    showRing = false
    ValPanelPosX = 88
  elseif isVarItem then
    showMenu = false
    ValPanelPosX = 152
  else
    ValPanelPosX = 102
  end
  if showTitle then
    local str = GetS(13071)
    if not isVarItem then
      str = string.gsub(str, "@1", tostring(idx + 1))
    else
      str = GetS(15006)
    end
    if title then
      title:setText(str)
      title:setVisible(true)
    end
  elseif title then
    title:setVisible(false)
  end
  if menu then
    menu:setVisible(showMenu)
  end
  if ringBg then
    ringBg:setVisible(showRing)
  end
  defaultValPanel:setPosition(ValPanelPosX, ValPanelPosY)
end

function VisualCodeVarEdit:OnMenuBtnClicked(menuBtn, context)
  context:stopPropagation()
  local idx = menuBtn:getCustomData()
  self.curMenuEditItemIdx = idx
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_VAREDIT_ITEMMENU, {
    pos = context:getInput():getPosition()
  })
end

function VisualCodeVarEdit:OnCloudVarSwitcBtnClicked(context)
  if not self:IsCanSwitchCloudVar() then
    ShowGameTips(GetS(34631))
    return
  end
  if self.varData then
    self.varData.isCloud = not self.varData.isCloud
    self.widgets.cloudSwitchBtn:setSelected(self.varData.isCloud)
    self:SetCloudIconVisiblity(self.varData.isCloud)
  end
end

function VisualCodeVarEdit:OnCloudSwitcBtnClicked(context)
  context:stopPropagation()
  if not self:IsCanSwitchCloudVar() then
    ShowGameTips(GetS(34631))
    return
  end
  if self.varData then
    self.varData.isCloud = not self.varData.isCloud
    self:SetCloudIconVisiblity(self.varData.isCloud)
  end
end

function VisualCodeVarEdit:OnSelectorResourceClicked(id)
  if not self.curSelectorEditItem or not id then
    return
  end
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  local text = self.curSelectorEditItem:getChild("text")
  local icon = self.curSelectorEditItem:getChild("icon")
  local idx = text:getCustomData()
  if not idx or not self.varData.defaultVal[idx] then
    return
  end
  self.varData.defaultVal[idx] = id
  GetInst("UGCCommon"):RefItemIcon(icon, varTypeCfg.resType, id)
  local name = GetInst("VisualCodeDataManager"):GetResoureName(varTypeCfg.resType, id)
  if name then
    text:setText(name)
  end
end

function VisualCodeVarEdit:IsVarTypeGroup(id)
  for index = 1, #varEditGroupCfg do
    if varEditGroupCfg[index].ID == id then
      return true
    end
  end
  return false
end

function VisualCodeVarEdit:GetVarIndexByID(id)
  local ret = 1
  if self.isGroup then
    for index = 1, #varEditGroupCfg do
      if varEditGroupCfg[index].ID == id then
        ret = index
      end
    end
  else
    for index = 1, #varEditCfg do
      if varEditCfg[index].ID == id then
        ret = index
      end
    end
  end
  return ret
end

function VisualCodeVarEdit:GetScope()
  return self.isGlobal and 1 or 2
end

function VisualCodeVarEdit:CheckIsSameName(name)
  if not self.varData then
    return false
  end
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  return self:IsSameName(self:GetScope(), varTypeCfg.ID, name)
end

function VisualCodeVarEdit:ChangeName(text, sendMsg)
  if self.varData then
    self.varData.name = text
  end
  if sendMsg then
    GetInst("VisualCodeMsgHandler"):dispatcher(VisualCodeDef.msg.CUSTOMVAR_NAMECHANGED, {
      text = self.varData.name
    })
  end
end

function VisualCodeVarEdit:UpdateCloudSwitchVisibility()
  if not self.varData then
  end
  self.widgets.cloudSwitchBtn:setSelected(self.varData.isCloud)
  self:SetCloudIconVisiblity(self.varData.isCloud)
  if self.varData.isCloud and not self:IsCanSwitchCloudVar() and not self.isGlobal then
    ShowGameTips(GetS(34631))
  end
end

function VisualCodeVarEdit:SetCloudIconVisiblity(flag)
  if self.parent then
    self.parent:SetCloudIconVisibility(flag)
  end
end

function VisualCodeVarEdit:GetVarDataForSave()
  if not self.varData then
    return nil
  end
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return
  end
  self.varData.isString = self:IsStringType(varTypeCfg)
  if self:IsValTypeList(varTypeCfg) then
    self.varData.defaultValSave = self.varData.defaultVal
  elseif varTypeCfg.defaultVal == nil then
    self.varData.defaultValSave = nil
  elseif self.isGroup then
    self.varData.defaultValSave = self.varData.defaultVal
  elseif type(self.varData.defaultVal) == "table" and #self.varData.defaultVal >= 1 then
    self.varData.defaultValSave = self.varData.defaultVal[1]
  else
    self.varData.defaultValSave = self.varData.defaultVal
  end
  return self.varData
end

function VisualCodeVarEdit:OnMainPanelScroll(context)
  if not self:IsShowAddBtn() then
    return
  end
  local curPosY = self.widgets.mainPanelScrollPane:getPosY()
  if 200 < curPosY then
    self:SwitchAddBtn(true)
  else
    self:SwitchAddBtn(false)
  end
end

function VisualCodeVarEdit:IsShowAddBtn()
  if not self.isGroup then
    return false
  end
  local varTypeCfg = self:GetCurVarTypeCfg()
  if not varTypeCfg then
    return false
  end
  if self.isGroup and not self:IsValTypeList(varTypeCfg) and varTypeCfg.defaultVal ~= nil then
    return true
  end
  return false
end

function VisualCodeVarEdit:SwitchAddBtn(isFloat)
  if isFloat then
    self.widgets.groupAddBtn:setVisible(false)
    self.widgets.groupAddBtnFloat:setVisible(true)
  else
    self.widgets.groupAddBtn:setVisible(true)
    self.widgets.groupAddBtnFloat:setVisible(false)
  end
end

function VisualCodeVarEdit:IsScriptInputValid(text)
  if string.match(text, "[^a-zA-Z0-9_*]") ~= nil then
    return false
  end
  if 20 < #text then
    return false
  end
  return true
end

function VisualCodeVarEdit:OnScriptDefaultValTextChanged()
  if not self.prevText then
    self.prevText = self.widgets.scriptDefaultValText:getText()
    if not self:IsScriptInputValid(self.prevText) then
      self.widgets.scriptDefaultValText:setText(self.varData.defaultVal)
      self.prevText = self.varData.defaultVal
    else
      self.varData.defaultVal = self.prevText
    end
  else
    local curText = self.widgets.scriptDefaultValText:getText()
    if not self:IsScriptInputValid(curText) then
      self.widgets.scriptDefaultValText:setText(self.prevText)
    else
      self.prevText = self.widgets.scriptDefaultValText:getText()
      self.varData.defaultVal = self.prevText
    end
  end
end

function VisualCodeVarEdit:SetScriptDefValText(text)
  self.widgets.scriptDefaultValText:setText(text)
  self.prevText = text
end

function VisualCodeVarEdit:OnCloudQMarkBtnClicked(context)
  context:stopPropagation()
  self._msgHandler:dispatcher(VisualCodeDef.msg.SHOW_CENTERTIPS, {
    title = GetS(34630),
    desc = GetS(34632)
  })
end

function VisualCodeVarEdit:UpdateItemLIstSize()
  local newSize = self:CalcItemListNewSize()
  self.widgets.itemList:setSize(newSize.width, newSize.height)
end

function VisualCodeVarEdit:IsBoolType(cfg)
  if cfg.ID == 5 or cfg.ID == 19 then
    return true
  end
  return false
end

function VisualCodeVarEdit:IsStringType(cfg)
  if cfg.ID == 4 or cfg.ID == 18 then
    return true
  end
  return false
end

function VisualCodeVarEdit:IsCanSwitchCloudVar()
  local canNew = self.model:IsCanNewCloudVar(self.paramData.scope)
  if canNew or self.isEdit and self.editParamData and self.editParamData.iscloud then
    return true
  end
  return false
end
