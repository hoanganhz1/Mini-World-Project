function CreateFrameByTemplate(type_name, name, template_name, parent_name)
  if type_name and name and template_name and parent_name then
    return UIFrameMgr:CreateFrameByTemplate(type_name, name, template_name, parent_name)
  else
    return nil
  end
end

function TestListTabBtnTemplate_OnClick()
  local id = this:GetClientID()
  print("OnClick: id = ", id)
  ShowGameTips("\231\130\185\229\135\187\228\186\134\230\140\137\233\146\174" .. id, 3)
end

function OpenTestFrame()
  print("OpenTestFrame:")
  getglobal("TestListFrame"):Show()
end

local m_ItemNumMax = 30

function TestListFrameCreateBtn_OnClick()
  repeat
    local typeName = "Button"
    local parentName = "TestListFrameBox"
    local firstName = parentName .. "Item"
    local templateName = "TestListFrameTemplate"
    local planeName = parentName .. "Plane"
    local offsetH = 100
    local y = 0
    local itemNum = m_ItemNumMax
    threadpool:work(function()
      for i = 1, itemNum do
        print("i = ", i)
        local itemName = firstName .. i
        local item = CreateFrameByTemplate(typeName, itemName, templateName, parentName)
        if item then
          item:SetPoint("topleft", planeName, "topleft", 0, y)
          item:Show()
          item:SetClientID(i)
          y = y + offsetH
          getglobal(itemName .. "Name"):SetText("\230\140\137\233\146\174" .. i)
        else
          print("error:")
        end
      end
      getglobal(planeName):SetHeight(y)
    end)
    print("OpenTestFrame:Over:")
    do break end -- pseudo-goto
    local time1 = UIFrameMgr:getSystemTick()
    UIFrameMgr:CreateFrameList(typeName, firstName, templateName, parentName, itemNum)
    local time2 = UIFrameMgr:getSystemTick()
    for i = 1, itemNum do
      local itemName = firstName .. i
      local item = getglobal(itemName)
      if item then
        item:SetPoint("top", planeName, "top", 0, y)
        item:Show()
        item:SetClientID(i)
        getglobal(itemName .. "Txt"):SetText("\230\140\137\233\146\174" .. i)
        y = y + offsetH
      end
    end
    getglobal(planeName):SetHeight(y)
    local time3 = UIFrameMgr:getSystemTick()
    print("offset12=", time2 - time1)
    print("offset23=", time3 - time2)
    print("offset13=", time3 - time1)
  until true
end

function TestListFrameDeleteBtn_OnClick()
  local parentName = "TestListFrameBox"
  local firstName = parentName .. "Item"
  local itemNum = m_ItemNumMax
  for i = 1, itemNum do
    local itemName = firstName .. i
    UIFrameMgr:DeleteFrameByName(itemName)
  end
end

function TestListFrame_OnShow()
  print("TestListFrame_OnShow:")
end

function TestListFrame_OnHide()
end

function TestListFrameClose_OnClick()
  this:GetParentFrame():Hide()
end
