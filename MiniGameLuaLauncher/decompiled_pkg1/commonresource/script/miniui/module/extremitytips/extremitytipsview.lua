local extremityTipsView = Class("extremityTipsView", ClassList.UIBaseView)

function extremityTipsView:Create(param)
  return ClassList.extremityTipsView.new(param)
end

function extremityTipsView:Init(param)
  self.super:Init(param)
  self.root:SetFrameStrata(FS_BACKGROUND)
  self.root:SetFrameLevel(1)
end

function extremityTipsView:InitView()
  local lbl_title = self.root:getChild("lbl_title")
  local lbl_desc = self.root:getChild("lbl_desc")
  local ld_fightIcon = self.root:getChild("ld_fightIcon")
  if CurWorld:getCurMapID() == 2 then
    lbl_title:setText(GetS(20206))
    lbl_desc:setText(GenerateUBBStr(GetS(20207)))
    ld_fightIcon:setIcon("ui://c_ingame/old_operateframe0/xtc_icon06")
  else
    lbl_title:setText(GetS(3180))
    lbl_desc:setText(GenerateUBBStr(GetS(3182)))
    ld_fightIcon:setIcon("ui://c_ingame/old_operateframe0/xtc_icon01")
  end
end

return extremityTipsView
