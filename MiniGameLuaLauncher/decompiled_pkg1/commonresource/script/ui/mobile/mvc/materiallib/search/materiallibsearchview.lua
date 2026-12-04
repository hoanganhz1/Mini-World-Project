local MaterialLibSearchView = Class("MaterialLibSearchView", ClassList.UIBaseView)

function MaterialLibSearchView:Create(param)
  return ClassList.MaterialLibSearchView.new(param)
end

function MaterialLibSearchView:Init()
  self.widget = {}
  self.widget.rootframeName = "MaterialLibSearch"
  self.widget.SearchBar = getglobal("MaterialLibSearchSearchBar")
  if self.widget.SearchBar then
    local TypeSelect = self:GetChild("TypeSelect", self.widget.SearchBar)
    TypeSelect:SetPoint("left", "MaterialLibSearchSearchBar", "left", 0, 0)
    local EditBkg = self:GetChild("EditBkg", self.widget.SearchBar)
    EditBkg:SetPoint("left", "MaterialLibSearchSearchBar", "left", 181, 0)
    EditBkg:SetSize(774, 50)
    local Edit = self:GetChild("Edit", self.widget.SearchBar)
    Edit:SetSize(750, 20)
    local Confirm = self:GetChild("Confirm", self.widget.SearchBar)
    Confirm:Hide()
    local Reflash = self:GetChild("Reflash", self.widget.SearchBar)
    Reflash:Hide()
  end
  self.widget.history = {}
  self.widget.history.frame = getglobal("MaterialLibSearchHistory")
  self.widget.history.title = getglobal("MaterialLibSearchHistoryTitle")
  self.widget.history.null = getglobal("MaterialLibSearchHistoryNull")
  self.widget.history.nulltitle = getglobal("MaterialLibSearchHistoryNullTitle")
  self.widget.history.itemlist = {}
  self:CreateHistoryItem()
  self.widget.result = {}
  self.widget.result.title = getglobal("MaterialLibSearchResultTitle")
  self.widget.result.authorFrame = getglobal("MaterialLibSearchResultAuthor")
  self.widget.result.goodsFrame = getglobal("MaterialLibSearchResultGoods")
  self.widget.result.authorList = {}
  self.widget.result.goodsList = {}
  self:CreateAuthorItem()
  self:CreateGoodsItem()
  self.widget.selfdetail = {}
  self.widget.selfdetail.HeadIcon = getglobal("MaterialLibSearchAuthorDetailHeadIcon")
  self.widget.selfdetail.HeadIconBox = getglobal("MaterialLibSearchAuthorDetailHeadIconBox")
  self.widget.selfdetail.Uin = getglobal("MaterialLibSearchAuthorDetailUin")
  self.widget.selfdetail.NickName = getglobal("MaterialLibSearchAuthorDetailName")
  self.widget.selfdetail.listframe = self:GetChild("AuthorDetailListGoodsList")
  self.widget.selfdetail.label = self:GetChild("AuthorDetailListGoodsLabel")
  self.widget.selfdetail.pluginLabel = self:GetChild("AuthorDetailListPluginsLabel")
  self.widget.selfdetail.pluginListframe = self:GetChild("AuthorDetailListPluginsList")
  self.widget.selfdetail.modsList = {}
  self.widget.selfdetail.pluginsList = {}
  self:CreateSelfGoodsItem()
  self.widget.selfdetail.listframeHight = 380
end

function MaterialLibSearchView:CreateHistoryItem()
  local listuiName = "MaterialLibSearchHistoryList"
  for i = 1, self.define.maxHistoryNum do
    local template = "TemplateSearchHistoryItem"
    local itemName = listuiName .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, listuiName)
    if item then
      local node = {}
      item:SetClientID(i)
      node.item = item
      node.itemName = getglobal(itemName .. "Name")
      table.insert(self.widget.history.itemlist, node)
    end
  end
end

function MaterialLibSearchView:CreateAuthorItem()
  local listuiName = "MaterialLibSearchResultAuthor"
  for i = 1, self.define.maxAuthorItemNum do
    local template = "TempMaterialLibSearchAuthorItem"
    local itemName = listuiName .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, listuiName)
    if item then
      local node = {}
      item:SetClientID(i)
      node.item = item
      node.Name = getglobal(itemName .. "Name")
      node.Uin = getglobal(itemName .. "Uin")
      node.FansNum = getglobal(itemName .. "FansNum")
      node.GoodsNum = getglobal(itemName .. "GoodsNum")
      node.HeadIcon = getglobal(itemName .. "HeadIcon")
      node.HeadFrame = getglobal(itemName .. "HeadIconBox")
      node.WorkSpaceBtn = getglobal(itemName .. "WorkSpace")
      node.WorkSpaceBtnBg = getglobal(itemName .. "WorkSpaceBg")
      node.WorkSpaceBtnName = getglobal(itemName .. "WorkSpaceName")
      table.insert(self.widget.result.authorList, node)
    end
  end
end

function MaterialLibSearchView:CreateGoodsItem(count)
  count = tonumber(count) or self.define.maxGoodsItemNum
  local len = #self.widget.result.goodsList
  local listuiName = "MaterialLibSearchResultGoods"
  for i = 1, count do
    local index = i + len
    local template = "MaterialLibItemBtn"
    local itemName = listuiName .. "Item" .. index
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, listuiName)
    if item then
      local node = {}
      item:SetClientID(index)
      node.item = item
      table.insert(self.widget.result.goodsList, node)
    end
  end
end

function MaterialLibSearchView:CreateSelfGoodsItem()
  local listuiName = {
    "MaterialLibSearchAuthorDetailListGoodsList",
    "MaterialLibSearchAuthorDetailListPluginsList"
  }
  self.widget.selfdetail.goodsList = {
    self.widget.selfdetail.modsList,
    self.widget.selfdetail.pluginsList
  }
  for index = 1, #listuiName do
    for i = 1, self.define.maxSelfGoodsNum do
      local template = "MaterialLibItemBtn"
      local itemName = listuiName[index] .. "Item" .. i
      local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, listuiName[index])
      if item then
        local node = {}
        item:SetClientID(i + 50 * (index - 1))
        node.item = item
        table.insert(self.widget.selfdetail.goodsList[index], node)
      end
    end
  end
end

function MaterialLibSearchView:ClearEditBox()
  getglobal("MaterialLibSearchBarEdit"):Clear()
  getglobal("MaterialLibSearchSearchBarEdit"):Clear()
end

function MaterialLibSearchView:OpenHistoryFrame(historyList)
  getglobal("MaterialLibSearchHistory"):Show()
  getglobal("MaterialLibSearchResult"):Hide()
  getglobal("MaterialLibSearchAuthorDetail"):Hide()
  self:UpdateHistoryList(historyList)
end

function MaterialLibSearchView:UpdateHistoryList(historyList)
  local num = historyList and #historyList or 0
  local offsetX = 15
  local offsetY = 17
  local offsetLeft = 18
  local itemHeight = 50
  local x = offsetLeft
  local y = 0
  local listWidth = getglobal("MaterialLibSearchHistoryList"):GetRealWidth2()
  for i = 1, #self.widget.history.itemlist do
    local node = self.widget.history.itemlist[i]
    local record = historyList[i]
    if i <= num then
      node.item:Show()
      node.itemName:SetText(record.strContent)
      local width = node.itemName:GetTextExtentWidth(record.strContent)
      local itemW = width + 30
      node.itemName:SetWidth(width)
      node.item:SetWidth(itemW)
      if listWidth < x + itemW + offsetLeft then
        x = offsetLeft
        y = y + itemHeight + offsetY
      end
      node.item:SetPoint("topleft", "MaterialLibSearchHistoryList", "topleft", x, y)
      x = x + itemW + offsetX
    else
      node.item:Hide()
    end
  end
end

function MaterialLibSearchView:ClearResultFrame()
end

function MaterialLibSearchView:OpenResultFrame(nType, strContent, resultList)
  getglobal("MaterialLibSearchResult"):Show()
  getglobal("MaterialLibSearchHistory"):Hide()
  getglobal("MaterialLibSearchAuthorDetail"):Hide()
  if nType == self.define.SearchType.author then
    self:UpdateAuthorList(strContent, resultList)
  elseif nType == self.define.SearchType.goodsId then
    self:UpdateGoodsList(strContent, resultList)
  end
end

function MaterialLibSearchView:UpdateAuthorList(strContent, resultList)
  self.widget.result.authorFrame:Show()
  self.widget.result.goodsFrame:Hide()
  local num = resultList and #resultList or 0
  local txtName = "#cff723a" .. strContent .. "#n"
  local txtNum = "#cff723a" .. num .. "#n"
  local txtTitle = GetS(16238, txtName, txtNum)
  self.widget.result.title:SetText(txtTitle)
  local query_workspace_info = {}
  for i = 1, #self.widget.result.authorList do
    local itemNode = self.widget.result.authorList[i]
    if i <= num then
      local dataNode = resultList[i]
      local NickName = "???"
      local uin = 0
      local fun_count = 0
      local head_frame_id = 1
      local head_id = 1
      local SkinID = 1
      local HasAvatar = 0
      local GoodsNum = 0
      uin = dataNode.uin or uin
      if dataNode.profile then
        head_frame_id = dataNode.profile.head_frame_id or head_frame_id
        GoodsNum = dataNode.profile.goods_num or GoodsNum
        fun_count = dataNode.profile.fun_count or fun_count
        if dataNode.profile.RoleInfo then
          NickName = dataNode.profile.RoleInfo.NickName or NickName
          head_id = dataNode.profile.RoleInfo.head_id or head_id
          SkinID = dataNode.profile.RoleInfo.SkinID or SkinID
          HasAvatar = dataNode.profile.RoleInfo.HasAvatar or HasAvatar
        end
      end
      itemNode.item:Show()
      local txtNickName = JoinHighlightString(NickName, strContent)
      itemNode.Name:SetText(txtNickName)
      itemNode.FansNum:SetText(fun_count)
      itemNode.GoodsNum:SetText(GoodsNum)
      itemNode.Uin:SetText(uin)
      HeadCtrl:SetPlayerHeadByUin(itemNode.HeadIcon:GetName(), uin, head_id, SkinID, HasAvatar)
      itemNode.HeadFrame:SetTexture(HeadFrameCtrl:getTexPath(head_frame_id))
      itemNode.WorkSpaceBtn:Hide()
      query_workspace_info[uin] = itemNode
    else
      itemNode.item:Hide()
    end
  end
  if 0 < num then
    self.widget.result.authorFrame:TileLayout(2, 9)
  end
  GetInst("UIManager"):GetCtrl("MaterialLibSearch").model:SetWorkSpaceInfos(nil)
  self:QueryPlayersWorkSpaceInfo(query_workspace_info)
end

function MaterialLibSearchView:QueryPlayersWorkSpaceInfo(infos)
  local uins = {}
  for k, _ in pairs(infos) do
    table.insert(uins, k)
  end
  if 0 < #uins then
    GetInst("WorkSpaceDataManager"):ReqWorkSpacesInfoByUins(uins, function(ret, workSpaceInfoByUins, userData)
      if workSpaceInfoByUins then
        GetInst("UIManager"):GetCtrl("MaterialLibSearch").model:SetWorkSpaceInfos(workSpaceInfoByUins)
        for k, v in pairs(workSpaceInfoByUins) do
          if userData[k] then
            local workName = v.workName
            local node = userData[k]
            node.WorkSpaceBtn:Show()
            node.WorkSpaceBtnName:SetText(string.format("%s", workName))
            local namewidth = node.WorkSpaceBtnName:GetTextExtentWidth(string.format("%s", workName)) or 100
            node.WorkSpaceBtnBg:SetSize(namewidth + 35, 24)
            node.WorkSpaceBtn:SetSize(namewidth + 35 + 15, 40)
            local parentName = node.WorkSpaceBtn:GetParent()
            local nameNode = getglobal(parentName .. "Name")
            if nameNode then
              local nameText = nameNode:GetText()
              local namewidth = nameNode:GetTextExtentWidth(nameText)
              node.WorkSpaceBtn:SetPoint("left", parentName .. "Name", "left", namewidth + 30, 0)
              if 200 < namewidth then
                node.WorkSpaceBtnName:Hide()
                node.WorkSpaceBtnBg:Hide()
              end
            end
          end
        end
      end
    end, infos)
  end
end

function MaterialLibSearchView:UpdateGoodsList(strContent, resultList)
  self.widget.result.goodsFrame:Show()
  self.widget.result.authorFrame:Hide()
  local num = resultList and #resultList or 0
  local txtName = "#cff1111" .. strContent .. "#n"
  local txtNum = "#cff1111" .. num .. "#n"
  local txtTitle = GetS(16239, txtName, txtNum)
  self.widget.result.title:SetText(txtTitle)
  local len = #self.widget.result.goodsList
  if num > len then
    self:CreateGoodsItem(num - len)
  end
  for i = 1, #self.widget.result.goodsList do
    local itemNode = self.widget.result.goodsList[i]
    if i <= num then
      itemNode.item:Show()
      local param = {}
      param.id = resultList[i]
      self:UpdateGoodsItem(itemNode.item, param)
    else
      itemNode.item:Hide()
    end
  end
  if 0 < num then
    self.widget.result.goodsFrame:TileLayout(7, 9)
  end
end

function MaterialLibSearchView:UpdateGoodsItem(item, param)
  GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshItem(item, param)
end

function MaterialLibSearchView:CloseResultFrame()
  getglobal("MaterialLibSearchResult"):Hide()
end

function MaterialLibSearchView:OpenAuthorFrame(profile)
  getglobal("MaterialLibSearchAuthorDetail"):Show()
  getglobal("MaterialLibSearchResult"):Hide()
  local NickName = "???"
  local uin = 0
  local fun_count = 0
  local head_frame_id = 1
  local head_id = 1
  local SkinID = 1
  local HasAvatar = 0
  uin = profile and profile.uin or uin
  profile = profile.profile or {}
  if profile then
    head_frame_id = profile.head_frame_id or head_frame_id
    fun_count = profile.fun_count or fun_count
    if profile.RoleInfo then
      NickName = profile.RoleInfo.NickName or NickName
      head_id = profile.RoleInfo.head_id or head_id
      SkinID = profile.RoleInfo.SkinID or SkinID
      HasAvatar = profile.RoleInfo.HasAvatar or HasAvatar
    end
  end
  self.widget.selfdetail.NickName:SetText(NickName)
  self.widget.selfdetail.Uin:SetText(uin)
  HeadCtrl:SetPlayerHeadByUin(self.widget.selfdetail.HeadIcon:GetName(), uin, head_id, SkinID, HasAvatar)
  self.widget.selfdetail.HeadIconBox:SetTexture(HeadFrameCtrl:getTexPath(head_frame_id))
end

function MaterialLibSearchView:UpdateFollowBtnState(bCanFollow, bHaveFollowed)
  local btn = getglobal("MaterialLibSearchAuthorDetailFollowBtn")
  local icon = getglobal("MaterialLibSearchAuthorDetailFollowBtnIcon")
  if false == bCanFollow then
    btn:Disable()
    return
  end
  btn:Enable()
  if bHaveFollowed then
    icon:SetTexUV("icon_like_h")
  else
    icon:SetTexUV("icon_like_n")
  end
end

function MaterialLibSearchView:CloseAuthorFrame()
  getglobal("MaterialLibSearchAuthorDetail"):Hide()
  getglobal("MaterialLibSearchResult"):Show()
end

function MaterialLibSearchView:UpdateSelfDetailGoodsList(goodsIDList)
  local goodsList = self:DistinguishedFromType(goodsIDList)
  local frames = {
    {
      label = self.widget.selfdetail.label,
      list = self.widget.selfdetail.listframe
    },
    {
      label = self.widget.selfdetail.pluginLabel,
      list = self.widget.selfdetail.pluginListframe
    }
  }
  for index = 1, #goodsList do
    local num = goodsList[index] and #goodsList[index] or 0
    for i = 1, #self.widget.selfdetail.goodsList[index] do
      local node = self.widget.selfdetail.goodsList[index][i]
      if i <= num then
        node.item:Show()
        local param = {}
        param.id = goodsList[index][i]
        self:UpdateGoodsItem(node.item, param)
      else
        node.item:Hide()
      end
    end
    if 0 < num then
      frames[index].list:TileLayout(7, 9)
      frames[index].label:Show()
      frames[index].list:Show()
      self:SetSliderPlaneSize(num, "Plane", frames[index].list)
    else
      frames[index].label:Hide()
      frames[index].list:Hide()
    end
  end
  self:UpdataShowList()
  self:InitLabelState()
end

function MaterialLibSearchView:GetItemByIndex(nPageType, index, type)
  if 1 == nPageType then
    return self.widget.result.goodsList[index].item
  elseif type and type == 2 then
    return self.widget.selfdetail.pluginsList[index].item
  else
    return self.widget.selfdetail.modsList[index].item
  end
end

function MaterialLibSearchView:IsShowList(id, icon, icon2)
  if icon:IsShown() then
    icon:Hide()
    icon2:Show()
    if id == 1 then
      self.widget.selfdetail.listframe:Hide()
    else
      self.widget.selfdetail.pluginListframe:Hide()
    end
  else
    icon2:Hide()
    icon:Show()
    if id == 2 then
      self.widget.selfdetail.pluginListframe:Show()
    else
      self.widget.selfdetail.listframe:Show()
    end
  end
  self:UpdataShowList()
end

function MaterialLibSearchView:UpdataShowList()
  local frameList = {
    self.widget.selfdetail.label,
    self.widget.selfdetail.listframe,
    self.widget.selfdetail.pluginLabel,
    self.widget.selfdetail.pluginListframe
  }
  local tempList = {}
  local size = 0
  for index = 1, #frameList do
    if frameList[index]:IsShown() then
      table.insert(tempList, frameList[index])
      size = size + frameList[index]:GetHeight()
    end
  end
  for index = 1, #tempList do
    if index == 1 and tempList[index] then
      tempList[index]:SetPoint("top", "MaterialLibSearchAuthorDetailListPlane1", "top", 0, 0)
    elseif tempList[index] then
      tempList[index]:SetPoint("top", tempList[index - 1]:GetName(), "bottom", 0, 5)
    end
  end
  local w = self:GetChild("AuthorDetailListPlane1"):GetRealWidth2()
  local h = self:GetChild("AuthorDetailList"):GetRealHeight2()
  if size < h then
    size = h
  end
  self:GetChild("AuthorDetailListPlane1"):SetSize(w, size + 10)
end

function MaterialLibSearchView:InitLabelState()
  local labels = {
    "AuthorDetailListGoodsLabel",
    "AuthorDetailListPluginsLabel"
  }
  for index = 1, #labels do
    self:GetChild(labels[index] .. "BtnIcon"):Show()
    self:GetChild(labels[index] .. "BtnIcon2"):Hide()
  end
end

function MaterialLibSearchView:SetSliderPlaneSize(num, plane, frame)
  local height = math.ceil(num / 6) * 265
  local w = frame:GetRealWidth2()
  local h = frame:GetRealHeight2()
  if height < h then
    height = h
  end
  self:GetChild(plane, frame):SetSize(w, height)
end

function MaterialLibSearchView:DistinguishedFromType(goodsList)
  local pluginList = {}
  local modelList = {}
  local skuInfoCache = GetInst("ResourceService"):GetData("shop", "skuInfoCache")
  for index = 1, #goodsList do
    local itemInfo = skuInfoCache[goodsList[index]]
    if itemInfo.type == SkuType.model then
      table.insert(modelList, goodsList[index])
    elseif itemInfo.type == SkuType.plugin then
      table.insert(pluginList, goodsList[index])
    end
  end
  return {modelList, pluginList}
end
