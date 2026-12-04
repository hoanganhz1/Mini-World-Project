local DailyPageNodeModel = Class("DailyPageNodeModel", ClassList.activityMainPageNodeModel)
local instance

function DailyPageNodeModel:GetInst()
  if instance == nil then
    instance = ClassList.DailyPageNodeModel.instance()
  end
  return instance
end

function DailyPageNodeModel:CreateDefineData()
  local define = {}
  local pageName = {
    LoginReward = {
      pageName = "LoginReward",
      standId = 1,
      pageCtrl = ClassList.dailyPageSignNodeCtrl,
      StringId = 3141
    },
    LuckSquare = {
      pageName = "LuckSquare",
      standId = 4,
      pageCtrl = ClassList.dailyPageLuckySquareNodeCtrl,
      StringId = 70658
    },
    GetMiniBeanReward = {
      pageName = "GetMiniBeanReward",
      standId = 2,
      pageCtrl = ClassList.dailyPageMiniBeansNodeCtrl,
      StringId = 3143
    },
    WeekendGift = {
      pageName = "WeekendGift",
      standId = 3,
      pageCtrl = ClassList.dailyPageWeekendGiftNodeCtrl,
      StringId = 75001
    },
    ActivationCodeReward = {
      pageName = "ActivationCodeReward",
      standId = 5,
      pageCtrl = ClassList.dailyPageCDKeyNodeCtrl,
      StringId = 273
    }
  }
  define.pageName = pageName
  define.pageInfo = {
    pageName.LoginReward,
    pageName.LuckSquare,
    pageName.GetMiniBeanReward,
    pageName.ActivationCodeReward,
    pageName.WeekendGift
  }
  define.pageInfo = self:SortShowBtn(define.pageInfo)
  return define
end

function DailyPageNodeModel:Refresh()
  self.define.pageInfo = {
    self.define.pageName.GetMiniBeanReward
  }
  self:SetPageShow(activity_home_patService:GetInst():getCanShowNewUI(), "LoginReward")
  self:SetPageShow(WeekendGift_CheckOpen(), "WeekendGift")
  self:SetPageShow(LuckSquare_CheckOpen(), "LuckSquare")
  self:SetPageShow(GetChannelConfig():isActivationCodeRewardEnabled(), "ActivationCodeReward")
  self.define.pageInfo = self:SortShowBtn(self.define.pageInfo)
end

function DailyPageNodeModel:SetPageShow(canShow, pageName)
  if canShow then
    table.insert(self.define.pageInfo, self.define.pageName[pageName])
  end
end

function DailyPageNodeModel:SortShowBtn(pageInfoTable)
  local retTable = {}
  if t_ActivityTypeBtnList then
    for _, btnCfg in ipairs(t_ActivityTypeBtnList) do
      for _, pageInfo in ipairs(pageInfoTable) do
        if pageInfo.pageName == btnCfg.Name then
          table.insert(retTable, pageInfo)
          break
        end
      end
    end
  else
    return pageInfoTable
  end
  return retTable
end

function DailyPageNodeModel:GetPageIndex(pageName)
  for i, v in ipairs(self.define.pageInfo) do
    if v.pageName == pageName then
      return i
    end
  end
  return -1
end
