local DeveloperEditScriptView = Class("DeveloperEditScriptView", ClassList.UIBaseView)

function DeveloperEditScriptView:Create(param)
  return ClassList.DeveloperEditScriptView.new(param)
end

function DeveloperEditScriptView:Init()
  self.groupSlidingFrame = getglobal("DeveloperEditScriptGroupList")
  self.itemSlidingFrame = getglobal("DeveloperEditScriptItemList")
  self.itemEmptyBg = getglobal("DeveloperEditScriptEmptyBg")
  self.itemEmptyTitle = getglobal("DeveloperEditScriptEmptyTitle")
  self.sortOKBtn = getglobal("DeveloperEditScriptOkBtn")
  self.exitHandleModeBtn = getglobal("DeveloperEditScriptExitHandleModeBtn")
  self.coverBtn = getglobal("DeveloperEditScriptCoverBtn")
  self.addGroupBtn = getglobal("DeveloperEditScriptAddGroupBtn")
end

function DeveloperEditScriptView:UpdateGroupBtnState(groupIndex)
  local count = #self.define.groupBtnDefine.btnName
  for i = 1, count do
    local checked = self:GetChild("Btn" .. i .. "Checked", self.groupSlidingFrame)
    local btnColor = self.define.groupBtnDefine.btnColor
    if groupIndex == i then
      checked:Show()
    else
      checked:Hide()
    end
  end
end

function DeveloperEditScriptView:UpdateGroup(groupDataList, groupIndex, ItemOrderConfig)
  local offsetY = self.define.groupBtnDefine.offsetY
  local height = self.define.groupBtnDefine.height
  local count = #self.define.groupBtnDefine.btnName
  local y = self.define.groupBtnDefine.startY
  local bNeedShowOkBtn = false
  for i = 1, count do
    local btnObj = self:GetChild("Btn" .. i, self.groupSlidingFrame)
    local btnCheckedObj = self:GetChild("Checked", btnObj)
    local btnNameObj = self:GetChild("Name", btnObj)
    if i <= #groupDataList then
      btnObj:Show()
      btnObj:SetPoint("top", "DeveloperEditScriptGroupListPlane", "top", 0, y)
      y = y + offsetY + height
      btnNameObj:SetText(groupDataList[i].groupname)
      local upBtnObj = self:GetChild("UpBtn", btnObj)
      local downBtnObj = self:GetChild("DownBtn", btnObj)
      upBtnObj:Hide()
      downBtnObj:Hide()
      local fucBtnObj = self:GetChild("FucBtn", btnObj)
      if ItemOrderConfig and ItemOrderConfig.fucTypeDefine and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.group then
        print("AAA:")
        fucBtnObj:Hide()
        if ItemOrderConfig.groupIndex == i then
          print("BBB:")
          upBtnObj:Show()
          downBtnObj:Show()
          bNeedShowOkBtn = true
        end
      else
        fucBtnObj:Show()
      end
    else
      btnObj:Hide()
    end
    if i == groupIndex then
      btnCheckedObj:Show()
    else
      btnCheckedObj:Hide()
    end
  end
  self.sortOKBtn:Hide()
  if bNeedShowOkBtn then
    self.sortOKBtn:Show()
  end
  if y > self.define.groupBtnDefine.planeBaseHeight then
    self:GetChild("Plane", self.groupSlidingFrame):SetSize(self.define.groupBtnDefine.planeBaseWidth, y)
  else
    self:GetChild("Plane", self.groupSlidingFrame):SetSize(self.define.groupBtnDefine.planeBaseWidth, self.define.groupBtnDefine.planeBaseHeight)
  end
end

function DeveloperEditScriptView:UpdateItem(itemDataList, stateList, groupIndex, ItemOrderConfig)
  if not itemDataList then
    self.itemEmptyBg:Show()
    self.itemEmptyTitle:Show()
    self.itemSlidingFrame:Hide()
  else
    self.itemEmptyBg:Hide()
    self.itemEmptyTitle:Hide()
    self.itemSlidingFrame:Show()
    local height = self.define.itemBtnDefine.height
    local y = 0
    local itemCount = self.define.itemBtnDefine.count
    local bNeedShowOkBtn = false
    for i = 1, itemCount do
      local btnObj = self:GetChild("Btn" .. i, self.itemSlidingFrame)
      if i <= #itemDataList then
        btnObj:Show()
        btnObj:SetPoint("top", "DeveloperEditScriptItemListPlane", "top", 0, y)
        y = y + height
        local data = itemDataList[i]
        self:GetChild("Name", btnObj):SetText(data.title)
        self:GetChild("Add", btnObj):Hide()
        self:GetChild("IconAdd", btnObj):Hide()
        self:GetChild("TextAdd", btnObj):Hide()
        self:GetChild("Name", btnObj):Show()
        self:GetChild("FucBtn", btnObj):Show()
        self:GetChild("SwitchBtn", btnObj):Show()
        local isUse = stateList[groupIndex].param[i].isUse
        if isUse then
          self:GetChild("SwitchBtnCheck", btnObj):Show()
        else
          self:GetChild("SwitchBtnCheck", btnObj):Hide()
        end
        local upBtnObj = self:GetChild("UpBtn", btnObj)
        local downBtnObj = self:GetChild("DownBtn", btnObj)
        upBtnObj:Hide()
        downBtnObj:Hide()
        local fucBtnObj = self:GetChild("FucBtn", btnObj)
        if ItemOrderConfig and ItemOrderConfig.fucTypeDefine and ItemOrderConfig.fucType == ItemOrderConfig.fucTypeDefine.item then
          print("AAA:")
          fucBtnObj:Hide()
          if ItemOrderConfig.itemIndex == i then
            print("BBB:")
            upBtnObj:Show()
            downBtnObj:Show()
            bNeedShowOkBtn = true
          end
        else
          fucBtnObj:Show()
        end
      else
        btnObj:Hide()
      end
    end
    local btnObjNew = self:GetChild("BtnNew", self.itemSlidingFrame)
    local height = self.define.itemBtnDefine.height
    btnObjNew:Show()
    btnObjNew:SetPoint("top", "DeveloperEditScriptItemList" .. "Plane", "top", 0, y)
    y = y + height
    self:GetChild("Add", btnObjNew):Show()
    self:GetChild("IconAdd", btnObjNew):Show()
    self:GetChild("TextAdd", btnObjNew):Show()
    self:GetChild("Name", btnObjNew):Hide()
    self:GetChild("FucBtn", btnObjNew):Hide()
    self:GetChild("SwitchBtn", btnObjNew):Hide()
    self:GetChild("UpBtn", btnObjNew):Hide()
    self:GetChild("DownBtn", btnObjNew):Hide()
    self.sortOKBtn:Hide()
    if bNeedShowOkBtn then
      self.sortOKBtn:Show()
    end
    if y > self.define.itemBtnDefine.planeBaseHeight then
      self:GetChild("Plane", self.itemSlidingFrame):SetSize(self.define.itemBtnDefine.planeBaseWidth, y)
    else
      self:GetChild("Plane", self.itemSlidingFrame):SetSize(self.define.itemBtnDefine.planeBaseWidth, self.define.itemBtnDefine.planeBaseHeight)
    end
    if self.define.m_boldmodle == true then
      self.addGroupBtn:Hide()
      btnObjNew:Hide()
    else
      self.addGroupBtn:Show()
      btnObjNew:Show()
    end
  end
end

function DeveloperEditScriptView:ShowYellowTagTagForGroup(isShow, groupIndex, count)
  for i = 1, count do
    local btnObj = self:GetChild("Btn" .. i, self.groupSlidingFrame)
    local yellowTag = self:GetChild("YellowTag", btnObj)
    local fucBtn = self:GetChild("FucBtn", btnObj)
    if isShow then
      if i == groupIndex then
        yellowTag:Show()
      else
        yellowTag:Hide()
      end
      fucBtn:Hide()
    else
      yellowTag:Hide()
      fucBtn:Show()
    end
  end
end

function DeveloperEditScriptView:ShowExitHandleModeBtn(isShow)
  if isShow then
    self.addGroupBtn:Hide()
    self.exitHandleModeBtn:Show()
  else
    if self.define.m_boldmodle == true then
      self.addGroupBtn:Hide()
    else
      self.addGroupBtn:Show()
    end
    self.exitHandleModeBtn:Hide()
  end
end

function DeveloperEditScriptView:ShowCoverBtn(isShow)
  if isShow then
    self.coverBtn:Show()
  else
    self.coverBtn:Hide()
  end
end

function DeveloperEditScriptView:updateOldModleView(allgroupdata)
  if self.define.m_boldmodle == true then
    self.addGroupBtn:Hide()
    local btnObjNew = self:GetChild("BtnNew", self.itemSlidingFrame)
    if btnObjNew then
      btnObjNew:Hide()
    end
  else
    self.addGroupBtn:Show()
    local btnObjNew = self:GetChild("BtnNew", self.itemSlidingFrame)
    if btnObjNew then
      btnObjNew:Show()
    end
  end
end
