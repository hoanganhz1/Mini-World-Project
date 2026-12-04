local CreationCenterMainCtrl = Class("CreationCenterMainCtrl", ClassList.UIBaseCtrl)

function CreationCenterMainCtrl:Create(param)
  return ClassList.CreationCenterMainCtrl.new(param)
end

function CreationCenterMainCtrl:Init(param)
  self.super:Init(param)
end

function CreationCenterMainCtrl:Start()
  GetInst("CreationCenterInterface"):SetMainUIIsClose(false)
  self.super:Start()
  self.model:InitData()
  self.view:InitView()
  self.view.widgets.tablist:setNumItems(#self.model:GetLeftTabData())
  local tabIndex
  local idx = GetInst("CreationCenterInterface"):GetCurLeftTabIndex()
  if not idx then
    if GetInst("CreationCenterDataMgr"):IsSetManage() then
      self:SetSelctTab(TabIndexEnum.CREATIVE_MANAGE)
      tabIndex = TabIndexEnum.CREATIVE_MANAGE
    else
      self:SetSelctTab(TabIndexEnum.CREATIVE_SERVICES)
      tabIndex = TabIndexEnum.CREATIVE_SERVICES
    end
  else
    self:SetSelctTab(idx)
  end
  if isEnableCollege() then
    self.view.widgets.collegeBtn:setVisible(true)
  else
    self.view.widgets.collegeBtn:setVisible(false)
  end
  if isEnableCommunity() and isCheckPlatform() then
    self.view.widgets.communityBtn:setVisible(true)
    standReportEvent("5", "MINI_CREATIONCENTER_COMMUNITY_1", "-", "view")
  else
    self.view.widgets.communityBtn:setVisible(false)
  end
  self:CheckGuide(tabIndex)
end

function CreationCenterMainCtrl:TablistItemRenderer(comp, idx, obj)
  local data = self.model:GetTabInfoByInx(idx + 1)
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  if data then
    local ntext = itemObj:getChild("ntext")
    local htext = itemObj:getChild("htext")
    ntext:setText(data.name)
    htext:setText(data.name)
    local ico = itemObj:getChild("ico")
    local selectico = itemObj:getChild("selectico")
    local iconData = GetInst("CreationCenterDataMgr"):GetTabIconById(data.iconId)
    if iconData then
      if iconData[1] then
        ico:setURL(iconData[1])
      end
      if iconData[2] then
        selectico:setURL(iconData[2])
      end
    end
  end
end

function CreationCenterMainCtrl:TablistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  local tabInfo = self.model:GetTabInfoByInx(index)
  GetInst("UIManager"):Close("MaterialLibMine")
  self:SetSelctTab(index)
end

function CreationCenterMainCtrl:SetSelctTab(index)
  local cInterface = GetInst("CreationCenterInterface")
  if cInterface then
    cInterface:SetCurLeftTabIndex(index)
  end
  self.view.widgets.shopController:setSelectedIndex(0)
  if self.curSelItem then
    self.curSelItem:setSelected(false)
  end
  local item = self.view.widgets.tablist:getChildAt(index - 1)
  item:setSelected(true)
  self.curSelItem = item
  local itemIndex = self.view.widgets.tablist:childIndexToItemIndex(index) or 1
  if itemIndex == TabIndexEnum.MATERIAL_LIB then
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
    GetInst("UIManager"):Open("MaterialLib", {isFromLobby = true})
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
    self.view.widgets.shopController:setSelectedIndex(1)
    standReportEvent("5", "MINI_CREATIONCENTER_TOP_1", "-", "view")
  else
    local materialLibCtrl = GetInst("UIManager"):GetCtrl("MaterialLib")
    if materialLibCtrl and getglobal("MaterialLib"):IsShown() then
      GetInst("UIManager"):GetCtrl("MaterialLib"):CloseBtnClicked()
    end
  end
  if itemIndex == TabIndexEnum.TEMPLATE_LIB then
    SetCurLabel(10)
    GetInst("UIManager"):Open("MiniWorksMapTemplate")
    getglobal("MiniWorksMapTemplate"):SetPoint("topleft", "UIClient", "topleft", 205, 70)
    self.view.widgets.shopController:setSelectedIndex(1)
    standReportEvent("5", "MINI_CREATIONCENTER_TOP_1", "-", "view")
  else
    local miniWorksMapTemplateCtrl = GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate")
    if miniWorksMapTemplateCtrl and getglobal("MiniWorksMapTemplate"):IsShown() then
      GetInst("UIManager"):Close("MiniWorksMapTemplate")
      if miniWorksMapTemplateCtrl.Hide then
        miniWorksMapTemplateCtrl:Hide()
      end
      getglobal("MiniWorksMapTemplate"):SetPoint("topleft", "UIClient", "topleft", 192, 67)
      SetCurLabel(7)
    end
  end
  if not self.view:GetPageCodeCtrl(itemIndex) then
    local param = self:GetCreateParam(index)
    self.view:CreatePage(param)
  end
  self.view:ShowPage(itemIndex)
end

function CreationCenterMainCtrl:GetCreateParam(index)
  local tabInfo = self.model:GetTabInfoByInx(index)
  if tabInfo then
    local cparam = {}
    local tabClassName = self.model:GetTabClassNameByCmpId(tabInfo.moduleId)
    if tabClassName then
      cparam.name = tabClassName
      cparam.classlua = tabClassName .. "AutoGen"
      cparam.packagename = "CreationCenter"
      cparam.index = index
      cparam.param = tabInfo
    end
    return cparam
  else
    return nil
  end
end

function CreationCenterMainCtrl:ReturnBtnClick(obj, context, isEnterGame)
  GetInst("CreationCenterInterface"):SetMainUIIsClose(true)
  self.view:closeAllPage()
  GetInst("MiniUIManager"):CloseUI("CreationCenterMainAutoGen")
  GetInst("MiniUIManager"):CloseUI("CreatorCommentsAutoGen")
  local materialLibCtrl = GetInst("UIManager"):GetCtrl("MaterialLib")
  if materialLibCtrl then
    materialLibCtrl:CloseBtnClicked()
  end
  local miniWorksMapTemplateCtrl = GetInst("UIManager"):GetCtrl("MiniWorksMapTemplate")
  if miniWorksMapTemplateCtrl then
    miniWorksMapTemplateCtrl:CloseMaskFrame()
    GetInst("UIManager"):Close("MiniWorksMapTemplate")
    if miniWorksMapTemplateCtrl.Hide then
      miniWorksMapTemplateCtrl:Hide()
    end
    getglobal("MiniWorksMapTemplate"):SetPoint("topleft", "UIClient", "topleft", 192, 67)
    SetCurLabel(7)
  end
  GetInst("UIManager"):Close("MaterialLibMine")
  HideMapDetailInfo()
  local guideCtrl = GetInst("MiniUIManager"):GetCtrl("CreationCenterGuide")
  if guideCtrl then
    guideCtrl:CloseGuideUI(nil, true)
  end
  if not isEnterGame then
    local cInterface = GetInst("CreationCenterInterface")
    if cInterface then
      cInterface:SetCurLeftTabIndex(nil)
    end
    ShowMiniLobby()
  end
  standReportEvent("5", "MINI_CREATIONCENTER_TOP_1", "Back", "click")
end

function CreationCenterMainCtrl:BeanBtnClick(obj, context)
  getglobal("BeanConvertFrame"):Show()
  standReportEvent("5", "MINI_CREATIONCENTER_TOP_1", "Minibean", "click")
end

function CreationCenterMainCtrl:CoinBtnClick(obj, context)
  local shoptabDta = GetInst("ShopDataManager"):getTabData()
  ShopJumpTabView(shoptabDta.recharge, 12)
  standReportEvent("5", "MINI_CREATIONCENTER_TOP_1", "Minicoin", "click")
end

function CreationCenterMainCtrl:CollegeBtnClick(obj, context)
  standReportEvent("5", "MINI_CREATIONCENTER_ACADEMY_1", "Button", "click")
  local collegUrl = GetInst("CreationCenterDataMgr"):GetCollegeUrlConfig()
  if collegUrl then
    open_http_link(collegUrl, "posting")
  end
end

function CreationCenterMainCtrl:CommunityBtnClick(obj, context)
  local communityUrl = GetInst("CreationCenterDataMgr"):GetCommunityUrlConfig()
  if communityUrl then
    open_http_link(communityUrl, "posting")
  end
  standReportEvent("5", "MINI_CREATIONCENTER_COMMUNITY_1", "Button", "click")
end

function CreationCenterMainCtrl:CheckGuide(tabIndex)
  if tabIndex then
    GetInst("CreationCenterGuideService"):CheckIsToCondition(1)
    if tabIndex == TabIndexEnum.CREATIVE_MANAGE then
      GetInst("CreationCenterGuideService"):CheckIsNoUpdateWorks(3)
    elseif tabIndex == TabIndexEnum.CREATIVE_SERVICES then
      GetInst("CreationCenterGuideService"):CheckIsNoUpdateWorks(2)
    end
  end
end
