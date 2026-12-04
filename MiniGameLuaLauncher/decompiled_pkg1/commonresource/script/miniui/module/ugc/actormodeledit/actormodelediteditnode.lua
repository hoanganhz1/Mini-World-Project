local ActorModelEditEditNode = ClassEx("ActorModelEditEditNode")

function ActorModelEditEditNode:Create(param)
  return ClassList.ActorModelEditEditNode.new(param)
end

function ActorModelEditEditNode:Init(param)
  self.root = param.root
  self.parent = param.parent
  if self.parent then
    self.model = self.parent.model
  end
end

function ActorModelEditEditNode:Start()
  self.t_motionData = {
    {
      name = GetS(12515),
      id = 100100
    },
    {
      name = GetS(12516),
      id = 100101
    },
    {
      name = GetS(12517),
      id = 100102
    },
    {
      name = GetS(12518),
      id = 100103
    },
    {
      name = GetS(12519),
      id = 100104
    },
    {
      name = GetS(12520),
      id = 100105
    },
    {
      name = GetS(12521),
      id = 100106
    },
    {
      name = GetS(12522),
      id = 100107
    }
  }
  self:LinkUI()
end

function ActorModelEditEditNode:OnShow()
  self:ShowUI()
  local actorBody = CustomModelMgr:getOrCreateCurEditActorBody(DEFAUT_MODEL)
  if actorBody then
    self.modelView:attachActorBody(actorBody)
    actorBody:setScale(0.7)
    actorBody:stopAnimBySeqId(100100)
    self.modelView:setCameraAngle(0, 0, 0)
    self.modelView:setCameraPosition(0, 100, -500)
  end
  self.modelView:setActorPosition(0, 30, 0)
  self:RegisterEvents()
  self:Refresh()
  self.widgets.partMotionList:setSelectedIndex(0)
  self:OnPartMotionListItemClicked()
end

function ActorModelEditEditNode:LinkUI()
  self.widgets = {}
  self.widgets.rotateView = self.root:getChildByPath("rotateView")
  self.widgets.modelViewPanel = self.root:getChildByPath("modelView")
  self.widgets.viewBtn = self.root:getChildByPath("viewBtn")
  self.widgets.amplifyBtn = self.root:getChildByPath("amplifyBtn")
  self.widgets.subModelDisplayBtn = self.root:getChildByPath("subModelDisplayBtn")
  self.widgets.reduceBtn = self.root:getChildByPath("reduceBtn")
  self.widgets.partFrame = self.root:getChildByPath("partFrame")
  self.widgets.motionFrame = self.root:getChildByPath("motionFrame")
  self.widgets.operateFrame = self.root:getChildByPath("operateFrame")
  self.widgets.symmetryBtn = self.widgets.operateFrame:getChildByPath("symmetryBtn")
  self.widgets.partMotionList = self.root:getChildByPath("partMotionList")
  self.widgets.operateList = self.root:getChildByPath("operateList")
  self.widgets.makeBtn = self.root:getChildByPath("makeBtn")
  self.widgets.closeBtn = self.root:getChildByPath("closeBtn")
  self.widgets.createFrame = self.root:getChildByPath("createFrame")
  self.widgets.nameEdit = self.widgets.createFrame:getChildByPath("nameEdit")
  self.widgets.createFrameCloseBtn = self.widgets.createFrame:getChildByPath("closeBtn")
  self.widgets.createFrameConfirmBtn = self.widgets.createFrame:getChildByPath("confirmBtn")
  self.widgets.avatarList = self.widgets.partFrame:getChildByPath("avatarBox")
  self.widgets.boneList = self.widgets.partFrame:getChildByPath("boneBox")
  self.widgets.delBtn = self.widgets.partFrame:getChildByPath("delBtn")
  self.widgets.refreshBtn = self.widgets.partFrame:getChildByPath("refreshBtn")
  self.widgets.avatarNum = self.widgets.partFrame:getChildByPath("avatarNum")
  self.widgets.motionList = self.widgets.motionFrame:getChildByPath("motionBox")
  self.widgets.opXFrame = self.widgets.operateFrame:getChild("sliderFrameX")
  self.widgets.opYFrame = self.widgets.operateFrame:getChild("sliderFrameY")
  self.widgets.opZFrame = self.widgets.operateFrame:getChild("sliderFrameZ")
  self.widgets.opXBar = self.widgets.opXFrame:getChild("bar")
  self.widgets.opYBar = self.widgets.opYFrame:getChild("bar")
  self.widgets.opZBar = self.widgets.opZFrame:getChild("bar")
  self.widgets.opXLeftBtn = self.widgets.opXFrame:getChild("leftBtn")
  self.widgets.opYLeftBtn = self.widgets.opYFrame:getChild("leftBtn")
  self.widgets.opZLeftBtn = self.widgets.opZFrame:getChild("leftBtn")
  self.widgets.opXRightBtn = self.widgets.opXFrame:getChild("rightBtn")
  self.widgets.opYRightBtn = self.widgets.opYFrame:getChild("rightBtn")
  self.widgets.opZRightBtn = self.widgets.opZFrame:getChild("rightBtn")
  self.modelView = self.widgets.modelViewPanel:getOrInitModelView()
  self.modelView:setBackground("entity/custommodel/floor.omod")
  self.operateFrameController = self.widgets.operateFrame:getController("cPanel")
  self.widgets.partMotionList:getChildAt(0):setTitle(GetS(12502))
  self.widgets.partMotionList:getChildAt(1):setTitle(GetS(10541))
  local slider3 = self.widgets.opXFrame
  local slider2 = self.widgets.opYFrame
  local slider1 = self.widgets.opZFrame
  slider1:getChild("name"):setColor({
    r = 35,
    g = 177,
    b = 77
  })
  slider2:getChild("name"):setColor({
    r = 54,
    g = 103,
    b = 193
  })
  slider3:getChild("name"):setColor({
    r = 237,
    g = 27,
    b = 36
  })
  self:InitMotionList()
end

function ActorModelEditEditNode:InitMotionList()
  for index = 1, self.widgets.motionList:getNumItems() do
    local item = self.widgets.motionList:getChildAt(index - 1)
    if item and self.t_motionData[index] then
      item:setTitle(self.t_motionData[index].name)
      item:getChild("id"):setText(self.t_motionData[index].id)
      item:setCustomData(self.t_motionData[index].id)
    end
  end
end

function ActorModelEditEditNode:Refresh()
  self.widgets.operateFrame:setVisible(false)
  self.widgets.operateList:setVisible(false)
  self.widgets.partFrame:setVisible(false)
  self.widgets.motionFrame:setVisible(false)
  self.operateFrameController:setSelectedIndex(0)
  self.widgets.delBtn:setTouchable(false)
  self.widgets.delBtn:setGrayed(true)
  self.widgets.refreshBtn:setTouchable(false)
  self.widgets.refreshBtn:setGrayed(true)
  self.widgets.viewBtn:setIcon("ui://common/common_icon0/ico_model_free")
  if self.model.data.t_actorModelData then
    self.widgets.boneList:setNumItems(#self.model.data.t_actorModelData)
  end
  if self.model.data.subModelSkinDisplay then
    self.widgets.subModelDisplayBtn:setIcon("ui://common/ico_model_xianshi")
  else
    self.widgets.subModelDisplayBtn:setIcon("ui://common/ico_model_yincang")
  end
  self.widgets.symmetryBtn:setVisible(false)
  if self.model.data.curEditModelType == QUADRUPED_MODEL then
    local modelView = self.modelView
    local angleX = -45
    modelView:setCameraAngle(angleX, 0, 0)
    local r = self.model.data.VIEW_RADIUS
    local tmpR = math.cos(math.rad(0)) * r
    local z = math.cos(math.rad(angleX)) * tmpR
    local x = math.sin(math.rad(angleX)) * tmpR
    modelView:setCameraPosition(-x, 100, -z)
  end
end

function ActorModelEditEditNode:Reset()
  self.root:setVisible(false)
  self:UnRegisterEvents()
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    self.modelView:detachActorBody(actorBody)
  end
  if CurMainPlayer and self.model.data.curCloseType == self.model.data.CloseTypeENUM.NORMAL_CLOSE then
    CurMainPlayer:closeEditActorModel(-1)
  end
  self.widgets.createFrame:setVisible(false)
end

function ActorModelEditEditNode:onRemove()
end

function ActorModelEditEditNode:GetEvents()
  local events = {}
  return events
end

function ActorModelEditEditNode:RegisterEvents()
  self.evKeyCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.closeBtn, UIEventType_Click, function(obj, context)
    if self.OnCloseBtnClicked then
      self:OnCloseBtnClicked()
    end
  end)
  self.evKeySymmetryBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.symmetryBtn, UIEventType_Click, function(obj, context)
    if self.OnSymmetryBtnClicked then
      self:OnSymmetryBtnClicked()
    end
  end)
  self.evKeyOperateListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.operateList, UIEventType_ClickItem, function(obj, context)
    if self.OnOperateListItemClicked then
      self:OnOperateListItemClicked()
    end
  end)
  self.evKeyOpXBarChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opXBar, UIEventType_Changed, function(obj, context)
    if self.OnOpXBarChanged then
      self:OnOpXBarChanged()
    end
  end)
  self.evKeyOpYBarChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opYBar, UIEventType_Changed, function(obj, context)
    if self.OnOpYBarChanged then
      self:OnOpYBarChanged()
    end
  end)
  self.evKeyOpZBarChanged = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opZBar, UIEventType_Changed, function(obj, context)
    if self.OnOpZBarChanged then
      self:OnOpZBarChanged()
    end
  end)
  self.evKeyOpXLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opXLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpXLeftBtnClicked then
      self:OnOpXLeftBtnClicked()
    end
  end)
  self.evKeyOpYLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opYLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpYLeftBtnClicked then
      self:OnOpYLeftBtnClicked()
    end
  end)
  self.evKeyOpZLeftBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opZLeftBtn, UIEventType_Click, function(obj, context)
    if self.OnOpZLeftBtnClicked then
      self:OnOpZLeftBtnClicked()
    end
  end)
  self.evKeyOpXRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opXRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpXRightBtnClicked then
      self:OnOpXRightBtnClicked()
    end
  end)
  self.evKeyOpYRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opYRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpYRightBtnClicked then
      self:OnOpYRightBtnClicked()
    end
  end)
  self.evKeyOpZRightBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.opZRightBtn, UIEventType_Click, function(obj, context)
    if self.OnOpZRightBtnClicked then
      self:OnOpZRightBtnClicked()
    end
  end)
  self.evKeyBoneListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.boneList, UIEventType_ClickItem, function(obj, context)
    if self.OnBoneListItemClicked then
      self:OnBoneListItemClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.boneList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnBoneListItemRenderer then
      self:OnBoneListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyAvatarListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.avatarList, UIEventType_ClickItem, function(obj, context)
    if self.OnAvatarListItemClicked then
      self:OnAvatarListItemClicked()
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.widgets.avatarList, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnAvatarListItemRenderer then
      self:OnAvatarListItemRenderer(comp, idx, obj)
    end
  end)
  self.evKeyPartMotionListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.partMotionList, UIEventType_ClickItem, function(obj, context)
    if self.OnPartMotionListItemClicked then
      self:OnPartMotionListItemClicked()
    end
  end)
  self.evKeyMotionListItemClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.motionList, UIEventType_ClickItem, function(obj, context)
    if self.OnMotionListItemClicked then
      self:OnMotionListItemClicked()
    end
  end)
  self.evKeyModelViewTouchBegin = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelViewPanel, UIEventType_TouchBegin, function(obj, context)
    if self.OnModelViewTouchBegin then
      self:OnModelViewTouchBegin(context)
    end
  end)
  self.evKeyModelViewTouchMove = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelViewPanel, UIEventType_TouchMove, function(obj, context)
    if self.OnModelViewTouchMove then
      self:OnModelViewTouchMove(context)
    end
  end)
  self.evKeyModelViewTouchEnd = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.modelViewPanel, UIEventType_TouchEnd, function(obj, context)
    if self.OnModelViewTouchEnd then
      self:OnModelViewTouchEnd(context)
    end
  end)
  self.evKeyDelBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.delBtn, UIEventType_Click, function(obj, context)
    if self.OnDelBtnClicked then
      self:OnDelBtnClicked()
    end
  end)
  self.evKeyRefreshBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.refreshBtn, UIEventType_Click, function(obj, context)
    if self.OnRefreshBtnClicked then
      self:OnRefreshBtnClicked()
    end
  end)
  self.evKeyViewBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.viewBtn, UIEventType_Click, function(obj, context)
    if self.OnViewBtnClicked then
      self:OnViewBtnClicked()
    end
  end)
  self.evKeyAmplifyBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.amplifyBtn, UIEventType_Click, function(obj, context)
    if self.OnAmplifyBtnClicked then
      self:OnAmplifyBtnClicked()
    end
  end)
  self.evKeyReduceBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.reduceBtn, UIEventType_Click, function(obj, context)
    if self.OnReduceBtnClicked then
      self:OnReduceBtnClicked()
    end
  end)
  self.evKeyDisPlayBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.subModelDisplayBtn, UIEventType_Click, function(obj, context)
    if self.OnDisplayBtnClicked then
      self:OnDisplayBtnClicked()
    end
  end)
  self.evKeyMakeBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.makeBtn, UIEventType_Click, function(obj, context)
    if self.OnMakeBtnClicked then
      self:OnMakeBtnClicked()
    end
  end)
  self.evKeyNameEditClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.nameEdit, UIEventType_LostFocus, function(obj, context)
    if self.OnNameEditTextConfirm then
      self:OnNameEditTextConfirm()
    end
  end)
  self.evKeyCreateFrameCloseBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.createFrameCloseBtn, UIEventType_Click, function(obj, context)
    if self.OnCreateFrameCloseBtnClicked then
      self:OnCreateFrameCloseBtnClicked()
    end
  end)
  self.evKeyCreateFrameConfirmBtnClicked = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.createFrameConfirmBtn, UIEventType_Click, function(obj, context)
    if self.OnCreateFrameConfirmBtnClicked then
      self:OnCreateFrameConfirmBtnClicked()
    end
  end)
end

function ActorModelEditEditNode:UnRegisterEvents()
  if self.evKeyCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.closeBtn, self.evKeyCloseBtnClicked)
    self.evKeyCloseBtnClicked = nil
  end
  if self.evKeySymmetryBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.symmetryBtn, self.evKeySymmetryBtnClicked)
    self.evKeySymmetryBtnClicked = nil
  end
  if self.evKeyOperateListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.operateList, self.evKeyOperateListItemClicked)
    self.evKeyOperateListItemClicked = nil
  end
  if self.evKeyOpXBarChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opXBar, self.evKeyOpXBarChanged)
    self.evKeyOpXBarChanged = nil
  end
  if self.evKeyOpYBarChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opYBar, self.evKeyOpYBarChanged)
    self.evKeyOpYBarChanged = nil
  end
  if self.evKeyOpZBarChanged then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opZBar, self.evKeyOpZBarChanged)
    self.evKeyOpZBarChanged = nil
  end
  if self.evKeyOpXLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opXLeftBtn, self.evKeyOpXLeftBtnClicked)
    self.evKeyOpXLeftBtnClicked = nil
  end
  if self.evKeyOpYLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opYLeftBtn, self.evKeyOpYLeftBtnClicked)
    self.evKeyOpYLeftBtnClicked = nil
  end
  if self.evKeyOpZLeftBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opZLeftBtn, self.evKeyOpZLeftBtnClicked)
    self.evKeyOpZLeftBtnClicked = nil
  end
  if self.evKeyOpXRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opXRightBtn, self.evKeyOpXRightBtnClicked)
    self.evKeyOpXRightBtnClicked = nil
  end
  if self.evKeyOpYRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opYRightBtn, self.evKeyOpYRightBtnClicked)
    self.evKeyOpYRightBtnClicked = nil
  end
  if self.evKeyOpZRightBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.opZRightBtn, self.evKeyOpZRightBtnClicked)
    self.evKeyOpZRightBtnClicked = nil
  end
  if self.evKeyBoneListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.boneList, self.evKeyBoneListItemClicked)
    self.evKeyBoneListItemClicked = nil
  end
  if self.evKeyAvatarListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.avatarList, self.evKeyAvatarListItemClicked)
    self.evKeyAvatarListItemClicked = nil
  end
  if self.evKeyPartMotionListItemClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.partMotionList, self.evKeyPartMotionListItemClicked)
    self.evKeyPartMotionListItemClicked = nil
  end
  if self.evKeyModelViewTouchBegin then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelViewPanel, self.evKeyModelViewTouchBegin)
    self.evKeyModelViewTouchBegin = nil
  end
  if self.evKeyModelViewTouchMove then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelViewPanel, self.evKeyModelViewTouchMove)
    self.evKeyModelViewTouchMove = nil
  end
  if self.evKeyModelViewTouchEnd then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.modelViewPanel, self.evKeyModelViewTouchEnd)
    self.evKeyModelViewTouchEnd = nil
  end
  if self.evKeyDelBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.delBtn, self.evKeyDelBtnClicked)
    self.evKeyDelBtnClicked = nil
  end
  if self.evKeyRefreshBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.refreshBtn, self.evKeyRefreshBtnClicked)
    self.evKeyRefreshBtnClicked = nil
  end
  if self.evKeyViewBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.viewBtn, self.evKeyViewBtnClicked)
    self.evKeyViewBtnClicked = nil
  end
  if self.evKeyAmplifyBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.amplifyBtn, self.evKeyAmplifyBtnClicked)
    self.evKeyAmplifyBtnClicked = nil
  end
  if self.evKeyReduceBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.reduceBtn, self.evKeyReduceBtnClicked)
    self.evKeyReduceBtnClicked = nil
  end
  if self.evKeyDisPlayBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.subModelDisplayBtn, self.evKeyDisPlayBtnClicked)
    self.evKeyDisPlayBtnClicked = nil
  end
  if self.evKeyMakeBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.makeBtn, self.evKeyMakeBtnClicked)
    self.evKeyMakeBtnClicked = nil
  end
  if self.evKeyNameEditClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.nameEdit, self.evKeyNameEditClicked)
    self.evKeyNameEditClicked = nil
  end
  if self.evKeyCreateFrameCloseBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.createFrameCloseBtn, self.evKeyCreateFrameCloseBtnClicked)
    self.evKeyCreateFrameCloseBtnClicked = nil
  end
  if self.evKeyCreateFrameConfirmBtnClicked then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.createFrameConfirmBtn, self.evKeyCreateFrameConfirmBtnClicked)
    self.evKeyCreateFrameConfirmBtnClicked = nil
  end
end

function ActorModelEditEditNode:ShowUI()
  self.root:setVisible(true)
end

function ActorModelEditEditNode:OnCloseBtnClicked()
  if CurMainPlayer then
    self.modelView:detachActorBody()
    CurMainPlayer:closeEditActorModel(0)
    self.model.data.curCloseType = self.model.data.CloseTypeENUM.EDIE_CLOSE
  end
  if self.parent then
    self.parent:OnCloseBtnClicked()
  end
  self:Reset()
end

function ActorModelEditEditNode:OnSymmetryBtnClicked()
  if self.model.data.symmetryOperate then
    self.model.data.symmetryOperate = false
  else
    self.model.data.symmetryOperate = true
  end
end

local opNameList = {
  "PosBtn",
  "RotateBtn",
  "ScaleBtn"
}

function ActorModelEditEditNode:OnOperateListItemClicked()
  local index = self.widgets.operateList:getSelectedIndex()
  self:UpdateActorEditOperateFrame(opNameList[index + 1])
end

function ActorModelEditEditNode:OnOpXBarChanged()
  local value = self.widgets.opXBar:getValue()
  local valFont = self.widgets.opXFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 1, data)
  self:UpdateActorEditModelByOperate(value, 1)
  if data and self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 1)
  end
end

function ActorModelEditEditNode:OnOpYBarChanged()
  local value = self.widgets.opYBar:getValue()
  local valFont = self.widgets.opYFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 2, data)
  self:UpdateActorEditModelByOperate(value, 2)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 2)
  end
end

function ActorModelEditEditNode:OnOpZBarChanged()
  local value = self.widgets.opZBar:getValue()
  local valFont = self.widgets.opZFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 3, data)
  self:UpdateActorEditModelByOperate(value, 3)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 3)
  end
end

function ActorModelEditEditNode:OnOpXLeftBtnClicked()
  local valueStep = 1
  local value = math.max(self.widgets.opXBar:getMin(), self.widgets.opXBar:getValue() - valueStep)
  local valFont = self.widgets.opXFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 1, data)
  self:UpdateActorEditModelByOperate(value, 1)
  self.widgets.opXBar:setValue(value)
  if data and self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 1)
  end
end

function ActorModelEditEditNode:OnOpYLeftBtnClicked()
  local valueStep = 1
  local value = math.max(self.widgets.opYBar:getMin(), self.widgets.opYBar:getValue() - valueStep)
  local valFont = self.widgets.opYFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 2, data)
  self:UpdateActorEditModelByOperate(value, 2)
  self.widgets.opYBar:setValue(value)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 2)
  end
end

function ActorModelEditEditNode:OnOpZLeftBtnClicked()
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueStep = isScale and 0.1 or 1
  local value = math.max(self.widgets.opZBar:getMin(), self.widgets.opZBar:getValue() - valueStep)
  local valFont = self.widgets.opZFrame:getChild("val")
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 3, data)
  self:UpdateActorEditModelByOperate(value, 3)
  self.widgets.opZBar:setValue(value)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 3)
  end
end

function ActorModelEditEditNode:OnOpXRightBtnClicked()
  local valueStep = 1
  local value = math.min(self.widgets.opXBar:getMax(), self.widgets.opXBar:getValue() + valueStep)
  local valFont = self.widgets.opXFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 1, data)
  self:UpdateActorEditModelByOperate(value, 1)
  self.widgets.opXBar:setValue(value)
  if data and self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 1)
  end
end

function ActorModelEditEditNode:OnOpYRightBtnClicked()
  local valueStep = 1
  local value = math.min(self.widgets.opYBar:getMax(), self.widgets.opYBar:getValue() + valueStep)
  local valFont = self.widgets.opYFrame:getChild("val")
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 2, data)
  self:UpdateActorEditModelByOperate(value, 2)
  self.widgets.opYBar:setValue(value)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 2)
  end
end

function ActorModelEditEditNode:OnOpZRightBtnClicked()
  local isScale = self.model.data.curOperateBtnName == "ScaleBtn"
  local valueStep = isScale and 0.1 or 1
  local value = math.min(self.widgets.opZBar:getMax(), self.widgets.opZBar:getValue() + valueStep)
  local valFont = self.widgets.opZFrame:getChild("val")
  local valueText = self:GetBarTextStr(value, isScale)
  valFont:setText(valueText)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local addVal = self:GetAddVal(value, 3, data)
  self:UpdateActorEditModelByOperate(value, 3)
  self.widgets.opZBar:setValue(value)
  if self.model.data.symmetryOperate then
    self:UpdateBySymmetryOperate(addVal, 3)
  end
end

function ActorModelEditEditNode:GetBarTextStr(value, isScale)
  if value == -0 then
    value = -0
  end
  local valueText = string.format("%d", value)
  if isScale then
    valueText = string.format("%.1f", value)
  end
  return valueText
end

function ActorModelEditEditNode:OnBoneListItemClicked()
  local selectedIdx = self.widgets.boneList:getSelectedIndex()
  if self.model.data.curSelectAvatarIdx > 0 then
    self:OnAvatarClick(self.model.data.curSelectAvatarIdx, true)
  end
  self:UpdateActorEditPartFrame(selectedIdx + 1)
  self.widgets.avatarList:setSelectedIndex(0)
  self:OnAvatarClick(1, true)
end

function ActorModelEditEditNode:OnBoneListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not item then
    return
  end
  local modelData = self.model.data.t_actorModelData[idx + 1]
  if modelData then
    item:setTitle(modelData.nameStr)
  end
end

function ActorModelEditEditNode:OnAvatarListItemClicked()
  local selectedIdx = self.widgets.avatarList:getSelectedIndex()
  self:OnAvatarClick(selectedIdx + 1)
end

function ActorModelEditEditNode:OnAvatarListItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  local icon = item:getChild("icon")
  if not item or not icon then
    return
  end
  local num = #self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data
  if idx < num then
    MiniuiSetModelIcon(icon, self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[idx + 1].modelfilename, -1)
  elseif idx == num and idx < self.model.data.avatarBindBoneMax then
    icon:setURL("ui://ugc_actorModelEdit/icon_add_upload")
  end
end

function ActorModelEditEditNode:OnPartMotionListItemClicked()
  local selectedIdx = self.widgets.partMotionList:getSelectedIndex()
  local tmpIdx = self.model.data.curSelectMotionIdx
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody and 0 < tmpIdx and self.t_motionData[tmpIdx] then
    local oldId = self.t_motionData[tmpIdx].id
    actorBody:stopAnimBySeqId(oldId)
  end
  if 0 < self.model.data.curSelectAvatarIdx then
    self:OnAvatarClick(self.model.data.curSelectAvatarIdx, true)
    self.widgets.avatarList:setSelectedIndex(-1)
    self.model.data.curSelectAvatarIdx = 0
  end
  if selectedIdx == 0 then
    self.widgets.motionFrame:setVisible(false)
    if self.widgets.partFrame:isVisible() then
      self.widgets.partFrame:setVisible(false)
      if self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
        local effectName = string.lower(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
        self.modelView:stopEffect(effectName, 0)
        CustomModelMgr:setCurEditActorOverlayColor(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, false)
      end
      local avatarModel = CustomModelMgr:getCustomAvatarModelData(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, self.model.data.curSelectAvatarIdx - 1)
      if avatarModel then
        avatarModel:setOverlayColor(false)
        self.modelView:unbindCoordInteract()
      end
      self.widgets.partMotionList:setSelectedIndex(-1)
    else
      self.widgets.partFrame:setVisible(true)
      if 0 >= self.model.data.curSelectBoneIdx then
        self:UpdateActorEditPartFrame(1)
      end
      if self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
        local effectName = string.lower(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
        self.modelView:playEffect(effectName, 0)
        CustomModelMgr:setCurEditActorOverlayColor(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, true)
      end
    end
  else
    if self.widgets.partFrame:isVisible() then
      if self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
        local effectName = string.lower(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
        self.modelView:stopEffect(effectName, 0)
        CustomModelMgr:setCurEditActorOverlayColor(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, false)
      end
      if 0 < self.model.data.curSelectAvatarIdx then
        self.model.data.curSelectAvatarId = 0
      end
      self.widgets.partFrame:setVisible(false)
    end
    if self.widgets.motionFrame:isVisible() then
      self.widgets.motionFrame:setVisible(false)
      self.widgets.partMotionList:setSelectedIndex(-1)
    else
      self.widgets.motionFrame:setVisible(true)
      self:UpdateActorEditMotionFrame(0)
    end
  end
end

function ActorModelEditEditNode:OnMotionListItemClicked()
  local tmpIdx = self.model.data.curSelectMotionIdx
  self.model.data.curSelectMotionIdx = self.widgets.motionList:getSelectedIndex() + 1
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    if 0 < tmpIdx and self.t_motionData[tmpIdx] then
      local oldId = self.t_motionData[tmpIdx].id
      actorBody:stopAnimBySeqId(oldId)
    end
    if self.model.data.curSelectMotionIdx > 0 and self.t_motionData[self.model.data.curSelectMotionIdx] then
      local motionId = self.t_motionData[self.model.data.curSelectMotionIdx].id
      actorBody:playAnimBySeqId(motionId)
    end
  end
end

function ActorModelEditEditNode:OnModelViewTouchBegin(context)
  if self.model.data.curViewType ~= self.model.data.ViewTypeENUM.FREE_VIEW then
    self.model.data.curViewType = self.model.data.ViewTypeENUM.FREE_VIEW
    self.widgets.viewBtn:setIcon("ui://common/common_icon0/ico_model_free")
    ShowGameTips(GetS(12527))
  end
  local startPos = context:getInput():getPosition()
  self.touchStartX = startPos.x
  self.touchStartY = startPos.y
  local viewUI = self.modelView
  self.model.data.curYawAngle = viewUI:getCameraYaw()
  self.model.data.curPitchAngle = viewUI:getCameraPitch()
  self.model.data.curCamera = viewUI:getCameraPosition()
  self.model.data.cuRotateDir = ""
  self.OnModelViewCoordTouched = false
  if self.model.data.curSelectAvatarIdx > 0 then
    local isLeftClick = context:getInput():getButton() == 0
    self.OnModelViewCoordTouched = self.modelView:OnCoordTouchBegin(startPos, isLeftClick)
  end
  context:captureTouch()
end

function ActorModelEditEditNode:OnModelViewTouchMove(context)
  local movePos = context:getInput():getPosition()
  local deltaX = movePos.x - self.touchStartX
  local deltaY = movePos.y - self.touchStartY
  if not self.OnModelViewCoordTouched then
    if self.model.data.curViewType ~= self.model.data.ViewTypeENUM.FREE_VIEW then
      return
    end
    local isVertical = true
    if self.model.data.cuRotateDir == "" then
      if math.abs(deltaY) > math.abs(deltaX) then
        self.model.data.cuRotateDir = "vertical"
      elseif math.abs(deltaY) < math.abs(deltaX) then
        self.model.data.cuRotateDir = "horizontal"
      end
    end
    if self.model.data.cuRotateDir == "vertical" then
      local angleY = self.model.data.curPitchAngle + deltaY / 4
      self.modelView:setCameraAngle(self.model.data.curYawAngle, angleY, 0)
      local r = self.model.data.VIEW_RADIUS
      local y = math.sin(math.rad(angleY)) * r
      local curYawValue = self.modelView:getCameraYaw()
      local tmpR = math.cos(math.rad(angleY)) * r
      local z = math.cos(math.rad(curYawValue)) * tmpR
      local x = math.sin(math.rad(curYawValue)) * tmpR
      self.modelView:setCameraPosition(-x, y + 100, -z)
    elseif self.model.data.cuRotateDir == "horizontal" then
      local angleX = self.model.data.curYawAngle + deltaX / 4
      self.modelView:setCameraAngle(angleX, self.model.data.curPitchAngle, 0)
      local r = self.model.data.VIEW_RADIUS
      local curPitchAngle = self.modelView:getCameraPitch()
      local tmpR = math.cos(math.rad(curPitchAngle)) * r
      local z = math.cos(math.rad(angleX)) * tmpR
      local x = math.sin(math.rad(angleX)) * tmpR
      self.modelView:setCameraPosition(-x, self.model.data.curCamera.y, -z)
      local camPos = self.modelView:getCameraPosition()
      MiniLog("ActorModelEdit camPos: " .. camPos.x .. ", " .. camPos.y .. ", " .. camPos.z)
    end
  else
    local isLeftClick = context:getInput():getButton() == 0
    self.modelView:OnCoordTouchMove(movePos, isLeftClick)
    local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
    if self.model.data.curCoordType == 1 then
      local pos = {
        x = 0,
        y = 0,
        z = 0
      }
      pos = self.modelView:getCoordPosition()
      if self.model.data.symmetryOperate then
        local addVal = pos.x - data.x
        self:UpdateBySymmetryOperate(addVal, 2)
        addVal = pos.y - data.y
        self:UpdateBySymmetryOperate(addVal, 1)
        addVal = pos.z - data.z
        self:UpdateBySymmetryOperate(addVal, 3)
      end
      self:UpdateActorEditModelByOperate(pos, 0)
    elseif self.model.data.curCoordType == 2 then
      local rotate = {
        x = 0,
        y = 0,
        z = 0
      }
      rotate = self.modelView:getCoordRotationEuler()
      if self.model.data.symmetryOperate then
        local addVal = rotate.x - data.pitch
        self:UpdateBySymmetryOperate(addVal, 3)
        addVal = rotate.y - data.yaw
        self:UpdateBySymmetryOperate(addVal, 2)
        addVal = rotate.z - data.roll
        self:UpdateBySymmetryOperate(addVal, 1)
      end
      self:UpdateActorEditModelByOperate({
        pitch = rotate.x,
        yaw = rotate.y,
        roll = rotate.z
      }, 0)
    elseif self.model.data.curCoordType == 3 then
      local curTran = self.modelView:getCurTran()
      local scale = {
        x = 1,
        y = 1,
        z = 1
      }
      scale = self.modelView:getCoordScale()
      local addVal = 0
      if curTran == 6 then
        addVal = scale.x - data.scale
        self:UpdateActorEditModelByOperate(scale.x, 0)
      elseif curTran == 7 then
        addVal = scale.y - data.scale
        self:UpdateActorEditModelByOperate(scale.y, 0)
      elseif curTran == 8 then
        addVal = scale.z - data.scale
        self:UpdateActorEditModelByOperate(scale.z, 0)
      end
      if self.model.data.symmetryOperate then
        self:UpdateBySymmetryOperate(addVal, 3)
      end
    end
  end
end

function ActorModelEditEditNode:OnModelViewTouchEnd(context)
  local pos = context:getInput():getPosition()
  local isLeftClick = context:getInput():getButton() == 0
  if 0 < self.model.data.curSelectAvatarIdx then
    self.modelView:OnCoordTouchEnd(pos, isLeftClick)
  end
  self.modelView:setCoordCoordScale(self.model.data.coordModelScale, self.model.data.coordModelScale, self.model.data.coordModelScale)
end

function ActorModelEditEditNode:OnDelBtnClicked()
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    return
  end
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx] then
    return
  end
  local t = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx]
  if CustomModelMgr:delCustomAvatar(t.boneName, self.model.data.curSelectAvatarIdx - 1) then
    local selIdx = self.model.data.curSelectAvatarIdx
    self:OnAvatarClick(selIdx, true)
    table.remove(t.data, selIdx)
    self:UpdateActorEditPartFrame(self.model.data.curSelectBoneIdx, true)
    self.modelView:unbindCoordInteract()
  end
end

function ActorModelEditEditNode:OnRefreshBtnClicked()
  self:ShowSelectModel("refresh")
end

function ActorModelEditEditNode:OnViewBtnClicked()
  local t_uvName = {
    "ico_model_free",
    "ico_model_right",
    "ico_model_front",
    "ico_model_top"
  }
  local t_tips = {
    GetS(12527),
    GetS(12528),
    GetS(12529),
    GetS(12530)
  }
  local index = self.model.data.curViewType + 1 > #t_uvName and 1 or self.model.data.curViewType + 1
  self.widgets.viewBtn:setIcon("ui://common/common_icon0/" .. t_uvName[index])
  ShowGameTips(t_tips[index])
  self.model.data.curViewType = index
  local yaw, pitch
  if self.model.data.curViewType == self.model.data.ViewTypeENUM.FRONT_VIEW or self.model.data.curViewType == self.model.data.ViewTypeENUM.FREE_VIEW then
    yaw = 0
    pitch = 0
  elseif self.model.data.curViewType == self.model.data.ViewTypeENUM.END_VIEW then
    yaw = -90
    pitch = 0
  elseif self.model.data.curViewType == self.model.data.ViewTypeENUM.VERTICAL_VIEW then
    yaw = 0
    pitch = 90
  end
  self.modelView:setCameraAngle(yaw, pitch, 0)
  local r = self.model.data.VIEW_RADIUS
  local y = math.sin(math.rad(pitch)) * r
  local tmpR = math.cos(math.rad(pitch)) * r
  local z = math.cos(math.rad(yaw)) * tmpR
  local x = math.sin(math.rad(yaw)) * tmpR
  self.modelView:setCameraPosition(-x, y + 100, -z)
end

function ActorModelEditEditNode:OnAmplifyBtnClicked()
  self.model.data.curModelScale = self.model.data.curModelScale + 0.1
  if self.model.data.curModelScale > 2 then
    self.model.data.curModelScale = 2
  end
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    actorBody:setScale(self.model.data.curModelScale)
  end
end

function ActorModelEditEditNode:OnReduceBtnClicked()
  self.model.data.curModelScale = self.model.data.curModelScale - 0.1
  if self.model.data.curModelScale < 0.1 then
    self.model.data.curModelScale = 0.1
  end
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    actorBody:setScale(self.model.data.curModelScale)
  end
end

function ActorModelEditEditNode:OnDisplayBtnClicked()
  local getglobal = getglobal
  self.model.data.subModelSkinDisplay = not self.model.data.subModelSkinDisplay
  if self.model.data.subModelSkinDisplay then
    self.widgets.subModelDisplayBtn:setIcon("ui://common/ico_model_xianshi")
  else
    self.widgets.subModelDisplayBtn:setIcon("ui://common/ico_model_yincang")
  end
  CustomModelMgr:setCurEditActorSkinDisplay(self.model.data.subModelSkinDisplay)
end

function ActorModelEditEditNode:OnMakeBtnClicked()
  self.widgets.createFrame:setVisible(true)
  self.widgets.nameEdit:setText("")
end

function ActorModelEditEditNode:OnNameEditTextConfirm()
  local text = DefMgr:filterString(self.widgets.nameEdit:getText(), false)
  self.widgets.nameEdit:setText(text)
end

function ActorModelEditEditNode:OnCreateFrameCloseBtnClicked()
  self.widgets.createFrame:setVisible(false)
end

function ActorModelEditEditNode:OnCreateFrameConfirmBtnClicked()
  local name = self.widgets.nameEdit:getText()
  if CheckFilterString(name) then
    ShowGameTips(GetS(121), 3)
    return
  end
  if CustomModelMgr.isSecondaryCreationByEditActor and CustomModelMgr:isSecondaryCreationByEditActor() then
    MessageBox(5, GetS(16130), function(btn)
      if btn == "left" then
        if CurMainPlayer then
          self.modelView:detachActorBody()
          CurMainPlayer:closeEditActorModel(1, name)
          self.model.data.curCloseType = self.model.data.CloseTypeENUM.SAVE_CLOSE
        end
        self:Reset()
        if self.parent then
          self.parent:OnCloseBtnClicked()
        end
      elseif btn == "right" then
      end
    end)
  else
    if CurMainPlayer then
      self.modelView:detachActorBody()
      CurMainPlayer:closeEditActorModel(1, name)
      self.model.data.curCloseType = self.model.data.CloseTypeENUM.SAVE_CLOSE
    end
    self:Reset()
    if self.parent then
      self.parent:OnCloseBtnClicked()
    end
  end
  reLoadBackPackDevDef = true
  OnChangeResourceData()
end

function ActorModelEditEditNode:UpdateActorEditPartFrame(boneIdx, forceUpdate)
  if not forceUpdate and self.model.data.curSelectBoneIdx == boneIdx then
    return
  end
  if self.model.data.curSelectBoneIdx ~= 0 then
    CustomModelMgr:setCurEditActorOverlayColor(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, false)
  end
  local effectName
  if self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    effectName = string.lower(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
  end
  if effectName then
    self.modelView:stopEffect(effectName, 0)
  end
  self.model.data.curSelectBoneIdx = boneIdx
  CustomModelMgr:setCurEditActorOverlayColor(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, true)
  if self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    effectName = string.lower(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
  end
  if effectName then
    self.modelView:playEffect(effectName, 0)
  end
  self.widgets.boneList:setSelectedIndex(self.model.data.curSelectBoneIdx - 1)
  local num = #self.model.data.t_actorModelData[boneIdx].data
  if num < self.model.data.avatarBindBoneMax then
    self.widgets.avatarList:setNumItems(num + 1)
  else
    self.widgets.avatarList:setNumItems(num)
  end
  local text = GetS(12533)
  local sum = self.model:GetEditModelAvatarSum()
  if sum >= self.model.data.avatarBindSumMax then
    text = text .. ":" .. "#cfa1e1e" .. sum .. "#n/" .. self.model.data.avatarBindSumMax
  else
    text = text .. ":" .. "#c46c80a" .. sum .. "#n/" .. self.model.data.avatarBindSumMax
  end
  text = GenerateUBBStr(text)
  self.widgets.avatarNum:setText(text)
  local t_bone = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx]
  if t_bone and self.model.data.t_avatarRelevance[self.model.data.curEditModelType] and self.model.data.t_avatarRelevance[self.model.data.curEditModelType][t_bone.boneName] then
    self.widgets.symmetryBtn:setVisible(true)
  else
    self.widgets.symmetryBtn:setVisible(false)
  end
end

function ActorModelEditEditNode:UpdateActorEditMotionFrame(motionIdx)
  local tmpIdx = self.model.data.curSelectMotionIdx
  if self.model.data.curSelectMotionIdx ~= 0 then
    self.widgets.motionList:setSelectedIndex(-1)
  end
  self.model.data.curSelectMotionIdx = motionIdx
  local actorBody = CustomModelMgr:getActorBody()
  if actorBody then
    if 0 < tmpIdx and self.t_motionData[tmpIdx] then
      local oldId = self.t_motionData[tmpIdx].id
      actorBody:stopAnimBySeqId(oldId)
    end
    if 0 < motionIdx and self.t_motionData[motionIdx] then
      self.widgets.motionList:setSelectedIndex(motionIdx - 1)
      local motionId = self.t_motionData[motionIdx].id
      actorBody:playAnimBySeqId(motionId)
    end
  end
end

function ActorModelEditEditNode:UpdateActorEditOperateFrame(btnName, isforce)
  if not isforce and self.model.data.curOperateBtnName == btnName then
    return
  end
  local slider3 = self.widgets.opZFrame
  local slider2 = self.widgets.opYFrame
  local slider1 = self.widgets.opXFrame
  if string.find(btnName, "PosBtn") then
    self.operateFrameController:setSelectedIndex(0)
    self.widgets.operateList:setSelectedIndex(0)
    local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
    if data then
      slider3:getChild("name"):setText("Z")
      local bar = slider3:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-100)
      bar:setMax(100)
      bar:setMouseWheelVelocity(0.005)
      bar:setValue(data.z)
      local valStr = self:GetBarTextStr(math.floor(data.z), false)
      slider3:getChild("val"):setText(valStr)
      slider2:getChild("name"):setText("Y")
      local bar = slider2:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-100)
      bar:setMax(100)
      bar:setMouseWheelVelocity(0.005)
      bar:setValue(data.x)
      local valStr = self:GetBarTextStr(math.floor(data.x), false)
      slider2:getChild("val"):setText(valStr)
      slider1:getChild("name"):setText("X")
      local bar = slider1:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-100)
      bar:setMax(100)
      bar:setMouseWheelVelocity(0.005)
      bar:setValue(data.y)
      local valStr = self:GetBarTextStr(math.floor(data.y), false)
      slider1:getChild("val"):setText(valStr)
    end
    self.model.data.curCoordType = 1
    self.modelView:setCoordType(self.model.data.curCoordType)
  elseif string.find(btnName, "RotateBtn") then
    self.operateFrameController:setSelectedIndex(0)
    self.widgets.operateList:setSelectedIndex(1)
    local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
    if data then
      slider3:getChild("name"):setText("P")
      local bar = slider3:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-180)
      bar:setMax(180)
      bar:setMouseWheelVelocity(0.002777777777777778)
      bar:setValue(data.pitch)
      local valStr = self:GetBarTextStr(math.floor(data.pitch), false)
      slider3:getChild("val"):setText(valStr)
      slider2:getChild("name"):setText("Y")
      local bar = slider2:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-180)
      bar:setMax(180)
      bar:setMouseWheelVelocity(0.002777777777777778)
      bar:setValue(data.yaw)
      local valStr = self:GetBarTextStr(math.floor(data.yaw), false)
      slider2:getChild("val"):setText(valStr)
      slider1:getChild("name"):setText("R")
      local bar = slider1:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(true)
      bar:setMin(-180)
      bar:setMax(180)
      bar:setMouseWheelVelocity(0.002777777777777778)
      bar:setValue(data.roll)
      local valStr = self:GetBarTextStr(math.floor(data.roll), false)
      slider1:getChild("val"):setText(valStr)
    end
    self.model.data.curCoordType = 2
    self.modelView:setCoordType(self.model.data.curCoordType)
  elseif string.find(btnName, "ScaleBtn") then
    self.operateFrameController:setSelectedIndex(1)
    self.widgets.operateList:setSelectedIndex(2)
    local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
    if data then
      slider3:getChild("name"):setText("S")
      local bar = slider3:getChild("bar")
      bar:setUseNewCalpre(true)
      bar:setWholeNumbers(false)
      bar:setMin(0.1)
      bar:setMax(2)
      bar:setMouseWheelVelocity(0.05)
      bar:setValue(data.scale)
      local valStr = self:GetBarTextStr(math.floor(data.scale), true)
      slider3:getChild("val"):setText(valStr)
    end
    self.model.data.curCoordType = 3
    self.modelView:setCoordType(self.model.data.curCoordType)
  end
  self.model.data.curOperateBtnName = btnName
end

function ActorModelEditEditNode:UpdateBySymmetryOperate(addVal, index)
  if not self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx] then
    return
  end
  local boneName = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName
  local t_relbone = self.model.data.t_avatarRelevance[self.model.data.curEditModelType][boneName]
  for k, v in pairs(t_relbone.boneNames) do
    self:UpdateOneBySymmetryOperate(k, v, addVal, index, t_relbone)
  end
end

function ActorModelEditEditNode:UpdateOneBySymmetryOperate(k, boneName, addVal, index, t_relbone)
  if #self.model.data.t_actorModelData[k].data < self.model.data.curSelectAvatarIdx then
    return
  end
  local avatarModel = CustomModelMgr:getCustomAvatarModelData(boneName, self.model.data.curSelectAvatarIdx - 1)
  if not avatarModel then
    return
  end
  local srcData = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  local descData = self.model.data.t_actorModelData[k].data[self.model.data.curSelectAvatarIdx]
  if string.find(self.model.data.curOperateBtnName, "PosBtn") then
    if index == 1 then
      local val = descData.y + self:convertValByRelevance(addVal, "x", t_relbone.ReverseX)
      avatarModel:setPosition(descData.x, val, descData.z)
      descData.y = val
    elseif index == 2 then
      local val = descData.x + self:convertValByRelevance(addVal, "y", t_relbone.ReverseY)
      avatarModel:setPosition(val, descData.y, descData.z)
      descData.x = val
    elseif index == 3 then
      local val = descData.z + self:convertValByRelevance(addVal, "y", t_relbone.ReverseZ)
      avatarModel:setPosition(descData.x, descData.y, val)
      descData.z = val
    end
  elseif string.find(self.model.data.curOperateBtnName, "RotateBtn") then
    if index == 1 then
      local val = descData.roll + addVal
      if 180 < val then
        val = val - 360
      end
      if val < -180 then
        val = val + 360
      end
      avatarModel:setRotation(descData.yaw, descData.pitch, val)
      descData.roll = val
    elseif index == 2 then
      local val = descData.yaw + addVal
      if 180 < val then
        val = val - 360
      end
      if val < -180 then
        val = val + 360
      end
      avatarModel:setRotation(val, descData.pitch, descData.roll)
      descData.yaw = val
    elseif index == 3 then
      local val = descData.pitch + addVal
      if 180 < val then
        val = val - 360
      end
      if val < -180 then
        val = val + 360
      end
      avatarModel:setRotation(descData.yaw, val, descData.roll)
      descData.pitch = val
    end
  elseif string.find(self.model.data.curOperateBtnName, "ScaleBtn") and index == 3 then
    local val = descData.scale + addVal
    if val < 0.1 then
      val = 0.1
    end
    avatarModel:setModelScale(val)
    descData.scale = val
  end
end

function ActorModelEditEditNode:convertValByRelevance(val, type, hasConvert)
  if not hasConvert then
    return val
  end
  if type == "x" or type == "y" or type == "z" then
    val = -val
  end
  return val
end

function ActorModelEditEditNode:OnAvatarClick(selectedIdx, disableAdd)
  local num = #self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data
  if selectedIdx > num + 1 then
    return
  end
  local avatarModel = CustomModelMgr:getCustomAvatarModelData(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, self.model.data.curSelectAvatarIdx - 1)
  if avatarModel then
    avatarModel:setOverlayColor(false)
    self.modelView:unbindCoordInteract()
  end
  if selectedIdx == num + 1 then
    if not disableAdd then
      self.widgets.avatarList:setSelectedIndex(self.model.data.curSelectAvatarIdx - 1)
      self:ShowSelectModel("add")
    else
      self.widgets.avatarList:setSelectedIndex(-1)
    end
  elseif self.model.data.curSelectAvatarIdx == selectedIdx then
    self.widgets.operateFrame:setVisible(false)
    self.widgets.operateList:setVisible(false)
    self.widgets.delBtn:setTouchable(false)
    self.widgets.delBtn:setGrayed(true)
    self.widgets.refreshBtn:setTouchable(false)
    self.widgets.refreshBtn:setGrayed(true)
    self.widgets.avatarList:setSelectedIndex(-1)
    self.model.data.curSelectAvatarIdx = 0
  elseif selectedIdx <= num then
    self.widgets.operateFrame:setVisible(true)
    self.widgets.operateList:setVisible(true)
    self.widgets.delBtn:setTouchable(true)
    self.widgets.delBtn:setGrayed(false)
    self.widgets.refreshBtn:setTouchable(true)
    self.widgets.refreshBtn:setGrayed(false)
    self.model.data.curSelectAvatarIdx = math.max(selectedIdx, 1)
    local oldOperateBtnName
    if self.model.data.curOperateBtnName and self.model.data.curOperateBtnName ~= "" then
      oldOperateBtnName = self.model.data.curOperateBtnName
    end
    local avatarModel = CustomModelMgr:getCustomAvatarModelData(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, self.model.data.curSelectAvatarIdx - 1)
    if avatarModel then
      avatarModel:setOverlayColor(true)
      self.modelView:bindCoordInteract(0, self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName)
      local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
      self.modelView:setCoordPosition(data.x, data.y, data.z)
      self.modelView:setCoordRotationEuler(data.pitch, data.yaw, data.roll)
      self.modelView:setCoordCoordScale(self.model.data.coordModelScale, self.model.data.coordModelScale, self.model.data.coordModelScale)
    end
    if oldOperateBtnName then
      self:UpdateActorEditOperateFrame(oldOperateBtnName, true)
    else
      self:UpdateActorEditOperateFrame("ActorEditFramePosBtn", true)
    end
  end
end

function ActorModelEditEditNode:ShowSelectModel(OpType)
  self.model.data.curSelectOpetateType = OpType
  if self.parent then
    self.parent:ShowSelectModelPanel()
  end
end

function ActorModelEditEditNode:OnSelectModelReturn(fileName)
  local t_bone = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx]
  if self.model.data.curSelectOpetateType == "add" then
    if CustomModelMgr:bindCustomAvatar(t_bone.boneName, fileName) then
      local t = self.model:getBindDefaultCfg(fileName, t_bone.boneName)
      if t then
        table.insert(t_bone.data, t)
      end
      if self.model.data.t_avatarRelevance[self.model.data.curEditModelType] and self.model.data.t_avatarRelevance[self.model.data.curEditModelType][t_bone.boneName] then
        self.model:ActorBindRelevance(t_bone.boneName, fileName)
      end
      self:UpdateActorEditPartFrame(self.model.data.curSelectBoneIdx, true)
      local newAvatarIdx = #self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data
      if 0 < newAvatarIdx then
        self.widgets.avatarList:setSelectedIndex(newAvatarIdx - 1)
      end
      self:OnAvatarClick(newAvatarIdx, true)
    end
  else
    local t = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx]
    if CustomModelMgr:replaceCustomAvatar(t.boneName, self.model.data.curSelectAvatarIdx - 1, fileName) then
      t.data[self.model.data.curSelectAvatarIdx].modelfilename = fileName
      self:UpdateActorEditPartFrame(self.model.data.curSelectBoneIdx, true)
    end
  end
end

function ActorModelEditEditNode:UpdateActorEditModelByOperate(val, index)
  local avatarModel = CustomModelMgr:getCustomAvatarModelData(self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].boneName, self.model.data.curSelectAvatarIdx - 1)
  local data = self.model.data.t_actorModelData[self.model.data.curSelectBoneIdx].data[self.model.data.curSelectAvatarIdx]
  if not avatarModel or not data then
    return
  end
  if string.find(self.model.data.curOperateBtnName, "PosBtn") then
    if index == 1 then
      avatarModel:setPosition(data.x, val, data.z)
      data.y = val
      self.modelView:setCoordPosition(data.x, val, data.z)
    elseif index == 2 then
      avatarModel:setPosition(val, data.y, data.z)
      data.x = val
      self.modelView:setCoordPosition(val, data.y, data.z)
    elseif index == 3 then
      avatarModel:setPosition(data.x, data.y, val)
      data.z = val
      self.modelView:setCoordPosition(data.x, data.y, val)
    elseif index == 0 and type(val) == "table" then
      avatarModel:setPosition(val.x, val.y, val.z)
      data.x = val.x
      data.y = val.y
      data.z = val.z
      self:UpdateActorEditOperateFrame(self.model.data.curOperateBtnName, true)
    end
  elseif string.find(self.model.data.curOperateBtnName, "RotateBtn") then
    if index == 1 then
      avatarModel:setRotation(data.yaw, data.pitch, val)
      data.roll = val
      self.modelView:setCoordRotationEuler(data.pitch, data.yaw, val)
    elseif index == 2 then
      avatarModel:setRotation(val, data.pitch, data.roll)
      data.yaw = val
      self.modelView:setCoordRotationEuler(data.pitch, val, data.roll)
    elseif index == 3 then
      avatarModel:setRotation(data.yaw, val, data.roll)
      data.pitch = val
      self.modelView:setCoordRotationEuler(val, data.yaw, data.roll)
    elseif index == 0 and type(val) == "table" then
      avatarModel:setRotation(val.yaw, val.pitch, val.roll)
      data.pitch = val.pitch
      data.yaw = val.yaw
      data.roll = val.roll
      self:UpdateActorEditOperateFrame(self.model.data.curOperateBtnName, true)
    end
  elseif string.find(self.model.data.curOperateBtnName, "ScaleBtn") then
    if index == 3 then
      avatarModel:setModelScale(val)
      data.scale = val
    elseif index == 0 then
      avatarModel:setModelScale(val)
      data.scale = val
      self:UpdateActorEditOperateFrame(self.model.data.curOperateBtnName, true)
    end
  end
end

function ActorModelEditEditNode:GetAddVal(value, index, data)
  local addVal = 0
  if string.find(self.model.data.curOperateBtnName, "PosBtn") then
    if index == 1 then
      addVal = value - data.y
    elseif index == 2 then
      addVal = value - data.x
    elseif index == 3 then
      addVal = value - data.z
    end
  elseif string.find(self.model.data.curOperateBtnName, "RotateBtn") then
    if index == 1 then
      addVal = value - data.roll
    elseif index == 2 then
      addVal = value - data.yaw
    elseif index == 3 then
      addVal = value - data.pitch
    end
  elseif string.find(self.model.data.curOperateBtnName, "ScaleBtn") and index == 3 then
    addVal = value - data.scale
  end
  return addVal
end
