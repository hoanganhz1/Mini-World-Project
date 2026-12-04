local FullyCustomModelEditorView = Class("FullyCustomModelEditorView", ClassList.UIBaseView)

function FullyCustomModelEditorView:Create(param)
  return ClassList.FullyCustomModelEditorView.new(param)
end

function FullyCustomModelEditorView:Init()
  self.modelView = getglobal("FullyCustomModelEditorModelView")
  self.modelBtn = getglobal("FullyCustomModelEditorModelBtn")
  self.actionBtn = getglobal("FullyCustomModelEditorActionBtn")
  self.selectActionBtn = getglobal("FullyCustomModelEditorActionBoxSelectActionBtn")
  self.newBtn = getglobal("FullyCustomModelEditorNewBtn")
  self.copyBtn = getglobal("FullyCustomModelEditorCopyBtn")
  self.zoomInBtn = getglobal("FullyCustomModelEditorZoomInBtn")
  self.zoomOutBtn = getglobal("FullyCustomModelEditorZoomOutBtn")
  self.boneBoxPlane = getglobal("FullyCustomModelEditorBoneBoxPlane")
  self.textBonesNum = getglobal("FullyCustomModelEditorBonesNum")
  self.parameterBtn = {
    getglobal("FullyCustomModelEditorBoneParameterBtn"),
    getglobal("FullyCustomModelEditorModelParameterBtn")
  }
  self.viewBtn = getglobal("FullyCustomModelEditorViewBtn")
  self.noneBkg = getglobal("FullyCustomModelEditorBoneBoxNoneBkg")
  self.noneText = getglobal("FullyCustomModelEditorBoneBoxNoneText")
  self.tips = getglobal("FullyCustomModelEditorTips")
  getglobal("FullyCustomModelEditorBoneBoxBkg"):SetBlendAlpha(0.9)
  getglobal("FullyCustomModelEditorAdjustBoxMoveBtnChecked"):SetBlendAlpha(0.4)
  getglobal("FullyCustomModelEditorAdjustBoxRotateBtnChecked"):SetBlendAlpha(0.4)
  getglobal("FullyCustomModelEditorAdjustBoxScaleBtnChecked"):SetBlendAlpha(0.4)
  self.newFrame = {
    frame = getglobal("FullyCustomModelEditorNewFrame"),
    title = getglobal("FullyCustomModelEditorNewFrameTitleName"),
    name = getglobal("FullyCustomModelEditorNewFrameNameEdit"),
    icon = getglobal("FullyCustomModelEditorNewFrameModifyIcon"),
    desc = getglobal("FullyCustomModelEditorNewFrameSelectModelBtnDesc"),
    modelBtn = getglobal("FullyCustomModelEditorNewFrameSelectModelBtn"),
    tick = getglobal("FullyCustomModelEditorNewFrameTick")
  }
  self.adjust = {
    frame = getglobal("FullyCustomModelEditorAdjustBox"),
    btn = {
      getglobal("FullyCustomModelEditorAdjustBoxMoveBtn"),
      getglobal("FullyCustomModelEditorAdjustBoxRotateBtn"),
      getglobal("FullyCustomModelEditorAdjustBoxScaleBtn")
    },
    bar = {
      getglobal("FullyCustomModelEditorAdjustBoxX"),
      getglobal("FullyCustomModelEditorAdjustBoxY"),
      getglobal("FullyCustomModelEditorAdjustBoxZ"),
      getglobal("FullyCustomModelEditorAdjustBoxS")
    },
    bkg = getglobal("FullyCustomModelEditorAdjustBoxBkg")
  }
  self.action = {
    frame = getglobal("FullyCustomModelEditorActionBox"),
    setTime = getglobal("FullyCustomModelEditorActionBoxSetTimeBtn"),
    control = getglobal("FullyCustomModelEditorActionBoxControlBtn"),
    last = getglobal("FullyCustomModelEditorActionBoxLastBtn"),
    next = getglobal("FullyCustomModelEditorActionBoxNextBtn"),
    loop = getglobal("FullyCustomModelEditorActionBoxLoopBtn"),
    forward = getglobal("FullyCustomModelEditorActionBoxForwardBtn"),
    backward = getglobal("FullyCustomModelEditorActionBoxBackwardBtn"),
    insertMore = getglobal("FullyCustomModelEditorActionBoxInsertMoreBtn"),
    deleteMore = getglobal("FullyCustomModelEditorActionBoxDeleteMoreBtn"),
    dropdown = getglobal("FullyCustomModelEditorDropDownSelect"),
    selectBtn = {}
  }
  self.more = {
    frame = getglobal("FullyCustomModelEditorMoreFrame"),
    bkg = getglobal("FullyCustomModelEditorMoreFrameBkg"),
    btns = {
      model = {
        new = getglobal("FullyCustomModelEditorMoreFrameNewBtn"),
        modify = getglobal("FullyCustomModelEditorMoreFrameModifyBtn"),
        sort = getglobal("FullyCustomModelEditorMoreFrameSortBtn"),
        hide = getglobal("FullyCustomModelEditorMoreFrameHideBtn"),
        delete = getglobal("FullyCustomModelEditorMoreFrameDeleteBtn")
      },
      move = {
        moveSame = getglobal("FullyCustomModelEditorMoreFrameMoveSameLevelBtn"),
        moveChild = getglobal("FullyCustomModelEditorMoreFrameMoveChildLevelBtn"),
        cancel = getglobal("FullyCustomModelEditorMoreFrameCancelBtn")
      },
      no = {
        insert = getglobal("FullyCustomModelEditorMoreFrameInsertKeyFrameBtn"),
        paste = getglobal("FullyCustomModelEditorMoreFramePasteKeyFrameBtn")
      },
      have = {
        copy = getglobal("FullyCustomModelEditorMoreFrameCopyKeyFrameBtn"),
        paste = getglobal("FullyCustomModelEditorMoreFramePasteKeyFrameBtn"),
        delete = getglobal("FullyCustomModelEditorMoreFrameDeleteKeyFrameBtn")
      },
      action = {
        copy = getglobal("FullyCustomModelEditorMoreFrameCopyActionBtn"),
        paste = getglobal("FullyCustomModelEditorMoreFramePasteActionBtn"),
        clear = getglobal("FullyCustomModelEditorMoreFrameClearActionBtn"),
        save = getglobal("FullyCustomModelEditorMoreFrameSaveActionBtn"),
        load = getglobal("FullyCustomModelEditorMoreFrameLoadActionBtn")
      }
    }
  }
  self.timeline = {
    plane = getglobal("FullyCustomModelEditorActionBoxTimelineTimeScaleBoxPlane"),
    pointer = getglobal("FullyCustomModelEditorActionBoxTimelineTimeScaleBoxTimePointer"),
    pointerBar = getglobal("FullyCustomModelEditorActionBoxTimelineTimePointerBar"),
    scales = {},
    box = getglobal("FullyCustomModelEditorActionBoxTimelineTimeScaleBox")
  }
  self.copy = {
    frame = getglobal("FullyCustomModelEditorCopyFrame"),
    name = getglobal("FullyCustomModelEditorCopyFrameNameEdit"),
    tickBtn = {
      getglobal("FullyCustomModelEditorCopyFrameMirrorXBtn"),
      getglobal("FullyCustomModelEditorCopyFrameMirrorYBtn"),
      getglobal("FullyCustomModelEditorCopyFrameMirrorZBtn"),
      getglobal("FullyCustomModelEditorCopyFrameAssociateBtn")
    },
    icon = getglobal("FullyCustomModelEditorCopyFrameSelectModelBtnIcon")
  }
  self.save = {
    frame = getglobal("FullyCustomModelEditorSaveFrame"),
    name = getglobal("FullyCustomModelEditorSaveFrameNameEdit"),
    desc = getglobal("FullyCustomModelEditorSaveFrameDescEdit"),
    typeBtn = {
      getglobal("FullyCustomModelEditorSaveFrameTypeBtn1"),
      getglobal("FullyCustomModelEditorSaveFrameTypeBtn2"),
      getglobal("FullyCustomModelEditorSaveFrameTypeBtn3")
    },
    explanation = getglobal("FullyCustomModelEditorSaveFrameExplanation"),
    frameName = getglobal("FullyCustomModelEditorSaveFrameTitleName"),
    tips = getglobal("FullyCustomModelEditorSaveFrameActorGroupTips"),
    tickBtn = getglobal("FullyCustomModelEditorSaveFrameActorGroupTickBtn"),
    tick = getglobal("FullyCustomModelEditorSaveFrameActorGroupTickBtnTick"),
    groupBtn = getglobal("FullyCustomModelEditorSaveFrameActorGroupBtn")
  }
  self.setTime = {
    frame = getglobal("FullyCustomModelEditorSetTimeFrame"),
    name = getglobal("FullyCustomModelEditorSetTimeFrameNameEdit"),
    desc = getglobal("FullyCustomModelEditorSetTimeFrameDesc")
  }
  self:GetChild("Text", getglobal("FullyCustomModelEditorSetTimeFrameConfirmBtn")):SetText(GetS(12555))
  self.deleteKeyFrame = {
    frame = getglobal("FullyCustomModelEditorDeleteKeyFrameFrame"),
    desc = getglobal("FullyCustomModelEditorDeleteKeyFrameFrameDesc"),
    tick = getglobal("FullyCustomModelEditorDeleteKeyFrameFrameTickBtn")
  }
  self.deleteKeyFrame.desc:SetText(GetS(12622))
  self.bones = {}
  self.saveActorFrame = {
    frame = getglobal("FullyCustomModelEditorSaveActorFrame"),
    name = getglobal("FullyCustomModelEditorSaveActorFrameNameEdit"),
    desc1 = getglobal("FullyCustomModelEditorSaveActorFrameDesc"),
    desc2 = getglobal("FullyCustomModelEditorSaveActorFrameDesc2")
  }
  self.typeFlag = getglobal("FullyCustomModelEditorTypeFlag")
  self:GetChild("Icon", self.adjust.btn[1]):SetTexUV("ico_bind_move_white")
  self:GetChild("Icon", self.adjust.btn[2]):SetTexUV("ico_bind_rotate_white")
  self:GetChild("Icon", self.adjust.btn[3]):SetTexUV("ico_bind_resize_white")
  self:GetChild("Name", self.adjust.bar[1]):SetText("X")
  self:GetChild("Name", self.adjust.bar[1]):SetTextColor(35, 177, 77)
  self:GetChild("Value", self.adjust.bar[1]):SetText("0")
  self:GetChild("Value", self.adjust.bar[1]):SetTextColor(35, 177, 77)
  self:GetChild("Name", self.adjust.bar[2]):SetText("Y")
  self:GetChild("Name", self.adjust.bar[2]):SetTextColor(237, 27, 36)
  self:GetChild("Value", self.adjust.bar[2]):SetText("0")
  self:GetChild("Value", self.adjust.bar[2]):SetTextColor(237, 27, 36)
  self:GetChild("Name", self.adjust.bar[3]):SetText("Z")
  self:GetChild("Name", self.adjust.bar[3]):SetTextColor(54, 103, 193)
  self:GetChild("Value", self.adjust.bar[3]):SetText("0")
  self:GetChild("Value", self.adjust.bar[3]):SetTextColor(54, 103, 193)
  self:GetChild("Name", self.adjust.bar[4]):SetText("S")
  self:GetChild("Name", self.adjust.bar[4]):SetTextColor(35, 177, 77)
  self:GetChild("Value", self.adjust.bar[4]):SetText("0")
  self:GetChild("Value", self.adjust.bar[4]):SetTextColor(35, 177, 77)
  self.adjust.bkg:SetBlendAlpha(0.5)
  self:GetChild("Icon", self.action.control):SetTexUV("ico_ani_play")
  self:GetChild("Icon", self.action.control):SetSize(18, 17)
  self:GetChild("Icon", self.action.last):SetTexUV("ico_ani_previous")
  self:GetChild("Icon", self.action.last):SetSize(22, 17)
  self:GetChild("Icon", self.action.next):SetTexUV("ico_ani_next")
  self:GetChild("Icon", self.action.next):SetSize(22, 17)
  self:GetChild("Icon", self.action.loop):SetTexUV("ico_ani_loop")
  self:GetChild("Icon", self.action.loop):SetSize(28, 25)
  self:GetChild("Icon", self.action.forward):SetTexUV("icon_swap_upward")
  self:GetChild("Icon", self.action.forward):SetSize(25, 18)
  self:GetChild("Icon", self.action.forward):SetAngle(-90)
  self:GetChild("Icon", self.action.backward):SetTexUV("icon_swap_upward")
  self:GetChild("Icon", self.action.backward):SetSize(25, 18)
  self:GetChild("Icon", self.action.backward):SetAngle(90)
  self:GetChild("Normal", self.zoomInBtn):SetBlendAlpha(0.3)
  self:GetChild("Normal", self.zoomOutBtn):SetBlendAlpha(0.3)
  self:GetChild("Normal", self.viewBtn):SetBlendAlpha(0.3)
  self:GetChild("Bar", self.adjust.bar[4]):SetMaxValue(self.define.ADJUST_LIMIT[3].MAX)
  self:GetChild("Bar", self.adjust.bar[4]):SetMinValue(self.define.ADJUST_LIMIT[3].MIN)
  self:GetChild("Bar", self.adjust.bar[4]):SetValueStep(0.1)
  self:GetChild("Checked", self.copyBtn):Show()
  self:GetChild("Text", self.more.btns.model.new):SetText(GetS(12560))
  self:GetChild("Text", self.more.btns.model.modify):SetText(GetS(12570))
  self:GetChild("Text", self.more.btns.model.sort):SetText(GetS(12571))
  self:GetChild("Text", self.more.btns.model.delete):SetText(GetS(12574))
  self:GetChild("Text", self.more.btns.move.moveSame):SetText(GetS(12577))
  self:GetChild("Text", self.more.btns.move.moveChild):SetText(GetS(12578))
  self:GetChild("Text", self.more.btns.move.cancel):SetText(GetS(12582))
  self:GetChild("Text", self.more.btns.no.insert):SetText(GetS(12629))
  self:GetChild("Text", self.more.btns.no.paste):SetText(GetS(12631))
  self:GetChild("Text", self.more.btns.have.copy):SetText(GetS(12630))
  self:GetChild("Text", self.more.btns.have.delete):SetText(GetS(12632))
  self:GetChild("Text", self.more.btns.action.copy):SetText(GetS(12686))
  self:GetChild("Text", self.more.btns.action.paste):SetText(GetS(12687))
  self:GetChild("Text", self.more.btns.action.clear):SetText(GetS(12688))
  self:GetChild("Text", self.more.btns.action.save):SetText(GetS(20396))
  self:GetChild("Text", self.more.btns.action.load):SetText(GetS(20395))
  self:GetChild("Tick", self.copy.tickBtn[4]):Show()
  self:GetChild("Desc", self.copy.tickBtn[4]):SetText(GetS(12568))
  self:GetChild("Desc", self.copy.tickBtn[1]):SetText("X")
  self:GetChild("Desc", self.copy.tickBtn[2]):SetText("Y")
  self:GetChild("Desc", self.copy.tickBtn[3]):SetText("Z")
  getglobal("FullyCustomModelEditorNewFrameConfirmBtnText"):SetText(GetS(12555))
  getglobal("FullyCustomModelEditorCopyFrameConfirmBtnText"):SetText(GetS(12555))
  self:GetChild("Name", self.save.typeBtn[1]):SetText(GetS(12595))
  self:GetChild("Name", self.save.typeBtn[2]):SetText(GetS(12596))
  self:GetChild("Name", self.save.typeBtn[3]):SetText(GetS(12597))
  getglobal("FullyCustomModelEditorSaveFrameConfirmBtnText"):SetText(GetS(12555))
  self.save.groupBtn:SetText(GetS(20393), 55, 54, 49)
  self:GetChild("Icon", self.parameterBtn[1]):SetTexUV("ico_bone")
  self:GetChild("Icon", self.parameterBtn[2]):SetTexUV("ico_model_block")
  self:GetChild("Name", self.parameterBtn[1]):SetText(GetS(12618))
  self:GetChild("Name", self.parameterBtn[2]):SetText(GetS(12619))
  getglobal("FullyCustomModelEditorSaveActorFrameConfirmBtnText"):SetText(GetS(3010))
  getglobal("FullyCustomModelEditorSaveActorFrameCancelBtnText"):SetText(GetS(3018))
  getglobal("FullyCustomModelEditorHelpFrameTitleName"):SetText(GetS(12637))
  getglobal("FullyCustomModelEditorHelpFrameBoxContent"):SetText(GetS(12638), 61, 69, 70)
  local lines = getglobal("FullyCustomModelEditorHelpFrameBoxContent"):GetTextLines()
  local y = lines * 26
  if y < 410 then
    y = 410
  end
  getglobal("FullyCustomModelEditorHelpFrameBoxContent"):SetSize(890, y)
  getglobal("FullyCustomModelEditorHelpFrameBoxPlane"):SetSize(890, y)
  if self.save.tips then
    self:GetChild("Text", self.save.tips):SetText(GetS(20391))
  end
end

function FullyCustomModelEditorView:Refresh()
  local isstandard = false
  for i = 1, #self.bones do
    self:GetChild("Checked", self.bones[i]):Hide()
    self:EnableMoreBtn(i)
  end
  self:ChangeEditType(self.define.EDIT_TYPE_MODEL)
  self:SetCopyBtnGray(true)
  self:CloseAdjustBox()
  self.newFrame.frame:Hide()
  self.save.frame:Hide()
  self.copy.frame:Hide()
  self.more.frame:Hide()
  self.typeFlag:Hide()
  for i = 1, #self.timeline.scales do
    self:CheckKeyFrame(i, false)
  end
  if GetClientInfo():GetAppId() == 999 then
    getglobal("FullyCustomModelEditorSaveExampleBtn"):Show()
  else
    getglobal("FullyCustomModelEditorSaveExampleBtn"):Hide()
  end
  self:HideAllSortIcon()
  self:UpdateBoneBoxNoneTips(false)
  self:HideAllTimeLineRedDot()
  self:HideAllBoneBtnSelect()
  self.save.frameName:SetText(GetS(12567))
  self.setTime.desc:SetText(GetS(12586))
  self.save.groupBtn:Hide()
  self.save.tickBtn:Hide()
  self.save.tick:Hide()
  self.save.tips:Hide()
end

function FullyCustomModelEditorView:ShowBoneBtnSelect(index)
  self:GetChild("Select", self.bones[index]):Show()
end

function FullyCustomModelEditorView:HideBoneBtnSelect(index)
  self:GetChild("Select", self.bones[index]):Hide()
end

function FullyCustomModelEditorView:HideAllBoneBtnSelect()
  for i = 1, #self.bones do
    self:GetChild("Select", self.bones[i]):Hide()
  end
end

function FullyCustomModelEditorView:HideAllTimeLineRedDot()
  for i = 1, #self.timeline.scales do
    self:GetChild("RedDot", self.timeline.scales[i]):Hide()
  end
end

function FullyCustomModelEditorView:CheckLoopBtn(check)
  if check then
    self:GetChild("Checked", self.action.loop):Hide()
  else
    self:GetChild("Checked", self.action.loop):Show()
  end
end

function FullyCustomModelEditorView:SetGrayModelParameterBtn(state, not_change)
  local btn = self.parameterBtn[self.define.PARAMETER_TYPE_MODEL]
  local btn2 = self.parameterBtn[self.define.PARAMETER_TYPE_BONE]
  if state then
    self:GetChild("Gray", btn):Show()
  else
    self:GetChild("Gray", btn):Hide()
  end
  if not_change then
    self:GetChild("Gray", btn2):Show()
  else
    self:GetChild("Gray", btn2):Hide()
  end
end

function FullyCustomModelEditorView:SetNewFrameModelIcon(filename, modelType)
  SetModelIcon(self:GetChild("ModelIcon", self.newFrame.modelBtn), filename, modelType)
  self:GetChild("Icon", self.newFrame.modelBtn):Hide()
  self:GetChild("ModelIcon", self.newFrame.modelBtn):Show()
end

function FullyCustomModelEditorView:SetCopyFrameModelIcon(filename, modelType)
  SetModelIcon(self.copy.icon, filename, modelType)
  self.copy.icon:Show()
end

function FullyCustomModelEditorView:SetViewBtnIcon(uv)
  self:GetChild("Icon", self.viewBtn):SetTexUV(uv)
end

function FullyCustomModelEditorView:ChooseSaveFrameTypeBtn(index)
  for i = 1, #self.save.typeBtn do
    if index == i then
      self:GetChild("Checked", self.save.typeBtn[i]):Show()
    else
      self:GetChild("Checked", self.save.typeBtn[i]):Hide()
    end
  end
end

function FullyCustomModelEditorView:CheckCopyFrameTickBtn(index)
  local tick = self:GetChild("Tick", self.copy.tickBtn[index])
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function FullyCustomModelEditorView:CheckDeleteKeyFrameTickBtn()
  local tick = self:GetChild("Tick", self.deleteKeyFrame.tick)
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function FullyCustomModelEditorView:CheckNewFrameTickBtn()
  local tick = self:GetChild("Tick", self.newFrame.tick)
  if tick:IsShown() then
    tick:Hide()
  else
    tick:Show()
  end
end

function FullyCustomModelEditorView:SetCopyBtnGray(state)
  if state then
    self:GetChild("Checked", self.copyBtn):Show()
  else
    self:GetChild("Checked", self.copyBtn):Hide()
  end
end

function FullyCustomModelEditorView:CheckKeyFrame(index, check)
  if check then
    self:GetChild("Checked", self.timeline.scales[index]):Show()
  else
    self:GetChild("Checked", self.timeline.scales[index]):Hide()
    self:GetChild("Key", self.timeline.scales[index]):Hide()
  end
end

function FullyCustomModelEditorView:SelectKeyFrame(index)
  for i = 1, #self.timeline.scales do
    if i == index then
      local checked = self:GetChild("Checked", self.timeline.scales[i])
      if checked:IsShown() then
        checked:Hide()
        self:GetChild("Key", self.timeline.scales[i]):Show()
      end
    else
      local key = self:GetChild("Key", self.timeline.scales[i])
      if key:IsShown() then
        key:Hide()
        self:GetChild("Checked", self.timeline.scales[i]):Show()
      end
    end
  end
end

function FullyCustomModelEditorView:InitModelView(actorBody)
  self.modelView:setActorPosition(0, 30, 0)
  self.modelView:setCameraAngle(0, 0, 0)
  self.modelView:setCameraPosition(0, 1000, -5000)
  if actorBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.modelView:attachActorBody(actorBody)
    else
      actorBody:attachUIModelView(self.modelView)
    end
  end
end

function FullyCustomModelEditorView:ShowAllSortIcon(index)
  for i = 1, #self.bones do
    if i == index then
      self:GetChild("SortIcon", self.bones[i]):Show()
      self:GetChild("SortBkg", self.bones[i]):Show()
    else
      self:GetChild("SortIcon", self.bones[i]):Hide()
      self:GetChild("SortBkg", self.bones[i]):Show()
    end
    self:GetChild("MoreBtn", self.bones[i]):Hide()
  end
end

function FullyCustomModelEditorView:DisableMoreBtn(index)
  self:GetChild("MoreBtn", self.bones[index]):Disable()
end

function FullyCustomModelEditorView:EnableMoreBtn(index)
  self:GetChild("MoreBtn", self.bones[index]):Enable()
end

function FullyCustomModelEditorView:HideAllSortIcon()
  for i = 1, #self.bones do
    self:GetChild("SortIcon", self.bones[i]):Hide()
    self:GetChild("SortBkg", self.bones[i]):Hide()
    self:GetChild("MoreBtn", self.bones[i]):Show()
  end
end

function FullyCustomModelEditorView:ChangeEditType(type)
  local show, hide
  self.editType = type
  if type == self.define.EDIT_TYPE_MODEL then
    self.action.frame:Hide()
    show = self.modelBtn
    hide = self.actionBtn
  else
    self.action.frame:Show()
    show = self.actionBtn
    hide = self.modelBtn
  end
  self:GetChild("Checked", show):Show()
  self:GetChild("Name", show):SetTextColor(255, 135, 26)
  self:GetChild("Checked", hide):Hide()
  self:GetChild("Name", hide):SetTextColor(142, 135, 120)
end

function FullyCustomModelEditorView:SetMoreFrameHideBtnText(text)
  self:GetChild("Text", self.more.btns.model.hide):SetText(text)
end

function FullyCustomModelEditorView:GetAdjustBarValueData(index)
  local bar = self.adjust.bar[index]
  return {
    value = self:GetChild("Bar", bar):GetValue(),
    step = self:GetChild("Bar", bar):GetValueStep()
  }
end

function FullyCustomModelEditorView:SetAdjustBarValue(barIndex, value)
  local bar = self.adjust.bar[barIndex]
  self:GetChild("Bar", bar):SetValue(value)
  local v, _ = math.modf(value)
  if barIndex == self.define.INDEX_ADJUST_BAR_S then
    v = value - value % 0.1
  end
  self:GetChild("Value", bar):SetText(v)
end

function FullyCustomModelEditorView:GetBoneBtnName(index)
  if self.bones[index] then
    return self.bones[index]:GetText()
  end
  return nil
end

function FullyCustomModelEditorView:GetBoneBtnLevel(index)
  if not self.bones[index] then
    return nil
  end
  local x = self.bones[index]:GetWidth()
  return (self.define.BONE_BTN_SIZE.X - x) / self.define.BONE_BTN_X_DIFFERENCE + 1
end

function FullyCustomModelEditorView:HideExtraBoneBtn(bonesNum)
  for i = bonesNum + 1, #self.bones do
    self.bones[i]:Hide()
  end
end

function FullyCustomModelEditorView:HideAllMoreBtn()
  for i = 1, #self.bones do
    self:HideMoreBtn(i)
  end
end

function FullyCustomModelEditorView:ShowAllMoreBtn()
  for i = 1, #self.bones do
    self:ShowMoreBtn(i)
  end
end

function FullyCustomModelEditorView:ShowMoreBtn(index)
  self:GetChild("MoreBtn", self.bones[index]):Show()
end

function FullyCustomModelEditorView:HideMoreBtn(index)
  self:GetChild("MoreBtn", self.bones[index]):Hide()
end

function FullyCustomModelEditorView:ShowNewBtn()
  self.newBtn:Show()
end

function FullyCustomModelEditorView:HideNewBtn()
  self.newBtn:Hide()
end

function FullyCustomModelEditorView:ShowCopyBtn()
  self.copyBtn:Show()
end

function FullyCustomModelEditorView:HideCopyBtn()
  self.copyBtn:Hide()
end

function FullyCustomModelEditorView:ShowBoneBtn(id)
  self.bones[id]:Show()
end

function FullyCustomModelEditorView:HideBoneBtn(id)
  self.bones[id]:Hide()
end

function FullyCustomModelEditorView:ReverseBoneBtn(id)
  local ui_hidden = self:GetChild("Hidden", self.bones[id])
  if ui_hidden:IsShown() then
    ui_hidden:Hide()
  else
    ui_hidden:Show()
  end
end

function FullyCustomModelEditorView:CreateBoneBtn(num)
  if num <= #self.bones then
    return
  end
  for i = #self.bones + 1, num do
    local bone = UIFrameMgr:CreateFrameByTemplate("Button", "FullyCustomModelEditorBoneBoxBoneBtn" .. i, "FullyCustomModelEditorBoneBtnTemplate", "FullyCustomModelEditorBoneBox")
    if bone then
      table.insert(self.bones, bone)
      bone:SetClientID(i)
      bone:Hide()
    end
  end
end

function FullyCustomModelEditorView:CreateTimeScale(num)
  if num <= #self.timeline.scales then
    return
  end
  for i = #self.timeline.scales + 1, num do
    local scale = UIFrameMgr:CreateFrameByTemplate("Frame", "FullyCustomModelEditorActionBoxTimelineTimeScaleBoxScale" .. i, "FullyCustomModelEditorTimeScaleBoxScaleTemplate", "FullyCustomModelEditorActionBoxTimelineTimeScaleBox")
    if scale then
      table.insert(self.timeline.scales, scale)
      scale:SetClientID(i)
      if (i - 1) % 10 == 0 then
        self:GetChild("Name", scale):SetText(i - 1)
      else
        self:GetChild("Name", scale):SetText("")
      end
      if (i - 1) % 5 == 0 then
        self:GetChild("LineVertical", scale):SetSize(2, 16)
      else
        self:GetChild("LineVertical", scale):SetSize(2, 11)
      end
      if i == 1 then
        scale:SetPoint("left", "FullyCustomModelEditorActionBoxTimelineTimeScaleBoxPlane", "left", 6, 0)
      else
        scale:SetPoint("left", self.timeline.scales[i - 1]:GetName(), "right", 3, 0)
      end
    end
  end
  if 29 < num then
    self.timeline.plane:SetSize(518 + (num - 29) * 17, 100)
  else
    self.timeline.plane:SetSize(518, 100)
  end
end

function FullyCustomModelEditorView:CreateDropDownSelectBtn(num)
  self.action.selectBtn = {}
  for i = #self.action.selectBtn + 1, num do
    if self.define.actionConfig[i] then
      local selectBtn = UIFrameMgr:CreateFrameByTemplate("Button", "FullyCustomModelEditorDropDownSelectBoxBtn" .. i, "FullyCustomModelEditorDropDownSelectBtnTemplate", "FullyCustomModelEditorDropDownSelectBox")
      if selectBtn then
        table.insert(self.action.selectBtn, selectBtn)
        selectBtn:SetClientID(i)
        selectBtn:Show()
        self:GetChild("Name", selectBtn):SetText(self.define.actionConfig[i].name)
        self:GetChild("ID", selectBtn):SetText(self.define.actionConfig[i].id)
        if i == 1 then
          selectBtn:SetPoint("top", "FullyCustomModelEditorDropDownSelectBoxPlane", "top", 0, 0)
        else
          selectBtn:SetPoint("top", self.action.selectBtn[i - 1]:GetName(), "bottom", 0, 0)
        end
      end
    elseif HasUIFrame("FullyCustomModelEditorDropDownSelectBoxBtn" .. i) then
      local btnUI = getglobal("FullyCustomModelEditorDropDownSelectBoxBtn" .. i)
      btnUI:Hide()
    end
  end
  local frameHeight = 53 * #self.action.selectBtn
  self:GetChild("Bkg", self.action.dropdown):SetSize(326, math.min(frameHeight, 477))
  self:GetChild("Box", self.action.dropdown):SetSize(326, math.min(frameHeight, 477))
  self:GetChild("BoxPlane", self.action.dropdown):SetSize(326, frameHeight)
end

function FullyCustomModelEditorView:GetDeleteKeyFrameFrameData()
  return {
    tick = self:GetChild("Tick", self.deleteKeyFrame.tick):IsShown(),
    hasTick = self.deleteKeyFrame.tick:IsShown()
  }
end

function FullyCustomModelEditorView:GetNewFrameData()
  return {
    name = self.newFrame.name:GetText(),
    tick = self:GetChild("Tick", self.newFrame.tick):IsShown()
  }
end

function FullyCustomModelEditorView:GetSetTimeFrameData()
  return {
    name = self.setTime.name:GetText()
  }
end

function FullyCustomModelEditorView:GetSaveFrameData()
  local type
  for i = 1, #self.save.typeBtn do
    if self:GetChild("Checked", self.save.typeBtn[i]):IsShown() then
      type = i
      break
    end
  end
  return {
    name = self.save.name:GetText(),
    desc = self.save.desc:GetText(),
    type = type
  }
end

function FullyCustomModelEditorView:GetCopyFrameData()
  return {
    tick = {
      self:GetChild("Tick", self.copy.tickBtn[1]):IsShown(),
      self:GetChild("Tick", self.copy.tickBtn[2]):IsShown(),
      self:GetChild("Tick", self.copy.tickBtn[3]):IsShown(),
      self:GetChild("Tick", self.copy.tickBtn[4]):IsShown()
    },
    name = self.copy.name:GetText()
  }
end

function FullyCustomModelEditorView:GetSaveActorFrameData()
  return {
    name = self.saveActorFrame.name:GetText() or GetS(20449)
  }
end

function FullyCustomModelEditorView:UpdateParameterBtn(index)
  for i = 1, #self.parameterBtn do
    if i == index then
      self:GetChild("Checked", self.parameterBtn[i]):Show()
    else
      self:GetChild("Checked", self.parameterBtn[i]):Hide()
    end
  end
end

function FullyCustomModelEditorView:UpdateTextBonesNum(num)
  local text = GetS(12533)
  if num >= self.define.MAX_BONE then
    text = text .. ":" .. "#cfa1e1e" .. num .. "#n/" .. self.define.MAX_BONE
  else
    text = text .. ":" .. "#c46c80a" .. num .. "#n/" .. self.define.MAX_BONE
  end
  self.textBonesNum:SetText(text)
end

function FullyCustomModelEditorView:UpdateRedDot(keyFrame, map)
  for i = 1, #self.bones do
    self:GetChild("RedDot", self.bones[i]):Hide()
  end
  if map and keyFrame then
    for k, v in pairs(keyFrame) do
      if map[v.name] then
        self:GetChild("RedDot", self.bones[map[v.name].id]):Show()
      end
    end
  end
end

function FullyCustomModelEditorView:UpdateTimePlane(index)
  local scale = self.timeline.scales[index]
  local boxLeft = self.timeline.box:GetRealLeft()
  local boxRight = self.timeline.box:GetRealRight()
  local scaleLeft = scale:GetRealLeft()
  local scaleRight = scale:GetRealRight()
  if boxLeft > scaleLeft then
    self.timeline.box:setCurOffsetX(self.timeline.box:getCurOffsetX() + boxLeft - scaleLeft)
  elseif boxRight < scaleRight then
    self.timeline.box:setCurOffsetX(self.timeline.box:getCurOffsetX() + boxRight - scaleRight)
  end
end

function FullyCustomModelEditorView:UpdateTimePointer(index)
  self.timeline.pointer:SetPoint("top", self.timeline.scales[index]:GetName(), "top", 0, 11)
end

function FullyCustomModelEditorView:UpdateSetTimeBtn(time)
  self:GetChild("Num", self.action.setTime):SetText(string.format("%d" .. GetS(12584), time))
end

function FullyCustomModelEditorView:UpdateScaleChecked(tick, state)
  if state then
    self:GetChild("Checked", self.timeline.scales[tick]):Show()
  else
    self:GetChild("Checked", self.timeline.scales[tick]):Hide()
  end
end

function FullyCustomModelEditorView:UpdateScaleKey(tick, state)
  if state then
    self:GetChild("Key", self.timeline.scales[tick]):Show()
  else
    self:GetChild("Key", self.timeline.scales[tick]):Hide()
  end
end

function FullyCustomModelEditorView:UpdateTime(time)
end

function FullyCustomModelEditorView:UpdateTimeLine(action)
  for i = 1, #self.timeline.scales do
    self:CheckKeyFrame(i, false)
  end
  for k, v in pairs(action) do
    if k ~= "time" then
      self:CheckKeyFrame(tonumber(k), true)
    end
  end
end

function FullyCustomModelEditorView:UpdateTimeScaleBox(num)
  self:CreateTimeScale(num)
  for i = 1, #self.timeline.scales do
    if i <= num then
      self.timeline.scales[i]:Show()
    else
      self.timeline.scales[i]:Hide()
    end
  end
end

function FullyCustomModelEditorView:UpdateBoneBoxPlane(x, y)
  self.boneBoxPlane:SetSize(x, y)
end

function FullyCustomModelEditorView:UpdateBoneBtn(id, bone)
  local btn = self.bones[id]
  local boneName = DefMgr:filterString(bone.name, false)
  if bone.client_name then
    boneName = DefMgr:filterString(bone.client_name, false)
  end
  self:GetChild("Name", btn):SetText(boneName)
  if bone.isdownload then
    self:GetChild("DownloadIcon", btn):Show()
  else
    self:GetChild("DownloadIcon", btn):Hide()
  end
  if #bone.children > 0 then
    self:GetChild("Name", btn):SetPoint("left", btn:GetName(), "left", self.define.NAME_TO_EXPAND_BTN, 0)
    self:GetChild("ExpandBtn", btn):Show()
    if bone.expand then
      self:GetChild("LineVertical", btn):Show()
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
      self:GetChild("LineVertical", btn):SetSize(2, lineNum * 51 + (lineNum - 1) * 12)
      self:GetChild("ExpandBtnIcon", btn):SetSize(14, 4)
      self:GetChild("ExpandBtnIcon", btn):SetTexUV("icon_minus_white")
    else
      self:GetChild("LineVertical", btn):Hide()
      self:GetChild("ExpandBtnIcon", btn):SetSize(21, 21)
      self:GetChild("ExpandBtnIcon", btn):SetTexUV("icon_add_tool")
    end
  else
    self:GetChild("ExpandBtn", btn):Hide()
    self:GetChild("Name", btn):SetPoint("left", btn:GetName(), "left", 27, 0)
    self:GetChild("LineVertical", btn):Hide()
  end
  if bone.parent and bone.parent.is_hide ~= true then
    self:GetChild("LineHorizontal", btn):Show()
  else
    self:GetChild("LineHorizontal", btn):Hide()
  end
  if bone.show then
    self:GetChild("Hidden", btn):Hide()
  else
    self:GetChild("Hidden", btn):Show()
  end
  local level = bone.level - 1
  if bone.isstandard == true then
    level = bone.s_level - 1
  end
  btn:SetSize(self.define.BONE_BTN_SIZE.X - level * self.define.BONE_BTN_X_DIFFERENCE, self.define.BONE_BTN_SIZE.Y)
  btn:SetPoint("topright", "FullyCustomModelEditorBoneBoxPlane", "topright", self.define.BONE_BTN_X_TO_PLANE, bone.offsetY)
end

function FullyCustomModelEditorView:UpdateActionBtn(index, clipBoard)
  local scale = self.timeline.scales[index]
  if scale and (self:GetChild("Checked", scale):IsShown() or self:GetChild("Key", scale):IsShown()) then
    self.action.forward:Show()
    self.action.backward:Show()
    self.action.deleteMore:Show()
    self.action.insertMore:Hide()
  else
    self.action.forward:Hide()
    self.action.backward:Hide()
    self.action.deleteMore:Hide()
    if clipBoard then
      self:GetChild("Icon", self.action.insertMore):SetTextureHuiresXml("ui/mobile/texture2/playercenter.xml")
      self:GetChild("Icon", self.action.insertMore):SetTexUV("icon_ellipsis")
      self:GetChild("Icon", self.action.insertMore):SetSize(21, 5)
    else
      self:GetChild("Icon", self.action.insertMore):SetTextureHuiresXml("ui/mobile/texture2/common_icon.xml")
      self:GetChild("Icon", self.action.insertMore):SetTexUV("icon_add")
      self:GetChild("Icon", self.action.insertMore):SetSize(22, 22)
    end
    self.action.insertMore:Show()
  end
end

function FullyCustomModelEditorView:UpdateActionControlBtn(state)
  if state then
    self:GetChild("Icon", self.action.control):SetTexUV("ico_ani_play")
  else
    self:GetChild("Icon", self.action.control):SetTexUV("ico_ani_pause")
  end
end

function FullyCustomModelEditorView:UpdateSelectActionBtn(index)
  self:GetChild("Name", self.selectActionBtn):SetText(self:GetChild("Name", self.action.selectBtn[index]):GetText())
  self:GetChild("ID", self.selectActionBtn):SetText(self:GetChild("ID", self.action.selectBtn[index]):GetText())
  self.saveActorFrame.desc2:SetText(GetS(20397, self:GetChild("Name", self.action.selectBtn[index]):GetText()))
end

function FullyCustomModelEditorView:UpdateAdjustBox(adjustType, bone, parameterType)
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
      self.adjust.bar[i]:Hide()
    end
    self.adjust.bar[4]:Show()
  else
    local key = self.define.KEY_ADJUST[adjustType]
    for i = 1, 3 do
      self.adjust.bar[i]:Show()
      if self.define.ADJUST_LIMIT[adjustType] then
        self:GetChild("Bar", self.adjust.bar[i]):SetMinValue(self.define.ADJUST_LIMIT[adjustType].MIN)
        self:GetChild("Bar", self.adjust.bar[i]):SetMaxValue(self.define.ADJUST_LIMIT[adjustType].MAX)
      end
      self:SetAdjustBarValue(i, indexToShape[parameterType][adjustType][key[i]], adjustType)
    end
    self.adjust.bar[4]:Hide()
    self.adjust.bkg:SetSize(357, 235)
  end
  self:UpdateAdjustBtn(adjustType)
  self:OpenAdjustBox(bone.not_change)
end

function FullyCustomModelEditorView:UpdateAdjustBar(index, width, value)
  local bar = self.adjust.bar[index]
  self:GetChild("BarPro", bar):ChangeTexUVWidth(width)
  self:GetChild("BarPro", bar):SetWidth(width)
  self:GetChild("Value", bar):SetText(value)
end

function FullyCustomModelEditorView:UpdateAdjustBtn(index)
  for i = 1, #self.adjust.btn do
    if i == index then
      self:GetChild("Checked", self.adjust.btn[i]):Show()
    else
      self:GetChild("Checked", self.adjust.btn[i]):Hide()
    end
  end
end

function FullyCustomModelEditorView:UpdateCurSelectBoneBtn(index)
  for i = 1, #self.bones do
    if i == index then
      self:GetChild("Checked", self.bones[i]):Show()
    else
      self:GetChild("Checked", self.bones[i]):Hide()
      self:GetChild("Select", self.bones[i]):Hide()
    end
  end
end

function FullyCustomModelEditorView:UpdateScalesRedDot(index, isShow)
  if isShow then
    self:GetChild("RedDot", self.timeline.scales[index]):Show()
  else
    self:GetChild("RedDot", self.timeline.scales[index]):Hide()
  end
end

function FullyCustomModelEditorView:UpdateBoneBoxNoneTips(isShow, editType)
  if isShow then
    self.noneBkg:Show()
    self.noneText:Show()
    if editType == self.define.EDIT_TYPE_MODEL then
      self.noneText:SetText(GetS(12635))
    elseif editType == self.define.EDIT_TYPE_ACTION then
      self.noneText:SetText(GetS(12636))
    end
  else
    self.noneBkg:Hide()
    self.noneText:Hide()
  end
end

function FullyCustomModelEditorView:UpdateAlphaTips(isShow, alpha)
  if isShow then
    self.tips:SetBlendAlpha(alpha)
    self.tips:Show()
  else
    self.tips:Hide()
  end
end

function FullyCustomModelEditorView:OpenDeleteKeyFrameFrame(bone)
  if bone then
    self.deleteKeyFrame.tick:Show()
    self:GetChild("Desc", self.deleteKeyFrame.frame):SetText(GetS(12622))
  else
    self.deleteKeyFrame.tick:Hide()
    self:GetChild("Desc", self.deleteKeyFrame.frame):SetText(GetS(12627))
  end
  self.deleteKeyFrame.frame:Show()
end

function FullyCustomModelEditorView:CloseDeleteKeyFrameFrame()
  self.deleteKeyFrame.frame:Hide()
end

function FullyCustomModelEditorView:OpenAdjustBox(not_change)
  self.adjust.frame:Show()
  self.parameterBtn[1]:Show()
  self.parameterBtn[2]:Show()
  if not_change and self.editType == self.define.EDIT_TYPE_MODEL then
    self:GetChild("Gray", self.parameterBtn[1]):Show()
  else
    self:GetChild("Gray", self.parameterBtn[1]):Hide()
  end
end

function FullyCustomModelEditorView:CloseAdjustBox()
  self.adjust.frame:Hide()
  self.parameterBtn[1]:Hide()
  self.parameterBtn[2]:Hide()
end

function FullyCustomModelEditorView:OpenNewFrame(isShowTick)
  self.newFrame.title:SetText(GetS(12560))
  self.newFrame.name:SetDefaultText(GetS(12562))
  self.newFrame.name:SetText("")
  self.newFrame.name:enableEdit(true)
  self:GetChild("Icon", self.newFrame.modelBtn):Show()
  self:GetChild("ModelIcon", self.newFrame.modelBtn):Hide()
  self.newFrame.icon:Hide()
  self.newFrame.desc:Show()
  if isShowTick then
    self.newFrame.tick:Show()
  else
    self.newFrame.tick:Hide()
  end
  self.newFrame.frame:Show()
end

function FullyCustomModelEditorView:CloseNewFrame()
  self.newFrame.frame:Hide()
end

function FullyCustomModelEditorView:OpenModifyFrame(bone)
  self.newFrame.title:SetText(GetS(12575))
  if bone.isstandard == true and bone.client_name then
    self.newFrame.name:SetText(bone.client_name)
    if bone.not_change == true then
      self.newFrame.name:enableEdit(false)
      self.newFrame.icon:Hide()
    else
      self.newFrame.name:enableEdit(true)
      self.newFrame.icon:Show()
    end
  else
    self.newFrame.name:SetText(bone.name)
    self.newFrame.icon:Show()
  end
  self.newFrame.tick:Hide()
  self.newFrame.frame:Show()
end

function FullyCustomModelEditorView:OpenMoreFrame(type, clipBoard, isstandard)
  local isstandard = isstandard or false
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
  self.more.bkg:SetSize(bkgConfig[type].x, bkgConfig[type].y)
  if type <= 2 then
    self.more.bkg:SetPoint("topright", "FullyCustomModelEditorBoneBox", "topleft", -16, 1)
  elseif type <= 4 then
    self.more.bkg:SetPoint("bottomright", "FullyCustomModelEditorActionBoxInsertMoreBtn", "topright", -4, -13)
  elseif type == 5 then
    self.more.bkg:SetPoint("topleft", "FullyCustomModelEditorActionBoxActionMoreBtn", "bottomleft", -2, 8)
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
        v2:Show()
      else
        v2:Hide()
      end
    end
  end
  if type == 3 or type == 4 then
    self.more.btns.no.paste:Show()
  end
  if type == 5 and isstandard ~= true then
    self.more.btns.action.save:Hide()
    self.more.btns.action.load:Hide()
  end
  if clipBoard then
    self:GetChild("Text", self.more.btns.no.paste):SetTextColor(255, 255, 255)
    self.more.btns.no.paste:Enable()
    self:GetChild("Text", self.more.btns.action.paste):SetTextColor(255, 255, 255)
    self.more.btns.action.paste:Enable()
  else
    self:GetChild("Text", self.more.btns.no.paste):SetTextColor(150, 161, 157)
    self.more.btns.no.paste:Disable()
    self:GetChild("Text", self.more.btns.action.paste):SetTextColor(150, 161, 157)
    self.more.btns.action.paste:Disable()
  end
  self.more.frame:Show()
end

function FullyCustomModelEditorView:CloseMoreFrame()
  self:HideAllBoneBtnSelect()
  self.more.frame:Hide()
end

function FullyCustomModelEditorView:CloseSortFrame()
  self:HideAllSortIcon()
  self:HideAllBoneBtnSelect()
  self.more.frame:Hide()
end

function FullyCustomModelEditorView:OpenDropDownSelectFrame()
  self:GetChild("Icon", self.selectActionBtn):SetAngle(180)
  self.action.dropdown:Show()
end

function FullyCustomModelEditorView:CloseDropDownSelectFrame()
  self:GetChild("Icon", self.selectActionBtn):SetAngle(0)
  self.action.dropdown:Hide()
end

function FullyCustomModelEditorView:OpenCopyFrame(bone)
  if bone.modelID ~= "" then
    SetModelIcon(self.copy.icon, bone.modelID, -1)
  end
  local boneName = DefMgr:filterString(bone.name, false)
  self.copy.name:SetText(boneName .. "*")
  self.copy.frame:Show()
end

function FullyCustomModelEditorView:CloseCopyFrame()
  self.copy.frame:Hide()
end

function FullyCustomModelEditorView:OpenSaveFrame(isstandard)
  self.save.frame:Show()
  if isstandard == true then
    self.save.frameName:SetText(GetS(20394))
    self.save.groupBtn:Show()
    self.save.tickBtn:Show()
    self.save.tick:Hide()
  end
end

function FullyCustomModelEditorView:CloseSaveFrame()
  self.save.frame:Hide()
  self.save.tips:Hide()
end

function FullyCustomModelEditorView:OpenSetTimeFrame(time, isstandard)
  self.setTime.name:SetDefaultText(time)
  self.setTime.frame:Show()
  if isstandard == true then
    self.setTime.desc:SetText(GetS(20448))
  end
end

function FullyCustomModelEditorView:CloseSetTimeFrame()
  self.setTime.frame:Hide()
end

function FullyCustomModelEditorView:UpdateCoordInteract(bind, bonename, adjustType, parameterType, obj)
  if bind then
    self.modelView:resetCoord()
    self.modelView:bindCoordInteract(0, bonename)
    local coordtype = adjustType
    if 0 < coordtype then
      if parameterType == self.define.PARAMETER_TYPE_MODEL and obj then
        self.modelView:setPosition(obj.subModelPos.x, obj.subModelPos.y, obj.subModelPos.z)
        self.modelView:setRotationEuler(obj.subModelRotate.pitch, obj.subModelRotate.yaw, obj.subModelRotate.roll)
        self.modelView:setScale(obj.subModelScale, obj.subModelScale, obj.subModelScale)
      end
      self.modelView:setCoordType(coordtype)
    end
  else
    self.modelView:unbindCoordInteract()
  end
end

function FullyCustomModelEditorView:ShowActorGroupTips()
  if self.save and self.save.tips then
    if self.save.tips:IsShown() then
      self.save.tips:Hide()
    else
      self.save.tips:Show()
    end
  end
end

function FullyCustomModelEditorView:ChangeActorGroupTickBtn(bool)
  if self.save and self.save.tick then
    if bool then
      self.save.tick:Show()
    else
      self.save.tick:Hide()
    end
  end
end

function FullyCustomModelEditorView:OpenSaveActorFrame()
  self.saveActorFrame.name:SetDefaultText(GetS(20449))
  self.saveActorFrame.frame:Show()
  self.saveActorFrame.name:SetText("")
end

function FullyCustomModelEditorView:CloseSaveActorFrame()
  self.saveActorFrame.frame:Hide()
end

function FullyCustomModelEditorView:DetachModelviewActorbody(ctorBody)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.modelView:detachActorBody(ctorBody)
  else
  end
end
