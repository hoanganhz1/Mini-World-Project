local raceContributionMainView = Class("raceContributionMainView", ClassList.UIBaseView)

function raceContributionMainView:Create(param)
  return ClassList.raceContributionMainView.new(param)
end

function raceContributionMainView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.uiData = nil
  self.limitLine = 7
  self.cutImageMax = 4
  self.showNum = 0
  self.selectId = -1
  self.selectWork = nil
  self.cutImageUrls = {}
end

function raceContributionMainView:InitView()
  self.widgets.content = self.root:getChild("m_content")
  self.widgets.contentTitle = self.widgets.content:getChild("title")
  if self.widgets.contentTitle then
    self.widgets.contentTitle:setText("")
  end
  self.widgets.contentQqImput = self.widgets.content:getChild("qqImput")
  if self.widgets.contentQqImput then
    self.widgets.contentQqImput:setText("")
  end
end

function raceContributionMainView:refreshUiByData(uiData)
  self.uiData = {
    raceId = 1,
    raceName = "\229\155\189\229\174\157\229\164\141\229\136\187\232\174\161\229\136\146-\229\187\186\231\173\145\231\175\135",
    worksList = {
      {
        id = 1,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1291",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1291url"
      },
      {
        id = 2,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1292",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1292url"
      },
      {
        id = 3,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1293",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1293url"
      },
      {
        id = 4,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1294",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1294url"
      },
      {
        id = 5,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1295",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1295url"
      },
      {
        id = 6,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1296",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1296url"
      },
      {
        id = 7,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1297",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1297url"
      },
      {
        id = 8,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1298",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1298url"
      },
      {
        id = 9,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1299",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\1299url"
      },
      {
        id = 10,
        name = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\12910",
        cover = "\229\143\175\230\138\149\231\168\191\228\189\156\229\147\12910url"
      }
    },
    editData = {
      wid = 3,
      qq = "1234567890",
      imgs = "url1,url2,url3"
    }
  }
  if self.widgets.contentTitle then
    self.widgets.contentTitle:setText(self.uiData.raceName)
  end
  local worksList = self.uiData.worksList
  self.selectId = worksList[1].id
  self.selectWork = worksList[1]
  local allNum = #worksList
  self.showNum = allNum > self.limitLine and self.limitLine or allNum
  if self.uiData.editData then
    self.selectId = self.uiData.editData.wid
    for key, value in ipairs(worksList) do
      if self.selectId == value.id then
        self.selectWork = value
        if key > self.limitLine then
          self.showNum = allNum
        end
        break
      end
    end
    self.widgets.contentQqImput:setText(self.uiData.editData.qq)
    local cutImageUrlList = string.split(self.uiData.editData.imgs, ",")
    if cutImageUrlList and 0 < #cutImageUrlList then
      self.cutImageUrls = cutImageUrlList
      self.widgets.m_contentCutImageList:setNumItems(#cutImageUrlList)
      self:resetAddCutImageBtnVisableAndPos()
      for i, value in ipairs(cutImageUrlList) do
        local item = self.widgets.m_contentCutImageList:getChildAt(i - 1)
        self:showCutImage(i, item, value)
      end
    end
  end
  self:setContributionListData(1)
end

function raceContributionMainView:setContributionListData(beginIndex)
  local worksList = self.uiData.worksList
  self:showSpreadBtnVisable()
  local itemHeigh = 156
  local listSize = self.widgets.m_contentCtrList:getSize()
  local listH = self.showNum <= self.limitLine and listSize.height or itemHeigh * math.ceil(self.showNum / 4)
  self.widgets.m_contentCtrList:setSize(listSize.width, listH)
  self.widgets.m_contentCtrList:setNumItems(self.showNum)
  for i = beginIndex, self.showNum do
    local item = self.widgets.m_contentCtrList:getChildAt(i - 1)
    self:showViewByData(item, i, worksList[i])
  end
end

function raceContributionMainView:showViewByData(item, i, val)
  local id = val.id
  local name = val.name
  local imageUrl = val.cover
  local pic = item:getChild("pic")
  if pic then
    pic:setIcon("ui://RaceSystem/img_bd_black50")
  end
  local title = item:getChild("title")
  if title then
    title:setText(name)
  end
  local select = item:getChild("select")
  if select then
    select:setVisible(self.selectId == id)
  end
  if item.click_cb_key then
    GetInst("MiniUIEventDispatcher"):removeEventListener(item, item.click_cb_key)
    item.click_cb_key = nil
  end
  item.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(item, UIEventType_Click, function(obj, context)
    self.selectId = id
    self.selectWork = val
    for j = 1, self.showNum do
      local listItem = self.widgets.m_contentCtrList:getChildAt(j - 1)
      if listItem then
        local select = listItem:getChild("select")
        if select then
          select:setVisible(i == j)
        end
      end
    end
  end)
end

function raceContributionMainView:spreadOtherContributionWorks()
  self.showNum = #self.uiData.worksList
  self:setContributionListData(self.limitLine + 1)
end

function raceContributionMainView:showSpreadBtnVisable()
  if self.widgets.m_contentSpreadBtn then
    self.widgets.m_contentSpreadBtn:setVisible(self.showNum <= self.limitLine)
  end
end

function raceContributionMainView:resetAddCutImageBtnVisableAndPos()
  if self.widgets.m_contentAddCutImageBtn then
    local initLeft = 220
    local orignPos = self.widgets.m_contentAddCutImageBtn:getPosition()
    local showNum = self.widgets.m_contentCutImageList:getNumItems()
    self.widgets.m_contentAddCutImageBtn:setVisible(showNum < self.cutImageMax)
    if showNum < self.cutImageMax then
      local x = initLeft + showNum * 215
      self.widgets.m_contentAddCutImageBtn:setPosition(x, orignPos.y)
    end
  end
end

function raceContributionMainView:showCutImage(index, item, picUrl)
  local pic = item:getChild("pic")
  if pic then
    pic:setIcon("ui://RaceSystem/img_bd_black50")
  end
  local deleteBtn = item:getChild("deleteBtn")
  if deleteBtn then
    if deleteBtn.click_cb_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(deleteBtn, deleteBtn.click_cb_key)
      deleteBtn.click_cb_key = nil
    end
    deleteBtn.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(deleteBtn, UIEventType_Click, function(obj, context)
      self.widgets.m_contentCutImageList:removeChildToPool(item)
      table.remove(self.cutImageUrls, index)
      self:resetAddCutImageBtnVisableAndPos()
    end)
  end
end

function raceContributionMainView:addCutImage()
  local function callback(picname)
    if picname then
      table.insert(self.cutImageUrls, picname)
      
      local item = self.widgets.m_contentCutImageList:addItemFromPool()
      self:showCutImage(#self.cutImageUrls, item, picname)
    end
  end
  
  gRaceSystemInterface:AddCoverPicture(callback, self)
end

function raceContributionMainView:joinMacthWork()
  local qq = self.widgets.contentQqImput:getText()
  if qq == "" then
    ShowGameTips("qq\228\184\141\232\131\189\228\184\186\231\169\186")
    return
  end
  if #self.cutImageUrls == 0 then
    ShowGameTips("\228\189\156\229\147\129\230\136\170\229\155\190\228\184\141\232\131\189\228\184\186\231\169\186")
    return
  end
  local param = {
    user = {qq = qq},
    works = {
      name = self.selectWork.name,
      wid = self.selectWork.id,
      cover = self.selectWork.cover,
      imgs = table.concat(self.cutImageUrls, ",")
    }
  }
  
  local function callback(ret)
    if not ret or ret.code == ErrorCode.OK then
    else
      ShowGameTips(ret.msg)
    end
  end
  
  GetInst("RaceSystemServer"):Contribute(self.uiData.raceId, param, callback)
end
