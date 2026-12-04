local dailyPageLuckySquareNodeView = Class("dailyPageLuckySquareNodeView", ClassList.activityMainPageNodeView)
local instance

function dailyPageLuckySquareNodeView:GetInst()
  if instance == nil then
    instance = ClassList.dailyPageLuckySquareNodeView.instance()
  end
  return instance
end

function dailyPageLuckySquareNodeView:OnInit()
  self:SetBackground("ui/mobile/texture0/bigtex/img_rukou_mh.png")
end

function dailyPageLuckySquareNodeView:OnDestroy()
end

function dailyPageLuckySquareNodeView:GetViewItem(root)
  self.super.GetViewItem(self, root)
  local widgets = {}
  widgets.btn_start = self.root:getChildByPath("btn_start")
  widgets.btn_continue = self.root:getChildByPath("btn_continue")
  widgets.btn_free = self.root:getChildByPath("btn_free")
  widgets.btn_help = self.root:getChildByPath("btn_help")
  widgets.text_energy = self.root:getChildByPath("text_energy")
  widgets.text_recover = self.root:getChildByPath("text_recover")
  widgets.text_date = self.root:getChildByPath("text_date")
  widgets.img_bg = self.root:getChildByPath("img_bg")
  widgets.ctrl_status = self.root:getController("status")
  self.widgets = widgets
end

function dailyPageLuckySquareNodeView:SetBackground(url)
  self.widgets.img_bg:setURL(url)
end

function dailyPageLuckySquareNodeView:SetEnergy(cur, max)
  self.widgets.text_energy:setText(cur .. "/" .. max)
end

function dailyPageLuckySquareNodeView:SetTaskStatus(idx)
  self.widgets.ctrl_status:setSelectedIndex(idx)
end

function dailyPageLuckySquareNodeView:DisplayFreeBtn(enable)
  self.widgets.btn_free:setVisible(enable)
end

function dailyPageLuckySquareNodeView:SetEnergyRecoverTime(text)
  self.widgets.text_recover:setText(text)
end

function dailyPageLuckySquareNodeView:SetActivityTime(text)
  self.widgets.text_date:setText(text)
end
