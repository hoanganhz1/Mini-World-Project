local MaterialLibFirstPageView = Class("MaterialLibFirstPageView", ClassList.UIBaseView)

function MaterialLibFirstPageView:Create(param)
  return ClassList.MaterialLibFirstPageView.new(param)
end

function MaterialLibFirstPageView:Init()
  self.adFrameTex = getglobal("MaterialLibFirstPageListTopLoopTex")
  self.adTitle = getglobal("MaterialLibFirstPageListTopLoopTitle")
  self.mainListFrame = getglobal("MaterialLibFirstPageList")
  self.mainListFramePlane = getglobal("MaterialLibFirstPageListPlane")
  self.choice = {}
  self.choice.boxui = "MaterialLibFirstPageListBottomChoiceBox"
  self.choice.box = getglobal(self.choice.boxui)
  self.choice.itemlist = {}
  self:CreateChoiceItem()
end

function MaterialLibFirstPageView:CreateChoiceItem()
  local count = self.define.choiceItemCount
  for i = 1, count do
    local frameUI = self.choice.boxui
    local template = "MaterialLibItemBtn"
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

function MaterialLibFirstPageView:SetPic(picPath, picUrl, title)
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

function MaterialLibFirstPageView:SetADPic(index, picPath, picUrl, title)
  if not gFunc_isStdioDirExist("data/http/resource/") then
    gFunc_makeStdioDir("data/http/resource/")
  end
  if index and picPath and picUrl then
    local ui = "MaterialLibFirstPageListTopStaticBox" .. index .. "Tex"
    local titleObj = getglobal("MaterialLibFirstPageListTopStaticBox" .. index .. "Title")
    titleObj:SetText(title)
    DownloadThumbnail({picUrl}, picPath, ui)
  end
end

function MaterialLibFirstPageView:UpdateChoiceList(choiceList)
  for i = 1, #self.choice.itemlist do
    local node = self.choice.itemlist[i]
    if i <= #choiceList then
      node.item:Show()
      local param = {}
      param.id = choiceList[i]
      GetInst("UIManager"):GetCtrl("MaterialLib"):RefreshItem(node.item, param)
    else
      node.item:Hide()
    end
  end
  self:UpdateLayut()
end

function MaterialLibFirstPageView:UpdateLayut()
  self.choice.box:UpdateLayout()
end

function MaterialLibFirstPageView:GotoTop()
  self.mainListFrame:resetOffsetPos()
end

function MaterialLibFirstPageView:GetItemByIndex(index)
  return self.choice.itemlist[index].item
end
