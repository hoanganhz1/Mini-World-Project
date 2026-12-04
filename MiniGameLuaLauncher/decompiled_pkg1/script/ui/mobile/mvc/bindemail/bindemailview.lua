local BindEmailView = Class("BindEmailView", ClassList.UIBaseView)

function BindEmailView:Create(param)
  return ClassList.BindEmailView.new(param)
end

function BindEmailView:Init(param)
  self.titlename = getglobal("BindEmailTitleFrameName")
  self.titlename:SetText(GetS(3425))
end

function BindEmailView:GetChild(childName, node)
end

function BindEmailView:GetParent()
end

function BindEmailView:UpdatePrize(config)
  print("IdentityNameAuthView:Refresh1", config)
  if config then
    print("IdentityNameAuthView:Refresh2", config)
    local gift = config.gift
    print("IdentityNameAuthView:Refresh3", gift)
    if gift and type(gift) == "table" then
      for i = 1, 3 do
        local itemDef = DefMgr:getItemDef(gift[i].id)
        local itemName = "BindEmailIdentityNameAuthPrizeIteme"
        print("IdentityNameAuthView:Refresh4", gift[i].id, itemDef)
        if itemDef then
          g_SetItemTexture(getglobal(itemName .. i .. "Icon"), gift[i].id)
          getglobal(itemName .. i .. "Num"):SetText(gift[i].num)
        end
      end
    end
  end
end
