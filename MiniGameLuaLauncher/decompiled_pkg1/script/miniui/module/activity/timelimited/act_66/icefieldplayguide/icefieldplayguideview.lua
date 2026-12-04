local IceFieldPlayGuideView = Class("IceFieldPlayGuideView", ClassList.UIBaseView)

function IceFieldPlayGuideView:Create(param)
  return ClassList.IceFieldPlayGuideView.new(param)
end

function IceFieldPlayGuideView:Init(param)
  self.super:Init(param)
  self.maxBtnNum = 10
end

function IceFieldPlayGuideView:InitView()
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
end

function IceFieldPlayGuideView:SetTitle(title)
  self.widgets.lblTitle:setText(title)
end

function IceFieldPlayGuideView:SetDesc(desc)
  self.widgets.lblDesc:setText(desc)
end

function IceFieldPlayGuideView:SetTips(tips)
  self.widgets.lblTips:setText(tips)
end

function IceFieldPlayGuideView:UpdateImageList(num)
end

function IceFieldPlayGuideView:SetPic(pathList, MapService, ThumbnailSelecteFn)
  if pathList and next(pathList) then
    local mapGather = self.widgets.mapImageGather
    local btChild
    local CarouselNums = #pathList
    local btnVisible = mapGather:getController("btnVisible")
    if CarouselNums == 1 then
      btnVisible:setSelectedIndex(0)
    else
      btnVisible:setSelectedIndex(1)
      for i = 1, CarouselNums do
        btChild = mapGather:getChild("n" .. i)
        if btChild then
          btChild:setVisible(true)
          btChild:setCustomData(i)
        end
      end
      for i = CarouselNums + 1, 10 do
        btChild = mapGather:getChild("n" .. i)
        if btChild then
          btChild:setVisible(false)
          btChild:setCustomData(i)
        end
      end
    end
    self.widgets.imageList:setVirtual()
    self.picNum = CarouselNums
    self:RefreshPic()
  end
end

function IceFieldPlayGuideView:PicScrollTo(index)
  self.widgets.imageList:scrollToView(index, false)
end

function IceFieldPlayGuideView:RenderPicItem(node, index, realFilePath)
  local image = node:getChild("image")
  if gFunc_isFileExist(realFilePath) then
    image:setURL(realFilePath)
  else
    image:setURL("ui/snap_empty.png")
  end
end

function IceFieldPlayGuideView:RefreshPic()
  self.widgets.imageList:setNumItems(self.picNum)
end

function IceFieldPlayGuideView:ClearPic()
  self.filePath = {}
  self.widgets.imageList:setNumItems(0)
  self:SetCurSelect(0)
end

function IceFieldPlayGuideView:GetCurSelect()
  local con = self.widgets.mapImageGather:getController("c1")
  return con:getSelectedIndex()
end

function IceFieldPlayGuideView:SetCurSelect(index)
  local con = self.widgets.mapImageGather:getController("c1")
  if index == con:getSelectedIndex() then
    return
  end
  if index > self.maxBtnNum - 1 then
    index = self.maxBtnNum - 1
  end
  con:setSelectedIndex(index)
end
