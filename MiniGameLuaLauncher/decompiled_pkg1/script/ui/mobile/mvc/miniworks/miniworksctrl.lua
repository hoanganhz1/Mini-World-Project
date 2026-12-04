local MiniWorksCtrl = Class("MiniWorksCtrl", ClassList.UIBaseCtrl)

function MiniWorksCtrl:Create(param)
  return ClassList.MiniWorksCtrl.new(param)
end

function MiniWorksCtrl:Init(param)
  self.define.title = GetS(3815)
  self.define.tabType = {
    none = 0,
    main = 1,
    map = 2,
    material = 3,
    theme = 4,
    collect = 5,
    search = 6,
    mine = 7,
    other = 8,
    template = 9
  }
  self.define.tabs = {
    {
      index = 1,
      tag = "MiniWorksMain",
      bHide = false,
      nameID = 3859,
      icon = "icon_home_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 2,
      tag = "MiniWorksMap",
      bHide = false,
      nameID = 6030,
      icon = "icon_map_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 3,
      tag = "",
      bHide = false,
      nameID = 4777,
      icon = "icon_material_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 4,
      tag = "",
      bHide = false,
      nameID = 3871,
      icon = "icon_subject_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 5,
      tag = "",
      bHide = false,
      nameID = 3872,
      icon = "icon_like_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 6,
      tag = "",
      bHide = false,
      nameID = 3818,
      icon = "icon_search_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 7,
      tag = "",
      bHide = false,
      nameID = 6031,
      icon = "icon_mine_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 8,
      tag = "",
      bHide = true,
      nameID = 3870,
      icon = "icon_home_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    },
    {
      index = 9,
      tag = "MiniWorksTemplate",
      bHide = true,
      nameID = 25217,
      icon = "icon_mould_tab",
      nColor = {
        158,
        225,
        231
      },
      cColor = {
        255,
        153,
        63
      }
    }
  }
end

function MiniWorksCtrl:Start()
  self.view:SetTitleText(self.define.title)
  UITemplateBaseFuncMgr:registerFunc("MiniWorksCloseBtn", function()
    self:CloseBtnClicked()
  end)
  self.view:InitLeftPanel()
  self.view:SetNetWorkStatus()
end

function MiniWorksCtrl:Refresh()
  local incomingParam = self.model:GetIncomingParam()
  local tabType = self.model:GetCurTabType()
  if incomingParam and incomingParam.tabType then
    tabType = incomingParam.tabType
  else
    tabType = self.define.tabType.main
  end
  self:ChangeTab(tabType)
  self.view:ShowLastView(false, incomingParam.entryType)
end

function MiniWorksCtrl:Reset()
end

function MiniWorksCtrl:Update()
end

function MiniWorksCtrl:CloseBtnClicked()
  if self.model:GetDetailPanel() then
    GetInst("UIManager"):GetCtrl("MiniWorksMain"):ShowCommendDetailPanel(false)
    return
  end
  local tabOpenList = self.model:GetTabOpenList()
  for k, v in pairs(tabOpenList) do
    local tabTag = self.define.tabs[k].tag
    GetInst("UIManager"):Hide(tabTag)
    local tabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
    if tabCtrl and tabCtrl.Hide then
      tabCtrl:Hide()
    end
  end
  GetInst("UIManager"):Close(self.define.uiName)
  local incomingParam = self.model:GetIncomingParam()
  self.view:ShowLastView(true, incomingParam.entryType)
end

function MiniWorksCtrl:ChangeTab(tabType)
  local tabOpenList = self.model:GetTabOpenList()
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabType].tag
    GetInst("UIManager"):Hide(curTabTag)
    local curTabCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
    if curTabCtrl and curTabCtrl.Hide then
      curTabCtrl:Hide()
    end
  end
  self.model:SetCurTabType(tabType)
  self.view:UpdateTab(tabType)
  if tabType ~= self.define.tabType.none then
    local tabTag = self.define.tabs[tabType].tag
    if tabTag == "" then
      return
    end
    if not tabOpenList[tabType] then
      GetInst("UIManager"):Open(tabTag, {miniworksCtrl = self})
      self.model:AddTabToOpenList(tabType)
    else
      GetInst("UIManager"):Show(tabTag)
      local curTabCtrl = GetInst("UIManager"):GetCtrl(tabTag)
      if curTabCtrl and curTabCtrl.Show then
        curTabCtrl:Show()
      end
    end
  end
end

function MiniWorksCtrl:TabBtnClicked()
  local tabType = this:GetClientID()
  local curTabType = self.model:GetCurTabType()
  if tabType ~= curTabType then
    self:ChangeTab(tabType)
  end
end

function MiniWorksCtrl:RefreshCurView(viewRefresher, param)
  local curTabType = self.model:GetCurTabType()
  if curTabType ~= self.define.tabType.none then
    local curTabTag = self.define.tabs[curTabType].tag
    local curCtrl = GetInst("UIManager"):GetCtrl(curTabTag)
  end
end

function MiniWorksCtrl:ShowMainFrame(bshow)
  if bshow then
    self:ChangeTab(self.define.tabType.main)
  else
    self:ChangeTab(0)
  end
  self.view:ShowLeftPanel(bshow)
  self.model:SetDetailPanel(not bshow)
end
