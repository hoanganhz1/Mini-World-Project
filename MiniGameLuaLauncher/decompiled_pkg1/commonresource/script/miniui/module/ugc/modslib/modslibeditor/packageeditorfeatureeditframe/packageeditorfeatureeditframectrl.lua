local PackageEditorFeatureEditFrameCtrl = ClassEx("PackageEditorFeatureEditFrameCtrl", ClassList.UIBaseCtrl)

function PackageEditorFeatureEditFrameCtrl:Create(param)
  return ClassList.PackageEditorFeatureEditFrameCtrl.new(param)
end

local tFuncMap = {
  PackageEditorFeatureEditFrameCloseBtn_OnClick = {
    "CloseBtnClick"
  },
  PackageEditorFeatureEditFrameDelBtn_OnClick = {
    "DelBtnClick"
  },
  PackageEditorFeatureEditFrameOkBtn_OnClick = {"OkBtnClick"}
}

function PackageEditorFeatureEditFrameCtrl:Init(param)
  for key, value in pairs(tFuncMap) do
    if self[key] and type(self[key]) == "function" then
      for i = 1, #value do
        local otherFuncName = value[i]
        self[otherFuncName] = self[key]
      end
    end
  end
end

function PackageEditorFeatureEditFrameCtrl:Start()
  self.view:InitView()
end

function PackageEditorFeatureEditFrameCtrl:Refresh()
end

function PackageEditorFeatureEditFrameCtrl:Reset()
end

function PackageEditorFeatureEditFrameCtrl:FGUIHandleEvent(eventName)
end

function PackageEditorFeatureEditFrameCtrl:PackItemSetSliderTemplateLeftBtn_OnClick(obj, context)
  local bar = obj:getParent():getChild("Bar")
  local value = bar:getValue()
  local index = obj:getParent():getCustomData()
  value = value - 1
  if value < 1 then
    value = 1
  end
  bar:setValue(value)
  self:PackItemSetSliderTempBar_OnValueChanged(bar)
end

function PackageEditorFeatureEditFrameCtrl:PackItemSetSliderTempBar_OnValueChanged(obj, context)
  local value = obj:getValue()
  local index = obj:getParent():getCustomData()
  local itemID = math.modf(PackGiftDef.packItemList[index].iItemInfo / 1000)
  local def = ItemDefCsv:getAutoUseForeignID(itemID)
  if def and def.StackMax < 64 then
    self.view.widgets.packageEditorFeatureEditParamFrameSlider1Bar:setValue(1)
    obj:getParent():getChild("Val"):setText(1)
    return
  end
  local valFont = obj:getParent():getChild("Val")
  valFont:setText(value)
end

function PackageEditorFeatureEditFrameCtrl:PackItemSetSliderTemplateRightBtn_OnClick(obj, context)
  local bar = obj:getParent():getChild("Bar")
  local value = bar:getValue()
  local index = obj:getParent():getCustomData()
  value = value + 1
  if 99 < value then
    value = 99
  end
  bar:setValue(value)
  self:PackItemSetSliderTempBar_OnValueChanged(bar)
end

function PackageEditorFeatureEditFrameCtrl:PackageEditorFeatureEditFrameCloseBtn_OnClick(obj, context)
  GetInst("PackageEditorFeatureEditFrameMgr"):CloseUI()
end

function PackageEditorFeatureEditFrameCtrl:PackageEditorFeatureEditFrameDelBtn_OnClick(obj, context)
  local frame = self.view.widgets.packageEditorFeatureEditParamFrameSlider1
  local index = frame:getCustomData()
  if PackGiftDef.packItemList[index] then
    table.remove(PackGiftDef.packItemList, index)
  end
  GetInst("PackageEditorFeatureEditFrameMgr"):CloseUI()
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateSingleEditorPackageList()
  end
  local probability = 0
  for i = 1, #PackGiftDef.packItemList do
    probability = probability + PackGiftDef.packItemList[i].iRatio
  end
  local color = "#cec1616"
  if probability <= 100 then
    color = "#ce48100"
  end
  GetInst("SingleEditorFrameManager"):getWidgets("singleEditorFramePackTip"):setText(GenerateUBBStr(GetS(21769, color .. probability) .. "%"))
end

function PackageEditorFeatureEditFrameCtrl:PackageEditorFeatureEditFrameOkBtn_OnClick(obj, context)
  local frame = self.view.widgets.packageEditorFeatureEditParamFrameSlider1
  local bar = self.view.widgets.packageEditorFeatureEditParamFrameSlider1Bar
  local index = frame:getCustomData()
  if PackGiftDef.packItemList[index].iItemInfo then
    local val = bar:getValue()
    local itemID = math.modf(PackGiftDef.packItemList[index].iItemInfo / 1000)
    PackGiftDef.packItemList[index].iItemInfo = itemID * 1000 + val
  end
  local singleEditorFrameCtrl = GetInst("SingleEditorFrameManager"):GetCtrl()
  if singleEditorFrameCtrl then
    singleEditorFrameCtrl.view:UpdateSingleEditorPackageList()
  end
  GetInst("PackageEditorFeatureEditFrameMgr"):CloseUI()
end
