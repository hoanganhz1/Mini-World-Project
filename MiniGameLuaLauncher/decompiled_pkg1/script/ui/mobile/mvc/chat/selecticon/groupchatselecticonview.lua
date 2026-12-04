local GroupChatSelectIconView = Class("GroupChatSelectIconView", ClassList.UIBaseView)

function GroupChatSelectIconView:Create(param)
  return ClassList.GroupChatSelectIconView.new(param)
end

function GroupChatSelectIconView:Init()
  self.titleText = getglobal("GroupChatSelectIconTitleFrameName")
  self.tabSliding = getglobal("GroupChatSelectIconTabs")
  self.iconSliding = getglobal("GroupChatSelectIconList")
  self.tabList = {}
  self.iconList = {}
end

function GroupChatSelectIconView:SetTitle(title)
  self.titleText:SetText(title)
end

function GroupChatSelectIconView:InitTabList()
  self.tabList = {}
  for i = 1, self.define.maxTabNum do
    local tab = self:GetChild(i, self.tabSliding)
    tab:SetPoint("top", "GroupChatSelectIconTabsPlane", "top", 0, self.define.tabOffsetX + (i - 1) * self.define.tabHeight)
    table.insert(self.tabList, tab)
  end
end

function GroupChatSelectIconView:InitIconList()
  self.iconList = {}
  local parent = "GroupChatSelectIconList"
  local plane = "GroupChatSelectIconListPlane"
  local template = "GroupChatSelectIcon_CellTemplate"
  local typename = "Button"
  local x = 0
  local y = 0
  for i = 1, self.define.maxIconNum do
    local name = "GroupChatSelectIconList" .. i
    local item = UIFrameMgr:CreateFrameByTemplate(typename, name, template, parent)
    if item then
      x = (i - 1) % self.define.iconRowCount * self.define.iconSpacingX + self.define.iconOffsetX
      y = math.floor((i - 1) / self.define.iconRowCount) * self.define.iconSpacingX
      item:SetPoint("topleft", plane, "topleft", x, y)
      item:SetClientID(i)
      table.insert(self.iconList, item)
    end
  end
end

function GroupChatSelectIconView:UpdateTabList(tabType)
  local y = self.define.tabOffsetY
  for i = 1, #self.tabList do
    local tab = self.tabList[i]
    if tab then
      local checked = self:GetChild("Checked", tab)
      local btnName = self:GetChild("Name", tab)
      tab:Show()
      y = y + self.define.tabHeight
      btnName:SetText(self.define.tabName[i])
      if tabType == i then
        checked:Show()
      else
        checked:Hide()
      end
    end
  end
  y = y > self.define.tabListHeight and y or self.define.tabListHeight
  self:GetChild("Plane", self.tabSliding):SetHeight(y)
end

function GroupChatSelectIconView:UpdateIconList(tabType, typeData, iconIndex)
  local y = 0
  local showIconCount = 0
  for i = 1, #self.iconList do
    local icon = self.iconList[i]
    local iconTex = self:GetChild("Icon", icon)
    local iconChecked = self:GetChild("Checked", icon)
    if icon then
      if i <= #typeData then
        icon:Show()
        self:SetIcon(iconTex, typeData[i], tabType)
        if i == iconIndex then
          iconChecked:Show()
          UpdateTipsFrame(typeData[i].Name, 0)
        else
          iconChecked:Hide()
        end
        showIconCount = showIconCount + 1
      else
        icon:Hide()
      end
    end
  end
  y = math.ceil(showIconCount / self.define.iconRowCount) * self.define.iconSpacingX
  y = y > self.define.iconListHeight and y or self.define.iconListHeight
  self:GetChild("Plane", self.iconSliding):SetHeight(y)
end

function GroupChatSelectIconView:SetIcon(icon, data, tabType)
  if tabType == self.define.tabType.skin then
    local skinDef = RoleSkinCsv:get(data.ID)
    if skinDef then
      icon:SetTexture("ui/roleicons/" .. skinDef.Head .. ".png", true)
    end
  else
    icon:SetTexture("ui/roleicons/" .. data.ID .. ".png", true)
  end
end
