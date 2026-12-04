local UGCSelectorLeftResource = ClassEx("UGCSelectorLeftResource")
local m_playsound = false

function UGCSelectorLeftResource:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.model = ClassList.UGCSelectorResourceData.new()
  self.m_Data = nil
  self.m_selectlib = nil
  self.m_leftType = nil
  self.m_rightType = nil
  self.m_comdata = nil
  self.m_attachActorBody = false
  self.m_soundPlayPath = ""
  self.m_soundSelectix = nil
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
  self.m_isNewCustomPlugin = false
  self.bluePrintId = nil
  self.hidePreview = false
  self:LinkUI()
  self:RegisterEvent()
end

function UGCSelectorLeftResource:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.widgets.preview:setVisible(false)
  self.hidePreview = param.hidePreview
  if self.searchPanel and self.searchPanel:IsUIVisible() then
    self.searchPanel:OnHide()
  end
  self.model:initWithScenceType(param.scenceType)
  if isInit then
    self.m_comdata = param
    if param then
      local isWorldSkyCB = self:CheckWorldSkyTexCB(param.blockCfgID)
      self:SetCurSelectType(param.itype, isWorldSkyCB)
      if param.varEdit then
        self.isVarEdit = true
      else
        self.isVarEdit = false
      end
    end
  end
  local curController = self.mainPanel:getController("c1")
  if curController then
    curController:setSelectedIndex(self.isVarEdit and 1 or 0)
  end
  if self.m_leftType then
    self.widgets.lefttype:setSelectedIndex(self.m_leftType - 1)
  end
  if self.m_rightType then
    self.widgets.righttype:setVisible(true)
    self.widgets.righttype:setSelectedIndex(self.m_rightType - 1)
  else
    self.widgets.righttype:setVisible(false)
  end
end

function UGCSelectorLeftResource:OnHide()
  if self.m_selectlib == UGCSelectorDef.selectorResource.music then
    GetMusicManager():SetMusicPause(true)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
    GetMusicManager():PlayTriggerSound2D(nil)
  end
  if self.searchPanel and self.searchPanel:IsUIVisible() then
    self.searchPanel:OnHide()
  end
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
  self.m_soundPlayPath = ""
  self.m_soundSelectix = nil
  m_playsound = false
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
  self.m_isNewCustomPlugin = false
  self.hidePreview = false
  if self.m_selectlib == UGCSelectorDef.selectorResource.uihideeffect or self.m_selectlib == UGCSelectorDef.selectorResource.uianimeffect then
    local items = self.widgets.list:getNumItems()
    for i = 1, items do
      local item = self.widgets.list:getChildAt(i - 1)
      local icon = item:getChild("icon")
      g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_provider_element_animate, {
        node = icon,
        param = {
          animateId = 0,
          loopCount = 2,
          duration = 1,
          delayTime = 0
        }
      })
    end
  end
end

function UGCSelectorLeftResource:OnRemove()
  if self.m_selectlib == UGCSelectorDef.selectorResource.music then
    GetMusicManager():SetMusicPause(true)
    if FmodSoundSystemEX then
      FmodSoundSystemEX:GetSingletonPtr():stopTriggerSound()
    end
    GetMusicManager():PlayTriggerSound2D(nil)
  end
  self:UnRegisterEvent()
  self.m_soundPlayPath = ""
  self.m_soundSelectix = nil
  self.model:Clear()
  m_playsound = false
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
  self.m_isNewCustomPlugin = false
end

function UGCSelectorLeftResource:LinkUI()
  self.widgets = {}
  if not self.mainPanel then
    return
  end
  self.widgets.mainframe = self.mainPanel:getChild("mainframe")
  self.widgets.lefttype = self.widgets.mainframe:getChild("typeList")
  self.widgets.righttype = self.widgets.mainframe:getChild("typeList2")
  self.widgets.list = self.widgets.mainframe:getChild("itemList")
  self.widgets.searchBtn = self.widgets.mainframe:getChild("searchBtn")
  self.widgets.preview = self.mainPanel:getChild("preview")
  self.widgets.previewmodel = self.widgets.preview:getChild("previewModel")
  self.widgets.previewpic = self.widgets.preview:getChild("previewPic")
  self.widgets.previewrepeat = self.widgets.preview:getChild("repraticon")
  self.widgets.previewrepeatxt = self.widgets.preview:getChild("repratext")
  self.widgets.searchFrame = self.mainPanel:getChild("searchFrame")
  local modelView = self.widgets.previewmodel:getOrInitModelView()
  if not modelView then
    return
  end
  if modelView.setCameraAngle then
    modelView:setCameraAngle(0, 0, 0)
  end
  if modelView.setCameraPosition then
    modelView:setCameraPosition(0, 100, -500)
  end
end

function UGCSelectorLeftResource:GetResult()
  return self.result
end

function UGCSelectorLeftResource:RegisterEvent()
  self.m_eventkeys = {}
  self.m_renders = {}
  self.m_renders.lefttype = GetInst("MiniUIComponents"):setCallback(self.widgets.lefttype, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnLeftTypeTabRenderer then
      self:OnLeftTypeTabRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.lefttype = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lefttype, UIEventType_ClickItem, function(obj, context)
    if self.OnLeftTypeTabClick then
      self:OnLeftTypeTabClick(obj, context)
    end
  end)
  self.m_renders.righttype = GetInst("MiniUIComponents"):setCallback(self.widgets.righttype, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnRightTypeTabRenderer then
      self:OnRightTypeTabRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.righttype = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.righttype, UIEventType_ClickItem, function(obj, context)
    if self.OnRightTypeTabClick then
      self:OnRightTypeTabClick(obj, context)
    end
  end)
  self.m_renders.list = GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_providerHandle = GetInst("MiniUIComponents"):setCallback(self.widgets.list, "GList.itemProvider", function(comp, index)
    if self.OnItemProvider then
      return self:OnItemProvider(comp, index)
    end
    return "ui://ugc_visualcode/ItemBtn"
  end)
  self.m_eventkeys.list = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
  self.widgets.searchBtn:addEventListener(UIEventType_Click, function(context)
    if self.OnSearchBtnClick then
      self:OnSearchBtnClick()
    end
  end, 100)
end

function UGCSelectorLeftResource:UnRegisterEvent()
  if self.m_renders then
    for k, v in pairs(self.m_renders) do
      if v and self.widgets[k] then
        GetInst("MiniUIComponents"):clearCallback(self.widgets[k], "GList.itemRenderer", nil)
      end
    end
  end
  if self.m_eventkeys then
    for k, v in pairs(self.m_eventkeys) do
      if v and self.widgets[k] then
        GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets[k], v)
      end
    end
  end
  self.m_eventkeys = {}
  self.m_renders = {}
  if self.m_providerHandle then
    GetInst("MiniUIEventDispatcher"):removeEventListener(self.widgets.list, self.m_providerHandle)
    self.m_providerHandle = nil
  end
end

function UGCSelectorLeftResource:OnLeftTypeTabRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if self.m_Data[idx] then
      local tabiconup = item:getChild("iconup")
      local tabicondown = item:getChild("icondown")
      if tabiconup then
        tabiconup:setURL(self.m_Data[idx].tabicon[2])
      end
      if tabicondown then
        tabicondown:setURL(self.m_Data[idx].tabicon[1])
      end
      local title = item:getChild("title")
      if title and self.m_Data[idx].name then
        title:setText(self.m_Data[idx].name)
      end
    end
  end
end

function UGCSelectorLeftResource:SetLeftTypeById(ix)
  if ix == self.m_leftType then
    return
  end
  local oldtype = self.m_leftType
  if self.m_Data[ix] then
    self.m_leftType = ix
    if self.m_rightType and self.m_Data[ix].next then
      if self.m_selectlib == UGCSelectorDef.selectorResource.model then
        self.m_Data[ix] = self.model:GetModelByTab(self.m_Data[ix].next)
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.priture then
        self.m_Data[ix] = self.model:GetPirtureByTab(self.m_Data[ix].next)
      end
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.model and self.m_Data[ix].type == UGCSelectorDef.ModelType.RESOURCE then
      self.m_Data[ix] = self.model:GetModelByTab({ix = ix})
    end
    if not self.m_Data[ix].subtab then
      self.m_rightType = nil
      self:UpdatePageView(#self.m_Data[ix])
    else
      self.m_rightType = 1
      self:UpdatePageView(#self.m_Data[ix][self.m_rightType], nil, self.m_Data[ix].subtab)
    end
  else
    self.m_leftType = ix
    self:UpdatePageView(0)
  end
  if self.m_selectlib == UGCSelectorDef.selectorResource.music then
    if self.m_soundPlayPath ~= "" then
      self:StopEffect(self.m_soundPlayPath, oldtype)
    end
    self.m_soundPlayPath = ""
    self.m_soundSelectix = nil
  end
end

function UGCSelectorLeftResource:OnLeftTypeTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local ix = item:getCustomData()
  self:SetLeftTypeById(ix)
  self.widgets.list:scrollToView(0, false)
end

function UGCSelectorLeftResource:OnRightTypeTabRenderer(comp, idx, obj)
  local item = tolua.cast(obj, "miniui.GButton")
  if item then
    idx = idx + 1
    item:setCustomData(idx)
    if self.m_Data[self.m_leftType][idx] then
      local title = item:getChild("title")
      if title and self.m_Data[self.m_leftType][idx].subName then
        title:setText(self.m_Data[self.m_leftType][idx].subName)
      end
    end
  end
end

function UGCSelectorLeftResource:OnRightTypeTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local ix = item:getCustomData()
  if self.m_rightType == ix then
    return
  end
  if self.m_Data[self.m_leftType][ix] then
    self.m_rightType = ix
    self:UpdatePageView(#self.m_Data[self.m_leftType][self.m_rightType], nil, nil)
  end
end

function UGCSelectorLeftResource:OnItemProvider(comp, index)
  if self.m_selectlib == UGCSelectorDef.selectorResource.blueprint or self.m_selectlib == UGCSelectorDef.selectorResource.customui or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
    return "ui://ugc_visualcode/blueprintItemBtn"
  end
  return "ui://ugc_visualcode/ItemBtn"
end

function UGCSelectorLeftResource:OnItemRenderer(comp, idx, obj)
  local def
  local index = idx + 1
  if self.m_rightType then
    def = self.m_Data[self.m_leftType][self.m_rightType][index]
  else
    def = self.m_Data[self.m_leftType][index]
  end
  local item = tolua.cast(obj, "miniui.GButton")
  self:UpdateItemUI(item, def, index)
end

function UGCSelectorLeftResource:UpdateItemUIByBluePrint(item, def, index)
  item:setCustomData(index)
  local icon = item:getChild("bluePrintIcon2D")
  if icon then
    icon:setVisible(true)
    self:RefreshItemIcon(icon, def)
  end
  local name = item:getChild("bluePrintName")
  if name then
    name:setText(def.name)
  end
  local curController = item:getController("c1")
  if self.m_selectlib == UGCSelectorDef.selectorResource.blueprint then
    curController:setSelectedIndex(0)
  elseif self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
    curController:setSelectedIndex(2)
  else
    curController:setSelectedIndex(1)
  end
end

function UGCSelectorLeftResource:UpdateItemUI(item, def, index)
  if self.m_selectlib == UGCSelectorDef.selectorResource.blueprint or self.m_selectlib == UGCSelectorDef.selectorResource.customui or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
    self:UpdateItemUIByBluePrint(item, def, index)
    return
  end
  if item and def then
    if self.m_selectlib == UGCSelectorDef.selectorResource.music then
      def.itemix = index
    end
    item:setCustomData(index)
    local icon = item:getChild("icon")
    if icon then
      icon:setVisible(true)
      self:RefreshItemIcon(icon, def)
    end
    local title = item:getChild("title")
    title:setVisible(false)
    local flag = item:getChild("music_flag")
    if flag then
      flag:setVisible(false)
      if self.m_selectlib == UGCSelectorDef.selectorResource.music then
        flag:setURL("ui://ugc_visualcode/music_play")
        flag:setVisible(true)
      elseif self:IsHaveCustomPlugin(self.m_selectlib) and def.edited and self.m_currentSelectEditedItemData and self:IsSameItemData(self.m_currentSelectEditedItemData, def) then
        flag:setURL("ui://ugc_resourcesidebar/Image/icon_edit")
        flag:setVisible(true)
        self.m_currentSelectEditedItem = item
      end
    end
    local curController = item:getController("c1")
    if curController then
      local selix = 0
      if self.m_selectlib == UGCSelectorDef.selectorResource.priture and def.flag == false then
        item:getChild("picstatus_txt"):setText(GetS(16264))
        selix = 1
      end
      curController:setSelectedIndex(selix)
    end
    local model = item:getChild("model")
    local model_bg = item:getChild("model_bg")
    if self.m_selectlib == UGCSelectorDef.selectorResource.effect then
      if icon then
        icon:setVisible(false)
      end
      if model_bg then
        model_bg:setVisible(true)
        if def.id == 1203 or def.id == 1309 or def.id == 1606 then
          model_bg:setVisible(false)
        end
      end
      local modelDef = DefMgr:getParticleDef(def.id)
      if model and modelDef then
        model:setVisible(true)
        local fullPath = GetValidEffectPath(modelDef.EffectName)
        if gFunc_isFileExist(fullPath) then
          model:setLoop(true)
          local modelView = model:getOrInitModelView()
          if modelView then
            local lastname = model_bg:getCustomData()
            if type(lastname) == "string" and lastname ~= "" then
              modelView:deleteBackgroundEffect(lastname)
            end
            model_bg:setCustomData(fullPath)
            modelView:addBackgroundEffect(fullPath, 0, 20, 50)
            if modelDef.PlayMode ~= 1 and modelDef.Playtime then
              if item.schedulerKey then
                GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
                item.schedulerKey = nil
              end
              item.EffectName = modelDef.EffectName
              item.schedulerKey = GetInst("MiniUIScheduler"):regGloabel(function()
                local model = item:getChild("model")
                if model then
                  local modelView = model:getOrInitModelView()
                  if modelView and item.EffectName then
                    modelView:playBackgroundEffect(fullPath, item.EffectName)
                  end
                end
              end, modelDef.Playtime / 10 + 1, 10000, 0, false)
            elseif item.schedulerKey then
              GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
              item.schedulerKey = nil
            end
            GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Exit, function()
              if item.schedulerKey then
                GetInst("MiniUIScheduler"):unreg(item.schedulerKey)
                item.schedulerKey = nil
              end
            end)
          end
        end
      end
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.uishoweffect or self.m_selectlib == UGCSelectorDef.selectorResource.uihideeffect or self.m_selectlib == UGCSelectorDef.selectorResource.uianimeffect then
      if model_bg then
        model_bg:setVisible(true)
      end
      g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_provider_element_animate, {
        node = icon,
        param = {
          animateId = def.id,
          loopCount = 1,
          duration = 1,
          delayTime = 0
        }
      })
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.uitexteffect then
      if model_bg then
        model_bg:setVisible(true)
      end
      title:setText("ABC123")
      icon:setVisible(false)
      title:setVisible(true)
      title:setColor({
        r = 255,
        g = 255,
        b = 255
      })
      title:setPosition(5, 26)
      g_developerUI:dispatcher(UIEditorMsg.DEVUI_MSG.trigger_provider_element_animate, {
        node = title,
        param = {
          animateId = def.id,
          loopCount = 1,
          duration = 1,
          delayTime = 0
        }
      })
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.lineanim then
      if model_bg then
        model_bg:setVisible(true)
      end
      if model then
        model:setVisible(false)
      end
    else
      if model_bg then
        model_bg:setVisible(false)
      end
      if model then
        model:setVisible(false)
      end
    end
    local scrollText = item:getChild("title2")
    if scrollText then
      local selectIdx = 0
      if self.m_selectlib == UGCSelectorDef.selectorResource.music or self.m_selectlib == UGCSelectorDef.selectorResource.buff or self.m_selectlib == UGCSelectorDef.selectorResource.motion or self.m_selectlib == UGCSelectorDef.selectorResource.effect or self.m_selectlib == UGCSelectorDef.selectorResource.lineanim then
        scrollText:setVisible(true)
        if not item.scrollText then
          item.scrollText = ClassList.VisualCodeScrollText.new({parent = item, rootNode = scrollText})
        end
        local name, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectlib, def.id or def.internalID)
        if name and type(name) == "string" then
          item.scrollText:SetText(name)
        elseif def.name and type(def.name) == "string" then
          item.scrollText:SetText(def.name)
        end
        selectIdx = 1
      else
        scrollText:setVisible(false)
        selectIdx = 0
      end
      local controller = item:getController("c2")
      if controller then
        controller:setSelectedIndex(selectIdx)
      end
    end
  end
end

function UGCSelectorLeftResource:OnItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  self:OnItemClickEvent(item)
end

function UGCSelectorLeftResource:OnItemClickEvent(item, inData)
  local data
  if inData then
    data = inData
  elseif item then
    local index = item:getCustomData()
    if self.m_rightType then
      data = self.m_Data[self.m_leftType][self.m_rightType][index]
    else
      data = self.m_Data[self.m_leftType][index]
    end
    if not data then
      return
    end
  end
  if not self.isVarEdit then
    local paramList
    if item and data then
      if self.m_selectlib == UGCSelectorDef.selectorResource.priture and data.addflag then
        self:OnUploadCustomPic()
        self:HideEditedIcon()
        return
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.model or self.m_selectlib == UGCSelectorDef.selectorResource.effect then
        self:HideEditedIcon()
        if self.m_selectlib == UGCSelectorDef.selectorResource.model and data.addflag then
          self:CreateAvator()
          return
        end
        self:ShowPreview(data)
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.material then
        self:ShowPreview(data)
      elseif data.addflag and data.FirstClassifyID and data.id == self.model.pluginAddId then
        self:OnAddNewCustomPlugin(data)
        self:HideEditedIcon()
        return
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.music then
        local curpath = self:GetSoundPath(data)
        if self.m_soundPlayPath == "" or self.m_soundPlayPath ~= curpath then
          self:PlayEffect(curpath, data.id, self.m_leftType)
          self.m_soundPlayPath = curpath
        else
          self:StopEffect(self.m_soundPlayPath, self.m_leftType)
          self.m_soundPlayPath = ""
        end
        local flag = item:getChild("music_flag")
        if flag then
          flag:setURL(self.m_soundPlayPath ~= "" and "ui://ugc_visualcode/music_stop" or "ui://ugc_visualcode/music_play")
        end
        if self.m_soundSelectix then
          local tmix = self.m_soundSelectix:getCustomData()
          if tmix ~= item:getCustomData() then
            local flag2 = self.m_soundSelectix:getChild("music_flag")
            if flag2 then
              flag2:setURL("ui://ugc_visualcode/music_play")
            end
          end
        end
        self.m_soundSelectix = item
        self:HideEditedIcon()
      elseif self:IsHaveCustomPlugin(self.m_selectlib) and data.edited and (self.m_currentSelectEditedItemData == nil or not self:IsSameItemData(self.m_currentSelectEditedItemData, data)) then
        local flag = item:getChild("music_flag")
        if flag then
          if self.m_currentSelectEditedItem and self.m_currentSelectEditedItem.getChild then
            local flagIcon = self.m_currentSelectEditedItem:getChild("music_flag")
            if flagIcon then
              flagIcon:setVisible(false)
            end
          end
          flag:setURL("ui://ugc_resourcesidebar/Image/icon_edit")
          flag:setVisible(true)
          self.m_currentSelectEditedItemData = data
          self.m_currentSelectEditedItem = item
        end
      elseif self:IsHaveCustomPlugin(self.m_selectlib) and data.edited and self:IsSameItemData(self.m_currentSelectEditedItemData, data) then
        self:EditSelectItem(data)
      else
        self:HideEditedIcon()
      end
      if data.name and data.name ~= "" then
        SceneEditorShowCenterTip(data.name, false, nil, true)
      else
        local name, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectlib, data.id or data.internalID)
        if name and name ~= "" then
          SceneEditorShowCenterTip(name, false, nil, true)
        end
      end
      local value = data.id or data.internalID
      if self.m_selectlib == UGCSelectorDef.selectorResource.music and value then
        local item = GetInst("ResourceDataManager"):GetCustomAudioItemById(value)
        if item and type(value) == "number" then
          value = -value
        end
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.model then
        if value and SSMgrShopModel:checkModeLockInEdit(value) then
          SSMgrShopModel:addModelInEdit(value)
        end
        if data and data.class and data.class == RES_MODEL_CLASS then
          local tmdata = self.m_Data[3]
          local needcopy = true
          if tmdata[3] then
            for i = 1, #tmdata[3] do
              if data.modelfilename == tmdata[3][i].modelfilename then
                needcopy = false
                break
              end
            end
          end
          if needcopy then
            self.m_Data[3] = self.m_Data[3] or {}
            table.insert(self.m_Data[3], data)
            ResourceCenter:moveResToClass(RES_MODEL_CLASS, MAP_MODEL_CLASS, data.folderIndex, 0, data.modelfilename, CUSTOM_MODEL_TYPE)
          end
        end
      elseif self.m_selectlib == UGCSelectorDef.selectorResource.buff and DefMgr and DefMgr.isCustomStatus and DefMgr:isCustomStatus(value) then
        value = value * 1000 + 1
      end
      self:ResetScrollText(item)
      if data.baseShape then
        paramList = {
          value = value,
          shapeId = "baseShape_" .. data.index
        }
      else
        paramList = {
          paramid = self.m_comdata.paramId,
          valuetype = self.m_comdata.valueType,
          value = value
        }
      end
    elseif self.m_comdata.defaultValue then
      paramList = {
        paramid = self.m_comdata.paramId,
        valuetype = self.m_comdata.valueType,
        value = self.m_comdata.defaultValue
      }
    end
    if item and data and self.m_selectlib == UGCSelectorDef.selectorResource.codeObject then
      paramList.actorType = data.VCEnterEnv.actorType
      paramList.actorId = data.VCEnterEnv.actorId
    end
    if item and data and self.m_selectlib == UGCSelectorDef.selectorResource.blueprint then
      paramList.type = data.type
      paramList.key = data.key
    elseif data and self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
      paramList.type = data.type
      paramList.value = data.key
    end
    if paramList then
      paramList.indexCfg = {
        mainType = self.m_selectlib,
        leftType = self.m_leftType,
        rightType = m_rightType
      }
    end
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.ON_ITEM_SELECTED, paramList)
  elseif item and data then
    if self.m_selectlib == UGCSelectorDef.selectorResource.model or self.m_selectlib == UGCSelectorDef.selectorResource.effect then
      if self.m_selectlib == UGCSelectorDef.selectorResource.model and data and data.addflag then
        self:CreateAvator()
        return
      end
      self:ShowPreview(data)
    end
    local name, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectlib, data.id or data.internalID)
    if name then
      SceneEditorShowCenterTip(name, false, nil, true)
    end
    GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.VAREDIT_CLICK_RESOURCE, data.id)
  end
end

function UGCSelectorLeftResource:AttachActorBody(actorBody)
  if not actorBody then
    return
  end
  if not self.widgets.previewmodel then
    return
  end
  local modelView = self.widgets.previewmodel:getOrInitModelView()
  if not modelView then
    return
  end
  self:DetachLastTimeActorBody()
  modelView:attachActorBody(actorBody, 0)
end

function UGCSelectorLeftResource:DetachLastTimeActorBody()
  if not self.widgets.previewmodel then
    return
  end
  local modelView = self.widgets.previewmodel:getOrInitModelView()
  if not modelView then
    return
  end
  local oldActorBody = modelView:getActorBody()
  if oldActorBody then
    modelView:detachActorBody(oldActorBody, 0)
  end
end

function UGCSelectorLeftResource:ShowPreview(data)
  if self.hidePreview then
    return
  end
  if self.m_selectlib == UGCSelectorDef.selectorResource.model then
    self.widgets.previewrepeat:setVisible(false)
    self.widgets.previewrepeatxt:setVisible(false)
    self.widgets.preview:getChild("bg"):setColor({
      r = 255,
      g = 255,
      b = 255
    })
    self.widgets.preview:setVisible(true)
    local id = data.id
    local ops = SplitModelIdString(id)
    if ops[1] == "item" or ops[1] == "block" then
      self.widgets.previewmodel:setVisible(false)
      self.widgets.previewpic:setVisible(true)
      MiniuiSetItemIcon(tonumber(ops[2]), self.widgets.previewpic)
      self:DetachLastTimeActorBody()
    elseif ops[1] == "mob" then
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local monsterId = tonumber(ops[2])
      local actorBody = UIActorBodyManager:getMonsterBody(monsterId, true)
      if not actorBody then
        return
      end
      local monsterDef = DefMgr:getMonsterDef(monsterId)
      local previewScale = monsterDef.PreScale
      local modelScale = monsterDef.ModelScale
      actorBody:setScale(previewScale * modelScale)
      self:AttachActorBody(actorBody)
    elseif ops[1] == "importmodel" or ops[1] == "fullycustom" or ops[1] == "custom" then
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local customModelName = ops[2]
      local modelActorBody = UIActorBodyManager:getCustomModelBody(customModelName)
      if not modelActorBody then
        return
      end
      self:AttachActorBody(modelActorBody)
      if data.modeltype == ACTOR_MODEL then
        self:PlayActorAnimationByIndex(customModelName, 0)
        return
      end
      local hasMotion = false
      if data.modeltype >= FULLY_BLOCK_MODEL and data.modeltype <= FULLY_ACTOR_MODEL or data.modeltype >= IMPORT_BLOCK_MODEL and data.modeltype <= IMPORT_MODEL_MAX then
        hasMotion = true
      end
      if hasMotion then
        local isFullyActorModel = data.modeltype == FULLY_ACTOR_MODEL
        if isFullyActorModel then
          self:PlayActorAnimationByIndex(customModelName, 1)
        else
          self:PlayActorAnimationByIndex(customModelName, 0)
        end
      end
    elseif ops[1] == "role" then
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local actorBody = UIActorBodyManager:getPlayerBody(tonumber(ops[2]), 0, 0, false, true, "")
      self:AttachActorBody(actorBody)
    elseif ops[1] == "skin" then
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local actorBody = UIActorBodyManager:getSkinBody(tonumber(ops[2]), false)
      self:AttachActorBody(actorBody)
    elseif ops[1] == "avator" then
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local actorBody = AvatarGetBodyByIndex(-1, nil, data.def)
      self:AttachActorBody(actorBody)
    end
  elseif self.m_selectlib == UGCSelectorDef.selectorResource.material then
    return
  elseif self.m_selectlib == UGCSelectorDef.selectorResource.effect then
    self.widgets.preview:getChild("bg"):setColor({
      r = 0,
      g = 0,
      b = 0
    })
    if data.id == 1203 or data.id == 1309 or data.id == 1606 then
      self.widgets.preview:getChild("bg"):setColor({
        r = 224,
        g = 233,
        b = 242
      })
    end
    self.widgets.preview:setVisible(true)
    self.widgets.previewpic:setVisible(false)
    self.widgets.previewpic:setVisible(false)
    self.widgets.previewmodel:setVisible(true)
    local def = DefMgr:getParticleDef(data.id)
    if def then
      local fullPath = GetValidEffectPath(def.EffectName)
      if gFunc_isFileExist(fullPath) then
        local modelView = self.widgets.previewmodel:getOrInitModelView()
        if not modelView then
          return
        end
        self:DetachLastTimeActorBody()
        self.widgets.previewrepeat:setVisible(def.PlayMode == 1)
        self.widgets.previewrepeatxt:setVisible(def.PlayMode == 1)
        local bgeffect = self.widgets.previewpic:getCustomData()
        if not bgeffect or bgeffect == "" then
          self.widgets.previewpic:setCustomData(fullPath)
          modelView:addBackgroundEffect(fullPath, 0, 20, 50)
          bgeffect = fullPath
          return
        end
        modelView:stopBackgroundEffect(bgeffect, "")
        modelView:playBackgroundEffect(bgeffect, def.EffectName)
      end
    end
  end
end

function UGCSelectorLeftResource:PlayActorAnimationByIndex(fileName, clickIndex)
  if not fileName then
    return
  end
  if type(clickIndex) ~= "number" then
    return
  end
  local MOTION_CONFIG = {
    [g_enum_comm.MotionType.CUSTOM] = {
      animationId = g_enum_comm.MotionType.CUSTOM,
      nameID = 12583,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_default"
    },
    [g_enum_comm.MotionType.STAND] = {
      animationId = g_enum_comm.MotionType.STAND,
      nameID = 12515,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_walk"
    },
    [g_enum_comm.MotionType.RUN] = {
      animationId = g_enum_comm.MotionType.RUN,
      nameID = 12516,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_run"
    },
    [g_enum_comm.MotionType.LIE_DOWN] = {
      animationId = g_enum_comm.MotionType.LIE_DOWN,
      nameID = 12517,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_lie"
    },
    [g_enum_comm.MotionType.SIT_DOWN] = {
      animationId = g_enum_comm.MotionType.SIT_DOWN,
      nameID = 12518,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_set"
    },
    [g_enum_comm.MotionType.SWIMMING] = {
      animationId = g_enum_comm.MotionType.SWIMMING,
      nameID = 12519,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_swim"
    },
    [g_enum_comm.MotionType.ATTACK] = {
      animationId = g_enum_comm.MotionType.ATTACK,
      nameID = 12520,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_atk"
    },
    [g_enum_comm.MotionType.DIE] = {
      animationId = g_enum_comm.MotionType.DIE,
      nameID = 12521,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_dead"
    },
    [g_enum_comm.MotionType.BEAR_ATTACK] = {
      animationId = g_enum_comm.MotionType.BEAR_ATTACK,
      nameID = 12522,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon_act_strike"
    },
    [g_enum_comm.MotionType.SAY_HELLO] = {
      animationId = g_enum_comm.MotionType.SAY_HELLO,
      nameID = 15250,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100140"
    },
    [g_enum_comm.MotionType.THINK_DOWN] = {
      animationId = g_enum_comm.MotionType.THINK_DOWN,
      nameID = 15251,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100162"
    },
    [g_enum_comm.MotionType.WEEP] = {
      animationId = g_enum_comm.MotionType.WEEP,
      nameID = 15252,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100159"
    },
    [g_enum_comm.MotionType.GET_ANGRY] = {
      animationId = g_enum_comm.MotionType.GET_ANGRY,
      nameID = 15253,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100158"
    },
    [g_enum_comm.MotionType.STRETCH_ONESELF] = {
      animationId = g_enum_comm.MotionType.STRETCH_ONESELF,
      nameID = 15254,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100163"
    },
    [g_enum_comm.MotionType.VICTORY] = {
      animationId = g_enum_comm.MotionType.VICTORY,
      nameID = 15255,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100155"
    },
    [g_enum_comm.MotionType.THANKS] = {
      animationId = g_enum_comm.MotionType.THANKS,
      nameID = 15256,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100131"
    },
    [g_enum_comm.MotionType.LEISURE_ACTION] = {
      animationId = g_enum_comm.MotionType.LEISURE_ACTION,
      nameID = 15257,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100130"
    },
    [g_enum_comm.MotionType.FALL_GROUND] = {
      animationId = g_enum_comm.MotionType.FALL_GROUND,
      nameID = 15258,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100157"
    },
    [g_enum_comm.MotionType.POSE] = {
      animationId = g_enum_comm.MotionType.POSE,
      nameID = 15259,
      icon = "ui://ugc_sceneeditor/resource/mainFrame/view/textures/icon100133"
    }
  }
  local virtualAnimationId = MOTION_CONFIG[clickIndex].animationId
  if virtualAnimationId == nil then
    return
  end
  local realAnimId = ARMotionCapture:GetMotionTypeToMotionID(virtualAnimationId)
  if realAnimId == nil then
    return
  end
  local modelView = self.widgets.previewmodel:getOrInitModelView()
  if not modelView then
    return
  end
  local actorBody = modelView:getActorBody()
  if actorBody then
    actorBody:playAnimBySeqId(realAnimId)
  end
end

function UGCSelectorLeftResource:RefreshItemIcon(gloaderComponent, itemData)
  if itemData.addflag then
    gloaderComponent:setURL("ui://ugc_visualcode/btn_add")
    return
  end
  if not itemData.id and not itemData.internalID then
    return
  end
  local help = GetInst("VisualCodeUIHelper")
  if self.m_selectlib == UGCSelectorDef.selectorResource.codeObject then
    GetInst("VisualCodeUIHelper"):RefreshItemIconByCodeObjectType(gloaderComponent, itemData.VCEnterEnv)
  elseif self.m_selectlib == UGCSelectorDef.selectorResource.blueprint then
    GetInst("UgcBluePrintDataManager"):SetGloaderShowBluePrint(gloaderComponent, itemData.type, itemData.key)
  elseif self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
    gloaderComponent:setURL(itemData.iconPath)
  else
    GetInst("UGCCommon"):RefItemIcon(gloaderComponent, self.m_selectlib, itemData.id or itemData.internalID)
  end
end

function UGCSelectorLeftResource:PlayEffect(soundPath, id, lefttype)
  m_playsound = GetInst("UGCCommon"):PlaySound(soundPath, id, lefttype, function(...)
    self:OnDownloadFinish(...)
  end)
end

function UGCSelectorLeftResource:OnDownloadFinish(user_data, val)
  if val == 0 then
    local rpath = user_data.savepath .. user_data.fileName
    if rpath == self.m_soundPlayPath and gFunc_isFileExist(self.m_soundPlayPath) and m_playsound then
      GetMusicManager():SetMusicPause(true)
      GetMusicManager():PlayTriggerSound2D(nil)
      if FmodSoundSystemEX then
        FmodSoundSystemEX:GetSingletonPtr():playTriggerFmodSound2D(self.m_soundPlayPath)
      end
    end
  end
end

function UGCSelectorLeftResource:StopEffect(soundPath, lefttype)
  GetInst("UGCCommon"):StopSound(soundPath, lefttype)
end

function UGCSelectorLeftResource:GetSoundPath(data)
  return GetInst("UGCCommon"):GetSoundPath(data)
end

function UGCSelectorLeftResource:CreateAvator()
  GetInst("UIManager"):Open("ShopCustomSkinEdit", {
    editType = 4,
    saveinmap = true,
    saveCallback = function()
      self:OnAvatorSave()
    end
  })
end

function UGCSelectorLeftResource:OnAvatorSave()
  local data = self.model:GetModelByTab({ix = 2})
  self.m_Data[2][1] = copy_table(data[1])
  self.m_Data[2][4] = copy_table(data[4])
  self:UpdatePageView(#self.m_Data[self.m_leftType][self.m_rightType], nil, nil)
end

function UGCSelectorLeftResource:UpdatePageView(itemcount, lefttab, righttab)
  if lefttab then
    if 0 < lefttab then
      self.widgets.lefttype:setVirtual()
      self.widgets.lefttype:setSelectedIndex(0)
    end
    self.widgets.lefttype:setNumItems(lefttab)
  end
  if righttab then
    if 0 < righttab then
      self.widgets.righttype:setVirtual()
      self.widgets.righttype:setSelectedIndex(0)
    end
    self.widgets.righttype:setNumItems(righttab)
  end
  if itemcount then
    if 0 < itemcount then
      self.widgets.list:setVirtual()
      self.widgets.list:setSelectedIndex(-1)
      if self.m_selectlib == UGCSelectorDef.selectorResource.blueprint or self.m_selectlib == UGCSelectorDef.selectorResource.customui or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxtemplate or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfilterlut or self.m_selectlib == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
        self.widgets.list:setColumnCount(2)
      else
        self.widgets.list:setColumnCount(3)
      end
    end
    self.widgets.list:setNumItems(itemcount)
  end
end

function UGCSelectorLeftResource:SetCurSelectType(itype, isWorldSkyCB)
  if not itype then
    return
  end
  local oldtype = self.m_selectlib
  local isWorldSkyCBOld = self.isWorldSkyCBCur
  self.m_leftType = 1
  local curController = self.widgets.mainframe:getController("c1")
  if curController then
    if itype == UGCSelectorDef.selectorResource.model or itype == UGCSelectorDef.selectorResource.priture or itype == UGCSelectorDef.selectorResource.codeObject then
      if itype == UGCSelectorDef.selectorResource.model then
        if oldtype ~= itype then
          self.m_Data = self.model:GetModel()
        end
      elseif itype == UGCSelectorDef.selectorResource.priture then
        if oldtype ~= itype or isWorldSkyCBOld ~= isWorldSkyCB then
          self.m_Data = self.model:GetPirture(isWorldSkyCB, true)
        end
      elseif itype == UGCSelectorDef.selectorResource.codeObject then
        self.m_Data = self.model:GetCodeObject()
      end
      curController:setSelectedIndex(1)
      self.m_rightType = 1
    else
      if itype == UGCSelectorDef.selectorResource.blueprint then
        self.m_Data = self.model.GetBluePrint()
      elseif itype == UGCSelectorDef.selectorResource.skyboxtemplate then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_resourcesidebar"
        })
        self.m_Data = self.model.GetSkyBoxTemplate()
      elseif itype == UGCSelectorDef.selectorResource.skyboxfiltertemplate then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_resourcesidebar"
        })
        self.m_Data = self.model.GetPostProcessTemplate()
      elseif itype == UGCSelectorDef.selectorResource.skyboxfilterlut then
        GetInst("MiniUIManager"):AddPackage({
          "miniui/miniworld/ugc_resourcesidebar"
        })
        self.m_Data = self.model.GetPostProcessLUTTemplate()
      elseif oldtype ~= itype then
        self.m_Data = self.model:GetData(itype)
      end
      self.m_rightType = nil
      curController:setSelectedIndex(0)
    end
  end
  self.isWorldSkyCBCur = isWorldSkyCB
  self.m_selectlib = itype
  local bjump = false
  if self.m_comdata.defaultValue then
    local leftype, ix = self:GetDefaultSelectIx(self.m_comdata.defaultValue)
    if leftype and ix then
      self.m_rightType = 1
      self.m_leftType = 0
      self.m_currentSelectEditedItemData = self.m_Data[leftype][ix]
      self:UpdatePageView(nil, self.m_Data.tcount, nil)
      self:JumpToSelectedItem(leftype, ix)
      bjump = true
    end
  end
  if not bjump and self.m_Data then
    if #self.m_Data > 0 then
      if self.m_rightType then
        self:UpdatePageView(#self.m_Data[self.m_leftType][self.m_rightType], self.m_Data.tcount, #self.m_Data[self.m_leftType])
      else
        self:UpdatePageView(#self.m_Data[self.m_leftType], self.m_Data.tcount)
      end
    else
      self:UpdatePageView(0, 0, 0)
      if self.m_selectlib == UGCSelectorDef.selectorResource.devskin then
        ShowGameTips(GetS(25104))
      end
    end
  end
  self:DetachLastTimeActorBody()
  self.m_attachActorBody = false
  self.m_soundPlayPath = ""
  self.m_soundSelectix = nil
end

function UGCSelectorLeftResource:IsVisible()
  return self.mainPanel:isVisible()
end

function UGCSelectorLeftResource:OnSearchBtnClick()
  self:OnShowSearchFrame()
end

function UGCSelectorLeftResource:HidePreViewAndStopAudio(leftType)
  self.widgets.preview:setVisible(false)
  if self.m_selectlib == UGCSelectorDef.selectorResource.music then
    if self.m_soundPlayPath ~= "" then
      self:StopEffect(self.m_soundPlayPath, leftType)
    end
    self.m_soundPlayPath = ""
    self.m_soundSelectix = nil
  end
end

function UGCSelectorLeftResource:JumpToSelectedItem(typeId, itemIndex)
  self:SetLeftTypeById(typeId)
  self.widgets.lefttype:setSelectedIndex(typeId - 1)
  if self.m_rightType then
    self.widgets.righttype:setSelectedIndex(0)
  end
  self.widgets.list:setSelectedIndex(itemIndex - 1)
  self.widgets.list:scrollToView(itemIndex - 1, false)
  local children = self.widgets.list:getChildren()
  if children and children[itemIndex] then
    self:ResetScrollText(children[itemIndex])
  end
end

function UGCSelectorLeftResource:OnShowSearchFrame()
  if self.m_selectlib == UGCSelectorDef.selectorResource.model or self.m_selectlib == UGCSelectorDef.selectorResource.priture then
    for i = 1, #self.m_Data do
      if self.m_Data[i] and self.m_Data[i].next then
        if self.m_selectlib == UGCSelectorDef.selectorResource.model then
          self.m_Data[i] = self.model:GetModelByTab(self.m_Data[i].next)
        elseif self.m_selectlib == UGCSelectorDef.selectorResource.priture then
          self.m_Data[i] = self.model:GetPirtureByTab(self.m_Data[i].next, self.isWorldSkyCBCur)
        end
      end
    end
  end
  if not self.searchPanel then
    local param = {
      root = self.widgets.searchFrame,
      ctrl = self
    }
    self.searchPanel = ClassList.UGCSelectorLeftSearch.new(param)
  end
  self:HidePreViewAndStopAudio(self.m_leftType)
  self.searchPanel:OnShow(self.m_selectlib)
  self.isSearching = true
end

function UGCSelectorLeftResource:GetDefaultSelectIx(defaultValue)
  if not defaultValue then
    return
  end
  if self.m_selectlib == UGCSelectorDef.selectorResource.music then
    defaultValue = math.abs(defaultValue)
  end
  if self.m_selectlib == UGCSelectorDef.selectorResource.model or self.m_selectlib == UGCSelectorDef.selectorResource.priture or self.m_selectlib == UGCSelectorDef.selectorResource.codeObject then
    for i = 1, #self.m_Data do
      local v = self.m_Data[i][1]
      if v then
        for j = 1, #v do
          if v[j].id == defaultValue or v[j].internalID == defaultValue then
            return i, j
          end
        end
      end
    end
  else
    for i = 1, #self.m_Data do
      local v = self.m_Data[i]
      for j = 1, #v do
        if v[j].id == defaultValue or v[j].internalID == defaultValue then
          return i, j
        end
      end
    end
  end
end

function UGCSelectorLeftResource:OnUploadCustomPic()
  local resClass = PUBLIC_LIB
  local tabs = self.model.GetPirtureTabIdInfo()
  if tabs[self.m_leftType] == self.model.CUSTOMPIC_MAPLIB then
    resClass = MAP_LIB
  end
  local folderIndex = math.max(self.m_rightType - 1 - 1, 0)
  local resourceCenterCustomPicMgrCtrl = GetInst("UIManager"):GetCtrl("ResourceCenterCustomPicMgr")
  if resourceCenterCustomPicMgrCtrl then
    threadpool:work(function()
      threadpool:wait(0.01)
      resourceCenterCustomPicMgrCtrl:OnUploadPicForVisualCodePicSelector(resClass, folderIndex)
    end)
  end
end

function UGCSelectorLeftResource:OnAfterUploadCustomPic()
  local tabs = self.model.GetPirtureTabIdInfo()
  local curType = tabs[self.m_leftType]
  local ix = self.m_leftType
  if self.m_Data[ix] then
    self.m_leftType = ix
    if self.m_selectlib == UGCSelectorDef.selectorResource.priture then
      self.m_Data[ix] = self.model:GetPirtureByTab({ix = ix, type = curType}, self.isWorldSkyCBCur)
    end
    if not self.m_Data[ix].subtab then
      self.m_rightType = nil
      self:UpdatePageView(#self.m_Data[ix])
    else
      self.m_rightType = 1
      self:UpdatePageView(#self.m_Data[ix][self.m_rightType], nil, self.m_Data[ix].subtab)
    end
  else
    self.m_leftType = ix
    self:UpdatePageView(0)
  end
  if curType == self.model.CUSTOMPIC_MAPLIB and ix < #self.m_Data then
    self.m_Data[ix + 1].next = {
      ix = ix + 1,
      type = DEVUI_ICONRES_TYPE_CUSTOMPIC
    }
  end
end

function UGCSelectorLeftResource:OnAddNewCustomPlugin(data)
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      ShowGameTips(GetS(300138), 3)
      return
    end
  end
  local SelectorType = data.FirstClassifyID
  if SelectorType and SelectorType < 10 then
    local uuid = ModMgr:getMapDefaultModUUID()
    local gamemod = ModMgr:getMapModByUUID(uuid)
    local moddesc = ModMgr:getMapModDescByUUID(uuid)
    if gamemod and moddesc then
      ModEditorMgr:requestEditMod(moddesc, gamemod)
    else
      return
    end
  elseif SelectorType == 999 then
    local ModelType = data.SecondClassifyID
    if self.parent and self.parent.ShowAddModel then
      self.parent:ShowAddModel(ModelType)
    end
  end
  local configtype = self.model.NewEditType[data.FirstClassifyID]
  if not configtype then
    return
  end
  threadpool:work(function()
    self:SetMouseWheelEnable(false)
    SelectorType = configtype.ID
    local EditID, strType, id
    if self.m_selectlib == UGCSelectorDef.selectorResource.equip then
      strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTempWithTriggerType(SelectorType, 9)
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.Projectile then
      strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTempWithTriggerType(SelectorType, 12)
    else
      strType, id = GetInst("ModsLibSelectorMgr"):OpenSelectorTemp(SelectorType)
    end
    if strType then
      if strType == "selecttemplate" then
        local filter
        if self.m_selectlib == UGCSelectorDef.selectorResource.equip then
          function filter(data)
            for i, value in ipairs(data) do
              if value.datalist ~= nil then
                local newList = {}
                
                for index, innerData in ipairs(value.datalist) do
                  if innerData.def and innerData.def.CopyID <= 0 and innerData.def.TriggerType and innerData.def.TriggerType == 9 then
                    table.insert(newList, innerData)
                  end
                end
                value.datalist = newList
              end
            end
            return data
          end
        elseif self.m_selectlib == UGCSelectorDef.selectorResource.Projectile then
          function filter(data)
            for i, value in ipairs(data) do
              if value.datalist ~= nil then
                local newList = {}
                
                for index, innerData in ipairs(value.datalist) do
                  if innerData.def and innerData.def.CopyID <= 0 and innerData.def.TriggerType and innerData.def.TriggerType == 12 then
                    table.insert(newList, innerData)
                  end
                end
                value.datalist = newList
              end
            end
            return data
          end
        else
          function filter(data)
            for i, value in ipairs(data) do
              if value.datalist ~= nil then
                local newList = {}
                
                for index, innerData in ipairs(value.datalist) do
                  if innerData.def and innerData.def.CopyID <= 0 then
                    table.insert(newList, innerData)
                  end
                end
                value.datalist = newList
              end
            end
            return data
          end
        end
        if filter then
          local strType, id = GetInst("ModsLibSelectorMgr"):OpenSelector(SelectorType, true, nil, filter)
          if "ok" == strType then
            EditID = id
          else
          end
        end
      elseif strType == "new" then
        if SelectorType == 3 then
          if self.m_selectlib == UGCSelectorDef.selectorResource.equip then
            EditID = 10114
          elseif self.m_selectlib == UGCSelectorDef.selectorResource.Projectile then
            EditID = 10103
          else
            local param = {}
            
            function param.OnClose(ItemId)
              if ItemId and 0 < ItemId then
                EditID = ItemId
                self:CreatePlugin(EditID, data)
              else
                self:SetMouseWheelEnable(true)
              end
            end
            
            ModsLibItemTypeSelect_Open(param)
            return
          end
        else
          EditID = configtype.DefaultID
        end
      else
        if strType == "ok" then
          EditID = id
        else
        end
      end
    end
    if EditID then
      self:CreatePlugin(EditID, data)
    else
      self:SetMouseWheelEnable(true)
    end
  end)
end

function UGCSelectorLeftResource:CreatePlugin(id, data)
  local cfg = self.model.NewEditType[data.FirstClassifyID]
  if id and 0 < id and cfg then
    local def = cfg.getdef(id)
    if def then
      _G.NewInterfaceEditPlugin = true
      GetInst("PluginDataManager"):SetEditorFlag(2)
      SetSingleEditorFrame(cfg.key, def, 0 < id, true)
      self.m_isNewCustomPlugin = true
      self:SetMouseWheelEnable(false)
    end
  end
end

function UGCSelectorLeftResource:OnRefreshCurrentCustomPlugin()
  self:SetMouseWheelEnable(true)
  local oldLeftTypeDataNum = #self.m_Data[self.m_leftType]
  self.model:SetModifyPluginData(self.m_currentSelectEditedItemData)
  if self.m_selectlib == UGCSelectorDef.selectorResource.model or self.m_selectlib == UGCSelectorDef.selectorResource.priture then
    if self.m_selectlib == UGCSelectorDef.selectorResource.model then
      self.m_Data = self.model:GetModel()
    elseif self.m_selectlib == UGCSelectorDef.selectorResource.priture then
      self.m_Data = self.model:GetModel()
    end
  else
    self.model:ResetResDataByType(self.m_selectlib)
    self.m_Data = self.model:GetData(self.m_selectlib)
  end
  self.model:SetModifyPluginData(nil)
  local tebType, index
  if self.m_currentSelectEditedItemData and self.m_currentSelectEditedItemData.id then
    tebType, index = self:GetDefaultSelectIx(self.m_currentSelectEditedItemData.id)
  end
  if oldLeftTypeDataNum < #self.m_Data[self.m_leftType] and self.m_isNewCustomPlugin then
    tebType = self.m_leftType
    index = #self.m_Data[tebType]
    self.m_isNewCustomPlugin = false
  end
  if tebType and index then
    self.m_currentSelectEditedItemData = self.m_Data[tebType][index]
  end
  local ix = self.m_leftType
  if self.m_Data[ix] then
    if not self.m_Data[ix].subtab then
      self.m_rightType = nil
      self:UpdatePageView(#self.m_Data[ix])
    else
      self.m_rightType = 1
      self:UpdatePageView(#self.m_Data[ix][self.m_rightType], nil, self.m_Data[ix].subtab)
    end
  else
    self:UpdatePageView(0)
  end
  if tebType and index then
    self:JumpToSelectedItem(tebType, index)
  end
  local paramList = {
    paramid = self.m_comdata.paramId,
    valuetype = self.m_comdata.valueType,
    value = self.m_currentSelectEditedItemData.id
  }
  GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.ON_ITEM_SELECTED, paramList)
end

function UGCSelectorLeftResource:IsHaveCustomPlugin(libType)
  if libType == UGCSelectorDef.selectorResource.Projectile then
    return true
  elseif libType == UGCSelectorDef.selectorResource.item then
    return true
  elseif libType == UGCSelectorDef.selectorResource.equip then
    return true
  elseif libType == UGCSelectorDef.selectorResource.buff then
    return true
  elseif libType == UGCSelectorDef.selectorResource.creature then
    return true
  elseif libType == UGCSelectorDef.selectorResource.block then
    return true
  end
  return false
end

function UGCSelectorLeftResource:EditSelectItem(itemData)
  if self:IsMultiPlayer() then
    ShowGameTips(GetS(300012), 3)
    return
  end
  if self:IsSinglePlayerOthersMap() then
    ShowGameTips(GetS(300014), 3)
    return
  end
  if not itemData then
    return
  end
  local tempIsBan = CheckAllServerBan(itemData.id) and AccountManager:getMultiPlayer() > 0
  if tempIsBan then
    return
  end
  local EditType = {
    [1] = "block",
    [2] = "actor",
    [3] = "item",
    [6] = "status"
  }
  if not EditType[itemData.FirstClassifyID] then
    return
  end
  local param = {
    type = EditType[itemData.FirstClassifyID],
    id = itemData.id,
    library = 1,
    uuid = itemData.uuid or "",
    fromTrigger = true
  }
  if param.type == "item" then
    if 1 <= itemData.TriggerType and itemData.TriggerType <= 5 then
      param.type = "block"
    elseif itemData.TriggerType == 11 then
      param.type = "actor"
    end
  end
  if param.type == "actor" and itemData.TriggerType == 11 then
    if itemData.InvolvedID then
      param.id = itemData.InvolvedID
    elseif itemData.CopyID == 13400 then
      local def = ItemDefCsv:get(itemData.id)
      if def then
        param.id = def.InvolvedID
      else
        return
      end
    elseif g_EggToMonster[itemData.id] then
      param.id = g_EggToMonster[itemData.id]
    else
      param.id = math.floor(itemData.id % 10000)
    end
  end
  GetInst("PluginDataManager"):SetEditorFlag(1)
  GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.objectOperate.obj_operate_edit, param)
  self:SetMouseWheelEnable(false)
end

function UGCSelectorLeftResource:IsMultiPlayer()
  if AccountManager and AccountManager:getMultiPlayer() > 0 then
    return true
  end
  return false
end

function UGCSelectorLeftResource:IsSinglePlayerOthersMap()
  if AccountManager then
    local worldDesc = AccountManager:getCurWorldDesc()
    if AccountManager:getMultiPlayer() == 0 and worldDesc and worldDesc.realowneruin ~= AccountManager:getUin() then
      return true
    end
  end
  return false
end

function UGCSelectorLeftResource:IsSameItemData(itemData1, itemData2)
  if itemData1.id and itemData1.name and itemData2.id and itemData2.name and itemData1.id == itemData2.id and itemData1.name == itemData2.name then
    return true
  end
  return false
end

function UGCSelectorLeftResource:HideEditedIcon()
  if self.m_currentSelectEditedItem and self.m_currentSelectEditedItem.getChild then
    local flagIcon = self.m_currentSelectEditedItem:getChild("music_flag")
    if flagIcon then
      flagIcon:setVisible(false)
    end
  end
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
end

function UGCSelectorLeftResource:SetMouseWheelEnable(enable)
  GetInst("UGCSelectorMsgHandler"):dispatcher(UGCSelectorDef.msg.SET_STAGE_LAYER_MOUSE_WHEEL, enable)
  if self.widgets.list then
    local srollpane = self.widgets.list:getScrollPane()
    if srollpane and srollpane.setMouseWheelEnabled then
      srollpane:setMouseWheelEnabled(enable)
    end
  end
end

function UGCSelectorLeftResource:ResetScrollText(item)
  if (self.m_selectlib == UGCSelectorDef.selectorResource.music or self.m_selectlib == UGCSelectorDef.selectorResource.buff or self.m_selectlib == UGCSelectorDef.selectorResource.motion or self.m_selectlib == UGCSelectorDef.selectorResource.effect or self.m_selectlib == UGCSelectorDef.selectorResource.lineanim) and self.widgets.list then
    local children = self.widgets.list:getChildren()
    if children and 0 < #children then
      for i = 1, #children do
        local child = children[i]
        if child and child.scrollText then
          child.scrollText:SetEnable(false)
          child.scrollText:DealScrollTextAlign()
        end
      end
    end
    if item and item.scrollText then
      item.scrollText:SetEnable(true)
    end
  end
end

function UGCSelectorLeftResource:CheckWorldSkyTexCB(cfgId)
  if not cfgId then
    return false
  end
  return cfgId == 3010008
end
