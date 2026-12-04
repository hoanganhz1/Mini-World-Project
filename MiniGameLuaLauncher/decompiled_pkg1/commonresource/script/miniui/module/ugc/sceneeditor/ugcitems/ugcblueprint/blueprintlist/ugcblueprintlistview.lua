local UgcBluePrintListView = Class("UgcBluePrintListView", ClassList.UIBaseView)

function UgcBluePrintListView:Create(param)
  return ClassList.UgcBluePrintListView.new(param)
end

function UgcBluePrintListView:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:SetFrameLevel(14)
  end
end

function UgcBluePrintListView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.widgets.list:setVirtual()
  self.widgets.list_official:setVirtual()
  self.LIST_INTERVAL = 35
  if self.widgets.scrollPane then
    self.widgets.scrollPane:setScrollStep(self.LIST_INTERVAL)
    GetInst("UGCCommon"):SetScrollPaneAndroidParam(self.widgets.list_official, 2.5)
  end
end

function UgcBluePrintListView:ClearSearchText()
  self.widgets.searchText:setText("")
end

function UgcBluePrintListView:SetSelectPage(type)
  if type == CustomBluePrint then
    self.pageController:setSelectedIndex(1)
    self.widgets.customType:setSelected(true)
    self.widgets.officialType:setSelected(false)
    self.widgets.pageName:setText(GetS(15030))
  elseif type == OfficialBluePrint then
    self.pageController:setSelectedIndex(0)
    self.widgets.customType:setSelected(false)
    self.widgets.officialType:setSelected(true)
    self.widgets.pageName:setText(GetS(15031))
  end
end

function UgcBluePrintListView:ItemRenderer(obj, itemData)
  if not itemData or not itemData.bluePrint then
    return
  end
  local item = tolua.cast(obj, "miniui.GComponent")
  local icon2D = item:getChild("bluePrintIcon2D")
  if icon2D then
    GetInst("UgcBluePrintDataManager"):SetGloaderShowBluePrint(icon2D, itemData.type, itemData.bluePrint:GetKey())
  end
  local name = item:getChild("bluePrintName")
  if name then
    local bpName = itemData.bluePrint:GetName()
    name:setText(bpName)
  end
end

function UgcBluePrintListView:SetNumItems(num)
  self.widgets.list:setNumItems(num)
end

function UgcBluePrintListView:SetOffcialNumItems(num)
  self.widgets.list_official:setNumItems(num)
end

function UgcBluePrintListView:ScrollToView(index)
  if index < 0 then
    return
  end
  self.widgets.list:scrollToView(index, false)
end

function UgcBluePrintListView:OffcialScrollToView(index)
  if index < 0 then
    return
  end
  self.widgets.list_official:scrollToView(index, false)
end

function UgcBluePrintListView:SetSelectItem(obj, show)
  local item = tolua.cast(obj, "miniui.GComponent")
  local selectBG = item:getChild("selectBG")
  if selectBG then
    selectBG:setVisible(show)
  end
end

function UgcBluePrintListView:SetAddBtnVisible(visible)
  self.widgets.addBtn:setVisible(visible)
end

function UgcBluePrintListView:SetResLiBtnVisible(visible)
  self.widgets.resLib:setVisible(visible)
end

function UgcBluePrintListView:SetFrameLevel()
  if self.root then
    self.root:SetFrameStrata(FS_HIGH)
    self.root:SetFrameLevel(14)
  end
end
