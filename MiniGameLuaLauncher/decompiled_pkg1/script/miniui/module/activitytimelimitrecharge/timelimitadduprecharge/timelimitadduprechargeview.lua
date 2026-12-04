local TimeLimitAddUpRechargeView = Class("TimeLimitAddUpRechargeView", ClassList.UIBaseView)

function TimeLimitAddUpRechargeView:Create(param)
  return ClassList.TimeLimitAddUpRechargeView.new(param)
end

function TimeLimitAddUpRechargeView:Init(param)
end

function TimeLimitAddUpRechargeView:Start(index)
  self.mapNameMaxWidth = 290
  self.adAmount = 0
  self.Granularity = 1
  self.lastGiftEdgeRange = 100
  self.componentList = {}
  self.adImageListItem = {}
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeView:Start")
  if not self.TimeLimitAddUpRechargeProgressCtrl then
    self.TimeLimitAddUpRechargeProgressCtrl = ClassList.TimeLimitAddUpRechargeProgressCtrl.new()
    self.TimeLimitAddUpRechargeProgressCtrl:Start(self.widgets.addupGiftProgress, {})
  end
  table.insert(self.componentList, self.TimeLimitAddUpRechargeProgressCtrl)
  local scrollPanel = self.widgets.addupGiftProgressScrollArea:getScrollPane()
  scrollPanel:setPosX(0)
end

function TimeLimitAddUpRechargeView:Refresh(model)
  if self.TimeLimitAddUpRechargeProgressCtrl then
    self.TimeLimitAddUpRechargeProgressCtrl:SetModuleModel(model)
  end
end

function TimeLimitAddUpRechargeView:ChildOnremove()
  if self.TimeLimitAddUpRechargeProgressCtrl then
    self.TimeLimitAddUpRechargeProgressCtrl:OnRemove()
  end
end

function TimeLimitAddUpRechargeView:StopRefitWinSizeTimer()
  if self.FrameResizeTimer then
    GetInst("MiniUIScheduler"):unreg(self.FrameResizeTimer)
  end
end

function TimeLimitAddUpRechargeView:RefitWinSize()
  if not tolua.isnull(self.root) then
    local pos = self.root:getPosition()
    self.root:setPosition(0, pos.y)
  end
end

function TimeLimitAddUpRechargeView:RelationDisplayArea(displayArea)
  local scence = GetInst("MiniUISceneMgr"):getCurrentSceneRootNode()
  self.root:addRelation(scence, Right_Right_RelationType)
  local mainRoot = displayArea
  local commentRoot = self.root
  local height = mainRoot:getHeight()
  local width = mainRoot:getWidth()
  local pos = mainRoot:getPosition()
  if mainRoot:getChildIndex(commentRoot) < 0 then
    mainRoot:addChildAt(commentRoot, 0)
    commentRoot:setHeight(height)
    commentRoot:setWidth(width)
    commentRoot:setPosition(0, 0)
    commentRoot:addRelation(mainRoot, Size_RelationType)
  end
end

function TimeLimitAddUpRechargeView:UpdateTargetString(targetType)
  if targetType == 1 then
    self.widgets.addupCharge:setText(GetS(55489))
    self.widgets.remainCharge:setText(GetS(55488))
  elseif targetType == 2 then
    self.widgets.addupCharge:setText(GetS(55492))
    self.widgets.remainCharge:setText(GetS(55493))
  elseif targetType == 3 then
  end
end

function TimeLimitAddUpRechargeView:UpdateADImageItem(index, item, cellData)
  if not item or tolua.isnull(item) then
    return
  end
  local adImage = item:getChild("image")
  if not adImage or tolua.isnull(adImage) then
    return
  end
  adImage:setURL(cellData.imgPath)
  self.adImageListItem[index] = item
end

function TimeLimitAddUpRechargeView:SetADImageNum(num)
  self.adAmount = num
  self.widgets.adImageList:setNumItems(num)
  local GComponent = self.widgets.adImageList
  local scrollPanel = GComponent:getScrollPane()
  if num <= 3 then
    scrollPanel:setTouchEffect(false)
  else
    scrollPanel:setTouchEffect(true)
  end
end

function TimeLimitAddUpRechargeView:SetAddupChargeValue(num)
  self.widgets.addupChargeValue:setText(tostring(num))
end

function TimeLimitAddUpRechargeView:SetRemainChargeValue(num)
  self.widgets.remainChargeValue:setText(tostring(num))
end

function TimeLimitAddUpRechargeView:SetTaskTargetItem(itemid)
  local targetTexture = MiniuiGetItemIconTexture(itemid)
  if targetTexture then
    self.widgets.remainIcon:setTexture(targetTexture)
    self.widgets.addupIcon:setTexture(targetTexture)
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeView:SetTaskTargetItem targetTexture = nil itemid:", itemid)
  end
end

function TimeLimitAddUpRechargeView:SetProgressValue(progress, min, max)
  self.TimeLimitAddUpRechargeProgressCtrl:SetProgressValue(progress, min, max)
  self.curProgressWidth = max * self.Granularity + self.lastGiftEdgeRange
  DebugRechargeActivityPrint("TimeLimitAddUpRechargeView:SetProgressValue curProgressWidth:", self.curProgressWidth, progress * self.Granularity)
  local sizeContent = self.widgets.addupGiftProgressScrollArea:getChild("sizeContent")
  sizeContent:setWidth(self.curProgressWidth)
  local scrollPanel = self.widgets.addupGiftProgressScrollArea:getScrollPane()
  scrollPanel:setPosX(progress * self.Granularity)
end

function TimeLimitAddUpRechargeView:SetProgressGranularity(Granularity)
  self.Granularity = Granularity
  self.TimeLimitAddUpRechargeProgressCtrl:SetProgressGranularity(Granularity)
end

function TimeLimitAddUpRechargeView:addAllProgressGift(giftData)
  for index, value in ipairs(giftData) do
    self.TimeLimitAddUpRechargeProgressCtrl:setProgressGift(index, value)
  end
end

function TimeLimitAddUpRechargeView:ShowLeftArrow(isShow)
  self.widgets.leftBtn:setVisible(isShow)
end

function TimeLimitAddUpRechargeView:ShowRightArrow(isShow)
  self.widgets.rightBtn:setVisible(isShow)
end

function TimeLimitAddUpRechargeView:SetMainButtonText(str)
  self.widgets.getAllBtn:setTitle(str)
  self.widgets.getAllBtn:setText(str)
end

function TimeLimitAddUpRechargeView:ShowMainButton(isShow)
  self.widgets.getAllBtn:setVisible(isShow)
end

function TimeLimitAddUpRechargeView:ShowButtonEffect(isShow)
  self.widgets.buttonEffect:setVisible(isShow)
end

function TimeLimitAddUpRechargeView:ClickAdImageAutoScollToItem(itemIndexCode)
  local posX = self.TimeLimitAddUpRechargeProgressCtrl:GetItemPosRatio(itemIndexCode)
  local areaWidth = self.widgets.addupGiftProgressScrollArea:getWidth()
  if posX > self.curProgressWidth - areaWidth then
    posX = self.curProgressWidth - areaWidth
  end
  if 0 <= posX and areaWidth < self.curProgressWidth then
    local scrollPanel = self.widgets.addupGiftProgressScrollArea:getScrollPane()
    DebugRechargeActivityPrint("ClickAdImageAutoScollToItem", itemIndexCode, posX)
    scrollPanel:setPosX(posX)
    self.widgets.addupGiftProgress:setX(-posX)
  end
end

function TimeLimitAddUpRechargeView:ScrollAreaOnScroll(obj, context)
  if self.curProgressWidth <= self.widgets.addupGiftProgressScrollArea:getWidth() then
    return
  end
  local scrollPanel = self.widgets.addupGiftProgressScrollArea:getScrollPane()
  local posX = scrollPanel:getPosX()
  DebugRechargeActivityPrint("ScrollAreaOnScroll posX:", posX, "Width:", self.curProgressWidth)
  self.widgets.addupGiftProgress:setX(-posX)
  self.TimeLimitAddUpRechargeProgressCtrl:OnProcessValueChange()
end

function TimeLimitAddUpRechargeView:UpdateArrowBtn()
  local m_scrollPane = self.widgets.adImageList:getScrollPane()
  self:ShowLeftArrow(false)
  self:ShowRightArrow(false)
  if m_scrollPane then
    local percX = m_scrollPane:getPercX()
    if self.adAmount > 3 then
      if percX <= 0 then
        self:ShowRightArrow(true)
      elseif 1 <= percX then
        self:ShowLeftArrow(true)
      else
        self:ShowLeftArrow(true)
        self:ShowRightArrow(true)
      end
    end
  else
    DebugRechargeActivityPrint("TimeLimitAddUpRechargeView:UpdateArrowBtn m_scrollPane = nil")
  end
end

function TimeLimitAddUpRechargeView:SetIsUnlockAll(unlockAll)
  self.taskUnlockStatusCtrl = self.root:getController("c1")
  if unlockAll then
    self.taskUnlockStatusCtrl:setSelectedIndex(1)
  else
    self.taskUnlockStatusCtrl:setSelectedIndex(0)
  end
end
