local ModsLibFeatureEditCtrl = Class("ModsLibFeatureEditCtrl", ClassList.UIBaseCtrl)

function ModsLibFeatureEditCtrl:Create(param)
  return ClassList.ModsLibFeatureEditCtrl.new(param)
end

function ModsLibFeatureEditCtrl:Init(param)
  self.define.maxOptionNum = 20
  self.define.titleId = 6302
  self.define.ComponentType = {
    Option = 1,
    Slider = 2,
    Switch = 3,
    Selection = 4,
    Line = 5
  }
  self.enableEscapeClose = true
end

function ModsLibFeatureEditCtrl:Start()
end

function ModsLibFeatureEditCtrl:Refresh()
  self.view:SetTitle(self.define.titleId)
  self.model:SetParam()
  self:RefreshByParam()
  self.view:SetPanelOffset()
end

function ModsLibFeatureEditCtrl:RefreshByParam()
  self.view:UpdateByParam()
  self.view:SetDealMsg(false)
end

function ModsLibFeatureEditCtrl:Reset()
  self.view:SetDealMsg(true)
end

function ModsLibFeatureEditCtrl:IsEditEquip()
  if CurEditorClass == "item" and CurrentEditDef.Type == ITEM_TYPE_EQUIP then
    return true
  end
  return false
end

function ModsLibFeatureEditCtrl:CloseBtnClicked(isClear)
  GetInst("UIManager"):Close(self.define.uiName)
  if isClear then
    self.model:ClearUIWidget()
  end
end

function ModsLibFeatureEditCtrl:DeleteBtnClicked()
  self.model:DeleteFeature()
  GetInst("SingleEditorFrameManager"):GetCtrl():UpdateNewSingleEditorActorFeatureCtrl()
  self:CloseBtnClicked()
end

function ModsLibFeatureEditCtrl:ConfirmBtnClicked()
  self.model:ConfirmFeature()
  GetInst("SingleEditorFrameManager"):GetCtrl():UpdateNewSingleEditorActorFeatureCtrl()
  self:CloseBtnClicked()
end

function ModsLibFeatureEditCtrl:SelBtnClicked()
  local index = this:GetParentFrame():GetClientID()
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  CurEditFeatureParamIndex = index
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or index > #uiwidgetlist then
      return
    end
    local uiwidgetinfo = uiwidgetlist[index]
    if uiwidgetinfo.Type == 400001 then
      threadpool:work(function()
        local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(2, false)
        if "ok" == strType then
          self:UIWidgetSave(index, id)
          self:RefreshByParam()
        end
      end)
    elseif uiwidgetinfo.Type == 400002 then
      threadpool:work(function()
        local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(7, false)
        if "ok" == strType then
          self:UIWidgetSave(index, id)
          self:RefreshByParam()
        end
      end)
    elseif uiwidgetinfo.Type == 400003 then
      local function callback(ID)
        self:UIWidgetSave(index, ID)
        
        self:RefreshByParam()
      end
      
      local param = {}
      param.configId = 3100007
      param.callback = callback
      param.useLibrary = 2
      param.sstype = {modlib = false}
      GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
    elseif uiwidgetinfo.Type == 400004 then
      local function callback(ret)
        if ret then
          self:UIWidgetSave(index, ret.id)
          
          self:RefreshByParam()
        end
      end
      
      local param = {
        useLibrary = 6,
        callback = callback,
        uiType = 1,
        ingorecustomautio = true
      }
      GetInst("MiniUIManager"):OpenUI("SoundLibFrame", "miniui/miniworld/ugc_soundlib", "SoundLibFrameAutoGen", param)
    elseif uiwidgetinfo.Type == 400007 then
      local function callback(id)
        if id and 0 < id then
          self:UIWidgetSave(index, id)
          
          self:RefreshByParam()
        end
      end
      
      local param = {useLibrary = 6, callback = callback}
      GetInst("UIManager"):Open("DeveloperParticleLib", param)
    elseif uiwidgetinfo.Type == 400008 then
      if not UIEditorDef then
        return
      end
      
      local function callback(_type, _url, b_add, resid)
        if resid then
          self:UIWidgetSave(index, resid)
          self:RefreshByParam()
        end
      end
      
      local param = {}
      param.openType = 2
      param.title = GetS(111904)
      param.callbackSelectItem = callback
      UIEditorDef:openUI(1, param)
    elseif uiwidgetinfo.Type == 400009 then
      local function callback(id)
        if id and 0 < id then
          self:UIWidgetSave(index, id)
          
          self:RefreshByParam()
        end
      end
      
      SetChooseOriginalFrameWithCallback("ai_block", callback)
    end
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[index]
    if param_uidata then
      if param_uidata.SelectClass == "monster" then
        SetChooseOriginalFrame("ai_actor")
      elseif param_uidata.SelectClass == "block" then
        SetChooseOriginalFrame("ai_block")
      elseif param_uidata.SelectClass == "food" then
        SetChooseOriginalFrame("ai_food")
      elseif param_uidata.SelectClass == "buff" then
        SetChooseOriginalFrame("ai_buff")
      elseif param_uidata.SelectClass == "projectile" then
        SetChooseOriginalFrame("ai_projectile")
      elseif param_uidata.SelectClass == "container" then
        SetChooseOriginalFrame("ai_container")
      elseif param_uidata.SelectClass == "craft" then
        Log("NewEditorFeatureSelBtnTemplate_OnClick: craft")
        SetChooseOriginalFrame("ai_craft")
      elseif param_uidata.SelectClass then
        SetChooseOriginalFrame(param_uidata.SelectClass)
      end
    end
  end
end

function ModsLibFeatureEditCtrl:OptionClicked()
  local index = this:GetParentFrame():GetClientID()
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  local Options, descString, titleId = {}, ""
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or index > #uiwidgetlist then
      return
    end
    local uiwidgetinfo = uiwidgetlist[index]
    titleId = 147
    Options = uiwidgetinfo.options
    descString = ""
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[index]
    titleId = param_uidata.NameStringId
    Options = param_uidata.Options
    if param_uidata.DescStringId ~= nil then
      descString = GetS(param_uidata.DescStringId)
    end
  end
  CurEditFeatureParamIndex = index
  self.view:OpenOptionView(Options, GetS(titleId), descString)
  if GetInst("MiniUIManager") then
    GetInst("MiniUIManager"):PushUIViewToHistory("ModsLibFeatureEditOptionView", {
      enableEscapeClose = true,
      onAccelKey_Escape = function()
        self:OptionViewCloseBtnClicked()
      end
    }, true, true)
  end
end

function ModsLibFeatureEditCtrl:OptionBtnClicked()
  local id = this:GetClientID()
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or #uiwidgetlist < CurEditFeatureParamIndex then
      return
    end
    local uiwidgetinfo = uiwidgetlist[CurEditFeatureParamIndex]
    self:UIWidgetSave(CurEditFeatureParamIndex, uiwidgetinfo.options[id].ID)
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[CurEditFeatureParamIndex]
    param_uidata.Save(feature_item_data, param_uidata.Name, param_uidata.Options[id].Val)
    if param_uidata.Func then
      local type
      if param_uidata.Options[id].Val then
        type = "add"
      else
        type = "remove"
      end
      param_uidata.Func(type)
    end
  end
  self.view:CloseOptionView()
  self:RefreshByParam()
end

function ModsLibFeatureEditCtrl:SliderLeftBtnClicked()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  value = Decimalround(value, 1)
  local index = this:GetParentFrame():GetClientID()
  local step, min = 1, 1
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or index > #uiwidgetlist then
      return
    end
    local uiwidgetinfo = uiwidgetlist[index]
    step = uiwidgetinfo.step or 1
    min = uiwidgetinfo.min or 1
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[index]
    step = param_uidata.Step
    min = param_uidata.Min
  end
  value = value - step
  if min > value then
    value = min
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    self:UIWidgetSave(index, value)
  else
    param_uidata.Save(feature_item_data, param_uidata.Name, value)
  end
  self:RefreshByParam()
end

function ModsLibFeatureEditCtrl:SliderRightBtnClicked()
  local value = getglobal(this:GetParent() .. "Bar"):GetValue()
  value = Decimalround(value, 1)
  local index = this:GetParentFrame():GetClientID()
  local step, max = 1, 1
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or index > #uiwidgetlist then
      return
    end
    local uiwidgetinfo = uiwidgetlist[index]
    step = uiwidgetinfo.step or 1
    max = uiwidgetinfo.max or 1
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[index]
    step = param_uidata.Step
    max = param_uidata.Max
  end
  value = value + step
  if max < value then
    value = max
  end
  getglobal(this:GetParent() .. "Bar"):SetValue(value)
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    self:UIWidgetSave(index, value)
  else
    param_uidata.Save(feature_item_data, param_uidata.Name, value)
  end
  self:RefreshByParam()
end

function ModsLibFeatureEditCtrl:SliderValueChanged()
  local index = this:GetParentFrame():GetClientID()
  local value = this:GetValue()
  value = Decimalround(value, 1)
  local ratio = (value - this:GetMinValue()) / (this:GetMaxValue() - this:GetMinValue())
  if 1 < ratio then
    ratio = 1
  end
  if ratio < 0 then
    ratio = 0
  end
  local width = math.floor(305 * ratio)
  getglobal(this:GetName() .. "Pro"):ChangeTexUVWidth(width)
  getglobal(this:GetName() .. "Pro"):SetWidth(width)
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    self:UIWidgetSave(index, value)
  else
    local feature_item_data = CurEditFeatureItemData
    local feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    local param_uidata = feature_item_uidata.Parameters[index]
    if param_uidata then
      param_uidata.Save(feature_item_data, param_uidata.Name, value)
    end
  end
  self:RefreshByParam()
end

function ModsLibFeatureEditCtrl:OptionViewCloseBtnClicked()
  self.view:CloseOptionView()
end

function ModsLibFeatureEditCtrl:SwitchBtnClicked(switchName, state)
  local switch = getglobal(switchName)
  local index = switch:GetParentFrame():GetClientID()
  self:UIWidgetSave(index, state)
end

function ModsLibFeatureEditCtrl:UIWidgetFunc(index)
end

function ModsLibFeatureEditCtrl:UIWidgetSave(index, value)
  local uiwidgetlist = self.model:GetUIWidgetDataList()
  if not uiwidgetlist or index > #uiwidgetlist then
    return
  end
  if uiwidgetlist[index] then
    uiwidgetlist[index].CurValue = value
  end
end

function ModsLibFeatureEditCtrl:delBtnClicked()
  local index = this:GetParentFrame():GetParentFrame():GetClientID()
  CurEditFeatureParamIndex = index
  self:UIWidgetSave(index, -1)
  self:RefreshByParam()
end
