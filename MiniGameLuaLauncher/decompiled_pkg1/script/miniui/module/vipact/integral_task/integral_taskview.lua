local Integral_taskView = Class("Integral_taskView", ClassList.UIBaseView)

function Integral_taskView:Create(param)
  return ClassList.Integral_taskView.new(param)
end

function Integral_taskView:Init(param)
  self.super:Init(param)
end

function Integral_taskView:InitView()
  self.root:getChildByPath("loader_img_Member_group_bg10"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg10.png")
  self.root:getChildByPath("loader_img_Member_group_bg05"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg05.png")
  self.root:getChildByPath("loader_img_Member_group_bg06"):setIcon("ui/mobile/texture0/bigtex/img_Member_group_bg06.png")
  self.root:getChildByPath("title_info01"):setText(GetS(171204) .. "\n" .. GetS(171205))
  local _trans = self.root:getTransition("diaodeng")
  GetInst("MiniUIComponents"):run(_trans, "Transition.play", nil, -1, 0)
end

function Integral_taskView:UpdateItem(item, title_num, data)
  local icon = item:getChild("icon")
  MiniuiSetItemIcon(data.itemId, icon)
  if title_num then
    if data.num > 0 then
      title_num:setText("X" .. data.num)
    else
      title_num:setVisible(false)
    end
  end
  if data.bGray ~= nil then
    item:setGrayed(data.bGray == true)
  end
  if data.bGet ~= nil then
    item:getChild("img_get"):setVisible(data.bGet == true)
  end
end

function Integral_taskView:UpdateTask(idx, cur, max)
  self.root:getChildByPath("title_progress_0" .. idx):setText(cur .. "/" .. max)
end

function Integral_taskView:RefreshUpgradeView()
  self.root:getChildByPath("title_info54"):setText(GetInst("VipActDataManager"):GetPointUpgradePrice() .. GetS(74))
end

function Integral_taskView:RefreshProgress()
  local info = GetInst("VipActDataManager"):GetInfo()
  local data = GetInst("VipActDataManager"):GetPointAwardItem()
  local normalItemTable = data[1]
  for i, v in ipairs(normalItemTable) do
    local progress = info.task_score
    local progress_label = self.root:getChildByPath("progress_0" .. i)
    progress_label:setVisible(progress >= v.score)
    local title_num = self.root:getChildByPath("title_num_0" .. i)
    if progress >= v.score then
      title_num:setColor({
        r = 238,
        g = 188,
        b = 255
      })
    else
      title_num:setColor({
        r = 121,
        g = 78,
        b = 34
      })
    end
  end
  self.root:getChildByPath("title_allnum"):setText(info.task_score .. "/100")
end

return Integral_taskView
