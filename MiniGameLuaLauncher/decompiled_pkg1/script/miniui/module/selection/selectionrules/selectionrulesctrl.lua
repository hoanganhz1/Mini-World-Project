local selectionRulesCtrl = Class("selectionRulesCtrl", ClassList.UIBaseCtrl)

function selectionRulesCtrl:Create(param)
  return ClassList.selectionRulesCtrl.new(param)
end

function selectionRulesCtrl:Init(param)
end

function selectionRulesCtrl:Start()
end

function selectionRulesCtrl:Refresh()
  self.view.widgets.txtTitle:setText(GetS(1001422))
  local arrRules = string.split(GetS(1001431), "\n")
  if GetInst("developerDataMgr"):GetActivityType() == "contest_map" then
    arrRules = string.split(GetS(1001431), "\n")
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_video" then
    arrRules = string.split(GetS(1001433), "\n")
  elseif GetInst("developerDataMgr"):GetActivityType() == "contest_social" then
    arrRules = string.split(GetS(1001434), "\n")
  end
  self.model:SetRules(arrRules)
  local len = #self.model:GetRules()
  if len == 6 then
    self.view.widgets.imgRule7:setVisible(false)
    self.view.widgets.txtRule7:setVisible(false)
  end
  for i = 1, len do
    local rule = self.model:GetRules()[i]
    rule = string.gsub(rule, "\\n", " ")
    if i == 1 then
      self.view.widgets.txtRule1:setText(rule)
    elseif i == 2 then
      self.view.widgets.txtRule2:setText(rule)
    elseif i == 3 then
      self.view.widgets.txtRule3:setText(rule)
    elseif i == 4 then
      self.view.widgets.txtRule4:setText(rule)
    elseif i == 5 then
      self.view.widgets.txtRule5:setText(rule)
    elseif i == 6 then
      self.view.widgets.txtRule6:setText(rule)
    elseif i == 7 then
      self.view.widgets.txtRule7:setText(rule)
    end
  end
end

function selectionRulesCtrl:Reset()
end

function selectionRulesCtrl:FGUIHandleEvent(eventName)
end

function selectionRulesCtrl:BtnCloseClick()
  GetInst("MiniUIManager"):CloseUI("selectionRulesAutoGen")
end
