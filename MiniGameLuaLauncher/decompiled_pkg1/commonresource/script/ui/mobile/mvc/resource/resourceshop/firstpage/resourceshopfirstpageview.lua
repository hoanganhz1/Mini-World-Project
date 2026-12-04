local ResourceShopFirstPageView = Class("ResourceShopFirstPageView", ClassList.UIBaseView)

function ResourceShopFirstPageView:Create(param)
  return ClassList.ResourceShopFirstPageView.new(param)
end

function ResourceShopFirstPageView:Init()
  self.adFrameTex = getglobal("ResourceShopFirstPageListTopLoopTex")
  self.adTitle = getglobal("ResourceShopFirstPageListTopLoopTitle")
  self.mainListFrame = getglobal("ResourceShopFirstPageList")
  self.mainListFramePlane = getglobal("ResourceShopFirstPageListPlane")
  self.choice = {}
  self.choice.boxui = "ResourceShopFirstPageListBottomChoiceBox"
  self.choice.box = getglobal(self.choice.boxui)
  self.choice.itemlist = {}
  self:CreateChoiceItem()
end

function ResourceShopFirstPageView:CreateChoiceItem()
  local count = self.define.choiceItemCount
  for i = 1, count do
    local frameUI = self.choice.boxui
    local template = "ResourceShopItemBtn"
    local itemName = frameUI .. "Item" .. i
    local item = UIFrameMgr:CreateFrameByTemplate("Button", itemName, template, frameUI)
    if item then
      local node = {}
      item:SetClientID(i)
      item:Hide()
      node.item = item
      table.insert(self.choice.itemlist, node)
    end
  end
end

function ResourceShopFirstPageView:SetPic(picPath, picUrl, title)
  if not gFunc_isStdioDirExist("data/http/resource/") then
    gFunc_makeStdioDir("data/http/resource/")
  end
  if picPath and picUrl then
    local tex = self.adFrameTex
    local ui = tex:GetName()
    self.adTitle:SetText(title)
    DownloadThumbnail({picUrl}, picPath, ui)
  end
end

function ResourceShopFirstPageView:SetADPic(index, picPath, picUrl, title)
  if not gFunc_isStdioDirExist("data/http/resource/") then
    gFunc_makeStdioDir("data/http/resource/")
  end
  if index and picPath and picUrl then
    local ui = "ResourceShopFirstPageListTopStaticBox" .. index .. "Tex"
    local titleObj = getglobal("ResourceShopFirstPageListTopStaticBox" .. index .. "Title")
    titleObj:SetText(title)
    DownloadThumbnail({picUrl}, picPath, ui)
  end
end

function ResourceShopFirstPageView:UpdateChoiceList(choiceList)
  for i = 1, #self.choice.itemlist do
    local node = self.choice.itemlist[i]
    if i <= #choiceList then
      node.item:Show()
      local param = {}
      param.id = choiceList[i]
      GetInst("UIManager"):GetCtrl("ResourceShop"):RefreshItem(node.item, param)
    else
      node.item:Hide()
    end
  end
  self:UpdateLayut()
end

function ResourceShopFirstPageView:UpdateLayut()
  self.choice.box:UpdateLayout()
end

function ResourceShopFirstPageView:GotoTop()
  self.mainListFrame:resetOffsetPos()
end

function ResourceShopFirstPageView:GetItemByIndex(index)
  return self.choice.itemlist[index].item
end
