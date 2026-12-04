local MapRuleInteractiveSettingView = Class("MapRuleInteractiveSettingView", ClassList.UIBaseView)

function MapRuleInteractiveSettingView:Create(param)
  return ClassList.MapRuleInteractiveSettingView.new(param)
end

function MapRuleInteractiveSettingView:InitUI()
  local titleName = GetS(37202)
  local titleWidget = getglobal("MapRuleInteractiveSettingTitleName")
  if titleWidget then
    titleWidget:SetText(titleName)
  end
  for _, configItem in ipairs(self.define.gallery) do
    self:InitRadioBoxItem(configItem)
  end
end

function MapRuleInteractiveSettingView:Refresh()
end

function MapRuleInteractiveSettingView:InitRadioBoxItem(radioBoxItemConfig)
  if not radioBoxItemConfig then
    return
  end
  if radioBoxItemConfig.id == nil or radioBoxItemConfig.widgetName == nil or radioBoxItemConfig.name == nil or radioBoxItemConfig.optionIds == nil or radioBoxItemConfig.optionNames == nil then
    return
  end
  if #radioBoxItemConfig.optionIds ~= #radioBoxItemConfig.optionNames then
    return
  end
  local widget = getglobal(radioBoxItemConfig.widgetName)
  if not widget then
    return
  end
  if widget.id then
    widget:SetClientID(radioBoxItemConfig.id)
  end
  local radioTitleName = radioBoxItemConfig.name
  getglobal(radioBoxItemConfig.widgetName .. "LeftTitle"):SetText(radioTitleName)
  for i = 1, 9 do
    local btn = getglobal(radioBoxItemConfig.widgetName .. "Btn" .. i)
    local tick = getglobal(radioBoxItemConfig.widgetName .. "Btn" .. i .. "Tick")
    local name = getglobal(radioBoxItemConfig.widgetName .. "Btn" .. i .. "Name")
    local optionIds = radioBoxItemConfig.optionIds[i]
    if optionIds then
      name:SetText(radioBoxItemConfig.optionNames[i])
      btn:Show()
      tick:Hide()
    else
      btn:Hide()
    end
  end
end

function MapRuleInteractiveSettingView:RefreshRadioBoxState(widgetName, selectIndex)
  if not widgetName then
    return
  end
  local widget = getglobal(widgetName)
  if not widget then
    return
  end
  if type(selectIndex) ~= "number" or selectIndex < 1 or 6 < selectIndex then
    return
  end
  for i = 1, 9 do
    local tick = getglobal(widgetName .. "Btn" .. i .. "Tick")
    if selectIndex == i then
      tick:Show()
    else
      tick:Hide()
    end
  end
end
