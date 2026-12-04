local WorkSpaceDialogsView = Class("WorkSpaceDialogsView", ClassList.UIBaseView)

function WorkSpaceDialogsView:Create(param)
  return ClassList.WorkSpaceDialogsView.new(param)
end

function WorkSpaceDialogsView:Init()
  self.title = getglobal("WorkSpaceDialogsName")
  self.bkg = self:GetChild("Bkg", self.root)
  self.leftBtn = self:GetChild("LeftBtn", self.root)
  self.rightBtn = self:GetChild("RightBtn", self.root)
  self.centerBtn = self:GetChild("CenterBtn", self.root)
  self.closeBtn = self:GetChild("CloseBtn", self.root)
  self.joinFrame = self:GetChild("Join", self.root)
  self.joinDesc1 = self:GetChild("Desc1", self.joinFrame)
  self.joinDesc2 = self:GetChild("Desc2", self.joinFrame)
  self.leaveFrame = self:GetChild("Leave", self.root)
  self.leaveDesc1 = self:GetChild("Desc1", self.leaveFrame)
  self.leaveDesc2 = self:GetChild("Desc2", self.leaveFrame)
  self.leaveDesc3 = self:GetChild("Desc3", self.leaveFrame)
  self.leavetime = self:GetChild("Time", self.leaveFrame)
  self.delStr = self:GetChild("DelStr", self.root)
  self.frameCfg = {
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN] = {
      self.joinFrame,
      self.joinDesc1
    },
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_LEAVE] = {
      self.leaveFrame
    },
    [WORKSPACE_DIALOGS_TYPE.CONFIRM_DELETE_MEMBER] = {
      self.delStr,
      self.delStr
    }
  }
  self:InitTxt()
  self.interface = GetInst("WorkSpaceInterface")
end

function WorkSpaceDialogsView:InitTxt()
  self.joinDesc1:SetText("", 55, 54, 49)
  self.joinDesc2:SetText(self.define.joinDesc2, 101, 116, 118)
  self.leaveDesc1:SetText("", 101, 116, 118)
  self.leaveDesc2:SetText(self.define.leaveDesc2, 55, 54, 49)
  self.leaveDesc3:SetText(self.define.leaveDesc3, 55, 54, 49)
  self.leavetime:SetText("", 101, 116, 118)
  self.delStr:SetText("", 55, 54, 49)
end

function WorkSpaceDialogsView:initBtnStatus(curType, cfgInfo)
  local cfg = {
    "center",
    "left",
    "right"
  }
  for key, value in pairs(cfg) do
    local val2 = value .. "Btn"
    if cfgInfo[value] then
      self[val2]:Show()
      if cfgInfo[value].text then
        local nameText = self:GetChild("Text", self[val2])
        nameText:SetText(cfgInfo[value].text)
      end
    else
      self[val2]:Hide()
    end
  end
  for key, value in pairs(self.frameCfg) do
    self.interface:ShowHide(value[1], curType == key)
    for i = 2, #value do
      local param = cfgInfo["desc" .. i - 1]
      if param then
        value[i]:SetText(param)
      end
    end
  end
  if curType == WORKSPACE_DIALOGS_TYPE.CONFIRM_LEAVE then
    self.closeBtn:Hide()
    self.leftBtn:SetPoint("bottomright", "WorkSpaceDialogsBkg", "bottomright", -69, -22)
    self.rightBtn:SetPoint("bottomleft", "WorkSpaceDialogsBkg", "bottomleft", 69, -22)
  else
    self.closeBtn:Show()
    self.leftBtn:SetPoint("bottomleft", "WorkSpaceDialogsBkg", "bottomleft", 69, -22)
    self.rightBtn:SetPoint("bottomright", "WorkSpaceDialogsBkg", "bottomright", -69, -22)
  end
  if curType == WORKSPACE_DIALOGS_TYPE.CONFIRM_JOIN then
    self.bkg:SetSize(653, 415)
  else
    self.bkg:SetSize(653, 338)
  end
  self.title:SetText(cfgInfo.title or "")
end
