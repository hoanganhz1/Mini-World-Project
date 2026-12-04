local FullyCustomModelImportView = Class("FullyCustomModelImportView", ClassList.UIBaseView)

function FullyCustomModelImportView:Create(param)
  return ClassList.FullyCustomModelImportView.new(param)
end

function FullyCustomModelImportView:Init()
  self.frame = getglobal("FullyCustomModelImport")
  self.tabs = {
    getglobal("FullyCustomModelImportTabs1"),
    getglobal("FullyCustomModelImportTabs2"),
    getglobal("FullyCustomModelImportTabs3"),
    getglobal("FullyCustomModelImportTabs4")
  }
  self.classBox = getglobal("FullyCustomModelImportCustomModelClassBox")
  self.listFrame = getglobal("FullyCustomModelImportCustomModelListFrame")
  self.classPlane = getglobal("FullyCustomModelImportCustomModelClassBoxPlane")
  self.listPlane = getglobal("FullyCustomModelImportCustomModelListFrameListBoxPlane")
  self.modelClasses = {}
  self.modelGrids = {}
  self:GetChild("Name", self.tabs[1]):SetText(GetS(3698))
  self:GetChild("Name", self.tabs[2]):SetText(GetS(20398))
  self:GetChild("Name", self.tabs[3]):SetText(GetS(20400))
  self:GetChild("Name", self.tabs[4]):SetText(GetS(20399))
  self:CreateModelClass(10)
  if isAbroadEvn() then
    self.root:SetFrameLevel(3101)
  end
end

function FullyCustomModelImportView:InitTabs(param)
  if param.importType then
    if param.importType == "model" then
      self.tabs[3]:Hide()
      self.tabs[4]:Hide()
      if ClientCurGame and ClientCurGame:isInGame() then
        self.tabs[1]:SetPoint("top", "FullyCustomModelImportTabs", "top", 0, 11)
        self.tabs[2]:SetPoint("top", self.tabs[1]:GetName(), "top", 0, 72)
      else
        self.tabs[1]:Hide()
        self.tabs[2]:SetPoint("top", "FullyCustomModelImportTabs", "top", 0, 11)
      end
    else
      self.tabs[1]:Hide()
      self.tabs[2]:Hide()
      if ClientCurGame and ClientCurGame:isInGame() then
        self.tabs[3]:SetPoint("top", "FullyCustomModelImportTabs", "top", 0, 11)
        self.tabs[4]:SetPoint("top", self.tabs[3]:GetName(), "top", 0, 72)
      else
        self.tabs[3]:Hide()
        self.tabs[4]:SetPoint("top", "FullyCustomModelImportTabs", "top", 0, 11)
      end
    end
  else
    self.tabs[3]:Show()
    self.tabs[4]:Show()
    self.tabs[1]:Show()
    self.tabs[2]:Show()
    self.tabs[1]:SetPoint("top", "FullyCustomModelImportTabs", "top", 0, 11)
    self.tabs[2]:SetPoint("top", self.tabs[1]:GetName(), "top", 0, 72)
    self.tabs[3]:SetPoint("top", self.tabs[2]:GetName(), "top", 0, 72)
    self.tabs[4]:SetPoint("top", self.tabs[3]:GetName(), "top", 0, 72)
  end
end

function FullyCustomModelImportView:Refresh()
end

function FullyCustomModelImportView:BackToClassBox()
  self.listFrame:Hide()
  self.classBox:Show()
end

function FullyCustomModelImportView:UpdateTabs(index)
  for i = 1, #self.tabs do
    local tab = self.tabs[i]
    if i == index then
      self:GetChild("Normal", tab):Hide()
      self:GetChild("Checked", tab):Show()
      self:GetChild("Name", tab):SetTextColor(55, 54, 49)
    else
      self:GetChild("Normal", tab):Show()
      self:GetChild("Checked", tab):Hide()
      self:GetChild("Name", tab):SetTextColor(55, 54, 49)
    end
  end
end

function FullyCustomModelImportView:UpdateModelBox(index, t)
  self.classBox:Show()
  self.listFrame:Hide()
  local num = #t
  self:CreateModelClass(num)
  for i = 1, #self.modelClasses do
    local class = self.modelClasses[i]
    if i <= num then
      class:Show()
      local list = self:GetChild("List", class)
      local emptyIcon = self:GetChild("EmptyIcon", class)
      local classNameUI = self:GetChild("Name", class)
      classNameUI:SetText(GetRealClassName(t[i].classname))
      local num = #t[i].info
      if 0 < num then
        list:Show()
        emptyIcon:Hide()
        if t[i].classtype == ANIMATION_TYPE then
          UpdateOneMotionClassList(t[i].info, list)
        else
          UpdateOneModelClassList(t[i].info, list, self.define.classType[index].class, -1)
        end
      else
        list:Hide()
        emptyIcon:Show()
      end
    else
      class:Hide()
    end
  end
  if num <= 4 then
    self.classPlane:SetSize(710, 368)
  else
    local row = math.ceil(num / 4)
    self.classPlane:SetSize(710, row * 225)
  end
end

function UpdateOneMotionClassList(t, listui)
  print("kekeke UpdateOneMotionClassList t:", t, #t)
  for i = 1, 9 do
    local icon = getglobal(listui:GetName() .. "Icon" .. i)
    local iconBkg = getglobal(listui:GetName() .. "IconBkg" .. i)
    if i <= #t then
      icon:Show()
      iconBkg:Show()
      icon:SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
      if t[i].motiontype == MotionDataType.GROUP then
        icon:SetTexUV("icon_model_pack")
      elseif t[i].motionfrom == _G.g_enum_comm.ResCenter.MotionFrom.CUSTOM_MODEL then
        icon:SetTexUV("icon_bone")
      else
        icon:SetTexUV("icon_model")
      end
      if t[i].canchoose then
        icon:SetGray(false)
      else
        icon:SetGray(true)
      end
    else
      icon:Hide()
      iconBkg:Hide()
    end
  end
end

function FullyCustomModelImportView:UpdateListFrame(index, t, type)
  self:GetChild("Name", self.listFrame):SetText(GetRealClassName(t.classname))
  local num = #t.info
  self:CreateModelGrid(num)
  for i = 1, #self.modelGrids do
    local grid = self.modelGrids[i]
    if i <= num then
      grid:Show()
      self:GetChild("Check", grid):Hide()
      if t.classtype == ANIMATION_TYPE then
        self:GetChild("Icon", grid):SetTextureHuiresXml("ui/mobile/texture2/shop.xml")
        if t.info[i].motiontype == MotionDataType.GROUP then
          self:GetChild("Icon", grid):SetTexUV("icon_model_pack")
        elseif t.info[i].motionfrom == _G.g_enum_comm.ResCenter.MotionFrom.CUSTOM_MODEL then
          self:GetChild("Icon", grid):SetTexUV("icon_bone")
        else
          self:GetChild("Icon", grid):SetTexUV("icon_model")
        end
      else
        SetModelIcon(self:GetChild("Icon", grid), t.info[i].filename, t.info[i].modeltype)
      end
      if t.info[i].canchoose then
        self:GetChild("Icon", grid):SetGray(false)
      else
        self:GetChild("Icon", grid):SetGray(true)
      end
      grid:SetClientString(t.info[i].filename)
      grid:SetClientUserData(0, index)
      if t.classtype ~= ANIMATION_TYPE then
        local bkg = self:GetChild("Bkg", grid)
        if t.info[i].status == DOWNLOAD_STATUS then
          bkg:SetTexUV("img_icon_lignt_y")
        else
          bkg:SetTexUV("img_icon_lignt")
        end
        local ui_state = self:GetChild("State", grid)
        local isInBanResList = IsResourceInBanResList(t.info[i].resId)
        if ui_state then
          if isInBanResList then
            ui_state:SetAngle(0)
            ui_state:Show()
            ui_state:SetTexUV("icon_report")
            ui_state:SetWidth(17)
            ui_state:SetHeight(14)
          elseif t.info[i].status == DOWNLOAD_STATUS then
            ui_state:SetAngle(180)
            ui_state:Show()
            ui_state:SetTexUV("icon_top_b")
            ui_state:SetWidth(14)
            ui_state:SetHeight(16)
          else
            ui_state:Hide()
          end
        end
      end
    else
      grid:Hide()
    end
  end
  if num <= 24 then
    self.listPlane:SetHeight(270)
  else
    local addline = math.ceil((#t.info - 24) / 8)
    local height = addline * 92 + 270
    self.listPlane:SetHeight(height)
  end
  self.classBox:Hide()
  self.listFrame:Show()
end

function FullyCustomModelImportView:UpdateModelGrid(index)
  if not self.modelGrids[index] then
    return
  end
  for i = 1, #self.modelGrids do
    local grid = self.modelGrids[i]
    if i == index then
      self:GetChild("Check", grid):Show()
    else
      self:GetChild("Check", grid):Hide()
    end
  end
end

function FullyCustomModelImportView:CreateModelClass(num)
  if num <= #self.modelClasses then
    return
  end
  for i = #self.modelClasses + 1, num do
    local class = UIFrameMgr:CreateFrameByTemplate("Button", "FullyCustomModelImportClass" .. i, "ModelClassTemplate", "FullyCustomModelImportCustomModelClassBox")
    if class then
      local x = i % 4
      local y = math.floor((i - 1) / 4)
      if x == 0 then
        x = 4
      end
      table.insert(self.modelClasses, class)
      class:SetClientID(i)
      class:SetPoint("topleft", "FullyCustomModelImportCustomModelClassBoxPlane", "topleft", (x - 1) * 187, y * 225)
    end
  end
end

function FullyCustomModelImportView:CreateModelGrid(num)
  if num <= #self.modelGrids then
    return
  end
  for i = #self.modelGrids + 1, num do
    local class = UIFrameMgr:CreateFrameByTemplate("Button", "FullyCustomModelImportModelGrid" .. i, "ModCustomModelGridTemplate", "FullyCustomModelImportCustomModelListFrameListBox")
    if class then
      local x = i % 8
      local y = math.floor((i - 1) / 8)
      if x == 0 then
        x = 8
      end
      table.insert(self.modelGrids, class)
      class:SetClientID(i)
      class:SetPoint("topleft", "FullyCustomModelImportCustomModelListFrameListBoxPlane", "topleft", (x - 1) * 92, y * 92)
    end
  end
end
