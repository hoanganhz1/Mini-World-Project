local activity_revisitView = Class("activity_revisitView", ClassList.UIBaseView)

function activity_revisitView:Create(param)
  return ClassList.activity_revisitView.new(param)
end

function activity_revisitView:Init(param)
  self.super:Init(param)
end

function activity_revisitView:InitView()
  self.widgets.bg = self.root:getChild("boaed_pop_ups")
  self.widgets.bg:setURL("ui/mobile/texture0/bigtex/boaed_pop_ups.png")
  self.widgets.icon = self.root:getChild("n25")
  self.widgets.icon:setURL("items/minibean.png")
  self:refreshView()
end

function activity_revisitView:refreshView()
  self.contentTxt = self.root:getChild("n18")
  self.n69Txt = self.root:getChild("n69")
  local sign_cost_bean = activity_home_patDataMgr:GetSignCost()
  local reVisitDay = GetInst("MiniUIManager"):GetCtrl("activity_revisit").reVisitDay or 1
  local costBean = sign_cost_bean[reVisitDay] and sign_cost_bean[reVisitDay] or 10
  local hasBean = AccountManager:getAccountData():getMiniBean()
  local cardNum = GetInst("activity_home_patDataMgr"):GetCardNum()
  self.widgets.n30:setVisible(costBean <= hasBean and 1 <= cardNum)
  self.widgets.n31:setVisible(costBean > hasBean or cardNum < 1)
  self.contentTxt:setText(string.format(GetS(1000920), costBean))
  self.n69Txt:setText(GetS(1000926))
end
