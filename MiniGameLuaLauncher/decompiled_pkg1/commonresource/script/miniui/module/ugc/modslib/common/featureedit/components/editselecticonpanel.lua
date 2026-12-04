local EditSelectIconPanel = ClassEx("EditSelectIconPanel", ClassList.EditComponentBase)

function EditSelectIconPanel:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function EditSelectIconPanel:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.btn = self.root:getChild("btn")
    self.widgets.icon = self.widgets.btn:getChild("icon")
    self.widgets.addIcon = self.widgets.btn:getChild("addIcon")
    self.widgets.delBtn = self.widgets.btn:getChild("delBtn")
    self.widgets.btnTitle = self.widgets.btn:getChild("title")
    self.panelShowStateController = self.root:getController("showState")
    self.btnShowStateController = self.widgets.btn:getController("showState")
    self:OnRemove()
    self.widgets.btn:addEventListener(UIEventType_Click, function(context)
      self:OnBtnClick()
    end)
    self.widgets.delBtn:addEventListener(UIEventType_Click, function(context)
      self:OnDelBtnClick(context)
    end)
  end
end

function EditSelectIconPanel:OnRemove()
end

function EditSelectIconPanel:Refresh()
  if self.param then
    local data = self.param
    local stringId = data.StringId
    if stringId then
      self.widgets.title:setText(GetS(stringId))
    end
    local isFeatureEffect = data.SelectClass and (data.SelectClass == "specialEffect" or data.SelectClass == "soundEffect")
    if isFeatureEffect then
      self.isFeatureEffect = true
      if self.btnShowStateController then
        self.btnShowStateController:setSelectedIndex(1)
      end
      if self.panelShowStateController then
        self.panelShowStateController:setSelectedIndex(1)
      end
    else
      if self.btnShowStateController then
        self.btnShowStateController:setSelectedIndex(0)
      end
      if self.panelShowStateController then
        self.panelShowStateController:setSelectedIndex(0)
      end
    end
    self:UpdateIcon(data)
    self:UpdateName(data)
  end
end

function EditSelectIconPanel:UpdateIcon(data)
  if not data then
    return
  end
  local icon = self.widgets.icon
  if icon then
    if data.setIcon then
      data.setIcon(icon, data)
    elseif data.Type == 400001 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(2, icon, data.CurValue)
    elseif data.Type == 400002 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(7, icon, data.CurValue)
    elseif data.Type == 400003 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(3, icon, data.CurValue)
    elseif data.Type == 400004 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(19, icon, data.CurValue)
    elseif data.Type == 400007 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(20, icon, data.CurValue)
    elseif data.Type == 400008 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(21, icon, data.CurValue)
    elseif data.Type == 400009 then
      GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(1, icon, data.CurValue)
    end
  end
  local addIcon = self.widgets.addIcon
  local delBtn = self.widgets.delBtn
  if data.Type and type(data.Type) == "number" and data.Type ~= 400004 and data.Type ~= 400007 and data.Type ~= 400008 and data.Type ~= 400009 then
    delBtn:setVisible(false)
    addIcon:setVisible(false)
  elseif data.CurValue or data.param_val and data.param_val > 0 then
    delBtn:setVisible(true)
    addIcon:setVisible(false)
    icon:setVisible(true)
  else
    delBtn:setVisible(false)
    addIcon:setVisible(true)
    icon:setVisible(false)
  end
end

function EditSelectIconPanel:UpdateName(data)
  if self.isFeatureEffect and data and data.param_val then
    local isSpecialEffect = data.SelectClass and data.SelectClass == "specialEffect"
    local def = isSpecialEffect and DefMgr:getParticleDef(data.param_val) or DefMgr:getSoundDef(data.param_val)
    if self.widgets.btnTitle then
      if def and def.Name then
        self.widgets.btnTitle:setText(def.Name)
      else
        self.widgets.btnTitle:setText("")
      end
    end
  end
end

function EditSelectIconPanel:OnUIWidgetSave(index, id)
  self.model:SaveUIWidgetData(index, id)
  local feature_item_data = CurEditFeatureItemData
  if feature_item_data and feature_item_data.data and feature_item_data.data.uilist then
    self:UpdateIcon(feature_item_data.data.uilist[index])
  end
  local data = {}
  if self.callBack then
    self:callBack(data)
  end
end

function EditSelectIconPanel:OnBtnClick()
  local index = self.idx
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
          self:OnUIWidgetSave(index, id)
        end
      end)
    elseif uiwidgetinfo.Type == 400002 then
      threadpool:work(function()
        local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(7, false)
        if "ok" == strType then
          self:OnUIWidgetSave(index, id)
        end
      end)
    elseif uiwidgetinfo.Type == 400003 then
      local function callback(ID)
        self:OnUIWidgetSave(index, ID)
      end
      
      local param = {}
      param.configId = 3100007
      param.callback = callback
      param.useLibrary = 2
      param.sstype = {modlib = false}
      GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
    elseif uiwidgetinfo.Type == 400004 then
      self:ProcessUseSoundEffect(index)
    elseif uiwidgetinfo.Type == 400007 then
      self:ProcessUseSpecialEffect(index)
    elseif uiwidgetinfo.Type == 400008 then
      if not UIEditorDef then
        return
      end
      
      local function callback(_type, _url, b_add, resid)
        if resid then
          self:OnUIWidgetSave(index, resid)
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
          self:OnUIWidgetSave(index, id)
        end
      end
      
      local param = {}
      param.configId = 3040003
      param.callback = callback
      param.useLibrary = 1
      param.sstype = {modpacketid = "", modlib = false}
      GetInst("MiniUIManager"):OpenUI("ResourceSelectorFrame", "miniui/miniworld/ugc_resourceselector", "ResourceSelectorFrameAutoGen", param)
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
        SetChooseOriginalFrame("ai_craft")
      elseif param_uidata.SelectClass == "soundEffect" then
        self:ProcessUseSoundEffect(index)
      elseif param_uidata.SelectClass == "specialEffect" then
        self:ProcessUseSpecialEffect(index)
      elseif param_uidata.SelectClass then
        SetChooseOriginalFrame(param_uidata.SelectClass)
      end
    end
  end
end

function EditSelectIconPanel:OnDelBtnClick(context)
  context:stopPropagation()
  local index = self.idx
  CurEditFeatureParamIndex = index
  if not self.isFeatureEffect then
    self:OnUIWidgetSave(index, -1)
  else
    OnCurEditorUICallBack_Feature_SelectIcon(-1)
  end
end

function EditSelectIconPanel:ProcessUseSoundEffect(index)
  local function callback(ret)
    if ret and ret.id and ret.id > 0 then
      if not self.isFeatureEffect then
        self:OnUIWidgetSave(index, ret.id)
      else
        OnCurEditorUICallBack_Feature_SelectIcon(ret.id)
      end
    end
  end
  
  local param = {
    useLibrary = 6,
    callback = callback,
    uiType = 1,
    ingorecustomautio = true
  }
  GetInst("MiniUIManager"):OpenUI("SoundLibFrame", "miniui/miniworld/ugc_soundlib", "SoundLibFrameAutoGen", param)
end

function EditSelectIconPanel:ProcessUseSpecialEffect(index)
  local function callback(id)
    if id and 0 < id then
      if not self.isFeatureEffect then
        self:OnUIWidgetSave(index, id)
      else
        OnCurEditorUICallBack_Feature_SelectIcon(id)
      end
    end
  end
  
  local param = {useLibrary = 6, callback = callback}
  GetInst("MiniUIManager"):OpenUI("SpecialEffectFrame", "miniui/miniworld/ugc_specialeffect", "SpecialEffectFrameAutoGen", param)
end
