local SceneEditorResourcePreviewView = ClassEx("SceneEditorResourcePreviewView")

function SceneEditorResourcePreviewView:Create(param)
  return ClassList.SceneEditorResourcePreviewView.new(param)
end

function SceneEditorResourcePreviewView:Init(param)
  print("SceneEditorResourcePreviewView:init")
  self.ctrlDefine = param.define
  self.root = param.root
  self.angle = 0
  self:InitView()
end

function SceneEditorResourcePreviewView:InitView()
  if not self.root then
    print("error:SceneEditorResourcePreviewView the root node is nil")
    return
  end
  local sceneNode = self.root:getRoot()
  if sceneNode then
    local resourceLibRoot = sceneNode:getChild("SceneEditorResourceMainFrameAutoGen")
    if resourceLibRoot then
      self.resourceLibRoot = resourceLibRoot
    end
  end
  self.previewPic = self.root:getChild("previewPic")
  self.previewModel = self.root:getChild("previewModel")
  self.behavorPickDialog = self.root:getChild("behavorPickDialog")
  if self.behavorPickDialog then
    self.behaviorPickDialogMotionList = self.behavorPickDialog:getChild("m2_behavior_ist")
  end
  self.showBehaviorDialogBtn = self.root:getChild("m2_showBehaviorDialogBtn")
  self.hideBehaviorDialogBtn = self.root:getChildByPath("behavorPickDialog.m2_shrinkBtn")
  if self.showBehaviorDialogBtn then
    self.showBehaviorDialogBtnTitle = self.showBehaviorDialogBtn:getChild("behaviorName")
  end
  if self.hideBehaviorDialogBtn then
    self.hideBehaviorDialogBtnTitle = self.hideBehaviorDialogBtn:getChild("behaviorName")
  end
  self.audioControlBtn = self.root:getChild("m2_audioControlBtn")
  self.progress = self.root:getChild("progress")
  if self.progress then
    self.sliderProgress = self.progress:getChild("bar")
    self.sliderProgressCurValueTxt = self.progress:getChild("runtime")
    self.sliderProgressMaxValueTxt = self.progress:getChild("totaltime")
  end
  if self.sliderProgress then
    self.sliderProgressGrip = self.sliderProgress:getChild("grip")
  end
  self.previewDetailList = self.root:getChild("m2_previewDetailList")
  self.nothingTip = self.root:getChild("nothingTip")
  if self.nothingTip then
    local tip = self.nothingTip:getChild("tip")
    if tip then
      tip:setText(GenerateUBBStr(GetS(20440)))
    end
  end
  self:ChangeBehaviorBtnArrowDirection(true)
end

function SceneEditorResourcePreviewView:OnShow()
  self:DetachLastTimeActorBody()
end

function SceneEditorResourcePreviewView:OnHide()
  self:DetachLastTimeActorBody()
end

function SceneEditorResourcePreviewView:ShowUiByType(showUiTypeId)
  if not (self.nothingTip and self.previewPic and self.previewModel and self.behavorPickDialog and self.showBehaviorDialogBtn and self.audioControlBtn and self.progress) or not self.previewDetailList then
    return
  end
  local nothingTipVisible = false
  local previewPicVisible = false
  local previewModelVisible = false
  local showBehaviorDialogBtnVisible = false
  local audioControlBtnVisible = false
  local progressVisible = false
  local previewDetailListVisible = false
  if showUiTypeId == self.ctrlDefine.SHOWUITYPE.NOTHING then
    nothingTipVisible = true
  elseif showUiTypeId == self.ctrlDefine.SHOWUITYPE.PICTURE then
    previewPicVisible = true
    previewDetailListVisible = true
  elseif showUiTypeId == self.ctrlDefine.SHOWUITYPE.MODEL then
    previewModelVisible = true
    previewDetailListVisible = true
  elseif showUiTypeId == self.ctrlDefine.SHOWUITYPE.AUDIO then
    previewPicVisible = true
    audioControlBtnVisible = true
    progressVisible = true
    previewDetailListVisible = true
  elseif showUiTypeId == self.ctrlDefine.SHOWUITYPE.ACTION_MODEL then
    previewModelVisible = true
    showBehaviorDialogBtnVisible = true
    previewDetailListVisible = true
  end
  self:BehavorPickDialogVisible(false)
  self.nothingTip:setVisible(nothingTipVisible)
  self.previewPic:setVisible(previewPicVisible)
  self.previewModel:setVisible(previewModelVisible)
  self.showBehaviorDialogBtn:setVisible(showBehaviorDialogBtnVisible)
  self.audioControlBtn:setVisible(audioControlBtnVisible)
  self.progress:setVisible(progressVisible)
  self.previewDetailList:setVisible(previewDetailListVisible)
end

function SceneEditorResourcePreviewView:ChangeBehaviorBtnArrowDirection(reverse)
  if type(reverse) ~= "boolean" then
    return
  end
  if not self.showBehaviorDialogBtn then
    return
  end
  local reverseControl = self.showBehaviorDialogBtn:getController("reverse")
  if not reverseControl then
    return
  end
  if reverse then
    reverseControl:setSelectedIndex(1)
  else
    reverseControl:setSelectedIndex(0)
  end
end

function SceneEditorResourcePreviewView:AttachActorBody(actorBody)
  if not actorBody then
    return
  end
  if not self.previewModel then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  self:DetachLastTimeActorBody()
  modelView:attachActorBody(actorBody)
end

function SceneEditorResourcePreviewView:SetActorPosition(x, y, z)
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  modelView:setActorPosition(x, y, z)
end

function SceneEditorResourcePreviewView:DetachLastTimeActorBody()
  if not self.previewModel then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  local oldActorBody = modelView:getActorBody()
  if oldActorBody then
    modelView:detachActorBody(oldActorBody)
  end
end

function SceneEditorResourcePreviewView:BehavorPickDialogVisible(visible)
  if type(visible) ~= "boolean" then
    return
  end
  if not self.root then
    return
  end
  local controller = self.root:getController("behaviorDialogVisible")
  if not controller then
    return
  end
  if visible then
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(0)
  end
end

function SceneEditorResourcePreviewView:ShowBehaviorDialogBtnVisible(showBehaviorDialogBtnVisible)
  if type(showBehaviorDialogBtnVisible) ~= "boolean" then
    return
  end
  if not self.showBehaviorDialogBtn then
    return
  end
  self.showBehaviorDialogBtn:setVisible(showBehaviorDialogBtnVisible)
end

function SceneEditorResourcePreviewView:GetMotionListClickItemIndex(context)
  if not context then
    return -1
  end
  if not context.getData then
    return -1
  end
  local clickViewItem = tolua.cast(context:getData(), "miniui.GComponent")
  if not clickViewItem then
    return -1
  end
  local viewIndex = self.behaviorPickDialogMotionList:getChildIndex(clickViewItem)
  if viewIndex < 0 or viewIndex >= self.behaviorPickDialogMotionList:getNumItems() then
    return -1
  end
  local index = self.behaviorPickDialogMotionList:childIndexToItemIndex(viewIndex)
  return index
end

function SceneEditorResourcePreviewView:RefreshMotionList(hasEmotionMotion, hasDefaultStandby)
  local motionNum = 9
  if hasEmotionMotion then
    motionNum = 18
    if hasDefaultStandby then
      motionNum = 19
    end
  end
  if not self.behaviorPickDialogMotionList then
    return
  end
  self.behaviorPickDialogMotionList:setVirtual()
  self.behaviorPickDialogMotionList:setNumItems(motionNum)
end

function SceneEditorResourcePreviewView:UpdateBehaviorPickDialogSeletedIndex(index)
  if type(index) ~= "number" or index < 0 then
    return
  end
  if not self.behaviorPickDialogMotionList or not self.behaviorPickDialogMotionList.setSelectedIndex then
    return
  end
  self.behaviorPickDialogMotionList:setSelectedIndex(index)
end

function SceneEditorResourcePreviewView:MotionListItemRenderer(comp, itemData, obj)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not itemObj then
    return
  end
  if itemData == nil then
    return
  end
  local icon = itemObj:getChild("icon")
  if icon then
    icon:setIcon(itemData.icon)
  end
end

function SceneEditorResourcePreviewView:PlayActorAnimation(animationId)
  if not self.previewModel then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  local actorBody = modelView:getActorBody()
  if actorBody then
    actorBody:playAnimBySeqId(animationId)
  end
end

function SceneEditorResourcePreviewView:StopActorAnimation(animationId)
  if not self.previewModel then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  local actorBody = modelView:getActorBody()
  if actorBody then
    actorBody:stopAnimBySeqId(animationId)
  end
end

function SceneEditorResourcePreviewView:PlayMotionAnimation(motionData)
  if not self.previewModel then
    return
  end
  if not (motionData and motionData.MotionID) or not motionData.From then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  local actorBody = modelView:getActorBody()
  if actorBody then
    ARMotionCapture:PlayCustomAnim(actorBody, motionData.MotionID, true, motionData.From)
  end
end

function SceneEditorResourcePreviewView:UpdateCurAnimTitle(stringId)
  if type(stringId) ~= "number" then
    return
  end
  if not self.showBehaviorDialogBtnTitle or not self.hideBehaviorDialogBtnTitle then
    return
  end
  self.showBehaviorDialogBtnTitle:setText(GetS(stringId))
  self.hideBehaviorDialogBtnTitle:setText(GetS(stringId))
end

function SceneEditorResourcePreviewView:UpdateResDescInfo(descInfo)
  if not self.previewDetailList then
    return
  end
  if type(descInfo) ~= "table" then
    return
  end
  local descCount = #descInfo
  self.previewDetailList:setVirtual()
  self.previewDetailList:setNumItems(descCount)
  self.previewDetailList:scrollToView(0)
end

function SceneEditorResourcePreviewView:DescListItemRenderer(comp, itemData, obj)
  if not itemData or type(itemData) ~= "table" then
    return
  end
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if not itemObj then
    return
  end
  local titleText = itemObj:getChild("title")
  if titleText and itemData[1] then
    titleText:setText(itemData[1])
  end
  local contentText = itemObj:getChild("content")
  if contentText and itemData[2] then
    local content = ParseItemDescString(itemData[2])
    contentText:setText(GenerateUBBStr(content))
  end
end

function SceneEditorResourcePreviewView:UpdateAudioCurProgress(curValue, curValueStr)
  if not (self.progress and self.sliderProgress) or not self.sliderProgressCurValueTxt then
    return
  end
  if type(curValue) ~= "number" or not curValueStr then
    return
  end
  if curValue < self.sliderProgress:getMin() or curValue > self.sliderProgress:getMax() then
    return
  end
  self.sliderProgress:setValue(curValue)
  self.sliderProgressCurValueTxt:setText(curValueStr)
end

function SceneEditorResourcePreviewView:UpdateAudioMaxProgress(maxValue, maxValueStr)
  if not (self.progress and self.sliderProgress) or not self.sliderProgressMaxValueTxt then
    return
  end
  if type(maxValue) ~= "number" or not maxValueStr then
    return
  end
  self.sliderProgress:setMax(maxValue)
  self.sliderProgressMaxValueTxt:setText(maxValueStr)
end

function SceneEditorResourcePreviewView:UpdateAudioControlState(isSelected)
  if type(isSelected) ~= "boolean" then
    return
  end
  if not self.audioControlBtn then
    return
  end
  self.audioControlBtn:setSelected(isSelected)
end

function SceneEditorResourcePreviewView:ResetModelViewParam()
  if not self.previewModel then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  if modelView.setActorPosition then
    modelView:setActorPosition(0, 0, 0)
  end
  if modelView.setCameraAngle then
    modelView:setCameraAngle(0, 0, 0)
  end
  if modelView.setCameraPosition then
    modelView:setCameraPosition(0, self.ctrlDefine.modelViewData.cameraYOffset, -self.ctrlDefine.modelViewData.radius)
  end
end

function SceneEditorResourcePreviewView:ModelViewTouchBegin(context)
  if not self.previewModel or not context then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  if not self.ctrlDefine.modelViewData then
    return
  end
  self.ctrlDefine.modelViewData.yawAngle = modelView:getCameraYaw()
  self.ctrlDefine.modelViewData.pitchAngle = modelView:getCameraPitch()
  local pos = modelView:getCameraPosition()
  self.ctrlDefine.modelViewData.cameraX = pos.x
  self.ctrlDefine.modelViewData.cameraY = pos.y
  self.ctrlDefine.modelViewData.cameraZ = pos.z
  self.ctrlDefine.modelViewData.rotateDir = ""
  local startPos = context:getInput():getPosition()
  self.ctrlDefine.modelViewData.touchStartX = startPos.x
  self.ctrlDefine.modelViewData.touchStartY = startPos.y
  self.angle = modelView:getRotateAngle()
  context:captureTouch()
end

function SceneEditorResourcePreviewView:ModelViewTouchMove(context)
  if not self.previewModel or not context then
    return
  end
  local modelView = self.previewModel:getOrInitModelView()
  if not modelView then
    return
  end
  local movePos = context:getInput():getPosition()
  local deltaY = movePos.y - self.ctrlDefine.modelViewData.touchStartY
  local deltaX = movePos.x - self.ctrlDefine.modelViewData.touchStartX
  if self.ctrlDefine.modelViewData.rotateDir == "" then
    if math.abs(deltaY) > math.abs(deltaX) then
      self.ctrlDefine.modelViewData.rotateDir = "vertical"
    elseif math.abs(deltaY) < math.abs(deltaX) then
      self.ctrlDefine.modelViewData.rotateDir = "horizontal"
    end
  end
  if self.ctrlDefine.modelViewData.rotateDir == "vertical" then
    local angleY = self.ctrlDefine.modelViewData.pitchAngle + deltaY
    modelView:setCameraAngle(self.ctrlDefine.modelViewData.yawAngle, angleY, 0)
    local y = math.sin(math.rad(angleY)) * self.ctrlDefine.modelViewData.radius
    local curYawValue = modelView:getCameraYaw()
    local tmpR = math.cos(math.rad(angleY)) * self.ctrlDefine.modelViewData.radius
    local z = math.cos(math.rad(curYawValue)) * tmpR
    local x = math.sin(math.rad(curYawValue)) * tmpR
    modelView:setCameraPosition(-x, y + self.ctrlDefine.modelViewData.cameraYOffset, -z)
  elseif self.ctrlDefine.modelViewData.rotateDir == "horizontal" then
    local angle = self.angle - deltaX
    if 360 < angle then
      angle = angle - 360
    end
    if angle < -360 then
      angle = angle + 360
    end
    modelView:setRotateAngle(angle)
  end
end

function SceneEditorResourcePreviewView:OnDestroy()
  print("SceneEditorResourcePreviewView:OnDestroy")
  self.ctrlDefine = nil
  self.root = nil
end
