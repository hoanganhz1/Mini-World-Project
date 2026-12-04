local EnterlogView = Class("EnterlogView", ClassList.UIBaseView)

function EnterlogView:Create(param)
  return ClassList.EnterlogView.new(param)
end

function EnterlogView:Init()
  self.EnterlogMaxFrame = getglobal("EnterlogMaxFrame")
  self.EnterlogFrameShowLog = getglobal("EnterlogShowLog")
  self.EnterlogMaxFrameContentNameEdit = getglobal("EnterlogMaxFrameContentNameEdit")
end

function EnterlogView:setlogplanemax()
  self.EnterlogMaxFrame:Show()
end

function EnterlogView:clearlogplane(num)
  for i = 1, num do
    local cell = self:GetChild("item" .. i, self.EnterlogFrameShowLog)
    local cell_checked = self:GetChild("item" .. i .. "Checked", self.EnterlogFrameShowLog)
    if cell then
      cell:Hide()
      cell_checked:Hide()
    end
  end
end

function EnterlogView:OnEnterPressed()
  self:EnterlogMaxModifyBtn_OnClick()
end

function EnterlogView:EnterlogMaxCancelBtn_OnClick()
  self.EnterlogMaxFrameContentNameEdit:Clear()
end
