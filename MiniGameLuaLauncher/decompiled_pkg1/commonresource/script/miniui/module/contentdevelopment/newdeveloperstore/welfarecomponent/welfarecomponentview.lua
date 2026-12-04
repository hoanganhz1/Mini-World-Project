local WelfareComponentView = Class("WelfareComponentView", ClassList.UIBaseView)

function WelfareComponentView:Create(param)
  return ClassList.WelfareComponentView.new(param)
end

function WelfareComponentView:Init(param)
  self.super:Init(param)
end

function WelfareComponentView:InitView()
  self.widgets.ctrl = self.root:getController("c1")
  self.widgets.n0:setVirtual()
end

function WelfareComponentView:SetParam(Param)
  if 0 < #Param then
    if #Param >= GetInst("NewDeveloperStoreInterface"):GetWelfareLimit() then
      self.widgets.addButton:setVisible(false)
    else
      self.widgets.addButton:setVisible(true)
    end
    self.widgets.ctrl:setSelectedIndex(0)
    self.widgets.n0:setNumItems(#Param)
  else
    self.widgets.ctrl:setSelectedIndex(1)
    self.widgets.addButton:setVisible(true)
  end
end

function WelfareComponentView:ItemRenderer(comp, idx, obj, Welfare)
  local item = tolua.cast(obj, "miniui.GComponent")
  local name, desc = GetInst("NewDeveloperStoreInterface"):GetItemNameAndDesc(Welfare.item_id)
  local label = item:getChild("n4")
  local labelctrl = label:getController("c1")
  local upbtn = item:getChild("n5")
  local upbtnctrl = upbtn:getController("c1")
  local nametext = item:getChild("name")
  local timetext = item:getChild("time")
  local icon = item:getChild("Icon")
  local num = item:getChild("num")
  GetInst("NewDeveloperStoreInterface"):LoadingSetItemIcon(icon, Welfare.item_id)
  name = GetInst("NewDeveloperStoreInterface"):DealShowItemNmae(name)
  nametext:setText(name)
  num:setText("X" .. Welfare.item_num)
  timetext:setText(GetS(23094, self:GetTimeText(Welfare.ctype)))
  if Welfare.open == 1 then
    labelctrl:setSelectedIndex(0)
    upbtnctrl:setSelectedIndex(0)
  else
    labelctrl:setSelectedIndex(1)
    upbtnctrl:setSelectedIndex(1)
  end
end

function WelfareComponentView:GetTimeText(ctype, costNum)
  local id = 0
  local CtypeTbl = GetInst("NewDeveloperStoreInterface"):GetWelfareCtypeTbl()
  if ctype < CtypeTbl.ct_evaluate_map then
    id = 23075 + ctype
  elseif ctype >= CtypeTbl.ct_evaluate_map and ctype <= CtypeTbl.ct_collect_map then
    id = 23159 + ctype - CtypeTbl.ct_evaluate_map
  elseif ctype >= CtypeTbl.ct_consume_money and ctype <= CtypeTbl.ct_consume_minidian then
    return GetS(23201)
  elseif ctype == CtypeTbl.ct_new_player_welfare then
    return GetS(71014)
  end
  return GetS(id)
end
