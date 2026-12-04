local NewbieMapCreateCtrl = Class("NewbieMapCreateCtrl", ClassList.UIBaseCtrl)

function NewbieMapCreateCtrl:Create(params)
  return ClassList.NewbieMapCreateCtrl.new(params)
end

function NewbieMapCreateCtrl:Init(params)
  self.super:Init(params)
  Log("=======NewbieMapCreateCtrl:Init()=======")
  self.define.helpCfg = {
    {
      pageDesc = GetS(100683),
      images = {
        "ui/mobile/texture0/bigtex/img_play_adv.png",
        "ui/mobile/texture0/bigtex/img_play_create.png",
        "ui/mobile/texture0/bigtex/img_play_develop.png"
      },
      sgs = {
        "board_mode_orange",
        "board_mode_blue",
        "board_mode_violet"
      },
      text = {
        {
          GetS(3005),
          GetS(100684),
          GetS(100685)
        },
        {
          GetS(3006),
          GetS(100686),
          GetS(100687)
        },
        {
          GetS(6303),
          GetS(100688),
          GetS(100689),
          GetS(100687)
        }
      }
    },
    {
      capBg = "ui/mobile/texture2/bigtex/img_capture_file1.png",
      pageDesc = GetS(100693),
      text = {
        {
          string.format(GetS(100690), 10),
          string.format(GetS(100691), DownArchiveMaxNum and DownArchiveMaxNum() or 50),
          GetS(100692)
        }
      },
      arrow = {
        w = 71,
        h = 71,
        angle = 180,
        aPY = 117,
        px = 10,
        py = 10
      }
    },
    {
      capBg = "ui/mobile/texture2/bigtex/img_capture_file2.png",
      pageDesc = GetS(100694),
      text = {
        {
          GetS(100695),
          GetS(100696),
          GetS(100697)
        }
      },
      arrow = {
        w = 170,
        h = 64,
        angle = 0,
        aPY = 0,
        px = 248,
        py = 127
      }
    }
  }
end

function NewbieMapCreateCtrl:Reset()
  self.super:Reset()
  self.model:Reset()
end

function NewbieMapCreateCtrl:Start()
end

function NewbieMapCreateCtrl:Refresh()
  self.super:Refresh()
  local curPageIndex = self.model:GetCurSelPageIndex()
  self:ShowPageByIndex(curPageIndex)
  self:ReportCreateMapStandData("GuidePage", "view")
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(true)
  end
end

function NewbieMapCreateCtrl:PrePage_OnClick()
  local curPageIndex = self.model:GetCurSelPageIndex()
  curPageIndex = curPageIndex - 1
  if curPageIndex <= 1 then
    curPageIndex = 1
  end
  self.model:SetCurSelPageIndex(curPageIndex)
  self:ShowPageByIndex(curPageIndex)
  self:ReportCreateMapStandData("LastPage", "click")
end

function NewbieMapCreateCtrl:NextPage_OnClick()
  local totalPageNum = #self.define.helpCfg
  local curPageIndex = self.model:GetCurSelPageIndex()
  curPageIndex = curPageIndex + 1
  if totalPageNum <= curPageIndex then
    curPageIndex = totalPageNum
  end
  self.model:SetCurSelPageIndex(curPageIndex)
  self:ShowPageByIndex(curPageIndex)
  self:ReportCreateMapStandData("NextPage", "click")
end

function NewbieMapCreateCtrl:ShowPageByIndex(index)
  local curPageIndex = index
  local totalPageNum = #self.define.helpCfg
  if curPageIndex == 1 then
    self.view:RefreshLeftBtShow(false)
    self.view:RefreshRightBtShow(true)
    self.view:RefreshSureBtShow(false)
    self:ReportCreateMapStandData("NextPage", "view")
  elseif curPageIndex == totalPageNum then
    self.view:RefreshLeftBtShow(true)
    self.view:RefreshRightBtShow(false)
    self.view:RefreshSureBtShow(true)
    self:ReportCreateMapStandData("LastPage", "view")
    self:ReportCreateMapStandData("GotIt", "view")
  else
    self.view:RefreshLeftBtShow(true)
    self.view:RefreshRightBtShow(true)
    self.view:RefreshSureBtShow(false)
    self:ReportCreateMapStandData("NextPage", "view")
  end
  self.view:RefreshIndexViewShow(curPageIndex)
  self.view:RefreshMainContent(self.define.helpCfg[curPageIndex])
  self.view:RefreshPageNum(curPageIndex, totalPageNum)
end

function NewbieMapCreateCtrl:MapCreateSure_Click()
  GetInst("UIManager"):Close("NewbieMapCreate")
  GetInst("UIManager"):resetPathLoadState("NewbieMapCreate")
  GetInst("UIManager"):DelCtrl("NewbieMapCreate")
  self:ReportCreateMapStandData("GotIt", "click")
  NewbieGuideManager:SetGuideFinishFlag(NewbieGuideManager.GUIDE_FLAG_CREATE_MAP, true)
  NewbieGuideManager:SetGuideFlagByPos(NewbieGuideManager.GUIDE_FLAG_CREATE_MAP)
  if ClientCurGame and ClientCurGame:isInGame() then
    ClientCurGame:setOperateUI(false)
  end
end

function NewbieMapCreateCtrl:ReportCreateMapStandData(oID, evCode)
  standReportEvent("3901", "NEWPLAYER_GUIDE_CREATEMAP", oID, evCode)
end
