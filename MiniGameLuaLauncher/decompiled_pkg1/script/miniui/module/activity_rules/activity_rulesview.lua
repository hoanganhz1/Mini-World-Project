local activity_rulesView = Class("activity_rulesView", ClassList.UIBaseView)

function activity_rulesView:Create(param)
  return ClassList.activity_rulesView.new(param)
end

function activity_rulesView:Init(param)
  self.super:Init(param)
end

function activity_rulesView:InitView()
  self.bg = self.root:getChild("boaed_pop_ups")
  self.bg:setURL("ui/mobile/texture0/bigtex/boaed_pop_ups.png")
  self.text27 = self.root:getChild("n27")
  local rule_content = self.root:getChild("rule_content")
  self.rule2_txt = rule_content:getChild("rule2_txt")
  self.rule1_txt = rule_content:getChild("rule1_txt")
  self.rule3_txt = rule_content:getChild("rule3_txt")
  local str = GetS(1000921)
  str = string.gsub(str, "\\n", "\n")
  self.rule2_txt:setText(string.format(str, GetInst("activity_home_patDataMgr"):GetMaxNum()))
  self.text27:setText(GetS(1000923))
  self.rule1_txt:setText(GetS(1000924))
  self.rule3_txt:setText(GetS(1000925))
end
