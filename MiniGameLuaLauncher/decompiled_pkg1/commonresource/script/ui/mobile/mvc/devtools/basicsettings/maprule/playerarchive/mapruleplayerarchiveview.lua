local MapRulePlayerArchiveView = Class("MapRulePlayerArchiveView", ClassList.UIBaseView)

function MapRulePlayerArchiveView:Create(param)
  return ClassList.MapRulePlayerArchiveView.new(param)
end

function MapRulePlayerArchiveView:Init()
  self.sliding = self:GetChild("Plane")
end

function MapRulePlayerArchiveView:InitFrameByTemplate()
  self:GetChild("BodyTitleName"):SetText(GetS(34602))
  
  local function creatTitle(index)
    local titleTemplate = "MapRulePlayerArchiveTitleTemplate"
    local titleParent = self.sliding:GetName()
    local title = UIFrameMgr:CreateFrameByTemplate("Frame", titleParent .. "Title" .. index, titleTemplate, titleParent)
    self:GetChild("TypeName", title):SetText(self.define.archiveType[index].typeName)
    return title
  end
  
  local function creatCheckGrid(index, name)
    local checkBtnTemplate = "MapRulePlayerArchiveChooseBtnTemplate"
    local checkBtnParent = self.sliding:GetName()
    local checkBtn = UIFrameMgr:CreateFrameByTemplate("Button", checkBtnParent .. "CheckBtn" .. index, checkBtnTemplate, checkBtnParent)
    self:GetChild("Name", checkBtn):SetText(name)
    return checkBtn
  end
  
  local offsetY = 22
  local index = 0
  for i = 1, #self.define.archiveType do
    local titleUI = creatTitle(i)
    titleUI:SetPoint("top", self.sliding:GetName(), "top", 0, offsetY)
    local checkBtnUI
    local parentObj = titleUI
    for j, value in ipairs(self.define.archiveType[i].optionNames) do
      index = index + 1
      checkBtnUI = creatCheckGrid(index, value)
      checkBtnUI:SetClientID(index)
      if math.mod(j, 2) == 1 then
        local name = parentObj:GetName()
        checkBtnUI:SetPoint("topleft", parentObj:GetName(), "bottomleft", 0, 30)
        parentObj = checkBtnUI
        offsetY = offsetY + checkBtnUI:GetHeight() + 30
      else
        checkBtnUI:SetPoint("left", parentObj:GetName(), "right", 90, 0)
      end
    end
    offsetY = offsetY + 52
  end
end

function MapRulePlayerArchiveView:UpdateSwitchBtnItem(id, state)
  local checkBtn = self:GetChild("CheckBtn" .. id, self.sliding)
  local check = self:GetChild("SwitchBtnCheck", checkBtn)
  if state then
    check:Show()
  else
    check:Hide()
  end
end
