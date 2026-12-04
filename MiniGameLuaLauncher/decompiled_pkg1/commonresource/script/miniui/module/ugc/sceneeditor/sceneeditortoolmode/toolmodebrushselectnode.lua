local ToolModeBrushSelectNode = ClassEx("ToolModeBrushSelectNode")

function ToolModeBrushSelectNode:Init(param)
  if param then
    self.parent = param.parent
    self.root = param.root
    self.model = param.model
  end
end

function ToolModeBrushSelectNode:Refresh()
  if not self.inited then
    self.inited = true
    self:InitData()
    self:InitUI()
    self:InitSelectBlock()
  end
  self.widgets.leftFrame:setVisible(true)
  self.widgets.rightFrame:setVisible(true)
  self:RefreshLeftBtnSwitch()
  self:RefreshEditItemVisible()
  GetInst("UGCToolInterface"):SetEditParam("shapeType", nil, self.saveData.brushTypeIndex)
  GetInst("UGCToolInterface"):SetEditParam("handleType", nil, self.saveData.handleType)
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "isSolid", self.saveData.isSolid[self.saveData.brushTypeIndex])
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "fillerId", self.saveData.blockIds[self.saveData.selectBlockIndex])
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneDir", self.saveData.pointplaneDir)
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneMode", self.saveData.pointplaneMode)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  self.parent:RegisterEditCallback(self, self.OnMapEditMessage)
  self.parent:RegisterParamCallback(self, self.OnMapEditParam)
end

function ToolModeBrushSelectNode:InitData()
  self.data = {}
  self.saveData = GetInst("UGCToolInterface"):GetBrushData()
  self.SHAPE_TYPE = {
    {
      name = GetS(300227),
      id = 4,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type1",
      txt1 = GetS(20258),
      txt2 = ""
    },
    {
      name = GetS(300228),
      id = 6,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type2",
      txt1 = GetS(300221),
      txt2 = GetS(300222)
    },
    {
      name = GetS(300229),
      id = 5,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type3",
      txt1 = GetS(300248),
      txt2 = GetS(300249)
    },
    {
      name = GetS(25022),
      id = 1,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type4",
      txt1 = GetS(300223),
      txt2 = GetS(25009)
    },
    {
      name = GetS(25024),
      id = 3,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type5",
      txt1 = GetS(300223),
      txt2 = GetS(25009)
    },
    {
      name = GetS(25023),
      id = 2,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type6",
      txt1 = GetS(300223),
      txt2 = GetS(25009)
    },
    {
      name = GetS(300230),
      id = 7,
      icon = "ui://ugc_sceneeditor/image2/icon_brush_type7",
      txt1 = GetS(25029),
      txt2 = GetS(25030),
      txt3 = GetS(25031)
    }
  }
  self.curShapeType = 1
  self.BRUSH_TYPE = GetInst("UGCToolInterface").BRUSH_TYPE
  self.SWITCH_MODE = {
    PLAY = 1,
    SWITCH = 2,
    DELETE = 3
  }
  self.curSwitchMode = self.SWITCH_MODE.PLAY
  self.MAX_BLOCK_NUM = 5
end

function ToolModeBrushSelectNode:InitUI()
  self.widgets = {}
  self.controller = {}
  self.key = {}
  if self.root then
    self.curShapeType = self:GetShapeTypeByBrushIndex(self.saveData.brushTypeIndex)
    self.widgets.leftFrame = self.root:getChild("left")
    self.widgets.leftBtnShrink = self.widgets.leftFrame:getChild("buttonShrink")
    self.widgets.leftList = self.widgets.leftFrame:getChild("list")
    self.widgets.leftBtnSwitch = self.widgets.leftFrame:getChild("btnSwitch")
    self.widgets.leftBtnStandy = self.widgets.leftFrame:getChild("btnStandy")
    self.widgets.leftBtnExtend = self.widgets.leftFrame:getChild("btnExtend")
    self.widgets.leftBtnExtendList = self.widgets.leftBtnExtend:getChild("list")
    self.controller.leftFrame = self.widgets.leftFrame:getController("c1")
    self.key.leftBtnShrink = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftBtnShrink, UIEventType_Click, function(obj, context)
      if self.RefreshController then
        self:RefreshController()
      end
    end)
    self:ChangeShapeType(self.curShapeType)
    self.widgets.leftList:removeChildren()
    for i, v in ipairs(self.SHAPE_TYPE) do
      local item = self.widgets.leftList:addItemFromPool()
      item:setIcon(v.icon)
    end
    self.key.leftList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftList, UIEventType_ClickItem, function(obj, context)
      if self.OnLeftListItemClick then
        self:OnLeftListItemClick()
      end
    end)
    self.widgets.leftList:setSelectedIndex(self.curShapeType - 1)
    self.key.leftBtnSwitch = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftBtnSwitch, UIEventType_Click, function(obj, context)
      if self.OnSolidBtnChanged then
        self:OnSolidBtnChanged()
      end
    end)
    self.key.leftBtnExtendList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.leftBtnExtendList, UIEventType_ClickItem, function(obj, context)
      if self.OnBtnExtendListItemClick then
        self:OnBtnExtendListItemClick()
      end
    end)
    self.widgets.rightFrame = self.root:getChild("right")
    self.widgets.rightList = self.widgets.rightFrame:getChild("list")
    self.key.rightList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.rightList, UIEventType_ClickItem, function(obj, context)
      local index = self.widgets.rightList:getSelectedIndex() + 1
      self:OnRightListItemClick(index)
    end)
    self.widgets.rightList:setSelectedIndex(self.saveData.handleType - 1)
    self.widgets.editItem = self.root:getChild("editItem")
    self.key.editItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.editItem, UIEventType_Click, function(obj, context)
      if self.OnEditItemDown then
        self:OnEditItemDown()
      end
    end)
    self:RefreshEditItem()
    if self.widgets.editItem then
      self.widgets.editItem:setVisible(false)
    end
    self.widgets.blockList = self.root:getChild("list")
    self.key.blockList = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.blockList, UIEventType_ClickItem, function(obj, context)
      if self.OnBlockListItemClick then
        self:OnBlockListItemClick()
      end
    end)
    self:ShowBlockList()
    self.widgets.buttonRevoke = self.root:getChild("buttonRevoke")
    self.widgets.buttonRecovery = self.root:getChild("buttonRecovery")
    self.widgets.buttonReset = self.root:getChild("buttonReset")
    self.widgets.buttonSure = self.root:getChild("buttonSure")
    self.key.buttonRevoke = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRevoke, UIEventType_Click, function(obj, context)
      if self.OnRevoke then
        self:OnRevoke()
      end
    end)
    self.key.buttonRecovery = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonRecovery, UIEventType_Click, function(obj, context)
      if self.OnRecovery then
        self:OnRecovery()
      end
    end)
    self.key.buttonReset = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonReset, UIEventType_Click, function(obj, context)
      if self.OnReset then
        self:OnReset()
      end
    end)
    self.key.buttonSure = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.buttonSure, UIEventType_Click, function(obj, context)
      if self.OnSure then
        self:OnSure()
      end
    end)
  end
end

function ToolModeBrushSelectNode:Reset()
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftBtnShrink, self.key.leftBtnShrink)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftList, self.key.leftList)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.rightList, self.key.rightList)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftBtnSwitch, self.key.leftBtnSwitch)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.leftBtnExtendList, self.key.leftBtnExtendList)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.editItem, self.key.editItem)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.blockList, self.key.blockList)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonRevoke, self.key.buttonRevoke)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonRecovery, self.key.buttonRecovery)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonReset, self.key.buttonReset)
  GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.buttonSure, self.key.buttonSure)
end

function ToolModeBrushSelectNode:GetShapeTypeByBrushIndex(brushIndex)
  for i = 1, #self.SHAPE_TYPE do
    if self.SHAPE_TYPE[i].id == brushIndex then
      return i
    end
  end
  return 1
end

function ToolModeBrushSelectNode:RefreshController()
  local arrow = self.widgets.leftBtnShrink:getChild("arrow")
  if self.controller.leftFrame and arrow then
    local index = self.controller.leftFrame:getSelectedIndex()
    if index == 0 then
      self.controller.leftFrame:setSelectedIndex(1)
      if arrow then
        arrow:setScaleY(-1)
      end
    elseif index == 1 then
      self.controller.leftFrame:setSelectedIndex(0)
      if arrow then
        arrow:setScaleY(1)
      end
    end
  end
end

function ToolModeBrushSelectNode:ShrinkLeftList()
  local arrow = self.widgets.leftBtnShrink:getChild("arrow")
  if self.controller.leftFrame and arrow then
    local index = self.controller.leftFrame:getSelectedIndex()
    if index == 1 then
      self.controller.leftFrame:setSelectedIndex(0)
      if arrow then
        arrow:setScaleY(1)
      end
    end
  end
end

function ToolModeBrushSelectNode:ResetBtnSwitch(txt1, txt2)
  if self.widgets.leftBtnSwitch then
    local open = self.widgets.leftBtnSwitch:getChild("open")
    if open and txt2 then
      open:setText(txt2)
    end
    local close = self.widgets.leftBtnSwitch:getChild("close")
    if close and txt1 then
      close:setText(txt1)
    end
  end
end

function ToolModeBrushSelectNode:ResetBtnStandy(txt1)
  if self.widgets.leftBtnStandy then
    local title = self.widgets.leftBtnStandy:getChild("title")
    if title and txt1 then
      title:setText(txt1)
    end
  end
end

function ToolModeBrushSelectNode:ResetBtnExtend(txt1, txt2, txt3)
  if self.widgets.leftBtnExtend then
    local list = self.widgets.leftBtnExtend:getChild("list")
    if list then
      local children = list:getChildren()
      for i = 1, #children do
        local item = children[i]
        if i == 1 then
          item:setTitle(txt1)
        elseif i == 2 then
          item:setTitle(txt2)
        elseif i == 3 then
          item:setTitle(txt3)
        end
      end
    end
    if self.saveData.pointplaneDir == 1 then
      self.widgets.leftBtnExtend:setTitle(txt1)
    elseif self.saveData.pointplaneDir == 2 then
      self.widgets.leftBtnExtend:setTitle(txt2)
    elseif self.saveData.pointplaneDir == 3 then
      self.widgets.leftBtnExtend:setTitle(txt3)
    end
  end
end

function ToolModeBrushSelectNode:OnLeftListItemClick()
  local index = self.widgets.leftList:getSelectedIndex() + 1
  self:ChangeShapeType(index)
  self.controller.leftFrame:setSelectedIndex(0)
  local arrow = self.widgets.leftBtnShrink:getChild("arrow")
  if arrow then
    arrow:setScaleY(1)
  end
  self.curShapeType = index
  if self.SHAPE_TYPE[index] then
    local id = self.SHAPE_TYPE[index].id
    self.saveData.brushTypeIndex = id
    GetInst("UGCToolInterface"):SetEditParam("shapeType", nil, id)
    GetInst("UGCToolInterface"):TryRefreshEditParam()
  end
  local isSolid = self.saveData.isSolid[self.saveData.brushTypeIndex]
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "isSolid", isSolid)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  self:RefreshLeftBtnSwitch()
  self:RefreshEditItemVisible()
end

function ToolModeBrushSelectNode:ChangeShapeType(index)
  local shapeType = self.SHAPE_TYPE[index]
  if shapeType then
    self.widgets.leftBtnShrink:setIcon(shapeType.icon)
    local param
    if shapeType.id == 1 then
      param = SceneEditorUIDef.GESTURE.TOOLCUBE
    elseif shapeType.id == 2 then
      param = SceneEditorUIDef.GESTURE.TOOLCYLINDER
    elseif shapeType.id == 3 then
      param = SceneEditorUIDef.GESTURE.TOOLSHERE
    elseif shapeType.id == 4 then
      param = SceneEditorUIDef.GESTURE.TOOLPOINT
    elseif shapeType.id == 5 then
      param = SceneEditorUIDef.GESTURE.TOOLPLANE
    elseif shapeType.id == 6 then
      param = SceneEditorUIDef.GESTURE.TOOLLINE
    elseif shapeType.id == 7 then
      param = SceneEditorUIDef.GESTURE.TOOLSLOPE
    end
    if param then
      GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.mainframe_show_gesture, param)
    end
  end
end

function ToolModeBrushSelectNode:OnSolidBtnChanged(isSolid)
  if self.widgets.leftBtnSwitch then
    local isSolid = self.widgets.leftBtnSwitch:isSelected()
    if self.curShapeType == 3 then
      if isSolid then
        self.saveData.pointplaneMode = 2
        SceneEditorShowCenterTip(GetS(300320), false, nil, true)
      else
        self.saveData.pointplaneMode = 1
        SceneEditorShowCenterTip(GetS(300319), false, nil, true)
      end
      GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneMode", self.saveData.pointplaneMode)
      GetInst("UGCToolInterface"):TryRefreshEditParam()
    else
      self.saveData.isSolid[self.saveData.brushTypeIndex] = isSolid
      GetInst("UGCToolInterface"):SetEditParam("extraParam", "isSolid", isSolid)
      GetInst("UGCToolInterface"):TryRefreshEditParam()
    end
    self:ShrinkLeftList()
  end
end

function ToolModeBrushSelectNode:OnBtnExtendListItemClick()
  local index = self.widgets.leftBtnExtendList:getSelectedIndex() + 1
  self.saveData.pointplaneDir = index
  local isSolid = self.saveData.isSolid[self.saveData.brushTypeIndex]
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "pointplaneDir", index)
  GetInst("UGCToolInterface"):SetEditParam("extraParam", "isSolid", isSolid)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  self:RefreshLeftBtnSwitch()
  self:ShrinkLeftList()
end

function ToolModeBrushSelectNode:RefreshLeftBtnSwitch()
  local type = self.SHAPE_TYPE[self.curShapeType]
  self.widgets.leftBtnSwitch:setVisible(self.curShapeType == 3 or self.curShapeType == 4 or self.curShapeType == 5 or self.curShapeType == 6)
  self.widgets.leftBtnStandy:setVisible(self.curShapeType == 1 or self.curShapeType == 2)
  self.widgets.leftBtnExtend:setVisible(self.curShapeType == 7)
  local isSolid = self.saveData.isSolid[self.saveData.brushTypeIndex]
  if self.curShapeType == 1 then
    self:ResetBtnStandy(type.txt1)
    SceneEditorShowCenterTip(GetS(300317), false, nil, true)
  elseif self.curShapeType == 2 then
    self:ResetBtnStandy(type.txt1)
    SceneEditorShowCenterTip(GetS(300318), false, nil, true)
  elseif self.curShapeType == 3 then
    self:ResetBtnSwitch(type.txt1, type.txt2)
    if self.saveData.pointplaneMode == 1 then
      self.widgets.leftBtnSwitch:setSelected(false)
      SceneEditorShowCenterTip(GetS(300319), false, nil, true)
    elseif self.saveData.pointplaneMode == 2 then
      self.widgets.leftBtnSwitch:setSelected(true)
      SceneEditorShowCenterTip(GetS(300320), false, nil, true)
    end
  elseif self.curShapeType == 4 then
    self:ResetBtnSwitch(type.txt1, type.txt2)
    self.widgets.leftBtnSwitch:setSelected(isSolid)
    SceneEditorShowCenterTip(GetS(300321), false, nil, true)
  elseif self.curShapeType == 5 then
    self:ResetBtnSwitch(type.txt1, type.txt2)
    self.widgets.leftBtnSwitch:setSelected(isSolid)
    SceneEditorShowCenterTip(GetS(300321), false, nil, true)
  elseif self.curShapeType == 6 then
    self:ResetBtnSwitch(type.txt1, type.txt2)
    self.widgets.leftBtnSwitch:setSelected(isSolid)
    SceneEditorShowCenterTip(GetS(300321), false, nil, true)
  elseif self.curShapeType == 7 then
    self:ResetBtnExtend(type.txt1, type.txt2, type.txt3)
    SceneEditorShowCenterTip(GetS(300321), false, nil, true)
  end
end

function ToolModeBrushSelectNode:OnRightListItemClick(index)
  if index == self.SWITCH_MODE.PLAY then
    SceneEditorShowCenterTip(GetS(300325), false, nil, true)
  elseif index == self.SWITCH_MODE.SWITCH then
    index = 3
    SceneEditorShowCenterTip(GetS(300326), false, nil, true)
  elseif index == self.SWITCH_MODE.DELETE then
    index = 2
    SceneEditorShowCenterTip(GetS(300301), false, nil, true)
  end
  GetInst("UGCToolInterface"):SetEditParam("handleType", nil, index)
  GetInst("UGCToolInterface"):TryRefreshEditParam()
  self:ShrinkLeftList()
  self:RefreshEditItemVisible()
end

function ToolModeBrushSelectNode:RefreshEditItem()
  local icon = self.widgets.editItem:getChild("icon")
  local title = self.widgets.editItem:getChild("title")
  local id = self.saveData.blockIds[self.saveData.selectBlockIndex]
  if id then
    local srcId = GetBlockSrcID(id)
    if IsDyeableBlockLua(srcId) and id == CurMainPlayer:getCurToolID() then
      local defaultid = GetDefaultBlockId2(srcId)
      MiniuiSetItemIcon(defaultid or srcId, icon)
      local tempr = 255
      local tempg = 255
      local tempb = 255
      local color = GetInst("ResourceLibDataManager"):GetBlockCacheColor(srcId)
      if color ~= -1 or color ~= 0 then
        tempb = color % 256
        tempg = color / 256 % 256
        tempr = color / 65536 % 256
      end
      icon:setColor({
        r = tempr,
        g = tempg,
        b = tempb
      })
    else
      icon:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      MiniuiSetItemIcon(id, icon)
      local def = ModEditorMgr:getBlockItemDefById(id) or ModEditorMgr:getItemDefById(id) or ItemDefCsv:get(id)
      if def and title then
        title:setText(def.Name)
      end
    end
  end
end

function ToolModeBrushSelectNode:RefreshEditItemVisible()
  local index = self.widgets.rightList:getSelectedIndex() + 1
  if self.curShapeType == 3 then
    if index == self.SWITCH_MODE.SWITCH then
      self.widgets.editItem:setVisible(true)
    else
      self.widgets.editItem:setVisible(false)
    end
  elseif index == self.SWITCH_MODE.DELETE then
    self.widgets.editItem:setVisible(false)
  else
    self.widgets.editItem:setVisible(true)
  end
end

function ToolModeBrushSelectNode:OnEditItemDown()
  local function callback(blockId, replaceIds)
    self:OnSideBarCallback(blockId)
  end
  
  local param = {}
  param.blockState = true
  param.callback = callback
  param.disableOperateUI = true
  if not GetInst("MiniUIManager"):IsShown("ResourceSidebarAutoGen") then
    GetInst("MiniUIManager"):OpenUI("ResourceSidebar", "miniui/miniworld/ugc_resourcesidebar", "ResourceSidebarAutoGen", param)
  else
    local id = self.saveData.blockIds[self.saveData.selectBlockIndex]
    if GetInst("MiniUIManager"):GetCtrl("ResourceSidebar") and id then
      GetInst("MiniUIManager"):GetCtrl("ResourceSidebar"):ShowSelectBlock(id, callback)
    end
  end
  GetInst("UGCCommon"):StandReportEventUGCMain("MAIN_EDITING_TOGGLE_BLOCK", "Resourcelibrary", "click")
  self.widgets.leftFrame:setVisible(false)
  self.widgets.rightFrame:setVisible(false)
  self.widgets.editItem:setVisible(false)
  self.widgets.buttonReset:setVisible(false)
  self.widgets.buttonSure:setVisible(false)
  SceneEditorShowCenterTip(GetS(6316), false, nil, false)
end

function ToolModeBrushSelectNode:OnSideBarCallback(blockId)
  if blockId and 0 < blockId then
    self:AddSelectBlock(blockId)
    self:SetSelectBlock()
  end
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.flybtn_changed_type, SceneEditorUIDef.FLYBTN_POS_TYPE.TOOLMODE)
  self.widgets.leftFrame:setVisible(true)
  self.widgets.rightFrame:setVisible(true)
  self.widgets.editItem:setVisible(true)
  self.widgets.buttonReset:setVisible(self.buttonResetVisible)
  self.widgets.buttonSure:setVisible(self.buttonResetVisible)
  SceneEditorHideCenterTip()
end

function ToolModeBrushSelectNode:AddSelectBlock(blockId)
  local bExist = false
  for index, value in ipairs(self.saveData.blockIds) do
    if blockId == value then
      self.saveData.selectBlockIndex = index
      bExist = true
    end
  end
  if not bExist then
    self.saveData.selectBlockIndex = 1
    if #self.saveData.blockIds < self.MAX_BLOCK_NUM then
      table.insert(self.saveData.blockIds, 1, blockId)
    else
      self.saveData.blockIds[5] = self.saveData.blockIds[4]
      self.saveData.blockIds[4] = self.saveData.blockIds[3]
      self.saveData.blockIds[3] = self.saveData.blockIds[2]
      self.saveData.blockIds[2] = self.saveData.blockIds[1]
      self.saveData.blockIds[1] = blockId
    end
  end
  self:ShowBlockList()
end

function ToolModeBrushSelectNode:ShowBlockList()
  if self.widgets.blockList then
    self.widgets.blockList:removeChildren()
    for index, value in ipairs(self.saveData.blockIds) do
      local item = self.widgets.blockList:addItemFromPool()
      if item then
        local icon = item:getChild("icon")
        if icon then
          MiniuiSetItemIcon(value, icon)
        end
        local def = ModEditorMgr:getBlockItemDefById(value) or ModEditorMgr:getItemDefById(value) or ItemDefCsv:get(value)
        local title = item:getChild("title")
        if def and title then
          title:setVisible(true)
          title:setText(def.Name)
        end
      end
    end
    self.widgets.blockList:setSelectedIndex(self.saveData.selectBlockIndex - 1)
  end
end

function ToolModeBrushSelectNode:OnBlockListItemClick()
  local index = self.widgets.blockList:getSelectedIndex() + 1
  self.saveData.selectBlockIndex = index
  self:SetSelectBlock()
end

function ToolModeBrushSelectNode:SetSelectBlock()
  self:RefreshEditItem()
  local id = self.saveData.blockIds[self.saveData.selectBlockIndex]
  if id then
    GetInst("UGCToolInterface"):SetEditParam("extraParam", "fillerId", id)
    GetInst("UGCToolInterface"):TryRefreshEditParam()
  end
end

function ToolModeBrushSelectNode:GetSelectBlock()
  if self.saveData and self.saveData.blockIds and self.saveData.selectBlockIndex then
    return self.saveData.blockIds[self.saveData.selectBlockIndex]
  end
  return nil
end

function ToolModeBrushSelectNode:OnRevoke()
  GetInst("SceneEditorCmdManager"):Back()
end

function ToolModeBrushSelectNode:OnRecovery()
  GetInst("SceneEditorCmdManager"):Forward()
end

function ToolModeBrushSelectNode:OnReset()
  MapEditBrushMgr:ClearShapePreview()
end

function ToolModeBrushSelectNode:SetResetBtnVisible(bShow)
  if self.widgets.buttonReset then
    self.widgets.buttonReset:setVisible(bShow)
    self.widgets.buttonSure:setVisible(bShow)
    self.buttonResetVisible = bShow
  end
  if bShow then
    if self.curShapeType == 4 or self.curShapeType == 5 or self.curShapeType == 6 or self.curShapeType == 7 then
      SceneEditorShowCenterTip(GetS(300324), false, nil, true)
    end
  else
    self:RefreshLeftBtnSwitch()
  end
end

function ToolModeBrushSelectNode:SetResetBtnEnable(bEnable)
  self.widgets.buttonReset:setTouchable(bEnable)
  self.widgets.buttonSure:setTouchable(bEnable)
  self.widgets.buttonReset:setAlpha(bEnable and 1 or 0.5)
  self.widgets.buttonSure:setAlpha(bEnable and 1 or 0.5)
end

function ToolModeBrushSelectNode:Lock()
  self.bLock = true
end

function ToolModeBrushSelectNode:UnLock()
  self.bLock = false
end

function ToolModeBrushSelectNode:ESC_KeyDown()
  return false
end

function ToolModeBrushSelectNode:OnMapEditMessage()
end

function ToolModeBrushSelectNode:OnMapEditParam(editParam)
  if not editParam or editParam.editMode == MAP_EDIT_MODE_AREA then
  end
end

function ToolModeBrushSelectNode:OnKeyDown(keyCode, ctrlIsDown, isDown)
  if InputKeyCode.SDLK_1 == keyCode and isDown then
    self.widgets.rightList:setSelectedIndex(0)
    self:OnRightListItemClick(1)
  elseif InputKeyCode.SDLK_2 == keyCode and isDown then
    self.widgets.rightList:setSelectedIndex(1)
    self:OnRightListItemClick(2)
  elseif InputKeyCode.SDLK_3 == keyCode and isDown then
    self.widgets.rightList:setSelectedIndex(2)
    self:OnRightListItemClick(3)
  elseif InputKeyCode.SDLK_DELETE == keyCode and isDown then
    self.widgets.rightList:setSelectedIndex(2)
    self:OnRightListItemClick(3)
  elseif InputKeyCode.SDLK_ESCAPE == keyCode and isDown then
    if self:CanCallEscape() then
      threadpool:work(function()
        threadpool:wait(0.1)
        self:OnReset()
      end)
    end
  elseif InputKeyCode.SDLK_b == keyCode and isDown then
    self:OnEditItemDown()
  end
end

function ToolModeBrushSelectNode:CanCallEscape()
  local bshow = self.widgets.buttonReset:isVisible()
  return self.widgets.buttonReset:isVisible()
end

function ToolModeBrushSelectNode:OnSure()
  if MapEditBrushMgr and MapEditBrushMgr.PlaceShapeBlock then
    MapEditBrushMgr:PlaceShapeBlock()
  end
end

function ToolModeBrushSelectNode:InitSelectBlock()
  local itemid = CurMainPlayer:getCurToolID()
  if itemid and SceneEditorIsBlockID(itemid) then
    self:AddSelectBlock(itemid)
    self:SetSelectBlock()
  end
end
