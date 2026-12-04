local AdvertiseShowComponentView = Class("AdvertiseShowComponentView", ClassList.UIBaseView)

function AdvertiseShowComponentView:Create(param)
  return ClassList.AdvertiseShowComponentView.new(param)
end

function AdvertiseShowComponentView:Init(param)
  self.super:Init(param)
end

function AdvertiseShowComponentView:InitView()
end

function AdvertiseShowComponentView:ItemReander(obj, data, minipoint)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("icon")
  local nametext = item:getChild("n6")
  local numtext = item:getChild("n7")
  local ctrl = item:getController("c1")
  local itemnum = item:getChild("num")
  local button = item:getChild("n8")
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(icon, data.item_id)
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(data.item_id)
  name = GetInst("NewDeveloperStoreInterface"):DealShowItemNmae(name)
  nametext:setText(name)
  local strnum = GetS(23091, data.cost_num)
  local realnim = 0
  if minipoint then
    realnim = minipoint
  end
  numtext:setText(strnum)
  itemnum:setText("X" .. data.item_num)
  if realnim >= data.cost_num then
    ctrl:setSelectedIndex(0)
    button:setGrayed(data.hadbuy)
  else
    button:setGrayed(true)
    ctrl:setSelectedIndex(1)
  end
end

function AdvertiseShowComponentView:AwardListItemRenderer(comp, idx, obj, data)
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon = item:getChild("icon")
  local text1 = item:getChild("n14")
  local text2 = item:getChild("n15")
  local controller = item:getController("c1")
  if data.state == 2 then
    controller:setSelectedIndex(0)
  elseif data.state == 1 then
    controller:setSelectedIndex(1)
  else
    controller:setSelectedIndex(2)
  end
  MiniuiSetItemIcon(data.cfg.awardid, icon)
  local needNum = data.cfg.needNum
  local str
  if data.opentype == data.define.MINI_POINT then
    str = GetS(70578, needNum)
  elseif data.opentype == data.define.WATCH_AD then
    str = GetS(70579, needNum)
  end
  text1:setText(str)
  text2:setText(str)
end

function AdvertiseShowComponentView:SetAwardListProgressBar(data)
  local min = self.widgets.progressbar:getMin()
  local max = self.widgets.progressbar:getMax()
  local progress = min
  for k, v in ipairs(data.award) do
    progress = progress + (0 < v and max / 5 or 0)
  end
  if min < progress and max > progress then
    progress = progress - 5
  end
  self.widgets.progressbar:setValue(progress)
end

function AdvertiseShowComponentView:ShowAwardList(show)
  self.widgets.awardList:setVisible(show)
  self.widgets.progressbar:setVisible(show)
  self.widgets.freshTime:setVisible(show)
  self.widgets.btn_help:setVisible(show)
end
