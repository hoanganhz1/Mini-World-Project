local main_guard_rulesCtrl = Class("main_guard_rulesCtrl", ClassList.UIBaseCtrl)

function main_guard_rulesCtrl:Create(param)
  return ClassList.main_guard_rulesCtrl.new(param)
end

function main_guard_rulesCtrl:Init(param)
end

function main_guard_rulesCtrl:Start()
  self.view.widgets.titleTxt:setText(GetS(101309))
  local str = GetS(101310)
  str = string.gsub(str, "\\n", "\n")
  str = str .. self:GetRules()
  self.view.widgets.title_content:setText(str)
end

function main_guard_rulesCtrl:Refresh()
end

function main_guard_rulesCtrl:Reset()
end

function main_guard_rulesCtrl:FGUIHandleEvent(eventName)
end

function main_guard_rulesCtrl:Btn_closeClick(obj, context)
  GetInst("MiniUIManager"):CloseUI("main_guard_rulesAutoGen")
end

function main_guard_rulesCtrl:GetRules()
  local reward = GetInst("MainGuardManager").guardRewardList
  local len = #reward
  local str = ""
  if 0 < len then
    for index = 1, len do
      str = str .. "\n"
      local indexstr = tostring(index - 1)
      str = str .. indexstr .. GetS(101311)
      local len2 = #reward[index].bonus
      for itemIndex = 1, len2 do
        local bonus = reward[index].bonus
        local itemid = bonus[itemIndex].itemId
        local num = bonus[itemIndex].num
        local itemName = ItemDefCsv:get(itemid).Name
        str = str .. itemName .. "*" .. tostring(num)
        if itemIndex < len2 then
          str = str .. "+"
        end
      end
    end
  end
  return str
end
