local dailyPageMiniBeansNodeView = Class("dailyPageMiniBeansNodeView", ClassList.activityMainPageNodeView)
local instance

function dailyPageMiniBeansNodeView:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageMiniBeansNodeView.instance()
  end
  return instance
end

function dailyPageMiniBeansNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.Pic = self.root:getChild("Pic")
  widgets.Name = self.root:getChild("Name")
  widgets.BarIcon = self.root:getChild("BarIcon")
  widgets.BarTag1 = self.root:getChild("BarTag1")
  widgets.BarTag2 = self.root:getChild("BarTag2")
  widgets.BarTag3 = self.root:getChild("BarTag3")
  widgets.BarTag4 = self.root:getChild("BarTag4")
  widgets.BarTips1 = self.root:getChild("BarTips1")
  widgets.BarTips2 = self.root:getChild("BarTips2")
  widgets.BarTips3 = self.root:getChild("BarTips3")
  widgets.BarTips4 = self.root:getChild("BarTips4")
  widgets.TimeDesc = self.root:getChild("TimeDesc")
  widgets.HelpBtn = self.root:getChild("HelpBtn")
  widgets.GetBtn = self.root:getChild("GetBtn")
  widgets.GetBtNum = self.root:getChild("GetBtNum")
  widgets.GetBtDesc = self.root:getChild("GetBtDesc")
  widgets.BtnShare = self.root:getChild("BtnShare")
  widgets.BtnAd = self.root:getChild("BtnAd")
  widgets.BtnBox1 = self.root:getChild("BtnBox1")
  widgets.BtnBox2 = self.root:getChild("BtnBox2")
  widgets.BtnBox3 = self.root:getChild("BtnBox3")
  widgets.BtnBox4 = self.root:getChild("BtnBox4")
  widgets.BtnBox4TagLabel = self.root:getChildByPath("BtnBox4.taglabel")
  widgets.FirstShareTips = self.root:getChild("FirstShareTips")
  widgets.FirstShareTipNum = self.root:getChildInGroup(widgets.FirstShareTips, "Num")
  widgets.FirstShareTipIcon = self.root:getChildInGroup(widgets.FirstShareTips, "Icon")
  widgets.FirstShareTipDesc = self.root:getChildInGroup(widgets.FirstShareTips, "Desc")
  self.widgets = widgets
end
