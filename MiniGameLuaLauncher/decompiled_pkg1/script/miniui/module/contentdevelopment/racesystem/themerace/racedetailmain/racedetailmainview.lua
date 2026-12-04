local raceDetailMainView = Class("raceDetailMainView", ClassList.UIBaseView)

function raceDetailMainView:Create(param)
  return ClassList.raceDetailMainView.new(param)
end

function raceDetailMainView:Init(param)
  self.super:Init(param)
  self.root = param.root
  if self.root then
    self.root:SetFrameStrata(FS_MEDIUM)
    self.root:makeFullScreen()
    self.root:addRelation(GetInst("MiniUISceneMgr"):getCurrentSceneRootNode(), Size_RelationType)
  end
  self.RaceStatusEnum = {
    noBegin = 6,
    contribute = 1,
    judge = 2,
    racing = 3,
    over = 4
  }
  self.uiData = nil
  self.worksData = nil
  self.tabState = -1
  self.sortType = "normal"
  self.curPage = 1
  self.perPageCount = 20
  self.total = 0
  self.isGainPrizeWork = false
  self.fourName = "\228\188\152\231\167\128\229\165\150"
end

function raceDetailMainView:InitView()
  self.sortTypeName = {
    "\231\187\188\229\144\136",
    "\230\156\128\229\164\154\228\184\139\232\189\189",
    "\230\156\128\230\150\176\228\184\138\228\188\160"
  }
  self.raceTypeText = {"\229\156\176\229\155\190", "\232\181\132\230\186\144"}
  self.raceStateText = {
    {status = 6, txt = "\233\162\132\231\186\166\228\184\173"},
    {status = 1, txt = "\230\138\149\231\168\191\228\184\173"},
    {
      status = 2,
      txt = "\229\133\165\229\155\180\232\175\132\229\174\161\228\184\173"
    },
    {status = 3, txt = "\229\134\179\232\181\155\228\184\173"},
    {status = 4, txt = "\229\183\178\231\187\147\230\157\159"}
  }
  self.tabBtnName = {
    "\232\181\155\228\186\139\232\167\132\229\136\153",
    "\230\138\149\231\168\191\228\189\156\229\147\129",
    "\229\133\165\229\155\180\228\189\156\229\147\129",
    "\232\142\183\229\165\150\228\189\156\229\147\129"
  }
  self.rankPriceText = {
    "\228\184\128",
    "\228\186\140",
    "\228\184\137",
    "\229\155\155",
    "\228\186\148",
    "\229\133\173",
    "\228\184\131",
    "\229\133\171",
    "\228\185\157",
    "\229\141\129"
  }
  self.stateBtnNameTxt = {
    "\230\136\145\232\166\129\233\162\132\231\186\166",
    "\230\136\145\232\166\129\230\138\149\231\168\191",
    "\231\188\150\232\190\145\230\138\149\231\168\191"
  }
  self.workRankText = "\231\172\172{n}\229\144\141"
  self.showType = {default = 1, config = 2}
  if self.widgets.m_worskList then
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.m_worskList, UIEventType_PullDownRelease, function(obj, context)
      self:onPullDownToRefresh()
    end)
    GetInst("MiniUIEventDispatcher"):addEventListener(self.widgets.m_worskList, UIEventType_PullUpRelease, function(obj, context)
      self:onPullUpToRefresh()
    end)
  end
end

function raceDetailMainView:RefreshList(IncomingData)
  self.uiData = {
    categoryId = 5,
    type = 1,
    id = 1,
    status = 4,
    name = "\229\155\189\229\174\157\229\164\141\229\136\187\232\174\161\229\136\146-\229\187\186\231\173\145\231\175\135",
    cover = "",
    applyed = true,
    contributed = false,
    showType = 1,
    startTime = 1258121,
    endTime = 1298121,
    contributeStartTime = 1258121,
    contributeEndTime = 1298121,
    reviewStartTime = 1258121,
    reviewEndTime = 1298121,
    finalsStartTime = 1258121,
    finalsEndTime = 1298121,
    worksList = {
      typeData1 = {
        {
          wid = 1,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl1",
          workType = 1,
          workNick = "nickName1",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1411",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1500,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 2,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl2",
          workType = 1,
          workNick = "nickName2",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1412",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1580,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 3,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl3",
          workType = 1,
          workNick = "nickName3",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1413",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1600,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 4,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl4",
          workType = 1,
          workNick = "nickName4",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1414",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1800,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 5,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl5",
          workType = 1,
          workNick = "nickName5",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1415",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1550,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 6,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl6",
          workType = 1,
          workNick = "nickName6",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1416",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1750,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 7,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl7",
          workType = 1,
          workNick = "nickName7",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1417",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1850,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 8,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl8",
          workType = 1,
          workNick = "nickName8",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1418",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1900,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 9,
          cover = "\230\138\149\231\168\191\228\189\156\229\147\129imageUrl9",
          workType = 1,
          workNick = "nickName9",
          name = "\230\138\149\231\168\191\228\189\156\229\147\129\229\144\1419",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1950,
          costNum = 0,
          feeType = 1
        }
      },
      typeData2 = {
        {
          wid = 1,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl1",
          workType = 1,
          workNick = "nickName1",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1411",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1500,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 2,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl2",
          workType = 1,
          workNick = "nickName2",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1412",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1580,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 3,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl3",
          workType = 1,
          workNick = "nickName3",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1413",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1600,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 4,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl4",
          workType = 1,
          workNick = "nickName4",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1414",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1800,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 5,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl5",
          workType = 1,
          workNick = "nickName5",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1415",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1550,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 6,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl6",
          workType = 1,
          workNick = "nickName6",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1416",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1750,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 7,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl7",
          workType = 1,
          workNick = "nickName7",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1417",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1850,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 8,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl8",
          workType = 1,
          workNick = "nickName8",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1418",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1900,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 9,
          cover = "\229\133\165\229\155\180\228\189\156\229\147\129imageUrl9",
          workType = 1,
          workNick = "nickName9",
          name = "\229\133\165\229\155\180\228\189\156\229\147\129\229\144\1419",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1950,
          costNum = 10,
          feeType = 1
        }
      },
      typeData3 = {
        {
          wid = 1,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl1",
          workType = 1,
          workNick = "nickName1",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1411",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1500,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 2,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl2",
          workType = 1,
          workNick = "nickName2",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1412",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1580,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 3,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl3",
          workType = 1,
          workNick = "nickName3",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1413",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1600,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 4,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl4",
          workType = 1,
          workNick = "nickName4",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1414",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1800,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 5,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl5",
          workType = 1,
          workNick = "nickName5",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1415",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1550,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 6,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl6",
          workType = 1,
          workNick = "nickName6",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1416",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1750,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 7,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl7",
          workType = 1,
          workNick = "nickName7",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1417",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1850,
          costNum = 0,
          feeType = 1
        },
        {
          wid = 8,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl8",
          workType = 1,
          workNick = "nickName8",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1418",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1900,
          costNum = 10,
          feeType = 1
        },
        {
          wid = 9,
          cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl9",
          workType = 1,
          workNick = "nickName9",
          name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1419",
          downloads = "1.3",
          thmbUp = "1.3",
          updateTime = 1950,
          costNum = 10,
          feeType = 1
        }
      },
      typeData4 = {
        {
          {
            wid = 1,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl1",
            workType = 1,
            workNick = "nickName1",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1411",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1500,
            costNum = 10,
            feeType = 1
          },
          {
            wid = 2,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl2",
            workType = 1,
            workNick = "nickName2",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1412",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1580,
            costNum = 0,
            feeType = 1
          },
          {
            wid = 3,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl3",
            workType = 1,
            workNick = "nickName3",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1413",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1600,
            costNum = 10,
            feeType = 1
          }
        },
        {
          {
            wid = 4,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl4",
            workType = 1,
            workNick = "nickName4",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1414",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1800,
            costNum = 0,
            feeType = 1
          }
        },
        {
          {
            wid = 5,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl5",
            workType = 1,
            workNick = "nickName5",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1415",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1550,
            costNum = 10,
            feeType = 1
          },
          {
            wid = 6,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl6",
            workType = 1,
            workNick = "nickName6",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1416",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1750,
            costNum = 10,
            feeType = 1
          }
        },
        {
          {
            wid = 7,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl7",
            workType = 1,
            workNick = "nickName7",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1417",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1850,
            costNum = 0,
            feeType = 1
          },
          {
            wid = 8,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl8",
            workType = 1,
            workNick = "nickName8",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1418",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1900,
            costNum = 10,
            feeType = 1
          },
          {
            wid = 9,
            cover = "\232\142\183\229\165\150\228\189\156\229\147\129imageUrl9",
            workType = 1,
            workNick = "nickName9",
            name = "\232\142\183\229\165\150\228\189\156\229\147\129\229\144\1419",
            downloads = "1.3",
            thmbUp = "1.3",
            updateTime = 1950,
            costNum = 10,
            feeType = 1
          }
        }
      }
    }
  }
  self:InitUIByData()
end

function raceDetailMainView:InitUIByData()
  local imageUrl = self.uiData.cover
  local raceType = self.uiData.type
  local title = self.uiData.name
  local raceState = self.uiData.status
  local applyed = self.uiData.applyed
  local contributed = self.uiData.contributed
  self.widgets.m_imageLoader = self.root:getChild("m_imageLoader")
  if self.widgets.m_imageLoader then
    self.widgets.m_imageLoader:setIcon("ui://RaceSystem/img_bd_black50")
  end
  self.widgets.m_typeTxt = self.root:getChild("m_typeTxt")
  if self.widgets.m_typeTxt then
    self.widgets.m_typeTxt:setText(self.raceTypeText[raceType])
  end
  self.widgets.m_titleTxt = self.root:getChild("m_titleTxt")
  if self.widgets.m_titleTxt then
    self.widgets.m_titleTxt:setText(title)
  end
  self.widgets.m_stateTxt = self.root:getChild("m_stateTxt")
  if self.widgets.m_stateTxt then
    self.widgets.m_stateTxt:setText(self:getStateText(raceState))
  end
  self.widgets.m_stateBg = self.root:getChild("m_stateBg")
  if self.widgets.m_stateBg then
    local txtSize = self.widgets.m_stateTxt:getSize()
    local w = txtSize.width + 20
    local h = 28
    self.widgets.m_stateBg:setSize(w, h)
  end
  self.widgets.m_timeTxt = self.root:getChild("m_timeTxt")
  if self.widgets.m_timeTxt then
    local txt = self:getStateTimeText()
    self.widgets.m_timeTxt:setText(txt)
  end
  self.widgets.m_worksLayer = self.root:getChild("m_worksLayer")
  if self.widgets.m_worksLayer then
  end
  self.widgets.m_noticetip = self.root:getChild("m_noticetip")
  if self.widgets.m_noticetip then
    self.widgets.m_noticetip:setVisible(false)
  end
  if self.widgets.m_dropMenu then
    local dropDown = self.widgets.m_dropMenu:getDropdown()
    local list = dropDown:getChild("list")
    list:setNumItems(3)
    self.widgets.m_dropMenu.items = self.sortTypeName
    local tabBtn = list:getChildAt(0)
    if tabBtn then
      tabBtn:setSelected(true)
    end
  end
  if self.widgets.m_ctrBtn then
    if raceState == self.RaceStatusEnum.noBegin then
      self.widgets.m_ctrBtn:setTitle(self.stateBtnNameTxt[1])
      if not applyed then
        self.widgets.m_ctrBtn:setTouchable(false)
        self.widgets.m_ctrBtn:setGrayed(true)
      end
    elseif raceState == self.RaceStatusEnum.contribute then
      if not contributed then
        self.widgets.m_ctrBtn:setTitle(self.stateBtnNameTxt[2])
      else
        self.widgets.m_ctrBtn:setTitle(self.stateBtnNameTxt[3])
      end
    end
  end
  if self.widgets.m_tabBtnList then
    local nums = 1
    if raceState == self.RaceStatusEnum.contribute or raceState == self.RaceStatusEnum.judge then
      nums = 2
    elseif raceState == self.RaceStatusEnum.racing or raceState == self.RaceStatusEnum.over then
      nums = 3
    end
    self.widgets.m_tabBtnList:setNumItems(nums)
    for i = 1, nums do
      local tabBtn = self.widgets.m_tabBtnList:getChildAt(i - 1)
      if i <= 2 then
        tabBtn:setText(self.tabBtnName[i])
      elseif raceState == self.RaceStatusEnum.racing then
        tabBtn:setText(self.tabBtnName[3])
      elseif raceState == self.RaceStatusEnum.over then
        tabBtn:setText(self.tabBtnName[4])
      end
      if nums <= 2 and i == 1 or nums == 3 and i == 3 then
        tabBtn:setSelected(true)
        self:tabListBtnSelect()
      end
      GetInst("MiniUIEventDispatcher"):addEventListener(tabBtn, UIEventType_Click, function(obj, context)
        self.worksData = nil
        self:tabListBtnSelect()
        self:touchTabBtn(i, raceState)
      end)
    end
  end
  if self.widgets.m_worskList then
    if raceType == 2 then
      self.widgets.m_worskList:setDefaultItem("ui://8u2qfftmc3xj1p")
      self.widgets.m_worskList:setColumnGap(20)
      self.widgets.m_worskList:setLineGap(12)
    end
    self.worksData = nil
    if raceState == self.RaceStatusEnum.racing or raceState == self.RaceStatusEnum.over then
      self:touchTabBtn(3, raceState)
    else
      self:touchTabBtn(1, raceState)
    end
  end
end

function raceDetailMainView:touchTabBtn(tabIndex, raceState)
  local isShowConfig = self.uiData.showType == self.showType.config
  self.isGainPrizeWork = tabIndex == 3 and raceState == self.RaceStatusEnum.over
  self.widgets.m_worksLayer:setVisible(self.isGainPrizeWork and isShowConfig)
  local isHide = tabIndex == 1 or self.isGainPrizeWork and isShowConfig
  self.widgets.m_worskList:setVisible(not isHide)
  self.widgets.m_noticetip:setVisible(raceState == self.RaceStatusEnum.judge and tabIndex == 3)
  self.widgets.m_dropMenu:setVisible(not isHide)
  self:gainWorksData(tabIndex, raceState, isShowConfig)
end

function raceDetailMainView:gainWorksData(tabIndex, raceState, isShowConfig)
  if tabIndex == 1 then
  elseif tabIndex == 2 then
    if raceType == 1 then
    elseif raceType == 2 then
    end
    self.worksData = self.uiData.worksList.typeData1
  elseif tabIndex == 3 then
    if raceState == self.RaceStatusEnum.racing then
      self.worksData = self.uiData.worksList.typeData2
    elseif raceState == self.RaceStatusEnum.over then
      if self.uiData.showType == self.showType.config then
        self.worksData = self.uiData.worksList.typeData4
      else
        self.worksData = self.uiData.worksList.typeData3
      end
    end
  end
  local showData = table.clone(self.worksData)
  if showData then
    if self.isGainPrizeWork and isShowConfig then
      self:showConfigViewByData(showData)
    else
      self.widgets.m_worskList:setNumItems(#showData)
      for index, value in ipairs(showData) do
        local item = self.widgets.m_worskList:getChildAt(index - 1)
        self:showViewByData(item, index, value)
      end
    end
  end
end

function raceDetailMainView:reqWorksData()
  local raceId = self.uiData.id
  local raceType = self.uiData.type
  local raceState = self.uiData.status
  
  local function callback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if ret.data then
          local showData
          if raceState == self.RaceStatusEnum.over then
            if ret.data.top then
              self.fourName = ""
              showData = {}
              if ret.data.top.champion then
                table.insert(showData, ret.data.top.champion)
              end
              if ret.data.top.second then
                table.insert(showData, ret.data.top.second)
              end
              if ret.data.top.third then
                table.insert(showData, ret.data.top.third)
              end
              if ret.data.awardList then
                self.fourName = ret.data.awardList.name
                if ret.data.awardList.worksVoList then
                  table.insert(showData, ret.data.awardList.worksVoList)
                end
              end
              self:showConfigViewByData(showData)
            else
              showData = ret.data.worksList
            end
          elseif ret.data.worksVoList then
            showData = ret.data.worksVoList
          end
          self.widgets.m_worskList:setNumItems(#showData)
          for index, value in ipairs(showData) do
            local item = self.widgets.m_worskList:getChildAt(index - 1)
            self:showViewByData(item, index, value)
          end
        end
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  if self.tabState == 0 or self.tabState == 1 then
    GetInst("RaceSystemServer"):GetRankWorks(raceType, self.sortType, self.curPage, self.perPageCount, self.tabState, callback)
  elseif self.tabState == 2 then
    GetInst("RaceSystemServer"):GetHonor(raceId, callback)
  end
end

function raceDetailMainView:showViewByData(item, i, val)
  local raceType = self.uiData.type
  local raceState = self.uiData.status
  local workId = val.wid
  local imageUrl = val.cover
  local workNick = val.workNick
  local title = val.name
  local downNum = val.downloads
  local likesNum = val.thmbUp
  local costNum = val.costNum
  local feeType = val.feeType
  local imageLoader = item:getChild("imageLoader")
  if imageLoader then
    imageLoader:setIcon("ui://RaceSystem/img_bd_black50")
  end
  local rankTip = item:getChild("rankTip")
  if rankTip then
    rankTip:setVisible(self.isGainPrizeWork)
    if self.isGainPrizeWork then
      local c1 = rankTip:getController("c1")
      c1:setSelectedIndex(3 < i and 3 or i - 1)
      local rankTxt = rankTip:getChild("rankTxt")
      if rankTxt then
        local str = string.gsub(self.workRankText, "{n}", tostring(i))
        rankTxt:setText(str)
      end
    end
  end
  local nickTxt = item:getChild("nickTxt")
  if nickTxt then
    nickTxt:setText(workNick)
  end
  local titleTxt = item:getChild("titleTxt")
  if titleTxt then
    titleTxt:setText(title)
  end
  local downNumTxt = item:getChild("downNumTxt")
  if downNumTxt then
    downNumTxt:setText(downNum .. "\228\184\135")
  end
  local likesTxt = item:getChild("likesTxt")
  if likesTxt then
    likesTxt:setText(likesNum .. "\228\184\135")
  end
  local buyBtn = item:getChild("buyBtn")
  if buyBtn then
    buyBtn:setVisible(raceType == 7 and costNum ~= 0)
    buyBtn:setTitle("" .. costNum)
    local icon_coin = buyBtn:getChild("icon_coin")
    if icon_coin then
      icon_coin:setVisible(feeType == 2)
    end
    local icon_bean = buyBtn:getChild("icon_bean")
    if icon_bean then
      icon_bean:setVisible(feeType == 1)
    end
    if buyBtn.click_cb_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(buyBtn, buyBtn.click_cb_key)
      buyBtn.click_cb_key = nil
    end
    buyBtn.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(stateBtn, UIEventType_Click, function(obj, context)
    end)
  end
  local downBtn = item:getChild("downBtn")
  if downBtn then
    downBtn:setVisible(raceType == 8 or raceType == 7 and costNum == 0)
    if downBtn.click_cb_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(downBtn, downBtn.click_cb_key)
      downBtn.click_cb_key = nil
    end
    downBtn.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(stateBtn, UIEventType_Click, function(obj, context)
    end)
  end
  local shareBtn = item:getChild("shareBtn")
  if shareBtn then
    shareBtn:setVisible(false)
    if shareBtn.click_cb_key then
      GetInst("MiniUIEventDispatcher"):removeEventListener(shareBtn, shareBtn.click_cb_key)
      shareBtn.click_cb_key = nil
    end
    shareBtn.click_cb_key = GetInst("MiniUIEventDispatcher"):addEventListener(stateBtn, UIEventType_Click, function(obj, context)
    end)
  end
end

function raceDetailMainView:showConfigViewByData(showData)
  local raceType = self.uiData.type
  local startPos = {x = 0, y = 0}
  local worksItemSize
  local space = {
    w = self.widgets.m_worskList:getColumnGap(),
    h = self.widgets.m_worskList:getLineGap()
  }
  local nextPos = {
    x = startPos.x,
    y = startPos.y
  }
  for rank, value in ipairs(showData) do
    if index ~= 1 then
      nextPos.y = nextPos.y + worksItemSize.height + space.h
    end
    local rankText = UIPackage:createObject("RaceSystem", "rankText")
    if rankText then
      local txt = rankText:getChild("rankTxt")
      txt:setText(rank <= 3 and self.rankPriceText[rank] .. "\231\173\137\229\165\150" or self.fourName)
      self.widgets.m_worksLayer:addChild(rankText)
      rankText:setPosition(startPos.x + 16, nextPos.y)
      nextPos.x = startPos.x
      nextPos.y = nextPos.y + rankText:getSize().height
    end
    for i, val in ipairs(value) do
      local item = raceType == 1 and UIPackage:createObject("RaceSystem", "worksItem") or UIPackage:createObject("RaceSystem", "worksItem1")
      if item then
        worksItemSize = worksItemSize or item:getSize()
        self.widgets.m_worksLayer:addChild(item)
        item:setPosition(nextPos.x, nextPos.y)
        if nextPos.x == startPos.x then
          nextPos.x = nextPos.x + worksItemSize.width + space.w
        else
          nextPos.x = startPos.x
        end
        self:showViewByData(item, index, value)
      end
    end
  end
end

function raceDetailMainView:setSortDataByChooseIndex(sortType)
  local showData = table.clone(self.worksData)
  if showData then
    if sortType == 0 then
    elseif sortType == 1 then
      table.sort(showData, function(a, b)
        return a.downloads > b.downloads
      end)
    elseif sortType == 2 then
      table.sort(showData, function(a, b)
        return a.updateTime > b.updateTime
      end)
    end
    self.widgets.m_worskList:setNumItems(#showData)
    for index, value in ipairs(showData) do
      local item = self.widgets.m_worskList:getChildAt(index - 1)
      self:showViewByData(item, index, value)
    end
  end
end

function raceDetailMainView:tabListBtnSelect()
  if self.widgets.m_tabBtnList then
    local nums = self.widgets.m_tabBtnList:getNumItems()
    for i = 1, nums do
      local btn = self.widgets.m_tabBtnList:getChildAt(i - 1)
      if btn:isSelected() then
        btn:setTitleFontSize(20)
        btn:setTitleColor({
          r = 61,
          g = 69,
          b = 70
        })
      else
        btn:setTitleFontSize(18)
        btn:setTitleColor({
          r = 191,
          g = 228,
          b = 227
        })
      end
    end
  end
end

function raceDetailMainView:getStateText(raceState)
  for key, value in pairs(self.raceStateText) do
    if value.status == raceState then
      return value.txt
    end
  end
  return ""
end

function raceDetailMainView:getStateTimeText()
  local raceState = self.uiData.status
  if raceState ~= self.RaceStatusEnum.over then
    local startTime = -1
    local endTime = -1
    if raceState == self.RaceStatusEnum.noBegin then
      startTime = self.uiData.startTime
      endTime = self.uiData.endTime
    elseif raceState == self.RaceStatusEnum.contribute then
      startTime = self.uiData.contributeStartTime
      endTime = self.uiData.contributeEndTime
    elseif raceState == self.RaceStatusEnum.judge then
      startTime = self.uiData.reviewStartTime
      endTime = self.uiData.reviewEndTime
    elseif raceState == self.RaceStatusEnum.racing then
      startTime = self.uiData.finalsStartTime
      endTime = self.uiData.finalsEndTime
    end
    local startTb = FormatUnixTime2Date(startTime)
    local endTb = FormatUnixTime2Date(endTime)
    if startTb and endTb then
      return tostring(startTb.year) .. "-" .. tostring(startTb.month) .. "-" .. tostring(startTb.day) .. " ~ " .. tostring(endTb.year) .. "-" .. tostring(endTb.month) .. "-" .. tostring(endTb.day)
    end
  end
  return ""
end

function raceDetailMainView:contributeWork()
  local raceName = self.uiData.name
  local raceId = self.uiData.id
  local raceType = self.uiData.type
  local contributed = self.uiData.contributed
  local isEditContribute = not contributed
  local uiData = {raceId = raceId, raceName = raceName}
  
  local function editCallback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if ret.data then
          uiData.editData = ret.data
          GetInst("MiniUIManager"):OpenUI("raceContributionMain", "miniui/miniworld/RaceSystem", "raceContributionMainAutoGen", uiData)
        end
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  local function worksCallback(ret)
    if ret then
      if ret.code == ErrorCode.OK then
        if ret.data and #ret.data > 0 then
          uiData.worksList = ret.data
          if contributed then
          else
            GetInst("MiniUIManager"):OpenUI("raceContributionMain", "miniui/miniworld/RaceSystem", "raceContributionMainAutoGen", uiData)
          end
        else
        end
      else
        ShowGameTips(ret.msg)
      end
    end
  end
  
  if raceType == 7 then
    GetInst("RaceSystemServer"):GetEventResouce(raceId, worksCallback)
  elseif raceType == 8 then
    GetInst("RaceSystemServer"):GetEventMap(raceId, worksCallback)
  end
end

function raceDetailMainView:onPullDownToRefresh()
end

function raceDetailMainView:onPullUpToRefresh()
end
