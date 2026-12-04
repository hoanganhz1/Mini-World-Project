local dailyPageCDKeyNodeView = Class("dailyPageCDKeyNodeView", ClassList.activityMainPageNodeView)
local instance

function dailyPageCDKeyNodeView:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageCDKeyNodeView.instance()
  end
  return instance
end

function dailyPageCDKeyNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.editCode = self.root:getChild("edit_code")
  widgets.btnActivate = self.root:getChild("btn_activate")
  widgets.btnShop = self.root:getChild("btn_shop")
  widgets.btnBox = self.root:getChild("btn_box")
  self.widgets = widgets
end
