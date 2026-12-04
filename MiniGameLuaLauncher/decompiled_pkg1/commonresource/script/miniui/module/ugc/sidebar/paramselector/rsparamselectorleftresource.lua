local RSParamSelectorLeftResource = ClassEx("RSParamSelectorLeftResource")
local m_playsound = false

function RSParamSelectorLeftResource:Init(param)
  if not param.root then
    return
  end
  self.mainPanel = param.root
  self.model = ClassList.RSParamSelectorResourceData.new()
  self.m_Data = nil
  self.m_selectlib = nil
  self.m_leftType = nil
  self.m_rightType = nil
  self.m_comdata = nil
  self.m_lastparname = ""
  self.m_attachActorBody = false
  self.m_soundSelectix = nil
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
  self.m_isNewCustomPlugin = false
  self.bluePrintId = nil
  self:LinkUI()
  self:RegisterEvent()
end

function RSParamSelectorLeftResource:OnShow(param, isInit)
  if self.mainPanel then
    self.mainPanel:setVisible(true)
  end
  self.widgets.preview:setVisible(false)
  if isInit then
    self.m_comdata = param
    if param then
      self:SetCurSelectType(param.itype)
    end
  end
  local curController = self.mainPanel:getController("c1")
  if curController then
    curController:setSelectedIndex(0)
  end
end

function RSParamSelectorLeftResource:OnHide()
  if self.mainPanel then
    self.mainPanel:setVisible(false)
  end
end

function RSParamSelectorLeftResource:OnRemove()
  self:UnRegisterEvent()
  self.model:Clear()
end

function RSParamSelectorLeftResource:LinkUI()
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

function RSParamSelectorLeftResource:GetResult()
  return self.result
end

function RSParamSelectorLeftResource:RegisterEvent()
  self.m_eventkeys = {}
  self.m_renders = {}
  self.m_renders.lefttype = FuiRegCallBack(self.widgets.lefttype, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnLeftTypeTabRenderer then
      self:OnLeftTypeTabRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.lefttype = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.lefttype, UIEventType_ClickItem, function(obj, context)
    if self.OnLeftTypeTabClick then
      self:OnLeftTypeTabClick(obj, context)
    end
  end)
  self.m_renders.righttype = FuiRegCallBack(self.widgets.righttype, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnRightTypeTabRenderer then
      self:OnRightTypeTabRenderer(comp, idx, obj)
    end
  end)
  self.m_eventkeys.righttype = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.righttype, UIEventType_ClickItem, function(obj, context)
    if self.OnRightTypeTabClick then
      self:OnRightTypeTabClick(obj, context)
    end
  end)
  self.m_renders.list = FuiRegCallBack(self.widgets.list, "GList.itemRenderer", function(comp, idx, obj)
    if self.OnItemRenderer then
      self:OnItemRenderer(comp, idx, obj)
    end
  end)
  self.m_providerHandle = FuiRegCallBack(self.widgets.list, "GList.itemProvider", function(comp, index)
    if self.OnItemProvider then
      return self:OnItemProvider(comp, index)
    end
    return "ui://ugc_resourcesidebar/ItemBtn"
  end)
  self.m_eventkeys.list = GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.list, UIEventType_ClickItem, function(obj, context)
    if self.OnItemClick then
      self:OnItemClick(obj, context)
    end
  end)
end

function RSParamSelectorLeftResource:UnRegisterEvent()
  if self.m_renders then
    for k, v in pairs(self.m_renders) do
      if v and self.widgets[k] then
        FuiUnRegCallBack(self.widgets[k], v)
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
    FuiUnRegCallBack(self.widgets.list, self.m_providerHandle)
    self.m_providerHandle = nil
  end
end

function RSParamSelectorLeftResource:OnLeftTypeTabRenderer(comp, idx, obj)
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

function RSParamSelectorLeftResource:SetLeftTypeById(ix)
  if ix == self.m_leftType then
    return
  end
  local oldtype = self.m_leftType
  if self.m_Data[ix] then
    self.m_leftType = ix
    if self.m_rightType and self.m_Data[ix].next then
      if self.m_selectlib == SceneEditorUIDef.selectorResource.model then
        self.m_Data[ix] = self.model:GetModelByTab(self.m_Data[ix].next)
      elseif self.m_selectlib == SceneEditorUIDef.selectorResource.material then
        self.m_Data[ix] = self.model:GetMaterialByTab(self.m_Data[ix].next)
      end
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
end

function RSParamSelectorLeftResource:OnLeftTypeTabClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GObject")
  local ix = item:getCustomData()
  self:SetLeftTypeById(ix)
end

function RSParamSelectorLeftResource:OnRightTypeTabRenderer(comp, idx, obj)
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

function RSParamSelectorLeftResource:OnRightTypeTabClick(obj, context)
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

function RSParamSelectorLeftResource:OnItemProvider(comp, index)
  return "ui://ugc_resourcesidebar/ItemBtn"
end

function RSParamSelectorLeftResource:OnItemRenderer(comp, idx, obj)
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

function RSParamSelectorLeftResource:UpdateItemUI(item, def, index)
  if item and def then
    item:setCustomData(index)
    local icon = item:getChild("icon")
    if icon then
      icon:setVisible(true)
      self:RefreshItemIcon(icon, def)
    end
    local flag = item:getChild("music_flag")
    if flag then
      flag:setVisible(false)
    end
    local scrollText = item:getChild("title2")
    if scrollText then
      local selectIdx = 0
      scrollText:setVisible(false)
    end
  end
end

function RSParamSelectorLeftResource:OnItemClick(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GButton")
  self:OnItemClickEvent(item)
end

function RSParamSelectorLeftResource:OnItemClickEvent(item, inData)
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
  local paramList
  if item and data then
    if self.m_selectlib == SceneEditorUIDef.selectorResource.model then
      self:HideEditedIcon()
      if data.addflag then
        self:CreateAvator()
        return
      end
      self:ShowPreview(data)
    end
    local name, _ = GetInst("VisualCodeDataManager"):GetResoureName(self.m_selectlib, data.id or data.internalID)
    if name then
      SceneEditorShowCenterTip(name, false, nil, true)
    elseif data.name and data.name ~= "" then
      SceneEditorShowCenterTip(data.name, false, nil, true)
    elseif self.m_selectlib == SceneEditorUIDef.selectorResource.material then
      local ops = utils.split(data.id, "_")
      if ops[1] == "mat" then
        local csvConfig = GetInst("CsvConfig")
        local row = csvConfig:GetOneLineById("ResMaterial", tonumber(ops[2]))
        if row and row.Name then
          SceneEditorShowCenterTip(row.Name, false, nil, true)
        end
      end
    end
    local value = data.id or data.internalID
    if self.m_selectlib == SceneEditorUIDef.selectorResource.model then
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
    end
    if data.baseShape then
      paramList = {
        value = value,
        shapeId = "baseShape_" .. data.index
      }
    else
      paramList = {value = value}
    end
    GetInst("SceneEditorMsgHandler"):dispatcher(SceneEditorUIDef.common.param_selector_item_selected, paramList)
  elseif self.m_comdata.defaultValue then
    paramList = {
      paramid = self.m_comdata.paramId,
      valuetype = self.m_comdata.valueType,
      value = self.m_comdata.defaultValue
    }
  end
end

function RSParamSelectorLeftResource:AttachActorBody(actorBody)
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

function RSParamSelectorLeftResource:DetachLastTimeActorBody()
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

function RSParamSelectorLeftResource:ShowPreview(data)
  if self.m_selectlib == SceneEditorUIDef.selectorResource.model then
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
    elseif ops[1] == "UGCOmod" or ops[1] == "UGCObj" then
      local restype
      if ops[1] == "UGCOmod" then
        restype = UgcAssetType.OMOD
      elseif ops[1] == "UGCObj" then
        restype = UgcAssetType.OBJ
      end
      local modelfilename = ops[2]
      self.widgets.previewpic:setVisible(false)
      self.widgets.previewmodel:setVisible(true)
      local modelActorBody = UIActorBodyManager:getUgcModelBody(modelfilename, restype)
      if not modelActorBody then
        return
      end
      self:AttachActorBody(modelActorBody)
      if ops[1] == "UGCOmod" then
        self:PlayActorAnimationByIndex(modelfilename, 0)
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
  end
end

function RSParamSelectorLeftResource:PlayActorAnimationByIndex(fileName, clickIndex)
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

function RSParamSelectorLeftResource:RefreshItemIcon(gloaderComponent, itemData)
  if itemData.addflag then
    gloaderComponent:setURL("ui://ugc_visualcode/btn_add")
    return
  end
  if not itemData.id and not itemData.internalID and not itemData.iconPath then
    return
  end
  GetInst("UGCCommon"):RefItemIcon(gloaderComponent, self.m_selectlib, itemData.id or itemData.internalID)
end

function RSParamSelectorLeftResource:CreateAvator()
  GetInst("UIManager"):Open("ShopCustomSkinEdit", {
    editType = 4,
    saveinmap = true,
    saveCallback = function()
      self:OnAvatorSave()
    end
  })
end

function RSParamSelectorLeftResource:OnAvatorSave()
  local data = self.model:GetModelByTab({ix = 2})
  self.m_Data[2][1] = copy_table(data[1])
  self.m_Data[2][4] = copy_table(data[4])
  self:UpdatePageView(#self.m_Data[self.m_leftType][self.m_rightType], nil, nil)
end

function RSParamSelectorLeftResource:UpdatePageView(itemcount, lefttab, righttab)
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
    end
    self.widgets.list:setNumItems(itemcount)
  end
end

function RSParamSelectorLeftResource:SetCurSelectType(itype)
  if not itype then
    return
  end
  local oldtype = self.m_selectlib
  self.m_leftType = 1
  local curController = self.widgets.mainframe:getController("c1")
  if curController then
    if itype == SceneEditorUIDef.selectorResource.model then
      if oldtype ~= itype then
        self.m_Data = self.model:GetModel()
      end
    elseif itype == SceneEditorUIDef.selectorResource.material and oldtype ~= itype then
      self.m_Data = self.model:GetMaterial()
    end
    curController:setSelectedIndex(1)
    self.m_rightType = 1
  end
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
    end
  end
  self:DetachLastTimeActorBody()
  self.m_lastparname = ""
  self.m_attachActorBody = false
end

function RSParamSelectorLeftResource:IsVisible()
  return self.mainPanel:isVisible()
end

function RSParamSelectorLeftResource:HidePreViewAndStopAudio(leftType)
  self.widgets.preview:setVisible(false)
end

function RSParamSelectorLeftResource:JumpToSelectedItem(typeId, itemIndex)
  self:SetLeftTypeById(typeId)
  self.widgets.lefttype:setSelectedIndex(typeId - 1)
  if self.m_rightType then
    self.widgets.righttype:setSelectedIndex(0)
  end
  self.widgets.list:setSelectedIndex(itemIndex - 1)
  self.widgets.list:scrollToView(itemIndex - 1, false)
end

function RSParamSelectorLeftResource:GetDefaultSelectIx(defaultValue)
  if not defaultValue then
    return
  end
  if self.m_selectlib == SceneEditorUIDef.selectorResource.model then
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

function RSParamSelectorLeftResource:HideEditedIcon()
  self.m_currentSelectEditedItemData = nil
  self.m_currentSelectEditedItem = nil
end
