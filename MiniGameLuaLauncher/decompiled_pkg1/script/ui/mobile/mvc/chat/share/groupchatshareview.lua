local GroupChatShareView = Class("GroupChatShareView", ClassList.UIBaseView)

function GroupChatShareView:Create(param)
  return ClassList.GroupChatShareView.new(param)
end

function GroupChatShareView:Init()
  self.titleText = getglobal("GroupChatShareTitle")
  self.groupSliding = getglobal("GroupChatShareList")
  self.groupList = {}
end

function GroupChatShareView:SetTitle(title)
  self.titleText:SetText(title)
end

function GroupChatShareView:InitGroupList()
  self.groupList = {}
  local parent = "GroupChatShareList"
  local plane = "GroupChatShareListPlane"
  local template = "GroupChatShareTemplate"
  local typename = "Frame"
  for i = 1, self.define.maxGroupNum do
    local name = "GroupChatShareList" .. i
    local group = UIFrameMgr:CreateFrameByTemplate(typename, name, template, parent)
    if group then
      group:SetPoint("top", "GroupChatShareListPlane", "top", 0, (i - 1) * self.define.groupHeight)
      group:SetClientID(i)
      table.insert(self.groupList, group)
    end
  end
end

function GroupChatShareView:UpdateGroupList(groupData)
  if #groupData == 0 then
    self:GetChild("NoThingBkg", self.root):Show()
    self:GetChild("NoThingTxt", self.root):Show()
    self.groupSliding:Hide()
  else
    self:GetChild("NoThingBkg", self.root):Hide()
    self:GetChild("NoThingTxt", self.root):Hide()
    self.groupSliding:Show()
    local y = 0
    local showIconCount = 0
    for i = 1, #self.groupList do
      local group = self.groupList[i]
      local groupName = self:GetChild("Name", group)
      local groupNumber = self:GetChild("Number", group)
      local groupIcon = self:GetChild("HeadIcon", group)
      local shareBtn = self:GetChild("ShareBtn", group)
      local shareBtnNormal = self:GetChild("Normal", shareBtn)
      local shareBtnPushed = self:GetChild("PushedBG", shareBtn)
      if group then
        if i <= #groupData then
          group:Show()
          groupName:SetText(groupData[i].groupname)
          groupNumber:SetText(GetS(self.define.memberStr, #groupData[i].members or 0))
          local headiconPath = GetGroupIconPath(groupData[i])
          if headiconPath then
            groupIcon:SetTexture(headiconPath)
          end
          shareBtn:Enable()
          shareBtnNormal:SetGray(false)
          shareBtnPushed:SetGray(false)
          showIconCount = showIconCount + 1
        else
          group:Hide()
        end
      end
    end
    y = showIconCount * self.define.groupSpacingY
    y = y > self.define.groupListHeight and y or self.define.groupListHeight
    self:GetChild("Plane", self.groupSliding):SetHeight(y)
  end
end

function GroupChatShareView:DisableShareBtn(groupIndex)
  local group = self.groupList[groupIndex]
  local shareBtn = self:GetChild("ShareBtn", group)
  local shareBtnNormal = self:GetChild("Normal", shareBtn)
  local shareBtnPushed = self:GetChild("PushedBG", shareBtn)
  shareBtn:Disable()
  shareBtnNormal:SetGray(true)
  shareBtnPushed:SetGray(true)
end
