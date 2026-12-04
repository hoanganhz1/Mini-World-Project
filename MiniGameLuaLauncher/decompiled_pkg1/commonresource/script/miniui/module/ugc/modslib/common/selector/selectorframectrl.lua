local SelectorFrameCtrl = ClassEx("SelectorFrameCtrl", ClassList.UIBaseCtrl)

function SelectorFrameCtrl:Create(param)
  return ClassList.SelectorFrameCtrl.new(param)
end

function SelectorFrameCtrl:Init(param)
  self.define.viewType = {
    none = 0,
    tab = 1,
    tabAndDesc = 2
  }
  self.data = {}
  self.enableEscapeClose = true
end

function SelectorFrameCtrl:Start()
end

function SelectorFrameCtrl:Refresh()
  self.view:RefreshUI(self.model)
  self:closeSearchPanel(true)
  self:TabBtnOnClick(0)
end

function SelectorFrameCtrl:Reset()
end

function SelectorFrameCtrl:CloseBtnClicked()
  self:OnClose("cancel")
  GetInst("MiniUIManager"):CloseUI("SelectorFrameAutoGen")
end

function SelectorFrameCtrl:TabBtnOnClick(index)
  if index == 0 then
    index = index + 1
  else
    self:closeSearchPanel()
  end
  self.model:SetCurTabIndex(index)
  self.model:SetCurCellIndex(1)
  self.view:UpdateTabBtnChecked(index)
  self.view:InitListView()
end

function SelectorFrameCtrl:TabListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.tabList:getChildIndex(item)
  index = index + 1
  self:TabBtnOnClick(index)
end

function SelectorFrameCtrl:ItemListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.itemList:getChildIndex(item)
  index = index + 1
  self.model:SetCurCellIndex(index)
  local curTabList = self.model:GetCurSelectedTabList()
  if curTabList.datalist then
    if curTabList.datalist[index].Name and #curTabList.datalist[index].Name then
      local def = curTabList.datalist[index].def
      local modpacketid, gamemod
      if def and def.ModDescInfo and def.ModDescInfo.uuid then
        modpacketid = def.ModDescInfo.uuid
      end
      if modpacketid and ModMgr and ModMgr.getMapModByUUID then
        gamemod = ModMgr:getMapModByUUID(modpacketid)
      end
      if gamemod and gamemod:isExportMod() then
        UpdateTipsFrame(curTabList.datalist[index].Name .. "-#cFFFFFF" .. gamemod:getName(), 0)
      else
        UpdateTipsFrame(curTabList.datalist[index].Name, 0)
      end
    elseif curTabList.btnname then
      UpdateTipsFrame(curTabList.btnname .. index, 0)
    end
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam.viewType == self.define.viewType.tabAndDesc then
    self.view:UpdateDescInfo(curTabList.datalist[index].def)
  end
end

function SelectorFrameCtrl:OKBtnClicked()
  self:OnClose("ok")
  GetInst("MiniUIManager"):CloseUI("SelectorFrameAutoGen")
end

function SelectorFrameCtrl:OnClose(strType)
  local curTabIndex = self.model:GetCurTabIndex()
  local curCellIndex = self.model:GetCurCellIndex()
  if strType and strType == "ok" then
    curTabIndex = self.model:GetCurTabIndex()
    curCellIndex = self.model:GetCurCellIndex()
  else
    strType = "cancel"
    curTabIndex = 0
    curCellIndex = 0
  end
  local incomingParam = self.model:GetIncomingParam()
  if incomingParam and incomingParam.OnClose then
    incomingParam.OnClose(strType, curTabIndex, curCellIndex)
  end
  self:closeSearchPanel(true)
end

function SelectorFrameCtrl:SearchBackBtnClicked()
  self:closeSearchPanel()
  self.view:UpdateTabBtnChecked(self.model:GetCurTabIndex())
  self.view.widgets.itemList:setSelectedIndex(self.model:GetCurCellIndex() - 1)
end

function SelectorFrameCtrl:SearchBtnClicked()
  local text = self.view:getSearchEditInput()
  if text == "" or text == nil then
    ShowGameTips(GetS(21739))
    return
  end
  if string.len(text) > 45 then
    text = string.sub(text, 1, 45)
  end
  local data = self.model:loadSearchData()
  self.view:ShowSearchText(text)
  self:openSearchPanel()
  local itemIdList = SearchAlgorithm.Search(text, data, true)
  self:showSearchContent(itemIdList)
end

function SelectorFrameCtrl:SearchIlbLostFocus(context)
  local text = self.view.widgets.searchIlb:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchIlb:setText(text)
end

function SelectorFrameCtrl:SearchIlbKeyReturn(context)
  self:SearchBtnClicked()
end

function SelectorFrameCtrl:SearchIlbTextChange(context)
  local text = self.view.widgets.searchIlb:getText()
  text = DefMgr:filterString(text)
  self.view.widgets.searchIlb:setText(text)
end

function SelectorFrameCtrl:openSearchPanel()
  self.view:openSearchPanel()
  self.model:SaveTmpCurTabIndex()
  self.view:UpdateTabBtnChecked(-1)
end

function SelectorFrameCtrl:closeSearchPanel(clear)
  self.view:closeSearchPanel(clear)
  self.model:ClearmpCurTabIndex()
end

function SelectorFrameCtrl:showSearchContent(itemIdList)
  local dataList = self.model:getDataByIdList(itemIdList)
  self.view:showSearchContent(dataList)
end

function SelectorFrameCtrl:ResultListClickItem(context)
  local item = tolua.cast(context:getData(), "miniui.GComponent")
  local index = self.view.widgets.resultList:getChildIndex(item)
  index = index + 1
  self.model:SetSearchCellIndex(index)
  local node = self.view:UpdateSearchCell(index)
  if node then
    self.model:SetCurTabIndex(node.index1)
    self.model:SetCurCellIndex(node.index2)
  end
end

function SelectorFrameCtrl:OnBgMaskClicked()
  self:CloseBtnClicked()
end
