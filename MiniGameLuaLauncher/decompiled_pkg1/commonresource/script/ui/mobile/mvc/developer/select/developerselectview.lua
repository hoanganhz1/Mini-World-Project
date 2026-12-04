local DeveloperSelectView = Class("DeveloperSelectView", ClassList.UIBaseView)

function DeveloperSelectView:Create(param)
  return ClassList.DeveloperSelectView.new(param)
end

function DeveloperSelectView:Init()
  self.list = getglobal("DeveloperSelectList")
  self.titleText = getglobal("DeveloperSelectTitle")
end

function DeveloperSelectView:SetTitle(title)
  self.titleText:SetText(GetS(13019, title))
end

function DeveloperSelectView:UpdateOption(enableState, openState, objConfig, varConfig, newCount)
  local function hideAllChildObj(optionObj, childCount)
    for j = 1, childCount do
      local childObj = self:GetChild("Child" .. j, optionObj)
      
      childObj:Hide()
    end
  end
  
  local height = self.define.optionHeight
  local childHeight = self.define.optionChildHeight
  local offsetY = self.define.optionOffsetY
  local count = self.define.optionMaxCount
  local childCount = self.define.optionChildMaxCount
  local y = 7
  for i = 1, count do
    local optionObj = self:GetChild("Option" .. i, self.list)
    optionObj:SetPoint("top", "DeveloperSelectListPlane", "top", 0, y)
    if enableState[i] and tonumber(enableState[i]) ~= 0 then
      optionObj:Show()
      y = y + height
      local optionNameObj = self:GetChild("Name", optionObj)
      local optionDirObj = self:GetChild("Dir", optionObj)
      optionNameObj:SetText(self.define.option[i].name)
      if i == 2 then
        self:UpdateFuncNewTagCount(enableState, newCount)
      end
      if self.define.option[i].hasChild then
        optionDirObj:Show()
        if openState[i] then
          optionDirObj:SetAngle(self.define.openAngle)
          if self.define.option[i].id == self.define.optionType.world then
            for j = 1, childCount do
              local childObj = self:GetChild("Child" .. j, optionObj)
              if j <= #objConfig then
                childObj:Show()
                self:GetChild("Add", childObj):Hide()
                self:GetChild("AddName", childObj):Hide()
                self:GetChild("Name", childObj):SetText(objConfig[j].EnumName)
                childObj:SetPoint("top", "DeveloperSelectListPlane", "top", 0, y)
                y = y + childHeight
              else
                childObj:Hide()
              end
            end
          elseif self.define.option[i].id == self.define.optionType.var then
            for j = 1, childCount do
              local childObj = self:GetChild("Child" .. j, optionObj)
              if j <= #varConfig and j ~= childCount then
                childObj:Show()
                self:GetChild("Add", childObj):Hide()
                self:GetChild("AddName", childObj):Hide()
                self:GetChild("Name", childObj):Show()
                local isCloudVar = varConfig[j].iscloud
                if isCloudVar then
                  self:GetChild("CloudTag", childObj):Show()
                else
                  self:GetChild("CloudTag", childObj):Hide()
                end
                self:GetChild("Name", childObj):SetText(varConfig[j].name)
                childObj:SetPoint("top", "DeveloperSelectListPlane", "top", 0, y)
                y = y + childHeight
              elseif j == childCount then
                childObj:Show()
                self:GetChild("Add", childObj):Show()
                self:GetChild("AddName", childObj):Show()
                self:GetChild("Name", childObj):Hide()
                self:GetChild("CloudTag", childObj):Hide()
                childObj:SetPoint("top", "DeveloperSelectListPlane", "top", 0, y)
                y = y + childHeight + offsetY
              end
            end
          end
        else
          optionDirObj:SetAngle(self.define.closeAngle)
          hideAllChildObj(optionObj, childCount)
        end
      else
        optionDirObj:Hide()
        hideAllChildObj(optionObj, childCount)
      end
    else
      optionObj:Hide()
    end
  end
  if y > self.define.planeBaseHeight then
    self:GetChild("Plane", self.list):SetSize(self.define.planeBaseWidth, y)
  else
    self:GetChild("Plane", self.list):SetSize(self.define.planeBaseWidth, self.define.planeBaseHeight)
  end
end

function DeveloperSelectView:UpdateFuncNewTagCount(enableState, newCount)
  if enableState[2] and tonumber(enableState[2]) ~= 0 then
    local optionObj = self:GetChild("Option2", self.list)
    local NewRedTag = self:GetChild("NewRedTag", optionObj)
    local NewNumberTag = self:GetChild("NewNumberTag", optionObj)
    if 0 < newCount then
      NewRedTag:Show()
      NewNumberTag:Show()
      NewNumberTag:SetText(newCount)
    else
      NewRedTag:Hide()
      NewNumberTag:Hide()
    end
  end
end

function DeveloperSelectView:UpdateTriggerName(useTrigger, config)
  local optionObj = self:GetChild("Option" .. self.define.optionType.trigger, self.list)
  local optionNameObj = self:GetChild("Name", optionObj)
  if tonumber(useTrigger) == 1 then
    optionNameObj:SetText(config.name)
  else
    optionNameObj:SetText(config.groupName)
  end
end

function DeveloperSelectView:UpdatePaster(name, color)
  local pasterDefineId = 10
  local optionObj = self:GetChild("Option" .. pasterDefineId, self.list)
  local optionNameObj = self:GetChild("PastetContentName", optionObj)
  optionNameObj:SetText(name)
  optionNameObj:SetTextColor(color)
end
