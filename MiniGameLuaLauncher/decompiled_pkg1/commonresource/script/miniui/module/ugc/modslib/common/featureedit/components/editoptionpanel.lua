local EditOptionPanel = ClassEx("EditOptionPanel", ClassList.EditComponentBase)

function EditOptionPanel:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
  end
  self:Refresh()
end

function EditOptionPanel:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.title = self.root:getChild("title")
    self.widgets.optionBtn = self.root:getChild("btn")
    self:OnRemove()
    self.widgets.optionBtn:addEventListener(UIEventType_Click, function(context)
      self:OptionBtnClicked()
    end)
  end
end

function EditOptionPanel:OnRemove()
end

function EditOptionPanel:Refresh()
  if self.param then
    local stringId = self.param.StringId
    if stringId then
      self.widgets.title:setText(GetS(stringId))
    end
    if self.param.optionConf then
      self.widgets.optionBtn:setTitle(GetS(self.param.optionConf.StringId))
    else
      local enumConf = GetInst("ModsLibDataManager"):GetStatusEffectEnumConf(self.param.CurValue)
      if enumConf then
        self.widgets.optionBtn:setTitle(enumConf.EnumName or "")
        self.param.options = GetInst("ModsLibDataManager"):GetStatusEffectEnumConfList(enumConf.Type)
      end
    end
  end
end

function EditOptionPanel:OptionBtnClicked()
  local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
  local descControllerIdx = 1
  local Options, descString, titleId = {}, ""
  if CurEditorClass == "status" or self.model:IsEditEquip() then
    local uiwidgetlist = self.model:GetUIWidgetDataList()
    if not uiwidgetlist or #uiwidgetlist < self.idx then
      return
    end
    local uiwidgetinfo = uiwidgetlist[self.idx]
    titleId = 147
    Options = uiwidgetinfo.options
    descString = ""
    descControllerIdx = 1
  else
    feature_item_uidata = GetFeatureTable()[feature_item_data.name]
    param_uidata = feature_item_uidata.Parameters[self.idx]
    titleId = param_uidata.NameStringId
    Options = param_uidata.Options
    if param_uidata.DescStringId ~= nil then
      descString = GetS(param_uidata.DescStringId)
      descControllerIdx = 0
    end
  end
  CurEditFeatureParamIndex = self.idx
  
  local function callbackOnClose(strType, index, str)
    if strType == "ok" then
      if not tolua.isnull(self.widgets.optionBtn) and str then
        self.widgets.optionBtn:setTitle(str)
        local feature_item_data, feature_item_uidata, param_uidata = CurEditFeatureItemData
        if CurEditorClass == "status" or self.model:IsEditEquip() then
          local uiwidgetlist = self.model:GetUIWidgetDataList()
          if not uiwidgetlist or #uiwidgetlist < CurEditFeatureParamIndex then
            return
          end
          local uiwidgetinfo = uiwidgetlist[CurEditFeatureParamIndex]
          self.model:SaveUIWidgetData(CurEditFeatureParamIndex, uiwidgetinfo.options[index].ID)
        else
          feature_item_uidata = GetFeatureTable()[feature_item_data.name]
          param_uidata = feature_item_uidata.Parameters[CurEditFeatureParamIndex]
          param_uidata.Save(feature_item_data, param_uidata.Name, param_uidata.Options[index].Val)
          if param_uidata.Func then
            local type
            if param_uidata.Options[index].Val then
              type = "add"
            else
              type = "remove"
            end
            param_uidata.Func(type)
          end
        end
      end
      if self.callBack then
        local data = {}
        self.callBack(data)
      end
    end
  end
  
  local param = {}
  param.OnClose = callbackOnClose
  param.optionList = Options
  param.txtTitle = GetS(titleId)
  param.txtDesc = descString
  param.descControllerIdx = descControllerIdx
  local count = #Options
  if 0 < count then
    for i = 1, count do
      if Options[i].EnumName then
        param.optionList[i].txtName = Options[i].EnumName
      else
        param.optionList[i].txtName = GetS(Options[i].Name_StringID)
      end
    end
  end
  GetInst("MiniUIManager"):OpenUI("OptionFrame", "miniui/miniworld/ugc_option", "OptionFrameAutoGen", param)
end
