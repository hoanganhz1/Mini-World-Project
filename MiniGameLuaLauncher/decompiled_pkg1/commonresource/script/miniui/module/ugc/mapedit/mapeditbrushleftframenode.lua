local MapEditBrushLeftFrameNode = ClassEx("MapEditBrushLeftFrameNode")

function MapEditBrushLeftFrameNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
  self:Refresh()
end

function MapEditBrushLeftFrameNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
  end
end

function MapEditBrushLeftFrameNode:InitData()
  self.currentCubeIndex = 1
  self.isShowParamPage = false
  self.progressItemKeys = {}
  self.switchBtnKeys = {}
end

function MapEditBrushLeftFrameNode:InitUI()
  self.widgets = {}
  if self.root then
    self.widgets.cubeList = self.root:getChild("cubeList")
    self.widgets.blockBtn = self.root:getChild("blockBtn")
    self.widgets.paramFrame = self.root:getChild("paramFrame")
    if self.widgets.paramFrame then
      self.widgets.cubeName = self.widgets.paramFrame:getChild("frameName")
      self.widgets.progressList = self.widgets.paramFrame:getChild("progressList")
      self.widgets.switchBtnList = self.widgets.paramFrame:getChild("switchBtnList")
      self.widgets.paramCloseBtn = self.widgets.paramFrame:getChild("btn_close")
      self.widgets.paramOpenBtn = self.widgets.paramFrame:getChild("btn_open")
      self.widgets.bottomFrame = self.widgets.paramFrame:getChild("bottomFrame")
      self.widgets.topBg = self.widgets.paramFrame:getChild("bg_up")
      if self.widgets.bottomFrame then
        self.widgets.bottomSwitchName = self.widgets.bottomFrame:getChild("lbl_name")
        self.widgets.bottomSwitchBtn = self.widgets.bottomFrame:getChild("switchBtn")
      end
    end
  end
  self:RegisterEvents()
end

function MapEditBrushLeftFrameNode:OnRemove()
  self:UnRegisterEvents()
  self.inited = false
  self.widgets = {}
  self.currentCubeIndex = 1
  self.isShowParamPage = false
end

function MapEditBrushLeftFrameNode:RegisterEvents()
  if self.widgets.cubeList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.cubeList, "GList.itemRenderer", function(comp, idx, obj)
      if self.CubeListCellRenderer then
        self:CubeListCellRenderer(comp, idx, obj)
      end
    end)
    self.click_cubeList_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.cubeList, UIEventType_ClickItem, function(obj, context)
      if self.CubeListClickItem then
        self:CubeListClickItem(obj, context)
      end
      context:stopPropagation()
    end)
  end
  if self.widgets.progressList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.progressList, "GList.itemRenderer", function(comp, idx, obj)
      if self.ProgressListCellRenderer then
        self:ProgressListCellRenderer(comp, idx, obj)
      end
    end)
  end
  if self.widgets.switchBtnList then
    GetInst("MiniUIComponents"):setCallback(self.widgets.switchBtnList, "GList.itemRenderer", function(comp, idx, obj)
      if self.SwitchBtnListCellRenderer then
        self:SwitchBtnListCellRenderer(comp, idx, obj)
      end
    end)
  end
  if self.widgets.blockBtn then
    self.click_blockBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockBtn, UIEventType_Click, function(obj, context)
      self:OnBlockBtnClick()
      context:stopPropagation()
    end)
  end
  if self.widgets.paramOpenBtn then
    self.click_paramOpenBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.paramOpenBtn, UIEventType_Click, function(obj, context)
      self:ShowParamPage()
      context:stopPropagation()
    end)
  end
  if self.widgets.paramCloseBtn then
    self.click_paramCloseBtn_key = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.paramCloseBtn, UIEventType_Click, function(obj, context)
      self:HideParamPage()
      context:stopPropagation()
    end)
  end
end

function MapEditBrushLeftFrameNode:UnRegisterEvents()
  if self.widgets.cubeList and self.click_cubeList_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.cubeList, self.click_cubeList_key)
    self.click_cubeList_key = nil
  end
  if self.widgets.blockBtn and self.click_blockBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockBtn, self.click_blockBtn_key)
    self.click_blockBtn_key = nil
  end
  if self.widgets.paramOpenBtn and self.click_paramOpenBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.paramOpenBtn, self.click_paramOpenBtn_key)
    self.click_paramOpenBtn_key = nil
  end
  if self.widgets.paramCloseBtn and self.click_paramCloseBtn_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.paramCloseBtn, self.click_paramCloseBtn_key)
    self.click_paramCloseBtn_key = nil
  end
  for key, value in pairs(self.progressItemKeys) do
    if type(value) == "table" then
      for k, v in pairs(value) do
        GetInst("MiniUIEventDispatcher"):removeEventListener(k, v)
      end
    end
  end
  self.progressItemKeys = {}
  for key, value in pairs(self.switchBtnKeys) do
    GetInst("MiniUIEventDispatcher"):removeEventListener(key, value)
  end
  self.switchBtnKeys = {}
end

function MapEditBrushLeftFrameNode:RefreshBrushPage()
  self:RefreshCubeList()
  if self.isShowParamPage then
    self:ShowParamPage()
  else
    self:HideParamPage()
  end
  self:BrushModeFiller(self.model:GetCurFillerId(MAP_EDIT_MODE_BRUSH))
end

function MapEditBrushLeftFrameNode:RefreshCubeList()
  local cubeTypeList = self.model.brushModeSelectConfig.type
  if cubeTypeList and self.widgets.cubeList then
    self.widgets.cubeList:setNumItems(#cubeTypeList)
    self.currentCubeIndex = 1
    self.widgets.cubeList:setSelectedIndex(self.currentCubeIndex - 1)
    self:SelectShape(1)
    self:RefreshParamPage()
  end
end

function MapEditBrushLeftFrameNode:CubeListCellRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local brushModeSelectConfig = self.model.brushModeSelectConfig
  if item and brushModeSelectConfig then
    local icon = item:getChild("icon")
    if icon then
      if brushModeSelectConfig.icon and brushModeSelectConfig.icon[index] and brushModeSelectConfig.icon[index].name then
        icon:setVisible(true)
        icon:setURL(string.format("ui://c_ingame/%s", brushModeSelectConfig.icon[index].name))
      else
        icon:setVisible(false)
      end
    end
  end
end

function MapEditBrushLeftFrameNode:CubeListClickItem(obj, context)
  if self.widgets.cubeList then
    self.currentCubeIndex = self.widgets.cubeList:getSelectedIndex() + 1
    self:SelectShape(self.currentCubeIndex)
    self:RefreshParamPage()
  end
end

function MapEditBrushLeftFrameNode:SelectShape(index)
  local param = self.model:GetMapEditParam()
  if param.shapeType == index then
    return
  end
  MapEditManager:CancelSelectArea()
  local curType = self.model.brushModeSelectConfig.type[index]
  local brashPropInfo = self.model:GetBrashPropInfo(curType)
  self.model:PropInfoConversionMapEditParam(brashPropInfo)
  param = self.model:GetMapEditParam()
  param.shapeType = index
  self.parent:TryRefreshEditParam(param)
  self.parent:ResetFunctionBtnState()
end

function MapEditBrushLeftFrameNode:OnBlockBtnClick()
  local function callback(ret)
    if ret and ret.blockID and ret.blockID > 0 then
      self:BrushModeFiller(ret.blockID)
    end
  end
  
  local param = {}
  param.useLibrary = 1
  param.okCallBack = callback
  param.isReplaceBlock = false
  param.disableOperateUI = false
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/ugc_pluginChooseDlg"
  })
  GetInst("MiniUIManager"):OpenUI("PluginChooseDlg", "miniui/miniworld/ugc_pluginChooseDlg", "PluginChooseOriginalDlgAutoGen", param)
end

function MapEditBrushLeftFrameNode:BrushModeFiller(blockId)
  if not blockId or blockId < 0 then
    return
  end
  local param = self.model:GetMapEditParam()
  param.extraParam.fillerId = blockId
  self.model:SetCurFillerId(blockId, MAP_EDIT_MODE_BRUSH)
  if self.widgets.blockBtn then
    local icon = self.widgets.blockBtn:getChild("icon")
    if icon then
      MiniuiSetItemIcon(blockId, icon)
    end
    self.parent:SetKeyTextVisible(self.widgets.blockBtn)
  end
  self.parent:TryRefreshEditParam(param)
end

function MapEditBrushLeftFrameNode:RegisterProgressItem(item, itemData)
  if not item or not itemData then
    return
  end
  self:UnRegisterProgressItem(item)
  item:setCustomData(itemData)
  self.progressItemKeys[item] = {}
  local nameText = item:getChild("lbl_name")
  if nameText then
    if itemData.nameid then
      nameText:setText(GetS(itemData.nameid))
    else
      nameText:setText("")
    end
  end
  local progressBar = item:getChild("progressBar")
  if progressBar then
    self.progressItemKeys[item][progressBar] = GetInst("MiniUIEventDispatcher"):addEventListener(progressBar, UIEventType_Changed, function(obj, context)
      local dataValue = context:getDataValue()
      local progressVal = itemData.minVal + math.floor(obj:getValue() / 100 * (itemData.maxVal - itemData.minVal) + 0.5)
      self:UpdateProgressItemVal(item, progressVal)
      context:stopPropagation()
    end)
  end
  local leftBtn = item:getChild("btn_left")
  if leftBtn then
    self.progressItemKeys[item][leftBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(leftBtn, UIEventType_Click, function(obj, context)
      local param = self.model:GetMapEditParam()
      if param and itemData.type then
        self:UpdateProgressItemVal(item, param.extraParam[itemData.type] - 1)
      end
      context:stopPropagation()
    end)
  end
  local rightBtn = item:getChild("btn_right")
  if rightBtn then
    self.progressItemKeys[item][rightBtn] = GetInst("MiniUIEventDispatcher"):addEventListener(rightBtn, UIEventType_Click, function(obj, context)
      local param = self.model:GetMapEditParam()
      if param and itemData.type then
        self:UpdateProgressItemVal(item, param.extraParam[itemData.type] + 1)
      end
      context:stopPropagation()
    end)
  end
  local param = self.model:GetMapEditParam()
  if param and itemData.type then
    self:UpdateProgressItemVal(item, param.extraParam[itemData.type])
  end
end

function MapEditBrushLeftFrameNode:UpdateProgressItemVal(item, val)
  if not item or not val then
    return
  end
  local itemData = item:getCustomData()
  if not itemData then
    return
  end
  local progressValue
  if itemData.maxVal and itemData.minVal then
    if val > itemData.maxVal then
      val = itemData.maxVal
    elseif val < itemData.minVal then
      val = itemData.minVal
    end
    progressValue = math.floor((val - itemData.minVal) / (itemData.maxVal - itemData.minVal) * 100 + 0.5)
  end
  local numText = item:getChild("lbl_num")
  if numText then
    numText:setText(tostring(val))
  end
  local progressBar = item:getChild("progressBar")
  if progressBar and progressValue then
    progressBar:setValue(progressValue)
  end
  local param = self.model:GetMapEditParam()
  if param and itemData.type then
    param.extraParam[itemData.type] = val
    self.parent:TryRefreshEditParam(param)
  end
end

function MapEditBrushLeftFrameNode:UnRegisterProgressItem(item)
  if not item then
    return
  end
  if not self.progressItemKeys[item] then
    return
  end
  local progressBar = item:getChild("progressBar")
  if progressBar and self.progressItemKeys[item][progressBar] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(progressBar, self.progressItemKeys[item][progressBar])
  end
  local leftBtn = item:getChild("btn_left")
  if leftBtn and self.progressItemKeys[item][leftBtn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(leftBtn, self.progressItemKeys[item][leftBtn])
  end
  local rightBtn = item:getChild("btn_right")
  if rightBtn and self.progressItemKeys[item][rightBtn] then
    GetInst("MiniUIEventDispatcher"):removeEventListener(rightBtn, self.progressItemKeys[item][rightBtn])
  end
  self.progressItemKeys[item] = nil
end

function MapEditBrushLeftFrameNode:RegisterSwitchBtn(btn, callback)
  if not btn then
    return
  end
  self:UnRegisterSwitchBtn(btn)
  self.switchBtnKeys[btn] = GetInst("MiniUIEventDispatcher"):addEventListener(btn, UIEventType_Click, function(obj, context)
    if callback then
      callback(self, btn)
    end
    context:stopPropagation()
  end)
end

function MapEditBrushLeftFrameNode:UnRegisterSwitchBtn(btn)
  if not btn then
    return
  end
  if not self.switchBtnKeys[btn] then
    return
  end
  GetInst("MiniUIEventDispatcher"):removeEventListener(btn, self.switchBtnKeys[btn])
  self.switchBtnKeys[btn] = nil
end

function MapEditBrushLeftFrameNode:RefreshSwitchBtnList(listData)
  if not listData or not self.widgets.switchBtnList then
    return
  end
  self.widgets.switchBtnList:setNumItems(#listData)
  self:SetListTouchable(self.widgets.switchBtnList, false)
end

function MapEditBrushLeftFrameNode:SwitchBtnListCellRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local itemData
  local brushConfig = self.model.brushModeSelectConfig
  if brushConfig then
    local brushType = brushConfig.type[self.currentCubeIndex]
    if brushType then
      local paramData = brushConfig.defaultParam[brushType]
      if paramData and paramData.switchList then
        itemData = paramData.switchList[index]
      end
    end
  end
  if item then
    local btnName = item:getChild("lbl_name")
    if btnName and itemData and itemData.nameid then
      btnName:setText(GetS(itemData.nameid))
    end
    local switchBtn = item:getChild("switchBtn")
    if switchBtn then
      local param = self.model:GetMapEditParam()
      local curDir = param.extraParam.pointplaneDir
      local curSetDir = self.parent:getDirByIndex(index)
      if curDir == curSetDir then
        self:ChangeSwitchBtnState(switchBtn, true)
      else
        self:ChangeSwitchBtnState(switchBtn, false)
      end
      switchBtn:setCustomData(index)
      self:RegisterSwitchBtn(switchBtn, self.OnTwoPointSwitchBtnClick)
    end
  end
end

function MapEditBrushLeftFrameNode:ChangeSwitchBtnState(btn, isOn)
  if not btn then
    return
  end
  local switchControl = btn:getController("switch")
  if switchControl then
    if isOn then
      switchControl:setSelectedIndex(1)
    else
      switchControl:setSelectedIndex(0)
    end
  end
end

function MapEditBrushLeftFrameNode:OnSwitchBtnClick(btn)
  local param = self.model:GetMapEditParam()
  local curType = param.shapeType
  local CurParamValue = self.model:GetCurParamValue(curType, "switch")
  if CurParamValue then
    if param.extraParam[CurParamValue] then
      param.extraParam[CurParamValue] = false
      self:ChangeSwitchBtnState(btn, false)
    else
      param.extraParam[CurParamValue] = true
      self:ChangeSwitchBtnState(btn, true)
    end
    self.parent:TryRefreshEditParam(param)
  end
end

function MapEditBrushLeftFrameNode:OnTwoPointSwitchBtnClick(btn)
  local index = btn:getCustomData()
  local param = self.model:GetMapEditParam()
  local curDir = param.extraParam.pointplaneDir
  local curSetDir = self.parent:getDirByIndex(index)
  if curDir == curSetDir then
    return
  end
  param.extraParam.pointplaneDir = curSetDir
  self.parent:TryRefreshEditParam(param)
  local brushConfig = self.model.brushModeSelectConfig
  if brushConfig then
    local brushType = brushConfig.type[self.currentCubeIndex]
    if brushType then
      local paramData = brushConfig.defaultParam[brushType]
      if paramData and self.widgets.switchBtnList then
        if paramData.switchList then
          self.widgets.switchBtnList:setVisible(true)
          self:RefreshSwitchBtnList(paramData.switchList)
        else
          self.widgets.switchBtnList:setVisible(false)
        end
      end
    end
  end
end

function MapEditBrushLeftFrameNode:RefreshProgressList(listData)
  if not listData or not self.widgets.progressList then
    return
  end
  self.widgets.progressList:setNumItems(#listData)
  self:SetListTouchable(self.widgets.progressList, false)
end

function MapEditBrushLeftFrameNode:ProgressListCellRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GComponent")
  local index = idx + 1
  local itemData
  local brushConfig = self.model.brushModeSelectConfig
  if brushConfig then
    local brushType = brushConfig.type[self.currentCubeIndex]
    if brushType then
      local paramData = brushConfig.defaultParam[brushType]
      if paramData and paramData.bar then
        itemData = paramData.bar[index]
      end
    end
  end
  self:RegisterProgressItem(item, itemData)
end

function MapEditBrushLeftFrameNode:RefreshBottomSwitchBtn(data)
  if not data then
    return
  end
  if self.widgets.bottomSwitchName then
    if data.nameid then
      self.widgets.bottomSwitchName:setText(GetS(data.nameid))
    else
      self.widgets.bottomSwitchName:setText("")
    end
  end
  if self.widgets.bottomSwitchBtn then
    self:RegisterSwitchBtn(self.widgets.bottomSwitchBtn, self.OnSwitchBtnClick)
    local param = self.model:GetMapEditParam()
    local curType = param.shapeType
    local CurParamValue = self.model:GetCurParamValue(curType, "switch")
    if CurParamValue then
      if param.extraParam[CurParamValue] then
        self:ChangeSwitchBtnState(self.widgets.bottomSwitchBtn, true)
      else
        self:ChangeSwitchBtnState(self.widgets.bottomSwitchBtn, false)
      end
    end
  end
end

function MapEditBrushLeftFrameNode:SetTopPageHeight(itemNum)
  if self.widgets.topBg and itemNum then
    local size = self.widgets.topBg:getSize()
    self.widgets.topBg:setSize(size.width, 44 + itemNum * 55)
  end
end

function MapEditBrushLeftFrameNode:RefreshParamPage()
  local brushConfig = self.model.brushModeSelectConfig
  if brushConfig then
    local brushType = brushConfig.type[self.currentCubeIndex]
    if brushType then
      local paramData = brushConfig.defaultParam[brushType]
      if paramData then
        if self.widgets.cubeName then
          if paramData.name then
            self.widgets.cubeName:setText(GetS(paramData.name))
          else
            self.widgets.cubeName:setText("")
          end
        end
        self:SetTopPageHeight(0)
        if self.widgets.progressList then
          if paramData.bar then
            self.widgets.progressList:setVisible(true)
            self:RefreshProgressList(paramData.bar)
            self:SetTopPageHeight(#paramData.bar)
          else
            self.widgets.progressList:setVisible(false)
          end
        end
        if self.widgets.switchBtnList then
          if paramData.switchList then
            self.widgets.switchBtnList:setVisible(true)
            self:RefreshSwitchBtnList(paramData.switchList)
            self:SetTopPageHeight(#paramData.switchList)
          else
            self.widgets.switchBtnList:setVisible(false)
          end
        end
        if self.widgets.bottomFrame then
          if paramData.switch then
            self.widgets.bottomFrame:setVisible(true)
            self:RefreshBottomSwitchBtn(paramData.switch)
          else
            self.widgets.bottomFrame:setVisible(false)
          end
        end
      end
    end
  end
end

function MapEditBrushLeftFrameNode:ShowParamPage()
  self.isShowParamPage = true
  if self.widgets.paramOpenBtn then
    self.widgets.paramOpenBtn:setVisible(false)
  end
  if self.widgets.paramCloseBtn then
    self.widgets.paramCloseBtn:setVisible(true)
  end
  if self.widgets.topBg then
    self.widgets.topBg:setVisible(true)
  end
  if self.widgets.cubeName then
    self.widgets.cubeName:setVisible(true)
  end
  self:RefreshParamPage()
end

function MapEditBrushLeftFrameNode:HideParamPage()
  self.isShowParamPage = false
  if self.widgets.paramOpenBtn then
    self.widgets.paramOpenBtn:setVisible(true)
  end
  if self.widgets.paramCloseBtn then
    self.widgets.paramCloseBtn:setVisible(false)
  end
  if self.widgets.topBg then
    self.widgets.topBg:setVisible(false)
  end
  if self.widgets.cubeName then
    self.widgets.cubeName:setVisible(false)
  end
  if self.widgets.progressList then
    self.widgets.progressList:setVisible(false)
  end
  if self.widgets.switchBtnList then
    self.widgets.switchBtnList:setVisible(false)
  end
  if self.widgets.bottomFrame then
    self.widgets.bottomFrame:setVisible(false)
  end
end

function MapEditBrushLeftFrameNode:SetListTouchable(list, bEnable)
  if list then
    local srollpane = list:getScrollPane()
    if srollpane and srollpane.setTouchable then
      srollpane:setTouchable(bEnable)
      srollpane:setMouseWheelEnabled(bEnable)
    end
  end
end
