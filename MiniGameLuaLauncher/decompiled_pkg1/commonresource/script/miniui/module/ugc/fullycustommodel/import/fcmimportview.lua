local FCMImportView = Class("FCMImportView", ClassList.UIBaseView)

function FCMImportView:Create(param)
  return ClassList.FCMImportView.new(param)
end

function FCMImportView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(12)
  end
end

function FCMImportView:GetHandleNodes()
  self.widgets = {}
  self.closeBtn = self.root:getChild("CloseBtn")
  self.confirmBtn = self.root:getChild("ConfirmBtn")
  self.backBtn = self.root:getChildByPath("ListFrame.BackBtn")
  local left_list = self.root:getChild("LeftList")
  self.tabs = {
    left_list:getChildAt(0),
    left_list:getChildAt(1),
    left_list:getChildAt(2),
    left_list:getChildAt(3)
  }
  self.classBox = self.root:getChild("ClassBox")
  self.listFrame = self.root:getChild("ListFrame")
  self.listBox = self.listFrame:getChild("ListBox")
  self.modelClasses = {}
  self.modelGrids = {}
  self.tabs[1]:getChild("title"):setText(GetS(3698))
  self.tabs[2]:getChild("title"):setText(GetS(20398))
  self.tabs[3]:getChild("title"):setText(GetS(20400))
  self.tabs[4]:getChild("title"):setText(GetS(20399))
  self:CreateModelClass(10)
end

function FCMImportView:InitView()
end

function FCMImportView:InitTabs(param)
  if param.importType then
    if param.importType == "model" then
      self.tabs[3]:setVisible(false)
      self.tabs[4]:setVisible(false)
      if ClientCurGame and ClientCurGame:isInGame() then
      else
        self.tabs[1]:setVisible(false)
      end
    else
      self.tabs[1]:setVisible(false)
      self.tabs[2]:setVisible(false)
      if ClientCurGame and ClientCurGame:isInGame() then
      else
        self.tabs[3]:setVisible(false)
      end
    end
  else
    self.tabs[3]:setVisible(true)
    self.tabs[4]:setVisible(true)
    self.tabs[1]:setVisible(true)
    self.tabs[2]:setVisible(true)
  end
end

function FCMImportView:CreateModelClass(num)
  if num <= #self.modelClasses then
    return
  end
  for i = #self.modelClasses + 1, num do
    local obj = UIPackage:createObject("ugc_fullyCustomModel", "ClassTemplate")
    if obj then
      self.classBox:addChild(obj)
      table.insert(self.modelClasses, obj)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
        self:ModelClassClicked(i)
      end)
    end
  end
end

function FCMImportView:CreateModelGrid(num)
  if num <= #self.modelGrids then
    return
  end
  for i = #self.modelGrids + 1, num do
    local obj = UIPackage:createObject("ugc_fullyCustomModel", "GridTemplate")
    if obj then
      self.listBox:addChild(obj)
      table.insert(self.modelGrids, obj)
      GetInst("MiniUIEventDispatcher"):addEventListener(obj, UIEventType_Click, function(obj, context)
        self:GridBtnClicked(i)
      end)
    end
  end
end

function FCMImportView:UpdateTabs(index)
  for i = 1, #self.tabs do
    local tab = self.tabs[i]
    if i == index then
      tab:getChild("Checked"):setVisible(true)
    else
      tab:getChild("Checked"):setVisible(false)
    end
  end
end

function FCMImportView:UpdateModelBox(index, t)
  self.listFrame:setVisible(false)
  self.classBox:setVisible(true)
  local num = #t
  self:CreateModelClass(num)
  for i = 1, #self.modelClasses do
    local class = self.modelClasses[i]
    if i <= num then
      class:setVisible(true)
      local list = class:getChild("List")
      local emptyIcon = class:getChild("EmptyIcon")
      local classNameUI = class:getChild("title")
      classNameUI:setText(GetRealClassName(t[i].classname))
      local num = #t[i].info
      if 0 < num then
        list:setVisible(true)
        emptyIcon:setVisible(false)
        if t[i].classtype == ANIMATION_TYPE then
          self:UpdateOneMotionClassList(t[i].info, list)
        else
          self:UpdateOneModelClassList(t[i].info, list, self.define.classType[index].class, -1)
        end
      else
        list:setVisible(false)
        emptyIcon:setVisible(true)
      end
    else
      class:setVisible(false)
    end
  end
end

function FCMImportView:UpdateOneMotionClassList(t, listui)
  print("FCMImportView UpdateOneMotionClassList t:", t, #t)
  for i = 1, 9 do
    local nodeIcon = listui:getChildAt(i - 1)
    local icon = nodeIcon:getChild("Icon")
    local iconBkg = nodeIcon:getChild("IconBkg")
    if i <= #t then
      nodeIcon:setVisible(true)
      if t[i].motiontype == MotionDataType.GROUP then
        icon:setIcon("ui://c_shop/icon_model_pack")
      elseif t[i].motionfrom == _G.g_enum_comm.ResCenter.MotionFrom.CUSTOM_MODEL then
        icon:setIcon("ui://c_shop/icon_bone")
      else
        icon:setIcon("ui://c_shop/icon_model")
      end
      if t[i].canchoose then
        icon:setGrayed(false)
      else
        icon:setGrayed(true)
      end
    else
      nodeIcon:setVisible(false)
    end
  end
end

function FCMImportView:UpdateOneModelClassList(t, listui, lab, modelType)
  print("FCMImportView UpdateOneModelClassList t:", t, #t)
  for i = 1, 9 do
    local nodeIcon = listui:getChildAt(i - 1)
    local icon = nodeIcon:getChild("Icon")
    local iconBkg = nodeIcon:getChild("IconBkg")
    if i <= #t then
      nodeIcon:setVisible(true)
      modelType = t[i].modeltype and t[i].modeltype or modelType
      local modelTexture = MiniuiGetModelIconTexture(t[i].filename, modelType)
      icon:setTexture(modelTexture)
      if t[i].canchoose then
        icon:setGrayed(false)
      else
        icon:setGrayed(true)
      end
    else
      nodeIcon:setVisible(false)
    end
  end
end

function FCMImportView:UpdateListFrame(index, t, type)
  self.listFrame:getChild("Name"):setText(GetRealClassName(t.classname))
  local num = #t.info
  self:CreateModelGrid(num)
  for i = 1, #self.modelGrids do
    local grid = self.modelGrids[i]
    if i <= num then
      grid:setVisible(true)
      grid:getChild("Check"):setVisible(false)
      local icon = grid:getChild("Icon")
      if t.classtype == ANIMATION_TYPE then
        if t.info[i].motiontype == MotionDataType.GROUP then
          icon:setIcon("ui://c_shop/icon_model_pack")
        elseif t.info[i].motionfrom == _G.g_enum_comm.ResCenter.MotionFrom.CUSTOM_MODEL then
          icon:setIcon("ui://c_shop/icon_bone")
        else
          icon:setIcon("ui://c_shop/icon_model")
        end
      else
        local modelTexture = MiniuiGetModelIconTexture(t.info[i].filename, t.info[i].modeltype)
        icon:setTexture(modelTexture)
      end
      if t.info[i].canchoose then
        icon:setGrayed(false)
      else
        icon:setGrayed(true)
      end
      grid:setCustomData({
        filename = t.info[i].filename,
        index = index
      })
      if t.classtype ~= ANIMATION_TYPE then
        local bkg = grid:getChild("Bkg")
        if t.info[i].status == DOWNLOAD_STATUS then
          bkg:setURL("ui://common/img_icon_lignt_y")
        else
          bkg:setURL("ui://common/img_icon_lignt")
        end
        local ui_state = grid:getChild("State")
        local isInBanResList = IsResourceInBanResList(t.info[i].resId)
        if ui_state then
          if isInBanResList then
            ui_state:setScaleY(1)
            ui_state:setVisible(true)
            ui_state:setURL("ui://common/icon_report")
            ui_state:setSize(17, 14)
          elseif t.info[i].status == DOWNLOAD_STATUS then
            ui_state:setScaleY(-1)
            ui_state:setVisible(true)
            ui_state:setURL("ui://common/icon_top_b")
            ui_state:setSize(14, 16)
          else
            ui_state:setVisible(false)
          end
        end
      end
    else
      grid:setVisible(false)
    end
  end
  self.listFrame:setVisible(true)
  self.classBox:setVisible(false)
end

function FCMImportView:UpdateModelGrid(index)
  if not self.modelGrids[index] then
    return
  end
  for i = 1, #self.modelGrids do
    local grid = self.modelGrids[i]
    if i == index then
      grid:getChild("Check"):setVisible(true)
    else
      grid:getChild("Check"):setVisible(false)
    end
  end
end

function FCMImportView:ModelClassClicked(index)
  index = index or 1
  self:UpdateListFrame(index, self.model:GetByKey("classes")[self.model:GetByKey("curType")][index], self.model:GetByKey("curType"))
end

function FCMImportView:BackToClassBox()
  self.listFrame:setVisible(false)
  self.classBox:setVisible(true)
end

function FCMImportView:GridBtnClicked(newIndex)
  local obj = self.modelGrids[newIndex]
  local iconUI = obj:getChild("Icon")
  local iconState = obj:getChild("State")
  if iconState:isVisible() and iconState:getScaleY() == 1 then
    ShowGameTips(GetS(16359))
    return
  end
  if iconUI:isGrayed() then
    ShowGameTips(GetS(12538))
    return
  end
  local customData = obj:getCustomData()
  local fileName = customData.filename
  local classIndex = customData.index
  local t = self.model:GetByKey("classes")[self.model:GetByKey("curType")]
  self:UpdateModelGrid(newIndex)
  local curModel = {}
  if t[classIndex] and t[classIndex].info[newIndex] then
    curModel = t[classIndex].info[newIndex]
    if t[classIndex].classtype == ANIMATION_TYPE then
    elseif curModel.modelname and curModel.modelname ~= "" then
      UpdateTipsFrame(curModel.modelname, 0)
    else
      UpdateTipsFrame(GetS(12537), 0)
      curModel.modelname = ""
    end
    curModel.classtype = t[classIndex].classtype
  end
  if not curModel.filename then
    curModel.filename = fileName
  end
  self.model:SetByKey("curModel", curModel)
  local motionData = ARMotionCapture:GetSingleMotionData(curModel.filename)
  if motionData and motionData.DataType == MotionDataType.SINGLE then
    for _, value in pairs(motionData.Motion) do
      UpdateTipsFrame(value.Name or "", 0)
    end
  end
  local param = {}
  param.filename = curModel.filename
  param.restype = curModel.classtype
  param.current_menu = classIndex
  local ctrl = GetInst("UIManager"):GetCtrl("ResourceShopModel", "uiCtrlOpenList")
  if ctrl then
    ctrl.model:SetIncomingParam(param)
    ctrl:Refresh()
  else
    GetInst("UIManager"):Open("ResourceShopModel", param)
  end
end
