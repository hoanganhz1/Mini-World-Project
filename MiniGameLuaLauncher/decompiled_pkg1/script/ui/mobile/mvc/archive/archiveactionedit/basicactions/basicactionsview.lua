local BasicActionsView = Class("BasicActionsView", ClassList.UIBaseModel)

function BasicActionsView:Create(param)
  return ClassList.BasicActionsView.new(param)
end

function BasicActionsView:Init(param)
  self.root = getglobal(param.define.uiName)
  self.define = param.define
  self.actorView = getglobal("BasicActionsActorPanelView")
  self.listView = getglobal("BasicActionsActionsViewListView")
  self.tabListView = getglobal("BasicActionsActionsViewSliding")
  self.topTabListView = getglobal("BasicActionsActionsViewTopSliding")
  self.radioSaveBtnName = getglobal("BasicActionsActorRadioSaveBtnName")
  self.tips = getglobal("BasicActionsActorTips")
  self.topbg = getglobal("BasicActionsActionsViewActionsTopBg")
  self.tipsframe = getglobal("BasicActionsActorTipsFrame")
  self.actionsView = getglobal("BasicActionsActionsView")
  self.actors = {}
  getglobal("BasicActionsActionsViewActionsBg"):SetBlendAlpha(0.5)
  getglobal("BasicActionsActionsViewBg"):SetBlendAlpha(0.5)
  self.expressionView = getglobal("BasicActionsExpressionView")
  self.expressionListView = getglobal("BasicActionsExpressionViewListView")
  self.expressionTabListView = getglobal("BasicActionsExpressionViewSliding")
  self.expressionTopTabListView = getglobal("BasicActionsExpressionViewTopSliding")
  self.curListView = self.listView
  local canEdit = true
  if checkSafetyCustomSkinEdit and not checkSafetyCustomSkinEdit() then
    canEdit = false
  end
  local editNamePanel = getglobal("BasicActionsEditName")
  if editNamePanel then
    if canEdit then
      editNamePanel:Show()
    else
      editNamePanel:Hide()
    end
    local editBox = self:GetChild("Box", editNamePanel)
    if editBox then
      editBox:enableEdit(canEdit)
    end
  end
end

function BasicActionsView:GetChild(childName, node)
  local node = node or self.root
  local selfName = node:GetName()
  local childFullName = selfName .. childName
  return getglobal(childFullName)
end

function BasicActionsView:GetParent()
  self.root:GetParentFrame()
end

function BasicActionsView:intTopTabList(tabListData)
  local x = tabListData.offsetX + 20
  local topTabListView = self.topTabListView
  if tabListData.actionType == self.define.ActionType.expression then
    topTabListView = self.expressionTopTabListView
  end
  for i = 1, #tabListData.types do
    local aTabType = tabListData.types[i]
    local aTabBtn = self:GetChild("Btn" .. i, topTabListView)
    local aTabIcon = self:GetChild("Icon", aTabBtn)
    local aTabCheckedIcon = self:GetChild("CheckedIcon", aTabBtn)
    aTabIcon:SetTexUV(aTabType.icon)
    aTabCheckedIcon:SetTexUV(aTabType.icon)
    if aTabType.bHide == true then
      aTabBtn:Hide()
    else
      aTabBtn:SetPoint("center", topTabListView:GetName() .. "Plane", "left", x, 0)
      x = x + tabListData.tabWidth + tabListData.offsetX
    end
  end
  self.radioSaveBtnName:SetText(GetS(20384))
  self.tips:SetText(GetS(20385), 255, 255, 255)
  self.topbg:SetBlendAlpha(0.5)
end

function BasicActionsView:SelectTopTab(tabListData)
  local topTabListView = self.topTabListView
  if tabListData.actionType == self.define.ActionType.expression then
    topTabListView = self.expressionTopTabListView
  end
  if tabListData then
    for i = 1, #tabListData.types do
      local aTabType = tabListData.types[i]
      local aTabBtn = self:GetChild("Btn" .. i, topTabListView)
      local aTabIcon = self:GetChild("Icon", aTabBtn)
      local aTabCheckedIcon = self:GetChild("CheckedIcon", aTabBtn)
      local aTabNormal = self:GetChild("Normal", aTabBtn)
      local aTabChecked = self:GetChild("Checked", aTabBtn)
      if i == tabListData.selectTabIndex then
        aTabIcon:Hide()
        aTabCheckedIcon:Show()
        aTabNormal:Hide()
        aTabChecked:Show()
      else
        aTabIcon:Show()
        aTabCheckedIcon:Hide()
        aTabNormal:Show()
        aTabChecked:Hide()
      end
    end
  end
  self:RefreshListView(true)
end

function BasicActionsView:intTabList(tabListData)
  local y = tabListData.offsetY
  local tabListView = self.tabListView
  if tabListData.actionType == self.define.ActionType.expression then
    tabListView = self.expressionTabListView
  end
  for i = 1, #tabListData.types do
    local aTabType = tabListData.types[i]
    local aTabBtn = self:GetChild("Btn" .. i, tabListView)
    local aTabName = self:GetChild("Name", aTabBtn)
    local aTabIcon = self:GetChild("Icon", aTabBtn)
    local aTabCheckedIcon = self:GetChild("CheckedIcon", aTabBtn)
    aTabName:SetText(GetS(aTabType.nameID))
    if aTabType.icon then
      aTabIcon:SetTexUV(aTabType.icon)
      aTabCheckedIcon:SetTexUV(aTabType.icon)
    elseif aTabType.iconPath then
      aTabIcon:SetTexture(aTabType.iconPath, true)
      aTabCheckedIcon:SetTexture(aTabType.iconPath, true)
    end
    if aTabType.bHide == true then
      aTabBtn:Hide()
    else
      aTabBtn:SetPoint("topright", tabListView:GetName() .. "Plane", "topright", tabListData.offsetX, y)
      y = y + tabListData.tabHeight
    end
  end
end

function BasicActionsView:SelectTab(tabListData)
  if tabListData then
    local tabListView = self.tabListView
    if tabListData.actionType == self.define.ActionType.expression then
      tabListView = self.expressionTabListView
    end
    for i = 1, #tabListData.types do
      local aTabBtn = self:GetChild("Btn" .. i, tabListView)
      local aTabName = self:GetChild("Name", aTabBtn)
      local aTabIcon = self:GetChild("Icon", aTabBtn)
      local aTabCheckedIcon = self:GetChild("CheckedIcon", aTabBtn)
      local aTabNormal = self:GetChild("Normal", aTabBtn)
      local aTabChecked = self:GetChild("Checked", aTabBtn)
      if i == tabListData.selectTabIndex then
        aTabName:Show()
        aTabIcon:Hide()
        aTabCheckedIcon:Show()
        aTabNormal:Hide()
        aTabChecked:Show()
      else
        aTabName:Hide()
        aTabIcon:Show()
        aTabCheckedIcon:Hide()
        aTabNormal:Show()
        aTabChecked:Hide()
      end
    end
  end
end

function BasicActionsView:UpdateTab(saveData, selectTabIndex, type)
  local tableListView = self.tabListView
  local itemNum = 8
  if type == self.define.ActionType.expression then
    itemNum = #self.define.expressionTabListData.types
    tableListView = self.expressionTabListView
  end
  for i = 1, itemNum do
    local smallIcon = self:GetChild("Btn" .. i .. "SmallIcon", tableListView)
    local saveDataInfo
    smallIcon:Hide()
    smallIcon:SetPoint("topleft", tableListView:GetName() .. "Btn" .. i .. "Normal", "topleft", 0, 0)
    if type == self.define.ActionType.expression then
      local config = self.define.expressionTabListData.types[i]
      if config and config.saveDataField and saveData[config.saveDataField] then
        smallIcon:Show()
        saveDataInfo = saveData[config.saveDataField]
      end
    elseif i == 1 and saveData.stand then
      smallIcon:Show()
      saveDataInfo = saveData.stand
    elseif i == 2 and saveData.run then
      smallIcon:Show()
      saveDataInfo = saveData.run
    elseif i == 3 and saveData.liedown then
      smallIcon:Show()
      saveDataInfo = saveData.liedown
    elseif i == 4 and saveData.sit then
      smallIcon:Show()
      saveDataInfo = saveData.sit
    elseif i == 5 and saveData.swim then
      smallIcon:Show()
      saveDataInfo = saveData.swim
    elseif i == 6 and saveData.attack then
      smallIcon:Show()
      saveDataInfo = saveData.attack
    elseif i == 7 and saveData.die then
      smallIcon:Show()
      saveDataInfo = saveData.die
    elseif i == 8 and saveData.behit then
      smallIcon:Show()
      saveDataInfo = saveData.behit
    end
    if selectTabIndex == i then
      smallIcon:SetPoint("topleft", tableListView:GetName() .. "Btn" .. i .. "Checked", "topleft", 0, 0)
    end
    smallIcon:SetTextureHuiresXml("ui/mobile/texture0/shop.xml")
    smallIcon:SetTexUV("img_dot_check")
    if saveDataInfo then
      local fileData = ARMotionCapture:IDGetMotionFileData(saveDataInfo.ID)
      if fileData then
        local status = ARMotionCapture:MotionIsViolations(fileData)
        if status then
          smallIcon:SetTextureHuiresXml("ui/mobile/texture0/common.xml")
          smallIcon:SetTexUV("img_dot_tips")
        end
      end
    end
  end
  local nameID = 12515
  local info
  if type == self.define.ActionType.expression then
    local config = self.define.expressionTabListData.types[selectTabIndex]
    if config and config.saveDataField and saveData[config.saveDataField] then
      info = saveData[config.saveDataField]
      nameID = config.nameID
    end
  elseif selectTabIndex == 1 and saveData.stand then
    nameID = 12515
    info = saveData.stand
  elseif selectTabIndex == 2 and saveData.run then
    nameID = 12516
    info = saveData.run
  elseif selectTabIndex == 3 and saveData.liedown then
    nameID = 12518
    info = saveData.liedown
  elseif selectTabIndex == 4 and saveData.sit then
    nameID = 12517
    info = saveData.sit
  elseif selectTabIndex == 5 and saveData.swim then
    nameID = 12519
    info = saveData.swim
  elseif selectTabIndex == 6 and saveData.attack then
    nameID = 12520
    info = saveData.attack
  elseif selectTabIndex == 7 and saveData.die then
    nameID = 12521
    info = saveData.die
  elseif selectTabIndex == 8 and saveData.behit then
    nameID = 12522
    info = saveData.behit
  end
  if info then
    if info.Toaction then
      self:PlayAnim(info.Toaction, true)
    else
      local motionId = CustomMotionMgr:findCusMotionID(info.MotionID)
      if motionId then
        self:PlayAnim(motionId, true)
      end
    end
    if info and info.StringID then
      local name = ""
      if info.SkinID then
        local skinDef = RoleSkinCsv:get(info.SkinID)
        if skinDef and skinDef.Name then
          name = "(" .. skinDef.Name .. ")"
        end
      end
      local default = ""
      if info.ID >= 200 and info.ID <= 207 then
        default = GetS(524)
      end
      self.define.actionName:SetText(default .. GetS(20379, GetS(info.StringID), name, GetS(nameID)))
    elseif info and info.Name then
      self.define.actionName:SetText(GetS(20379, info.Name, "", GetS(nameID)))
    end
  else
    self:playAnimBySeqId(100100)
  end
end

function BasicActionsView:InitActor(param)
  self.actorType = 1
  self.actorId = param.actorId
  self.customActor = param
  self.actor = UIActorBodyManager:getAvatarBody(param.actorId, false)
  self.actor:setBodyType(param.actorBodyType)
  self.actor:setScale(param.actorScale)
  self.actor:addAnimModel(param.actorAnimType)
  self.actor:playAnimBySeqId(param.actorAnimId)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[1].partId, param.actorDefaultSkin[1].partType)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[2].partId, param.actorDefaultSkin[2].partType)
  self.actor:addAvatarPartModel(param.actorDefaultSkin[3].partId, param.actorDefaultSkin[3].partType)
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:attachActorBody(self.actor, 0, false)
  else
    self.actor:attachUIModelView(self.actorView, 0, false)
  end
  self.actorView:setCameraWidthFov(param.cameraWidthFov)
  self.actorView:setCameraLookAt(param.cameraLookAt[1], param.cameraLookAt[2], param.cameraLookAt[3], param.cameraLookAt[4], param.cameraLookAt[5], param.cameraLookAt[6])
  self.actorView:setActorPosition(param.actorPosition[1], param.actorPosition[2], param.actorPosition[3])
  self.actorView:setRotateAngle(param.actorRotateAngle)
end

function BasicActionsView:GetActorView()
  return self.actorView
end

function BasicActionsView:GetListView()
  return self.curListView
end

function BasicActionsView:PlayAnim(animId, isLoop)
  if not animId then
    return
  end
  if self.actorView then
    local actor = self.actorView:getActorBody()
    actor = tolua.cast(actor, "ActorBody")
    if not actor then
      return
    end
  end
  if self.actor then
    self.actor:stopAllAnim()
    if isLoop == true then
      self.actor:playAnimByMotionId(animId, true)
    else
      self.actor:playAnimByMotionId(animId, false)
    end
  end
end

function BasicActionsView:playAnimBySeqId(animId)
  if not animId then
    return
  end
  if self.actorView then
    local actor = self.actorView:getActorBody()
    actor = tolua.cast(actor, "ActorBody")
    if not actor then
      return
    end
  end
  if self.actor then
    self.actor:stopAllAnim()
    self.actor:playAnimBySeqId(animId)
  end
end

function BasicActionsView:StopAnim(animId)
  self.actor:stopAnimBySeqId(animId)
end

function BasicActionsActionsViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):ListViewCellAtIndex(index)
end

function BasicActionsActionsViewListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("BasicActions"):NumberOfCellsInListView()
end

function BasicActionsActionsViewListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):ListViewCellSizeForIndex(index)
end

function BasicActionsActionsViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):UpdateCell(index)
end

function BasicActionsActionsViewListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function BasicActionsExpressionViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):ListViewCellAtIndex(index)
end

function BasicActionsExpressionViewListView_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("BasicActions"):NumberOfCellsInListView()
end

function BasicActionsExpressionViewListView_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):UpdateCell(index)
end

function BasicActionsExpressionViewListView_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("BasicActions"):ListViewCellSizeForIndex(index)
end

function BasicActionsExpressionViewListView_tableCellWillRecycle(tableView, cell)
  if cell then
    cell:Hide()
  end
end

function BasicActionsView:RefreshListView(isStatic)
  local listView = self:GetListView()
  local isStatic = isStatic or false
  local width = listView:GetRealWidth2()
  local height = listView:GetRealHeight2()
  listView:initData(width, height, 0, 2, isStatic)
end

function BasicActionsView:ListViewCellAtIndex(index, actionInfo)
  local index = index + 1
  local cell, uiIndex = self.curListView:dequeueCell(0)
  if not cell then
    local typeName = "Button"
    local itemName = self.curListView:GetName() .. "Cell" .. uiIndex
    local templateName = "BasicActionsCell"
    local tableViewName = self.curListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  self:setActor(cell, actionInfo, index)
  local name = self:GetChild("Name", cell)
  local name_str = ""
  if actionInfo.StringID then
    local default = ""
    if type(actionInfo.ID) == "number" and actionInfo.ID >= 200 and actionInfo.ID <= 207 then
      default = GetS(524)
    end
    name_str = default .. GetS(actionInfo.StringID)
  elseif actionInfo.Name then
    name_str = actionInfo.Name
  end
  local len = #name_str
  if 8 < len then
    name_str = string.sub(name_str, 1, 8)
    name_str = name_str .. "..."
  end
  name:SetText(name_str)
  cell:Show()
  return cell
end

function BasicActionsView:UpdateCell(index, actionInfo)
  local templateName = "BasicActionsCell"
  local cell, uiIndex = self.curListView:dequeueCell(0, templateName)
  if not cell then
    local typeName = "Button"
    local itemName = self.curListView:GetName() .. "Cell" .. uiIndex
    local tableViewName = self.curListView:GetName()
    cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
  end
  self:setActor(cell, actionInfo, index)
  local name = self:GetChild("Name", cell)
  cell:SetClientString(tostring(index))
  local name_str = ""
  if actionInfo.StringID then
    local default = ""
    if actionInfo.ID >= 200 and actionInfo.ID <= 207 then
      default = GetS(524)
    end
    if get_game_lang() == gb_enumLang.LANGUAGE_PTB then
      default = default .. " "
    end
    name_str = default .. GetS(actionInfo.StringID)
  elseif actionInfo.Name then
    name_str = actionInfo.Name
  end
  local len = #name_str
  if 12 < len then
    name_str = string.sub(name_str, 1, 12)
    name_str = name_str .. "..."
  end
  name:SetText(name_str)
  cell:Show()
  return cell
end

function BasicActionsView:TabClickUpdateCellCheck()
end

function BasicActionsView:CheckUIUpdate(cell, select)
  local check = self:GetChild("Check", cell)
  if check then
    if select == true then
      check:Show()
    else
      check:Hide()
    end
  end
end

function BasicActionsView:setActor(cell, actionInfo, index)
  local cellBtn = self:GetChild("", cell)
  local modelView = self:GetChild("View", cell)
  local breakBkg = self:GetChild("BreakBkg", cell)
  local breakLawIcon = self:GetChild("BreakLawIcon", cell)
  cellBtn:Enable(false)
  modelView:Show()
  breakBkg:Hide()
  breakLawIcon:Hide()
  if actionInfo.ID then
    local fileData = ARMotionCapture:IDGetMotionFileData(actionInfo.ID)
    if fileData then
      local status = ARMotionCapture:MotionIsViolations(fileData)
      if status then
        cellBtn:Disable(false)
        modelView:Hide()
        breakBkg:Show()
        breakLawIcon:Show()
        return
      end
    end
  end
  local actorView = self:GetChild("View", cell)
  local actor = actorView:getActorBody()
  actor = tolua.cast(actor, "ActorBody")
  if actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      actorView:detachActorBody(actor)
    else
      actor:detachUIModelView(actorView)
    end
    actor = nil
  end
  local bodyId = 0
  local isSkin = false
  if type(actionInfo.SkinID) == "number" and actionInfo.SkinID ~= 9999 and 0 < actionInfo.SkinID then
    bodyId = actionInfo.SkinID
    actor = UIActorBodyManager:getSkinBodyWithoutCache(actionInfo.SkinID)
    isSkin = true
  else
    bodyId = 7000 + index
    actor = UIActorBodyManager:getAvatarBody(bodyId, false)
    actor:setBodyType(3)
    actor:addAnimModel(3)
    actor:addAvatarPartModel(2, 1)
    actor:addAvatarPartModel(3, 4)
    actor:addAvatarPartModel(4, 6)
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    actorView:attachActorBody(actor, 0, false)
  else
    actor:attachUIModelView(actorView, 0, false)
  end
  if isSkin and self.define.refreshListViewActions and actionInfo.CharacterID then
    actor:playAnimCheck(actionInfo.CharacterID, 2)
  elseif self.define.refreshListViewActions then
    if actionInfo.Toaction then
      actor:playAnimByMotionId(actionInfo.Toaction, false)
    else
      local motionId = CustomMotionMgr:findCusMotionID(actionInfo.MotionID or "")
      if motionId then
        actor:playAnimByMotionId(motionId, false)
      end
    end
  end
  self.actors[actorView:GetName()] = {
    actor = actor,
    actorView = actorView,
    isSkin = isSkin,
    bodyId = bodyId
  }
end

function BasicActionsView:DetachAllActor()
  for k, v in pairs(self.actors) do
    if v and v.actorView then
      local actor = v.actorView:getActorBody()
      actor = tolua.cast(actor, "ActorBody")
      if actor then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          v.actorView:detachActorBody(actor)
        else
          actor:detachUIModelView(v.actorView)
        end
        actor = nil
      end
      if v.isSkin and v.actor then
        UIActorBodyManager:releaseSkinBodyWithoutCache(v.actor)
        v.actor = nil
      end
    end
  end
  if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
    self.actorView:detachActorBody(self.actor)
  else
    self.actor:detachUIModelView(self.actorView)
  end
end

function BasicActionsView:AttachAllActor()
  if self.actor then
    if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
      self.actorView:attachActorBody(self.actor, 0, false)
    else
      self.actor:attachUIModelView(self.actorView, 0, false)
    end
  end
end

function BasicActionsView:ShowTipsFrame()
  if self.tipsframe:IsShown() then
    self.tipsframe:Hide()
  else
    self.tipsframe:Show()
  end
end

function BasicActionsView:SelectParentTabView(actiontype)
  if type(actiontype) == "number" then
    if actiontype == self.define.ActionType.actions then
      self.expressionView:Hide()
      self.actionsView:Show()
      self.curListView = self.listView
    elseif actiontype == self.define.ActionType.expression then
      self.actionsView:Hide()
      self.expressionView:Show()
      self.curListView = self.expressionListView
    end
    self:RefreshListView()
  end
end
