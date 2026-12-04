local CreateMonsterFramePageAutoGen = Class("CreateMonsterFramePageAutoGen", ClassList.MiniUICommonNodeClass)
local CreateMonsterFramePageCtrl, CreateMonsterFramePageModel, CreateMonsterFramePageView = GetInst("MiniUIManager"):GetMVC("CreateMonsterFramePageAutoGen")
local config = {
  id = nil,
  count = nil,
  countMaxCheck = false,
  countMax = nil,
  rangeXZ = nil,
  rangeY = nil,
  createCDCheck = false,
  createCD = nil
}
local InitID = 4000
local monsterType = {
  {
    Type = 1,
    ID = {
      3400,
      3401,
      3402,
      3403,
      3405,
      3406,
      3407,
      3408,
      3409,
      3410,
      3415,
      3418,
      3419,
      3423,
      3424
    }
  },
  {
    Type = 2,
    ID = {
      3101,
      3102,
      3105,
      3107,
      3109,
      3110,
      3111,
      3112,
      3130,
      3131
    }
  }
}
local typeStr = {
  3964,
  3965,
  4544
}

function CreateMonsterFramePageAutoGen:init(param)
  if not self.firstInit then
    self.ctrl = GetInst("MiniUIManager"):InstMVC("CreateMonsterFramePageAutoGen", {
      incomingParam = param,
      root = self.rootNode,
      uiType = UIType.FGUI
    })
    self.ctrl.pos = param.pos
    self.ctrl:RegisterUIEvents()
    self.ctrl:Start()
    self.ctrl:InitPage()
  elseif param then
    self.ctrl.model:SetIncomingParam(param)
  end
  self.firstInit = 0
end

function CreateMonsterFramePageAutoGen:onShow()
  self.ctrl:loadConfig()
  self.ctrl:Refresh()
end

function CreateMonsterFramePageAutoGen:onHide()
  self.ctrl:Reset()
end

function CreateMonsterFramePageAutoGen:onRemove()
  self.ctrl:Remove()
  GetInst("MiniUIManager"):UnInstMVC(self.ctrl)
end

function CreateMonsterFramePageCtrl:RegisterUIEvents()
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CloseBTN, UIEventType_Click, function(obj, context)
    if self.CloseBTNClick then
      self:CloseBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SaveBTN, UIEventType_Click, function(obj, context)
    if self.SaveBTNClick then
      self:SaveBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIComponents"):setCallback(self.view.widgets.gp_ListListMain, "GList.itemRenderer", function(comp, idx, obj)
    if self.Gp_ListListMainItemRenderer then
      self:Gp_ListListMainItemRenderer(comp, idx, obj)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SelectBTN, UIEventType_Click, function(obj, context)
    SetCreateMonsterFrameSelectMonsterCallBack(SetSelectInfo)
    SetChooseOrganismFrame()
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SelectInfoMain:getChild("btn_InfoButton"), UIEventType_Click, function(obj, context)
    if self.SelectInfoBTNClick then
      self:SelectInfoBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.gp_ListListMain, UIEventType_ClickItem, function(obj, context)
    if self.Gp_ListListMainClickItem then
      self:Gp_ListListMainClickItem(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxCountCheckBTN, UIEventType_Click, function(obj, context)
    if self.MaxCountCheckBTNClick then
      self:MaxCountCheckBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateCDBTN, UIEventType_Click, function(obj, context)
    if self.CreateCDBTNClick then
      self:CreateCDBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CountSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchEnd, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.CountSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CountSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchMove, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.CountSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CountSlider:getChild("btn_sliderLeft"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.CountSlider, -1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CountSlider:getChild("btn_sliderRight"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.CountSlider, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxCountSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchEnd, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.MaxCountSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxCountSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchMove, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.MaxCountSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxCountSlider:getChild("btn_sliderLeft"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.MaxCountSlider, -1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.MaxCountSlider:getChild("btn_sliderRight"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.MaxCountSlider, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeXZSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchEnd, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.RangeXZSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeXZSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchMove, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.RangeXZSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeXZSlider:getChild("btn_sliderLeft"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.RangeXZSlider, -1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeXZSlider:getChild("btn_sliderRight"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.RangeXZSlider, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeYSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchEnd, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.RangeYSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeYSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchMove, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.RangeYSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeYSlider:getChild("btn_sliderLeft"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.RangeYSlider, -1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.RangeYSlider:getChild("btn_sliderRight"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.RangeYSlider, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateCDSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchEnd, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.CreateCDSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateCDSlider:getChildByPath("sl_Slider.grip"), UIEventType_TouchMove, function(obj, context)
    self:SliderControl(obj, context, self.view.widgets.CreateCDSlider)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateCDSlider:getChild("btn_sliderLeft"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.CreateCDSlider, -1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.CreateCDSlider:getChild("btn_sliderRight"), UIEventType_Click, function(obj, context)
    self:SliderLRbuttonClick(obj, context, self.view.widgets.CreateCDSlider, 1)
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.QuestionBTN, UIEventType_Click, function(obj, context)
    if self.QuestionBTNClick then
      self:QuestionBTNClick(obj, context)
    end
  end)
  GetInst("MiniUIEventDispatcher"):addEventListener(self.view.widgets.SliderQuestionBTN, UIEventType_Click, function(obj, context)
    if self.SliderQuestBTNClick then
      self:SliderQuestBTNClick(obj, context)
    end
  end)
end

function CreateMonsterFramePageView:GetHandleNodes()
  self.widgets = {}
  self.widgets.CloseBTN = self.root:getChildByPath("gp_Head.btn_close")
  self.widgets.SaveBTN = self.root:getChild("btn_Save")
  self.widgets.SelectBTN = self.root:getChildByPath("gp_Select.btn_Select")
  self.widgets.SelectInfoMain = self.root:getChildByPath("gp_Select.gp_SelectMain")
  self.widgets.SelectTitle = self.root:getChildByPath("gp_Select.lbl_SelectTitle")
  self.widgets.SelectName = self.root:getChildByPath("gp_Select.lbl_SelectName")
  self.widgets.ListMain = self.root:getChildByPath("gp_List.listMain")
  self.widgets.CountSlider = self.widgets.ListMain:getChildAt(1)
  self.widgets.MaxCountCheckBTN = self.widgets.ListMain:getChildAt(2):getChild("n0")
  self.widgets.MaxCountSlider = self.widgets.ListMain:getChildAt(3)
  self.widgets.RangeXZSlider = self.widgets.ListMain:getChildAt(5)
  self.widgets.RangeYSlider = self.widgets.ListMain:getChildAt(6)
  self.widgets.CreateCDBTN = self.widgets.ListMain:getChildAt(8)
  self.widgets.CreateCDSlider = self.widgets.ListMain:getChildAt(9)
  self.widgets.QuestionBTN = self.widgets.ListMain:getChildAt(2):getChild("btn_Question")
  self.widgets.QuestionText = self.widgets.ListMain:getChildAt(2):getChildByPath("btn_Question.lbl_Question")
  self.widgets.QuestionImage = self.widgets.ListMain:getChildAt(2):getChildByPath("btn_Question.img_Question")
  self.widgets.Icon = self.root:getChildByPath("gp_Select.btn_Select.Icon")
  self.widgets.SliderQuestionImage = self.widgets.ListMain:getChildAt(3):getChildByPath("btn_SliderQuestion.img_SliderQuestion")
  self.widgets.SliderQuestionText = self.widgets.ListMain:getChildAt(3):getChildByPath("btn_SliderQuestion.lbl_SliderQuestion")
  self.widgets.SliderQuestionBTN = self.widgets.ListMain:getChildAt(3):getChild("btn_SliderQuestion")
  self.widgets.CountSlider:getChild("sl_Slider"):setMouseWheelEnabled(false)
  self.widgets.MaxCountSlider:getChild("sl_Slider"):setMouseWheelEnabled(false)
  self.widgets.RangeXZSlider:getChild("sl_Slider"):setMouseWheelEnabled(false)
  self.widgets.RangeYSlider:getChild("sl_Slider"):setMouseWheelEnabled(false)
  self.widgets.CreateCDSlider:getChild("sl_Slider"):setMouseWheelEnabled(false)
end

function CreateMonsterFramePageCtrl:CloseBTNClick()
  GetInst("MiniUIManager"):CloseUI("CreateMonsterFramePageAutoGen")
end

function CreateMonsterFramePageCtrl:SaveBTNClick()
  config.id = self.view.widgets.SelectBTN:getCustomData()
  config.count = self.view.widgets.CountSlider:getChild("sl_Slider"):getValue()
  config.countMax = self.view.widgets.MaxCountSlider:getChild("sl_Slider"):getValue()
  config.rangeXZ = self.view.widgets.RangeXZSlider:getChild("sl_Slider"):getValue()
  config.rangeY = self.view.widgets.RangeYSlider:getChild("sl_Slider"):getValue()
  config.createCD = self.view.widgets.CreateCDSlider:getChild("sl_Slider"):getValue()
  config.countMaxCheck = self.view.widgets.MaxCountCheckBTN:getController("button"):getSelectedIndex() == 1
  config.createCDCheck = self.view.widgets.CreateCDBTN:getController("button"):getSelectedIndex() == 1
  self:saveConfig(config)
  GetInst("MiniUIManager"):CloseUI("CreateMonsterFramePageAutoGen")
end

function CreateMonsterFramePageCtrl:MaxCountCheckBTNClick()
  if not self.view.widgets.MaxCountSlider:isVisible() then
    self.view.widgets.MaxCountSlider:setVisible(true)
    self.view.widgets.MaxCountCheckBTN:getController("button"):setSelectedIndex(1)
  else
    self.view.widgets.MaxCountSlider:setVisible(false)
    self.view.widgets.MaxCountCheckBTN:getController("button"):setSelectedIndex(0)
  end
end

function CreateMonsterFramePageCtrl:CreateCDBTNClick()
  local curSetting = OpenContainer:getBrushMonsterAttr()
  if not self.view.widgets.CreateCDSlider:isVisible() then
    self.view.widgets.CreateCDSlider:setVisible(true)
    self.view.widgets.CreateCDBTN:getController("button"):setSelectedIndex(1)
  else
    self.view.widgets.CreateCDSlider:setVisible(false)
    self.view.widgets.CreateCDBTN:getController("button"):setSelectedIndex(0)
  end
end

function CreateMonsterFramePageCtrl:QuestionBTNClick()
  self.view.widgets.SliderQuestionText:setVisible(false)
  self.view.widgets.SliderQuestionImage:setVisible(false)
  self.view.widgets.SelectInfoMain:getController("Show"):setSelectedIndex(1)
  local vis = self.view.widgets.QuestionText:isVisible()
  self.view.widgets.QuestionText:setVisible(not vis)
  self.view.widgets.QuestionImage:setVisible(not vis)
end

function CreateMonsterFramePageCtrl:SliderQuestBTNClick()
  self.view.widgets.QuestionText:setVisible(false)
  self.view.widgets.QuestionImage:setVisible(false)
  self.view.widgets.SelectInfoMain:getController("Show"):setSelectedIndex(1)
  local vis = self.view.widgets.SliderQuestionText:isVisible()
  self.view.widgets.SliderQuestionText:setVisible(not vis)
  self.view.widgets.SliderQuestionImage:setVisible(not vis)
end

function CreateMonsterFramePageCtrl:SliderControl(obj, context, sliderName)
  local val = sliderName:getChild("sl_Slider"):getValue()
  val = math.floor(val)
  sliderName:getChild("sl_Slider"):setValue(val)
  sliderName:getChild("lbl_SliderRightText"):setText(val)
end

function CreateMonsterFramePageCtrl:SelectInfoBTNClick(obj, context)
  self.view.widgets.SliderQuestionText:setVisible(false)
  self.view.widgets.SliderQuestionImage:setVisible(false)
  self.view.widgets.QuestionText:setVisible(false)
  self.view.widgets.QuestionImage:setVisible(false)
  self.view.widgets.SelectInfoMain:getController("Show"):setSelectedIndex((self.view.widgets.SelectInfoMain:getController("Show"):getSelectedIndex() + 1) % 2)
end

function CreateMonsterFramePageCtrl:SliderLRbuttonClick(obj, context, sliderName, op)
  local val = sliderName:getChild("sl_Slider"):getValue()
  val = val + op
  if val > sliderName:getChild("sl_Slider"):getMax() then
    val = sliderName:getChild("sl_Slider"):getMax()
  end
  if val < sliderName:getChild("sl_Slider"):getMin() then
    val = sliderName:getChild("sl_Slider"):getMin()
  end
  val = math.floor(val)
  sliderName:getChild("sl_Slider"):setValue(val)
  sliderName:getChild("lbl_SliderRightText"):setText(val)
end

function CreateMonsterFramePageCtrl:getType(id)
  local type = 3
  for i = 1, #monsterType do
    local ids = monsterType[i]
    for j = 1, #ids.ID do
      if id == ids.ID[j] then
        type = ids.Type
      end
    end
  end
  return type
end

function CreateMonsterFramePageCtrl:loadConfig()
  local curSetting = OpenContainer:getBrushMonsterAttr()
  if curSetting.MobResID == InitID then
    self:InitPage()
    return
  end
  config.id = curSetting.MobResID
  self.view.widgets.SelectBTN:setCustomData(config.id)
  config.count = curSetting.everyNum
  config.countMaxCheck = curSetting.numSwitch
  config.countMax = curSetting.maxNum
  config.rangeXZ = curSetting.spawnWide
  config.rangeY = curSetting.spawnHigh
  config.createCDCheck = curSetting.DelaySwitch
  config.createCD = curSetting.spawnDelay / 20
  self:ConfigPage(config)
end

function CreateMonsterFramePageCtrl:InitPage()
  self.view.widgets.ListMain:getChildAt(0):getChild("n0"):setText(GetS(21201))
  self.view.widgets.ListMain:getChildAt(4):getChild("n0"):setText(GetS(21204))
  self.view.widgets.ListMain:getChildAt(7):getChild("n0"):setText(GetS(21206))
  self.view.widgets.CountSlider:getChild("lbl_SliderLeftText"):setText(GetS(21202))
  self.view.widgets.CountSlider:getChild("sl_Slider"):setMin(1)
  self.view.widgets.CountSlider:getChild("sl_Slider"):setMax(32)
  self.view.widgets.CountSlider:getChild("sl_Slider"):setValue(1)
  self.view.widgets.CountSlider:getChild("lbl_SliderRightText"):setText("1")
  self.view.widgets.MaxCountSlider:getChild("lbl_SliderLeftText"):setText(GetS(21203))
  self.view.widgets.MaxCountSlider:getChild("sl_Slider"):setMin(1)
  self.view.widgets.MaxCountSlider:getChild("sl_Slider"):setMax(100)
  self.view.widgets.MaxCountSlider:getChild("sl_Slider"):setValue(10)
  self.view.widgets.MaxCountSlider:getChild("lbl_SliderRightText"):setText("10")
  self.view.widgets.RangeXZSlider:getChild("lbl_SliderLeftText"):setText(GetS(21204))
  self.view.widgets.RangeXZSlider:getChild("sl_Slider"):setMin(1)
  self.view.widgets.RangeXZSlider:getChild("sl_Slider"):setMax(32)
  self.view.widgets.RangeXZSlider:getChild("sl_Slider"):setValue(10)
  self.view.widgets.RangeXZSlider:getChild("lbl_SliderRightText"):setText("10")
  self.view.widgets.RangeYSlider:getChild("lbl_SliderLeftText"):setText(GetS(21205))
  self.view.widgets.RangeYSlider:getChild("sl_Slider"):setMin(1)
  self.view.widgets.RangeYSlider:getChild("sl_Slider"):setMax(256)
  local Y
  if self.pos then
    Y = self.pos.y
    self.view.widgets.RangeYSlider:getChild("sl_Slider"):setValue(Y)
    self.view.widgets.RangeYSlider:getChild("lbl_SliderRightText"):setText(Y)
  else
    self.view.widgets.RangeYSlider:getChild("sl_Slider"):setValue(7)
    self.view.widgets.RangeYSlider:getChild("lbl_SliderRightText"):setText("7")
  end
  self.view.widgets.CreateCDSlider:getChild("lbl_SliderLeftText"):setText(GetS(21207))
  self.view.widgets.CreateCDSlider:getChild("sl_Slider"):setMin(1)
  self.view.widgets.CreateCDSlider:getChild("sl_Slider"):setMax(180)
  self.view.widgets.CreateCDSlider:getChild("sl_Slider"):setValue(1)
  self.view.widgets.CreateCDSlider:getChild("lbl_SliderRightText"):setText("1")
  self.view.widgets.MaxCountCheckBTN:getChild("btn_textTitle"):setText(GetS(21208))
  self.view.widgets.MaxCountCheckBTN:getChild("btn_textOpen"):setText(GetS(21742))
  self.view.widgets.MaxCountCheckBTN:getChild("btn_textClose"):setText(GetS(21743))
  self.view.widgets.CreateCDBTN:getChild("btn_textTitle"):setText(GetS(21206))
  self.view.widgets.CreateCDBTN:getChild("btn_textOpen"):setText(GetS(21742))
  self.view.widgets.CreateCDBTN:getChild("btn_textClose"):setText(GetS(21743))
  self.view.widgets.MaxCountSlider:setVisible(true)
  self.view.widgets.CreateCDSlider:setVisible(true)
  self.view.widgets.SelectName:setVisible(false)
  self.view.widgets.SelectInfoMain:getController("Show"):setSelectedIndex(1)
  self.view.widgets.SelectInfoMain:setVisible(false)
  self.view.widgets.Icon:setVisible(false)
  self.view.widgets.QuestionText:setText(GetS(21209))
  self.view.widgets.QuestionText:setVisible(false)
  self.view.widgets.QuestionImage:setVisible(false)
  self.view.widgets.QuestionBTN:setVisible(true)
  self.view.widgets.SliderQuestionText:setText(GetS(21210))
  self.view.widgets.SliderQuestionText:setVisible(false)
  self.view.widgets.SliderQuestionImage:setVisible(false)
  self.view.widgets.SliderQuestionBTN:setVisible(true)
  self.view.widgets.SelectBTN:setCustomData(InitID)
  self.view.widgets.MaxCountCheckBTN:getController("button"):setSelectedIndex(1)
  self.view.widgets.CreateCDBTN:getController("button"):setSelectedIndex(1)
end

function CreateMonsterFramePageCtrl:ConfigPage(pageConfig)
  self.view.widgets.CountSlider:getChild("sl_Slider"):setValue(pageConfig.count)
  self.view.widgets.CountSlider:getChild("lbl_SliderRightText"):setText(pageConfig.count)
  self.view.widgets.MaxCountSlider:getChild("sl_Slider"):setValue(pageConfig.countMax)
  self.view.widgets.MaxCountSlider:getChild("lbl_SliderRightText"):setText(pageConfig.countMax)
  self.view.widgets.RangeXZSlider:getChild("sl_Slider"):setValue(pageConfig.rangeXZ)
  self.view.widgets.RangeXZSlider:getChild("lbl_SliderRightText"):setText(pageConfig.rangeXZ)
  self.view.widgets.RangeYSlider:getChild("sl_Slider"):setValue(pageConfig.rangeY)
  self.view.widgets.RangeYSlider:getChild("lbl_SliderRightText"):setText(pageConfig.rangeY)
  self.view.widgets.CreateCDSlider:getChild("sl_Slider"):setValue(pageConfig.createCD)
  self.view.widgets.CreateCDSlider:getChild("lbl_SliderRightText"):setText(pageConfig.createCD)
  self.view.widgets.MaxCountSlider:setVisible(pageConfig.countMaxCheck)
  self.view.widgets.CreateCDSlider:setVisible(pageConfig.createCDCheck)
  self.view.widgets.MaxCountCheckBTN:getController("button"):setSelectedIndex(pageConfig.countMaxCheck and 1 or 0)
  self.view.widgets.CreateCDBTN:getController("button"):setSelectedIndex(pageConfig.createCDCheck and 1 or 0)
  self.view.widgets.SelectInfoMain:getController("Show"):setSelectedIndex(1)
  self.view.widgets.SelectInfoMain:setVisible(true)
  local curChooseMonsterDef = ModEditorMgr:getMonsterDefById(pageConfig.id)
  curChooseMonsterDef = curChooseMonsterDef or MonsterCsv:get(pageConfig.id)
  local MainIcon = CreateMonsterFramePageCtrl.view.widgets.SelectBTN:getChild("Icon")
  local InfoIcon = CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("icon_SelectInfo")
  MiniuiSetActorIcon(MainIcon, pageConfig.id)
  MiniuiSetActorIcon(InfoIcon, pageConfig.id)
  MainIcon:setVisible(true)
  InfoIcon:setVisible(true)
  self.view.widgets.SelectName:setText(curChooseMonsterDef.Name)
  self.view.widgets.SelectName:setVisible(true)
  self.view.widgets.SelectInfoMain:getChild("lbl_SelectName"):setText(curChooseMonsterDef.Name)
  self.view.widgets.SelectInfoMain:getChild("lbl_SelectType"):setText(GetS(1107) .. GetS(8503) .. GetS(typeStr[self:getType(curChooseMonsterDef.ID)]))
  self.view.widgets.SelectInfoMain:getChild("lbl_SelectHp"):setText(GetS(4300) .. GetS(8503) .. curChooseMonsterDef.Life)
  local atkpoint = 0
  if 0 <= curChooseMonsterDef.AttackType and curChooseMonsterDef.AttackType <= 2 then
    atkpoint = curChooseMonsterDef.Attacks[curChooseMonsterDef.AttackType]
  end
  self.view.widgets.SelectInfoMain:getChild("lbl_SelectAct"):setText(GetS(4302) .. GetS(8503) .. atkpoint)
  if tostring(curChooseMonsterDef.Desc) ~= "" then
    self.view.widgets.SelectInfoMain:getChild("lbl_SelectDesInfo"):setText(curChooseMonsterDef.Desc)
  else
    self.view.widgets.SelectInfoMain:getChild("lbl_SelectDesInfo"):setText(GetS(58))
  end
end

function CreateMonsterFramePageCtrl:saveConfig(pageConfig)
  if next(pageConfig) ~= nil and OpenContainer then
    OpenContainer:setBrushMonsterAttr(pageConfig.id, pageConfig.count, pageConfig.countMax, pageConfig.rangeXZ, pageConfig.rangeY, pageConfig.createCD, pageConfig.countMaxCheck, pageConfig.createCDCheck)
  end
end

function SetSelectInfo(def)
  CreateMonsterFramePageCtrl.view.widgets.SelectName:setText(def.Name)
  CreateMonsterFramePageCtrl.view.widgets.SelectName:setVisible(true)
  CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:setVisible(true)
  CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectName"):setText(def.Name)
  CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectType"):setText(GetS(1107) .. GetS(8503) .. GetS(typeStr[CreateMonsterFramePageCtrl:getType(def.ID)]))
  CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectHp"):setText(GetS(4300) .. GetS(8503) .. def.Life)
  local atkpoint = 0
  if 0 <= def.AttackType and def.AttackType <= 2 then
    atkpoint = def.Attacks[def.AttackType]
  end
  CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectAct"):setText(GetS(4302) .. GetS(8503) .. atkpoint)
  if tostring(def.Desc) ~= "" then
    CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectDesInfo"):setText(def.Desc)
  else
    CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("lbl_SelectDesInfo"):setText(GetS(58))
  end
  local MainIcon = CreateMonsterFramePageCtrl.view.widgets.SelectBTN:getChild("Icon")
  local InfoIcon = CreateMonsterFramePageCtrl.view.widgets.SelectInfoMain:getChild("icon_SelectInfo")
  MiniuiSetActorIcon(MainIcon, def.ID)
  MiniuiSetActorIcon(InfoIcon, def.ID)
  MainIcon:setVisible(true)
  InfoIcon:setVisible(true)
  CreateMonsterFramePageCtrl.view.widgets.SelectBTN:setCustomData(def.ID)
end
