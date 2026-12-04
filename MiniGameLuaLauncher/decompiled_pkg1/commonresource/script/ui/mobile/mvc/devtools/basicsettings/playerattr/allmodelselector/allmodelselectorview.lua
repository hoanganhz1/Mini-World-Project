local AllModelSelectorView = Class("AllModelSelectorView", ClassList.UIBaseView)

function AllModelSelectorView:Create(param)
  return ClassList.AllModelSelectorView.new(param)
end

function AllModelSelectorView:Init()
  self.widget = {}
  self.widget.modelview = self:GetChild("ModelFrameView")
  self.widget.modelview:moveCamera(0, 0, -700)
  self.widget.modelframe = self:GetChild("ModelFrame")
  self.widget.rotatebtn = self:GetChild("RotateBtn")
  self.widget.modelicon = self:GetChild("ModelFrameBlockIcon")
  self.widget.avatorDelBtn = self:GetChild("DelBtn")
  self.widget.confirmDelBtn = self:GetChild("ConfirmDelBtn")
  self.widget.modelBkg = self:GetChild("ModelFrameBkg")
  self:GetChild("TitleFrameName"):SetText(GetS(34193))
  self.widget.listView = self:GetChild("RightCellBox")
  self.widget.leftBkg = self:GetChild("LeftBkg")
  self.widget.leftTab = self:GetChild("LeftTab")
  self.widget.subTab = self:GetChild("SubTab")
  self.widget.scaleBar = self:GetChild("ScaleBar")
  self.CellBtnList = {}
  self.widget.listView1 = self:GetChild("RightSpecialCellBox")
  self.widget.listView:Show()
  self.widget.listView1:Hide()
  self.widget.emptyTip = self:GetChild("RightEmptyTip")
  self.widget.listPanel1 = self:GetChild("RightSpecialCellBoxPlane")
end

function AllModelSelectorView:GetListView()
  return self.widget.listView
end

function AllModelSelectorView:GetModelView()
  return self.widget.modelview
end

function AllModelSelectorView:GetCellByIndex(cellIndex, model)
  if model:isDingzhi() then
    return self.CellBtnList[cellIndex]
  else
    return self.widget.listView:cellAtIndex(cellIndex - 1)
  end
end

function AllModelSelectorView:InitListView(model)
  if model:isDingzhi() then
    self.widget.listView:Hide()
    self.widget.listView1:Show()
    self:initDingzhiView(model)
  else
    self.widget.listView:Show()
    self.widget.listView1:Hide()
    local listWidth = self.widget.listView:GetRealWidth2()
    local listHeight = self.widget.listView:GetRealHeight2()
    self.widget.listView:initData(listWidth, listHeight, 10, self.define.col)
    local curTabList = model:GetCurSelectedTabList()
    local num = #curTabList.DefList
    if num == 0 then
      self.widget.emptyTip:Show()
    else
      self.widget.emptyTip:Hide()
    end
  end
end

function AllModelSelectorView:UpdateCellInfo(cellbtn, cellIndex, model)
  if not cellbtn then
    return
  end
  cellbtn:Show()
  self.widget.modelBkg:Show()
  local tabIndex = model:GetCurTabIndex()
  local curCellIndex = model:GetCurCellIndex()
  local tablist = model:GetCurSelectedTabList()
  local isDeleting = model:GetAvatorDelBtnState()
  local selectList = model:GetAvatorSelectList()
  local cellbtnChecked = self:GetChild("Checked", cellbtn)
  local icon = self:GetChild("Icon", cellbtn)
  local selectBtn = self:GetChild("SelBtn", cellbtn)
  if isDeleting then
    selectBtn:Show()
    local normal = self:GetChild("Normal", selectBtn)
    local pushed = self:GetChild("PushedBG", selectBtn)
    if selectList[cellIndex] then
      normal:SetTexUV("bjjm_anniu01")
      pushed:SetTexUV("bjjm_anniu01")
    else
      normal:SetTexUV("bjjm_anniudi")
      pushed:SetTexUV("bjjm_anniudi")
    end
  else
    selectBtn:Hide()
  end
  local item = tablist.DefList[cellIndex]
  local body, actorId
  local clear = false
  local preScale
  if item and item.def then
    local def = item.def
    if tabIndex == self.define.tabType.RESOURCE_LIB then
      local modeltype = def.modeltype
      local modelfilename = def.modelfilename
      if modeltype == FULLY_ACTOR_MODEL or modeltype == FULLY_PACKING_CUSTOM_MODEL then
        if cellIndex == curCellIndex then
          body = UIActorBodyManager:getCustomActorBody(modelfilename, modeltype, clear, def.class)
          UpdateTipsFrame(def.name, 0)
        end
        SetModelIcon(icon, modelfilename, modeltype)
      elseif modeltype == IMPORT_ACTOR_MODEL then
        if cellIndex == curCellIndex then
          body = UIActorBodyManager:getCustomActorBody(modelfilename, IMPORT_ACTOR_MODEL, clear, def.class)
          actorId = 100100
          UpdateTipsFrame(def.name, 0)
        end
        SetModelIcon(icon, modelfilename, IMPORT_ACTOR_MODEL)
      elseif modeltype == ACTOR_MODEL then
        if cellIndex == curCellIndex then
          body = UIActorBodyManager:getCustomActorBody(modelfilename, ACTOR_MODEL, clear)
          UpdateTipsFrame(def.name, 0)
        end
        SetModelIcon(icon, modelfilename, ACTOR_MODEL)
      else
        if cellIndex == curCellIndex then
          body = UIActorBodyManager:getCustomActorBody(modelfilename, modeltype, clear)
          UpdateTipsFrame(def.name, 0)
        end
        SetModelIcon(icon, modelfilename, modeltype)
      end
    elseif tabIndex == 1 then
      SetActorIcon(icon, def.ID)
      if cellIndex == curCellIndex then
        if DefMgr:getHorseDef(def.ID) then
          body = UIActorBodyManager:getHorseBody(def.ID, clear)
        else
          body = UIActorBodyManager:getMonsterBody(def.ID, clear)
        end
        UpdateTipsFrame(def.Name, 0)
        preScale = def.PreScale
      end
    elseif tabIndex == 2 then
      local itemTypeIdx = 0
      if not GetInst("GeniusMgr"):IsOpenGeniusSys() then
        itemTypeIdx = itemTypeIdx + 1
        if item.type == itemTypeIdx then
          icon:SetTexture("ui/roleicons/" .. def.Model .. ".png", true)
          if cellIndex == curCellIndex then
            body = UIActorBodyManager:getPlayerBody(def.Model, 0, 0, clear, true, "")
            UpdateTipsFrame(def.Name, 0)
          end
        end
      end
      if item.type == itemTypeIdx + 1 then
        icon:SetTexture("ui/roleicons/" .. def.Head .. ".png", true)
        if cellIndex == curCellIndex then
          body = UIActorBodyManager:getSkinBody(def.ID, clear)
          UpdateTipsFrame(def.Name, 0)
        end
      elseif item.type == itemTypeIdx + 2 then
        AvatarSetIconByIDEx(-1, icon, def, def.id)
        if cellIndex == curCellIndex then
          body = AvatarGetBodyByIndex(-1, body, def)
          UpdateTipsFrame(def.name, 0)
        end
      end
    elseif tabIndex == 4 then
      self.widget.modelBkg:Hide()
      SetItemIcon(icon, def.ID)
      if cellIndex == curCellIndex then
        body = UIActorBodyManager:getItemsBody(def.ID, clear)
        UpdateTipsFrame(def.Name, 0)
      end
    elseif tabIndex == 5 then
      if def.Texture2 ~= "" then
        if def.Type == "fullycustomblock" then
          SetModelIcon(icon, def.Texture2, FULLY_BLOCK_MODEL)
        elseif def.Type == "importmodel" then
          SetModelIcon(icon, def.Texture2, IMPORT_BLOCK_MODEL)
        else
          SetItemIcon(icon, def.ID)
        end
      else
        SetItemIcon(icon, def.ID)
      end
      if cellIndex == curCellIndex then
        UpdateTipsFrame(def.Name, 0)
      end
    end
    if cellIndex == curCellIndex then
      cellbtnChecked:Show()
      local tmpBody = self.widget.modelview:getActorBody()
      tmpBody = tolua.cast(tmpBody, "ActorBody")
      if tmpBody then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.widget.modelview:detachActorBody(tmpBody)
        else
          tmpBody:detachUIModelView(self.widget.modelview)
        end
      end
      if body then
        if MODELVIEW_DECOUPLE_FROM_ACTORBODY then
          self.widget.modelview:attachActorBody(body)
        else
          body:attachUIModelView(self.widget.modelview)
        end
        if preScale then
          model:SetScale(preScale)
        else
          model:SetScale(1)
        end
        body:setScale(model:GetScale())
        self.widget.modelview:Show()
        if actorId then
          self.widget.modelview:playActorAnim(actorId, 0)
        end
        self:UpdateScaleSlider(model:GetScale())
        self.widget.modelicon:Hide()
      elseif item and item.def then
        self.widget.modelicon:Show()
        if item.def.Texture2 ~= "" then
          if item.def.Type == "fullycustomblock" then
            SetModelIcon(self.widget.modelicon, item.def.Texture2, FULLY_BLOCK_MODEL)
          elseif item.def.Type == "importmodel" then
            SetModelIcon(self.widget.modelicon, item.def.Texture2, IMPORT_BLOCK_MODEL)
          else
            SetItemIcon(self.widget.modelicon, item.def.ID)
          end
        else
          SetItemIcon(self.widget.modelicon, item.def.ID)
        end
      end
    else
      cellbtnChecked:Hide()
    end
  end
end

function AllModelSelectorView:UpdateLeftTabView(model)
  local curTabIndex = model:GetCurTabIndex()
  local tablist = model:GetTabList()
  local isDeleting = model:GetAvatorDelBtnState()
  for tabIndex = 1, self.define.TabBtnCount do
    local tabbtn = self:GetChild("LeftTabBtn" .. tabIndex)
    local tabbtnName = self:GetChild("Name", tabbtn)
    local tabbtnChecked = self:GetChild("Checked", tabbtn)
    if tabIndex <= #tablist then
      tabbtn:Show()
      tabbtnName:SetText(tablist[tabIndex].tabName)
      if tabIndex == curTabIndex then
        tabbtnChecked:Show()
      else
        tabbtnChecked:Hide()
      end
    else
      tabbtn:Hide()
    end
  end
  self.widget.leftTab:TileLayout(1, 11)
  self:UpdateSubTabView(model)
end

function AllModelSelectorView:UpdateSubTabView(model)
  local curTabIndex = model:GetCurTabIndex()
  local curSubIndex = model:GetCurSubIndex()
  local tablist = model:GetTabList()
  tablist = tablist[curTabIndex]
  local isDeleting = model:GetAvatorDelBtnState()
  for i = 1, self.define.SubBtnCount do
    local tabbtn = self:GetChild("SubTabBtn" .. i)
    local tabbtnName = self:GetChild("Name", tabbtn)
    local tabbtnChecked = self:GetChild("Checked", tabbtn)
    local subIndex = i - 1
    if subIndex < tablist.tabNum then
      tabbtn:Show()
      tabbtnName:SetText(tablist[subIndex].subName)
      if subIndex == curSubIndex then
        tabbtnChecked:Show()
        if model:isDingzhi(curTabIndex, subIndex) then
          self.widget.avatorDelBtn:Show()
          if isDeleting then
            self.widget.confirmDelBtn:Show()
          else
            self.widget.confirmDelBtn:Hide()
          end
        else
          self.widget.avatorDelBtn:Hide()
        end
      else
        tabbtnChecked:Hide()
      end
    else
      tabbtn:Hide()
    end
  end
  self.widget.subTab:TileLayout(1, 11)
end

function AllModelSelectorView:initDingzhiView(model)
  local curTabList = model:GetCurSelectedTabList()
  local templateName = "AllModelSelector_CellTemp"
  local boxName = self.define.uiName .. "RightSpecialCellBox"
  local start = #self.CellBtnList + 1
  local endIdx = #curTabList.DefList
  for i = start, endIdx do
    local cellname = boxName .. i
    local cell = UIFrameMgr:CreateFrameByTemplate("Button", cellname, templateName, boxName)
    if cell then
      cell:SetClientID(i)
      table.insert(self.CellBtnList, cell)
    end
  end
  local listWidth = self.widget.listView1:GetRealWidth2()
  local col = self.define.col
  local offsetX = (listWidth - col * (self.define.CellWidth + self.define.CellOffsetX) + self.define.CellOffsetX) / 2
  
  local function getXY(idx)
    local x = offsetX + (idx - 1) % col * (self.define.CellWidth + self.define.CellOffsetX)
    local tmp = math.floor((idx - 1) / 4)
    local y = (tmp + 1) * self.define.CellOffsetY + tmp * self.define.CellHeight
    return x, y
  end
  
  for index, cell in ipairs(self.CellBtnList) do
    if endIdx < index then
      cell:Hide()
    else
      self:UpdateCellInfo(cell, index, model)
      local x, y = getXY(index)
      cell:SetPoint("topleft", boxName .. "Plane", "topleft", x, y)
    end
  end
  local pName = boxName .. "AddBtn"
  if not self.widget.AddBtn then
    self.widget.AddBtn = UIFrameMgr:CreateFrameByTemplate("Button", pName, "AllModelSelector_AddBtnTemp", boxName)
  end
  local x, y = getXY(endIdx + 1)
  self.widget.AddBtn:SetPoint("topleft", boxName .. "Plane", "topleft", x, y)
  local height = y + self.define.CellHeight + self.define.CellOffsetY
  height = height < 390 and 390 or height
  self.widget.listPanel1:SetHeight(height)
  if model.data.CoustomAvator >= 10 then
    self.widget.AddBtn:Hide()
  else
    self.widget.AddBtn:Show()
  end
end

function AllModelSelectorView:InitScaleSliderValue(curScale)
  self.widget.scaleBar:SetValue(curScale)
end

function AllModelSelectorView:UpdateScaleSlider(curScale)
  local bar = self.widget.scaleBar
  local curValue = curScale
  local minValue = bar:GetMinValue()
  local maxValue = bar:GetMaxValue()
  local ratio = (curValue - minValue) / (maxValue - minValue)
  local width = 288
  local progress = width * ratio
  local val = self:GetChild("ScaleVal", bar)
  local pro = self:GetChild("Pro", bar)
  curValue = string.format("%.1f", curValue)
  curValue = tonumber(curValue)
  val:SetText(curValue)
  pro:ChangeTexUVWidth(progress)
  pro:SetWidth(progress)
  bar:SetValue(curValue)
end

function AllModelSelectorView:UpdateModelScale(scale)
  local tmpBody = self.widget.modelview:getActorBody()
  tmpBody = tolua.cast(tmpBody, "ActorBody")
  if tmpBody then
    tmpBody:setScale(scale)
  end
  self:UpdateScaleSlider(scale)
end

function AllModelSelectorView:SetLeftTabVisible(bShow)
  local x = 0
  local y = 30
  if bShow then
    self.widget.leftBkg:Show()
    self.widget.leftTab:Show()
  else
    self.widget.leftBkg:Hide()
    self.widget.leftTab:Hide()
    x = -50
  end
  self.widget.modelframe:SetPoint("topleft", "AllModelSelectorLeft", "topright", x, y)
  self.widget.rotatebtn:SetPoint("topleft", "AllModelSelectorLeft", "topright", x, y)
end
