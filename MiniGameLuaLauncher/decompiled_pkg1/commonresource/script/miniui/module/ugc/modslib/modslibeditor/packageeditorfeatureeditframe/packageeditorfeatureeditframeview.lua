local PackageEditorFeatureEditFrameView = ClassEx("PackageEditorFeatureEditFrameView", ClassList.UIBaseView)

function PackageEditorFeatureEditFrameView:Create(param)
  return ClassList.PackageEditorFeatureEditFrameView.new(param)
end

function PackageEditorFeatureEditFrameView:Init(param)
end

function PackageEditorFeatureEditFrameView:InitView()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2400)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.packageEditorFeatureEditFrameLeftPanel = self.root:getChildByPath("LeftPanel")
  self.widgets.packageEditorFeatureEditFrameLeftPanelIcon = self.widgets.packageEditorFeatureEditFrameLeftPanel:getChildByPath("Icon")
  self.widgets.packageEditorFeatureEditFrameLeftPanelFeatureTitle = self.widgets.packageEditorFeatureEditFrameLeftPanel:getChildByPath("FeatureTitle")
  self.widgets.packageEditorFeatureEditFrameLeftPanelFeatureDesc = self.widgets.packageEditorFeatureEditFrameLeftPanel:getChildByPath("FeatureDesc")
  self.widgets.packageEditorFeatureEditParamFramePlane = self.widgets.paramFrame:getChildAt(0)
  self.widgets.packageEditorFeatureEditParamFrameSlider1 = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1")
  self.widgets.packageEditorFeatureEditParamFrameSlider1ValBG = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.ValBG")
  self.widgets.packageEditorFeatureEditParamFrameSlider1ValBG:setVisible(false)
  self.widgets.packageEditorFeatureEditParamFrameSlider1Bar = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.Bar")
  self.widgets.packageEditorFeatureEditParamFrameSlider1Bar:setWholeNumbers(true)
  if self.widgets.packageEditorFeatureEditParamFrameSlider1Bar.setUseNewCalpre then
    self.widgets.packageEditorFeatureEditParamFrameSlider1Bar:setUseNewCalpre(true)
  end
  self.widgets.packageEditorFeatureEditParamFrameSlider1Bar:setMin(1)
  self.widgets.packageEditorFeatureEditParamFrameSlider1Bar:setMax(99)
  self:addEventListener(self.widgets.packageEditorFeatureEditParamFrameSlider1Bar, UIEventType_Changed, "PackItemSetSliderTempBar_OnValueChanged")
  self.widgets.packageEditorFeatureEditParamFrameSlider1LeftBtn = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.LeftBtn")
  self:addEventListener(self.widgets.packageEditorFeatureEditParamFrameSlider1LeftBtn, UIEventType_Click, "PackItemSetSliderTemplateLeftBtn_OnClick")
  self.widgets.packageEditorFeatureEditParamFrameSlider1RightBtn = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.RightBtn")
  self:addEventListener(self.widgets.packageEditorFeatureEditParamFrameSlider1RightBtn, UIEventType_Click, "PackItemSetSliderTemplateRightBtn_OnClick")
  self.widgets.packageEditorFeatureEditParamFrameSlider1Name = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.Name")
  self.widgets.packageEditorFeatureEditParamFrameSlider1Name:setText(GetS(21777))
  self.widgets.packageEditorFeatureEditParamFrameSlider1Desc = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.Desc")
  self.widgets.packageEditorFeatureEditParamFrameSlider1Desc:setVisible(false)
  self.widgets.packageEditorFeatureEditParamFrameSlider1Val = self.widgets.packageEditorFeatureEditParamFramePlane:getChildByPath("Slider1.Val")
  self.widgets.packageEditorFeatureEditParamFrameSlider1Val:setTouchable(false)
  self.widgets.packageEditorFeatureEditFrameTitleFrameName = self.root:getChildByPath("TitleFrame.Name")
  self.widgets.packageEditorFeatureEditFrameTitleFrameName:setText(GetS(21711))
end

function PackageEditorFeatureEditFrameView:addEventListener(obj, eventType, ctrlFuncName)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    local packageEditorFeatureEditFrameCtrl = GetInst("PackageEditorFeatureEditFrameMgr"):GetCtrl()
    if packageEditorFeatureEditFrameCtrl and packageEditorFeatureEditFrameCtrl[ctrlFuncName] then
      local func = packageEditorFeatureEditFrameCtrl[ctrlFuncName]
      func(packageEditorFeatureEditFrameCtrl, obj, context)
    end
  end)
end
