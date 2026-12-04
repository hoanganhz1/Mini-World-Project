local MapCommentMainPageNewView = Class("MapCommentMainPageNewView", ClassList.UIBaseView)

function MapCommentMainPageNewView:Create(param)
  return ClassList.MapCommentMainPageNewView.new(param)
end

function MapCommentMainPageNewView:Init(param)
  self.super:Init(param)
  self.filePath = {}
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(1001)
end

function MapCommentMainPageNewView:Start()
  self.list = self.root:getChild("list")
  self.mapTop = self.list:getChildAt(0)
  self.image = self.mapTop:getChild("mapImage")
  self.imageList = self.image:getChild("list")
  self.introduce = self.mapTop:getChildByPath("mapIntroduce.text")
  self.input = self.root:getChild("input")
  self.picNum = 1
  self.owid = 0
end

function MapCommentMainPageNewView:SetPic(CurArchiveMap, MapService)
  if CurArchiveMap ~= nil then
    self.owid = CurArchiveMap.fromowid
    if self.owid <= 0 then
      self.owid = CurArchiveMap.worldid
    end
    local map = MapService
    map = map or mapservice.mapInfoCache[self.owid]
    map = map or mapservice.selfMapInfoList[self.owid]
    local mapGather = self.image
    local btChild
    local CarouselNums = 1
    if map and map.intropics then
      CarouselNums = #map.intropics + 1
    end
    local btnVisible = mapGather:getController("btnVisible")
    if CarouselNums == 1 then
      self.imageList:setVirtual()
      btnVisible:setSelectedIndex(0)
    else
      self.imageList:setVirtualAndLoop()
      btnVisible:setSelectedIndex(1)
      for i = 1, CarouselNums do
        btChild = mapGather:getChild("n" .. i)
        btChild:setVisible(true)
        btChild:setCustomData(i)
      end
      for i = CarouselNums + 1, 10 do
        btChild = mapGather:getChild("n" .. i)
        btChild:setVisible(false)
        btChild:setCustomData(i)
      end
    end
    self.picNum = CarouselNums
    
    local function callback(status, errcode, filepath, userdata)
      if GetInst("MiniUIManager"):IsShown("MapCommentMainPageNew") then
        if not userdata or userdata.owid ~= GetInst("MiniUIManager"):GetCtrl("MapCommentMainPageNew").model:GetCurrWorldId() then
          return
        end
        local index = userdata.pos
        if status == NewMiniWorksServiceDownloadStatus.downloadSucess then
          self.filePath[index] = filepath
        elseif status == NewMiniWorksServiceDownloadStatus.breakLaw then
          if errcode == NewMiniWorksServiceBreakLawReason.checking then
            self.filePath[index] = -1
          else
            self.filePath[index] = -2
          end
        elseif status == NewMiniWorksServiceDownloadStatus.ban then
          self.filePath[index] = -3
        else
          self.filePath[index] = "ui/snap_empty.png"
        end
        if self:GetCurSelect() == index then
          self:RefreshPic()
        end
      end
    end
    
    GetInst("NewMiniWorksService"):GetMapThumbnail(map, {
      pos = 1,
      owid = self.owid
    }, callback)
    for i = 2, CarouselNums do
      GetInst("NewMiniWorksService"):GetMapCarousel(map, {
        pos = i,
        owid = self.owid
      }, i - 1, callback)
    end
    self:RefreshPic()
  end
end

function MapCommentMainPageNewView:SetDetails()
  if CurArchiveMap ~= nil then
    if not CurArchiveMap.memo or CurArchiveMap.memo == "" then
      self.introduce:setText(GetS(1001023))
    else
      local text = CurArchiveMap.memo
      text = DefMgr:filterString(text)
      local resultText = string.gsub(text, "(#[RGBKYW][^#]+)", "%1#n")
      if string.find(resultText, "#[RGBKYW]") then
        resultText = resultText .. "#n"
      end
      resultText = string.gsub(resultText, "#n#n", "#n")
      resultText = string.gsub(resultText, "#n#n", "#n")
      resultText = string.gsub(resultText, "#n(#[rbPL])(.-)(#[RGBKYW])", "%1%2#n%3")
      resultText = GenerateUBBStr(resultText)
      self.introduce:setText(resultText)
    end
  end
end

function MapCommentMainPageNewView:ResetView()
  self.list:getScrollPane():scrollTop()
end

function MapCommentMainPageNewView:PicScrollTo(index)
  self.imageList:scrollToView(index, true)
end

function MapCommentMainPageNewView:RenderPicItem(node, index)
  local image = node:getChild("image")
  local filePath = self.filePath[index]
  local tips = node:getChild("tips")
  tips:setVisible(false)
  if filePath then
    if type(filePath) == "number" then
      tips:setVisible(true)
      if filePath == -1 then
        image:setURL("ui/snap_jubao.png")
        tips:setText(GetS(20309))
      elseif filePath == -2 then
        image:setURL("ui/snap_jubao.png")
        tips:setText(GetS(3635))
      elseif filePath == -3 then
        image:setURL("ui/snap_jubao.png")
        tips:setText(GetS(25237))
      else
        image:setURL("ui/snap_empty.png")
        tips:setText(GetS(25263))
      end
    elseif type(filePath) == "string" then
      if "ui/snap_empty.png" == filePath then
        tips:setText(GetS(25263))
        tips:setVisible(true)
      else
        tips:setVisible(false)
      end
      image:setURL(filePath)
      tips:setVisible(false)
    else
      image:setURL("ui/snap_empty.png")
      tips:setText(GetS(25263))
      tips:setVisible(true)
    end
  else
    image:setURL("ui/snap_empty.png")
    tips:setText(GetS(25263))
    tips:setVisible(true)
  end
end

function MapCommentMainPageNewView:RefreshPic()
  self.imageList:setNumItems(self.picNum)
end

function MapCommentMainPageNewView:ClearPic()
  self.filePath = {}
  self.imageList:setNumItems(0)
  self:SetCurSelect(0)
end

function MapCommentMainPageNewView:GetCurSelect()
  local con = self.image:getController("c1")
  return con:getSelectedIndex()
end

function MapCommentMainPageNewView:SetCurSelect(index)
  local con = self.image:getController("c1")
  if index == con:getSelectedIndex() then
    return
  end
  con:setSelectedIndex(index)
end

function MapCommentMainPageNewView:SetAligType(nType)
  local mapGather = self.image
  local frameVisible = mapGather:getController("frameVisible")
  if nType == 1 then
    frameVisible:setSelectedIndex(1)
    self.mapTop:getController("cIntervalBg"):setSelectedIndex(1)
  end
end

function MapCommentMainPageNewView:SetNodeVisible(bVisible)
  self.root:setVisible(bVisible)
end

function MapCommentMainPageNewView:ShowPlayerWorkSpaceInfo(bshow, info)
  local mapGather = self.image
  local workSpaceTag = mapGather:getChild("workSpaceTag")
  if not workSpaceTag then
    return
  end
  if not info or not info.name then
    bshow = false
  end
  if not bshow then
    workSpaceTag:setVisible(false)
  else
    workSpaceTag:setVisible(true)
    workSpaceTag:setText(string.format("%s", info.name))
  end
end
