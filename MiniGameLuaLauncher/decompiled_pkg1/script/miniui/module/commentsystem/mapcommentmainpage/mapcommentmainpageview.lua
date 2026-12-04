local MapCommentMainPageView = Class("MapCommentMainPageView", ClassList.UIBaseView)

function MapCommentMainPageView:Create(param)
  return ClassList.MapCommentMainPageView.new(param)
end

function MapCommentMainPageView:Init(param)
  self.super:Init(param)
  self.filePath = {}
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(1001)
  self.root:makeFullScreen()
  self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  self.root:SetFrameLevel(1001)
end

function MapCommentMainPageView:Start()
  self.list = self.root:getChild("list")
  self.mapTop = self.list:getChildAt(0)
  self.image = self.mapTop:getChild("mapImage")
  self.imageList = self.image:getChild("list")
  self.introduce = self.mapTop:getChildByPath("mapIntroduce.text")
  self.input = self.root:getChild("input")
  self.picNum = 1
  self.owid = 0
end

function MapCommentMainPageView:SetPic(CurArchiveMap, MapService)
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
    if map and map.intropics and next(map.intropics) then
      CarouselNums = #map.intropics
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
      if GetInst("MiniUIManager"):IsShown("MapCommentMainPage") then
        if not userdata or userdata.owid ~= GetInst("MiniUIManager"):GetCtrl("MapCommentMainPage").model:GetCurrWorldId() then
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
          local worldInfo = AccountManager:findWorldDesc(userdata.owid)
          if worldInfo then
            local isMyUnUpload = GetInst("lobbyDataManager"):IsMyOwnUploadedMapArchive(worldInfo)
            if isMyUnUpload then
              local localSnapShotPngPath = string.format("data/w%s/thumb.png_", worldInfo.worldid)
              if not getglobal("MiniWorksFrame"):IsShown() and gFunc_isStdioFileExist(localSnapShotPngPath) then
                self.filePath[index] = localSnapShotPngPath
              else
                self.filePath[index] = "ui/snap_empty.png"
              end
            else
              self.filePath[index] = "ui/snap_empty.png"
            end
          else
            self.filePath[index] = "ui/snap_empty.png"
          end
        end
        self:RefreshPic()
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
      }, i, callback)
    end
    self:RefreshPic()
  end
end

function MapCommentMainPageView:SetDetails()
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

function MapCommentMainPageView:ResetView()
  self.list:getScrollPane():scrollTop()
end

function MapCommentMainPageView:PicScrollTo(index)
  self.imageList:scrollToView(index, true)
end

function MapCommentMainPageView:RenderPicItem(node, index)
  local image = node:getChild("image")
  local filePath = self.filePath[index]
  local tips = node:getChild("tips")
  tips:setVisible(false)
  if multiGameFeatureMgr:CheckMapUseCurrent(self.owid) then
    multiGameFeatureMgr:SetFeatureCustomImg(image, multiGameFeatureMgr.currentOpenRoomInfo)
    return
  end
  if multiGameManager:GetCurrentMapUrl(self.owid) then
    multiGameManager:DownLoadMapByUrlOldImg(image, multiGameManager:GetCurrentMapUrl(self.owid))
    return
  end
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

function MapCommentMainPageView:RefreshPic()
  self.imageList:setNumItems(self.picNum)
end

function MapCommentMainPageView:ClearPic()
  self.filePath = {}
  self.imageList:setNumItems(0)
  self:SetCurSelect(0)
end

function MapCommentMainPageView:GetCurSelect()
  local con = self.image:getController("c1")
  return con:getSelectedIndex()
end

function MapCommentMainPageView:SetCurSelect(index)
  local con = self.image:getController("c1")
  if index == con:getSelectedIndex() then
    return
  end
  con:setSelectedIndex(index)
end
