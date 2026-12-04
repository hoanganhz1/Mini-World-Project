local Party_mainView = Class("Party_mainView", ClassList.UIBaseView)

function Party_mainView:Create(param)
  return ClassList.Party_mainView.new(param)
end

function Party_mainView:Init(param)
  self.super:Init(param)
end

function Party_mainView:InitView()
  self.root:getChildByPath("loader_img_Member_group_bg11"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg11.png")
  self.root:getChildByPath("loader_img_Member_group_title03"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_title03.png")
  self.root:getChildByPath("title_time"):setText(GetS(171204) .. "\n" .. GetS(171215))
end

return Party_mainView
