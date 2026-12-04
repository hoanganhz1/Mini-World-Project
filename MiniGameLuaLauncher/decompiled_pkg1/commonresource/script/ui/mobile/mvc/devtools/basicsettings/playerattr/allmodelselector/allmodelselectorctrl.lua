local AllModelSelectorCtrl = Class("AllModelSelectorCtrl", ClassList.UIBaseCtrl)

function AllModelSelectorCtrl:Create(param)
  return ClassList.AllModelSelectorCtrl.new(param)
end

function AllModelSelectorCtrl:Init(param)
  self.define.TabBtnCount = 10
  self.define.SubBtnCount = 5
  self.define.CellCount = 80
  self.define.CellWidth = 78
  self.define.CellHeight = 78
  self.define.CellOffsetX = 6
  self.define.CellOffsetY = 6
  self.define.listWidth = 346
  self.define.col = 4
  self.define.selectActorView = {
    actorComparePos1 = 170,
    actorComparePos2 = 410,
    actorComparePos3 = 30,
    actorCompareAngle = 360
  }
  self:RefreshTabListCfg(param)
end

function AllModelSelectorCtrl:RefreshTabListCfg(param)
  if param.resLibOnly then
    self.define.tabType = {RESOURCE_LIB = 1}
  else
    self.define.tabType = {
      MONSTER = 1,
      ACTOR = 2,
      RESOURCE_LIB = 3,
      TOOL = 4,
      BLOCK = 5
    }
  end
end

function AllModelSelectorCtrl:Start()
end

function AllModelSelectorCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  self:RefreshTabListCfg(incomingParam)
  if incomingParam.resLibOnly then
    self:SetTabOnClick(self.define.tabType.RESOURCE_LIB)
    self.view:SetLeftTabVisible(false)
  else
    self.view:SetLeftTabVisible(true)
  end
  self.model:SetScale(incomingParam.curScale)
  self.model:OrganizeTabList()
  self.model:SetAvatorDelBtnState(false)
  self.view:InitScaleSliderValue(self.model:GetScale())
  self.view:UpdateLeftTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:Reset()
end

function AllModelSelectorCtrl:CloseBtnOnClick()
  self:OnClose("cancel")
  GetInst("UIManager"):Close(self.define.uiName)
end

function AllModelSelectorCtrl:TabBtnOnClick()
  local index = this:GetClientID()
  local tmpIndex = self.model:GetCurTabIndex()
  if tmpIndex == index then
    return
  end
  self.model:SetCurTabIndex(index)
  self.model:SetCurSubIndex(0)
  self.model:SetCurCellIndex(1)
  self.model:SetScale(1)
  self.model:SetAvatorDelBtnState(false)
  self.view:UpdateLeftTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:SetTabOnClick(tabIdx)
  local index = tabIdx
  local tmpIndex = self.model:GetCurTabIndex()
  if tmpIndex == index then
    return
  end
  self.model:SetCurTabIndex(index)
  self.model:SetCurSubIndex(0)
  self.model:SetCurCellIndex(1)
  self.model:SetScale(1)
  self.model:SetAvatorDelBtnState(false)
  self.view:UpdateLeftTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:SubBtnClick()
  local index = this:GetClientID() - 1
  local tmpIndex = self.model:GetCurSubIndex()
  if tmpIndex == index then
    return
  end
  self.model:SetCurSubIndex(index)
  self.model:SetCurCellIndex(1)
  self.model:SetAvatorDelBtnState(false)
  self.view:UpdateSubTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:CellOnClick()
  local index = this:GetClientID() + 1
  if self.model:isDingzhi() then
    index = index - 1
  end
  local tmpIndex = self.model:GetCurCellIndex()
  if index == tmpIndex then
    return
  end
  self.model:SetCurCellIndex(index)
  self.view:UpdateCellInfo(self.view:GetCellByIndex(tmpIndex, self.model), tmpIndex, self.model)
  self.view:UpdateCellInfo(self.view:GetCellByIndex(index, self.model), index, self.model)
end

function AllModelSelectorCtrl:OkBtnOnClick()
  self:OnClose("ok")
  GetInst("UIManager"):Close(self.define.uiName)
end

function AllModelSelectorCtrl:OnClose(strType)
  if strType and strType == "ok" then
    local curTabIndex = self.model:GetCurTabIndex()
    local curCellIndex = self.model:GetCurCellIndex()
    local curSubIndex = self.model:GetCurSubIndex()
    if 0 < curTabIndex and 0 < curCellIndex and curSubIndex then
      local incomingParam = self.model:GetIncomingParam()
      if incomingParam and incomingParam.callback then
        local modelID = self.model:GetCurModelID()
        local curScale = self.model:GetScale()
        local tablist = self.model:GetCurSelectedTabList()
        local item = tablist.DefList[curCellIndex]
        incomingParam.callback(modelID, curScale, item)
      end
      if curTabIndex == self.define.tabType.RESOURCE_LIB then
        self.model:CheckSaveToMap()
      end
    end
  elseif strType and strType == "cancel" then
    local incomingParam = self.model:GetIncomingParam()
    if incomingParam and incomingParam.callback then
      incomingParam.callback("")
    end
  end
end

function AllModelSelectorCtrl:SliderValueChanged()
  local curValue = this:GetValue()
  curValue = string.format("%.1f", curValue)
  curValue = tonumber(curValue)
  self.model:SetScale(curValue)
  self.view:UpdateModelScale(curValue)
end

function AllModelSelectorCtrl:SliderLeftRightBtnClicked(bIsRight)
  local curValue = self.model:GetScale()
  curValue = string.format("%.1f", curValue)
  curValue = tonumber(curValue)
  if bIsRight and curValue < 2 then
    curValue = curValue + 0.1
  elseif 0.1 < curValue then
    curValue = curValue - 0.1
  end
  self.model:SetScale(curValue)
  self.view:InitScaleSliderValue(curValue)
  self.view:UpdateModelScale(curValue)
end

function AllModelSelectorCtrl:AddAvatorBtnClick()
  GetInst("UIManager"):Open("ShopCustomSkinEdit", {
    editType = 4,
    saveinmap = true,
    saveCallback = function()
      self:OnAvatorSave()
    end
  })
end

function AllModelSelectorCtrl:OnAvatorSave()
  local index = self.model:UpdateDingzhiTabList()
  self.model:SetCurCellIndex(index)
  self.model:SetAvatorDelBtnState(false)
  self.view:UpdateSubTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:AvatorDelBtnOclick()
  local isDeleting = self.model:GetAvatorDelBtnState()
  isDeleting = not isDeleting
  self.model:SetAvatorDelBtnState(isDeleting)
  self.view:UpdateSubTabView(self.model)
  self.view:InitListView(self.model)
end

function AllModelSelectorCtrl:AvatarSelectBtnOnClick()
  local index = this:GetParentFrame():GetClientID()
  local btnName = this:GetName()
  local normal = self.view:GetChild("Normal", this)
  local pushed = self.view:GetChild("PushedBG", this)
  local state = self.model:GetAvatorSelectState(index)
  self.model:SetAvatorSelectState(index, not state)
  self.view:UpdateCellInfo(self.view:GetCellByIndex(index, self.model), index, self.model)
end

function AllModelSelectorCtrl:AvatorConfirmDelBtnOnClick()
  local selectList = self.model:GetAvatorSelectList()
  local selectEd = false
  local newAvatarPlugins = {}
  for k, v in pairs(selectList) do
    if v then
      selectEd = true
      break
    end
  end
  local tablist = self.model:GetTabList()
  if selectEd then
    for k, v in pairs(selectList) do
      if v then
        local def
        if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
          if tablist[2][3].DefList[k] then
            def = tablist[2][3].DefList[k].def
          end
        elseif tablist[2][2].DefList[k] then
          def = tablist[2][2].DefList[k].def
        end
        if def then
          UIActorBodyManager:releaseAvatarIconBySaveId(def.id)
          ChangeModelManager:removeAvatorByName(def.id)
        end
      end
    end
    ShowGameTips(GetS(3992), 3)
    local index = self.model:UpdateDingzhiTabList()
    self.model:SetCurCellIndex(index)
    self.model:SetAvatorDelBtnState(false)
    self.view:UpdateSubTabView(self.model)
    self.view:InitListView(self.model)
  end
end

function AllModelSelectorCtrl:UpdateCellInfo(tableview, idx)
  local cell, uiidx = tableview:dequeueCell(0)
  if not cell then
    local cellname = "AllModelSelectorRightCellBox" .. uiidx
    local parentname = "AllModelSelectorRightCellBox"
    local template = "AllModelSelector_CellTemp"
    cell = UIFrameMgr:CreateFrameByTemplate("Button", cellname, template, parentname)
  end
  cell:Show()
  self.view:UpdateCellInfo(cell, idx + 1, self.model)
  return cell
end

function AllModelSelectorCtrl:GetCellCount(tableview)
  local curTabList = self.model:GetCurSelectedTabList()
  local num = #curTabList.DefList
  if num == 0 then
    self.model:SetCurCellIndex(0)
  end
  return num
end

function AllModelSelectorCtrl:GetCellSize(tableview, idx)
  local listView = self.view:GetListView()
  local listWidth = listView and listView:GetRealWidth2() or self.define.listWidth
  local col = self.define.col
  local offsetX = (listWidth - col * (self.define.CellWidth + self.define.CellOffsetX) + self.define.CellOffsetX) / 2
  return offsetX + idx % col * (self.define.CellWidth + self.define.CellOffsetX), self.define.CellOffsetY, self.define.CellWidth, self.define.CellHeight
end

function AllModelSelectorCtrl:RecycleCell(cell)
  if not cell then
    return
  end
  cell:Hide()
end

function AllModelSelectorRightCellBox_tableCellAtIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("AllModelSelector"):UpdateCellInfo(tableView, index)
end

function AllModelSelectorRightCellBox_numberOfCellsInTableView(tableView)
  return GetInst("UIManager"):GetCtrl("AllModelSelector"):GetCellCount(tableView)
end

function AllModelSelectorRightCellBox_tableCellSizeForIndex(tableView, index)
  return GetInst("UIManager"):GetCtrl("AllModelSelector"):GetCellSize(tableView, index)
end

function AllModelSelectorRightCellBox_tableCellWillRecycle(tableView, cell)
  return GetInst("UIManager"):GetCtrl("AllModelSelector"):RecycleCell(cell)
end

function AllModelSelectorCtrl:OnAllModelSelectorFrameBgMaskClick()
end

function AllModelSelectorCtrl:RotateBtnMouseDown()
  self.rotateAngle = self.view:GetModelView():getRotateAngle()
end

function AllModelSelectorCtrl:RotateBtnMouseMove()
  local actorView = self.view:GetModelView()
  local actorViewDef = self.define.selectActorView
  local posX = actorView:getActorPosX()
  local posY = actorView:getActorPosY()
  if arg1 > posX - actorViewDef.actorComparePos1 and arg1 < posX + actorViewDef.actorComparePos1 and arg2 > posY - actorViewDef.actorComparePos2 and arg2 < posY + actorViewDef.actorComparePos3 then
    local angle = arg1 - arg3
    if angle > actorViewDef.actorCompareAngle then
      angle = angle - actorViewDef.actorCompareAngle
    end
    if angle < -actorViewDef.actorCompareAngle then
      angle = angle + actorViewDef.actorCompareAngle
    end
    angle = angle + self.rotateAngle
    actorView:setRotateAngle(angle)
  end
end
