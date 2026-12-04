local ResourceShopTopicView = Class("ResourceShopTopicView", ClassList.UIBaseView)

function ResourceShopTopicView:Create(param)
  return ClassList.ResourceShopTopicView.new(param)
end

function ResourceShopTopicView:Init()
  self.listview = getglobal("ResourceShopTopicList")
  self.topicdetailframe = getglobal("ResourceShopTopicDetailFrame")
  self.detaillist = getglobal("ResourceShopTopicDetailFrameList")
  self.detailpic = getglobal("ResourceShopTopicDetailFramePic")
  self.detailname = getglobal("ResourceShopTopicDetailFrameName")
  self.detaildesc = getglobal("ResourceShopTopicDetailFrameDesc")
end

function ResourceShopTopicView:ShowTopic(topictype, selectidx, topicData)
  if topictype == 0 then
    self.listview:Show()
    self.topicdetailframe:Hide()
    self:BuildList()
    if #topicData == 0 then
      self.listview:Hide()
    end
  else
    self.topicdetailframe:Show()
    self.listview:Hide()
    self:LoadDetailInfo(selectidx, topicData)
  end
end

function ResourceShopTopicView:BuildList()
  local listWidth = self.listview:GetRealWidth2()
  local listHeight = self.listview:GetRealHeight2()
  self.listview:initData(listWidth, listHeight, 4, 4)
end

function ResourceShopTopicView:LoadDetailInfo(selectidx, topicData)
  local datalist = topicData
  if selectidx > #datalist then
    return
  end
  local data = datalist[selectidx]
  if not data then
    return
  end
  self.detailname:SetText(data.title)
  self.detaildesc:SetText(data.desc)
  GetInst("ResourceService"):GetResourceThumbnail(data.url, "ResourceShopTopicDetailFramePic")
  local listWidth = self.detaillist:GetRealWidth2()
  local listHeight = self.detaillist:GetRealHeight2()
  self.detaillist:initData(listWidth, listHeight, 2, 6)
end

function ResourceShopTopicView:SetTopicInfo(cellname, data, idx)
  if not data then
    return
  end
  local lab = getglobal(cellname .. "Title")
  lab:SetText(data.title)
  GetInst("ResourceService"):GetResourceThumbnail(data.url, nil, idx, function(index, path, isexit)
    if isexit then
      getglobal(cellname .. "Tex"):SetTexture(path)
    else
      local item = self.listview:cellAtIndex(index)
      if item then
        getglobal(item:GetName() .. "Tex"):SetTexture(path)
      end
    end
  end)
end

function ResourceShopTopicView:GetDetailListView()
  return self.detaillist
end

function ResourceShopTopicView:GetListRealSizeWidth(isdetail)
  return isdetail and self.detaillist:GetRealWidth2() or self.listview:GetRealWidth2()
end
