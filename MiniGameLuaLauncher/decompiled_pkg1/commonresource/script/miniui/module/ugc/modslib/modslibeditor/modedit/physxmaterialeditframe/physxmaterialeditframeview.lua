local PhysxMaterialEditFrameView = Class("PhysxMaterialEditFrameView", ClassList.UIBaseView)

function PhysxMaterialEditFrameView:Create(param)
  return ClassList.PhysxMaterialEditFrameView.new(param)
end

function PhysxMaterialEditFrameView:Init(param)
end

function PhysxMaterialEditFrameView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(3010)
  self:RegisterTemplateTips()
  self.widgets.templateTitle:setText(GenerateUBBStr(GetS(11520)))
end

function PhysxMaterialEditFrameView:SetTemplateName(text)
  if self.widgets.templateName then
    self.widgets.templateName:setText(text)
  end
end

function PhysxMaterialEditFrameView:SetMaterialName(text)
  if self.widgets.materialName then
    self.widgets.materialName:setText(text)
  end
end

function PhysxMaterialEditFrameView:RegisterTemplateTips()
  local name = self.widgets.templateTitle
  name:setCustomData(4)
  self:addEventListener(name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
  self:addEventListener(name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
end

function PhysxMaterialEditFrameView:UpdateOneOption(index, attr)
  local uiFrame = self.root:getChildByPath("node.editBox.option" .. index)
  local bar = uiFrame:getChild("Bar")
  self:addEventListener(bar, UIEventType_Changed, "NewEditorSliderTemplateBar_OnValueChanged")
  local LeftBtn = uiFrame:getChild("LeftBtn")
  self:addEventListener(LeftBtn, UIEventType_Click, "NewEditorSliderTemplateLeftBtn_OnClick")
  local RightBtn = uiFrame:getChild("RightBtn")
  self:addEventListener(RightBtn, UIEventType_Click, "NewEditorSliderTemplateRightBtn_OnClick")
  local Name = uiFrame:getChild("Name")
  local nameTextFormat = Name:getTextFormat()
  if nameTextFormat.setUnderline then
    nameTextFormat:setUnderline(true)
  end
  Name:applyTextFormat()
  self:addEventListener(Name, UIEventType_RollOver, "ButtonWithTips_OnRollOver")
  self:addEventListener(Name, UIEventType_RollOut, "ButtonWithTips_OnRollOut")
  Name:setCustomData(index)
  local name = uiFrame:getChild("Name")
  local valFont = uiFrame:getChild("Val")
  local desc = uiFrame:getChild("Desc")
  local bar = uiFrame:getChild("Bar")
  self:SetBarMinMaxStep_CheckCur(attr, bar)
  local curVal = attr.CurVal
  name:setText(GenerateUBBStr(GetS(attr.Name_StringID)))
  name:setColor({
    r = 61,
    g = 69,
    b = 70
  })
  bar:setValue(curVal)
  bar:setCustomData(index)
  LeftBtn:setCustomData(index)
  RightBtn:setCustomData(index)
  self:SetOptionValue(index, curVal)
end

function PhysxMaterialEditFrameView:SetOptionValue(index, value)
  local uiFrame = self.root:getChildByPath("node.editBox.option" .. index)
  local valFont = uiFrame:getChild("Val")
  local desc = uiFrame:getChild("Desc")
  valFont:setText(value)
  if 0 <= value and value <= 0.3 then
    desc:setText(GetS(7549))
  elseif 0.3 < value and value < 0.8 then
    desc:setText(GetS(7548))
  elseif 0.8 <= value and value <= 1 then
    desc:setText(GetS(7547))
  end
end

function PhysxMaterialEditFrameView:SetBarMinMaxStep_CheckCur(t, bar)
  bar:setWholeNumbers(false)
  if bar.setUseNewCalpre then
    bar:setUseNewCalpre(true)
  end
  local step = 0.1
  if step then
    t.CurVal = math.floor(t.CurVal / step) * step
  end
  local minVal = 0
  local maxVal = 1
  bar:setMin(minVal)
  bar:setMax(maxVal)
  if minVal > t.CurVal then
    t.CurVal = minVal
  end
  if maxVal < t.CurVal then
    t.CurVal = maxVal
  end
  local curVal = t.CurVal
  bar:setValue(curVal)
  bar:getChild("grip"):setCustomData(tonumber(curVal))
end

function PhysxMaterialEditFrameView:addEventListener(obj, eventType, ctrlFuncName)
  GetInst("MiniUIEventDispatcher"):addEventListener(obj, eventType, function(obj, context)
    local PhysxMaterialEditFrameCtrl = GetInst("MiniUIManager"):GetCtrl("PhysxMaterialEditFrame")
    if PhysxMaterialEditFrameCtrl and PhysxMaterialEditFrameCtrl[ctrlFuncName] then
      local func = PhysxMaterialEditFrameCtrl[ctrlFuncName]
      func(PhysxMaterialEditFrameCtrl, obj, context)
    end
  end)
end
