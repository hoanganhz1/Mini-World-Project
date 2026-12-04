local MapShieldView = Class("MapShieldView", ClassList.UIBaseView)

function MapShieldView:Create(param)
  return ClassList.MapShieldView.new(param)
end

function MapShieldView:Init()
  self.root:SetFrameStrata(FS_HIGH)
  self.root:SetFrameLevel(500)
end

function MapShieldView:InitView(param)
  self.widgets.authorBtn:getChild("n1"):setText(GetS(55044) .. " " .. param.author)
  self.widgets.similarBtn:getChild("n1"):setText(GetS(55045))
  self.widgets.notInterestBtn:getChild("n1"):setText(GetS(55046))
end
