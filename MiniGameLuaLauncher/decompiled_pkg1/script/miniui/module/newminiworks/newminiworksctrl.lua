local NewMiniworksCtrl = Class("NewMiniworksCtrl", ClassList.UIBaseCtrl)

function NewMiniworksCtrl:Create(param)
  return ClassList.NewMiniworksCtrl.new(param)
end

function NewMiniworksCtrl:Init(param)
  self.define.sceneid = param.sceneid
  self.t_MiniWorks_FrameName = {
    main = "MiniWorksMain",
    topic = "MiniWorksTopic"
  }
  self.curLabel = self.t_MiniWorks_FrameName.main
end

function NewMiniworksCtrl:Start()
  self.view.root:SetFrameStrata(FS_MEDIUM)
  self.view.root:SetFrameLevel(1000)
  self.view.root:center(true)
  self.view.widgets.tablist:setNumItems(#self.view:GetTabConfig())
end

function NewMiniworksCtrl:Refresh()
  LastOpenLobbyBaseUI = "NewMiniworks"
  self:ShowCurWorksFrame()
  self.view.widgets.tablist:setSelectedIndex(0)
  SetEnterMainMenuBy("MiniWork")
end

function NewMiniworksCtrl:Reset()
end

function NewMiniworksCtrl:CloseClick(obj, context)
  if newlobby_GetFromNewLobbyOpenMiniWorks() then
    self.notClose = true
    G_MainLobbyJumpUtils:openSurvival()
    newlobby_SetFromNewLobbyOpenMiniWorks(false)
  elseif not self.notClose then
    ShowMiniLobby()
    self.notClose = true
  end
  self:CloseCurUI()
end

function NewMiniworksCtrl:CloseCurUI()
  GetInst("MiniUIManager"):CloseUI("NewMiniworksAutoGen")
  GetInst("MiniUIManager"):CloseUI("NewMiniWorksMainV2AutoGen")
  GetInst("MiniUIManager"):CloseUI("MiniWorksTopicListAutoGen")
end

function NewMiniworksCtrl:ShowCurWorksFrame()
  if self.curLabel == self.t_MiniWorks_FrameName.main then
    GetInst("MiniUIManager"):CloseUI("MiniWorksTopicListAutoGen")
    self:ShowMiniWorksMain()
  elseif self.curLabel == self.t_MiniWorks_FrameName.topic then
    GetInst("MiniUIManager"):CloseUI("NewMiniWorksMainV2AutoGen")
    self:ShowMiniWorksTopic()
  end
end

function NewMiniworksCtrl:IsMainTab()
  return self.curLabel == self.t_MiniWorks_FrameName.main
end

function NewMiniworksCtrl:ShowMiniWorksMain()
  if not mapservice.mainPageDataPulled then
    ReqMainPageData()
  else
    self:NotifyMiniWorksMainShow()
  end
end

function NewMiniworksCtrl:NotifyMiniWorksMainShow()
  if not mapservice.mainPageDataPulled then
    return
  end
  if self.curLabel ~= self.t_MiniWorks_FrameName.main then
    return
  end
  GetInst("MiniUIManager"):AddPackage({
    "miniui/miniworld/common_comp",
    "miniui/miniworld/common",
    "miniui/miniworld/c_miniwork"
  })
  GetInst("MiniUIManager"):OpenUI("newMiniWorksMainV2", "miniui/miniworld/newMiniWorks", "NewMiniWorksMainV2AutoGen")
end

function NewMiniworksCtrl:ShowMiniWorksTopic()
  if self.curLabel ~= self.t_MiniWorks_FrameName.topic then
    return
  end
  GetInst("MiniUIManager"):OpenUI("topicListFrame", "miniui/miniworld/newMiniWorks", "MiniWorksTopicListAutoGen", mapservice.topics)
end

function NewMiniworksCtrl:FeaturedClick(obj, context)
  self.curLabel = self.t_MiniWorks_FrameName.main
  self:ShowCurWorksFrame()
end

function NewMiniworksCtrl:TopicClick(obj, context)
  self.curLabel = self.t_MiniWorks_FrameName.topic
  self:ShowCurWorksFrame()
end

function NewMiniworksCtrl:ResourceGalleryClick(obj, context)
  if self:MiniWorksResourceShopBt_OnClick() then
    self.notClose = true
    self:CloseClick()
  end
end

function NewMiniworksCtrl:HelpClick(obj, context)
  MiniWorksFrameHelpBtn_OnClick()
end

function NewMiniworksCtrl:SearchClick(obj, context)
  standReportEvent("54", "SEARCH_ENTRY_NEW", "SearchEntryNew", "click", {standby1 = 3})
  GetInst("NSearchPlatformService"):ShowSearchPlatform()
end

function NewMiniworksCtrl:MiniWorksResourceShopBt_OnClick()
  if IsStandAloneMode() then
    return false
  end
  local ret = OpenResShop({isFromLobby = true})
  if ret then
    GetInst("ResourceDataManager"):SetIsFromLobby(ResourceCenterOpenFrom.FromLobby)
    GetInst("ResourceDataManager"):SetIsFromMiniworks(ResourceCenterOpenFrom.FromMiniworks)
    local ctrl = GetInst("UIManager"):GetCtrl("ResourceCenter")
    if not ctrl then
      GetInst("UIManager"):Open("ResourceCenter", {UpdateView = false})
      GetInst("UIManager"):Close("ResourceCenter")
    end
    if frame and not frame:IsShown() then
      frame:Show()
    end
  end
  return ret
end

function NewMiniworksCtrl:TablistClickItem(obj, context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local tablist = tolua.cast(obj, "miniui.GList")
  local index = tablist:getChildIndex(item) + 1
  self:SetSelctTab(index)
end

function NewMiniworksCtrl:TablistItemRenderer(comp, idx, obj)
  local tabConfig = self.view:GetTabConfig()
  local itemObj = tolua.cast(obj, "miniui.GComponent")
  local ntext = itemObj:getChild("nText")
  local htext = itemObj:getChild("hText")
  local ico = itemObj:getChild("Icon")
  local selectico = itemObj:getChild("SelectIcon")
  local index = idx + 1
  ico:setURL(tabConfig[index].url_noSelected)
  selectico:setURL(tabConfig[index].url_selected)
  ntext:setText(tabConfig[index].title)
  htext:setText(tabConfig[index].title)
end

function NewMiniworksCtrl:SetSelctTab(luaindex, contentData)
  if luaindex == 1 then
    self:FeaturedClick()
  elseif luaindex == 2 then
    self:TopicClick()
  end
end
