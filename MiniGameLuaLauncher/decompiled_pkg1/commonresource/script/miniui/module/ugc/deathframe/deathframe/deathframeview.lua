local DeathFrameView = Class("DeathFrameView", ClassList.UIBaseView)

function DeathFrameView:Create(param)
  return ClassList.DeathFrameView.new(param)
end

function DeathFrameView:Init(param)
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(5000)
  end
end

function DeathFrameView:OnStart(param)
  self.widgets.deathFrameTombstone = self.root:getChild("m2_DeathFrameTombstone")
  self.widgets.deathFrameNativeAd = self.root:getChild("m2_DeathFrameNativeAd")
  self.widgets.deathFrameContinueBtnStarNum = tolua.cast(self.widgets.deathFrameContinueBtn:getChild("m2_StarNum"), "miniui.GTextField")
  self.widgets.deathFrameContinueBtnDesc = tolua.cast(self.root:getChild("lbl_continue_desc"), "miniui.GTextField")
  self.widgets.deathFrameContinueBtnDesc:setText(GenerateUBBStr(GetS(473)))
  self.widgets.deathFrameADFrameRewardText = tolua.cast(self.widgets.deathFrameADFrameReward:getChild("DeathFrameADFrameRewardText"), "miniui.GTextField")
  self.widgets.deathFrameADFrameRewardItemIcon = self.widgets.deathFrameADFrameReward:getChild("m2_DeathFrameADFrameRewardItemIcon")
  self.widgets.deathFrameADFrameRewardTitle = self.widgets.deathFrameADFrameReward:getChild("m2_DeathFrameADFrameRewardTitle")
  self.widgets.deathFrameADFrameRewardText = self.widgets.deathFrameADFrameReward:getChild("m2_DeathFrameADFrameRewardText")
  self.root:setVisible(false)
  self.parent = param.parent
  self.model = param.model
end

function DeathFrameView:AdaptScreenLogic()
  self:MakeFullScreen(true, nil, true)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.root, UIEventType_SizeChange, function(obj, context)
    if self.CalcEdgeOffset then
      self:CalcEdgeOffset()
    end
  end)
end

function DeathFrameView:Hide()
  self.root:setVisible(false)
end

function DeathFrameView:getNativeAdWH()
  return self.widgets.deathFrameNativeAd:getWidth(), self.widgets.deathFrameNativeAd:getHeight(), self.root:getWidth(), self.root:getHeight()
end

function DeathFrameView:setCause(textCause)
  self.widgets.deathFrameCause:setText(textCause)
end

function DeathFrameView:setContinueBtnStarNum(text)
  self.widgets.deathFrameContinueBtnStarNum:setText(text)
end

function DeathFrameView:setContinueBtnStarNumColor(r, g, b)
  self.widgets.deathFrameContinueBtnStarNum:setColor({
    r = r,
    g = g,
    b = b
  })
end

function DeathFrameView:switchDeathFrameADFrameRewardStatus(index, text)
  if self.widgets.deathFrameADFrameReward and self.widgets.deathFrameADFrameReward:getController("c1") then
    self.widgets.deathFrameADFrameReward:getController("c1"):setSelectedIndex(index)
  end
  self.widgets.deathFrameADFrameRewardText:setText(text)
end

function DeathFrameView:setReviveBtnPos(x, y)
  self.widgets.deathFrameReviveBtn:setPosition(x, y)
end

function DeathFrameView:setTombstonePos(x, y)
  self.widgets.deathFrameTombstone:setPosition(x, y)
end

function DeathFrameView:setDetailsIconItemId(id)
  MiniuiSetItemIcon(id, self.widgets.deathFrameADFrameDetailsIcon)
end

function DeathFrameView:setDetailsNameText(text)
  self.widgets.deathFrameADFrameDetailsName:setText(text)
end

function DeathFrameView:setDetailsTypeText(text)
  self.widgets.deathFrameADFrameDetailsType:setText(text)
end

function DeathFrameView:setDetailsDescText(text)
  self.widgets.deathFrameADFrameDetailsDesc:setText(GenerateUBBStr(text))
end

function DeathFrameView:setADFrameRewardItemIcon(id)
  MiniuiSetItemIcon(id, self.widgets.deathFrameADFrameRewardItemIcon)
end

function DeathFrameView:setADFrameRewardTitle(text)
  self.widgets.deathFrameADFrameRewardTitle:setText(text)
end

function DeathFrameView:setADFrameRewardText(text)
  self.widgets.deathFrameADFrameRewardText:setText(text)
end

function DeathFrameView:setRBtnMessageTime(text)
  self.widgets.deathFrameRBtnMessageTime:setText(text)
end

local tLogicChildren = {
  deathFrameADFrame = {
    "deathFrameADFrameReward",
    "deathFrameADFrameADContinueBox",
    "deathFrameADFrameADContinueBtn"
  }
}

function DeathFrameView:setChildVisible(name, b)
  if self.widgets[name] then
    self.widgets[name]:setVisible(b)
    if tLogicChildren[name] then
      for i = 1, #tLogicChildren[name] do
        local childrenName = tLogicChildren[name][i]
        if self.widgets[childrenName] then
          self.widgets[childrenName]:setVisible(b)
        end
      end
    end
  end
end

function DeathFrameView:EnableChild(c, bGray)
  c:setGrayed(bGray)
  c:setTouchable(true)
end

function DeathFrameView:DisableChild(c, bGray)
  c:setGrayed(bGray)
  c:setTouchable(false)
end

function DeathFrameView:CanClick()
  self:EnableChild(self.widgets.deathFrameReviveBtn, false)
  self:EnableChild(self.widgets.deathFrameContinueBtn, false)
  self.widgets.deathFrameReviveBtn:getController("c1"):setSelectedIndex(0)
  self.widgets.deathFrameRBtnMessageTime:setVisible(false)
end

function DeathFrameView:StartTime()
  self:DisableChild(self.widgets.deathFrameReviveBtn, true)
  self:DisableChild(self.widgets.deathFrameContinueBtn, true)
  self.widgets.deathFrameReviveBtn:getController("c1"):setSelectedIndex(1)
  self.widgets.deathFrameRBtnMessageTime:setVisible(true)
  self.widgets.deathFrameRBtnMessageTime:setText(self.model:GetByKey("DeathTime") .. "s")
end

return DeathFrameView
