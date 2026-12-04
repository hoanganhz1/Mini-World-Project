local RoleAttrFrameView = Class("RoleAttrFrameView", ClassList.UIBaseView)

function RoleAttrFrameView:Create(param)
  return ClassList.RoleAttrFrameView.new(param)
end

function RoleAttrFrameView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_MEDIUM)
  self.root:SetFrameLevel(500)
end

function RoleAttrFrameView:InitView()
end

function RoleAttrFrameView:update()
end

function RoleAttrFrameView:UpdateBtnSelectStatus(idx)
  local curSelect = idx
  for i = 1, self.define.BtnMaxNum do
    local btn = self.widgets["btn_labelBtn" .. i]
    if btn then
      btn = tolua.cast(btn, "miniui.GButton")
      local contrl = btn:getController("c1")
      if curSelect == i then
        contrl:setSelectedIndex(1)
      else
        contrl:setSelectedIndex(0)
      end
    end
  end
end

return RoleAttrFrameView
