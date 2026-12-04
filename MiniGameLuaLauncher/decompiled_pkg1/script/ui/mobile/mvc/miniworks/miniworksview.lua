local MiniWorksView = Class("MiniWorksView", ClassList.UIBaseView)

function MiniWorksView:Create(param)
  return ClassList.MiniWorksView.new(param)
end

function MiniWorksView:Init()
  self.titleText = getglobal("MiniWorksTitleName")
  self.leftPanel = getglobal("MiniWorksLeftPanel")
  self.topNetwork = getglobal("MiniWorksTopNetwork")
  self.tabbg = getglobal("MiniWorksTabBkg")
end

function MiniWorksView:SetTitleText(title)
  self.titleText:SetText(title)
end

function MiniWorksView:SetNetWorkStatus()
  local icon = self:GetChild("StateIcon", self.topNetwork)
  local txt = self:GetChild("StateText", self.topNetwork)
  if mapservice.net_flow and next(mapservice.net_flow) ~= nil then
    if mapservice.net_flow.color == 0 then
      icon:SetTexUV("icon_wificircle_green")
      txt:SetText(GetS(4903, "#c288c00", GetS(4904), mapservice.net_flow.cc))
    elseif mapservice.net_flow.color == 1 then
      icon:SetTexUV("icon_wificircle_orange")
      txt:SetText(GetS(4903, "#cfa9628", GetS(4905), mapservice.net_flow.cc))
    elseif mapservice.net_flow.color == 2 then
      icon:SetTexUV("icon_wificircle_red")
      txt:SetText(GetS(4903, "#cc82814", GetS(4906), mapservice.net_flow.cc))
    else
      icon:SetTexUV("icon_wificircle_red")
      txt:SetText(GetS(7323))
    end
  else
    icon:SetTexUV("icon_wificircle_red")
    txt:SetText(GetS(7323))
  end
  icon:Show()
  txt:Show()
end

function MiniWorksView:InitLeftPanel()
  TemplateTabBtn_Init("MiniWorksLeftPanelBtn", self.define.tabs, "MiniWorksLeftPanel", "topleft", 5)
end

function MiniWorksView:UpdateTab(curTabType)
  local btn, name, normal, checked, icon
  for i = 1, #self.define.tabs do
    btn = self:GetChild("Btn" .. i, self.leftPanel)
    name = self:GetChild("Name", btn)
    normal = self:GetChild("Normal", btn)
    checked = self:GetChild("Checked", btn)
    icon = self:GetChild("Icon", btn)
    icon:SetTextureHuiresXml("ui/mobile/texture2/miniwork.xml")
    icon:SetTexUV(self.define.tabs[i].icon)
    if i == curTabType then
      normal:Hide()
      checked:Show()
      name:SetTextColor(self.define.tabs[i].cColor[1], self.define.tabs[i].cColor[2], self.define.tabs[i].cColor[3])
    else
      normal:Show()
      checked:Hide()
      name:SetTextColor(self.define.tabs[i].nColor[1], self.define.tabs[i].nColor[2], self.define.tabs[i].nColor[3])
    end
  end
end

function MiniWorksView:ShowLastView(isShow, entryType)
  if isShow then
    ShowMiniLobby()
  else
    HideMiniLobby()
  end
end

function MiniWorksView:ShowLeftPanel(bshow)
  if bshow then
    self.tabbg:Show()
    self.leftPanel:Show()
  else
    self.tabbg:Hide()
    self.leftPanel:Hide()
  end
end
