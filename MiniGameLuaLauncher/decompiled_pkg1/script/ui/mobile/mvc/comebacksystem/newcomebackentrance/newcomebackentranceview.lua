local NewComeBackEntranceView = Class("NewComeBackEntranceView", ClassList.UIBaseView)

function NewComeBackEntranceView:Create(param)
  print("NewComeBackEntranceView | Create")
  return ClassList.NewComeBackEntranceView.new(param)
end

function NewComeBackEntranceView:Init(param)
  self.title1 = getglobal("NewComeBackEntranceTitleFrameTitle1")
  self.title1:SetText(GetS(35854))
  self.title2 = getglobal("NewComeBackEntranceTitleFrameTitle2")
  self.titleIcon = getglobal("NewComeBackEntranceTitleFrameIcon")
  self.tabBtns = {}
  for i = 1, 3 do
    local btn = getglobal("NewComeBackEntranceTypeBtn" .. i)
    local name = getglobal("NewComeBackEntranceTypeBtn" .. i .. "Name")
    local redTag = getglobal("NewComeBackEntranceTypeBtn" .. i .. "RedTag")
    redTag:Hide()
    table.insert(self.tabBtns, {
      btn = btn,
      name = name,
      redTag = redTag
    })
  end
  self.tabInfo = {
    {
      uiName = "NewComeBackEntranceTypeBtn1",
      nameID = 35854
    },
    {
      uiName = "NewComeBackEntranceTypeBtn2",
      nameID = 35855
    },
    {
      uiName = "NewComeBackEntranceTypeBtn3",
      nameID = 35856
    }
  }
  self:UpdatePanelUI(1)
end

function NewComeBackEntranceView:Refresh()
  self:UpdatePanelUI(1)
end

function NewComeBackEntranceView:UpdatePanelUI(index)
  TemplateTabBtn2_SetState(self.tabInfo, index)
  for i = 1, #self.tabBtns do
    local btns = self.tabBtns[i]
    if i == index then
      btns.btn:Disable(false)
    else
      btns.btn:Enable(false)
    end
  end
  if index == 1 then
    self.title1:Show()
    self.title1:SetText(GetS(35854))
    self.title2:Hide()
    self.titleIcon:Hide()
  end
  if index == 2 then
    self.title1:Hide()
    self.title2:Show()
    self.title2:SetText(GetS(35855))
    self.titleIcon:Show()
  end
  if index == 3 then
    self.title1:Hide()
    self.title2:Show()
    self.title2:SetText(GetS(35856))
    self.titleIcon:Show()
  end
end

function NewComeBackEntranceView:SetComeBackTime(str)
end
