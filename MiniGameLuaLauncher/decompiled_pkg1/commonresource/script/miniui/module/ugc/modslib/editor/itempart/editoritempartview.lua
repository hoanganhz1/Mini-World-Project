local EditorItemPartView = ClassEx("EditorItemPartView", ClassList.UIBaseView)

function EditorItemPartView:Create(param)
  return ClassList.EditorItemPartView.new(param)
end

function EditorItemPartView:Init()
  self.root:makeFullScreen()
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(2400)
end

function EditorItemPartView:Refresh()
  self:IntTabListView()
  self:BindModelView()
  self:InitFuncBtn()
  self:UpdateTitle()
end

function EditorItemPartView:Reset()
  self:DetachModelView()
end

function EditorItemPartView:IntTabListView()
  local count = #self.define.actionCfg
  self.widgets.tabList:setNumItems(count)
  self.widgets.tabList:setSelectedIndex(0)
end

function EditorItemPartView:BindModelView()
  local modelView = self.widgets.modelView:getOrInitModelView()
  if not modelView then
    return
  end
  if modelView.setCameraAngle then
    modelView:setCameraAngle(0, 0, 0)
  end
  if modelView.setCameraPosition then
    modelView:setCameraPosition(0, 100, -500)
  end
  local rolemodelID = AccountManager:getRoleModel()
  local playerBody = UIActorBodyManager:getPlayerBody(rolemodelID, 0, 0, true, false, "")
  playerBody = tolua.cast(playerBody, "ActorBody")
  if playerBody then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:attachActorBody(playerBody, 0)
    else
    end
    modelView:setActorPosition(0, 10, 50)
    playerBody:playAnimBySeqId(100108)
  end
end

function EditorItemPartView:DetachModelView()
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  local playerBody = modelView:getActorBody()
  if playerBody then
    self:takeoffCustomEquip()
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      modelView:detachActorBody(playerBody, 0)
    else
    end
  end
end

function EditorItemPartView:takeoffCustomEquip()
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  local playerBody = modelView:getActorBody()
  playerBody = tolua.cast(playerBody, "ActorBody")
  if playerBody then
    playerBody:takeoffCustomEquip(self.define.partSlot)
  end
end

function EditorItemPartView:InitFuncBtn()
  local FuncBtnCfg = self.define.FuncBtnCfg
  for i = 1, self.define.FuncBtnCount do
    local icon = self.widgets["funcBtn" .. i]:getChild("icon")
    if icon then
      icon:setIcon(FuncBtnCfg[i].icon)
    end
    local sliderTitle = self.widgets["sliderTitle" .. i]
    local sliderVal = self.widgets["sliderValue" .. i]
    if sliderTitle then
      sliderTitle:setColor({
        r = FuncBtnCfg[i].r,
        g = FuncBtnCfg[i].g,
        b = FuncBtnCfg[i].b
      })
      sliderVal:setColor({
        r = FuncBtnCfg[i].r,
        g = FuncBtnCfg[i].g,
        b = FuncBtnCfg[i].b
      })
    end
  end
end

function EditorItemPartView:UpdateTitle()
  local defaultTitle = GetS(33040)
  local txtTitle = GetInst("ModsLibEditorItemPartMgr"):GetCurSlotTypeBtnName() or defaultTitle
  txtTitle = string.format("%s(%s)", GetS(33014), txtTitle)
  self.widgets.title:setText(txtTitle)
end

function EditorItemPartView:UpdateIconFrame(curPartData)
  local itemId = curPartData.RelevantID or 0
  local modelType, custommodel
  if curPartData.MeshType then
    if curPartData.MeshType == CUSTOM_GEN_MESH then
      modelType = "custommodel"
      custommodel = curPartData.Model
    elseif curPartData.MeshType == FULLY_CUSTOM_GEN_MESH then
      modelType = "fullycustommodel"
      custommodel = curPartData.Model
    elseif curPartData.MeshType == IMPORT_MODEL_GEN_MESH then
      modelType = "importcustommodel"
      custommodel = curPartData.Model
    end
  end
  self:UpdateModelSelectBtn(itemId, modelType, custommodel)
end

function EditorItemPartView:UpdatePartFrame(curIndex, curPartData)
  for i = 1, #self.define.PartTabBtnCfg do
    self.widgets["topPartBtn" .. i]:setTitle(self.define.PartTabBtnCfg[i].txtName)
    if i == curIndex then
      self.widgets["topPartBtn" .. i]:setSelected(true)
    else
      self.widgets["topPartBtn" .. i]:setSelected(false)
    end
  end
  self:UpdateIconFrame(curPartData)
  local txtName = self:GetAnchorNameByAnchorId(curPartData.nAnchorID)
  self:UpdateAnchorBtn(txtName)
  self:bindCoord2Anchor(curPartData.nAnchorID)
end

function EditorItemPartView:GetAnchorNameByAnchorId(anchorid)
  for i = 1, #self.define.AnchorCfg do
    if anchorid == self.define.AnchorCfg[i].anchorid then
      return self.define.AnchorCfg[i].txtName
    end
  end
  return ""
end

function EditorItemPartView:UpdateModelSelectBtn(itemId, modelType, custommodel)
  local addIcon = self.widgets.addIcon
  local icon = self.widgets.icon
  local delBtn = self.widgets.delBtn
  if itemId and 0 < itemId or custommodel and custommodel ~= "" and modelType then
    addIcon:setVisible(false)
    delBtn:setVisible(true)
    icon:setVisible(true)
    local extraData = {}
    extraData.modelType = modelType
    extraData.custommodel = custommodel
    GetInst("ModsLibSelectorMgr"):MiniUIPublicSetCellIcon(14, icon, itemId, nil, extraData)
  else
    addIcon:setVisible(true)
    delBtn:setVisible(false)
    icon:setVisible(false)
  end
  self:UpdateModelSelectBtnTag(itemId, custommodel)
end

function EditorItemPartView:putonCustomEquipPart(curPartData, partIndex)
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  local playerBody = modelView:getActorBody()
  playerBody = tolua.cast(playerBody, "ActorBody")
  if playerBody then
    local partDef = playerBody:GetUIEquipmentPartDef()
    if partDef then
      local slot = self.define.partSlot
      GetInst("ModsLibEditorItemPartMgr"):CopyPartData(partDef, curPartData)
      playerBody:putonCustomEquipPart(partDef, slot, partIndex)
    end
  end
end

function EditorItemPartView:UpdateAnchorBtn(txtName)
  self.widgets.optionBtn:setTitle(txtName)
end

function EditorItemPartView:UpdateFuncBtnState(funcBtnIndex)
  for i = 1, self.define.FuncBtnCount do
    local state = false
    if i == funcBtnIndex then
      state = true
      self:setCoordTypeByIndex(i)
    end
    self.widgets["funcBtn" .. i]:setSelected(state)
  end
end

function EditorItemPartView:SetSliderAttribute(funcBtnIndex)
  local node = self.define.SliderCfg[funcBtnIndex]
  for i = 1, 3 do
    local slider = self.widgets["slider" .. i]
    local title = self.widgets["sliderTitle" .. i]
    slider:setUseNewCalpre(true)
    slider:setMin(node[i].minvalue)
    slider:setMax(node[i].maxvalue)
    title:setText(node[i].txtName)
  end
end

function EditorItemPartView:SetSliderCurValue(index, value)
  local slider = self.widgets["slider" .. index]
  local valueTxt = self.widgets["sliderValue" .. index]
  if slider then
    slider:setValue(value)
    valueTxt:setText(value)
  end
end

function EditorItemPartView:TabListItemRenderer(comp, idx, obj)
  local index = idx + 1
  local actionCfg = self.define.actionCfg
  if actionCfg[index] then
    local btn = tolua.cast(obj, "miniui.GButton")
    if btn then
      local data = actionCfg[index]
      btn:setTitle(data.txtName or "")
    end
  end
end

function EditorItemPartView:PlayAction(actionID)
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  local playerBody = modelView:getActorBody()
  playerBody = tolua.cast(playerBody, "ActorBody")
  if playerBody then
    playerBody:playAnimBySeqId(100100)
    playerBody:playAnimBySeqId(actionID)
    self.lastPlayActionId = actionID
  end
end

function EditorItemPartView:StopAction(playerBody)
  if playerBody then
    playerBody:stopAnimBySeqId(self.lastPlayActionId)
  end
end

function EditorItemPartView:bindCoord2Anchor(anchor_id)
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  if anchor_id == 1105 then
    anchor_id = 105
  end
  modelView:unbindCoordInteract()
  modelView:resetCoord()
  modelView:bindCoordInteract2Anchor(0, anchor_id)
end

function EditorItemPartView:UpdateCoordInteract(coordInfo)
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
end

function EditorItemPartView:setCoordTypeByIndex(index)
  if not self.widgets.modelView then
    return
  end
  local modelView = self.widgets.modelView:getOrInitModelView()
  local nType = index
  modelView:setCoordType(nType)
end

function EditorItemPartView:UpdateModelSelectBtnTag(itemId, custommodel)
  local signCheck = false
  if GetInst("ModsLibPkgManager"):GetIsEditPluginInMapModPkg() then
    if itemId and 0 < itemId then
      signCheck = GetInst("ModsLibPkgRedPoint"):CheckModelRedPoint(nil, itemId, nil)
    else
      signCheck = GetInst("ModsLibPkgRedPoint"):IsModelBought(nil, custommodel)
    end
  end
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(signCheck, self.equit_downloadIcon)
  GetInst("ModsLibPkgManager"):ShowPkgPluginTag(signCheck, self.equit_signTag)
end
