local ShareArchiveTopicView = Class("ShareArchiveTopicView", ClassList.UIBaseView)

function ShareArchiveTopicView:Create(param)
  return ClassList.ShareArchiveTopicView.new(param)
end

function ShareArchiveTopicView:Init(param)
  self.widget = {}
  self.widget.frame = self:GetChild("Frame")
  self.widget.bkg = self:GetChild("Bkg")
  self.widget.title = self:GetChild("FrameTitle")
  self.widget.nametitle = self:GetChild("FrameNameTitle")
  self.widget.topiceditbkg = self:GetChild("FrameTopicEditBkg")
  self.widget.addtopicbtn = self:GetChild("FrameAddTopicBtn")
  self.widget.selecttitle = self:GetChild("FrameSelectTitle")
  self.widget.line1 = self:GetChild("FrameLine1")
  self.widget.topicEdit = self:GetChild("FrameTopicEdit")
  self.widget.topicEdit:setMaxChar(30)
  self.widget.topicDefault = self:GetChild("FrameTopicDefault")
  self.widget.topicList = self:GetChild("FrameTopicList")
  self.widget.topicListPlane = self:GetChild("FrameTopicListPlane")
end

function ShareArchiveTopicView:GetEditText()
  return self.widget.topicEdit:GetText()
end

function ShareArchiveTopicView:OnFocusDescEdit()
  self.widget.topicDefault:Hide()
end

function ShareArchiveTopicView:SetEditText(text)
  self.widget.topicEdit:SetText(text)
  if "" == text or nil == text then
    self.widget.topicEdit:SetText("")
    self.widget.topicDefault:Show()
  else
    self.widget.topicDefault:Hide()
  end
end

function ShareArchiveTopicView:HallModel()
  self.widget.title:Hide()
  self.widget.nametitle:Hide()
  self.widget.topiceditbkg:Hide()
  self.widget.addtopicbtn:Hide()
  self.widget.topicEdit:Hide()
  self.widget.topicDefault:Hide()
  self.widget.line1:Hide()
  self.widget.selecttitle:SetPoint("topleft", "ShareArchiveTopicFrame", "topleft", 61, 80)
  self.widget.topicList:SetPoint("top", "ShareArchiveTopicFrame", "top", 0, 122)
  self.widget.frame:SetHeight(326)
  self.widget.bkg:SetHeight(326)
end

function ShareArchiveTopicView:OtherModel()
  self.widget.frame:SetHeight(496)
  self.widget.bkg:SetHeight(496)
  self.widget.title:Show()
  self.widget.nametitle:Show()
  self.widget.topiceditbkg:Show()
  self.widget.addtopicbtn:Show()
  self.widget.topicEdit:Show()
  self.widget.topicDefault:Show()
  self.widget.line1:Show()
  self.widget.selecttitle:SetPoint("topleft", "ShareArchiveTopicFrame", "topleft", 61, 226)
  self.widget.topicList:SetPoint("top", "ShareArchiveTopicFrame", "top", 0, 268)
end

function ShareArchiveTopicView:UpdateEditor(topicInfo)
  if topicInfo and self.define.TopicStatus.Illegal ~= topicInfo.status then
    self:SetEditText(topicInfo.content)
  else
    self:SetEditText(nil)
  end
end

function ShareArchiveTopicView:UpdateList(list)
  if not list or "table" ~= type(list) then
    return
  end
  local typeName = "Button"
  local tableViewName = self.widget.topicList:GetName()
  local templateName = "ShareArchiveTopicHotBtnT"
  local row = 1
  local cur_width = 0
  local list_width = self.widget.topicList:GetWidth()
  local list_height = self.widget.topicList:GetHeight()
  local interval = 20
  local cell_width = 142
  local cell_height = 42
  local index = 1
  for i = 1, #list do
    if nil ~= list[index].id then
      local itemName = tableViewName .. "Item" .. index
      local cell = UIFrameMgr:CreateFrameByTemplate(typeName, itemName, templateName, tableViewName)
      cell:SetClientID(list[index].id)
      local bkg = getglobal(cell:GetName() .. "Bkg")
      local text = getglobal(cell:GetName() .. "Name")
      if bkg and text then
        local text_width = text:GetTextExtentWidth(list[index].content) + 60
        cell_width = text_width + 2 * interval - 20
        text:SetWidth(text_width)
        cell:SetWidth(cell_width)
        bkg:SetWidth(cell_width)
        local flag = GetInst("TempMapInterface"):GetTopicFlag()
        text:SetText(flag .. " " .. list[index].content .. " " .. flag)
      end
      local x = cur_width
      cur_width = cur_width + cell_width + interval
      if list_width < cur_width then
        x = 0
        cur_width = cell_width + interval
        row = row + 1
      end
      local y = 0
      if 1 < row then
        y = (row - 1) * (cell_height + interval)
      end
      cell:SetPoint("topleft", tableViewName .. "Plane", "topleft", x, y)
      self.widget.topicListPlane:SetHeight(y + cell_height + 5)
      if list_height < y + cell_height then
        self.widget.topicList:setDealMsg(true)
      else
        self.widget.topicList:setDealMsg(false)
      end
      index = index + 1
    end
  end
  while true do
    local itemName = tableViewName .. "Item" .. index
    local obj = getglobal(itemName)
    if not obj then
      break
    end
    obj:Hide()
    index = index + 1
  end
end
