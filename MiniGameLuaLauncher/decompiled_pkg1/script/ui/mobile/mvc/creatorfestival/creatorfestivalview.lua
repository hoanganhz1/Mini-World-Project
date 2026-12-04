local CreatorFestivalView = Class("CreatorFestivalView", ClassList.UIBaseView)

function CreatorFestivalView:Create(param)
  return ClassList.CreatorFestivalView.new(param)
end

function CreatorFestivalView:Init(param)
  self.define = param.define
  self.define.UITabPanel = {}
  for i = 1, 2 do
    table.insert(self.define.UITabPanel, i, {
      btn = self:GetChild("TabPanelBtn" .. i),
      name = self:GetChild("TabPanelBtn" .. i .. "Name"),
      normalbg = self:GetChild("TabPanelBtn" .. i .. "Normal"),
      checkedname = self:GetChild("TabPanelBtn" .. i .. "CheckedName"),
      checkedbg = self:GetChild("TabPanelBtn" .. i .. "CheckedBG")
    })
    self.define.UITabPanel[i].name:SetText(GetS(110002 + i))
    self.define.UITabPanel[i].checkedname:SetText(GetS(110002 + i))
  end
  self.define.UIHelp = self:GetChild("HelpFrame")
  self.define.InfoAnswer = self:GetChild("HelpFrameInfoAnswer")
end

function CreatorFestivalView:SetTabSelected(tabId)
  for i, v in ipairs(self.define.UITabPanel) do
    if tabId == i then
      v.name:Hide()
      v.normalbg:Hide()
      v.checkedname:Show()
      v.checkedbg:Show()
    else
      v.name:Show()
      v.normalbg:Show()
      v.checkedname:Hide()
      v.checkedbg:Hide()
    end
  end
end

function CreatorFestivalView:ShowHelp(isShow)
  if isShow then
    self.define.UIHelp:Show()
    self:SetTimeText()
  else
    self.define.UIHelp:Hide()
  end
end

function CreatorFestivalView:SetTimeText()
  local config = GetInst("CreatorFestivalService"):GetRotateConfig()
  if self.define.InfoAnswer and config then
    local str1 = tostring(config.startTime)
    local str2 = tostring(config.endTime)
    if config.startTime then
      local list = utils.split(config.startTime, "-")
      if list and #list == 3 then
        local dayinfo = utils.split(list[3], " ")
        if dayinfo and #dayinfo == 2 then
          str1 = string.format("%s\229\185\180%s\230\156\136%s\230\151\165%s", list[1], list[2], dayinfo[1], dayinfo[2])
        else
          str1 = string.format("%s\229\185\180%s\230\156\136%s\230\151\165", list[1], list[2], list[3])
        end
      end
      list = utils.split(config.endTime, "-")
      if list and #list == 3 then
        local dayinfo = utils.split(list[3], " ")
        if dayinfo and #dayinfo == 2 then
          str2 = string.format("%s\229\185\180%s\230\156\136%s\230\151\165%s", list[1], list[2], dayinfo[1], dayinfo[2])
        else
          str2 = string.format("%s\229\185\180%s\230\156\136%s\230\151\165", list[1], list[2], list[3])
        end
      end
    end
    self.define.InfoAnswer:SetText(str1 .. " - " .. str2)
  end
end
