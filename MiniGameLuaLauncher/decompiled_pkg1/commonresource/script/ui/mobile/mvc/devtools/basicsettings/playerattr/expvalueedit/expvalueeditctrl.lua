local ExpValueEditCtrl = Class("ExpValueEditCtrl", ClassList.UIBaseCtrl)

function ExpValueEditCtrl:Create(param)
  return ClassList.ExpValueEditCtrl.new(param)
end

function ExpValueEditCtrl:Init(param)
  self.define.maxLevel = 50
  self.define.sliderCfg = {
    minValue = 1,
    maxValue = 9999,
    defaultValue = 2000,
    step = 1,
    itemHeight = 70
  }
  self.define.CurveBtnCfg = {
    {
      btnName = GetS(34205),
      desc = GetS(34208)
    },
    {
      btnName = GetS(34206),
      desc = GetS(34209)
    },
    {
      btnName = GetS(34207),
      desc = GetS(34210)
    }
  }
  self.temp = {}
  self.temp.curMaxLevel = 0
end

function ExpValueEditCtrl:Start()
end

function ExpValueEditCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local curMaxLevel = incomingParam.curMaxLevel
  self.temp.curMaxLevel = curMaxLevel
  self:Load()
  self:UpdateView()
end

function ExpValueEditCtrl:Reset()
end

function ExpValueEditCtrl:CloseBtnClicked()
  GetInst("UIManager"):Close(self.define.uiName)
end

function ExpValueEditCtrl:Save()
  local BaseSettingMgr = GetInst("UIManager"):GetCtrl("BasicSettingPlayerAttr"):getBaseSettingManager()
  if BaseSettingMgr then
    local levelList = self.model:GetLevelListData()
    for i = 1, #levelList do
      BaseSettingMgr:setLevelExp(i, levelList[i].value)
    end
  end
end

function ExpValueEditCtrl:Load()
  local BaseSettingMgr = GetInst("UIManager"):GetCtrl("BasicSettingPlayerAttr"):getBaseSettingManager()
  if BaseSettingMgr then
    for i = 1, self.temp.curMaxLevel do
      local value = BaseSettingMgr:getLevelExp(i)
      if value <= 0 or 100000 < value then
        value = 2000
      end
      self.model:InitLevelValueByIndex(i, value)
    end
  end
end

function ExpValueEditCtrl:UpdateView()
  local levelList = self.model:GetLevelListData()
  self.view:UpdateView(self.temp.curMaxLevel, levelList)
end

function ExpValueEditCtrl:SliderValueChanged()
  local item = this:GetParentFrame()
  local curValue = this:GetValue()
  local minValue = this:GetMinValue()
  local maxValue = this:GetMaxValue()
  local ratio = (curValue - minValue) / (maxValue - minValue)
  local width = 271
  local progress = width * ratio
  local val = self.view:GetChild("RightTxt", this)
  local edit = self.view:GetChild("Edit", item)
  local pro = self.view:GetChild("Pro", this)
  self:OnHandleSlider(this)
  val:SetText(curValue)
  edit:SetText(curValue)
  pro:ChangeTexUVWidth(progress)
  pro:SetWidth(progress)
  self.view:SetSumExpValue(self.model:GetLevelListData())
end

function ExpValueEditCtrl:OnHandleSlider(bar)
  local curValue = bar:GetValue()
  local item = bar:GetParentFrame()
  local index = item:GetClientID()
  self.model:SetLevelValueByIndex(index, curValue)
end

function ExpValueEditCtrl:SliderLeftRightBtnClicked(isRight)
  local parentName = this:GetParentFrame():GetName()
  local bar = getglobal(parentName .. "Bar")
  local curValue = bar:GetValue()
  local minValue = bar:GetMinValue()
  local maxValue = bar:GetMaxValue()
  if isRight then
    curValue = curValue + 1
    if maxValue < curValue then
      return
    end
  else
    curValue = curValue - 1
    if minValue > curValue then
      return
    end
  end
  bar:SetValue(curValue)
end

function ExpValueEditCtrl:SliderRightEdit_OnFocusLost()
  local text = this:GetText()
  local value = 100
  if text and text ~= "" then
    value = tonumber(text)
  end
  if 10000 < value then
    ShowGameTips("\230\156\128\229\164\167\229\143\170\232\131\189\232\190\147\229\133\16510000", 3)
    return
  end
  local item = this:GetParentFrame()
  local bar = self.view:GetChild("Bar", item)
  bar:SetValue(value)
end

function ExpValueEditCtrl:SliderRightEdit_OnInputFinish()
  local text = this:GetText()
  local name = this:GetName()
  if text and string.len(text) > 0 then
    text = tonumber(text)
    if string.find(name, "ExpValueEditList") then
      if 9999 < text then
        text = 9999
        this:SetText(9999)
      end
      text = tonumber(text)
      local item = this:GetParentFrame()
      local bar = self.view:GetChild("Bar", item)
      bar:SetValue(text)
    elseif string.find(name, "LevelEdit") then
      local maxLevel = self.temp.curMaxLevel or 50
      if text > maxLevel then
        this:SetText(maxLevel)
      end
    elseif string.find(name, "ExpEdit") then
      if 9999 < text then
        this:SetText(9999)
      end
      if text <= 0 then
        this:SetText(1)
      end
    end
  end
end

function ExpValueEditCtrl:FastSetBtnClick()
  self:OpenFastSetFrame()
end

function ExpValueEditCtrl:ConfirmBtnClick()
  self:CloseBtnClicked()
  self:Save()
end

function ExpValueEditCtrl:OpenFastSetFrame()
  getglobal("ExpValueFastSet"):Show()
  getglobal("ExpValueFastSetBkg"):SetSize(824, 506)
  getglobal("ExpValueFastSetTitleName"):SetText("\229\191\171\233\128\159\232\174\190\229\174\154")
  getglobal("ExpValueFastSetMaxLevelEdit"):SetText(self.temp.curMaxLevel)
  self:UpdateCurveBtnState(1)
  getglobal("ExpValueFastSetCurveBtnList" .. 1):SetChecked(true)
end

function ExpValueEditCtrl:FastSetFrameCloseBtnClick()
  getglobal("ExpValueFastSet"):Hide()
end

function ExpValueEditCtrl:FastSetFrameConfirmBtnClick()
  self:FastSetFrameSelectCurve()
  self:FastSetFrameCloseBtnClick()
end

function ExpValueEditCtrl:FastSetFrameCurveBtnClick()
  local index = this:GetClientID()
  self:UpdateCurveBtnState(index)
end

function ExpValueEditCtrl:FastSetFrameSelectCurve()
  local curIndex = self.model:GetCurveIndex()
  local rootname = "ExpValueFastSet"
  if curIndex and 0 < curIndex then
    local minLevel = tonumber(getglobal(rootname .. "MinLevelEdit"):GetText())
    local maxLevel = tonumber(getglobal(rootname .. "MaxLevelEdit"):GetText())
    local minExp = tonumber(getglobal(rootname .. "MinExpEdit"):GetText())
    local maxExp = tonumber(getglobal(rootname .. "MaxExpEdit"):GetText())
    if minLevel >= maxLevel then
      ShowGameTips("\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165\231\173\137\231\186\167\229\140\186\233\151\180", 3)
      return
    end
    if minExp > maxExp then
      ShowGameTips("\232\175\183\233\135\141\230\150\176\232\190\147\229\133\165\231\187\143\233\170\140\229\140\186\233\151\180", 3)
      return
    end
    self.model:CreateFastSetData(curIndex, minLevel, maxLevel, minExp, maxExp)
    self:UpdateView()
  end
end

function ExpValueEditCtrl:UpdateCurveBtnState(curIndex)
  self.model:SetCurveIndex(curIndex)
  for i = 1, #self.define.CurveBtnCfg do
    local btn = getglobal("ExpValueFastSetCurveBtnList" .. i)
    btn:SetText(self.define.CurveBtnCfg[i].btnName)
    btn:SetChecked(false)
  end
  getglobal("ExpValueFastSetDesc"):SetText(self.define.CurveBtnCfg[curIndex].desc)
end
