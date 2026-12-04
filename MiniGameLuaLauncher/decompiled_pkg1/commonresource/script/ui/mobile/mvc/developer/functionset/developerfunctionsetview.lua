local DeveloperFunctionSetView = Class("DeveloperFunctionSetView", ClassList.UIBaseView)

function DeveloperFunctionSetView:Create(param)
  return ClassList.DeveloperFunctionSetView.new(param)
end

function DeveloperFunctionSetView:Init()
  self.bg = getglobal("DeveloperFunctionSetBg")
  self.btnList = {}
  for i = 1, self.define.btnMaxCount do
    local btn = getglobal("DeveloperFunctionSetOption" .. i)
    table.insert(self.btnList, btn)
  end
end

function DeveloperFunctionSetView:InitBtnPos(param, btnDefine)
  local btnPosY = self.define.btnStartY
  local count = 0
  local notshow = false
  for i = 1, #self.btnList do
    local btn = self.btnList[i]
    notshow = false
    if btnDefine[i] and btnDefine[i].fucName == "Insert" and param.localtrgger and param.localtrgger == true then
      notshow = true
    end
    if param.ScriptEdit == true and i == 3 then
      notshow = true
    end
    if not notshow and btnDefine[i] and btnDefine[i].isShow then
      count = count + 1
      btn:Show()
      if count % 2 == 0 then
        self:GetChild("Checked", btn):Show()
      else
        self:GetChild("Checked", btn):Hide()
      end
      self:GetChild("Name", btn):SetText(btnDefine[i].name)
      btn:SetPoint("top", self.bg:GetName(), "top", 0, btnPosY)
      btnPosY = btnPosY + self.define.btnSpacingY
    else
      btn:Hide()
    end
  end
end
