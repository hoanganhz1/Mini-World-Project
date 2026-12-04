local MiniWorksPopupsCtrl = Class("MiniWorksPopupsCtrl", ClassList.UIBaseCtrl)

function MiniWorksPopupsCtrl:Create(param)
  return ClassList.MiniWorksPopupsCtrl.new(param)
end

function MiniWorksPopupsCtrl:Init(param)
  self.define.ShowRule = {
    Day = 1,
    Login = 2,
    Open = 3
  }
  self.define.Act = {Map = 1, Jupm = 2}
  self.define.picCount = 3
end

function MiniWorksPopupsCtrl:Start()
end

function MiniWorksPopupsCtrl:Refresh()
  self:ShowTips()
end

function MiniWorksPopupsCtrl:Reset()
end

function MiniWorksPopupsCtrl:ShowTips()
  if not self:isShowTips() then
    GetInst("UIManager"):Close("MiniWorksPopups")
    return
  end
  local config = self.model:GetByKey("tipsdata")
  self.view:InitTips(config)
  local lang = get_game_lang()
  local ID = config.ID
  local act = ""
  local picCount = 1
  for i = 1, self.define.picCount do
    local key = "act" .. i
    if config[key] and config[key].url then
      act = act .. config[key].url .. ","
      picCount = i
    end
  end
  statisticsGameEventNew(41300, lang, ID, picCount, act)
  
  local function callback(lang, act, ID, picCount)
    self:UploadEvent(lang, act, ID, picCount)
  end
  
  threadpool:work(callback, lang, ID, act, picCount)
end

function MiniWorksPopupsCtrl:isShowTips()
  local tipsdata = self.model:GetByKey("tipsdata")
  local popupsdata = self.model:GetByKey("popupsdata")
  if not tipsdata or tipsdata == {} then
    return false
  end
  if popupsdata and popupsdata.Map_push == 0 then
    return false
  end
  if not IsCheck_IPAndLangs(tipsdata) then
    return false
  end
  local isHavePic = false
  for i = 1, self.define.picCount do
    local pic = "pic" .. i .. "_url"
    if tipsdata[pic] then
      isHavePic = true
    end
  end
  if not isHavePic then
    return false
  end
  if popupsdata and popupsdata.rate then
    if self.define.ShowRule.Day == popupsdata.rate then
      local recordTime = getkv("MiniWorksPopups")
      local nowTime = AccountManager:getSvrTime()
      if recordTime then
        local recordData = os.date("*t", recordTime)
        local nowData = os.date("*t", nowTime)
        local recordString = recordData.year .. recordData.month .. recordData.day
        local nowString = nowData.year .. nowData.month .. nowData.day
        if recordString == nowString then
          return false
        end
      end
      setkv("MiniWorksPopups", nowTime)
      return true
    elseif self.define.ShowRule.Login == popupsdata.rate then
      local loginState = self.model:GetByKey("login")
      if loginState then
        self.model:SetByKey("login", false)
        return true
      end
      return false
    else
      return true
    end
  end
  return true
end

function MiniWorksPopupsCtrl:ShowPictureDetail()
  local tipsdata = self.model:GetByKey("tipsdata")
  local id = this:GetParentFrame():GetClientID()
  local key = "act" .. id
  if not tipsdata[key] then
    return
  end
  local act = tipsdata[key]
  local url = act.url
  if act.act == self.define.Act.Map then
    ShowMiniWorksMapDetailByMapID(url)
  else
    GetInst("UIManager"):Close("MiniWorksPopups")
    getglobal("MiniWorksFrame"):Hide()
    ShowMiniLobby()
    global_jump_ui(url)
  end
  local lang = get_game_lang()
  local ID = tipsdata.ID
  statisticsGameEventNew(41302, lang, ID, url, id)
  local eventTb = {}
  eventTb.standby1 = "GALLERY_POP_UP"
  local picurl = "pic" .. id .. "_url"
  eventTb.standby2 = tipsdata[picurl]
  eventTb.slot = id
  standReportEvent("52", "GALLERY_POP_UP", "Pic", "click", eventTb)
  standReportEvent("52", "GALLERY_POP_UP", "Button", "click", eventTb)
end

function MiniWorksPopupsCtrl:UploadEvent(lang, ID, act, picCount)
  while true do
    local picName = "MiniWorksPopupsTip" .. picCount .. "MainBtnBkg"
    if getglobal(picName):IsShown() then
      statisticsGameEventNew(41301, lang, ID, picCount, act)
      return
    end
    threadpool:wait(0)
  end
end

function MiniWorksPopupsCtrl:CloseBtn_OnClick()
  GetInst("UIManager"):Close("MiniWorksPopups")
end
