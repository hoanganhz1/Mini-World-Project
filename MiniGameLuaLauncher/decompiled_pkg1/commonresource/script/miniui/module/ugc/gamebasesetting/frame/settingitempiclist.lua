local SettingItemPicList = ClassEx("SettingItemPicList", ClassList.SettingItemBase)

function SettingItemPicList:Init(param)
  if not self._inited then
    self._inited = true
    self:InitView()
    self.msgHandler = GetInst("UgcMsgHandler"):GetGameSetting()
    self._EventList = self:EventTab()
    self.msgHandler:regByEventTab(self._EventList)
  end
  self:Refresh()
end

function SettingItemPicList:InitView()
  if self.root then
    self.widgets = {}
    self.widgets.list = self.root:getChild("list")
    local scrollPane = self.widgets.list:getScrollPane()
    if scrollPane then
      scrollPane:setMouseWheelEnabled(false)
    end
    self.widgets.itemForCustomPic = nil
    GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
      self:listItemRenderer(comp, idx, obj)
    end)
    self.evKeyClickItem = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
      self:listItemClicked()
    end)
  end
end

function SettingItemPicList:Refresh()
  if self.root and self.config and self.widgets.list and self.config.getValue and self.config.datas then
    if self.config.id == GameBaseSettingUtils.RuleId.GamePostProcesssLutTex then
      self.widgets.list:setNumItems(#self.config.datas + 1)
    else
      self.widgets.list:setNumItems(#self.config.datas + 2)
    end
    local curvalue = self.config:getValue()
    if curvalue then
      if type(curvalue) == "number" and 1 <= curvalue then
        self.widgets.list:setSelectedIndex(curvalue)
        self.widgets.list:scrollToView(curvalue, false)
      elseif type(curvalue) == "table" and curvalue.idx and 1 <= curvalue.idx then
        self.widgets.list:setSelectedIndex(curvalue.idx)
        self.widgets.list:scrollToView(curvalue.idx, false)
      else
        self.widgets.list:setSelectedIndex(0)
      end
    else
      self.widgets.list:setSelectedIndex(0)
    end
  end
end

function SettingItemPicList:OnRemove()
  if self.evKeyClickItem then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.evKeyClickItem)
    self.evKeyClickItem = nil
  end
  self.msgHandler:unregByEventTab(self._EventList)
end

function SettingItemPicList:EventTab()
  local switch = {
    [GameBaseSettingUIDef.common.SKY_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForSkyTemplate then
        self:Refresh()
      end
    end,
    [GameBaseSettingUIDef.common.POSTPROCESS_CHANGE_TEMPLATE] = function(eventName, param)
      if self.config and self.config.refreshForPostProcessTemplate then
        self:Refresh()
      end
    end
  }
  return switch
end

function SettingItemPicList:listItemRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if not (item and self.config) or not self.config.datas then
    return
  end
  local luaIdx = idx + 1
  if luaIdx == 1 then
    item:getController("Type"):setSelectedIndex(0)
  elseif self.config.id ~= GameBaseSettingUtils.RuleId.GamePostProcesssLutTex and luaIdx == #self.config.datas + 2 then
    self.widgets.itemForCustomPic = item
    local picInfo = self.config:getValue()
    if picInfo and idx == picInfo.idx and picInfo.resid then
      self:OnCustomPicSetPic(picInfo.resid, idx)
    else
      item:getController("Type"):setSelectedIndex(2)
    end
    local icon = item:getChild("icon")
    if icon then
      icon:setMaskTexture("miniui/miniworld/ugc_resourcesidebar_mask.png")
    end
  else
    item:getController("Type"):setSelectedIndex(1)
    item:setIcon(self.config.datas[luaIdx - 1].iconPath)
  end
end

function SettingItemPicList:listItemClicked()
  local idx = self.widgets.list:getSelectedIndex() + 1
  if self.config and self.config.setValue then
    if idx == self.widgets.list:numChildren() and self.config.id ~= GameBaseSettingUtils.RuleId.GamePostProcesssLutTex then
      if not UIEditorDef then
        return
      end
      local choosePicParam = {}
      choosePicParam.openType = 4
      choosePicParam.title = GetS(301259)
      
      function choosePicParam.callbackSelectItem(_type, _url, b_add, resid)
        if resid == nil then
          return
        end
        self:OnCustomPicSetPic(resid, idx)
        local realPath = self:customPicFullPath(resid)
        if realPath then
          self.config:setValue(idx, realPath, resid)
          self:OnEnvParamChanged()
        end
      end
      
      UIEditorDef:openUI(1, choosePicParam)
    else
      if self.config.id ~= GameBaseSettingUtils.RuleId.GamePostProcesssLutTex then
        local childNum = self.widgets.list:numChildren()
        local item = self.widgets.list:getChildAt(childNum - 1)
        if item then
          item:getController("Type"):setSelectedIndex(2)
        end
      end
      self.config:setValue(idx, nil)
      self:OnEnvParamChanged()
    end
  end
end

function SettingItemPicList:customPicFullPath(resid)
  if type(resid) == "number" and GetDevUIResourceCsvCfg then
    local def = GetDevUIResourceCsvCfg():get(resid)
    if def then
      return def.Url
    end
  end
  local tRes = StringSplit(resid, "_")
  if not tRes or #tRes < 3 then
    return
  end
  local type = tonumber(tRes[1])
  local realID = tRes[2] .. tRes[3]
  if type ~= DEVUI_ICONRES_TYPE_CUSTOMPIC then
    return nil
  end
  return "data/http/custompic/" .. realID .. ".png_"
end

function SettingItemPicList:OnEnvParamChanged()
  if self.config.refreshForSkyTemplate and EnvSetData:IsSkyTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.SKY_PARAM_CHANGE)
  elseif self.config.refreshForPostProcessTemplate and EnvSetData:IsPostProcessTemplateNotModify() then
    self.msgHandler:dispatcher(GameBaseSettingUIDef.common.POSTPROCESS_PARAM_CHANGE)
  end
end

function SettingItemPicList:OnCustomPicSetPic(resid, idx)
  if not resid or not idx then
    return
  end
  if self.widgets.itemForCustomPic then
    GetInst("UIEditorPicSelectorMgr"):setCellIconById(resid, self.widgets.itemForCustomPic:getChild("icon"))
    self.widgets.itemForCustomPic:getController("Type"):setSelectedIndex(1)
  end
end
