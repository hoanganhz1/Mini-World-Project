local FCMEditorView = Class("FCMEditorView", ClassList.UIBaseView)

function FCMEditorView:Create(param)
  return ClassList.FCMEditorView.new(param)
end

function FCMEditorView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(11)
  end
end

function FCMEditorView:GetHandleNodes()
  self.closeBtn = self.root:getChild("CloseBtn")
  self.saveExampleBtn = self.root:getChild("SaveExampleBtn")
  self.saveBtn = self.root:getChild("SaveBtn")
  self.helpBtn = self.root:getChild("HelpBtn")
  self.pos1 = self.root:getChild("pos1"):getPosition()
  self.pos2 = self.root:getChild("pos2"):getPosition()
  self.pos3 = self.root:getChild("pos3"):getPosition()
  self.widgets = {}
  self.modelView = self.root:getChild("ModelView"):getOrInitModelView()
  self.modelView:setBackground("entity/custommodel/floor.omod")
  self.modelBtn = self.root:getChild("ModelBtn")
  self.actionBtn = self.root:getChild("ActionBtn")
  self.selectActionBtn = self.root:getChildByPath("ActionBox.SelectActionBtn")
  self.newBtn = self.root:getChild("NewBtn")
  self.copyBtn = self.root:getChild("CopyBtn")
  self.zoomInBtn = self.root:getChild("ZoomInBtn")
  self.ZoomOutBtn = self.root:getChild("ZoomOutBtn")
  self.boneBoxList = self.root:getChildByPath("BoneBox.List")
  self.textBonesNum = self.root:getChild("BonesNum")
  self.parameterBtn = {
    self.root:getChild("BoneParameterBtn"),
    self.root:getChild("ModelParameterBtn")
  }
  self.viewBtn = self.root:getChild("ViewBtn")
  self.noneBkg = self.root:getChildByPath("BoneBox.NoneBkg")
  self.noneText = self.root:getChildByPath("BoneBox.NoneText")
  self.tips = self.root:getChild("Tips")
  local newFrame = self.root:getChild("NewFrame")
  self.newFrame = {
    frame = newFrame,
    title = newFrame:getChild("TitleName"),
    name = newFrame:getChild("NameEdit"),
    icon = newFrame:getChild("ModifyIcon"),
    desc = newFrame:getChildByPath("SelectModelBtn.Desc"),
    modelBtn = newFrame:getChild("SelectModelBtn"),
    tick = newFrame:getChild("Tick"),
    closeBtn = newFrame:getChild("CloseBtn"),
    confirmBtn = newFrame:getChild("ConfirmBtn")
  }
  setNeedFilterText(self.newFrame.name)
  local adjustBox = self.root:getChild("AdjustBox")
  self.adjust = {
    frame = adjustBox,
    btn = {
      adjustBox:getChild("AdjustBoxMoveBtn"),
      adjustBox:getChild("AdjustBoxRotateBtn"),
      adjustBox:getChild("AdjustBoxScaleBtn")
    },
    bar = {
      adjustBox:getChildByPath("AdjustBoxX"),
      adjustBox:getChildByPath("AdjustBoxY"),
      adjustBox:getChildByPath("AdjustBoxZ"),
      adjustBox:getChildByPath("AdjustBoxS")
    },
    bkg = adjustBox:getChild("AdjustBoxBkg")
  }
  local actionBox = self.root:getChild("ActionBox")
  self.action = {
    frame = actionBox,
    setTime = actionBox:getChild("SetTimeBtn"),
    control = actionBox:getChild("ControlBtn"),
    last = actionBox:getChild("LastBtn"),
    next = actionBox:getChild("NextBtn"),
    loop = actionBox:getChild("LoopBtn"),
    forward = actionBox:getChild("ForwardBtn"),
    backward = actionBox:getChild("BackwardBtn"),
    insertMore = actionBox:getChild("InsertMoreBtn"),
    deleteMore = actionBox:getChild("DeleteMoreBtn"),
    dropdown = actionBox:getChild("SelectActionBtn"),
    timeLine = actionBox:getChild("Timeline"),
    moreBtn = actionBox:getChild("MoreBtn"),
    selectBtn = {}
  }
  local moreFrame = self.root:getChild("MoreFrame")
  local moreFrameList = moreFrame:getChild("List")
  self.more = {
    frame = moreFrame,
    bkg = moreFrame:getChild("Bkg"),
    moreList = moreFrame:getChild("moreList"),
    mask = moreFrame:getChild("mask"),
    btns = {
      model = {
        new = moreFrameList:getChildAt(0),
        modify = moreFrameList:getChildAt(1),
        sort = moreFrameList:getChildAt(2),
        hide = moreFrameList:getChildAt(3),
        delete = moreFrameList:getChildAt(4)
      },
      move = {
        moveSame = moreFrameList:getChildAt(5),
        moveChild = moreFrameList:getChildAt(6),
        cancel = moreFrameList:getChildAt(7)
      },
      no = {
        insert = moreFrameList:getChildAt(8),
        paste = moreFrameList:getChildAt(10)
      },
      have = {
        copy = moreFrameList:getChildAt(9),
        paste = moreFrameList:getChildAt(10),
        delete = moreFrameList:getChildAt(11)
      },
      action = {
        copy = moreFrameList:getChildAt(12),
        paste = moreFrameList:getChildAt(13),
        clear = moreFrameList:getChildAt(14),
        save = moreFrameList:getChildAt(15),
        load = moreFrameList:getChildAt(16)
      }
    }
  }
  local timeline = actionBox:getChild("Timeline")
  self.timeline = {
    plane = timeline:getChild("Bkg"),
    list = timeline:getChild("List"),
    scales = {},
    box = timeline
  }
  local copyFrame = self.root:getChild("CopyFrame")
  self.copy = {
    frame = copyFrame,
    name = copyFrame:getChild("NameEdit"),
    tickBtn = {
      copyFrame:getChild("MirrorXBtn"),
      copyFrame:getChild("MirrorYBtn"),
      copyFrame:getChild("MirrorZBtn"),
      copyFrame:getChild("AssociateBtn")
    },
    icon = copyFrame:getChildByPath("SelectModelBtn.Icon"),
    closeBtn = copyFrame:getChild("CloseBtn"),
    confirmBtn = copyFrame:getChild("ConfirmBtn")
  }
  local saveFrame = self.root:getChild("SaveFrame")
  self.save = {
    frame = saveFrame,
    name = saveFrame:getChild("NameEdit"),
    desc = saveFrame:getChild("DescEdit"),
    typeBtn = {
      saveFrame:getChild("TypeBtn1"),
      saveFrame:getChild("TypeBtn2"),
      saveFrame:getChild("TypeBtn3")
    },
    explanation = saveFrame:getChild("Explanation"),
    frameName = saveFrame:getChild("TitleName"),
    tips = saveFrame:getChild("ActorGroupTips"),
    tickBtn = saveFrame:getChild("ActorGroupTickBtn"),
    tick = saveFrame:getChildByPath("ActorGroupTickBtn.Tick"),
    groupBtn = saveFrame:getChild("ActorGroupBtn"),
    closeBtn = saveFrame:getChild("CloseBtn"),
    confirmBtn = saveFrame:getChild("ConfirmBtn")
  }
  self.save.name:setPlaceHolder(GetS(12563))
  self.save.desc:setPlaceHolder(GetS(12563))
  self.save.groupBtn:getChild("ActorGroupBtn"):setText(GenerateUBBStr(GetS(20393)))
  local setTimeFrame = self.root:getChild("SetTimeFrame")
  self.setTime = {
    frame = setTimeFrame,
    name = setTimeFrame:getChild("NameEdit"),
    desc = setTimeFrame:getChild("Desc"),
    closeBtn = setTimeFrame:getChild("CloseBtn"),
    confirmBtn = setTimeFrame:getChild("ConfirmBtn")
  }
  local deleteKeyFrame = self.root:getChild("DeleteKeyFrame")
  self.deleteKeyFrame = {
    frame = deleteKeyFrame,
    desc = deleteKeyFrame:getChild("Desc"),
    tick = deleteKeyFrame:getChild("TickBtn"),
    leftBtn = deleteKeyFrame:getChild("LeftBtn"),
    rightBtn = deleteKeyFrame:getChild("RightBtn")
  }
  self.bones = {}
  local saveActorFrame = self.root:getChild("SaveActorFrame")
  self.saveActorFrame = {
    frame = saveActorFrame,
    name = saveActorFrame:getChild("NameEdit"),
    desc1 = saveActorFrame:getChild("Desc"),
    desc2 = saveActorFrame:getChild("Desc2"),
    closeBtn = saveActorFrame:getChild("CloseBtn"),
    cancelBtn = saveActorFrame:getChild("CancelBtn"),
    confirmBtn = saveActorFrame:getChild("ConfirmBtn")
  }
  local helpFrame = self.root:getChild("HelpFrame")
  self.help = {
    frame = helpFrame,
    closeBtn = helpFrame:getChild("CloseBtn")
  }
  self.typeFlag = self.root:getChild("TypeFlag")
  self.adjust.btn[1]:getChild("icon"):setURL(self.define.iconPathBase .. "ico_bind_move_white")
  self.adjust.btn[2]:getChild("icon"):setURL(self.define.iconPathBase .. "ico_bind_rotate_white")
  self.adjust.btn[3]:getChild("icon"):setURL(self.define.iconPathBase .. "ico_bind_resize_white")
  self.adjust.bar[1]:getChild("Name"):setText("X")
  self.adjust.bar[1]:getChild("Name"):setColor({
    r = 237,
    g = 27,
    b = 36
  })
  self.adjust.bar[1]:getChild("Value"):setText("0")
  self.adjust.bar[1]:getChild("Value"):setColor({
    r = 237,
    g = 27,
    b = 36
  })
  self.adjust.bar[2]:getChild("Name"):setText("Y")
  self.adjust.bar[2]:getChild("Name"):setColor({
    r = 35,
    g = 177,
    b = 77
  })
  self.adjust.bar[2]:getChild("Value"):setText("0")
  self.adjust.bar[2]:getChild("Value"):setColor({
    r = 35,
    g = 177,
    b = 77
  })
  self.adjust.bar[3]:getChild("Name"):setText("Z")
  self.adjust.bar[3]:getChild("Name"):setColor({
    r = 54,
    g = 103,
    b = 193
  })
  self.adjust.bar[3]:getChild("Value"):setText("0")
  self.adjust.bar[3]:getChild("Value"):setColor({
    r = 54,
    g = 103,
    b = 193
  })
  self.adjust.bar[4]:getChild("Name"):setText("S")
  self.adjust.bar[4]:getChild("Name"):setColor({
    r = 35,
    g = 177,
    b = 77
  })
  self.adjust.bar[4]:getChild("Value"):setText("0")
  self.adjust.bar[4]:getChild("Value"):setColor({
    r = 35,
    g = 177,
    b = 77
  })
  self.action.forward:getChild("icon"):setRotation(-90)
  self.action.backward:getChild("icon"):setRotation(90)
  self.adjust.bar[4]:getChild("Bar"):setMax(self.define.ADJUST_LIMIT[3].MAX)
  self.adjust.bar[4]:getChild("Bar"):setMin(self.define.ADJUST_LIMIT[3].MIN)
  self.more.btns.model.new:getChild("title"):setText(GetS(12560))
  self.more.btns.model.modify:getChild("title"):setText(GetS(12570))
  self.more.btns.model.sort:getChild("title"):setText(GetS(12571))
  self.more.btns.model.delete:getChild("title"):setText(GetS(12574))
  self.more.btns.move.moveSame:getChild("title"):setText(GetS(12577))
  self.more.btns.move.moveChild:getChild("title"):setText(GetS(12578))
  self.more.btns.move.cancel:getChild("title"):setText(GetS(12582))
  self.more.btns.no.insert:getChild("title"):setText(GetS(12629))
  self.more.btns.no.paste:getChild("title"):setText(GetS(12631))
  self.more.btns.have.copy:getChild("title"):setText(GetS(12630))
  self.more.btns.have.delete:getChild("title"):setText(GetS(12632))
  self.more.btns.action.copy:getChild("title"):setText(GetS(12686))
  self.more.btns.action.paste:getChild("title"):setText(GetS(12687))
  self.more.btns.action.clear:getChild("title"):setText(GetS(12688))
  self.more.btns.action.save:getChild("title"):setText(GetS(20396))
  self.more.btns.action.load:getChild("title"):setText(GetS(20395))
  local helpTextFrame = self.root:getChildByPath("HelpFrame.List"):getChildAt(0)
  local helpText = helpTextFrame:getChild("HelpText")
  local helpStr = GenerateUBBStr(GetS(12638))
  helpText:setText(helpStr)
  helpTextFrame:setSize(helpText:getSize().width, helpText:getSize().height)
end

function FCMEditorView:InitView()
  self:Refresh()
end

function FCMEditorView:Refresh()
  local isstandard = false
  for i = 1, #self.bones do
    self.bones[i]:getChild("Checked"):setVisible(false)
    self:EnableMoreBtn(i)
  end
  self:ChangeEditType(self.define.EDIT_TYPE_MODEL)
  self:SetCopyBtnGray(true)
  self:CloseAdjustBox()
  self.newFrame.frame:setVisible(false)
  self.save.frame:setVisible(false)
  self.copy.frame:setVisible(false)
  self.more.frame:setVisible(false)
  self.typeFlag:setVisible(false)
  for i = 1, #self.timeline.scales do
    self:CheckKeyFrame(i, false)
  end
  if GetClientInfo():GetAppId() == 999 then
    self.saveExampleBtn:setVisible(true)
  else
    self.saveExampleBtn:setVisible(false)
  end
  self:HideAllSortIcon()
  self:UpdateBoneBoxNoneTips(false)
  self:HideAllTimeLineRedDot()
  self:HideAllBoneBtnSelect()
  self.save.frameName:setText(GetS(12567))
  self.setTime.desc:setText(GetS(12586))
  self.save.groupBtn:setVisible(false)
  self.save.tickBtn:setVisible(false)
  self.save.tick:setVisible(false)
  self.save.tips:setVisible(false)
end

function FCMEditorView:ShowBoneBtnSelect(index)
  self.bones[index]:getChild("Select"):setVisible(true)
end

function FCMEditorView:HideBoneBtnSelect(index)
  self.bones[index]:getChild("Select"):setVisible(false)
end

function FCMEditorView:HideAllBoneBtnSelect()
  for i = 1, #self.bones do
    self.bones[i]:getChild("Select"):setVisible(false)
  end
end

function FCMEditorView:HideAllTimeLineRedDot()
  for i = 1, #self.timeline.scales do
    self.timeline.scales[i]:getChild("RedDot"):setVisible(false)
  end
end

function FCMEditorView:CheckLoopBtn(check)
  if check then
    self.action.loop:getChild("Checked"):setVisible(false)
  else
    self.action.loop:getChild("Checked"):setVisible(true)
  end
end

function FCMEditorView:SetGrayModelParameterBtn(state, not_change)
  local btn = self.parameterBtn[self.define.PARAMETER_TYPE_MODEL]
  local btn2 = self.parameterBtn[self.define.PARAMETER_TYPE_BONE]
  if state then
    btn:getChild("Gray"):setVisible(true)
  else
    btn:getChild("Gray"):setVisible(false)
  end
  if not_change then
    btn2:getChild("Gray"):setVisible(true)
  else
    btn2:getChild("Gray"):setVisible(false)
  end
end

function FCMEditorView:SetNewFrameModelIcon(filename, modelType)
  local modelTexture = MiniuiGetModelIconTexture(filename, modelType)
  if modelTexture then
    self.newFrame.modelBtn:getChild("ModelIcon"):setTexture(modelTexture)
    self.newFrame.modelBtn:getChild("Icon"):setVisible(false)
    self.newFrame.modelBtn:getChild("ModelIcon"):setVisible(true)
  else
    self.newFrame.modelBtn:getChild("Icon"):setVisible(true)
    self.newFrame.modelBtn:getChild("ModelIcon"):setVisible(false)
  end
end

function FCMEditorView:SetCopyFrameModelIcon(filename, modelType)
  local modelTexture = MiniuiGetModelIconTexture(filename, modelType)
  self.copy.icon:setTexture(modelTexture)
  self.copy.icon:setVisible(true)
end

function FCMEditorView:SetViewBtnIcon(uv)
  self.viewBtn:getChild("icon"):setURL(self.define.iconPathBase .. uv)
end

function FCMEditorView:ChooseSaveFrameTypeBtn(index)
  for i = 1, #self.save.typeBtn do
    if index == i then
      self.save.typeBtn[i]:getChild("Checked"):setVisible(true)
    else
      self.save.typeBtn[i]:getChild("Checked"):setVisible(false)
    end
  end
end

function FCMEditorView:CheckCopyFrameTickBtn(index)
  local tick = self.copy.tickBtn[index]:getChild("Tick")
  if tick:isVisible() then
    tick:setVisible(false)
  else
    tick:setVisible(true)
  end
end

function FCMEditorView:CheckDeleteKeyFrameTickBtn()
  local tick = self.deleteKeyFrame.tick:getChild("Tick")
  if tick:isVisible() then
    tick:setVisible(false)
  else
    tick:setVisible(true)
  end
end

function FCMEditorView:CheckNewFrameTickBtn()
  local tick = self.newFrame.tick:getChild("Tick")
  if tick:isVisible() then
    tick:setVisible(false)
  else
    tick:setVisible(true)
  end
end

function FCMEditorView:SetCopyBtnGray(state)
  if state then
    self.copyBtn:getChild("Gray"):setVisible(true)
  else
    self.copyBtn:getChild("Gray"):setVisible(false)
  end
end

function FCMEditorView:CheckKeyFrame(index, check)
  if check then
    self.timeline.scales[index]:getChild("Key"):setVisible(true)
    self.timeline.scales[index]:getChild("Checked"):setVisible(false)
  else
    self.timeline.scales[index]:getChild("Key"):setVisible(false)
    self.timeline.scales[index]:getChild("Checked"):setVisible(false)
  end
end

function FCMEditorView:SelectKeyFrame(index)
  for i = 1, #self.timeline.scales do
    if i == index then
      local checked = self.timeline.scales[i]:getChild("Key")
      if checked:isVisible() then
        checked:setVisible(false)
        self.timeline.scales[i]:getChild("Checked"):setVisible(true)
      end
    else
      local key = self.timeline.scales[i]:getChild("Checked")
      if key:isVisible() then
        key:setVisible(false)
        self.timeline.scales[i]:getChild("Key"):setVisible(true)
      end
    end
  end
end

function FCMEditorView:InitModelView(actorBody)
  self.modelView:setActorPosition(0, 30, 0)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.modelView:attachActorBody(actorBody)
    else
      actorBody:attachUIModelView(self.modelView)
    end
  end
end

function FCMEditorView:ShowAllSortIcon(index)
  for i = 1, #self.bones do
    if i == index then
      self.bones[i]:getChild("SortIcon"):setVisible(true)
      self.bones[i]:getChild("SortBkg"):setVisible(true)
    else
      self.bones[i]:getChild("SortIcon"):setVisible(false)
      self.bones[i]:getChild("SortBkg"):setVisible(true)
    end
    self.bones[i]:getChild("MoreBtn"):setVisible(false)
  end
end

function FCMEditorView:DisableMoreBtn(index)
  self.bones[index]:getChild("MoreBtn"):setVisible(false)
end

function FCMEditorView:EnableMoreBtn(index)
  self.bones[index]:getChild("MoreBtn"):setVisible(true)
end

function FCMEditorView:HideAllSortIcon()
  for i = 1, #self.bones do
    self.bones[i]:getChild("SortIcon"):setVisible(false)
    self.bones[i]:getChild("SortBkg"):setVisible(false)
    self.bones[i]:getChild("MoreBtn"):setVisible(true)
  end
end

function FCMEditorView:ChangeEditType(type)
  local show, hide
  self.editType = type
  if type == self.define.EDIT_TYPE_MODEL then
    self.action.frame:setVisible(false)
    show = self.modelBtn
    hide = self.actionBtn
  else
    self.action.frame:setVisible(true)
    show = self.actionBtn
    hide = self.modelBtn
  end
  show:getChild("Checked"):setVisible(true)
  show:getChild("title"):setColor({
    r = 255,
    g = 135,
    b = 26
  })
  hide:getChild("Checked"):setVisible(false)
  hide:getChild("title"):setColor({
    r = 142,
    g = 135,
    b = 120
  })
end

function FCMEditorView:SetMoreFrameHideBtnText(text)
  self.more.btns.model.hide:getChild("title"):setText(text)
end

function FCMEditorView:GetAdjustBarValueData(index)
  local bar = self.adjust.bar[index]
  local stepValue = 1
  if index == self.define.INDEX_ADJUST_BAR_S then
    stepValue = 0.1
  end
  return {
    value = bar:getChild("Bar"):getValue(),
    step = stepValue
  }
end

function FCMEditorView:SetAdjustBarValue(barIndex, value)
  local bar = self.adjust.bar[barIndex]
  if barIndex == 4 then
    value = tonumber(string.format("%.1f", value))
  else
    value = math.floor(value + 0.5)
  end
  bar:getChild("Bar"):setValue(value)
  local v, _ = math.modf(value)
  if barIndex == self.define.INDEX_ADJUST_BAR_S then
    v = value - value % 0.1
  end
  bar:getChild("Value"):setText(v)
  self.ctrl:SetModelKeyActorChangeStatus(true)
end

function FCMEditorView:GetBoneBtnName(index)
  if self.bones[index] then
    return self.bones[index]:getText()
  end
  return nil
end

function FCMEditorView:GetBoneBtnLevel(index)
  if not self.bones[index] then
    return nil
  end
  local x = self.bones[index]:GetWidth()
  return (self.define.BONE_BTN_SIZE.X - x) / self.define.BONE_BTN_X_DIFFERENCE + 1
end

function FCMEditorView:HideExtraBoneBtn(bonesNum)
  for i = bonesNum + 1, #self.bones do
    self.bones[i]:setVisible(false)
  end
end

function FCMEditorView:HideAllMoreBtn()
  for i = 1, #self.bones do
    self:HideMoreBtn(i)
  end
end

function FCMEditorView:ShowAllMoreBtn()
  for i = 1, #self.bones do
    self:ShowMoreBtn(i)
  end
end

function FCMEditorView:ShowMoreBtn(index)
  self.bones[index]:getChild("MoreBtn"):setVisible(true)
end

function FCMEditorView:HideMoreBtn(index)
  self.bones[index]:getChild("MoreBtn"):setVisible(false)
end

function FCMEditorView:ShowNewBtn()
  self.newBtn:setVisible(true)
end

function FCMEditorView:HideNewBtn()
  self.newBtn:setVisible(false)
end

function FCMEditorView:ShowCopyBtn()
  self.copyBtn:setVisible(true)
end

function FCMEditorView:HideCopyBtn()
  self.copyBtn:setVisible(false)
end

function FCMEditorView:ShowBoneBtn(id)
  self.bones[id]:setVisible(true)
end

function FCMEditorView:HideBoneBtn(id)
  self.bones[id]:setVisible(false)
end

function FCMEditorView:ReverseBoneBtn(id)
  local ui_hidden = self:GetChild("Hidden", self.bones[id])
  if ui_hidden:isVisible() then
    ui_hidden:setVisible(false)
  else
    ui_hidden:setVisible(true)
  end
end

function FCMEditorView:CreateBoneBtn(num)
  if num <= #self.bones then
    return
  end
  for i = #self.bones + 1, num do
    local bone = UIPackage:createObject("ugc_fullyCustomModel", "BoxBoneBtn")
    if bone then
      self.boneBoxList:addChild(bone)
      table.insert(self.bones, bone)
      bone:setVisible(false)
      GetInst("MiniUIEventDispatcher"):addEventListener(bone, UIEventType_Click, function(obj, context)
        self.ctrl:BoneBtnClicked(i)
      end)
      local expandBtn = bone:getChild("ExpandBtn")
      GetInst("MiniUIEventDispatcher"):addEventListener(expandBtn, UIEventType_Click, function(obj, context)
        self.ctrl:ExpandBtnClicked(i)
        context:stopPropagation()
      end)
      local moreBtn = bone:getChild("MoreBtn")
      GetInst("MiniUIEventDispatcher"):addEventListener(moreBtn, UIEventType_Click, function(obj, context)
        self.ctrl:MoreBtnClicked(i)
        context:stopPropagation()
      end)
    end
  end
end

function FCMEditorView:CreateTimeScale(num)
  if num <= #self.timeline.scales then
    return
  end
  local list = self.action.timeLine:getChild("List")
  for i = #self.timeline.scales + 1, num do
    local scale = UIPackage:createObject("ugc_fullyCustomModel", "ActionBoxTimelineBtn")
    if scale then
      list:addChild(scale)
      table.insert(self.timeline.scales, scale)
      if (i - 1) % 10 == 0 then
        scale:getChild("title"):setText(i - 1)
      else
        scale:getChild("title"):setText("")
      end
      if (i - 1) % 5 == 0 then
        scale:getChild("LineVertical"):setSize(2, 16)
      else
        scale:getChild("LineVertical"):setSize(2, 11)
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(scale, UIEventType_Click, function(obj, context)
        self.ctrl:ScaleBtnClicked(i)
      end)
    end
  end
end

function FCMEditorView:CreateDropDownSelectBtn(num)
  if num <= #self.action.selectBtn then
    return
  end
  self.action.selectBtn = {}
  local dropdown = self.action.dropdown:getChild("popup")
  local list = dropdown:getChild("list")
  if list then
    list:removeChildren()
    for i = #self.action.selectBtn + 1, num do
      if self.define.actionConfig[i] then
        local selectBtn = list:addItemFromPool()
        if selectBtn then
          table.insert(self.action.selectBtn, selectBtn)
          selectBtn:getChild("Name"):setText(DefMgr:filterString(self.define.actionConfig[i].name))
          selectBtn:getChild("ID"):setText(self.define.actionConfig[i].id)
          GetInst("MiniUIEventDispatcher"):addEventListener(selectBtn, UIEventType_Click, function(obj, context)
            self.ctrl:DropDownSelectBtnClicked(i)
            context:stopPropagation()
          end)
        end
      end
    end
  end
end

function FCMEditorView:GetDeleteKeyFrameFrameData()
  return {
    tick = self.deleteKeyFrame.tick:getChild("Tick"):isVisible(),
    hasTick = self.deleteKeyFrame.tick:isVisible()
  }
end

function FCMEditorView:GetNewFrameData()
  return {
    name = self.newFrame.name:getText(),
    tick = self.newFrame.tick:isVisible() and self.newFrame.tick:isSelected()
  }
end

function FCMEditorView:GetSetTimeFrameData()
  local str = self.setTime.name:getText()
  if str == "" then
    local input = self.setTime.name:getFuiInput()
    if input then
      str = input:getPlaceHolder()
    end
  end
  return {name = str}
end

function FCMEditorView:GetSaveFrameData()
  local type
  for i = 1, #self.save.typeBtn do
    if self.save.typeBtn[i]:getChild("Checked"):isVisible() then
      type = i
      break
    end
  end
  return {
    name = self.save.name:getText(),
    desc = self.save.desc:getText(),
    type = type
  }
end

function FCMEditorView:GetCopyFrameData()
  return {
    tick = {
      self.copy.tickBtn[1]:isSelected(),
      self.copy.tickBtn[2]:isSelected(),
      self.copy.tickBtn[3]:isSelected(),
      self.copy.tickBtn[4]:isSelected()
    },
    name = self.copy.name:getText()
  }
end

function FCMEditorView:GetSaveActorFrameData()
  local nameStr = self.saveActorFrame.name:getText()
  if nameStr == "" then
    nameStr = GetS(20449)
  end
  return {name = nameStr}
end

function FCMEditorView:UpdateParameterBtn(index)
  for i = 1, #self.parameterBtn do
    if i == index then
      self.parameterBtn[i]:getChild("Checked"):setVisible(true)
    else
      self.parameterBtn[i]:getChild("Checked"):setVisible(false)
    end
  end
end

function FCMEditorView:UpdateTextBonesNum(num)
  local text = GetS(12533)
  if num >= self.define.MAX_BONE then
    text = text .. ":" .. "[color=#fa1e1e]" .. num .. "[/color]/" .. self.define.MAX_BONE
  else
    text = text .. ":" .. "[color=#46c80a]" .. num .. "[/color]/" .. self.define.MAX_BONE
  end
  self.textBonesNum:setText(text)
end

function FCMEditorView:UpdateRedDot(keyFrame, map)
  for i = 1, #self.bones do
    self.bones[i]:getChild("RedDot"):setVisible(false)
  end
  if map and keyFrame then
    for k, v in pairs(keyFrame) do
      if map[v.name] then
        self.bones[map[v.name].id]:getChild("RedDot"):setVisible(true)
      end
    end
  end
end

function FCMEditorView:UpdateTimePlane(index)
  index = index or 0
  if 0 < index and index < #self.timeline.scales then
    self.timeline.list:scrollToView(index - 1)
  end
end

function FCMEditorView:UpdateTimePointer(index)
  for _, obj in ipairs(self.timeline.scales) do
    obj:getChild("timePointer"):setVisible(false)
  end
  if self.timeline.scales[index] then
    self.timeline.scales[index]:getChild("timePointer"):setVisible(true)
  end
end

function FCMEditorView:UpdateSetTimeBtn(time)
  self.action.setTime:getChild("Num"):setText(string.format("%d" .. GetS(12584), time))
end

function FCMEditorView:UpdateScaleChecked(tick, state)
  if state then
    self.timeline.scales[tick]:getChild("Checked"):setVisible(true)
  else
    self.timeline.scales[tick]:getChild("Checked"):setVisible(false)
  end
end

function FCMEditorView:UpdateScaleKey(tick, state)
  if state then
    self.timeline.scales[tick]:getChild("Key"):setVisible(true)
  else
    self.timeline.scales[tick]:getChild("Key"):setVisible(false)
  end
end

function FCMEditorView:UpdateTime(time)
end

function FCMEditorView:UpdateTimeLine(action)
  for i = 1, #self.timeline.scales do
    self:CheckKeyFrame(i, false)
  end
  for k, v in pairs(action) do
    if k ~= "time" then
      self:CheckKeyFrame(tonumber(k), true)
    end
  end
end

function FCMEditorView:UpdateTimeScaleBox(num)
  self:CreateTimeScale(num)
  for i = 1, #self.timeline.scales do
    if i <= num then
      self.timeline.scales[i]:setVisible(true)
    else
      self.timeline.scales[i]:setVisible(false)
    end
  end
end

function FCMEditorView:UpdateBoneBoxPlane(x, y)
end

function FCMEditorView:UpdateBoneBtn(id, bone)
  local btn = self.bones[id]
  local boneName = DefMgr:filterString(bone.name)
  if bone.client_name then
    boneName = DefMgr:filterString(bone.client_name)
  end
  btn:getChild("Name"):setText(boneName)
  if bone.isdownload then
    btn:getChild("DownloadIcon"):setVisible(true)
  else
    btn:getChild("DownloadIcon"):setVisible(false)
  end
  if #bone.children > 0 then
    btn:getChild("ExpandBtn"):setVisible(true)
    if bone.expand then
      btn:getChild("LineVertical"):setVisible(true)
      local lineNum = 1
      
      local function func(bone)
        if bone.expand then
          lineNum = lineNum + bone.descendantsNum + 1
          
          local function func2(child)
            if not child.expand then
              lineNum = lineNum - child.descendantsNum
            else
              for i = 1, #child.children do
                func2(child.children[i])
              end
            end
          end
          
          for i = 1, #bone.children do
            func2(bone.children[i])
          end
        else
          lineNum = lineNum + 1
        end
      end
      
      for i = 1, #bone.children - 1 do
        func(bone.children[i])
      end
      btn:getChild("LineVertical"):setSize(2, lineNum * 51 + (lineNum - 1) * 12)
      btn:getChildByPath("ExpandBtn.Icon"):setSize(14, 4)
      btn:getChildByPath("ExpandBtn.Icon"):setURL("ui://common/icon_minus_white")
    else
      btn:getChild("LineVertical"):setVisible(false)
      btn:getChildByPath("ExpandBtn.Icon"):setSize(21, 21)
      btn:getChildByPath("ExpandBtn.Icon"):setURL("ui://common/icon_add_tool")
    end
  else
    btn:getChild("ExpandBtn"):setVisible(false)
    btn:getChild("LineVertical"):setVisible(false)
  end
  if bone.parent and bone.parent.is_hide ~= true then
    btn:getChild("LineHorizontal"):setVisible(true)
  else
    btn:getChild("LineHorizontal"):setVisible(false)
  end
  if bone.show then
    btn:getChild("Hidden"):setVisible(false)
  else
    btn:getChild("Hidden"):setVisible(true)
    btn:getChild("Hidden"):setGrayed(true)
  end
  local level = bone.level - 1
  if bone.isstandard == true then
    level = bone.s_level - 1
  end
  btn:setSize(self.define.BONE_BTN_SIZE.X - level * self.define.BONE_BTN_X_DIFFERENCE, self.define.BONE_BTN_SIZE.Y)
  self.boneBoxList:setBoundsChangedFlag()
end

function FCMEditorView:UpdateActionBtn(index, clipBoard)
  local scale = self.timeline.scales[index]
  if scale and (scale:getChild("Checked"):isVisible() or scale:getChild("Key"):isVisible()) then
    self.action.forward:setVisible(true)
    self.action.backward:setVisible(true)
    self.action.deleteMore:setVisible(true)
    self.action.insertMore:setVisible(false)
  else
    self.action.forward:setVisible(false)
    self.action.backward:setVisible(false)
    self.action.deleteMore:setVisible(false)
    if clipBoard then
      self.action.insertMore:getChild("icon"):setURL(self.define.iconPathBase .. "icon_ellipsis")
      self.action.insertMore:getChild("icon"):setSize(21, 5)
    else
      self.action.insertMore:getChild("icon"):setURL(self.define.iconPathBase .. "icon_add")
      self.action.insertMore:getChild("icon"):setSize(22, 22)
    end
    self.action.insertMore:setVisible(true)
  end
end

function FCMEditorView:UpdateActionControlBtn(state)
  if state then
    self.action.control:getChild("icon"):setURL(self.define.iconPathBase .. "ico_ani_play")
  else
    self.action.control:getChild("icon"):setURL(self.define.iconPathBase .. "ico_ani_pause")
  end
end

function FCMEditorView:UpdateSelectActionBtn(index)
  if #self.action.selectBtn == 0 then
    return
  end
  self.selectActionBtn:getChild("Name"):setText(self.action.selectBtn[index]:getChild("Name"):getText())
  self.selectActionBtn:getChild("ID"):setText(self.action.selectBtn[index]:getChild("ID"):getText())
  self.saveActorFrame.desc2:setText(GenerateUBBStr(GetS(20397, self.action.selectBtn[index]:getChild("Name"):getText())))
end

function FCMEditorView:UpdateAdjustBox(adjustType, bone, parameterType)
  if bone == nil then
    return
  end
  local indexToShape = {
    {
      bone.offsetPos,
      bone.rotate
    },
    {
      bone.subModelPos,
      bone.subModelRotate
    }
  }
  if adjustType == self.define.adjustEnum.SCALE then
    local scale = bone.scale
    if parameterType == self.define.PARAMETER_TYPE_MODEL then
      scale = bone.subModelScale
    end
    self:SetAdjustBarValue(4, scale, adjustType)
    for i = 1, 3 do
      self.adjust.bar[i]:setVisible(false)
    end
    self.adjust.bar[4]:setVisible(true)
  else
    local key = self.define.KEY_ADJUST[adjustType]
    for i = 1, 3 do
      self.adjust.bar[i]:setVisible(true)
      self.adjust.bar[i]:getChild("Bar"):setUseNewCalpre(true)
      if self.define.ADJUST_LIMIT[adjustType] then
        self.adjust.bar[i]:getChild("Bar"):setMin(self.define.ADJUST_LIMIT[adjustType].MIN)
        self.adjust.bar[i]:getChild("Bar"):setMax(self.define.ADJUST_LIMIT[adjustType].MAX)
      end
      self:SetAdjustBarValue(i, indexToShape[parameterType][adjustType][key[i]], adjustType)
    end
    self.adjust.bar[4]:setVisible(false)
    self.adjust.bkg:setSize(357, 235)
  end
  self:UpdateAdjustBtn(adjustType)
  self:OpenAdjustBox(bone.not_change)
end

function FCMEditorView:UpdateAdjustBar(index, width, value)
  local bar = self.adjust.bar[index]
  bar:getChild("Value"):setText(value)
end

function FCMEditorView:UpdateAdjustBtn(index)
  for i = 1, #self.adjust.btn do
    if i == index then
      self.adjust.btn[i]:getChild("Checked"):setVisible(true)
    else
      self.adjust.btn[i]:getChild("Checked"):setVisible(false)
    end
  end
end

function FCMEditorView:UpdateCurSelectBoneBtn(index)
  for i = 1, #self.bones do
    if i == index then
      self.bones[i]:getChild("Checked"):setVisible(true)
    else
      self.bones[i]:getChild("Checked"):setVisible(false)
      self.bones[i]:getChild("Select"):setVisible(false)
    end
  end
end

function FCMEditorView:UpdateScalesRedDot(index, isShow)
  if isShow then
    self.timeline.scales[index]:getChild("RedDot"):setVisible(true)
  else
    self.timeline.scales[index]:getChild("RedDot"):setVisible(false)
  end
end

function FCMEditorView:UpdateBoneBoxNoneTips(isShow, editType)
  if isShow then
    self.noneBkg:setVisible(true)
    self.noneText:setVisible(true)
    if editType == self.define.EDIT_TYPE_MODEL then
      self.noneText:setText(GetS(12635))
    elseif editType == self.define.EDIT_TYPE_ACTION then
      self.noneText:setText(GetS(12636))
    end
  else
    self.noneBkg:setVisible(false)
    self.noneText:setVisible(false)
  end
end

function FCMEditorView:ShowTips()
  self.tips:setVisible(true)
  if self.tween ~= nil then
    self.tween:kill()
    self.tween = nil
  end
  self.tween = GTween:to(1, 0, 2):setTarget(self.tips, Alpha_TweenPropType):setRepeat(0)
  GetInst("MiniUIComponents"):run(t, "GTweener.onComplete", function()
    self.tween = nil
    self.tips:setVisible(false)
  end)
end

function FCMEditorView:OpenDeleteKeyFrameFrame(bone)
  if bone then
    self.deleteKeyFrame.tick:setVisible(true)
    self.deleteKeyFrame.frame:getChild("Desc"):setText(GetS(12622))
  else
    self.deleteKeyFrame.tick:setVisible(false)
    self.deleteKeyFrame.frame:getChild("Desc"):setText(GetS(12627))
  end
  self.deleteKeyFrame.frame:setVisible(true)
end

function FCMEditorView:CloseDeleteKeyFrameFrame()
  self.deleteKeyFrame.frame:setVisible(false)
end

function FCMEditorView:OpenAdjustBox(not_change)
  self.adjust.frame:setVisible(true)
  self.parameterBtn[1]:setVisible(true)
  self.parameterBtn[2]:setVisible(true)
  if not_change and self.editType == self.define.EDIT_TYPE_MODEL then
    self.parameterBtn[1]:getChild("Gray"):setVisible(true)
  else
    self.parameterBtn[1]:getChild("Gray"):setVisible(false)
  end
end

function FCMEditorView:CloseAdjustBox()
  self.adjust.frame:setVisible(false)
  self.parameterBtn[1]:setVisible(false)
  self.parameterBtn[2]:setVisible(false)
end

function FCMEditorView:OpenNewFrame(isShowTick)
  self.newFrame.title:setText(GetS(12560))
  self.newFrame.name:setPlaceHolder(GetS(12562))
  self.newFrame.name:setText("")
  self.newFrame.modelBtn:getChild("Icon"):setVisible(true)
  self.newFrame.modelBtn:getChild("ModelIcon"):setVisible(false)
  self.newFrame.icon:setVisible(false)
  self.newFrame.desc:setVisible(true)
  if isShowTick then
    self.newFrame.tick:setVisible(true)
  else
    self.newFrame.tick:setVisible(false)
  end
  self.newFrame.frame:setVisible(true)
end

function FCMEditorView:CloseNewFrame()
  self.newFrame.frame:setVisible(false)
end

function FCMEditorView:OpenModifyFrame(bone)
  self.newFrame.title:setText(GetS(12575))
  if bone.isstandard == true and bone.client_name then
    local nameStr = DefMgr:filterString(bone.client_name)
    self.newFrame.name:setText(nameStr)
    if bone.not_change == true then
      self.newFrame.name:setTouchable(false)
      self.newFrame.icon:setVisible(false)
    else
      self.newFrame.name:setTouchable(true)
      self.newFrame.icon:setVisible(true)
    end
  else
    self.newFrame.name:setText(bone.name)
    self.newFrame.icon:setVisible(true)
  end
  self.newFrame.tick:setVisible(false)
  self.newFrame.frame:setVisible(true)
end

function FCMEditorView:OpenMoreFrame(type, clipBoard, isstandard)
  isstandard = isstandard or false
  local a_y = 180
  if isstandard then
    a_y = 300
  end
  local bkgConfig = {
    {x = 182, y = 300},
    {x = 182, y = 180},
    {x = 161, y = 120},
    {x = 161, y = 180},
    {x = 145, y = a_y}
  }
  self.more.bkg:setSize(bkgConfig[type].x, bkgConfig[type].y)
  self.more.frame:getChild("List"):setSize(bkgConfig[type].x, bkgConfig[type].y)
  if type <= 2 then
    self.more.moreList:setPosition(self.pos1.x, self.pos1.y)
  elseif type <= 4 then
    self.more.moreList:setPosition(self.pos2.x, self.pos2.y)
  elseif type == 5 then
    self.more.moreList:setPosition(self.pos3.x, self.pos3.y)
  end
  local typeToKey = {
    "model",
    "move",
    "no",
    "have",
    "action"
  }
  for k, v in pairs(self.more.btns) do
    local isShow
    if k == typeToKey[type] then
      isShow = true
    else
      isShow = false
    end
    for k2, v2 in pairs(v) do
      if isShow then
        v2:setVisible(true)
      else
        v2:setVisible(false)
      end
    end
  end
  if type == 3 or type == 4 then
    self.more.btns.no.paste:setVisible(true)
  end
  if type == 5 and isstandard ~= true then
    self.more.btns.action.save:setVisible(false)
    self.more.btns.action.load:setVisible(false)
  end
  if clipBoard then
    self.more.btns.no.paste:getChild("title"):setColor({
      r = 255,
      g = 255,
      b = 255
    })
    self.more.btns.no.paste:setTouchable(true)
    self.more.btns.action.paste:getChild("title"):setColor({
      r = 255,
      g = 255,
      b = 255
    })
    self.more.btns.action.paste:setTouchable(true)
  else
    self.more.btns.no.paste:getChild("title"):setColor({
      r = 150,
      g = 161,
      b = 157
    })
    self.more.btns.no.paste:setTouchable(false)
    self.more.btns.action.paste:getChild("title"):setColor({
      r = 150,
      g = 161,
      b = 157
    })
    self.more.btns.action.paste:setTouchable(false)
  end
  self.more.frame:setVisible(true)
end

function FCMEditorView:CloseMoreFrame()
  self:HideAllBoneBtnSelect()
  self.more.frame:setVisible(false)
end

function FCMEditorView:CloseSortFrame()
  self:HideAllSortIcon()
  self:HideAllBoneBtnSelect()
  self.more.frame:setVisible(false)
end

function FCMEditorView:OpenDropDownSelectFrame()
  self.selectActionBtn:getChild("Arrow"):setScale(1, -1)
  self.action.dropdown:getChild("popup"):setVisible(true)
end

function FCMEditorView:CloseDropDownSelectFrame()
  self.selectActionBtn:getChild("Arrow"):setScale(1, 1)
  self.action.dropdown:getChild("popup"):setVisible(false)
end

function FCMEditorView:OpenCopyFrame(bone)
  if bone.modelID ~= "" then
    local modelTexture = MiniuiGetModelIconTexture(bone.modelID, -1)
    self.copy.icon:setTexture(modelTexture)
  end
  local boneName = DefMgr:filterString(bone.name)
  self.copy.name:setText(boneName .. "*")
  self.copy.frame:setVisible(true)
end

function FCMEditorView:CloseCopyFrame()
  self.copy.frame:setVisible(false)
end

function FCMEditorView:OpenSaveFrame(isstandard)
  self.save.frame:setVisible(true)
  if isstandard == true then
    self.save.frameName:setText(GetS(20394))
    self.save.groupBtn:setVisible(true)
    self.save.tickBtn:setVisible(true)
    self.save.tick:setVisible(false)
  end
end

function FCMEditorView:CloseSaveFrame()
  self.save.frame:setVisible(false)
  self.save.tips:setVisible(false)
end

function FCMEditorView:OpenSetTimeFrame(time, isstandard)
  self.setTime.name:setPlaceHolder(time)
  self.setTime.frame:setVisible(true)
  if isstandard == true then
    self.setTime.desc:setText(GetS(20448))
  end
end

function FCMEditorView:CloseSetTimeFrame()
  self.setTime.frame:setVisible(false)
end

function FCMEditorView:UpdateCoordInteract(bind, bonename, adjustType, parameterType, obj)
  if bind then
    self.modelView:resetCoord()
    self.modelView:bindCoordInteract(0, bonename)
    local coordtype = adjustType
    if 0 < coordtype then
      if parameterType == self.define.PARAMETER_TYPE_MODEL and obj then
        self.modelView:setCoordPosition(obj.subModelPos.x, obj.subModelPos.y, obj.subModelPos.z)
        self.modelView:setCoordRotationEuler(obj.subModelRotate.pitch, obj.subModelRotate.yaw, obj.subModelRotate.roll)
        self.modelView:setCoordScale(obj.subModelScale, obj.subModelScale, obj.subModelScale)
      end
      self.modelView:setCoordType(coordtype)
    end
  else
    self.modelView:unbindCoordInteract()
  end
end

function FCMEditorView:ShowActorGroupTips()
  if self.save and self.save.tips then
    if self.save.tips:isVisible() then
      self.save.tips:setVisible(false)
    else
      self.save.tips:setVisible(true)
    end
  end
end

function FCMEditorView:ChangeActorGroupTickBtn(bool)
  if self.save and self.save.tick then
    if bool then
      self.save.tick:setVisible(true)
    else
      self.save.tick:setVisible(false)
    end
  end
end

function FCMEditorView:OpenSaveActorFrame()
  self.saveActorFrame.name:setPlaceHolder(GetS(20449))
  self.saveActorFrame.frame:setVisible(true)
  self.saveActorFrame.name:setText("")
end

function FCMEditorView:CloseSaveActorFrame()
  self.saveActorFrame.frame:setVisible(false)
end

function FCMEditorView:DetachModelviewActorbody(ctorBody)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.modelView:detachActorBody(ctorBody)
  else
  end
end
