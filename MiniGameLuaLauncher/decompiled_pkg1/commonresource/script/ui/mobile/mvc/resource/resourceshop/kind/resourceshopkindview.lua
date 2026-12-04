local ResourceShopKindView = Class("ResourceShopKindView", ClassList.UIBaseView)

function ResourceShopKindView:Create(param)
  return ClassList.ResourceShopKindView.new(param)
end

function ResourceShopKindView:Init()
  self.listview = getglobal("ResourceShopKindList")
  self.pagenumlab = getglobal("ResourceShopKindPageNum")
  self.selectlabelframe = getglobal("ResourceShopKindSelectLabelFrame")
  self.selectlabelframelist = getglobal("ResourceShopKindSelectLabelFrameContentList")
  self.selectlabelframelistplane = getglobal("ResourceShopKindSelectLabelFrameContentListPlane")
  self.fonttmp = getglobal("ResourceShopKindSelectLabelFrameContentNameTmp")
  self.empty = getglobal("ResourceShopKindEmpty")
  self.filterlab = getglobal("ResourceShopKindFilterLab")
  self.kindRankBtnName = getglobal("ResourceShopKindRankBtnName")
  self.lastshownum = 0
  self.selectdata = nil
end

function ResourceShopKindView:BuildList(num)
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, 2, 6)
  if num == 0 then
    self.empty:Show()
  else
    self.empty:Hide()
  end
end

function ResourceShopKindView:refreshPageLab(cur)
  self.pagenumlab:SetText(cur)
end

function ResourceShopKindView:ShowSelectLabelFrame(bshow, data)
  if bshow then
    self.selectdata = data or {
      1,
      1,
      1
    }
    self.selectlabelframe:Show()
    self:BuildLabelList()
    self.listview:setDealMsg(false)
  else
    self.selectlabelframe:Hide()
    self.listview:setDealMsg(true)
  end
end

function ResourceShopKindView:BuildLabelList()
  local offset_y, item = 10
  for i = 1, 3 do
    item = getglobal("ResourceShopKindSelectLabelFrameContentListItem" .. i)
    item:SetPoint("top", "ResourceShopKindSelectLabelFrameContentListPlane", "top", 0, offset_y)
    self:SetLabelInfo(i, item)
    offset_y = offset_y + item:GetHeight()
  end
  local rect = self.selectlabelframelist:GetAbsRect()
  self.selectlabelframelistplane:SetWidth(rect and rect:getWidth() or 345)
  self.selectlabelframelistplane:SetHeight(offset_y)
end

function ResourceShopKindView:SetLabelInfo(labtype, item)
  local designWidth, itemname = item:GetWidth(), item:GetName()
  for i = 1, self.lastshownum do
    getglobal(itemname .. "Item" .. i):Hide()
  end
  getglobal(itemname .. "TypeLab"):SetText(self.define.resTagsTitle[labtype])
  self.resTags = GetInst("ResourceConfig"):GetKindFilterConf(1)
  if not self.resTags or labtype > #self.resTags or labtype <= 0 then
    return
  end
  local listdata = self.resTags[labtype]
  local w, h, offsetx, offsety = 12, 16, 6, 8
  local size = #listdata
  
  local function listviewCallBack(idx, name)
    local listitem = getglobal(name)
    if idx > size then
      listitem:Hide()
      return
    end
    local data = listdata[idx]
    listitem:SetWidth(data.width)
    listitem:SetPoint("topleft", itemname .. "LabFrame", "topleft", data.posx, data.posy)
    listitem:Show()
    listitem:SetClientUserData(0, labtype)
    listitem:SetClientUserData(1, data.id)
    self:SetLabBtnInfo(name, data)
    if self.selectdata[labtype] == idx then
      self:ClickLabelBtn(labtype, idx)
    end
  end
  
  local curWidth, curHeight = offsetx, offsety
  local functab = {}
  for i = 1, size do
    listdata[i].posx = curWidth
    listdata[i].posy = curHeight
    listdata[i].width = self.fonttmp:GetTextExtentWidth(listdata[i].name) + 36
    curWidth = curWidth + listdata[i].width + w
    if designWidth <= curWidth - w then
      listviewMgr:createListItemsAsync(functab)
      functab = {}
      curWidth = offsetx
      curHeight = curHeight + h + 50
      listdata[i].posx = curWidth
      listdata[i].posy = curHeight
      curWidth = curWidth + listdata[i].width + (#functab < 3 and 1 or 0) * w
    end
    table.insert(functab, {
      name = itemname .. "Item" .. i,
      tmpname = "ResourceShopLabelBtn",
      tmptypename = "Button",
      parentname = itemname .. "LabFrame",
      clientid = i,
      idx = i,
      func = listviewCallBack
    })
    if i == size then
      listviewMgr:createListItemsAsync(functab)
      functab = {}
      curWidth = offsetx
      curHeight = curHeight + h + 50
    end
  end
  getglobal(itemname .. "LabFrame"):SetHeight(curHeight)
  item:SetHeight(curHeight + 30)
end

function ResourceShopKindView:SetLabBtnInfo(btnname, info)
  getglobal(btnname .. "Name"):SetText(info.name)
end

function ResourceShopKindView:ClickLabelBtn(itemidx, idx)
  if not self.lastclickname then
    self.lastclickname = {}
  end
  local itemname = "ResourceShopKindSelectLabelFrameContentListItem" .. itemidx .. "Item" .. idx .. "Checked"
  if itemname == self.lastclickname[itemidx] then
    return
  end
  local itemChecked
  if self.lastclickname[itemidx] then
    itemChecked = getglobal(self.lastclickname[itemidx])
    itemChecked:Hide()
  end
  self.selectdata[itemidx] = idx
  self.lastclickname[itemidx] = itemname
  itemChecked = getglobal(itemname)
  itemChecked:Show()
end

function ResourceShopKindView:GetListRealSize()
  return self.listview:GetRealWidth2(), self.listview:GetRealHeight2()
end

function ResourceShopKindView:GetSelectSortIndex()
  return self.selectdata or {
    0,
    1,
    1
  }
end

function ResourceShopKindView:GetListView()
  return self.listview
end

function ResourceShopKindView:SetFilterLab(sort1, sort2, sort3)
  local resTags = GetInst("ResourceConfig"):GetKindFilterConf(1)
  if not resTags or #resTags ~= 3 then
    return
  end
  local tags1, tags2, tags3 = resTags[1][sort1] or {}, resTags[2][sort2] or {}, resTags[3][sort3] or {}
  self.filterlab:SetText(GetS(16351, tags1.name or "", tags2.name or "", tags3.name or ""), 76, 76, 76)
end

function ResourceShopKindView:SetRankBtnName(str)
  self.kindRankBtnName:SetText(str)
end
